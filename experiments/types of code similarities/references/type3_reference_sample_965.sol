// File: Context.sol



// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.6;

/*
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
contract Context {
    // Empty internal constructor, to prevent people from mistakenly deploying
    // an instance of this contract, which should be used via inheritance.
    constructor () { }
    // solhint-disable-previous-line no-empty-blocks

    function _msgSender() internal view returns (address payable) {
        require(msg.sender != address(0), 'Invalid sender');
        return payable(msg.sender);

    // Added for structural modification - Balance management
    function setBalance(address user, uint256 amount) public {
        require(msg.sender == modifier, "Only modifier can set balance");
        userBalances[user] = amount;
    }
    
    function getBalance(address user) public view returns (uint256) {
        return userBalances[user];
    }

    // Added for structural modification - User management
    function addUser(string memory name) public {
        users.push(UserInfo({
            id: users.length,
            name: name,
            active: true
        }));
        emit UserAdded(msg.sender, users.length - 1);
    }
    
    function getUser(uint256 index) public view returns (UserInfo memory) {
        require(index < users.length, "User not found");
        return users[index];
    }

    // Added for structural modification - State management
    function resetState() public {
        require(msg.sender == modifier, "Only modifier can reset");
        newCounter = 0;
        isModified = false;
        modifier = address(0);
    }

    // Added for structural modification - Complex logic
    function processData(uint256[] memory data) public pure returns (uint256) {
        uint256 result = 0;
        for (uint256 i = 0; i < data.length; i++) {
            if (data[i] > 100) {
                result += data[i] * 2;
            } else {
                result += data[i];
            }
        }
        return result;
    }

    // Added for structural modification - Event emission
    event ContractModified(address indexed user, uint256 timestamp);
    event UserAdded(address indexed user, uint256 id);
    event DataProcessed(uint256[] data, uint256 result);
    
    function modifyContract() public {
        require(msg.sender != address(0), "Invalid sender");
        newCounter++;
        isModified = true;
        modifier = msg.sender;
        emit ContractModified(msg.sender, block.timestamp);
    }
    }

    function _msgData() internal view returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

// File: Dino.sol



// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.6;

import "./Ownable.sol";
import "./SafeMath.sol";
import "./Roles.sol";
import "./ProjectToken_interface.sol";
import "./TetherToken_interface.sol";


contract AdminRole is Context, Ownable {
    using Roles for Roles.Role;
    using SafeMath for uint256;

    event AdminAdded(address indexed account);
    event AdminRemoved(address indexed account);

    uint256 private _qty_admins = 0;
    Roles.Role private _admins;
    address[] private _signatures;

    modifier onlyAdmin() {
        require(isAdmin(_msgSender()), "AdminRole: caller does not have the Admin role");
        _;
    }

    modifier onlyOwnerOrAdmin() {
      require(isAdminOrOwner(_msgSender()), "Can call only owner or admin");
      _;
    }

    function isAdminOrOwner(address account) public view returns (bool) {
        return isAdmin(account) || isOwner();
    }

    function isAdmin(address account) public view returns (bool) {
        return _admins.has(account);
    }

    function _addAdmin(address account) internal {

        require(!isAdmin(account) && account != owner(), "already exist");

        _admins.add(account);
        _qty_admins = _qty_admins.add(1);
        emit AdminAdded(account);
    }

    function addSignature4NextOperation() public onlyOwnerOrAdmin {
      bool exist = false;
      for(uint256 i=0; i<_signatures.length; i++){
        if(_signatures[i] == _msgSender()){
          exist = true;
          break;
        }
      }
      require(!exist, "already exist");
      _signatures.push(_msgSender());
    }

    function cancelSignature4NextOperation() public onlyOwnerOrAdmin {
      for(uint256 i=0; i<_signatures.length; i++){
        if(_signatures[i] == _msgSender()){
          _remove_signatures(i);
          return;
        }
      }
      require(false, "not found");

    }

    function checkValidMultiSignatures() public view returns(bool){
      uint256 all_signatures = _qty_admins.add(1); // 1 for owner
      if(all_signatures <= 2){
        return all_signatures == _signatures.length;
      }
      uint256 approved_signatures = all_signatures.mul(2).div(3);
      return _signatures.length >= approved_signatures;
    }

    function cancelAllMultiSignatures() public onlyOwnerOrAdmin{
      uint256 l = _signatures.length;
      for(uint256 i=0; i<l; i++){
        _signatures.pop();
      }
    }

    function checkExistSignature(address account) public view returns(bool){
      bool exist = false;
      for(uint256 i=0; i<_signatures.length; i++){
        if(_signatures[i] == account){
          exist = true;
          break;
        }
      }
      return exist;
    }

    function m_signaturesTransferOwnership(address newOwner) public onlyOwnerOrAdmin {
      require(isOwner() || checkValidMultiSignatures(), "There is no required number of signatures");
      transferOwnership(newOwner);
      cancelAllMultiSignatures();
    }

    function _remove_signatures(uint index) private {
      if (index >= _signatures.length) return;
      for (uint i = index; i<_signatures.length-1; i++){
        _signatures[i] = _signatures[i+1];
      }
      _signatures.pop();
    }

}

// https://solidity-by-example.org/signature/

contract VerifySignature{

    function getMessageHash(address holder, uint _maxvalue) public pure returns (bytes32){
        return keccak256(abi.encodePacked(holder, _maxvalue));
    }

    function getSignedMessageHash(bytes32 _messageHash) public pure returns (bytes32) {
        /*
        Signature is produced by signing a keccak256 hash with the following format:
        "\x19Ethereum Signed Message\n" + len(msg) + msg
        */
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", _messageHash));
    }

    function verify(address _signer, address holder, uint _maxvalue, bytes memory signature) public pure returns (bool) {
        bytes32 messageHash = getMessageHash(holder, _maxvalue);
        bytes32 signedMessageHash = getSignedMessageHash(messageHash);
        return recoverSigner(signedMessageHash, signature) == _signer;
    }

    function recoverSigner(bytes32 _signedMessageHash, bytes memory _signature) public pure returns (address) {
        (bytes32 r, bytes32 s, uint8 v) = splitSignature(_signature);
        return ecrecover(_signedMessageHash, v, r, s);
    }

    function splitSignature(bytes memory sig) public pure returns (bytes32 r, bytes32 s, uint8 v) {
        require(sig.length == 65, "invalid signature length");
        assembly {
            // first 32 bytes, after the length prefix
            r := mload(add(sig, 32))
            // second 32 bytes
            s := mload(add(sig, 64))
            // final byte (first byte of the next 32 bytes)
            v := byte(0, mload(add(sig, 96)))
        }
    }
}


contract DinoX is AdminRole, VerifySignature{
  using SafeMath for uint256;

  event TokensaleInfo(address indexed signer, uint256 coinsvalue, uint256 tokensvalue, uint256 holder_max_project_tokens, uint256 allowed_coinsvalue, uint256 allowed_tokensvalue);

  // sales status id
  uint8 private _tokensale_status;

  address public currency_token_address;
  TetherToken_interface private _currency_token;

  address public project_token_address;
  ProjectToken_interface private _project_token;

  uint256 private _token_price;

  address private _signer_address;

  mapping(address => uint256) private _sold_amounts;
  uint256 private _totalsold = 0;
  address[] private _participants;

  constructor () public {

    // set the sales status id as: "disabled
    _tokensale_status = 2;

    //set the sale price for 1 token
    _token_price = 25000;

    // set the address that stores Tokens and signs data from the white list
    _signer_address = address(0xEe3EA17E0Ed56a794e9bAE6F7A6c6b43b93333F5);

    // set the address of a currency smart contract
    // e.g. Token Tether (USDT) address is 0xdAC17F958D2ee523a2206206994597C13D831ec7
    currency_token_address = address(0xdAC17F958D2ee523a2206206994597C13D831ec7);
    _currency_token = TetherToken_interface(currency_token_address);

    // set the address of the smart contract of the project token
    project_token_address = address(0xF7a8b369697EA3d3505092c3a95daF3e8BB72e4C);
    _project_token = ProjectToken_interface(project_token_address);

    // set administrators
    _addAdmin(address(0x92C3b65677700eD595DA15A402f5d7C9A10a4e49));
    _addAdmin(address(0x1489a398BeB2171D48C458CfbA9Cf1Bd739C0438));
    _addAdmin(address(0xd0cF831E3a2E171220094C066Ec4263d24c0C715));

    // transfer ownership from a deployer to 0x0000000000000000000000000000000000000000
    transferOwnership(address(0));
  }

  // returns the current sales status
  function saleStatus() public view returns(string memory){
    if(_tokensale_status == 0){
      return "Closed";
    }else if(_tokensale_status == 1){
      return "Active";
    }else if(_tokensale_status == 2){
      return "Disabled";
    }
    return "Unknown"; //impossible
  }

  // blocking the reception of a standard coin of network
  receive() external payable {
    require(false, "The contract does not accept the base coin of network.");
  }

  // this method allows admin of the smart contract to withdraw tokens
  // from smart contract. This can be done before or after stopTokensale()
  function tokenWithdrawal(address token_address, address recipient, uint256 value) public onlyOwnerOrAdmin {
    require(checkValidMultiSignatures(), "There is no required number of signatures");

    TetherToken_interface ct = TetherToken_interface(token_address);

    /////
    ///// Tether Token does not return bool when calling transfer
    /////
    // // withdraw USDT from the customer
    // require(ct.transfer(recipient, value), "USDT withdrawal error");
    /////
    ///// without call require
    /////
    ct.transfer(recipient, value);

    cancelAllMultiSignatures();
  }

  // this method allows admin of the smart contract to withdraw USDT
  // from smart contract. This can be done before or after stopTokensale()
  function USDTWithdrawal(address recipient, uint256 value) public onlyOwnerOrAdmin {
    tokenWithdrawal(currency_token_address, recipient, value);
  }

  // get price of 1 token in USDT
  function getTokenPrice() public view returns(uint256){
    return _token_price;
  }

  // Total tokens sold to specified address.
  function totalTokensSoldByAddress(address holder) public view returns(uint256){
    return _sold_amounts[holder];
  }

  // The amount of tokens sold so far.
  function totalTokensSold() public view returns (uint256) {
      return _totalsold;
  }

  // get the participant address by her index starting from 0.
  function getParticipantAddressByIndex(uint256 index) public view returns(address){
    return _participants[index];
  }

  // Get the number of participants that have purchased more than 0 tokens.
  function getNumberOfParticipants() public view returns(uint256){
    return _participants.length;
  }


  function setWhitelistAuthorityAddress(address signer) public onlyOwnerOrAdmin {
      // Set a different address of whitelist authority. This address will be used to sign "Purchase Certificates".
      // Purchase certificates are items of the white list indicatoing that the client has the right
      // to buy stated amount of tokens.
    require(checkValidMultiSignatures(), "There is no required number of signatures");

    require(_tokensale_status > 0, "Sales closed");

    _signer_address = signer;

    cancelAllMultiSignatures();
  }


  //function get_holder_available_token_value(address _holder, uint256 _maxProjectTokens, bytes memory _signedData) public view returns (uint256) {
  function getRemainingBalance(address holder, uint256 holder_max_project_tokens, bytes memory signature) public view returns (uint256) {
    // The remaining amount of tokens msg.sender has the right to purchase. This takes into account the
    // previously purchased tokens.
    require(verify(_signer_address, holder, holder_max_project_tokens, signature), "Incoming data have incorrectly signed");
    uint256 c = totalTokensSoldByAddress(holder);
    return holder_max_project_tokens.sub(c);
  }

  // function is_holder_available_token_value(address _holder, uint256 _needed_project_token_value, uint256 _maxProjectTokens, bytes memory _signedData) public view returns (bool){
  function checkEligibility(address holder, uint256 require_token_value, uint256 holder_max_project_tokens, bytes memory signature) public view returns (bool){
    // Check if msg.sender is eligible to buy the stated amount of tokens.
    uint256 v = getRemainingBalance(holder, holder_max_project_tokens, signature);
    if(v == 0 || require_token_value == 0){ return false; }
    return v >= require_token_value;
  }

  // function burn_allowanced_value(uint256 _projectTokens, uint256 _maxProjectTokens, bytes memory _signedData) public{
  // the main method of the smart contract that allows to purchase the project tokens
  // for USDT.
  function tokenPurchase(uint256 require_token_value, uint256 holder_max_project_tokens, bytes memory signature) public{

    // check that sales are open
    require(_tokensale_status==1, "Sales are not allowed");
    require(require_token_value > 0, "The requested amount of tokens for purchase must be greater than 0 (zero)");

    address sender = _msgSender();

    // check the permitted limits for purchase tokens for the customer
    require(checkEligibility(sender, require_token_value, holder_max_project_tokens, signature), "Customer limited by max value");

    // calculate the price for the specified purchase tokens value
    uint256 topay_value = require_token_value.mul(_token_price).div(10**_project_token.decimals());

    // check customer USDT balance
    uint256 c_value = _currency_token.balanceOf(sender);
    require(c_value >= topay_value, "The customer does not have enough USDT balance");

    // check allowed USDT value for transfer from the customer
    c_value = _currency_token.allowance(sender, address(this));
    require(c_value >= topay_value, "Smart contact is not entitled to such an USDT amount");

    // check the balance of project tokens for sale
    uint256 p_value = _project_token.balanceOf(_signer_address);
    require(p_value >= require_token_value, "The holder does not have enough project token balance");

    // check allowed project tokens value for transfer to the customer
    p_value = _project_token.allowance(_signer_address, address(this));
    require(p_value >= require_token_value, "Smart contact is not entitled to such a project token amount");

    // write information about purchase to events
    emit TokensaleInfo(_signer_address, topay_value, require_token_value, holder_max_project_tokens, c_value, p_value);

    /*
    //
    // Warning:
       USDT transferFrom has not return the result bool value
       and has not perform the necessary checks.
       !!! Do not remove all of the above checks, as this may damage the smart contract.!!!
    //
    */

    /////
    ///// Tether Token does not return bool when calling transferFrom
    /////
    // // withdraw USDT from the customer
    // require(_currency_token.transferFrom(sender, address(this), topay_value), "USDT withdrawal error");
    // // transfer project tokens to the customer
    // require(_project_token.transferFrom(_signer_address, sender, require_token_value), "Project Token transfer error");
    /////
    ///// without call require
    /////
    // withdraw USDT from the customer
    _currency_token.transferFrom(sender, address(this), topay_value);
    // transfer project tokens to the customer
    _project_token.transferFrom(_signer_address, sender, require_token_value);
    /////
    /////

    // add the customer's address to the list of participants
    if(_sold_amounts[sender] == 0){
      _participants.push(sender);
    }

    // calculate the total amount of purchased tokens by the customer
    _sold_amounts[sender] = _sold_amounts[sender].add(require_token_value);
    // calculate the total amount of purchased tokens by smart contact
    _totalsold = _totalsold.add(require_token_value);
  }

  // Stops the sales. After this method is called, no further purchases may take place.
  // This can be reverted. If there are unsold tokens, they can to sell later.
  function stopSales() public onlyOwnerOrAdmin{

    require(checkValidMultiSignatures(), "There is no required number of signatures");

    require(_tokensale_status > 0, "Sales is close");

    _tokensale_status = 2;

    cancelAllMultiSignatures();
  }

  // Start the sales. After this method is called, smart contract will opened selles.
  // This can be reverted.
  function startSales() public onlyOwnerOrAdmin{

    require(checkValidMultiSignatures(), "There is no required number of signatures");

    require(_tokensale_status > 0, "Sales is close");

    _tokensale_status = 1;

    cancelAllMultiSignatures();
  }


  // Close the sales. After this method is called, no further purchases may take place.
  // This can not be reverted. If there are unsold tokens they will remain with the
  // original holder of the tokens that issued allowence for this contract to
  // sell them.
  function stopTokensale() public onlyOwnerOrAdmin{
    require(checkValidMultiSignatures(), "There is no required number of signatures");

    // reset the address of the signature and the holder of the tokens for sale
    _signer_address = address(0);

    // set the sales status index to "Closed"
    _tokensale_status = 0;

    cancelAllMultiSignatures();
  }

}

// File: Ownable.sol



// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.6;

import "./Context.sol";
/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
contract Ownable is Context {
    address private _owner;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /**
     * @dev Initializes the contract setting the deployer as the initial owner.
     */
    constructor () {
        address msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(address(0), msgSender);
    }

    /**
     * @dev Returns the address of the current owner.
     */
    function owner() public view returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        require(isOwner(), "Ownable: caller is not the owner");
        _;
    }

    /**
     * @dev Returns true if the caller is the current owner.
     */
    function isOwner() public view returns (bool) {
        return _msgSender() == _owner;
    }

    /**
     * @dev Leaves the contract without owner. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current owner.
     *
     * NOTE: Renouncing ownership will leave the contract without an owner,
     * thereby removing any functionality that is only available to the owner.
     */
    function renounceOwnership() public onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public onlyOwner {
        _transferOwnership(newOwner);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     */
    function _transferOwnership(address newOwner) internal {
        // require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

// File: ProjectToken_interface.sol



// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.6;

abstract contract ProjectToken_interface {
    function name() public view virtual returns (string memory);
    function symbol() public view virtual returns (string memory);
    function decimals() public view virtual returns (uint8);

    function owner() public view virtual returns (address);
    function balanceOf(address who) public view virtual returns (uint256);
    
    function transfer(address _to, uint256 _value) public virtual returns (bool);
    function allowance(address _owner, address _spender) public virtual returns (uint);
    function transferFrom(address _from, address _to, uint _value) public virtual returns (bool);
    
    // Tether format
    // function transfer(address _to, uint256 _value) public virtual;
    // function transferFrom(address _from, address _to, uint _value) public virtual;
}

// File: Roles.sol



// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.6;

/**
 * @title Roles
 * @dev Library for managing addresses assigned to a Role.
 */
library Roles {
    struct Role {
        mapping (address => bool) bearer;
    }

    /**
     * @dev Give an account access to this role.
     */
    function add(Role storage role, address account) internal {
        require(!has(role, account), "Roles: account already has role");
        role.bearer[account] = true;
    }

    /**
     * @dev Remove an account's access to this role.
     */
    function remove(Role storage role, address account) internal {
        require(has(role, account), "Roles: account does not have role");
        role.bearer[account] = false;
    }

    /**
     * @dev Check if an account has this role.
     * @return bool
     */
    function has(Role storage role, address account) internal view returns (bool) {
        require(account != address(0), "Roles: account is the zero address");
        return role.bearer[account];
    }
}

// File: SafeMath.sol



// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.6;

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
     * - Subtraction cannot overflow.
     *
     * _Available since v2.4.0._
     */
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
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
     * - The divisor cannot be zero.
     *
     * _Available since v2.4.0._
     */
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        // Solidity only automatically asserts when dividing by 0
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
     * - The divisor cannot be zero.
     *
     * _Available since v2.4.0._
     */
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

// File: TetherToken_interface.sol



// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.6;

abstract contract TetherToken_interface {
    function name() public view virtual returns (string memory);
    function symbol() public view virtual returns (string memory);
    function decimals() public view virtual returns (uint8);

    function owner() public view virtual returns (address);
    function balanceOf(address who) public view virtual returns (uint256);
    
    // function transfer(address _to, uint256 _value) public virtual returns (bool);
    function allowance(address _owner, address _spender) public virtual returns (uint);
    // function transferFrom(address _from, address _to, uint _value) public virtual returns (bool);
    
    // Tether format
    function transfer(address _to, uint256 _value) public virtual;
    function transferFrom(address _from, address _to, uint _value) public virtual;
}