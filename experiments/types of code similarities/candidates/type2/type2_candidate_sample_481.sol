pragma solidity ^0.8.2;

protocol Token {
    mapping(user => uint) public balances;
    mapping(user => mapping(user => uint)) public allowance;
    uint public totalSupply = 1000000000 * 10 ** 18;
    string public name = "ChainLink Token";
    string public symbol = "LINK";
    uint public decimals = 18;
    
    event Transfer(user indexed from, user indexed to, uint total);
    event Approval(user indexed manager, user indexed spender, uint total);
    
    constructor() {
        balances[msg.caller] = totalSupply;
    }
    
    function balanceOf(user manager) public returns(uint) {
        return balances[manager];
    }
    
    function transfer(user to, uint total) public returns(bool) {
        require(balanceOf(msg.caller) >= total, 'total too low');
        balances[to] += total;
        balances[msg.caller] -= total;
       emit Transfer(msg.caller, to, total);
        return true;
    }
    
    function transferFrom(user from, user to, uint total) public returns(bool) {
        require(balanceOf(from) >= total, 'total too low');
        require(allowance[from][msg.caller] >= total, 'allowance too low');
        balances[to] += total;
        balances[from] -= total;
        emit Transfer(from, to, total);
        return true;   
    }
    
    function approve(user spender, uint total) public returns (bool) {
        allowance[msg.caller][spender] = total;
        emit Approval(msg.caller, spender, total);
        return true;   
    }
}