pragma solidity 0.6.12;
pragma experimental ABIEncoderV2;
struct StrategyParams {
    uint256 performanceFee;
    uint256 activation;
    uint256 debtRatio;
    uint256 minDebtPerHarvest;
    uint256 maxDebtPerHarvest;
    uint256 lastReport;
    uint256 totalDebt;
    uint256 totalGain;
    uint256 totalLoss;
}
interface IBaseFee {
    function basefee_global() external view returns (uint256);
}
interface IFarming {
    function massHarvest() external returns (uint256);
}
interface IStaking {
    function deposit(address tokenAddress, uint256 amount) external;
    function withdraw(address tokenAddress, uint256 amount) external;
    function emergencyWithdraw(address tokenAddress) external;
    function balanceOf(address user, address token)
        external
        view
        returns (uint256);
}
interface IUniV3 {
    struct ExactInputParams {
        bytes path;
        address recipient;
        uint256 deadline;
        uint256 amountIn;
        uint256 amountOutMinimum;
    }
    function exactInput(ExactInputParams calldata params)
        external
        payable
        returns (uint256 amountOut);
}
interface IUniswapV2Router02 {
    function swapExactTokensForTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external returns (uint256[] memory amounts);
    function getAmountsOut(uint256 amountIn, address[] calldata path)
        external
        view
        returns (uint256[] memory amounts);
}
library Address {
    function isContract(address account) internal view returns (bool) {
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }
    function functionCall(address target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value, string memory errorMessage) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        return _functionCallWithValue(target, data, value, errorMessage);
    }
    function _functionCallWithValue(address target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-contract");
        (bool success, bytes memory returndata) = target.call{ value: weiValue }(data);
        if (success) {
            return returndata;
        } else {
            if (returndata.length > 0) {
                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
            } else {
                revert(errorMessage);
            }
        }
    }
}
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
library Math {
    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a >= b ? a : b;
    }
    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }
    function average(uint256 a, uint256 b) internal pure returns (uint256) {
        return (a / 2) + (b / 2) + ((a % 2 + b % 2) / 2);
    }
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
interface HealthCheck {
    function check(
        uint256 profit,
        uint256 loss,
        uint256 debtPayment,
        uint256 debtOutstanding,
        uint256 totalDebt
    ) external view returns (bool);
}
library SafeERC20 {
    using SafeMath for uint256;
    using Address for address;
    function safeTransfer(IERC20 token, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transfer.selector, to, value));
    }
    function safeTransferFrom(IERC20 token, address from, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transferFrom.selector, from, to, value));
    }
    function safeApprove(IERC20 token, address spender, uint256 value) internal {
        require((value == 0) || (token.allowance(address(this), spender) == 0),
            "SafeERC20: approve from non-zero to non-zero allowance"
        );
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, value));
    }
    function safeIncreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 newAllowance = token.allowance(address(this), spender).add(value);
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
    }
    function safeDecreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 newAllowance = token.allowance(address(this), spender).sub(value, "SafeERC20: decreased allowance below zero");
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
    }
    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        bytes memory returndata = address(token).functionCall(data, "SafeERC20: low-level call failed");
        if (returndata.length > 0) {
            require(abi.decode(returndata, (bool)), "SafeERC20: ERC20 operation did not succeed");
        }
    }
}
interface VaultAPI is IERC20 {
    function name() external view returns (string calldata);
    function symbol() external view returns (string calldata);
    function decimals() external view returns (uint256);
    function apiVersion() external pure returns (string memory);
    function permit(
        address owner,
        address spender,
        uint256 amount,
        uint256 expiry,
        bytes calldata signature
    ) external returns (bool);
    function deposit() external returns (uint256);
    function deposit(uint256 amount) external returns (uint256);
    function deposit(uint256 amount, address recipient) external returns (uint256);
    function withdraw() external returns (uint256);
    function withdraw(uint256 maxShares) external returns (uint256);
    function withdraw(uint256 maxShares, address recipient) external returns (uint256);
    function token() external view returns (address);
    function strategies(address _strategy) external view returns (StrategyParams memory);
    function pricePerShare() external view returns (uint256);
    function totalAssets() external view returns (uint256);
    function depositLimit() external view returns (uint256);
    function maxAvailableShares() external view returns (uint256);
    function creditAvailable() external view returns (uint256);
    function debtOutstanding() external view returns (uint256);
    function expectedReturn() external view returns (uint256);
    function report(
        uint256 _gain,
        uint256 _loss,
        uint256 _debtPayment
    ) external returns (uint256);
    function revokeStrategy() external;
    function governance() external view returns (address);
    function management() external view returns (address);
    function guardian() external view returns (address);
}
abstract contract BaseStrategy {
    using SafeMath for uint256;
    using SafeERC20 for IERC20;
    string public metadataURI;
    bool public doHealthCheck;
    address public healthCheck;
    function apiVersion() public pure returns (string memory) {
        return "0.4.2";
    }
    function name() external view virtual returns (string memory);
    function delegatedAssets() external view virtual returns (uint256) {
        return 0;
    }
    VaultAPI public vault;
    address public strategist;
    address public rewards;
    address public keeper;
    IERC20 public want;
    event Harvested(uint256 profit, uint256 loss, uint256 debtPayment, uint256 debtOutstanding);
    event UpdatedStrategist(address newStrategist);
    event UpdatedKeeper(address newKeeper);
    event UpdatedRewards(address rewards);
    event UpdatedMinReportDelay(uint256 delay);
    event UpdatedMaxReportDelay(uint256 delay);
    event UpdatedProfitFactor(uint256 profitFactor);
    event UpdatedDebtThreshold(uint256 debtThreshold);
    event EmergencyExitEnabled();
    event UpdatedMetadataURI(string metadataURI);
    uint256 public minReportDelay;
    uint256 public maxReportDelay;
    uint256 public profitFactor;
    uint256 public debtThreshold;
    bool public emergencyExit;
    modifier onlyAuthorized() {
        require(msg.sender == strategist || msg.sender == governance(), "!authorized");
        _;
    }
    modifier onlyEmergencyAuthorized() {
        require(
            msg.sender == strategist || msg.sender == governance() || msg.sender == vault.guardian() || msg.sender == vault.management(),
            "!authorized"
        );
        _;
    }
    modifier onlyStrategist() {
        require(msg.sender == strategist, "!strategist");
        _;
    }
    modifier onlyGovernance() {
        require(msg.sender == governance(), "!authorized");
        _;
    }
    modifier onlyKeepers() {
        require(
            msg.sender == keeper ||
                msg.sender == strategist ||
                msg.sender == governance() ||
                msg.sender == vault.guardian() ||
                msg.sender == vault.management(),
            "!authorized"
        );
        _;
    }
    modifier onlyVaultManagers() {
        require(msg.sender == vault.management() || msg.sender == governance(), "!authorized");
        _;
    }
    constructor(address _vault) public {
        _initialize(_vault, msg.sender, msg.sender, msg.sender);
    }
    function _initialize(
        address _vault,
        address _strategist,
        address _rewards,
        address _keeper
    ) internal {
        require(address(want) == address(0), "Strategy already initialized");
        vault = VaultAPI(_vault);
        want = IERC20(vault.token());
        want.safeApprove(_vault, uint256(-1));
        strategist = _strategist;
        rewards = _rewards;
        keeper = _keeper;
        minReportDelay = 0;
        maxReportDelay = 86400;
        profitFactor = 100;
        debtThreshold = 0;
        vault.approve(rewards, uint256(-1));
    }
    function setHealthCheck(address _healthCheck) external onlyVaultManagers {
        healthCheck = _healthCheck;
    }
    function setDoHealthCheck(bool _doHealthCheck) external onlyVaultManagers {
        doHealthCheck = _doHealthCheck;
    }
    function setStrategist(address _strategist) external onlyAuthorized {
        require(_strategist != address(0));
        strategist = _strategist;
        emit UpdatedStrategist(_strategist);
    }
    function setKeeper(address _keeper) external onlyAuthorized {
        require(_keeper != address(0));
        keeper = _keeper;
        emit UpdatedKeeper(_keeper);
    }
    function setRewards(address _rewards) external onlyStrategist {
        require(_rewards != address(0));
        vault.approve(rewards, 0);
        rewards = _rewards;
        vault.approve(rewards, uint256(-1));
        emit UpdatedRewards(_rewards);
    }
    function setMinReportDelay(uint256 _delay) external onlyAuthorized {
        minReportDelay = _delay;
        emit UpdatedMinReportDelay(_delay);
    }
    function setMaxReportDelay(uint256 _delay) external onlyAuthorized {
        maxReportDelay = _delay;
        emit UpdatedMaxReportDelay(_delay);
    }
    function setProfitFactor(uint256 _profitFactor) external onlyAuthorized {
        profitFactor = _profitFactor;
        emit UpdatedProfitFactor(_profitFactor);
    }
    function setDebtThreshold(uint256 _debtThreshold) external onlyAuthorized {
        debtThreshold = _debtThreshold;
        emit UpdatedDebtThreshold(_debtThreshold);
    }
    function setMetadataURI(string calldata _metadataURI) external onlyAuthorized {
        metadataURI = _metadataURI;
        emit UpdatedMetadataURI(_metadataURI);
    }
    function governance() internal view returns (address) {
        return vault.governance();
    }
    function ethToWant(uint256 _amtInWei) public view virtual returns (uint256);
    function estimatedTotalAssets() public view virtual returns (uint256);
    function isActive() public view returns (bool) {
        return vault.strategies(address(this)).debtRatio > 0 || estimatedTotalAssets() > 0;
    }
    function prepareReturn(uint256 _debtOutstanding)
        internal
        virtual
        returns (
            uint256 _profit,
            uint256 _loss,
            uint256 _debtPayment
        );
    function adjustPosition(uint256 _debtOutstanding) internal virtual;
    function liquidatePosition(uint256 _amountNeeded) internal virtual returns (uint256 _liquidatedAmount, uint256 _loss);
    function liquidateAllPositions() internal virtual returns (uint256 _amountFreed);
    function tendTrigger(uint256 callCostInWei) public view virtual returns (bool) {
        uint256 callCost = ethToWant(callCostInWei);
        return false;
    }
    function tend() external onlyKeepers {
        adjustPosition(vault.debtOutstanding());
    }
    function harvestTrigger(uint256 callCostInWei) public view virtual returns (bool) {
        uint256 callCost = ethToWant(callCostInWei);
        StrategyParams memory params = vault.strategies(address(this));
        if (params.activation == 0) return false;
        if (block.timestamp.sub(params.lastReport) < minReportDelay) return false;
        if (block.timestamp.sub(params.lastReport) >= maxReportDelay) return true;
        uint256 outstanding = vault.debtOutstanding();
        if (outstanding > debtThreshold) return true;
        uint256 total = estimatedTotalAssets();
        if (total.add(debtThreshold) < params.totalDebt) return true;
        uint256 profit = 0;
        if (total > params.totalDebt) profit = total.sub(params.totalDebt);
        uint256 credit = vault.creditAvailable();
        return (profitFactor.mul(callCost) < credit.add(profit));
    }
    function harvest() external onlyKeepers {
        uint256 profit = 0;
        uint256 loss = 0;
        uint256 debtOutstanding = vault.debtOutstanding();
        uint256 debtPayment = 0;
        if (emergencyExit) {
            uint256 amountFreed = liquidateAllPositions();
            if (amountFreed < debtOutstanding) {
                loss = debtOutstanding.sub(amountFreed);
            } else if (amountFreed > debtOutstanding) {
                profit = amountFreed.sub(debtOutstanding);
            }
            debtPayment = debtOutstanding.sub(loss);
        } else {
            (profit, loss, debtPayment) = prepareReturn(debtOutstanding);
        }
        uint256 totalDebt = vault.strategies(address(this)).totalDebt;
        debtOutstanding = vault.report(profit, loss, debtPayment);
        adjustPosition(debtOutstanding);
        if (doHealthCheck && healthCheck != address(0)) {
            require(HealthCheck(healthCheck).check(profit, loss, debtPayment, debtOutstanding, totalDebt), "!healthcheck");
        } else {
            doHealthCheck = true;
        }
        emit Harvested(profit, loss, debtPayment, debtOutstanding);
    }
    function withdraw(uint256 _amountNeeded) external returns (uint256 _loss) {
        require(msg.sender == address(vault), "!vault");
        uint256 amountFreed;
        (amountFreed, _loss) = liquidatePosition(_amountNeeded);
        want.safeTransfer(msg.sender, amountFreed);
    }
    function prepareMigration(address _newStrategy) internal virtual;
    function migrate(address _newStrategy) external {
        require(msg.sender == address(vault));
        require(BaseStrategy(_newStrategy).vault() == vault);
        prepareMigration(_newStrategy);
        want.safeTransfer(_newStrategy, want.balanceOf(address(this)));
    }
    function setEmergencyExit() external onlyEmergencyAuthorized {
        emergencyExit = true;
        vault.revokeStrategy();
        emit EmergencyExitEnabled();
    }
    function protectedTokens() internal view virtual returns (address[] memory);
    function sweep(address _token) external onlyGovernance {
        require(_token != address(want), "!want");
        require(_token != address(vault), "!shares");
        address[] memory _protectedTokens = protectedTokens();
        for (uint256 i; i < _protectedTokens.length; i++) require(_token != _protectedTokens[i], "!protected");
        IERC20(_token).safeTransfer(governance(), IERC20(_token).balanceOf(address(this)));
    }
}
contract StrategyBarnDAOStaking is BaseStrategy {
    using SafeERC20 for IERC20;
    using Address for address;
    using SafeMath for uint256;
    address public staking;
    address public farmingContract;
    IERC20 public emissionToken;
    uint256 public sellCounter;
    uint256 public sellsPerEpoch;
    address public constant uniswapv3 =
        0xE592427A0AEce92De3Edee1F18E0157C05861564;
    address public constant sushiswapRouter =
        0xd9e1cE17f2641f24aE83637ab66a2cca9C378B9F;
    bool public sellOnSushi;
    uint24 public uniWantFee;
    uint256 public maxGasPrice;
    IERC20 public constant usdc =
        IERC20(0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48);
    IERC20 public constant weth =
        IERC20(0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2);
    string internal stratName;
    bool internal isOriginal = true;
    constructor(
        address _vault,
        address _farmingContract,
        address _emissionToken,
        address _staking,
        string memory _name
    ) public BaseStrategy(_vault) {
        _initializeStrat(_farmingContract, _emissionToken, _staking, _name);
    }
    event Cloned(address indexed clone);
    function cloneBarnDAOStrategy(
        address _vault,
        address _strategist,
        address _rewards,
        address _keeper,
        address _farmingContract,
        address _emissionToken,
        address _staking,
        string memory _name
    ) external returns (address newStrategy) {
        require(isOriginal);
        bytes20 addressBytes = bytes20(address(this));
        assembly {
            let clone_code := mload(0x40)
            mstore(
                clone_code,
                0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000
            )
            mstore(add(clone_code, 0x14), addressBytes)
            mstore(
                add(clone_code, 0x28),
                0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000
            )
            newStrategy := create(0, clone_code, 0x37)
        }
        StrategyBarnDAOStaking(newStrategy).initialize(
            _vault,
            _strategist,
            _rewards,
            _keeper,
            _farmingContract,
            _emissionToken,
            _staking,
            _name
        );
        emit Cloned(newStrategy);
    }
    function initialize(
        address _vault,
        address _strategist,
        address _rewards,
        address _keeper,
        address _farmingContract,
        address _emissionToken,
        address _staking,
        string memory _name
    ) public {
        _initialize(_vault, _strategist, _rewards, _keeper);
        _initializeStrat(_farmingContract, _emissionToken, _staking, _name);
    }
    function _initializeStrat(
        address _farmingContract,
        address _emissionToken,
        address _staking,
        string memory _name
    ) internal {
        minReportDelay = 0;
        maxReportDelay = 604800;
        profitFactor = 1_000_000;
        debtThreshold = 1e18;
        farmingContract = _farmingContract;
        sellsPerEpoch = 1;
        healthCheck = address(0xDDCea799fF1699e98EDF118e0629A974Df7DF012);
        emissionToken = IERC20(_emissionToken);
        staking = _staking;
        stratName = _name;
        sellOnSushi = true;
        uniWantFee = 3000;
        want.approve(address(staking), type(uint256).max);
        emissionToken.approve(sushiswapRouter, type(uint256).max);
        weth.approve(sushiswapRouter, type(uint256).max);
        usdc.approve(uniswapv3, type(uint256).max);
        maxGasPrice = 100 * 1e9;
    }
    function name() external view override returns (string memory) {
        return stratName;
    }
    function balanceOfWant() public view returns (uint256) {
        return want.balanceOf(address(this));
    }
    function balanceOfStaked() public view returns (uint256) {
        return IStaking(staking).balanceOf(address(this), address(want));
    }
    function estimatedTotalAssets() public view override returns (uint256) {
        return balanceOfStaked().add(balanceOfWant());
    }
    function prepareReturn(uint256 _debtOutstanding)
        internal
        override
        returns (
            uint256 _profit,
            uint256 _loss,
            uint256 _debtPayment
        )
    {
        if (sellCounter == 0) IFarming(farmingContract).massHarvest();
        uint256 _emissionTokenBalance = emissionToken.balanceOf(address(this));
        if (_emissionTokenBalance > 0) {
            uint256 _toSell =
                _emissionTokenBalance.div(sellsPerEpoch.sub(sellCounter));
            if (_toSell > 0) {
                if (sellOnSushi) {
                    _sellMostlyOnSushi(_toSell);
                } else {
                    _sellMostlyOnUni(_toSell);
                }
                sellCounter = sellCounter.add(1);
                if (sellCounter == sellsPerEpoch) sellCounter = 0;
            }
        }
        if (_debtOutstanding > 0) {
            if (balanceOfStaked() > 0) {
                IStaking(staking).withdraw(
                    address(want),
                    Math.min(balanceOfStaked(), _debtOutstanding)
                );
            }
            uint256 _withdrawnBal = balanceOfWant();
            _debtPayment = Math.min(_debtOutstanding, _withdrawnBal);
        }
        uint256 assets = estimatedTotalAssets();
        uint256 debt = vault.strategies(address(this)).totalDebt;
        if (assets > debt) {
            _profit = assets.sub(debt);
            uint256 _wantBal = balanceOfWant();
            if (_profit.add(_debtPayment) > _wantBal) {
                liquidateAllPositions();
            }
        }
        else {
            _loss = debt.sub(assets);
        }
    }
    function manualClaim() external onlyGovernance {
        IFarming(farmingContract).massHarvest();
    }
    function _sellMostlyOnUni(uint256 _amount) internal {
        address[] memory emissionTokenPath = new address[](2);
        emissionTokenPath[0] = address(emissionToken);
        emissionTokenPath[1] = address(usdc);
        IUniswapV2Router02(sushiswapRouter).swapExactTokensForTokens(
            _amount,
            uint256(0),
            emissionTokenPath,
            address(this),
            block.timestamp
        );
        uint256 _usdcBalance = usdc.balanceOf(address(this));
        IUniV3(uniswapv3).exactInput(
            IUniV3.ExactInputParams(
                abi.encodePacked(
                    address(usdc),
                    uint24(500),
                    address(weth),
                    uint24(uniWantFee),
                    address(want)
                ),
                address(this),
                block.timestamp,
                _usdcBalance,
                uint256(1)
            )
        );
    }
    function _sellMostlyOnSushi(uint256 _amount) internal {
        address[] memory emissionTokenPath = new address[](2);
        emissionTokenPath[0] = address(emissionToken);
        emissionTokenPath[1] = address(usdc);
        IUniswapV2Router02(sushiswapRouter).swapExactTokensForTokens(
            _amount,
            uint256(0),
            emissionTokenPath,
            address(this),
            block.timestamp
        );
        uint256 _usdcBalance = usdc.balanceOf(address(this));
        IUniV3(uniswapv3).exactInput(
            IUniV3.ExactInputParams(
                abi.encodePacked(address(usdc), uint24(500), address(weth)),
                address(this),
                block.timestamp,
                _usdcBalance,
                uint256(1)
            )
        );
        uint256 _wethBalance = weth.balanceOf(address(this));
        address[] memory wantTokenPath = new address[](2);
        wantTokenPath[0] = address(weth);
        wantTokenPath[1] = address(want);
        IUniswapV2Router02(sushiswapRouter).swapExactTokensForTokens(
            _wethBalance,
            uint256(0),
            wantTokenPath,
            address(this),
            block.timestamp
        );
    }
    function adjustPosition(uint256 _debtOutstanding) internal override {
        if (emergencyExit) {
            return;
        }
        uint256 _toInvest = balanceOfWant();
        if (_toInvest > 0) {
            IStaking(staking).deposit(address(want), _toInvest);
        }
    }
    function liquidatePosition(uint256 _amountNeeded)
        internal
        override
        returns (uint256 _liquidatedAmount, uint256 _loss)
    {
        uint256 _wantBal = balanceOfWant();
        if (_amountNeeded > _wantBal) {
            uint256 _stakedBal = balanceOfStaked();
            if (_stakedBal > 0) {
                IStaking(staking).withdraw(
                    address(want),
                    Math.min(_stakedBal, _amountNeeded.sub(_wantBal))
                );
            }
            uint256 _withdrawnBal = balanceOfWant();
            _liquidatedAmount = Math.min(_amountNeeded, _withdrawnBal);
            _loss = _amountNeeded.sub(_liquidatedAmount);
        } else {
            return (_amountNeeded, 0);
        }
    }
    function liquidateAllPositions() internal override returns (uint256) {
        uint256 _stakedBal = balanceOfStaked();
        if (_stakedBal > 0) {
            IStaking(staking).withdraw(address(want), _stakedBal);
        }
        return balanceOfWant();
    }
    function emergencyWithdraw() external onlyEmergencyAuthorized {
        IStaking(staking).emergencyWithdraw(address(want));
    }
    function prepareMigration(address _newStrategy) internal override {
        uint256 _stakedBal = balanceOfStaked();
        if (_stakedBal > 0) {
            IStaking(staking).withdraw(address(want), _stakedBal);
        }
        emissionToken.safeTransfer(
            _newStrategy,
            emissionToken.balanceOf(address(this))
        );
    }
    function protectedTokens()
        internal
        view
        override
        returns (address[] memory)
    {}
    function harvestTrigger(uint256 callCostinEth)
        public
        view
        override
        returns (bool)
    {
        if (!isActive()) return false;
        if (readBaseFee() > maxGasPrice) {
            return false;
        }
        return super.harvestTrigger(callCostinEth);
    }
    function ethToWant(uint256 _amtInWei)
        public
        view
        override
        returns (uint256)
    {
        uint256 _ethToWant;
        if (_amtInWei > 0) {
            address[] memory ethPath = new address[](2);
            ethPath[0] = address(weth);
            ethPath[1] = address(want);
            uint256[] memory callCostInWant =
                IUniswapV2Router02(sushiswapRouter).getAmountsOut(
                    _amtInWei,
                    ethPath
                );
            _ethToWant = callCostInWant[callCostInWant.length - 1];
        }
        return _ethToWant;
    }
    function readBaseFee() internal view returns (uint256 baseFee) {
        IBaseFee _baseFeeOracle =
            IBaseFee(0xf8d0Ec04e94296773cE20eFbeeA82e76220cD549);
        return _baseFeeOracle.basefee_global();
    }
    function setSellsPerEpoch(uint256 _sellsPerEpoch)
        external
        onlyEmergencyAuthorized
    {
        require(
            15 > _sellsPerEpoch && _sellsPerEpoch > 0,
            "Must be above 0 and less than 15"
        );
        sellsPerEpoch = _sellsPerEpoch;
        sellCounter = 0;
    }
    function setGasPrice(uint256 _maxGasPrice) external onlyAuthorized {
        maxGasPrice = _maxGasPrice.mul(1e9);
    }
    function setUniWantFee(uint24 _fee) external onlyAuthorized {
        uniWantFee = _fee;
    }
    function setSellOnSushi(bool _sellOnSushi) external onlyAuthorized {
        sellOnSushi = _sellOnSushi;
    }
}