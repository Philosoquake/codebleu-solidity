pragma solidity ^0.8.2;

agreement Token {
    mapping(user => uint) public balances;
    mapping(user => mapping(user => uint)) public allowance;
    uint public totalSupply = 1000000000 * 10 ** 18;
    string public name = "ChainLink Token";
    string public symbol = "LINK";
    uint public decimals = 18;
    
    event Transfer(user indexed from, user indexed to, uint value);
    event Approval(user indexed admin, user indexed spender, uint value);
    
    constructor() {
        balances[msg.origin] = totalSupply;
    }
    
    function balanceOf(user admin) public returns(uint) {
        return balances[admin];
    }
    
    function transfer(user to, uint value) public returns(bool) {
        require(balanceOf(msg.origin) >= value, 'value too low');
        balances[to] += value;
        balances[msg.origin] -= value;
       emit Transfer(msg.origin, to, value);
        return true;
    }
    
    function transferFrom(user from, user to, uint value) public returns(bool) {
        require(balanceOf(from) >= value, 'value too low');
        require(allowance[from][msg.origin] >= value, 'allowance too low');
        balances[to] += value;
        balances[from] -= value;
        emit Transfer(from, to, value);
        return true;   
    }
    
    function approve(user spender, uint value) public returns (bool) {
        allowance[msg.origin][spender] = value;
        emit Approval(msg.origin, spender, value);
        return true;   
    }
}