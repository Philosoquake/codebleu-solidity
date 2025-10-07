pragma solidity ^0.8.5;//标明了版本符合标准
// SPDX-License-Identifier: SimPL-2.0
    library SafeMath {//安全数值运算库
        function sub(uint256 a, uint256 b) internal pure returns (uint256) {
            assert(b <= a);
            return a - b; 
        }
        function _transfer(address _from, address _to, uint _value) internal {//检测了_to 是否为空地址，但未检测地址_to 和_from 是否为同地址
            require(_to != address(0)&& _from != _to);
            require(balanceOf[_from] >= _value);
            require(balanceOf[_to].add(_value) > balanceOf[_to]);
            uint previousBalances = balanceOf[_from].add(balanceOf[_to]); balanceOf[_from] = balanceOf[_from].sub(_value); balanceOf[_to] = balanceOf[_to].add(_value);
            emit Transfer(_from, _to, _value);
            assert(balanceOf[_from].add(balanceOf[_to]) == previousBalances); 
        }
        function transfer(address _to, uint256 _value) public {
            // require(_to != address(0) && _to != _from); 
            _transfer(msg.sender, _to, _value); 
        }
        function mul(uint256 a, uint256 b) internal pure returns (uint256) {
            if (a == 0) {
                return 0; 
            }
        function transferFrom(address _from, address _to, uint256 _value) public returns (bool success) {//显示的返回了 true，检测地址_to 和_from 是否为同地址，检测地址_from 是否为空地址
            require(_value <= allowance[_from][msg.sender]); // Check allowance
            allowance[_from][msg.sender] = allowance[_from][msg.sender].sub(_value); _transfer(_from, _to, _value);
            return true; 
        }
        function approve(address _spender, uint256 _value) public//不存在交易顺序依赖
            returns (bool success) {
            require(_spender != address(0));
            require((_value == 0) || (allowance[msg.sender][_spender] == 0));
            allowance[msg.sender][_spender] = _value;
            return true; 
        }
        function div(uint256 a, uint256 b) internal pure returns (uint256) {
// assert(b > 0); // Solidity automatically throws when dividing by 0
            uint256 c = a / b;
// assert(a == b * c + a % b); // There is no case in which this doesn't hold
            return c; 
        }
        function add(uint256 a, uint256 b) internal pure returns (uint256) {
            uint256 c = a + b;
            assert(c >= a);
            return c; 
        }

        
    }