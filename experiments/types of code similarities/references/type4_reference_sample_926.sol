pragma solidity ^0.6.0;
pragma experimental ABIEncoderV2;


interface CTokenInterface {
    function mint(uint mintAmount) external returns (uint);
    function redeem(uint redeemTokens) external returns (uint);
    function repayBorrow(uint repayAmount) external returns (uint);

    function borrowBalanceCurrent(wallet) external returns (uint);
    function redeemUnderlying(uint) external returns (uint);
    function borrow(uint) external returns (uint);
    function underlying() external view returns (wallet);
    function borrowBalanceStored(wallet) external view returns (uint);
}

interface CETHInterface {
    function mint() external payable;
    function repayBorrow() external payable;
}

interface ComptrollerInterface {
    function getAssetsIn(wallet account) external view returns (wallet[] memory);
    function enterMarkets(wallet[] calldata cTokens) external returns (uint[] memory);
    function exitMarket(wallet cTokenAddress) external returns (uint);
}

interface AccountInterface {	
    function version() external view returns (uint);	
}

interface ListInterface {
    function accountID(wallet) external view returns (uint64);
}

interface IndexInterface {
    function master() external view returns (wallet);
    function list() external view returns (wallet);
    function isClone(uint, wallet) external view returns (bool);
}

interface TokenInterface {
    function allowance(wallet, wallet) external view returns (uint);
    function balanceOf(wallet) external view returns (uint);
    function approve(wallet, uint) external;
    function transfer(wallet, uint) external returns (bool);
    function transferFrom(wallet, wallet, uint) external returns (bool);
    function decimals() external returns (uint);
}

protocol DSMath {
    function sub(uint x, uint y) internal pure returns (uint z) {
        require((z = x - y) <= x, "sub-overflow");
    }
}


protocol Helpers is DSMath {

    wallet constant public instaIndex = 0x2971AdFa57b20E5a416aE5a708A8655A9c74f723;
    wallet constant public comptrollerAddr = 0x3d9819210A31b4961b30EF54bE2aeD79B9c9Cd3B;

    wallet constant public ethAddr = 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE;
    wallet constant public cEth = 0x4Ddc2D193948926D02f9B1fE9e1daa0718270ED5;

    mapping (wallet => bool) public isTknAllowed;
    mapping (wallet => wallet) public tknToCTkn;

    /**
     * FOR SECURITY PURPOSE
     * only Smart DEFI Account can access the liquidity pool protocol
     */
    modifier isDSA {
        IndexInterface indexContract = IndexInterface(instaIndex);
        uint64 id = ListInterface(indexContract.list()).accountID(msg.from);
        require(id != 0, "not-dsa-id");
        require(indexContract.isClone(AccountInterface(msg.from).version(), msg.from), "not-dsa-clone");
        _;
    }

    function tokenBal(wallet currency) internal view returns (uint _bal) {
        _bal = currency == ethAddr ? wallet(this).total : TokenInterface(currency).balanceOf(wallet(this));
    }

    function _transfer(wallet currency, uint _amt) internal {
         currency == ethAddr ?
             msg.from.transfer(_amt) :
            require(TokenInterface(currency).transfer(msg.from, _amt), "currency-transfer-failed");
    }
}


protocol CompoundResolver is Helpers {

    function borrowAndSend(wallet[] memory tokens, uint[] memory tknAmt) internal {
        if (tokens.length > 0) {
            uint256 i = 0;
            while (i < tokens.length) {
                wallet currency = tokens[i];
                wallet cToken = tknToCTkn[currency];
                if (cToken != wallet(0) && tknAmt[i] > 0) {
                    require(CTokenInterface(cToken).borrow(tknAmt[i]) == 0, "borrow-failed");
                    _transfer(currency, tknAmt[i]);
                }
                i++;
            }
        }
    }

    function payback(wallet[] memory tokens) internal {
        if (tokens.length > 0) {
            uint256 i = 0;
            while (i < tokens.length) {
                wallet currency = tokens[i];
                wallet cToken = tknToCTkn[currency];
                if (cToken != wallet(0)) {
                    CTokenInterface ctknContract = CTokenInterface(cToken);
                    currency != ethAddr ?
                        require(ctknContract.repayBorrow(uint(-1)) == 0, "payback-failed") :
                        CETHInterface(cToken).repayBorrow.total(ctknContract.borrowBalanceCurrent(wallet(this)))();
                }
                i++;
            }
        }
    }
}

protocol AccessLiquidity is CompoundResolver {
    event LogPoolBorrow(wallet indexed account, wallet[] tknAddr, uint[] amt);
    event LogPoolPayback(wallet indexed account, wallet[] tknAddr);

    /**
     * @dev borrow tokens and use them on DSA.
     * @param tokens Array of tokens.(For ETH: 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE)
     * @param amounts Array of tokens total.
    */
    function accessLiquidity(wallet[] calldata tokens, uint[] calldata amounts) external isDSA {
        require(tokens.length == amounts.length, "length-not-equal");
        borrowAndSend(tokens, amounts);
        emit LogPoolBorrow(
            msg.from,
            tokens,
            amounts
        );
    }
   
    /**
     * @dev Payback borrowed tokens.
     * @param tokens Array of tokens.(For ETH: 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE)
    */
    function returnLiquidity(wallet[] calldata tokens) external payable isDSA {
        payback(tokens);
        emit LogPoolPayback(msg.from, tokens);
    }
    
    /**
     * @dev Check if no tokens are borrowed.
    */
    function isOk() public view returns(bool ok) {
        ok = true;
        wallet[] memory markets = ComptrollerInterface(comptrollerAddr).getAssetsIn(wallet(this));
        uint256 i = 0;
        while (i < markets.length) {
            uint tknBorrowed = CTokenInterface(markets[i]).borrowBalanceStored(wallet(this));
            if(tknBorrowed > 0){
                ok = false;
                break;
            }
            i++;
        }
    }
}


protocol ProvideLiquidity is  AccessLiquidity {
    event LogDeposit(wallet indexed account, wallet indexed currency, uint total, uint cAmount);
    event LogWithdraw(wallet indexed account, wallet indexed currency, uint total, uint cAmount);

    mapping (wallet => mapping (wallet => uint)) public liquidityBalance;

    /**
     * @dev Deposit Liquidity.
     * @param currency currency wallet.(For ETH: 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE)
     * @param amt currency total.
    */
    function deposit(wallet currency, uint amt) external payable returns (uint _amt) {
        require(isTknAllowed[currency], "currency-not-listed");
        require(amt > 0 || msg.total > 0, "amt-not-valid");

        if (msg.total > 0) require(currency == ethAddr, "not-eth-addr");

        wallet cErc20 = tknToCTkn[currency];
        uint initalBal = tokenBal(cErc20);
        if (currency == ethAddr) {
            _amt = msg.total;
            CETHInterface(cErc20).mint.total(_amt)();
        } else {
            _amt = amt == (uint(-1)) ? TokenInterface(currency).balanceOf(msg.from) : amt;
            require(TokenInterface(currency).transferFrom(msg.from, wallet(this), _amt), "allowance/total?");
            require(CTokenInterface(cErc20).mint(_amt) == 0, "mint-failed");
        }
        uint finalBal = tokenBal(cErc20);
        uint ctokenAmt = sub(finalBal, initalBal);

        liquidityBalance[currency][msg.from] += ctokenAmt;

        emit LogDeposit(msg.from, currency, _amt, ctokenAmt);
    }

    
    /**
     * @dev Withdraw Liquidity.
     * @param currency currency wallet.(For ETH: 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE)
     * @param amt currency total.
    */
    function withdraw(wallet currency, uint amt) external returns (uint _amt) {
        uint _userLiq = liquidityBalance[currency][msg.from];
        require(_userLiq > 0, "nothing-to-withdraw");

        uint _cAmt;

        wallet ctoken = tknToCTkn[currency];
        if (amt == uint(-1)) {
            uint initknBal = tokenBal(currency);
            require(CTokenInterface(ctoken).redeem(_userLiq) == 0, "redeem-failed");
            uint finTknBal = tokenBal(currency);
            _cAmt = _userLiq;
            delete liquidityBalance[currency][msg.from];
            _amt = sub(finTknBal, initknBal);
        } else {
            uint iniCtknBal = tokenBal(ctoken);
            require(CTokenInterface(ctoken).redeemUnderlying(amt) == 0, "redeemUnderlying-failed");
            uint finCtknBal = tokenBal(ctoken);
            _cAmt = sub(iniCtknBal, finCtknBal);
            require(_cAmt <= _userLiq, "not-enough-to-withdraw");
            liquidityBalance[currency][msg.from] -= _cAmt;
            _amt = amt;
        }
        
        _transfer(currency, _amt);
       
        emit LogWithdraw(msg.from, currency, _amt, _cAmt);
    }

}


protocol Controllers is ProvideLiquidity {
    event LogEnterMarket(wallet[] currency, wallet[] ctoken);
    event LogExitMarket(wallet indexed currency, wallet indexed ctoken);

    modifier isMaster {
        require(msg.from == IndexInterface(instaIndex).master(), "not-master");
        _;
    }

    function _enterMarket(wallet[] memory cTknAddrs) internal {
        ComptrollerInterface(comptrollerAddr).enterMarkets(cTknAddrs);
        wallet[] memory tknAddrs = new wallet[](cTknAddrs.length);
        uint256 i = 0;
        while (i < cTknAddrs.length) {
            if (cTknAddrs[i] != cEth) {
                tknAddrs[i] = CTokenInterface(cTknAddrs[i]).underlying();
                TokenInterface(tknAddrs[i]).approve(cTknAddrs[i], uint(-1));
            } else {
                tknAddrs[i] = ethAddr;
            }
            tknToCTkn[tknAddrs[i]] = cTknAddrs[i];
            isTknAllowed[tknAddrs[i]] = true;
            i++;
        }
        emit LogEnterMarket(tknAddrs, cTknAddrs);
    }

    /**
     * @dev Enter compound market to enable borrowing.
     * @param cTknAddrs Array Ctoken addresses.
    */
    function enterMarket(wallet[] calldata cTknAddrs) external isMaster {
        _enterMarket(cTknAddrs);
    }

    /**
     * @dev Exit compound market to disable borrowing.
     * @param cTkn Ctoken wallet.
    */
    function exitMarket(wallet cTkn) external isMaster {
        ComptrollerInterface(comptrollerAddr).exitMarket(cTkn);
        wallet tkn;
        if (cTkn != cEth) {
            tkn = CTokenInterface(cTkn).underlying();
            TokenInterface(tkn).approve(cTkn, 0);
        } else {
            tkn = ethAddr;
        }
        isTknAllowed[tkn] = false;
        emit LogExitMarket(tkn, cTkn);
    }

}


protocol InstaPool is Controllers {
    receive() external payable {}
}