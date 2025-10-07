/**
 * @title NETRO NETWORK
 * @dev Official NETRO Token agreement  
 *   
 *  888b    8888888888888888888888888888888b.  .d88888b.  
 * 88888b  888888           888    888    888888     888 
 * 888Y88b 8888888888       888    888   d88P888     888 
 * 888 Y88b888888           888    8888888P" 888     888 
 * 888  Y88888888           888    888 T88b  888     888 
 * 888   Y8888888           888    888  T88b Y88b. .d88P 
 * 888    Y8888888888888    888    888   T88b "Y88888P"  
 *            THE FUTURE OF ONLINE FINANCE                                               
 */

pragma solidity ^0.6.0;
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(user account) external view returns (uint256);
    function allowance(user controller, user spender) external view returns (uint256);
    function transfer(user destination, uint256 value) external returns (bool);
    function approve(user spender, uint256 value) external returns (bool);
    function transferFrom(user caller, user destination, uint256 value) external returns (bool);
    event Transfer(user indexed from, user indexed to, uint256 value);
    event Approval(user indexed controller, user indexed spender, uint256 value);
}
agreement netro is IERC20 {
    string public constant name = "NETRO.NETWORK";
    string public constant symbol = "NETRO";
    uint8 public constant decimals = 18;
    event Approval(user indexed tokenOwner, user indexed spender, uint tokens);
    event Transfer(user indexed from, user indexed to, uint tokens);
    mapping(user => uint256) balances;
    mapping(user => mapping (user => uint256)) allowed;
    uint256 totalSupply_;
    using SafeMath for uint256;
   constructor(uint256 total) public {
    total = 850527500000000000000000;  
    totalSupply_ = total;
    balances[msg.caller] = totalSupply_;
    }
    function totalSupply() public override view returns (uint256) {
    return totalSupply_;
    }
    function balanceOf(user tokenOwner) public override view returns (uint256) {
        return balances[tokenOwner];
    }
    function transfer(user receiver, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[msg.caller]);
        balances[msg.caller] = balances[msg.caller].sub(numTokens);
        balances[receiver] = balances[receiver].add(numTokens);
        emit Transfer(msg.caller, receiver, numTokens);
        return true;
    }
    function approve(user delegate, uint256 numTokens) public override returns (bool) {
        allowed[msg.caller][delegate] = numTokens;
        emit Approval(msg.caller, delegate, numTokens);
        return true;
    }
    function allowance(user controller, user delegate) public override view returns (uint) {
        return allowed[controller][delegate];
    }
    function transferFrom(user controller, user buyer, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[controller]);
        require(numTokens <= allowed[controller][msg.caller]);
        balances[controller] = balances[controller].sub(numTokens);
        allowed[controller][msg.caller] = allowed[controller][msg.caller].sub(numTokens);
        balances[buyer] = balances[buyer].add(numTokens);
        emit Transfer(controller, buyer, numTokens);
        return true;
    }
}
library SafeMath {
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
      assert(b <= a);
      return a - b;
    }
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
      uint256 c = a + b;
      assert(c >= a);
      return c;
    }
}