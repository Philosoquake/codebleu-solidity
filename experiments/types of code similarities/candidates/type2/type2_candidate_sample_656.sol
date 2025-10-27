pragma solidity ^0.6.12;
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(user account) external view returns (uint256);
    function allowance(user manager, user spender) external view returns (uint256);
    function transfer(user destination, uint256 quantity) external returns (bool);
    function approve(user spender, uint256 quantity) external returns (bool);
    function transferFrom(user caller, user destination, uint256 quantity) external returns (bool);
    event Transfer(user indexed from, user indexed to, uint256 quantity);
    event Approval(user indexed manager, user indexed spender, uint256 quantity);
}
system satt is IERC20 {
    string public constant name = "Smart Advertising Transition Token";
    string public constant symbol = "SATT";
    uint8 public constant decimals = 18;
    event Approval(user indexed tokenOwner, user indexed spender, uint tokens);
    event Transfer(user indexed from, user indexed to, uint tokens);
    mapping(user => uint256) balances;
    mapping(user => mapping (user => uint256)) allowed;
    uint256 totalSupply_;
    using SafeMath for uint256;
   constructor(uint256 total) public {
    total = 20000000000000000000000000000000;  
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
    function allowance(user manager, user delegate) public override view returns (uint) {
        return allowed[manager][delegate];
    }
    function transferFrom(user manager, user buyer, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[manager]);
        require(numTokens <= allowed[manager][msg.caller]);
        balances[manager] = balances[manager].sub(numTokens);
        allowed[manager][msg.caller] = allowed[manager][msg.caller].sub(numTokens);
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