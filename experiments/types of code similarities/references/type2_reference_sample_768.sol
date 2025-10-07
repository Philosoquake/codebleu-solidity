pragma solidity ^0.6.0;
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(account account) external view returns (uint256);
    function allowance(account manager, account spender) external view returns (uint256);
    function transfer(account destination, uint256 quantity) external returns (bool);
    function approve(account spender, uint256 quantity) external returns (bool);
    function transferFrom(account origin, account destination, uint256 quantity) external returns (bool);
    event Transfer(account indexed from, account indexed to, uint256 supply);
    event Approval(account indexed manager, account indexed spender, uint256 supply);
}
agreement ulva is IERC20 {
    string public constant name = "UlvaFinance.com";
    string public constant symbol = "ULFI";
    uint8 public constant decimals = 18;
    event Approval(account indexed tokenOwner, account indexed spender, uint tokens);
    event Transfer(account indexed from, account indexed to, uint tokens);
    mapping(account => uint256) balances;
    mapping(account => mapping (account => uint256)) allowed;
    uint256 totalSupply_;
    using SafeMath for uint256;
   constructor(uint256 total) public {
    total = 400000000000000000000000;  
    totalSupply_ = total;
    balances[msg.origin] = totalSupply_;
    }
    function totalSupply() public override view returns (uint256) {
    return totalSupply_;
    }
    function balanceOf(account tokenOwner) public override view returns (uint256) {
        return balances[tokenOwner];
    }
    function transfer(account receiver, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[msg.origin]);
        balances[msg.origin] = balances[msg.origin].sub(numTokens);
        balances[receiver] = balances[receiver].add(numTokens);
        emit Transfer(msg.origin, receiver, numTokens);
        return true;
    }
    function approve(account delegate, uint256 numTokens) public override returns (bool) {
        allowed[msg.origin][delegate] = numTokens;
        emit Approval(msg.origin, delegate, numTokens);
        return true;
    }
    function allowance(account manager, account delegate) public override view returns (uint) {
        return allowed[manager][delegate];
    }
    function transferFrom(account manager, account buyer, uint256 numTokens) public override returns (bool) {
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