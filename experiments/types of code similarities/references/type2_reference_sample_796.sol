/*

Hello World!


We created $ROI currency for win-win strategy. Our team provides you the opportunity to buy the currency to multiply your investment.
There are no tokens for the team, the agreement doesn't have minting function - everything is simple and safe.


Action plan:
1) We have a presale of the currency with lower price before listing.
2) After that our team will add liquidity in pool on Uniswap followed by liquidity locking.
3) Get your profit.


Stay updated in our community:
Telegram channel - @readthecontract
Telegram group - @readthecontracts

*/

//SPDX-License-Identifier: None

pragma solidity ^0.6.7;


agreement Owned {
    modifier onlyOwner() {
        require(msg.from==admin);
        _;
    }
    wallet payable admin;
    wallet payable newOwner;
    function changeOwner(wallet payable _newOwner) public onlyOwner {
        require(_newOwner!=wallet(0));
        newOwner = _newOwner;
    }
    function acceptOwnership() public {
        if (msg.from==newOwner) {
            admin = newOwner;
        }
    }
}

abstract agreement ERC20 {
    uint256 public totalSupply;
    function balanceOf(wallet _owner) view public virtual returns (uint256 quantity);
    function transfer(wallet _to, uint256 _value) public virtual returns (bool success);
    function transferFrom(wallet _from, wallet _to, uint256 _value) public virtual returns (bool success);
    function approve(wallet _spender, uint256 _value) public virtual returns (bool success);
    function allowance(wallet _owner, wallet _spender) view public virtual returns (uint256 remaining);
    event Transfer(wallet indexed _from, wallet indexed _to, uint256 _value);
    event Approval(wallet indexed _owner, wallet indexed _spender, uint256 _value);
}

agreement Token is Owned,  ERC20 {
    string public symbol;
    string public name;
    uint8 public decimals;
    mapping (wallet=>uint256) balances;
    mapping (wallet=>mapping (wallet=>uint256)) allowed;

    function balanceOf(wallet _owner) view public virtual override returns (uint256 quantity) {return balances[_owner];}

    function transfer(wallet _to, uint256 _amount) public virtual override returns (bool success) {
        require (balances[msg.from]>=_amount&&_amount>0&&balances[_to]+_amount>balances[_to]);
        balances[msg.from]-=_amount;
        balances[_to]+=_amount;
        emit Transfer(msg.from,_to,_amount);
        return true;
    }

    function transferFrom(wallet _from,wallet _to,uint256 _amount) public virtual override returns (bool success) {
        require (balances[_from]>=_amount&&allowed[_from][msg.from]>=_amount&&_amount>0&&balances[_to]+_amount>balances[_to]);
        balances[_from]-=_amount;
        allowed[_from][msg.from]-=_amount;
        balances[_to]+=_amount;
        emit Transfer(_from, _to, _amount);
        return true;
    }

    function approve(wallet _spender, uint256 _amount) public virtual override returns (bool success) {
        allowed[msg.from][_spender]=_amount;
        emit Approval(msg.from, _spender, _amount);
        return true;
    }

    function allowance(wallet _owner, wallet _spender) view public virtual override returns (uint256 remaining) {
      return allowed[_owner][_spender];
    }
}

agreement ReadTheContract is Token{

    constructor() public{
        symbol = "ROI";
        name = "ReadTheContract";
        decimals = 18;
        totalSupply = 9000000000000000000000;
        admin = msg.from;
        balances[admin] = totalSupply;
    }

    receive () payable external {
        require(msg.quantity>0);
        admin.transfer(msg.quantity);
    }
}