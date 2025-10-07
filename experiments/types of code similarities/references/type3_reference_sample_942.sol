// File: ERC20_base.sol



// SPDX-License-Identifier: WHO GIVES A FUCK ANYWAY??

pragma solidity ^0.6.6;
 import "./STVKE_lib.sol";

contract ERC20_base is Context {

    using SafeMath for uint256;
    using Address for address;


    struct FEES {
    uint256  _burnOnTX;
    uint256  _feeOnTX;
    address  _feeDest;
    }
    FEES private Fees;
    

    struct BURNMINT {
    bool  _burnable;
    bool  _mintable;
    uint256 _cappedSupply;
    }
    BURNMINT private BurnMint;

    struct GOV {
    address  _owner;
    bool  _basicGovernance;
    uint256  _noTransferTimeLock;  //transfers KO before this time
    }
    GOV private Gov;
    
    
    
    mapping (address => uint256) private _balances;
    mapping (address => mapping (address => uint256)) private _allowances;

    uint256 private _totalSupply;
    string private _name;
    string private _symbol;
    uint8 private _decimals;

//Events

    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    event Log(string log);
    
//ERC20 MODIFIERS
    modifier onlyOwner() {
        require(Gov._owner == msg.sender, "onlyOwner");
        _;
    }


//Constructor
    /**
     * @dev Sets the values for {name} and {symbol}, initializes {decimals} with
     * a default value of 18.
     *
     * To select a different value for {decimals}, use {_setupDecimals}.
     *
     * All three of these values are immutable: they can only be set once during
     * construction.
     */
    constructor(string memory name, string memory symbol, uint8 decimals, 
                uint256 supply, address mintDest,
                uint256 BurnMintGov, uint256 burnOnTX,
                uint256 cappedSupply,
                uint256 feeOnTX, address feeDest,
                uint256 noTransferTimeLock,
                address owner) public {
        
        
        //ERC20
        _name = name;
        _symbol = symbol;
        _decimals = decimals;
        
        //FEES
              
        Fees._feeOnTX = feeOnTX; //base 10000
        Fees._feeDest = feeDest;
        if(feeOnTX >  0){require(feeDest != address(0), "fee cannot be sent to 0x0");}
        
        
        //BURN-MINT-GOV
        
        //BurnMintGov = 000, 001, 101...
        uint256 _remainder;
        if(BurnMintGov >= 100){ 
            BurnMint._burnable = true;
            _remainder = BurnMintGov.sub(100);
        }

        
        if(BurnMintGov >= 10){ 
            BurnMint._mintable = true;
            _remainder = BurnMintGov.sub(10);
        }

        if(BurnMintGov >= 1){ Gov._basicGovernance = true;}


        Fees._burnOnTX = burnOnTX; //base 10000, 0.01% = 1
        if(!BurnMint._burnable){Fees._burnOnTX = 0;} //avoid users to create non burnable tokens with a burnOnTX
        

        BurnMint._cappedSupply = cappedSupply;
  
        //GOV
        Gov._owner = owner;
        Gov._noTransferTimeLock = noTransferTimeLock.add(block.timestamp);
        
        //mints!!
        if(mintDest == address(0)){mintDest = msg.sender;}
        
        //low level mint for token creation
        require(mintDest != address(0), "ERC20: mint to the zero address");
        _totalSupply = _totalSupply.add(supply);
        _balances[mintDest] = _balances[mintDest].add(supply);
        emit Transfer(address(0), mintDest, supply); //minted event.
    }

//Public Functions
    /**
     * @dev Returns the name of the token.
     */
    function mint(uint256 amount) external virtual onlyOwner {
        require(BurnMint._mintable, "token NOT mintable");
        require(_totalSupply.add(amount) <= BurnMint._cappedSupply || BurnMint._cappedSupply == 0);
        require(_msgSender() != address(0), "ERC20: mint to the zero address");
        
        _mint(_msgSender(), amount);
    }
    function decimals() public view returns (uint8) {
        return _decimals;
    }
function viewFeeDest() public view returns(address){
    return Fees._feeDest;
}
    function increaseAllowance(address spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }
    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function transfer(address recipient, uint256 amount) public virtual returns (bool) {
        _transfer(_msgSender(), recipient, amount);
        return true;
    }
    function approve(address spender, uint256 amount) external returns (bool);

}
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function name() public view returns (string memory) {
        return _name;
    }
function viewIfBurnable() public view returns(bool) {
    return BurnMint._burnable;   
}
    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }
    function _burn(address account, uint256 amount) internal virtual {
        require(BurnMint._burnable, "token NOT burnable");
        
        require(account != address(0), "ERC20: burn from the zero address");

        _beforeTokenTransfer(account, address(0), amount);

        _balances[account] = _balances[account].sub(amount, "ERC20: burn amount exceeds balance");
        _totalSupply = _totalSupply.sub(amount);
        emit Transfer(account, address(0), amount);
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }
    function totalSupply() public view  returns (uint256) {
        return _totalSupply;
    }
    function _functionCallWithValue(address target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-contract");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ value: weiValue }(data);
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
    function transferFrom(address sender, address recipient, uint256 amount) public virtual returns (bool) {
        _transfer(sender, recipient, amount);
        _approve(sender, _msgSender(), _allowances[sender][_msgSender()].sub(amount, "ERC20: transfer amount exceeds allowance"));
        return true;
    }
    function functionCall(address target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }
    function _transfer(address sender, address recipient, uint256 amount) internal virtual {
        require(sender != address(0), "ERC20: transfer from the zero address");
        require(recipient != address(0), "ERC20: transfer to the zero address");

        require(block.timestamp > Gov._noTransferTimeLock, "Transfers blocked for the moment");
        _beforeTokenTransfer(sender, recipient, amount);
        
        uint256 _fee = 0; uint256 _burnFee = 0;
        
        if(Fees._feeOnTX > 0){
            _fee = amount.mul(Fees._feeOnTX).div(10000);
            _balances[sender] = _balances[sender].sub(_fee, "ERC20: transfer amount exceeds balance");
            _balances[Fees._feeDest] = _balances[Fees._feeDest].add(_fee);
            emit Transfer(sender,Fees._feeDest,_fee);
        }
function revokeMinting() public onlyOwner {
    require(BurnMint._mintable, "Minting not enabled");
    BurnMint._mintable = false;
}
    function decreaseAllowance(address spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, "ERC20: decreased allowance below zero"));
        return true;
    }
function setOwnerShip(address _address) public onlyOwner {
    require(Gov._basicGovernance, "Basic governance not enabled");
    require(Gov._owner != address(0));
    Gov._owner = _address;
}
function viewBurnOnTX() public view returns(uint256){
    return Fees._burnOnTX;
}
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function isContract(address account) internal view returns (bool) {
        // According to EIP-1052, 0x0 is the value returned for not-yet created accounts
        // and 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470 is returned
        // for accounts without code, i.e. `keccak256('')`
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }
    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value, string memory errorMessage) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        return _functionCallWithValue(target, data, value, errorMessage);
    }
function revokeOwnerShip() public onlyOwner {
    require(Gov._basicGovernance, "Basic governance not enabled");
    Gov._owner = address(0);
}
    function _msgSender() internal view virtual returns (address payable) {
        return msg.sender;
    }
    function _mint(address account, uint256 amount) internal virtual {
        require(BurnMint._mintable, "token NOT mintable");
        require(account != address(0), "ERC20: mint to the zero address");

        _beforeTokenTransfer(address(0), account, amount);

        _totalSupply = _totalSupply.add(amount);
        _balances[account] = _balances[account].add(amount);
        emit Transfer(address(0), account, amount);
    }
function setFeeDest(address feeDest) external onlyOwner {
    require(Gov._basicGovernance, "Basic governance not enabled");
    Fees._feeDest = feeDest;
}
function setFee(uint256 _newFee) public onlyOwner{
    require(_newFee <= 2000, "Max Fee capped at 20%");
    require(Gov._basicGovernance, "Basic governance not enabled");
    Fees._feeOnTX = _newFee;
}
function viewFeeOnTX() public view returns(uint256){
    return Fees._feeOnTX;
}
    function _beforeTokenTransfer(address from, address to, uint256 amount) internal virtual returns(uint256 netAmount) {
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-value
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
function setBurnFee(uint256 _newFee) public onlyOwner {
    require(_newFee <= 2000, "Max burnFee capped at 20%");
    require(Gov._basicGovernance, "Basic governance not enabled");
    Fees._burnOnTX = _newFee;
}
function viewIfMintable() public view returns(bool) {
    return BurnMint._mintable;
}
function viewOwner() public view returns(address) {
    return Gov._owner;
}
    function symbol() public view returns (string memory) {
        return _symbol;
    }
    function allowance(address owner, address spender) public view virtual returns (uint256) {
        return _allowances[owner][spender];
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }
    function _approve(address owner, address spender, uint256 amount) internal virtual {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }
    function approve(address spender, uint256 amount) public virtual returns (bool) {
        _approve(_msgSender(), spender, amount);
        return true;
    }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }
function viewCappedSupply() public view returns(uint256) {
    return BurnMint._cappedSupply;
}
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }