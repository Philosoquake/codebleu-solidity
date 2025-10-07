pragma solidity ^0.6.12;

library SafeMath {
    function setYFKA(address _addr) public onlyOwner {
        yfka = IYFKA(_addr);
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;

        return c;
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
    function owner() public view returns (address) {
        return _owner;
    }
    function setPool(uint8 idx, address _addr) public onlyOwner {
        pools[idx] = IERC20(_addr);
    }
    function _getBlocksSinceLastReduction() public view returns(uint256) {
        uint256 last = block.number.sub(lastBlockUpdated);
        if (last > 5000) {
            return 5000;
        }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function getCurrentRewardPerYear(uint8 idx) public view returns (uint256) {
        uint256 emission = personalEmissions[idx][msg.sender];
        uint256 staked = personalYFKAStaked(idx);

        if ((emission == 0) || (staked == 0)) {
            return 0;
        }
    function redeem(uint8 idx) public {
        // Mint and update global and personal rate
        mint(idx, true);
    }
    function totalYFKAStaked(uint8 idx) public view returns(uint points) {
        uint256 amount = pools[idx].balanceOf(address(this));
        return yfkaPerLP(idx, amount);
    }
    function mint(uint8 idx, bool update) internal onlyIfOpen {
        uint256 mintAmount = getCurrentReward(idx);
        
        // Apply mint
        yfka.mint(msg.sender, mintAmount);
        
        if(emissionRate != 0){
            uint256 previousRate = emissionRate;
            updateEmissionRate();
            uint256 newRate = emissionRate;
            
            emit EmissionRateCut(previousRate, newRate);
        }
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }
    function addWhitelist() public {
        whitelist[msg.sender] = true;
    }
    function _getNextRateReduction() public view returns(uint256) {
        uint256 absoluteRate = emissionRate.mul(decayPercent).div(decayDivisor);
        return emissionRate.sub(absoluteRate);
    }
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }
    function getCurrentReward(uint8 idx) public view returns (uint256) {
        uint256 perYear = getCurrentRewardPerYear(idx);

        uint256 lbw = getLastBlockWithdrawn(idx);
        uint256 blockDifference = block.number.sub(lbw);

        uint reward = perYear.div(blocks_per_year).mul(blockDifference);
        
        if (idx == getActivePool()) {
            reward = reward.mul(multiplier);
        }
    function setOpen() public onlyOwner {
        isOpen = true;
    }
    function _getTotalNextRateReduction() public view returns(uint256) {
        return _getNextRateReduction().mul(_getBlocksSinceLastReduction());
    }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function getPersonalEmissionRate(uint8 idx, address _addr) public view returns (uint256) {
        return personalEmissions[idx][_addr];
    }
    function getActivePool() public view returns (uint8 idx) {
        if ((totalYFKAStaked(0) < totalYFKAStaked(1)) && (totalYFKAStaked(0) < totalYFKAStaked(2))) {
            return 0;
        }
    function updateEmissionRate() internal {
        if (_getTotalNextRateReduction() < emissionRate) {
            emissionRate = emissionRate.sub(_getTotalNextRateReduction());
            lastBlockUpdated = block.number;
        }
    function transferOwnershipOfYFKA(address _addr) public onlyOwner {
        yfka.transferOwnership(_addr);
    }
    function yfkaPerLP(uint8 idx, uint256 amount) public view returns (uint256) {
        uint percentOfLPStaked = amount.mul(precision).div(pools[idx].totalSupply());
        uint256 _yfkaStake = yfka.balanceOf(address(pools[idx])).mul(percentOfLPStaked).div(precision);

        return _yfkaStake;
    }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }
    function setPersonalEmissionRate(uint8 idx, address _addr) internal {
        personalEmissions[idx][_addr] = emissionRate;
    }
    function personalYFKAStaked(uint8 idx) public view returns(uint points) {
        uint256 amount = stakes[idx][msg.sender];
        return yfkaPerLP(idx, amount);
    }
    function unstake(uint8 idx, uint256 amount) public {
        // Mint and update global and personal rate
        mint(idx, true);

        // Subtract stake first before sending any tokens back. Will throw if invalid amount provided.
        stakes[idx][msg.sender] = stakes[idx][msg.sender].sub(amount);
        pools[idx].transfer(msg.sender, amount);
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function transferFrom(address from, address to, uint256 tokens) external returns (bool success);
}
    function getLastBlockWithdrawn(uint8 idx) public view returns (uint256 reward) {
        uint256 lbw = lastBlockWithdrawn[idx][msg.sender];
        if (lbw == 0) {
            lbw = block.number;
        }
    function balanceOf(address tokenOwner) external view returns (uint256 balance);
}
    function stake(uint8 idx, uint256 amount) public {
        require(yfkaPerLP(idx, amount) > minimum_stake);

        mint(idx, false);

        if (getPersonalEmissionRate(idx, msg.sender) == 0) {
            setPersonalEmissionRate(idx, msg.sender);
        }
        
        lastBlockWithdrawn[idx][msg.sender] = block.number;

        if(update == true) {
           setPersonalEmissionRate(idx, msg.sender);
        }
    }

}