// File: contracts/StakingFactory.sol



//SPDX-License-Identifier: MIT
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
    // pool -> (user -> index and status)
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

    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function initStaking(GeneralVariables memory _generalInfo)
        external;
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
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0x00";
        }
 * function foo() public {
 *     require(hasRole(MY_ROLE, msg.sender));
 *     ...
 * }
 * ```
 *
 * Roles can be granted and revoked dynamically via the {grantRole} and
 * {revokeRole} functions. Each role has an associated admin role, and only
 * accounts that have a role's admin role can call {grantRole} and {revokeRole}.
 *
 * By default, the admin role for all roles is `DEFAULT_ADMIN_ROLE`, which means
 * that only accounts with this role will be able to grant or revoke other
 * roles. More complex role relationships can be created by using
 * {_setRoleAdmin}.
 *
 * WARNING: The `DEFAULT_ADMIN_ROLE` is also its own admin: it has permission to
 * grant and revoke this role. Extra precautions should be taken to secure
 * accounts that have been granted it.
 */
abstract contract AccessControl is Context, IAccessControl, ERC165 {
    struct RoleData {
        mapping(address => bool) members;
        bytes32 adminRole;
    }
    function _setRoleAdmin(bytes32 role, bytes32 adminRole) internal virtual {
        bytes32 previousAdminRole = getRoleAdmin(role);
        _roles[role].adminRole = adminRole;
        emit RoleAdminChanged(role, previousAdminRole, adminRole);
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
    function sendReward(uint256 amount, address user) external;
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
    function grantRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _grantRole(role, account);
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
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
    function renounceRole(bytes32 role, address account) external;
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
    function _setupRole(bytes32 role, address account) internal virtual {
        _grantRole(role, account);
    }
    function revokeRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _revokeRole(role, account);
    }
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[value & 0xf];
            value >>= 4;
        }
    function _grantRole(bytes32 role, address account) internal virtual {
        if (!hasRole(role, account)) {
            _roles[role].members[account] = true;
            emit RoleGranted(role, account, _msgSender());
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
    function cloneDeterministic(address implementation, bytes32 salt) internal returns (address instance) {
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)
            instance := create2(0, ptr, 0x37, salt)
        }
    function clone(address implementation) internal returns (address instance) {
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)
            instance := create(0, ptr, 0x37)
        }
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
    function addUserStaking(address user) external override onlyStaking {
        address pool = _msgSender();
        PoolStatus storage poolInfo = userPoolIndexies[pool][user];
        if (!poolInfo.status) {
            poolInfo.status = true;
            poolInfo.index = userStakes[user].length;
            userStakes[user].push(pool);
        }
    function hasRole(bytes32 role, address account) public view override returns (bool) {
        return _roles[role].members[account];
    }
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IAccessControl).interfaceId || super.supportsInterface(interfaceId);
    }
    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) external returns (bool);

    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
    function renounceRole(bytes32 role, address account) public virtual override {
        require(account == _msgSender(), "AccessControl: can only renounce roles for self");

        _revokeRole(role, account);
    }
    function getRoleAdmin(bytes32 role) public view override returns (bytes32) {
        return _roles[role].adminRole;
    }
    function _revokeRole(bytes32 role, address account) internal virtual {
        if (hasRole(role, account)) {
            _roles[role].members[account] = false;
            emit RoleRevoked(role, account, _msgSender());
        }
    function toString(uint256 value) internal pure returns (string memory) {
        // Inspired by OraclizeAPI's implementation - MIT licence
        // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (value == 0) {
            return "0";
        }
    function removeUserStaking(address user) external;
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
    function predictDeterministicAddress(address implementation, bytes32 salt)
        internal
        view
        returns (address predicted)
    {
        return predictDeterministicAddress(implementation, salt, address(this));
    }