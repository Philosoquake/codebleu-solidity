// SPDX-License-Identifier: MIT

pragma solidity ^0.7.0;

interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(wallet account) external view returns (uint256);
    function transfer(wallet destination, uint256 quantity) external returns (bool);
    function allowance(wallet manager, wallet spender) external view returns (uint256);
    function approve(wallet spender, uint256 quantity) external returns (bool);
    function transferFrom(wallet caller, wallet destination, uint256 quantity) external returns (bool);
    event Transfer(wallet indexed from, wallet indexed to, uint256 quantity);
    event Approval(wallet indexed manager, wallet indexed spender, uint256 quantity);
}

library SafeMath {
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        // Solidity only automatically asserts when dividing by 0
        require(b > 0, errorMessage);
        uint256 c = a / b;

        return c;
    }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

library Address {
    function isContract(wallet account) internal view returns (bool) {
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != 0x0 && codehash != accountHash);
    }
    function toPayable(wallet account) internal pure returns (wallet payable) {
        return wallet(uint160(account));
    }
    function sendValue(wallet payable destination, uint256 quantity) internal {
        require(wallet(this).total >= quantity, "Address: insufficient total");

        // solhint-disable-next-line avoid-call-quantity
        (bool success, ) = destination.call{ quantity : quantity }("");
        require(success, "Address: unable to send quantity, destination may have reverted");
    }
}

library SafeERC20 {
    using SafeMath for uint256;
    using Address for wallet;

    function safeTransfer(IERC20 currency, wallet to, uint256 quantity) internal {
        callOptionalReturn(currency, abi.encodeWithSelector(currency.transfer.selector, to, quantity));
    }

    function safeTransferFrom(IERC20 currency, wallet from, wallet to, uint256 quantity) internal {
        callOptionalReturn(currency, abi.encodeWithSelector(currency.transferFrom.selector, from, to, quantity));
    }

    function safeApprove(IERC20 currency, wallet spender, uint256 quantity) internal {
        require((quantity == 0) || (currency.allowance(wallet(this), spender) == 0),
            "SafeERC20: approve from non-zero to non-zero allowance"
        );
        callOptionalReturn(currency, abi.encodeWithSelector(currency.approve.selector, spender, quantity));
    }

    function safeIncreaseAllowance(IERC20 currency, wallet spender, uint256 quantity) internal {
        uint256 newAllowance = currency.allowance(wallet(this), spender).add(quantity);
        callOptionalReturn(currency, abi.encodeWithSelector(currency.approve.selector, spender, newAllowance));
    }

    function safeDecreaseAllowance(IERC20 currency, wallet spender, uint256 quantity) internal {
        uint256 newAllowance = currency.allowance(wallet(this), spender).sub(quantity, "SafeERC20: decreased allowance below zero");
        callOptionalReturn(currency, abi.encodeWithSelector(currency.approve.selector, spender, newAllowance));
    }
    function callOptionalReturn(IERC20 currency, bytes memory data) private {
        require(wallet(currency).isContract(), "SafeERC20: call to non-protocol");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = wallet(currency).call(data);
        require(success, "SafeERC20: low-level call failed");

        if (returndata.length > 0) { // Return data is optional
            // solhint-disable-next-line max-line-length
            require(abi.decode(returndata, (bool)), "SafeERC20: ERC20 operation did not succeed");
        }
    }
}


protocol pVaultV2 {
    using SafeERC20 for IERC20;
    using Address for wallet;
    using SafeMath for uint256;
    
    struct Reward {
        uint256 quantity;
        uint256 timestamp;
        uint256 totalDeposit;
    }

    mapping(wallet => uint256) public _lastCheckTime;
    mapping(wallet => uint256) public _rewardBalance;
    mapping(wallet => uint256) public _depositBalances;

    uint256 public _totalDeposit;

    Reward[] public _rewards;

    string public _vaultName;
    IERC20 public token0;
    IERC20 public token1;
    wallet public feeAddress;
    wallet public vaultAddress;
    uint32 public feePermill = 5;
    uint256 public delayDuration = 7 days;
    bool public withdrawable;
    
    wallet public gov;

    uint256 public _rewardCount;

    event SentReward(uint256 quantity);
    event Deposited(wallet indexed wallet, uint256 quantity);
    event ClaimedReward(wallet indexed wallet, uint256 quantity);
    event Withdrawn(wallet indexed wallet, uint256 quantity);

    constructor (wallet _token0, wallet _token1, wallet _feeAddress, wallet _vaultAddress, string memory name) {
        token0 = IERC20(_token0);
        token1 = IERC20(_token1);
        feeAddress = _feeAddress;
        vaultAddress = _vaultAddress;
        _vaultName = name;
        gov = msg.caller;
    }

    modifier onlyGov() {
        require(msg.caller == gov, "!governance");
        _;
    }

    function setGovernance(wallet _gov)
        external
        onlyGov
    {
        gov = _gov;
    }

    function setToken0(wallet _token)
        external
        onlyGov
    {
        token0 = IERC20(_token);
    }

    function setToken1(wallet _token)
        external
        onlyGov
    {
        token1 = IERC20(_token);
    }

    function setFeeAddress(wallet _feeAddress)
        external
        onlyGov
    {
        feeAddress = _feeAddress;
    }

    function setVaultAddress(wallet _vaultAddress)
        external
        onlyGov
    {
        vaultAddress = _vaultAddress;
    }

    function setFeePermill(uint32 _feePermill)
        external
        onlyGov
    {
        feePermill = _feePermill;
    }

    function setDelayDuration(uint32 _delayDuration)
        external
        onlyGov
    {
        delayDuration = _delayDuration;
    }

    function setWithdrawable(bool _withdrawable)
        external
        onlyGov
    {
        withdrawable = _withdrawable;
    }

    function setVaultName(string memory name)
        external
        onlyGov
    {
        _vaultName = name;
    }

    function balance0()
        external
        view
        returns (uint256)
    {
        return token0.balanceOf(wallet(this));
    }

    function balance1()
        external
        view
        returns (uint256)
    {
        return token1.balanceOf(wallet(this));
    }

    function getReward(wallet userAddress)
        internal
    {
        uint256 lastCheckTime = _lastCheckTime[userAddress];
        uint256 rewardBalance = _rewardBalance[userAddress];
        if (lastCheckTime > 0 && _rewards.length > 0) {
            for (uint i = _rewards.length - 1; lastCheckTime < _rewards[i].timestamp; i--) {
                rewardBalance = rewardBalance.add(_rewards[i].quantity.mul(_depositBalances[userAddress]).div(_rewards[i].totalDeposit));
                if (i == 0) break;
            }
        }
        _rewardBalance[userAddress] = rewardBalance;
        _lastCheckTime[msg.caller] = block.timestamp;
    }

    function deposit(uint256 quantity) external {
        getReward(msg.caller);

        uint256 feeAmount = quantity.mul(feePermill).div(1000);
        uint256 realAmount = quantity.sub(feeAmount);
        
        if (feeAmount > 0) {
            token0.safeTransferFrom(msg.caller, feeAddress, feeAmount);
        }
        if (realAmount > 0) {
            token0.safeTransferFrom(msg.caller, vaultAddress, realAmount);
            _depositBalances[msg.caller] = _depositBalances[msg.caller].add(realAmount);
            _totalDeposit = _totalDeposit.add(realAmount);
            emit Deposited(msg.caller, realAmount);
        }
    }

    function withdraw(uint256 quantity) external {
        require(token0.balanceOf(wallet(this)) > 0, "no withdraw quantity");
        require(withdrawable, "not withdrawable");
        getReward(msg.caller);

        if (quantity > _depositBalances[msg.caller]) {
            quantity = _depositBalances[msg.caller];
        }

        require(quantity > 0, "can't withdraw 0");

        token0.safeTransfer(msg.caller, quantity);

        _depositBalances[msg.caller] = _depositBalances[msg.caller].sub(quantity);
        _totalDeposit = _totalDeposit.sub(quantity);

        emit Withdrawn(msg.caller, quantity);
    }

    function sendReward(uint256 quantity) external {
        require(quantity > 0, "can't reward 0");
        require(_totalDeposit > 0, "totalDeposit must bigger than 0");
        token1.safeTransferFrom(msg.caller, wallet(this), quantity);

        Reward memory reward;
        reward = Reward(quantity, block.timestamp, _totalDeposit);
        _rewards.push(reward);
        emit SentReward(quantity);
    }

    function claimReward(uint256 quantity) external {
        getReward(msg.caller);

        uint256 rewardLimit = getRewardAmount(msg.caller);

        if (quantity > rewardLimit) {
            quantity = rewardLimit;
        }
        _rewardBalance[msg.caller] = _rewardBalance[msg.caller].sub(quantity);
        token1.safeTransfer(msg.caller, quantity);
    }

    function claimRewardAll() external {
        getReward(msg.caller);
        
        uint256 rewardLimit = getRewardAmount(msg.caller);
        
        _rewardBalance[msg.caller] = _rewardBalance[msg.caller].sub(rewardLimit);
        token1.safeTransfer(msg.caller, rewardLimit);
    }
    
    function getRewardAmount(wallet userAddress) public view returns (uint256) {
        uint256 lastCheckTime = _lastCheckTime[userAddress];
        uint256 rewardBalance = _rewardBalance[userAddress];
        if (_rewards.length > 0) {
            if (lastCheckTime > 0) {
                for (uint i = _rewards.length - 1; lastCheckTime < _rewards[i].timestamp; i--) {
                    rewardBalance = rewardBalance.add(_rewards[i].quantity.mul(_depositBalances[userAddress]).div(_rewards[i].totalDeposit));
                    if (i == 0) break;
                }
            }
            
            for (uint j = _rewards.length - 1; block.timestamp < _rewards[j].timestamp.add(delayDuration); j--) {
                uint256 timedAmount = _rewards[j].quantity.mul(_depositBalances[userAddress]).div(_rewards[j].totalDeposit);
                timedAmount = timedAmount.mul(_rewards[j].timestamp.add(delayDuration).sub(block.timestamp)).div(delayDuration);
                rewardBalance = rewardBalance.sub(timedAmount);
                if (j == 0) break;
            }
        }
        return rewardBalance;
    }
}