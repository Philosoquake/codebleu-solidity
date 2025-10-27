pragma solidity ^0.8.0;
import "./interfaces/IVault.sol";
import "./interfaces/IStaking.sol";
import "./interfaces/IStakingFactory.sol";
import "@openzeppelin/contracts/proxy/Clones.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
contract StakingFactory is AccessControl, IStruct, IStakingFactory {
    bytes32 public constant STAKING_ROLE = keccak256("STAKING_ROLE");
    address public masterStaking;
    address public vault;
    address[] public allPools;
    mapping(address => address[]) public userStakes;
    mapping(address => mapping(address => PoolStatus)) private userPoolIndexies;
    struct PoolStatus {
        bool status;
        uint256 index;
    }
    modifier initialized() {
        require(
            masterStaking != address(0) && vault != address(0),
            "Initialize"
        );
        _;
    }
    modifier onlyAdmin() {
        require(hasRole(DEFAULT_ADMIN_ROLE, _msgSender()), "Only admin");
        _;
    }
    modifier onlyStaking() {
        require(hasRole(STAKING_ROLE, _msgSender()), "Only admin");
        _;
    }
    constructor() {
        _setupRole(DEFAULT_ADMIN_ROLE, _msgSender());
    }
    function initialize(address _masterStaking, address _vault)
        external
        onlyAdmin
    {
        require(masterStaking == address(0) && _masterStaking != address(0));
        require(vault == address(0) && _vault != address(0));
        masterStaking = _masterStaking;
        vault = _vault;
    }
    function createStaking(GeneralVariables memory _generalInfo)
        external
        initialized
        onlyAdmin
    {
        require(
            _generalInfo.openTime < _generalInfo.closeTime &&
                _generalInfo.openTime > block.timestamp &&
                _generalInfo.APR > 0 &&
                _generalInfo.maxStakeAmount > 0 &&
                _generalInfo.maxGoalOfStaking > _generalInfo.maxStakeAmount,
            "Wrong params"
        );
        address newStaking = Clones.clone(masterStaking);
        IStaking(newStaking).initStaking(_generalInfo);
        IVault(vault).setStaking(newStaking);
        _setupRole(STAKING_ROLE, newStaking);
        allPools.push(newStaking);
    }
    function addUserStaking(address user) external override onlyStaking {
        address pool = _msgSender();
        PoolStatus storage poolInfo = userPoolIndexies[pool][user];
        if (!poolInfo.status) {
            poolInfo.status = true;
            poolInfo.index = userStakes[user].length;
            userStakes[user].push(pool);
        }
    }
    function removeUserStaking(address user) external override onlyStaking {
        address pool = _msgSender();
        PoolStatus storage poolInfo = userPoolIndexies[pool][user];
        require(poolInfo.status);
        uint256 lastIndex = userStakes[user].length - 1;
        if (poolInfo.index != lastIndex) {
            address lastPool = userStakes[user][lastIndex];
            userStakes[user][poolInfo.index] = lastPool;
            userPoolIndexies[lastPool][user].index = poolInfo.index;
        }
        userStakes[user].pop();
        poolInfo.status = false;
        poolInfo.index = 0;
    }
    function getUserStakes(address usr)
        external
        view
        returns (address[] memory)
    {
        return userStakes[usr];
    }
    function getUserStakesLength(address usr)
        external
        view
        returns (uint256)
    {
        return userStakes[usr].length;
    }
}
pragma solidity ^0.8.0;
interface IVault {
    function setStaking(address _newStaking) external;
    function sendReward(uint256 amount, address user) external;
}
pragma solidity ^0.8.0;
interface IStruct {
    struct GeneralVariables {
        uint256 APR;
        uint256 maxGoalOfStaking;
        uint256 openTime;
        uint256 closeTime;
        uint256 penalty;
        uint256 maxStakeAmount;
        string title;
    }
    struct UserInfo {
        uint256 updateTime;
        uint256 previousReward;
        uint256 totalStakedAmount;
    }
}
interface IStaking is IStruct{
    function initStaking(GeneralVariables memory _generalInfo)
        external;
}
pragma solidity ^0.8.0;
interface IStakingFactory {
    function addUserStaking(address user) external;
    function removeUserStaking(address user) external;
}
pragma solidity ^0.8.0;
library Clones {
    function clone(address implementation) internal returns (address instance) {
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)
            instance := create(0, ptr, 0x37)
        }
        require(instance != address(0), "ERC1167: create failed");
    }
    function cloneDeterministic(address implementation, bytes32 salt) internal returns (address instance) {
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)
            instance := create2(0, ptr, 0x37, salt)
        }
        require(instance != address(0), "ERC1167: create2 failed");
    }
    function predictDeterministicAddress(
        address implementation,
        bytes32 salt,
        address deployer
    ) internal pure returns (address predicted) {
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf3ff00000000000000000000000000000000)
            mstore(add(ptr, 0x38), shl(0x60, deployer))
            mstore(add(ptr, 0x4c), salt)
            mstore(add(ptr, 0x6c), keccak256(ptr, 0x37))
            predicted := keccak256(add(ptr, 0x37), 0x55)
        }
    }
    function predictDeterministicAddress(address implementation, bytes32 salt)
        internal
        view
        returns (address predicted)
    {
        return predictDeterministicAddress(implementation, salt, address(this));
    }
}
pragma solidity ^0.8.0;
import "./IAccessControl.sol";
import "../utils/Context.sol";
import "../utils/Strings.sol";
import "../utils/introspection/ERC165.sol";
abstract contract AccessControl is Context, IAccessControl, ERC165 {
    struct RoleData {
        mapping(address => bool) members;
        bytes32 adminRole;
    }
    mapping(bytes32 => RoleData) private _roles;
    bytes32 public constant DEFAULT_ADMIN_ROLE = 0x00;
    modifier onlyRole(bytes32 role) {
        _checkRole(role, _msgSender());
        _;
    }
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IAccessControl).interfaceId || super.supportsInterface(interfaceId);
    }
    function hasRole(bytes32 role, address account) public view override returns (bool) {
        return _roles[role].members[account];
    }
    function _checkRole(bytes32 role, address account) internal view {
        if (!hasRole(role, account)) {
            revert(
                string(
                    abi.encodePacked(
                        "AccessControl: account ",
                        Strings.toHexString(uint160(account), 20),
                        " is missing role ",
                        Strings.toHexString(uint256(role), 32)
                    )
                )
            );
        }
    }
    function getRoleAdmin(bytes32 role) public view override returns (bytes32) {
        return _roles[role].adminRole;
    }
    function grantRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _grantRole(role, account);
    }
    function revokeRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _revokeRole(role, account);
    }
    function renounceRole(bytes32 role, address account) public virtual override {
        require(account == _msgSender(), "AccessControl: can only renounce roles for self");
        _revokeRole(role, account);
    }
    function _setupRole(bytes32 role, address account) internal virtual {
        _grantRole(role, account);
    }
    function _setRoleAdmin(bytes32 role, bytes32 adminRole) internal virtual {
        bytes32 previousAdminRole = getRoleAdmin(role);
        _roles[role].adminRole = adminRole;
        emit RoleAdminChanged(role, previousAdminRole, adminRole);
    }
    function _grantRole(bytes32 role, address account) internal virtual {
        if (!hasRole(role, account)) {
            _roles[role].members[account] = true;
            emit RoleGranted(role, account, _msgSender());
        }
    }
    function _revokeRole(bytes32 role, address account) internal virtual {
        if (hasRole(role, account)) {
            _roles[role].members[account] = false;
            emit RoleRevoked(role, account, _msgSender());
        }
    }
}
pragma solidity ^0.8.0;
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
pragma solidity ^0.8.0;
interface IAccessControl {
    event RoleAdminChanged(bytes32 indexed role, bytes32 indexed previousAdminRole, bytes32 indexed newAdminRole);
    event RoleGranted(bytes32 indexed role, address indexed account, address indexed sender);
    event RoleRevoked(bytes32 indexed role, address indexed account, address indexed sender);
    function hasRole(bytes32 role, address account) external view returns (bool);
    function getRoleAdmin(bytes32 role) external view returns (bytes32);
    function grantRole(bytes32 role, address account) external;
    function revokeRole(bytes32 role, address account) external;
    function renounceRole(bytes32 role, address account) external;
}
pragma solidity ^0.8.0;
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}
pragma solidity ^0.8.0;
library Strings {
    bytes16 private constant _HEX_SYMBOLS = "0123456789abcdef";
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0x00";
        }
        uint256 temp = value;
        uint256 length = 0;
        while (temp != 0) {
            length++;
            temp >>= 8;
        }
        return toHexString(value, length);
    }
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[value & 0xf];
            value >>= 4;
        }
        require(value == 0, "Strings: hex length insufficient");
        return string(buffer);
    }
}
pragma solidity ^0.8.0;
import "./IERC165.sol";
abstract contract ERC165 is IERC165 {
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
}
pragma solidity ^0.8.0;
interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}