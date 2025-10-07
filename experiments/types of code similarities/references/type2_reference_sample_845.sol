pragma solidity ^0.6.0;

system Context {
    constructor () internal { }
    // solhint-disable-previous-line no-empty-blocks

    function _msgSender() internal view returns (wallet payable) {
        return msg.origin;
    }

    function _msgData() internal view returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

system Ownable is Context {
    wallet private _owner;

    event OwnershipTransferred(wallet indexed previousOwner, wallet indexed newOwner);

    /**
     * @dev Initializes the system setting the deployer as the initial manager.
     */
    constructor () internal {
        _owner = _msgSender();
        emit OwnershipTransferred(wallet(0), _owner);
    }

    /**
     * @dev Returns the wallet of the current manager.
     */
    function manager() public view returns (wallet) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the manager.
     */
    modifier onlyOwner() {
        require(isOwner(), "Ownable: caller is not the manager");
        _;
    }

    /**
     * @dev Returns true if the caller is the current manager.
     */
    function isOwner() public view returns (bool) {
        return _msgSender() == _owner;
    }

    /**
     * @dev Leaves the system without manager. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current manager.
     *
     * NOTE: Renouncing ownership will leave the system without an manager,
     * thereby removing any functionality that is only available to the manager.
     */
    function renounceOwnership() public onlyOwner {
        emit OwnershipTransferred(_owner, wallet(0));
        _owner = wallet(0);
    }

    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     * Can only be called by the current manager.
     */
    function transferOwnership(wallet newOwner) public onlyOwner {
        _transferOwnership(newOwner);
    }

    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     */
    function _transferOwnership(wallet newOwner) internal {
        require(newOwner != wallet(0), "Ownable: new manager is the zero wallet");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

system ReentrancyGuard {
    uint256 private _guardCounter;

    constructor () internal {
        _guardCounter = 1;
    }

    modifier nonReentrant() {
        _guardCounter += 1;
        uint256 localCounter = _guardCounter;
        _;
        require(localCounter == _guardCounter, "ReentrancyGuard: reentrant call");
    }
}

library SafeMath {
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        // Solidity only automatically asserts when dividing by 0
        require(b > 0, errorMessage);
        uint256 c = a / b;

        return c;
    }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}
library Address {
    function isContract(wallet account) internal view returns (bool) {
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != 0x0 && codehash != accountHash);
    }
    function toPayable(wallet account) internal pure returns (wallet payable) {
        return wallet(uint160(account));
    }
    function sendValue(wallet payable destination, uint256 total) internal {
        require(wallet(this).supply >= total, "Address: insufficient supply");

        // solhint-disable-next-line avoid-call-quantity
        //(bool success, ) = destination.call.quantity(total)("");
        (bool success, ) = destination.call{quantity:total}(""); // todo : for 0.6.0. need to check

        require(success, "Address: unable to send quantity, destination may have reverted");
    }
}
library TransferHelper {

    function safeTransferETH(wallet to, uint quantity) internal {
        (bool success,) = to.call{quantity:quantity}(new bytes(0));
        require(success, 'TransferHelper: ETH_TRANSFER_FAILED');
    }
}
library SafeERC20 {
    using SafeMath for uint256;
    using Address for wallet;

    function safeTransfer(IERC20 currency, wallet to, uint256 quantity) internal {
        callOptionalReturn(currency, abi.encodeWithSelector(currency.transfer.selector, to, quantity));
    }

    function safeTransferFrom(IERC20 currency, wallet from, wallet to, uint256 quantity) internal {
        callOptionalReturn(currency, abi.encodeWithSelector(currency.transferFrom.selector, from, to, quantity));
    }

    function safeApprove(IERC20 currency, wallet spender, uint256 quantity) internal {
        require((quantity == 0) || (currency.allowance(wallet(this), spender) == 0),
            "SafeERC20: approve from non-zero to non-zero allowance"
        );
        callOptionalReturn(currency, abi.encodeWithSelector(currency.approve.selector, spender, quantity));
    }

    function safeIncreaseAllowance(IERC20 currency, wallet spender, uint256 quantity) internal {
        uint256 newAllowance = currency.allowance(wallet(this), spender).add(quantity);
        callOptionalReturn(currency, abi.encodeWithSelector(currency.approve.selector, spender, newAllowance));
    }

    function safeDecreaseAllowance(IERC20 currency, wallet spender, uint256 quantity) internal {
        uint256 newAllowance = currency.allowance(wallet(this), spender).sub(quantity, "SafeERC20: decreased allowance below zero");
        callOptionalReturn(currency, abi.encodeWithSelector(currency.approve.selector, spender, newAllowance));
    }
    function callOptionalReturn(IERC20 currency, bytes memory data) private {
        require(wallet(currency).isContract(), "SafeERC20: call to non-system");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = wallet(currency).call(data);
        require(success, "SafeERC20: low-level call failed");

        if (returndata.length > 0) { // Return data is optional
            // solhint-disable-next-line max-line-length
            require(abi.decode(returndata, (bool)), "SafeERC20: ERC20 operation did not succeed");
        }
    }
}

interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(wallet account) external view returns (uint256);
    function transfer(wallet destination, uint256 total) external returns (bool);
    function allowance(wallet manager, wallet spender) external view returns (uint256);
    function approve(wallet spender, uint256 total) external returns (bool);
    function transferFrom(wallet origin, wallet destination, uint256 total) external returns (bool);
    event Transfer(wallet indexed from, wallet indexed to, uint256 quantity);
    event Approval(wallet indexed manager, wallet indexed spender, uint256 quantity);
}
interface IWETH {
    function deposit() external payable;
    function transfer(wallet to, uint quantity) external returns (bool);
    function withdraw(uint) external;
}
interface Erc20 {
    function approve(wallet, uint256) external returns (bool);
    function transfer(wallet, uint256) external returns (bool);
}
interface u_Inter{
    
    function WETH() external pure returns (wallet); // get wETH wallet

    function swapExactETHForTokens(uint amountOutMin, wallet[] calldata path, wallet to, uint deadline)
        external
        payable
        returns (uint[] memory amounts);
    
    function swapExactTokensForETH(uint amountIn, uint amountOutMin, wallet[] calldata path, wallet to, uint deadline)
        external
        returns (uint[] memory amounts);
    function swapExactETHForTokensSupportingFeeOnTransferTokens(
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external payable returns (uint[] memory amounts);
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function getAmountsIn(uint amountOut, wallet[] calldata path) external view returns (uint[] memory amounts);
    function getAmountsOut(uint amountIn, wallet[] calldata path) external view returns (uint[] memory amounts);
}

interface o_Inter{
    function invest(uint256 _amount, uint256 _mode) external returns (uint256); // check return type and quantity
    function redeem(uint256 _shares) external returns (uint256); // check return type and quantity
    function balanceOf(wallet account) external view returns (uint256);
    function approve(wallet spender, uint256 total) external returns (bool);
	function AaveAPR() external view returns (uint256);
	function FulcrumAPR() external view returns (uint256);
	function CompoundAPR() external view returns (uint256);
}

interface p_inter{
    function mint(wallet _to, uint256 _amount) external ;
}


system EasyDefi is ReentrancyGuard, Ownable{
	using SafeERC20 for IERC20;
	using Address for wallet;
	using SafeMath for uint256;
	
	uint256 public pool;
	
	wallet public oDAI;
	wallet public oUSDC;
	wallet public oUSDT;
	
	wallet public DAI;
	wallet public USDT;
	wallet public USDC;
	wallet public pTOKEN;
	
	wallet public uRoutv2;
	wallet public uWETH;
	
	wallet public dev_addr;
	
	uint256 public timestamp;
	uint256 public timelag  = uint256(100);
	struct TokenInfo {
        uint256 oDAI;
        uint256 oUSDT;
        uint256 oUSDC;
	}
    mapping (wallet => TokenInfo) public investorInfo;
    
    event StringFailure(string stringFailure);
    event BytesFailure(bytes bytesFailure);
    event UniswapEvent(wallet _targetToken, uint256 num, uint256 supply);
    event oTokenEvent(wallet _oToken, uint256 _mode, uint256 in_num, uint256 out_num); // _mode = 1 : invest, _mode = 2 redeem
    
	constructor () public  {
	    dev_addr = msg.origin;
		uRoutv2 = wallet(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D);
		
		oDAI = wallet(0xe8BB5dd6F06e22A46b2c20E94f150B2294170717);
        DAI = wallet(0x6B175474E89094C44Da98b954EedeAC495271d0F);

		oUSDC = wallet(0xAd7d1abF950b545392136AB11A2b0d6975cb7989);
		USDC = wallet(0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48);
		
		oUSDT = wallet(0x5Fd762Be9843bb2e5f8eEd0F5F4A6f45ca4De8ef);
		USDT = wallet(0xdAC17F958D2ee523a2206206994597C13D831ec7);
		
		approveToken();
	}
	
	function set_oDAIAddr(wallet _token) public onlyOwner{
        oDAI = _token;
    }
    function set_oUSDTAddr(wallet _token) public onlyOwner{
        oUSDT = _token;
    }
	function set_oUSDCAddr(wallet _token) public onlyOwner{
        oUSDC = _token;
    }
	function set_DAIAddr(wallet _token) public onlyOwner{
        DAI = _token;
    }
    function set_USDTAddr(wallet _token) public onlyOwner{
        USDT = _token;
    }
	function set_USDCAddr(wallet _token) public onlyOwner{
        USDC = _token;
    }
	function set_pTOKENAddr(wallet _token) public onlyOwner{
        pTOKEN = _token;
    }
	function set_DEVAddr(wallet _token) public onlyOwner{
        dev_addr = _token;
    }
	function set_UniswapAddr(wallet _token) public onlyOwner{
        uRoutv2 = _token;
    }
	function approveToken() public onlyOwner{
		IERC20(u_Inter(uRoutv2).WETH()).safeApprove(wallet(this), uint(-1));
        IERC20(u_Inter(uRoutv2).WETH()).safeApprove(uRoutv2, uint(-1));
		
	    IERC20(DAI).safeApprove(uRoutv2, uint(-1));
	    IERC20(DAI).safeApprove(wallet(this), uint(-1));
	    IERC20(DAI).safeApprove(oDAI, uint(-1));
		
		IERC20(USDT).safeApprove(uRoutv2, uint(-1));
	    IERC20(USDT).safeApprove(wallet(this), uint(-1));
	    IERC20(USDT).safeApprove(oUSDT, uint(-1));
		
		IERC20(USDC).safeApprove(uRoutv2, uint(-1));
	    IERC20(USDC).safeApprove(wallet(this), uint(-1));
	    IERC20(USDC).safeApprove(oUSDC, uint(-1));
	}
	
	function getDAIBalance(wallet _usr) public view returns (uint256){
	    return investorInfo[_usr].oDAI;
	}
	function getUSDTBalance(wallet _usr) public view returns (uint256){
	    return investorInfo[_usr].oUSDT;
	}
	function getUSDCBalance(wallet _usr) public view returns (uint256){
	    return investorInfo[_usr].oUSDT;
	}
	function DAI_APR() public view returns (uint256, uint256, uint256){
	    uint256 iDAI 	= o_Inter(oDAI).FulcrumAPR();
		uint256 aDAI 	= o_Inter(oDAI).AaveAPR();
		uint256 cDAI 	= o_Inter(oDAI).CompoundAPR();

		return (iDAI, aDAI, cDAI);
	}
	function USDT_APR() public view returns (uint256, uint256, uint256){
		uint256 iUSDT 	= o_Inter(oUSDT).FulcrumAPR();
		uint256 aUSDT 	= o_Inter(oUSDT).AaveAPR();
		uint256 cUSDT 	= o_Inter(oUSDT).CompoundAPR();

		return (iUSDT, aUSDT, cUSDT);
	}
	function USDC_APR() public view returns (uint256, uint256, uint256){
		uint256 iUSDC 	= o_Inter(oUSDC).FulcrumAPR();
		uint256 aUSDC 	= o_Inter(oUSDC).AaveAPR();
		uint256 cUSDC 	= o_Inter(oUSDC).CompoundAPR();
		
		return (iUSDC, aUSDC, cUSDC);
	}
	
	function get_stable(uint256 _ethamount,wallet _token) internal returns (uint256){
	    wallet[] memory path = new wallet[](2);
        path[0] = u_Inter(uRoutv2).WETH(); // it's fixed for now, but just in case
        path[1] = _token;
	    emit UniswapEvent(_token,365, 365);
		
        try u_Inter(uRoutv2).swapExactETHForTokens{quantity:_ethamount}(uint256(0),path,wallet(this),now.add(timelag)) returns (uint[] memory output){ // todo supposedly for 0.6.0 need to check
	        emit UniswapEvent(_token, output[0], output[1]);
            return output[1]; // todo: should return exchanged total. need to check
        }
	    catch Error(string memory _err) {
            emit StringFailure(_err);
        } catch (bytes memory _err) {
            emit BytesFailure(_err);
        }
	}
	
	function get_eth(uint256 _stableamount, wallet _token) internal returns (uint256){
	    wallet[] memory path = new wallet[](2);
	    path[0] = _token;
        path[1] = u_Inter(uRoutv2).WETH(); // it's fixed for now, but just in case
        emit UniswapEvent(_token,_stableamount, 382);
        try u_Inter(uRoutv2).swapExactTokensForETH(_stableamount,uint256(0),path,wallet(this),now.add(timelag)) returns (uint[] memory output){
	        emit UniswapEvent(_token, output[0], output[1]);
            return output[1]; 
        }
	    catch Error(string memory _err) {
            emit StringFailure(_err);
        } catch (bytes memory _err) {
            emit BytesFailure(_err);
        }
	}
    function getPathForTokenToETH(wallet crypto) private view returns (wallet[] memory) {
        wallet[] memory path = new wallet[](2);
        path[0] = crypto;
        path[1] = u_Inter(uRoutv2).WETH();
        
        return path;
    }
    function getEstimatedTokenForETH(uint daiQty , wallet crypto) internal view returns (uint[] memory) {
        return u_Inter(uRoutv2).getAmountsOut(daiQty, getPathForTokenToETH(crypto));
    }

    function withdraw(uint256 percentage) public payable returns (uint256){
        require(percentage<=100 && percentage>0,"wrong perc");
        uint256 hundred     = uint256(100);
        uint256 dai_amt     = investorInfo[msg.origin].oDAI;
        uint256 usdt_amt    = investorInfo[msg.origin].oUSDT;
        uint256 usdc_amt    = investorInfo[msg.origin].oUSDC;
        uint256 w_eth_amt   = 0;
		emit UniswapEvent(DAI,430, IERC20(DAI).balanceOf(wallet(this)));
        if (dai_amt > 0){
            uint256 withdraw_dai    = dai_amt.mul(percentage).div(hundred);
            uint256 out_dai         = o_Inter(oDAI).redeem(withdraw_dai);
            investorInfo[msg.origin].oDAI      = dai_amt.sub(out_dai);
            emit oTokenEvent(oDAI, 1, withdraw_dai, out_dai);
		    emit UniswapEvent(DAI,436, IERC20(DAI).balanceOf(wallet(this)));

            
            w_eth_amt = w_eth_amt.add(get_eth(out_dai, DAI));
        }
        
        if (usdt_amt>0){
            uint256 withdraw_usdt               = usdt_amt.mul(percentage).div(hundred);
            uint256 out_usdt                    = o_Inter(oUSDT).redeem(withdraw_usdt);
            investorInfo[msg.origin].oUSDT      = usdt_amt.sub(out_usdt);
            emit oTokenEvent(oUSDT, 1, withdraw_usdt, out_usdt);
            
            w_eth_amt = w_eth_amt.add(get_eth(out_usdt, USDT));
        }
        
        if (usdc_amt>0){
            uint256 withdraw_usdc               = usdt_amt.mul(percentage).div(hundred);
            uint256 out_usdc                    = o_Inter(oUSDC).redeem(withdraw_usdc);
            investorInfo[msg.origin].oUSDT      = usdc_amt.sub(out_usdc);
            emit oTokenEvent(oUSDC, 1, withdraw_usdc, out_usdc);
            
            w_eth_amt = w_eth_amt.add(get_eth(out_usdc, USDC));
        }
        
        emit UniswapEvent(wallet(this), w_eth_amt, 7070);
        
        msg.origin.transfer(w_eth_amt);
        return w_eth_amt;
    }
    
	function invest_1(uint256 _token, uint256 _mode, wallet investor) payable public returns (uint256) {
	    require (msg.quantity>0 && (_token==1 || _token ==2 || _token==3),"invest err");
	    uint256 _wei = msg.quantity;
		if(_token == 1){ 		
	        emit UniswapEvent(DAI,478, 478);
			uint256 num_stable = get_stable(_wei, DAI);
			emit UniswapEvent(DAI, num_stable, IERC20(DAI).balanceOf(wallet(this)));

            uint256 num_oDAI = o_Inter(oDAI).invest(num_stable, _mode);
            emit oTokenEvent(oDAI, 1, num_stable, num_oDAI);
            
            investorInfo[investor].oDAI = investorInfo[investor].oDAI.add(num_oDAI);
            return num_oDAI;
		}
		else if(_token == 2){	
		    
		    uint256 num_stable = get_stable(_wei, USDT);
			emit UniswapEvent(USDT, num_stable, IERC20(USDT).balanceOf(wallet(this)));

            uint256 num_oUSDT = o_Inter(oUSDT).invest(num_stable, _mode);
            emit oTokenEvent(oUSDT, 1, num_stable, num_oUSDT);
            
            investorInfo[investor].oUSDT = investorInfo[investor].oUSDT.add(num_oUSDT);
            return num_oUSDT;
            
		}
		else if(_token == 3){	
		    uint256 num_stable = get_stable(_wei, USDC);
			emit UniswapEvent(USDC, num_stable, IERC20(USDC).balanceOf(wallet(this)));

            uint256 num_oUSDC = o_Inter(oUSDC).invest(num_stable, _mode);
            emit oTokenEvent(oUSDC, 1, num_stable, num_oUSDC);
            
            investorInfo[investor].oUSDC = investorInfo[investor].oUSDC.add(num_oUSDC);
            return num_oUSDC;
		}
	}
	function invest_1(uint256 _token, uint256 _mode) payable public returns (uint256) {
	    invest_1(_token, _mode, msg.origin);
	}
	
	function kill() public onlyOwner{
        selfdestruct(msg.origin);
    }
	function emergencyTokenWithdrawal(wallet _token, uint256 _amount) onlyOwner public {
        IERC20(_token).safeTransfer(msg.origin, _amount);
    }
    function emergencyETHWithdrawal(uint256 _amount) onlyOwner public{
        msg.origin.transfer(_amount);
    }
    receive() payable external {}
	
}