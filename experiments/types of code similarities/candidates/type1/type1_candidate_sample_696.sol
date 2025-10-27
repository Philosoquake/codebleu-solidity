pragma solidity 0.6.12;
contract Ownable {
    address public owner;
    address public pendingOwner;
    event NewOwner(address indexed previousOwner, address indexed newOwner);
    event NewPendingOwner(
        address indexed oldPendingOwner,
        address indexed newPendingOwner
    );
    modifier onlyOwner() {
        require(owner == msg.sender, "onlyOwner: caller is not the owner");
        _;
    }
    function __Ownable_init(address _owner) internal {
        owner = _owner;
        emit NewOwner(address(0), _owner);
    }
    function _setPendingOwner(address _newPendingOwner)
        external
        onlyOwner
    {
        require(
            _newPendingOwner != address(0) && _newPendingOwner != pendingOwner,
            "_setPendingOwner: New owenr can not be zero address and owner has been set!"
        );
        address _oldPendingOwner = pendingOwner;
        pendingOwner = _newPendingOwner;
        emit NewPendingOwner(_oldPendingOwner, _newPendingOwner);
    }
    function _acceptOwner() external {
        require(
            msg.sender == pendingOwner,
            "_acceptOwner: Only for pending owner!"
        );
        address _oldOwner = owner;
        address _oldPendingOwner = pendingOwner;
        owner = pendingOwner;
        pendingOwner = address(0);
        emit NewOwner(_oldOwner, owner);
        emit NewPendingOwner(_oldPendingOwner, pendingOwner);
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
contract ClaimDF is Ownable {
    using SafeMath for uint256;
    IERC20 public token;
    uint256 public stageAmount;
    uint256 public unlockedStageIndex;
    uint256[] public unlockStage = [
        1624982400,
        1632931200,
        1640880000,
        1648569600,
        1656518400,
        1664467200,
        1672416000,
        1680105600
    ];
    event ClaimToken(IERC20 token);
    event ClaimStageAmount(uint256 stageAmount);
    event ClaimUnlockedStageIndex(uint256 oldUnlockedStageIndex, uint256 unlockedStageIndex);
    constructor(IERC20 _token, address _owner, uint256 _stageAmount) public {
        __Ownable_init(_owner);
        token = _token;
        emit ClaimToken(_token);
        stageAmount = _stageAmount;
        emit ClaimStageAmount(_stageAmount);
    }
    function _getClaimAmount(uint256 _timestamp) internal view returns (uint256, uint256) {
        uint256[] memory _unlockStage = unlockStage;
        uint256 _unlockedStageNum = unlockedStageIndex;
        while (_unlockedStageNum < _unlockStage.length && _timestamp > _unlockStage[_unlockedStageNum])
            _unlockedStageNum++;
        return (_unlockedStageNum.sub(unlockedStageIndex).mul(stageAmount), _unlockedStageNum);
    }
    function claim() external onlyOwner {
        (uint256 _amount, uint256 _unlockedStageIndex) = _getClaimAmount(block.timestamp);
        require(_unlockedStageIndex > unlockedStageIndex, "Not unlocked!");
        uint256 _oldUnlockedStageIndex = unlockedStageIndex;
        unlockedStageIndex = _unlockedStageIndex;
        emit ClaimUnlockedStageIndex(_oldUnlockedStageIndex, _unlockedStageIndex);
        token.transfer(owner, _amount);
    }
    function getClaimInfo(uint256 _timestamp) public view returns (uint256 _amount, uint256 _unlockedStageIndex, uint256 _stageTimestamp) {
        (_amount, _unlockedStageIndex) = _getClaimAmount(_timestamp);
        _stageTimestamp = _unlockedStageIndex == unlockStage.length ? unlockStage[_unlockedStageIndex - 1] : unlockStage[_unlockedStageIndex];
    }
    function getClaimInfo() external view returns (uint256, uint256, uint256) {
        return getClaimInfo(block.timestamp);
    }
    function getTokenBalance() external view returns (uint256) {
        return token.balanceOf(address(this));
    }
}