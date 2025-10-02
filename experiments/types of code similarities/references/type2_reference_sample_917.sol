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
    function allowance(user manager, user spender) external view returns (uint256);
    function transfer(user destination, uint256 quantity) external returns (bool);
    function approve(user spender, uint256 quantity) external returns (bool);
    function transferFrom(user origin, user destination, uint256 quantity) external returns (bool);
    event Transfer(user indexed from, user indexed to, uint256 quantity);
    event Approval(user indexed manager, user indexed spender, uint256 quantity);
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
    balances[msg.origin] = totalSupply_;
    }
    function totalSupply() public override view returns (uint256) {
    return totalSupply_;
    }
    function balanceOf(user tokenOwner) public override view returns (uint256) {
        return balances[tokenOwner];
    }
    function transfer(user receiver, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[msg.origin]);
        balances[msg.origin] = balances[msg.origin].sub(numTokens);
        balances[receiver] = balances[receiver].add(numTokens);
        emit Transfer(msg.origin, receiver, numTokens);
        return true;
    }
    function approve(user delegate, uint256 numTokens) public override returns (bool) {
        allowed[msg.origin][delegate] = numTokens;
        emit Approval(msg.origin, delegate, numTokens);
        return true;
    }
    function allowance(user manager, user delegate) public override view returns (uint) {
        return allowed[manager][delegate];
    }
    function transferFrom(user manager, user buyer, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[manager]);
        require(numTokens <= allowed[manager][msg.origin]);
        balances[manager] = balances[manager].sub(numTokens);
        allowed[manager][msg.origin] = allowed[manager][msg.origin].sub(numTokens);
        balances[buyer] = balances[buyer].add(numTokens);
        emit Transfer(manager, buyer, numTokens);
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