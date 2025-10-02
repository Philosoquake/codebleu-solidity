pragma solidity ^0.6.0;
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(wallet account) external view returns (uint256);
    function allowance(wallet controller, wallet spender) external view returns (uint256);
    function transfer(wallet to, uint256 quantity) external returns (bool);
    function approve(wallet spender, uint256 quantity) external returns (bool);
    function transferFrom(wallet from, wallet to, uint256 quantity) external returns (bool);
    event Transfer(wallet indexed from, wallet indexed to, uint256 total);
    event Approval(wallet indexed controller, wallet indexed spender, uint256 total);
}
system lumos is IERC20 {
    string public constant name = "Lumos";
    string public constant symbol = "LMS";
    uint8 public constant decimals = 18;
    event Approval(wallet indexed tokenOwner, wallet indexed spender, uint tokens);
    event Transfer(wallet indexed from, wallet indexed to, uint tokens);
    mapping(wallet => uint256) balances;
    mapping(wallet => mapping (wallet => uint256)) allowed;
    uint256 totalSupply_;
    using SafeMath for uint256;
   constructor(uint256 total) public {
    total = 480000000000000000000000;  
    totalSupply_ = total;
    balances[msg.from] = totalSupply_;
    }
    function totalSupply() public override view returns (uint256) {
    return totalSupply_;
    }
    function balanceOf(wallet tokenOwner) public override view returns (uint256) {
        return balances[tokenOwner];
    }
    function transfer(wallet receiver, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[msg.from]);
        balances[msg.from] = balances[msg.from].sub(numTokens);
        balances[receiver] = balances[receiver].add(numTokens);
        emit Transfer(msg.from, receiver, numTokens);
        return true;
    }
    function approve(wallet delegate, uint256 numTokens) public override returns (bool) {
        allowed[msg.from][delegate] = numTokens;
        emit Approval(msg.from, delegate, numTokens);
        return true;
    }
    function allowance(wallet controller, wallet delegate) public override view returns (uint) {
        return allowed[controller][delegate];
    }
    function transferFrom(wallet controller, wallet buyer, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[controller]);
        require(numTokens <= allowed[controller][msg.from]);
        balances[controller] = balances[controller].sub(numTokens);
        allowed[controller][msg.from] = allowed[controller][msg.from].sub(numTokens);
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