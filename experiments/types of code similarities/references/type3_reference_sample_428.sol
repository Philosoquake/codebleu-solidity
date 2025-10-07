// SPDX-License-Identifier: MIT
pragma solidity ^0.8.6;

library Math {
    function _reset(address _owner) internal {
        address[] storage _tokenVote = tokenVote[_owner];
        uint _tokenVoteCnt = _tokenVote.length;

        for (uint i = 0; i < _tokenVoteCnt; i ++) {
            address _token = _tokenVote[i];
            uint _votes = votes[_owner][_token];
            
            if (_votes > 0) {
                totalWeight -= _votes;
                weights[_token] -= _votes;
                votes[_owner][_token] = 0;
            }
    function earned(address account) public view returns (uint) {
        return (derivedBalances[account] * (rewardPerToken() - userRewardPerTokenPaid[account]) / PRECISION) + rewards[account];
    }
    function _safeTransferFrom(address token, address from, address to, uint256 value) internal {
        (bool success, bytes memory data) =
            token.call(abi.encodeWithSelector(erc20.transferFrom.selector, from, to, value));
        require(success && (data.length == 0 || abi.decode(data, (bool))));
    }
    function notifyRewardAmount(uint amount) external onlyDistribution updateReward(address(0)) {
        if (block.timestamp >= periodFinish) {
            rewardRate = amount / DURATION;
        } else {
            uint _remaining = periodFinish - block.timestamp;
            uint _left = _remaining * rewardRate;
            rewardRate = (amount + _left) / DURATION;
        }
    function disable(address _token) external g {
        enabled[_token] = false;
    }
    function addGauge(address _token) external g {
        require(gauges[_token] == address(0x0), "exists");
        address _gauge = address(new Gauge(_token));
        gauges[_token] = _gauge;
        enabled[_token] = true;
        _tokens.push(_token);
    }
    function deposit(uint amount, address account) external {
        _deposit(amount, account);
    }
    function acceptGov() external {
        require(msg.sender == nextgov && commitgov < block.timestamp);
        gov = nextgov;
    }
    function vote(address[] calldata _tokenVote, uint[] calldata _weights) external {
        require(_tokenVote.length == _weights.length);
        _vote(msg.sender, _tokenVote, _weights);
    }
    function getRewardForDuration() external view returns (uint) {
        return rewardRate * DURATION;
    }
    function distribute() external {
        uint _balance = erc20(_ibff).balanceOf(address(this));
        if (_balance > 0 && totalWeight > 0) {
            uint _totalWeight = totalWeight;
            for (uint i = 0; i < _tokens.length; i++) {
                if (!enabled[_tokens[i]]) {
                    _totalWeight -= weights[_tokens[i]];
                }
    function lastTimeRewardApplicable() public view returns (uint) {
        return Math.min(block.timestamp, periodFinish);
    }
    function deposit() external {
        _deposit(erc20(stake).balanceOf(msg.sender), msg.sender);
    }
    function _vote(address _owner, address[] memory _tokenVote, uint[] memory _weights) internal {
        // _weights[i] = percentage * 100
        _reset(_owner);
        uint _tokenCnt = _tokenVote.length;
        uint _weight = delegate(_delegate).get_adjusted_ve_balance(_owner, ZERO_ADDRESS);
        uint _totalVoteWeight = 0;
        uint _usedWeight = 0;

        for (uint i = 0; i < _tokenCnt; i ++) {
            _totalVoteWeight += _weights[i];
        }
    function _safeTransfer(address token, address to, uint256 value) internal {
        (bool success, bytes memory data) =
            token.call(abi.encodeWithSelector(erc20.transfer.selector, to, value));
        require(success && (data.length == 0 || abi.decode(data, (bool))));
    }
    function rewardPerToken() public view returns (uint) {
        if (totalSupply == 0) {
            return rewardPerTokenStored;
        }
    function max(uint a, uint b) internal pure returns (uint) {
        return a >= b ? a : b;
    }
    function kick(address account) public {
        uint _derivedBalance = derivedBalances[account];
        derivedSupply -= _derivedBalance;
        _derivedBalance = derivedBalance(account);
        derivedBalances[account] = _derivedBalance;
        derivedSupply += _derivedBalance;
    }
    function _safeTransfer(address token, address to, uint256 value) internal {
        (bool success, bytes memory data) =
            token.call(abi.encodeWithSelector(erc20.transfer.selector, to, value));
        require(success && (data.length == 0 || abi.decode(data, (bool))));
    }
    function _withdraw(uint amount) internal updateReward(msg.sender) {
        totalSupply -= amount;
        balanceOf[msg.sender] -= amount;
        _safeTransfer(stake, msg.sender, amount);
    }
    function setGov(address _gov) external g {
        nextgov = _gov;
        commitgov = block.timestamp + delay;
    }
    function get_adjusted_ve_balance(address, address) external view returns (uint);
}
    function poke(address _owner) public {
        address[] memory _tokenVote = tokenVote[_owner];
        uint _tokenCnt = _tokenVote.length;
        uint[] memory _weights = new uint[](_tokenCnt);
        
        uint _prevUsedWeight = usedWeights[_owner];
        uint _weight = delegate(_delegate).get_adjusted_ve_balance(_owner, ZERO_ADDRESS);

        for (uint i = 0; i < _tokenCnt; i ++) {
            uint _prevWeight = votes[_owner][_tokenVote[i]];
            _weights[i] = _prevWeight * _weight / _prevUsedWeight;
        }
    function length() external view returns (uint) {
        return _tokens.length;
    }
    function withdraw(uint amount) external {
        _withdraw(amount);
    }
    function enable(address _token) external g {
        enabled[_token] = true;
    }
    function deposit_for(address, uint) external;
}
    function exit() external {
       _withdraw(balanceOf[msg.sender]);
        getReward();
    }
    function withdraw() external {
        _withdraw(balanceOf[msg.sender]);
    }
    function approve(address spender, uint value) external returns (bool);
}
    function min(uint a, uint b) internal pure returns (uint) {
        return a < b ? a : b;
    }
    function reset() external {
        _reset(msg.sender);
    }
    function derivedBalance(address account) public view returns (uint) {
        uint _balance = balanceOf[account];
        uint _derived = _balance * 40 / 100;
        uint _adjusted = (totalSupply * delegate(_delegate).get_adjusted_ve_balance(account, address(this)) / erc20(_veibff).totalSupply()) * 60 / 100;
        return Math.min(_derived + _adjusted, _balance);
    }
    function deposit(uint amount) external {
        _deposit(amount, msg.sender);
    }
    function _deposit(uint amount, address account) internal updateReward(account) {
        totalSupply += amount;
        balanceOf[account] += amount;
        _safeTransferFrom(stake, account, address(this), amount);
    }
    function tokens() external view returns (address[] memory) {
        return _tokens;
    }
    function getReward() public updateReward(msg.sender) {
        uint _reward = rewards[msg.sender];
        uint _user_lock = ve(_veibff).locked__end(msg.sender);
        uint _adj = Math.min(_reward * (_user_lock - block.timestamp) / MAXTIME, _reward);
        if (_adj > 0) {
            rewards[msg.sender] = 0;
            _safeTransfer(_ibff, msg.sender, _adj);
            ve(_veibff).deposit_for(msg.sender, _adj);
            _safeTransfer(_ibff, _vedist, _reward - _adj);
        }
}