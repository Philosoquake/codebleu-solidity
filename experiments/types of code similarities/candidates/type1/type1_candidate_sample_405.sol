pragma solidity 0.8.10;
abstract contract ERC20 {
//////////////////////////////////////////////////////////////
                                  EVENTS
    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);
//////////////////////////////////////////////////////////////
                             METADATA STORAGE
    string public name;
    string public symbol;
    uint8 public immutable decimals;
//////////////////////////////////////////////////////////////
                              ERC20 STORAGE
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
//////////////////////////////////////////////////////////////
                             EIP-2612 STORAGE
    uint256 internal immutable INITIAL_CHAIN_ID;
    bytes32 internal immutable INITIAL_DOMAIN_SEPARATOR;
    mapping(address => uint256) public nonces;
//////////////////////////////////////////////////////////////
                               CONSTRUCTOR
    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals
    ) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        INITIAL_CHAIN_ID = block.chainid;
        INITIAL_DOMAIN_SEPARATOR = computeDomainSeparator();
    }
//////////////////////////////////////////////////////////////
                              ERC20 LOGIC
    function approve(address spender, uint256 amount) public virtual returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }
    function transfer(address to, uint256 amount) public virtual returns (bool) {
        balanceOf[msg.sender] -= amount;
        unchecked {
            balanceOf[to] += amount;
        }
        emit Transfer(msg.sender, to, amount);
        return true;
    }
    function transferFrom(
        address from,
        address to,
        uint256 amount
    ) public virtual returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        if (allowed != type(uint256).max) allowance[from][msg.sender] = allowed - amount;
        balanceOf[from] -= amount;
        unchecked {
            balanceOf[to] += amount;
        }
        emit Transfer(from, to, amount);
        return true;
    }
//////////////////////////////////////////////////////////////
                              EIP-2612 LOGIC
    function permit(
        address owner,
        address spender,
        uint256 value,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) public virtual {
        require(deadline >= block.timestamp, "PERMIT_DEADLINE_EXPIRED");
        unchecked {
            bytes32 digest = keccak256(
                abi.encodePacked(
                    "\x19\x01",
                    DOMAIN_SEPARATOR(),
                    keccak256(
                        abi.encode(
                            keccak256(
                                "Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"
                            ),
                            owner,
                            spender,
                            value,
                            nonces[owner]++,
                            deadline
                        )
                    )
                )
            );
            address recoveredAddress = ecrecover(digest, v, r, s);
            require(recoveredAddress != address(0) && recoveredAddress == owner, "INVALID_SIGNER");
            allowance[recoveredAddress][spender] = value;
        }
        emit Approval(owner, spender, value);
    }
    function DOMAIN_SEPARATOR() public view virtual returns (bytes32) {
        return block.chainid == INITIAL_CHAIN_ID ? INITIAL_DOMAIN_SEPARATOR : computeDomainSeparator();
    }
    function computeDomainSeparator() internal view virtual returns (bytes32) {
        return
            keccak256(
                abi.encode(
                    keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"),
                    keccak256(bytes(name)),
                    keccak256("1"),
                    block.chainid,
                    address(this)
                )
            );
    }
//////////////////////////////////////////////////////////////
                       INTERNAL MINT/BURN LOGIC
    function _mint(address to, uint256 amount) internal virtual {
        totalSupply += amount;
        unchecked {
            balanceOf[to] += amount;
        }
        emit Transfer(address(0), to, amount);
    }
    function _burn(address from, uint256 amount) internal virtual {
        balanceOf[from] -= amount;
        unchecked {
            totalSupply -= amount;
        }
        emit Transfer(from, address(0), amount);
    }
}
abstract contract Auth {
    event OwnerUpdated(address indexed user, address indexed newOwner);
    event AuthorityUpdated(address indexed user, Authority indexed newAuthority);
    address public owner;
    Authority public authority;
    constructor(address _owner, Authority _authority) {
        owner = _owner;
        authority = _authority;
        emit OwnerUpdated(msg.sender, _owner);
        emit AuthorityUpdated(msg.sender, _authority);
    }
    modifier requiresAuth() {
        require(isAuthorized(msg.sender, msg.sig), "UNAUTHORIZED");
        _;
    }
    function isAuthorized(address user, bytes4 functionSig) internal view virtual returns (bool) {
        Authority auth = authority;
        return (address(auth) != address(0) && auth.canCall(user, address(this), functionSig)) || user == owner;
    }
    function setAuthority(Authority newAuthority) public virtual {
        require(msg.sender == owner || authority.canCall(msg.sender, address(this), msg.sig));
        authority = newAuthority;
        emit AuthorityUpdated(msg.sender, newAuthority);
    }
    function setOwner(address newOwner) public virtual requiresAuth {
        owner = newOwner;
        emit OwnerUpdated(msg.sender, newOwner);
    }
}
interface Authority {
    function canCall(
        address user,
        address target,
        bytes4 functionSig
    ) external view returns (bool);
}
interface IFlywheelRewards {
    function getAccruedRewards(ERC20 market, uint32 lastUpdatedTimestamp) external returns (uint256 rewards);
}
interface IFlywheelBooster {
    function boostedTotalSupply(ERC20 market) external view returns(uint256);
    function boostedBalanceOf(ERC20 market, address user) external view returns(uint256);
}
contract FlywheelCore is Auth {
    event AddMarket(address indexed newMarket);
    event FlywheelRewardsUpdate(address indexed oldFlywheelRewards, address indexed newFlywheelRewards);
    event AccrueRewards(ERC20 indexed cToken, address indexed owner, uint rewardsDelta, uint rewardsIndex);
    event ClaimRewards(address indexed owner, uint256 amount);
    struct RewardsState {
        uint224 index;
        uint32 lastUpdatedTimestamp;
    }
    ERC20 public immutable rewardToken;
    IFlywheelRewards public flywheelRewards;
    IFlywheelBooster public immutable flywheelBooster;
    uint224 public constant ONE = 1e18;
    mapping(ERC20 => RewardsState) public marketState;
    mapping(ERC20 => mapping(address => uint224)) public userIndex;
    mapping(address => uint256) public rewardsAccrued;
    bool internal immutable applyBoosting;
    constructor(
        ERC20 _rewardToken, 
        IFlywheelRewards _flywheelRewards, 
        IFlywheelBooster _flywheelBooster,
        address _owner,
        Authority _authority
    ) Auth(_owner, _authority) {
        rewardToken = _rewardToken;
        flywheelRewards = _flywheelRewards;
        flywheelBooster = _flywheelBooster;
        applyBoosting = address(_flywheelBooster) != address(0);
    }
    function addMarketForRewards(ERC20 market) external requiresAuth {
        marketState[market] = RewardsState({
            index: ONE,
            lastUpdatedTimestamp: uint32(block.timestamp)
        });
        emit AddMarket(address(market));
    }
    function setFlywheelRewards(IFlywheelRewards newFlywheelRewards) external requiresAuth {
        address oldFlywheelRewards = address(flywheelRewards);
        flywheelRewards = newFlywheelRewards;
        emit FlywheelRewardsUpdate(oldFlywheelRewards, address(newFlywheelRewards));
    }
    function accrue(ERC20 market, address user) public returns (uint256) {
        RewardsState memory state = marketState[market];
        if (state.index == 0) return 0;
        state = accrueMarket(market, state);
        return accrueUser(market, user, state);
    }
    function accrue(ERC20 market, address user, address secondUser) public returns (uint256, uint256) {
        RewardsState memory state = marketState[market];
        if (state.index == 0) return (0, 0);
        state = accrueMarket(market, state);
        return (accrueUser(market, user, state), accrueUser(market, secondUser, state));
    }
    function claim(address owner) external {
        uint256 accrued = rewardsAccrued[owner];
        if (accrued != 0) {
            rewardsAccrued[owner] = 0;
            rewardToken.transfer(owner, accrued); 
            emit ClaimRewards(owner, accrued);
        }
    }
    function accrueMarket(ERC20 market, RewardsState memory state) private returns(RewardsState memory rewardsState) {
        uint256 marketRewardsAccrued = flywheelRewards.getAccruedRewards(market, state.lastUpdatedTimestamp);
        rewardsState = state;
        if (marketRewardsAccrued > 0) {
            uint256 supplyTokens = applyBoosting ? flywheelBooster.boostedTotalSupply(market): market.totalSupply();
            rewardsState = RewardsState({
                index: state.index + uint224(marketRewardsAccrued * ONE / supplyTokens),
                lastUpdatedTimestamp: uint32(block.timestamp)
            });
            marketState[market] = rewardsState;
        }
    }
    function accrueUser(ERC20 market, address user, RewardsState memory state) private returns (uint256) {
        uint224 supplyIndex = state.index;
        uint224 supplierIndex = userIndex[market][user];
        userIndex[market][user] = supplyIndex;
        if (supplierIndex == 0) {
            supplierIndex = ONE;
        }
        uint224 deltaIndex = supplyIndex - supplierIndex;
        uint256 supplierTokens = applyBoosting ? flywheelBooster.boostedBalanceOf(market, user) : market.balanceOf(user);
        uint256 supplierDelta = supplierTokens * deltaIndex / ONE;
        uint256 supplierAccrued = rewardsAccrued[user] + supplierDelta;
        rewardsAccrued[user] = supplierAccrued;
        emit AccrueRewards(market, user, supplierDelta, supplyIndex);
        return supplierAccrued;
    }
}
contract FuseFlywheelCore is FlywheelCore {
    bool public constant isRewardsDistributor = true;
    constructor(
        ERC20 _rewardToken, 
        IFlywheelRewards _flywheelRewards, 
        IFlywheelBooster _flywheelBooster,
        address _owner,
        Authority _authority
    ) FlywheelCore(_rewardToken, _flywheelRewards, _flywheelBooster, _owner, _authority) {}
    function flywheelPreSupplierAction(ERC20 market, address supplier) external {
        accrue(market, supplier);  
    }
    function flywheelPreBorrowerAction(ERC20 market, address borrower) external {}
    function flywheelPreTransferAction(ERC20 market, address src, address dst) external {
        accrue(market, src, dst);
    }
}