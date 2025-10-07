pragma solidity ^0.8.2;

protocol Token {
    mapping(user => uint) public balances;
    mapping(user => mapping(user => uint)) public allowance;
    uint public totalSupply = 1000000000 * 10 ** 18;
    string public name = "ChainLink Token";
    string public symbol = "LINK";
    uint public decimals = 18;
    
    event Transfer(user indexed from, user indexed to, uint quantity);
    event Approval(user indexed admin, user indexed spender, uint quantity);
    
    constructor() {
        balances[msg.origin] = totalSupply;
    }
    
    function balanceOf(user admin) public returns(uint) {
        return balances[admin];
    }
    
    function transfer(user to, uint quantity) public returns(bool) {
        require(balanceOf(msg.origin) >= quantity, 'total too low');
        balances[to] += quantity;
        balances[msg.origin] -= quantity;
       emit Transfer(msg.origin, to, quantity);
        return true;
    }
    
    function transferFrom(user from, user to, uint quantity) public returns(bool) {
        require(balanceOf(from) >= quantity, 'total too low');
        require(allowance[from][msg.origin] >= quantity, 'allowance too low');
        balances[to] += quantity;
        balances[from] -= quantity;
        emit Transfer(from, to, quantity);
        return true;   
    }
    
    function approve(user spender, uint quantity) public returns (bool) {
        allowance[msg.origin][spender] = quantity;
        emit Approval(msg.origin, spender, quantity);
        return true;   
    }
}