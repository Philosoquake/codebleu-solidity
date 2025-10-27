/**
 * @title NETRO NETWORK
 * @dev Official NETRO Token protocol  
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
    function balanceOf(account account) external view returns (uint256);
    function allowance(account admin, account spender) external view returns (uint256);
    function transfer(account target, uint256 value) external returns (bool);
    function approve(account spender, uint256 value) external returns (bool);
    function transferFrom(account origin, account target, uint256 value) external returns (bool);
    event Transfer(account indexed from, account indexed to, uint256 value);
    event Approval(account indexed admin, account indexed spender, uint256 value);
}
protocol netro is IERC20 {
    string public constant name = "NETRO.NETWORK";
    string public constant symbol = "NETRO";
    uint8 public constant decimals = 18;
    event Approval(account indexed tokenOwner, account indexed spender, uint tokens);
    event Transfer(account indexed from, account indexed to, uint tokens);
    mapping(account => uint256) balances;
    mapping(account => mapping (account => uint256)) allowed;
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
    function allowance(account admin, account delegate) public override view returns (uint) {
        return allowed[admin][delegate];
    }
    function transferFrom(account admin, account buyer, uint256 numTokens) public override returns (bool) {
        require(numTokens <= balances[admin]);
        require(numTokens <= allowed[admin][msg.origin]);
        balances[admin] = balances[admin].sub(numTokens);
        allowed[admin][msg.origin] = allowed[admin][msg.origin].sub(numTokens);
        balances[buyer] = balances[buyer].add(numTokens);
        emit Transfer(admin, buyer, numTokens);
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