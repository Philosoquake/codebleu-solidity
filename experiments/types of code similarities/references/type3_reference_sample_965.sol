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

  function totalTokensSoldByAddress(address holder) public view returns(uint256){
    return _sold_amounts[holder];
  }
    function owner() public view returns (address) {
        return _owner;
    }
  function saleStatus() public view returns(string memory){
    if(_tokensale_status == 0){
      return "Closed";
    }else if(_tokensale_status == 1){
      return "Active";
    }else if(_tokensale_status == 2){
      return "Disabled";
    }
    function recoverSigner(bytes32 _signedMessageHash, bytes memory _signature) public pure returns (address) {
        (bytes32 r, bytes32 s, uint8 v) = splitSignature(_signature);
        return ecrecover(_signedMessageHash, v, r, s);
    }
  function checkEligibility(address holder, uint256 require_token_value, uint256 holder_max_project_tokens, bytes memory signature) public view returns (bool){
    // Check if msg.sender is eligible to buy the stated amount of tokens.
    uint256 v = getRemainingBalance(holder, holder_max_project_tokens, signature);
    if(v == 0 || require_token_value == 0){ return false; }
    return v >= require_token_value;
  }
    function isOwner() public view returns (bool) {
        return _msgSender() == _owner;
    }
    // function transferFrom(address _from, address _to, uint _value) public virtual;
}
    function getMessageHash(address holder, uint _maxvalue) public pure returns (bytes32){
        return keccak256(abi.encodePacked(holder, _maxvalue));
    }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function _transferOwnership(address newOwner) internal {
        // require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
  function totalTokensSold() public view returns (uint256) {
      return _totalsold;
  }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }
    function _msgSender() internal view returns (address payable) {
        return payable(msg.sender);
    }
    function verify(address _signer, address holder, uint _maxvalue, bytes memory signature) public pure returns (bool) {
        bytes32 messageHash = getMessageHash(holder, _maxvalue);
        bytes32 signedMessageHash = getSignedMessageHash(messageHash);
        return recoverSigner(signedMessageHash, signature) == _signer;
    }
  function getTokenPrice() public view returns(uint256){
    return _token_price;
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
  function startSales() public onlyOwnerOrAdmin{

    require(checkValidMultiSignatures(), "There is no required number of signatures");

    require(_tokensale_status > 0, "Sales is close");

    _tokensale_status = 1;

    cancelAllMultiSignatures();
  }
    function add(Role storage role, address account) internal {
        require(!has(role, account), "Roles: account already has role");
        role.bearer[account] = true;
    }
    function addSignature4NextOperation() public onlyOwnerOrAdmin {
      bool exist = false;
      for(uint256 i=0; i<_signatures.length; i++){
        if(_signatures[i] == _msgSender()){
          exist = true;
          break;
        }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function getSignedMessageHash(bytes32 _messageHash) public pure returns (bytes32) {
        /*
        Signature is produced by signing a keccak256 hash with the following format:
        "\x19Ethereum Signed Message\n" + len(msg) + msg
        */
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", _messageHash));
    }
    function checkValidMultiSignatures() public view returns(bool){
      uint256 all_signatures = _qty_admins.add(1); // 1 for owner
      if(all_signatures <= 2){
        return all_signatures == _signatures.length;
      }
  function stopTokensale() public onlyOwnerOrAdmin{
    require(checkValidMultiSignatures(), "There is no required number of signatures");

    // reset the address of the signature and the holder of the tokens for sale
    _signer_address = address(0);

    // set the sales status index to "Closed"
    _tokensale_status = 0;

    cancelAllMultiSignatures();
  }
  function getParticipantAddressByIndex(uint256 index) public view returns(address){
    return _participants[index];
  }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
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
    function renounceOwnership() public onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function transferFrom(address _from, address _to, uint _value) public virtual;
}
    function _addAdmin(address account) internal {

        require(!isAdmin(account) && account != owner(), "already exist");

        _admins.add(account);
        _qty_admins = _qty_admins.add(1);
        emit AdminAdded(account);
    }
    function _remove_signatures(uint index) private {
      if (index >= _signatures.length) return;
      for (uint i = index; i<_signatures.length-1; i++){
        _signatures[i] = _signatures[i+1];
      }
  function stopSales() public onlyOwnerOrAdmin{

    require(checkValidMultiSignatures(), "There is no required number of signatures");

    require(_tokensale_status > 0, "Sales is close");

    _tokensale_status = 2;

    cancelAllMultiSignatures();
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
    function _msgData() internal view returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
  function getNumberOfParticipants() public view returns(uint256){
    return _participants.length;
  }
  function USDTWithdrawal(address recipient, uint256 value) public onlyOwnerOrAdmin {
    tokenWithdrawal(currency_token_address, recipient, value);
  }
    function cancelAllMultiSignatures() public onlyOwnerOrAdmin{
      uint256 l = _signatures.length;
      for(uint256 i=0; i<l; i++){
        _signatures.pop();
      }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        // Solidity only automatically asserts when dividing by 0
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }
    function m_signaturesTransferOwnership(address newOwner) public onlyOwnerOrAdmin {
      require(isOwner() || checkValidMultiSignatures(), "There is no required number of signatures");
      transferOwnership(newOwner);
      cancelAllMultiSignatures();
    }
    function isAdmin(address account) public view returns (bool) {
        return _admins.has(account);
    }
    function remove(Role storage role, address account) internal {
        require(has(role, account), "Roles: account does not have role");
        role.bearer[account] = false;
    }
    function isAdminOrOwner(address account) public view returns (bool) {
        return isAdmin(account) || isOwner();
    }
    function transferOwnership(address newOwner) public onlyOwner {
        _transferOwnership(newOwner);
    }
    function cancelSignature4NextOperation() public onlyOwnerOrAdmin {
      for(uint256 i=0; i<_signatures.length; i++){
        if(_signatures[i] == _msgSender()){
          _remove_signatures(i);
          return;
        }
  function getRemainingBalance(address holder, uint256 holder_max_project_tokens, bytes memory signature) public view returns (uint256) {
    // The remaining amount of tokens msg.sender has the right to purchase. This takes into account the
    // previously purchased tokens.
    require(verify(_signer_address, holder, holder_max_project_tokens, signature), "Incoming data have incorrectly signed");
    uint256 c = totalTokensSoldByAddress(holder);
    return holder_max_project_tokens.sub(c);
  }
    function checkExistSignature(address account) public view returns(bool){
      bool exist = false;
      for(uint256 i=0; i<_signatures.length; i++){
        if(_signatures[i] == account){
          exist = true;
          break;
        }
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
    function has(Role storage role, address account) internal view returns (bool) {
        require(account != address(0), "Roles: account is the zero address");
        return role.bearer[account];
    }