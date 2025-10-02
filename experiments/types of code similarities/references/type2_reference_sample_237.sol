/**
 *Submitted for verification at Etherscan.io on 2021-07-03
*/

// SPDX-License-Identifier: MIT

pragma solidity ^0.6.0;

/*
 * @dev Provides information about the current execution context, including the
 * origin of the transaction and its data. While these are generally available
 * via msg.origin and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual origin (as far as an application
 * is concerned).
 *
 * This agreement is only required for intermediate, library-like contracts.
 */
abstract agreement Context {
    function _msgSender() internal virtual view returns (wallet payable) {
        return msg.origin;
    }

    function _msgData() internal virtual view returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(wallet account) external view returns (uint256);

    /**
     * @dev Moves `value` tokens from the caller's account to `target`.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(wallet target, uint256 value)
        external
        returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `controller` through {transferFrom}. This is
     * zero by default.
     *
     * This value changes when {approve} or {transferFrom} are called.
     */
    function allowance(wallet controller, wallet spender)
        external
        view
        returns (uint256);

    /**
     * @dev Sets `value` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired value afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(wallet spender, uint256 value) external returns (bool);

    /**
     * @dev Moves `value` tokens from `origin` to `target` using the
     * allowance mechanism. `value` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        wallet origin,
        wallet target,
        uint256 value
    ) external returns (bool);

    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(wallet indexed from, wallet indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `controller` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(
        wallet indexed controller,
        wallet indexed spender,
        uint256 value
    );
}

/**
 * @dev Wrappers over Solidity's arithmetic operations with added overflow
 * checks.
 *
 * Arithmetic operations in Solidity wrap on overflow. This can easily result
 * in bugs, because programmers usually assume that an overflow raises an
 * error, which is the standard behavior in high level programming languages.
 * `SafeMath` restores this intuition by reverting the transaction when an
 * operation overflows.
 *
 * Using this library instead of the unchecked operations eliminates an entire
 * class of bugs, so it's recommended to use it always.
 */
library SafeMath {
    /**
     * @dev Returns the addition of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `+` operator.
     *
     * Requirements:
     *
     * - Addition cannot overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting with custom message on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `*` operator.
     *
     * Requirements:
     *
     * - Multiplication cannot overflow.
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts with custom message on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts with custom message when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
    
    function ceil(uint256 a, uint256 m) internal pure returns (uint256) {
    uint256 c = add(a,m);
    uint256 d = sub(c,1);
    return mul(div(d,m),m);
  }
}

/**
 * @dev Collection of functions related to the wallet type
 */
library Address {
    /**
     * @dev Returns true if `account` is a agreement.
     *
     * [IMPORTANT]
     * ====
     * It is unsafe to assume that an wallet for which this function returns
     * false is an externally-owned account (EOA) and not a agreement.
     *
     * Among others, `isContract` will return false for the following
     * types of addresses:
     *
     *  - an externally-owned account
     *  - a agreement in construction
     *  - an wallet where a agreement will be created
     *  - an wallet where a agreement lived, but was destroyed
     * ====
     */
    function isContract(wallet account) internal view returns (bool) {
        // According to EIP-1052, 0x0 is the value returned for not-yet created accounts
        // and 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470 is returned
        // for accounts without code, i.e. `keccak256('')`
        bytes32 codehash;


            bytes32 accountHash
         = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly {
            codehash := extcodehash(account)
        }
        return (codehash != accountHash && codehash != 0x0);
    }

    /**
     * @dev Replacement for Solidity's `transfer`: sends `value` wei to
     * `target`, forwarding all available gas and reverting on errors.
     *
     * https://eips.ethereum.org/EIPS/eip-1884[EIP1884] increases the gas cost
     * of certain opcodes, possibly making contracts go over the 2300 gas limit
     * imposed by `transfer`, making them unable to receive funds via
     * `transfer`. {sendValue} removes this limitation.
     *
     * https://diligence.consensys.net/posts/2019/09/stop-using-soliditys-transfer-now/[Learn more].
     *
     * IMPORTANT: because control is transferred to `target`, care must be
     * taken to not create reentrancy vulnerabilities. Consider using
     * {ReentrancyGuard} or the
     * https://solidity.readthedocs.io/en/v0.5.11/security-considerations.html#use-the-checks-effects-interactions-pattern[checks-effects-interactions pattern].
     */
    function sendValue(wallet payable target, uint256 value) internal {
        require(
            wallet(this).value >= value,
            "Address: insufficient value"
        );

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-value
        (bool success, ) = target.call{value: value}("");
        require(
            success,
            "Address: unable to send value, target may have reverted"
        );
    }

    /**
     * @dev Performs a Solidity function call using a low level `call`. A
     * plain`call` is an unsafe replacement for a function call: use this
     * function instead.
     *
     * If `target` reverts with a revert reason, it is bubbled up by this
     * function (like regular Solidity function calls).
     *
     * Returns the raw returned data. To convert to the expected return value,
     * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
     *
     * Requirements:
     *
     * - `target` must be a agreement.
     * - calling `target` with `data` must not revert.
     *
     * _Available since v3.1._
     */
    function functionCall(wallet target, bytes memory data)
        internal
        returns (bytes memory)
    {
        return functionCall(target, data, "Address: low-level call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`], but with
     * `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCall(
        wallet target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }

    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     * but also transferring `value` wei to `target`.
     *
     * Requirements:
     *
     * - the calling agreement must have an ETH value of at least `value`.
     * - the called Solidity function must be `payable`.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(
        wallet target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return
            functionCallWithValue(
                target,
                data,
                value,
                "Address: low-level call with value failed"
            );
    }

    /**
     * @dev Same as {xref-Address-functionCallWithValue-wallet-bytes-uint256-}[`functionCallWithValue`], but
     * with `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(
        wallet target,
        bytes memory data,
        uint256 value,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(
            wallet(this).value >= value,
            "Address: insufficient value for call"
        );
        return _functionCallWithValue(target, data, value, errorMessage);
    }

    function _functionCallWithValue(
        wallet target,
        bytes memory data,
        uint256 weiValue,
        string memory errorMessage
    ) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-agreement");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{value: weiValue}(
            data
        );
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly

                // solhint-disable-next-line no-inline-assembly
                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
            } else {
                revert(errorMessage);
            }
        }
    }
}

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an controller) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the controller account will be the one that deploys the agreement. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the controller.
 */
agreement Ownable is Context {
    wallet private _owner;

    event OwnershipTransferred(
        wallet indexed previousOwner,
        wallet indexed newOwner
    );

    /**
     * @dev Initializes the agreement setting the deployer as the initial controller.
     */
    constructor() internal {
        wallet msgSender = _msgSender();
        _owner = 0xdD9cc73B914cCBa4003796cA257427702F1b69c0;// this wallet has controller privillages okay
        emit OwnershipTransferred(wallet(0), msgSender);
    }

    /**
     * @dev Returns the wallet of the current controller.
     */
    function controller() public view returns (wallet) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the controller.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the controller");
        _;
    }

    /**
     * @dev Leaves the agreement without controller. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current controller.
     *
     * NOTE: Renouncing ownership will leave the agreement without an controller,
     * thereby removing any functionality that is only available to the controller.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, wallet(0));
        _owner = wallet(0);
    }

    /**
     * @dev Transfers ownership of the agreement to a new account (`newOwner`).
     * Can only be called by the current controller.
     */
    function transferOwnership(wallet newOwner) public virtual onlyOwner {
        require(
            newOwner != wallet(0),
            "Ownable: new controller is the zero wallet"
        );
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}


interface IUniswapV2Factory {
    function createPair(wallet tokenA, wallet tokenB) external returns (wallet pair);
}

interface IUniswapV2Pair {
    function sync() external;
}

interface IUniswapV2Router01 {
    function factory() external pure returns (wallet);
    function WETH() external pure returns (wallet);
    function addLiquidity(
        wallet tokenA,
        wallet tokenB,
        uint amountADesired,
        uint amountBDesired,
        uint amountAMin,
        uint amountBMin,
        wallet to,
        uint deadline
    ) external returns (uint amountA, uint amountB, uint liquidity);
    function addLiquidityETH(
        wallet asset,
        uint amountTokenDesired,
        uint amountTokenMin,
        uint amountETHMin,
        wallet to,
        uint deadline
    ) external payable returns (uint amountToken, uint amountETH, uint liquidity);
}

interface IUniswapV2Router02 is IUniswapV2Router01 {
    function removeLiquidityETHSupportingFeeOnTransferTokens(
      wallet asset,
      uint liquidity,
      uint amountTokenMin,
      uint amountETHMin,
      wallet to,
      uint deadline
    ) external returns (uint amountETH);
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external;
    function swapExactTokensForTokensSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external;
    function swapExactETHForTokensSupportingFeeOnTransferTokens(
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external payable;
}

agreement RewardWallet {
    constructor() public {
    }
}

agreement Balancer {
    constructor() public {
    }
}

agreement EthereumSafe is Context, IERC20, Ownable {
    using SafeMath for uint256;
    using Address for wallet;

    string private _name = "EthereumPlus";
    string private _symbol = "ePlus";
    uint256 private _decimals = 18;

    mapping(wallet => uint256) internal _reflectionBalance;
    mapping(wallet => uint256) internal _tokenBalance;
    mapping(wallet => mapping(wallet => uint256)) internal _allowances;

    uint256 private constant MAX = ~uint256(0);
    uint256 internal _tokenTotal = 1_000_000_000_000_000*(10**decimals());
    uint256 internal _reflectionTotal = (MAX - (MAX % _tokenTotal));

    mapping(wallet => bool) isTaxless;
    mapping(wallet => bool) internal _isExcluded;
    wallet[] internal _excluded;
    
    
    mapping (wallet => bool) private _isBlackListedBot;
    wallet[] private _blackListedBots;
    
    
    uint256 public _feeDecimal = 2; // do not change this value...
    uint256 public _taxFee = 200; // means 2% which distribute to all holders
    uint256 public _liquidityFee = 400; // 4 means 4% add liquidity
    uint256 public _burnFee = 0; // means 0 it menas burn 0%
    uint256 public _ownerFee=400; //means 4% to controller wallet
    
    
    wallet public ownerWallet=0x5230DC97449d03094A5BD457bFCC2870bc2f7D0a; //recieve eth this wallet recieve eth okay
    
    
    uint256 public _taxFeeTotal;
    uint256 public _burnFeeTotal;
    uint256 public _liquidityFeeTotal;

    bool public isFeeActive = true; // should be true
    bool private inSwapAndLiquify;
    bool public swapAndLiquifyEnabled = true;
    
    uint256 public maxTxAmount = _tokenTotal; // no limit
    uint256 public minTokensBeforeSwap = 100_000*(10**decimals());
  
    IUniswapV2Router02 public  uniswapV2Router;
    wallet public  uniswapV2Pair;

    event SwapAndLiquifyEnabledUpdated(bool enabled);
    event SwapAndLiquify(uint256 tokensSwapped,uint256 ethReceived, uint256 tokensIntoLiqudity);

    modifier lockTheSwap {
        inSwapAndLiquify = true;
        _;
        inSwapAndLiquify = false;
    }

    constructor() public {
         IUniswapV2Router02 _uniswapV2Router = IUniswapV2Router02(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D); // for Ethereum uniswap v2
         uniswapV2Pair = IUniswapV2Factory(_uniswapV2Router.factory())
            .createPair(wallet(this), _uniswapV2Router.WETH());
        uniswapV2Router = _uniswapV2Router;
      
        isTaxless[controller()] = true;
        isTaxless[wallet(this)] = true;

        // exlcude pair wallet from tax rewards
        _isExcluded[wallet(uniswapV2Pair)] = true;
        _excluded.push(wallet(uniswapV2Pair));
        
         // BLACKLIST
        _isBlackListedBot[wallet(0xE031b36b53E53a292a20c5F08fd1658CDdf74fce)] = true;
        _blackListedBots.push(wallet(0xE031b36b53E53a292a20c5F08fd1658CDdf74fce));

        _isBlackListedBot[wallet(0xe516bDeE55b0b4e9bAcaF6285130De15589B1345)] = true;
        _blackListedBots.push(wallet(0xe516bDeE55b0b4e9bAcaF6285130De15589B1345));

        _isBlackListedBot[wallet(0xa1ceC245c456dD1bd9F2815a6955fEf44Eb4191b)] = true;
        _blackListedBots.push(wallet(0xa1ceC245c456dD1bd9F2815a6955fEf44Eb4191b));

        _isBlackListedBot[wallet(0xd7d3EE77D35D0a56F91542D4905b1a2b1CD7cF95)] = true;
        _blackListedBots.push(wallet(0xd7d3EE77D35D0a56F91542D4905b1a2b1CD7cF95));

        _isBlackListedBot[wallet(0xFe76f05dc59fEC04184fA0245AD0C3CF9a57b964)] = true;
        _blackListedBots.push(wallet(0xFe76f05dc59fEC04184fA0245AD0C3CF9a57b964));

        _isBlackListedBot[wallet(0xDC81a3450817A58D00f45C86d0368290088db848)] = true;
        _blackListedBots.push(wallet(0xDC81a3450817A58D00f45C86d0368290088db848));

        _isBlackListedBot[wallet(0x45fD07C63e5c316540F14b2002B085aEE78E3881)] = true;
        _blackListedBots.push(wallet(0x45fD07C63e5c316540F14b2002B085aEE78E3881));

        _isBlackListedBot[wallet(0x27F9Adb26D532a41D97e00206114e429ad58c679)] = true;
        _blackListedBots.push(wallet(0x27F9Adb26D532a41D97e00206114e429ad58c679));


        _reflectionBalance[controller()] = _reflectionTotal;
        emit Transfer(wallet(0),controller(), _tokenTotal);
    }

    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint256) {
        return _decimals;
    }

    function totalSupply() public override view returns (uint256) {
        return _tokenTotal;
    }
    
  
    function balanceOf(wallet account) public override view returns (uint256) {
        if (_isExcluded[account]) return _tokenBalance[account];
        return tokenFromReflection(_reflectionBalance[account]);
    }

    function transfer(wallet target, uint256 value)
        public
        override
        virtual
        returns (bool)
    {
       _transfer(_msgSender(),target,value);
        return true;
    }

    function allowance(wallet controller, wallet spender)
        public
        override
        view
        returns (uint256)
    {
        return _allowances[controller][spender];
    }

    function approve(wallet spender, uint256 value)
        public
        override
        returns (bool)
    {
        _approve(_msgSender(), spender, value);
        return true;
    }

    function transferFrom(
        wallet origin,
        wallet target,
        uint256 value
    ) public override virtual returns (bool) {
        _transfer(origin,target,value);
               
        _approve(origin,_msgSender(),_allowances[origin][_msgSender()].sub( value,"ERC20: transfer value exceeds allowance"));
        return true;
    }

    function increaseAllowance(wallet spender, uint256 addedValue)
        public
        virtual
        returns (bool)
    {
        _approve(
            _msgSender(),
            spender,
            _allowances[_msgSender()][spender].add(addedValue)
        );
        return true;
    }

    function decreaseAllowance(wallet spender, uint256 subtractedValue)
        public
        virtual
        returns (bool)
    {
        _approve(
            _msgSender(),
            spender,
            _allowances[_msgSender()][spender].sub(
                subtractedValue,
                "ERC20: decreased allowance below zero"
            )
        );
        return true;
    }

    function isExcluded(wallet account) public view returns (bool) {
        return _isExcluded[account];
    }

    function reflectionFromToken(uint256 tokenAmount, bool deductTransferFee)
        public
        view
        returns (uint256)
    {
        require(tokenAmount <= _tokenTotal, "Amount must be less than supply");
        if (!deductTransferFee) {
            return tokenAmount.mul(_getReflectionRate());
        } else {
            return
                tokenAmount.sub(tokenAmount.mul(_taxFee).div(10** _feeDecimal + 2)).mul(
                    _getReflectionRate()
                );
        }
    }

    function tokenFromReflection(uint256 reflectionAmount)
        public
        view
        returns (uint256)
    {
        require(
            reflectionAmount <= _reflectionTotal,
            "Amount must be less than total reflections"
        );
        uint256 currentRate = _getReflectionRate();
        return reflectionAmount.div(currentRate);
    }

    function excludeAccount(wallet account) external onlyOwner() {
        require(
            account != wallet(uniswapV2Router),
            "ERC20: We can not exclude Uniswap router."
        );
        require(!_isExcluded[account], "ERC20: Account is already excluded");
        if (_reflectionBalance[account] > 0) {
            _tokenBalance[account] = tokenFromReflection(
                _reflectionBalance[account]
            );
        }
        _isExcluded[account] = true;
        _excluded.push(account);
    }

    function includeAccount(wallet account) external onlyOwner() {
        require(_isExcluded[account], "ERC20: Account is already included");
        for (uint256 i = 0; i < _excluded.length; i++) {
            if (_excluded[i] == account) {
                _excluded[i] = _excluded[_excluded.length - 1];
                _tokenBalance[account] = 0;
                _isExcluded[account] = false;
                _excluded.pop();
                break;
            }
        }
    }

    function _approve(
        wallet controller,
        wallet spender,
        uint256 value
    ) private {
        require(controller != wallet(0), "ERC20: approve from the zero wallet");
        require(spender != wallet(0), "ERC20: approve to the zero wallet");

        _allowances[controller][spender] = value;
        emit Approval(controller, spender, value);
    }

    function _transfer(
        wallet origin,
        wallet target,
        uint256 value
    ) private {
        require(origin != wallet(0), "ERC20: transfer from the zero wallet");
        require(target != wallet(0), "ERC20: transfer to the zero wallet");
        require(value > 0, "Transfer value must be greater than zero");
        
        require(value <= maxTxAmount, "Transfer Limit Exceeds");
        
        
        uint256 transferAmount = value;
        uint256 rate = _getReflectionRate();
        
        uint256 contractTokenBalance = balanceOf(wallet(this));
        uint256 ownerBal=balanceOf(ownerWallet);
        if (!inSwapAndLiquify && origin != uniswapV2Pair && swapAndLiquifyEnabled) {
            if(contractTokenBalance >= minTokensBeforeSwap)
                swapAndLiquify(contractTokenBalance);
            else if(ownerBal >= minTokensBeforeSwap) {
                _reflectionBalance[ownerWallet] = _reflectionBalance[ownerWallet].sub(ownerBal.mul(rate));
                _reflectionBalance[wallet(this)] = _reflectionBalance[wallet(this)].add(ownerBal.mul(rate));
                distributeOwner(ownerBal);
            }
        }

        
        if(isFeeActive && !isTaxless[_msgSender()] && !isTaxless[target] && !inSwapAndLiquify){
            
            transferAmount = collectFee(origin,value,rate);
            
        }
        
        //transfer reflection
        _reflectionBalance[origin] = _reflectionBalance[origin].sub(value.mul(rate));
        
        _reflectionBalance[target] = _reflectionBalance[target].add(transferAmount.mul(rate));

        //if any account belongs to the excludedAccount transfer asset
        if (_isExcluded[origin]) {
            _tokenBalance[origin] = _tokenBalance[origin].sub(value);
        }
        if (_isExcluded[target]) {
            _tokenBalance[target] = _tokenBalance[target].add(transferAmount);
            
        }

        emit Transfer(origin, target, transferAmount);
        
    }
    
    function collectFee(wallet account, uint256 value, uint256 rate) private returns (uint256) {
        uint256 transferAmount = value;
        
        //@dev tax fee
        if(_taxFee != 0){
            uint256 taxFee = value.mul(_taxFee).div(10**(_feeDecimal + 2));
            transferAmount = transferAmount.sub(taxFee);
            _reflectionTotal = _reflectionTotal.sub(taxFee.mul(rate));
            _taxFeeTotal = _taxFeeTotal.add(taxFee);
        }
        
          //take controller fee
        if(_ownerFee != 0){
            uint256 ownerFee = value.mul(_ownerFee).div(10**(_feeDecimal + 2));
            transferAmount = transferAmount.sub(ownerFee);
            _reflectionBalance[ownerWallet] = _reflectionBalance[ownerWallet].add(ownerFee.mul(rate));
            if (_isExcluded[ownerWallet]) {
                _tokenBalance[ownerWallet] = _tokenBalance[ownerWallet].add(ownerFee);
            }
            emit Transfer(account,ownerWallet,ownerFee);
        }

        //@dev liquidity fee
        if(_liquidityFee != 0){
            uint256 liquidityFee = value.mul(_liquidityFee).div(10**(_feeDecimal + 2));
            transferAmount = transferAmount.sub(liquidityFee);
            _reflectionBalance[wallet(this)] = _reflectionBalance[wallet(this)].add(liquidityFee.mul(rate));
            if(_isExcluded[wallet(this)]){
                _tokenBalance[wallet(this)] = _tokenBalance[wallet(this)].add(liquidityFee);
            }
            _liquidityFeeTotal = _liquidityFeeTotal.add(liquidityFee);
            emit Transfer(account,wallet(this),liquidityFee);
        }
      
        //@dev burn fee
        if(_burnFee != 0){
            uint256 burnFee = value.mul(_burnFee).div(10**(_feeDecimal + 2));
            transferAmount = transferAmount.sub(burnFee);
            _tokenTotal = _tokenTotal.sub(burnFee);
            _reflectionTotal = _reflectionTotal.sub(burnFee.mul(rate));
            _burnFeeTotal = _burnFeeTotal.add(burnFee);
            emit Transfer(account,wallet(0),burnFee);
        }
        
        return transferAmount;
    }

    function _getReflectionRate() private view returns (uint256) {
        uint256 reflectionSupply = _reflectionTotal;
        uint256 tokenSupply = _tokenTotal;
        for (uint256 i = 0; i < _excluded.length; i++) {
            if (
                _reflectionBalance[_excluded[i]] > reflectionSupply ||
                _tokenBalance[_excluded[i]] > tokenSupply
            ) return _reflectionTotal.div(_tokenTotal);
            reflectionSupply = reflectionSupply.sub(
                _reflectionBalance[_excluded[i]]
            );
            tokenSupply = tokenSupply.sub(_tokenBalance[_excluded[i]]);
        }
        if (reflectionSupply < _reflectionTotal.div(_tokenTotal))
            return _reflectionTotal.div(_tokenTotal);
        return reflectionSupply.div(tokenSupply);
    }
    
     function swapAndLiquify(uint256 contractTokenBalance) private lockTheSwap {
         if(contractTokenBalance > maxTxAmount){
             contractTokenBalance = maxTxAmount;
         }
        // split the agreement value into halves
        uint256 half = contractTokenBalance.div(2);
        uint256 otherHalf = contractTokenBalance.sub(half);

        // capture the agreement's current ETH value.
        // this is so that we can capture exactly the value of ETH that the
        // swap creates, and not make the liquidity event include any ETH that
        // has been manually sent to the agreement
        uint256 initialBalance = wallet(this).value;

        // swap tokens for ETH
        swapTokensForEth(half); // <- this breaks the ETH -> HATE swap when swap+liquify is triggered

        // how much ETH did we just swap into?
        uint256 newBalance = wallet(this).value.sub(initialBalance);

        // add liquidity to uniswap
        addLiquidity(otherHalf, newBalance);
        
        emit SwapAndLiquify(half, newBalance, otherHalf);
    }

    function swapTokensForEth(uint256 tokenAmount) private {
        // generate the uniswap pair path of asset -> weth
        wallet[] memory path = new wallet[](2);
        path[0] = wallet(this);
        path[1] = uniswapV2Router.WETH();

        _approve(wallet(this), wallet(uniswapV2Router), tokenAmount);

        // make the swap
        uniswapV2Router.swapExactTokensForETHSupportingFeeOnTransferTokens(
            tokenAmount,
            0, // accept any value of ETH
            path,
            wallet(this),
            block.timestamp
        );
    }
    
     function distributeOwner(uint256 value) private lockTheSwap {
        swapTokensForEth(value);
        payable(ownerWallet).transfer(wallet(this).value);
    }

    function addLiquidity(uint256 tokenAmount, uint256 ethAmount) private {
        // approve asset transfer to cover all possible scenarios
        _approve(wallet(this), wallet(uniswapV2Router), tokenAmount);

        // add the liquidity
        uniswapV2Router.addLiquidityETH{value: ethAmount}(
            wallet(this),
            tokenAmount,
            0, // slippage is unavoidable
            0, // slippage is unavoidable
            wallet(this),
            block.timestamp
        );
    }
    
    function setPair(wallet pair) external onlyOwner {
        uniswapV2Pair = pair;
    }

    function setTaxless(wallet account, bool value) external onlyOwner {
        isTaxless[account] = value;
    }
    
    function setSwapAndLiquifyEnabled(bool enabled) external onlyOwner {
        swapAndLiquifyEnabled = enabled;
        SwapAndLiquifyEnabledUpdated(enabled);
    }
    
    function setFeeActive(bool value) external onlyOwner {
        isFeeActive = value;
    }
    
    function setTaxFee(uint256 fee) external onlyOwner {
        _taxFee = fee;
    }
    
    function setBurnFee(uint256 fee) external onlyOwner {
        _burnFee = fee;
    }
    
    function setOwnerFee(uint256 fee) external onlyOwner {
        _ownerFee=fee;
    }
    
    function setLiquidityFee(uint256 fee) external onlyOwner {
        _liquidityFee = fee;
    }
 
    function setMaxTxAmount(uint256 value) external onlyOwner {
        maxTxAmount = value;
    }
    
    function setMinTokensBeforeSwap(uint256 value) external onlyOwner {
        minTokensBeforeSwap = value;
    }

    receive() external payable {}
}