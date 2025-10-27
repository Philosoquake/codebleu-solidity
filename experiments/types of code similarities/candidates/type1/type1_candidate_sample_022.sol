pragma solidity ^0.6.4;
interface HEX {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
   function stakeStart(uint256 newStakedHearts, uint256 newStakedDays) external;
   function stakeEnd(uint256 stakeIndex, uint40 stakeIdParam) external;
   function stakeCount(address stakerAddr) external view returns (uint256);
   function stakeLists(address owner, uint256 stakeIndex) external view returns (uint40, uint72, uint72, uint16, uint16, uint16, bool);
   function currentDay() external view returns (uint256);
   function dailyDataRange(uint256 beginDay, uint256 endDay) external view returns (uint256[] memory);
   function globalInfo() external view returns (uint256[13] memory);
}
pragma solidity ^0.6.4;
import "./SafeMath.sol";
import "./IERC20.sol";
import "./HEX.sol";
interface HexMoneyInterface{
    function mintHXY(uint hearts, address receiver) external returns (bool);
}
contract Events {
    event StakeStarted(
        uint heartValue,
        uint indexed dayLength,
        uint hexStakeId
    );
    event StakeEnded(
        uint heartValue,
        uint stakeProfit,
        uint indexed dayLength,
        uint hexStakeId
    );
}
contract TokenEvents {
    event TokenLock(
        address indexed user,
        uint value
    );
    event TokenUnlock(
        address indexed user,
        uint value
    );
}
contract LOCK is IERC20, TokenEvents{
    using SafeMath for uint256;
    mapping (address => uint256) private _balances;
    mapping (address => mapping (address => uint256)) private _allowances;
    uint256 internal _totalSupply;
    string public constant name = "HEXLOCK";
    string public constant symbol = "LOCK";
    uint public constant decimals = 8;
    uint public totalLocked;
    mapping (address => uint) public tokenLockedBalances;
    function totalSupply() override public view returns (uint256) {
        return _totalSupply;
    }
    function balanceOf(address account) override public view returns (uint256) {
        return _balances[account];
    }
    function transfer(address recipient, uint256 amount) override public returns (bool) {
        _transfer(msg.sender, recipient, amount);
        return true;
    }
    function allowance(address owner, address spender) override public view returns (uint256) {
        return _allowances[owner][spender];
    }
    function approve(address spender, uint256 amount) override public returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }
    function transferFrom(address sender, address recipient, uint256 amount) override public returns (bool) {
        _transfer(sender, recipient, amount);
        _approve(sender, msg.sender, _allowances[sender][msg.sender].sub(amount, "ERC20: transfer amount exceeds allowance"));
        return true;
    }
    function increaseAllowance(address spender, uint256 addedValue) public returns (bool) {
        _approve(msg.sender, spender, _allowances[msg.sender][spender].add(addedValue));
        return true;
    }
    function decreaseAllowance(address spender, uint256 subtractedValue) public returns (bool) {
        _approve(msg.sender, spender, _allowances[msg.sender][spender].sub(subtractedValue, "ERC20: decreased allowance below zero"));
        return true;
    }
    function _transfer(address sender, address recipient, uint256 amount) internal {
        require(sender != address(0), "ERC20: transfer from the zero address");
        require(recipient != address(0), "ERC20: transfer to the zero address");
        _balances[sender] = _balances[sender].sub(amount, "ERC20: transfer amount exceeds balance");
        _balances[recipient] = _balances[recipient].add(amount);
        emit Transfer(sender, recipient, amount);
    }
    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "ERC20: mint to the zero address");
          _totalSupply = _totalSupply.add(amount);
          _balances[account] = _balances[account].add(amount);
          emit Transfer(address(0), account, amount);
    }
    function _burn(address account, uint256 amount) internal {
        require(account != address(0), "ERC20: burn from the zero address");
        _balances[account] = _balances[account].sub(amount, "ERC20: burn amount exceeds balance");
        _totalSupply = _totalSupply.sub(amount);
        emit Transfer(account, address(0), amount);
    }
    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");
        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }
    function _burnFrom(address account, uint256 amount) internal {
        _burn(account, amount);
        _approve(account, msg.sender, _allowances[account][msg.sender].sub(amount, "ERC20: burn amount exceeds allowance"));
    }
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    function mintLock(uint hearts)
        internal
        returns(bool)
    {
        uint amt = hearts.div(1000);
        address minter = msg.sender;
        _mint(minter, amt);
        return true;
    }
    function LockTokens(uint amt)
        public
    {
        require(amt > 0, "zero input");
        require(tokenBalance() >= amt, "Error: insufficient balance");
        tokenLockedBalances[msg.sender] = tokenLockedBalances[msg.sender].add(amt);
        totalLocked = totalLocked.add(amt);
        _transfer(msg.sender, address(this), amt);
        emit TokenLock(msg.sender, amt);
    }
    function UnlockTokens(uint amt)
        public
    {
        require(amt > 0, "zero input");
        require(tokenLockedBalances[msg.sender] >= amt,"Error: unsufficient frozen balance");
        tokenLockedBalances[msg.sender] = tokenLockedBalances[msg.sender].sub(amt);
        totalLocked = totalLocked.sub(amt);
        _transfer(address(this), msg.sender, amt);
        emit TokenUnlock(msg.sender, amt);
    }
    function totalLockedTokenBalance()
        public
        view
        returns (uint256)
    {
        return totalLocked;
    }
    function tokenBalance()
        public
        view
        returns (uint256)
    {
        return balanceOf(msg.sender);
    }
}
contract HEXLOCK is LOCK, Events {
    using SafeMath for uint256;
    HEX hexInterface;
    address payable constant hexAddress = 0x2b591e99afE9f32eAA6214f7B7629768c40Eeb39;
    address payable devAddress;
    address payable devAddress2 = 0xD30BC4859A79852157211E6db19dE159673a67E2;
    address payable splitter = 0x889c65411DeA4df35eF6F62252944409FD78054C;
    address private hexMoneyAddress = address(0);
    uint constant fee = 1000;
    uint constant devFee = 2;
    uint constant refFee = 2;
    uint public last_stake_id;
    uint public userCount; 
    uint public lifetimeHeartsStaked;
    mapping (address => UserInfo) public users;
    mapping (uint => StakeInfo) public stakes;
    mapping (address => uint[]) internal userStakeIds;
    bool locked;
    struct UserInfo {
        uint     totalHeartsStaked;
        address  userAddress;
    }
    struct StakeInfo {
        uint     heartValue;
        uint     dayLength;
        address payable userAddress;
        address payable refferer;
        uint     stakeId;
        uint     hexStakeIndex;
        uint40   hexStakeId;
        bool     isStaking;
        uint256  stakeStartTimestamp;
        uint     stakeValue;
        uint     stakeProfit;
        bool     stakeEnded;
    }
    modifier onlyOwner {
        require(msg.sender == devAddress, "notOwner");
        _;
    }
    modifier canStake(uint hearts) {
        require(hearts > 0, "Error: value must be greater than 0");
        _;
    }
    modifier synchronized {
        require(!locked, "Sync lock");
        locked = true;
        _;
        locked = false;
    }
    constructor() public {
        devAddress = msg.sender;
        hexInterface = HEX(hexAddress);
        mintLock(100000000000000000);
    }
    receive() external payable {
        devAddress.transfer(msg.value);
    }
    function stakeHex(uint hearts, uint dayLength, address payable ref)
        internal
        returns(bool)
    {
        require(hexInterface.transferFrom(msg.sender, address(this), hearts), "Transfer failed");
        updateUserData(hearts);
        hexInterface.stakeStart(hearts, dayLength);
        uint hexStakeIndex = hexInterface.stakeCount(address(this)).sub(1);
        updateStakeData(hearts, dayLength, ref, hexStakeIndex);
        if(dayLength < 10){
            dayLength = 10;
        }
        require(mintLock(hearts * (dayLength / 10)), "Error: could not mint tokens");
        return true;
    }
    function endStake(uint stakeId)
        internal
        returns (bool)
    {
        require(stakeId <= last_stake_id, "Error: stakeId out of range");
        StakeInfo storage stake = stakes[stakeId];
        require(stake.userAddress == msg.sender, "cannot end another users stake. If this was intentional, use the HEX good accounting function.");
        require(!stake.stakeEnded, "Stake has already been ended");
        require(stake.heartValue > 0, "Stake has either already ended, or does not exist");
        require(isStakeFinished(stakeId), "Error: cannot early unstake");
        uint256 oldBalance = getContractBalance();
        hexInterface.stakeEnd(getStakeIndexById(address(this), stake.hexStakeId), stake.hexStakeId);
        stake.isStaking = false;
        stake.stakeEnded = true;
        uint256 stakeValue = getContractBalance().sub(oldBalance);
        uint _fee; 
        uint _devFee;
        uint _refFee;
        uint _profit;
        uint _principal;
        if(stakeValue < stake.heartValue)
        {
            stake.stakeValue = stakeValue;
            stake.stakeProfit = 0;
            _fee = stakeValue.div(fee);
            _devFee = _fee.div(devFee);
            _refFee = _fee.div(refFee);
            _profit = 0;
            _principal = stakeValue.sub(_fee);
        }
        else{
            stake.stakeValue = stakeValue;
            stake.stakeProfit = stakeValue.sub(stake.heartValue);
            _fee = stake.stakeProfit.div(fee);
            _devFee = _fee.div(devFee);
            _refFee = _fee.div(refFee);
            _profit = stake.stakeProfit.sub(_fee);
            _principal = stake.heartValue;
        }
        if(stake.refferer == address(0)){
            require(hexInterface.transfer(devAddress, _refFee), "Dev transfer failed");
        }
        else{
            require(hexInterface.transfer(stake.refferer, _refFee), "Ref transfer failed");
        }
        if(hexMoneyAddress != address(0)){
            HexMoneyInterface hexMoney = HexMoneyInterface(hexMoneyAddress);
            require(hexMoney.mintHXY(_profit, msg.sender));
        }
        uint dFee = _devFee.mul(8).div(10);
        uint dFee2 = _devFee.div(10);
        require(hexInterface.transfer(devAddress, dFee), "Dev transfer failed");
        require(hexInterface.transfer(devAddress2, dFee2), "Dev transfer failed");
        require(hexInterface.transfer(splitter, dFee2), "Dev transfer failed");
        require(hexInterface.transfer(msg.sender, _principal.add(_profit)), "Transfer failed");
        emit StakeEnded(
            stake.stakeProfit,
            stake.heartValue,
            stake.dayLength,
            stake.hexStakeId
        );
        stake.heartValue = 0;
        return true;
    }
    function updateUserData(uint hearts)
        internal
    {
        UserInfo storage user = users[msg.sender];
        lifetimeHeartsStaked += hearts;
        if(user.totalHeartsStaked == 0){
            userCount++;
        }
        user.totalHeartsStaked = user.totalHeartsStaked.add(hearts);
        user.userAddress = msg.sender;
    }
    function updateStakeData(uint hearts, uint dayLength, address payable ref, uint index)
        internal
    {
        uint _stakeId = _next_stake_id();
        userStakeIds[msg.sender].push(_stakeId);
        StakeInfo memory stake;
        stake.heartValue = hearts;
        stake.dayLength = dayLength;
        stake.userAddress = msg.sender;
        stake.refferer = ref;
        stake.hexStakeIndex = index;
        SStore memory _stake = getStakeByIndex(address(this), stake.hexStakeIndex);
        stake.hexStakeId = _stake.stakeId;
        stake.stakeId = _stakeId;
        stake.stakeStartTimestamp = now;
        stake.isStaking = true;
        stakes[_stakeId] = stake;
        emit StakeStarted(
            hearts,
            dayLength,
            stake.hexStakeId
        );
    }
    function _next_stake_id()
        internal
        returns (uint)
    {
        last_stake_id++;
        return last_stake_id;
    }
    function StakeHex(uint _hearts, uint _dayLength, address payable _ref)
        public
        canStake(_hearts)
        synchronized
    {
        require(stakeHex(_hearts, _dayLength, _ref), "Error: could not stake");
    }
    function EndStake(uint _stakeId)
        public
        synchronized
    {
        require(endStake(_stakeId), "Error: could not endstake");
    }
    function isStaking(uint _stakeId)
        public
        view
        returns(bool)
    {
        return stakes[_stakeId].isStaking;
    }
    function isStakeFinished(uint _stakeId)
        public
        view
        returns(bool)
    {
        return stakes[_stakeId].stakeStartTimestamp.add((stakes[_stakeId].dayLength.add(1)).mul(86400)) <= now;
    }
    function isStakeEnded(uint _stakeId)
        public
        view
        returns(bool)
    {
        return stakes[_stakeId].stakeEnded;
    }
    function getUserInfo(address addr)
        public
        view
        returns(
        uint    totalHeartsStaked,
        uint[] memory _stakeIds,
        address userAddress
        )
    {
        return(users[addr].totalHeartsStaked, userStakeIds[addr], users[addr].userAddress);
    }
    function getStakeInfo(uint stakeId)
        public
        view
        returns(
        uint     heartValue,
        uint     stakeDayLength,
        uint     hexStakeId,
        uint     hexStakeIndex,
        address payable userAddress,
        address payable refferer,
        uint    stakeStartTimestamp
        )
    {
        return(stakes[stakeId].heartValue, stakes[stakeId].dayLength, stakes[stakeId].hexStakeId, stakes[stakeId].hexStakeIndex, stakes[stakeId].userAddress, stakes[stakeId].refferer, stakes[stakeId].stakeStartTimestamp);
    }
    function getUserCount()
        public
        view
        returns(uint)
    {
        return userCount;
    }
    function getContractBalance()
        public
        view
        returns(uint)
    {
        return hexInterface.balanceOf(address(this));
    }
    function setMoneyAddress(address _address)
    public 
    onlyOwner
    {
        hexMoneyAddress = _address;
    }
    struct SStore {
        uint40 stakeId;
        uint72 stakedHearts;
        uint72 stakeShares;
        uint16 lockedDay;
        uint16 stakedDays;
        uint16 unlockedDay;
        bool isAutoStake;
    }
    struct DailyDataCache {
        uint256 dayPayoutTotal;
        uint256 dayStakeSharesTotal;
        uint256 dayUnclaimedSatoshisTotal;
    }
    uint256 private constant HEARTS_UINT_SHIFT = 72;
    uint256 private constant HEARTS_MASK = (1 << HEARTS_UINT_SHIFT) - 1;
    uint256 private constant SATS_UINT_SHIFT = 56;
    uint256 private constant SATS_MASK = (1 << SATS_UINT_SHIFT) - 1;
    function decodeDailyData(uint256 encDay)
    private
    pure
    returns (DailyDataCache memory)
    {
        uint256 v = encDay;
        uint256 payout = v & HEARTS_MASK;
        v = v >> HEARTS_UINT_SHIFT;
        uint256 shares = v & HEARTS_MASK;
        v = v >> HEARTS_UINT_SHIFT;
        uint256 sats = v & SATS_MASK;
        return DailyDataCache(payout, shares, sats);
    }
    function interestForRange(DailyDataCache[] memory dailyData, uint256 myShares)
    private
    pure
    returns (uint256)
    {
        uint256 len = dailyData.length;
        uint256 total = 0;
        for(uint256 i = 0; i < len; i++){
            total += interestForDay(dailyData[i], myShares);
        }
        return total;
    }
    function interestForDay(DailyDataCache memory dayObj, uint256 myShares)
    private
    pure
    returns (uint256)
    {
        return myShares * dayObj.dayPayoutTotal / dayObj.dayStakeSharesTotal;
    }
    function getDataRange(uint256 b, uint256 e)
    private
    view
    returns (DailyDataCache[] memory)
    {
        uint256[] memory dataRange = hexInterface.dailyDataRange(b, e);
        uint256 len = dataRange.length;
        DailyDataCache[] memory data = new DailyDataCache[](len);
        for(uint256 i = 0; i < len; i++){
            data[i] = decodeDailyData(dataRange[i]);
        }
        return data;
    }
    function getLastDataDay()
    private
    view
    returns(uint256)
    {
        uint256[13] memory globalInfo = hexInterface.globalInfo();
        uint256 lastDay = globalInfo[4];
        return lastDay;
    }
    function getInterestByStake(SStore memory s)
    private
    view
    returns (uint256)
    {
        uint256 b = s.lockedDay;
        uint256 e = getLastDataDay();
        if (b >= e) {
            return 0;
        } else {
            DailyDataCache[] memory data = getDataRange(b, e);
            return interestForRange(data, s.stakeShares);
        }
    }
    function getInterestByStakeId(address addr, uint40 stakeId)
    public
    view
    returns (uint256)
    {
        SStore memory s = getStakeByStakeId(addr, stakeId);
        return getInterestByStake(s);
    }
    function getTotalValueByStakeId(address addr, uint40 stakeId)
    public
    view
    returns (uint256)
    {
        SStore memory stake = getStakeByStakeId(addr, stakeId);
        uint256 interest = getInterestByStake(stake);
        return stake.stakedHearts + interest;
    }
    function getStakeByIndex(address addr, uint256 idx)
    private
    view
    returns (SStore memory)
    {
        uint40 stakeId;
        uint72 stakedHearts;
        uint72 stakeShares;
        uint16 lockedDay;
        uint16 stakedDays;
        uint16 unlockedDay;
        bool isAutoStake;
        (stakeId,
            stakedHearts,
            stakeShares,
            lockedDay,
            stakedDays,
            unlockedDay,
            isAutoStake) = hexInterface.stakeLists(addr, idx);
        return SStore(stakeId,
                        stakedHearts,
                        stakeShares,
                        lockedDay,
                        stakedDays,
                        unlockedDay,
                        isAutoStake);
    }
    function getStakeByStakeId(address addr, uint40 sid)
    private
    view
    returns (SStore memory)
    {
        uint40 stakeId;
        uint72 stakedHearts;
        uint72 stakeShares;
        uint16 lockedDay;
        uint16 stakedDays;
        uint16 unlockedDay;
        bool isAutoStake;
        uint256 stakeCount = hexInterface.stakeCount(addr);
        for(uint256 i = 0; i < stakeCount; i++){
            (stakeId,
            stakedHearts,
            stakeShares,
            lockedDay,
            stakedDays,
            unlockedDay,
            isAutoStake) = hexInterface.stakeLists(addr, i);
            if(stakeId == sid){
                return SStore(stakeId,
                                stakedHearts,
                                stakeShares,
                                lockedDay,
                                stakedDays,
                                unlockedDay,
                                isAutoStake);
            }
        }
    }
    function getStakeIndexById(address addr, uint40 sid)
        private
        view
        returns (uint)
    {
        uint40 stakeId;
        uint72 stakedHearts;
        uint72 stakeShares;
        uint16 lockedDay;
        uint16 stakedDays;
        uint16 unlockedDay;
        bool isAutoStake;
        uint256 stakeCount = hexInterface.stakeCount(addr);
        for(uint256 i = 0; i < stakeCount; i++){
            (stakeId,
            stakedHearts,
            stakeShares,
            lockedDay,
            stakedDays,
            unlockedDay,
            isAutoStake) = hexInterface.stakeLists(addr, i);
            if(stakeId == sid){
                return i;
            }
        }
    }
}
pragma solidity ^0.6.4;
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
pragma solidity ^0.6.4;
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