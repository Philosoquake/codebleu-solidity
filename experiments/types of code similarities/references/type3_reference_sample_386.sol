/**
 *Submitted for verification at Etherscan.io on 2020-10-04
*/

/**
 *Submitted for verification at Etherscan.io on 2020-10-04
*/

/**
 *Submitted for verification at Etherscan.io on 2020-10-01
*/

pragma solidity 0.6.3;



abstract contract Context {
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }
    function addLp(uint256 _allocPoint, IERC20 _lpToken) public onlyOwner {   
        uint256 lastRewardTime = block.timestamp > starttime ? block.timestamp : starttime;
        //totalAllocPoint = totalAllocPoint.add(_allocPoint);
        poolInfo.push(PoolInfo({
            lpToken: _lpToken,
            allocPoint: _allocPoint,
            lastRewardTime: lastRewardTime,
            accLefPerShare: 0,
			totalPool:0
        }));		
    }
    function owner() public view returns (address) {
        return _owner;
    }
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);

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
    function pendingLef(uint256 _pid, address _user) public view returns (uint256) {
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][_user];
        uint256 accLefPerShare = pool.accLefPerShare;
        uint256 lpSupply = pool.totalPool;
        if (block.timestamp > pool.lastRewardTime && lpSupply != 0) {
            uint256 multiplier =  getMultiplier(pool.lastRewardTime, block.timestamp);
            uint256 lefReward = multiplier.mul(rewardRate).mul(pool.allocPoint).div(totalAllocPoint);
            accLefPerShare = pool.accLefPerShare.add(lefReward.mul(1e18).div(lpSupply));
        }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value, string memory errorMessage) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        require(isContract(target), "Address: call to non-contract");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ value: value }(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }
	function setTotalAllocPoint(uint256 _totalAllocPoint) public onlyOwner{
		totalAllocPoint = _totalAllocPoint;
	}
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }
    function _verifyCallResult(bool success, bytes memory returndata, string memory errorMessage) private pure returns(bytes memory) {
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly

                // solhint-disable-next-line no-inline-assembly
                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
	function updateVipPool(address _user) internal {
		address _referrer = users[_user].referrer;
		for(uint i = 1;i < 3;i++){
			if(isUserExists(_referrer) && _referrer != address(0)){
				uint256 vip = getVipLevel(_referrer);
				uint256 _vip = users[_referrer].vip;
				uint256 skip_num ;
				if(vip > _vip){
					skip_num =  vip.sub(_vip);
				}else if(vip < _vip){
					skip_num =  _vip.sub(vip);
				}
	function getVipLevel(address _user) public view returns(uint256){
		uint256 vip = 0;
		if(isUserExists(_user)){
			uint256 directReferAmount = users[_user].referAmount[0];
		//	uint256 indirectReferAmount = users[_user].referAmount[1];
			for(uint256 i = 1;i<=3;i++){
				if(directReferAmount < vipLevel[i]){
					return vip;
				} else {
					vip = i;
				}				
	function getReferAmount(address _user,uint256 _index) public view returns(uint256){
		if(isUserExists(_user)){
			return	users[_user].referAmount[_index];
		}
	function getAllDeposit(address _user) public view returns (uint256) {
		uint256 result = 0;
		for(uint256 i = 0;i< poolInfo.length;i++ ){
			UserInfo storage user = userInfo[i][_user];		
			result = result.add(user.amount);
		}
	function setVipLevel(uint level,uint256 amount) public onlyOwner {

		if(vipLevalLength < 3){
		
			vipLevalLength++;
		
    	//	uint256 vip1 = 0;
	    //   uint256 vip2 = 0;
		//	uint256 vip3 = 0;
		//  
		//	for(uint i = 1;i < vipLevalLength;i++){
		//		address regAddr = regisUser[i];
		//		uint256 vip = getVipLeval(regAddr);
		//		if(vip == 1){
		//		    vip1 ++;
		//		}else if(vip == 2){
		//		    vip2 ++;
		//		}else if(vip == 3){
		//		    vip3 ++;
		//		}
		//		
		//	}
		//	vipPoolInfo[1].vipNumber = vip1;
		//	vipPoolInfo[2].vipNumber = vip2;
		//	vipPoolInfo[3].vipNumber = vip3;
		//	for(uint i = 1;i < vipLevalLength;i++){
		//		updateVipPool(regisUser[i]);
		//	}
		}
    function _msgSender() internal view virtual returns (address payable) {
        return msg.sender;
    }
    function getMultiplier(uint256 _from, uint256 _to) public view returns (uint256) {
        if (_to <= periodFinish) {
            return _to.sub(_from).mul(BONUS_MULTIPLIER);
        } else if (_from >= periodFinish) {
            return _to.sub(_from);
        } else {
            return periodFinish.sub(_from).mul(BONUS_MULTIPLIER).add(
                _to.sub(periodFinish)
            );
        }
    function isUserExists(address user) public view returns (bool) {
		return (users[user].id != 0);
    }
    function safeDecreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 newAllowance = token.allowance(address(this), spender).sub(value, "SafeERC20: decreased allowance below zero");
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
    }
    function safeTransferFrom(IERC20 token, address from, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transferFrom.selector, from, to, value));
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
	function registrationExt(address referrerAddress) external {
        registration(msg.sender, referrerAddress);
    }
    function getReward(uint256 _pid) public  {

		PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        uint256 accLefPerShare = pool.accLefPerShare;
        uint256 lpSupply = pool.totalPool;
        if (block.timestamp > pool.lastRewardTime && lpSupply != 0) {
            uint256 multiplier =  getMultiplier(pool.lastRewardTime, block.timestamp);
            uint256 lefReward = multiplier.mul(rewardRate).mul(pool.allocPoint).div(totalAllocPoint);
            accLefPerShare = pool.accLefPerShare.add(lefReward.mul(10e18).div(lpSupply));
        }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function initContract (IERC20 _lef,uint256 _rewardRate,uint256 _starttime,uint256 _periodFinish,address _defaultReferAddr) public onlyOwner{	
		require(initialized == false,"has initialized");
        lef = _lef;
		rewardRate = _rewardRate;
		starttime = _starttime;
		periodFinish = _periodFinish;
		defaultReferAddr =  _defaultReferAddr;
	
		User memory user = User({
            id: 1,
            referrer: address(0),
            referAmount:new uint256[](2),
			referReward:0,
			totalReward:0,
			referRewardPerTokenPaid:0,
			vip:0
        });		
		users[defaultReferAddr] = user;	
		
		regisUser[1] = 	defaultReferAddr;
		initialized = true;	
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-value
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function safeIncreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 newAllowance = token.allowance(address(this), spender).add(value);
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
    }
    function registration(address userAddress, address referrerAddress) private {
       //require(msg.value == 0.05 ether, "registration cost 0.05");
        require(!isUserExists(userAddress), "user exists");
        require(isUserExists(referrerAddress), "referrer not exists");
        
        uint32 size;
        assembly {
            size := extcodesize(userAddress)
        }
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }
    function poolLength() external view returns (uint256) {
        return poolInfo.length;
    }
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }
    function functionStaticCall(address target, bytes memory data, string memory errorMessage) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-contract");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.staticcall(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function safeTransfer(IERC20 token, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transfer.selector, to, value));
    }
    function deposit(uint256 _pid, uint256 _amount) public checkStart checkhalve{

		require(isUserExists(msg.sender), "user don't exists");		
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        updatePool(_pid,msg.sender);	
		
        if(_amount > 0) {
           pool.lpToken.safeTransferFrom(address(msg.sender), address(this), _amount);
            user.amount = user.amount.add(_amount);
			user.updateTime = block.timestamp;
			user.pid = _pid;
			pool.totalPool = pool.totalPool.add(_amount);   		
	
			address _referrer = users[msg.sender].referrer;
			for(uint256 i = 0;i<2;i++){				
				if(_referrer!= address(0) && isUserExists(_referrer)){
					users[_referrer].referAmount[i] += _amount;					
					_referrer = users[_referrer].referrer;
				}
	function getReferReward(address _referrer) public view returns(uint256){
	//	require(isUserExists(_referrer), "user exists");
		uint256 pengdingReward = 0;
		if(!isUserExists(_referrer)){
		  return pengdingReward;
		}
	function allLefAmount(address _user) public view returns (uint256) {
		uint256 result = 0;
		for(uint256 i = 0;i< poolInfo.length;i++ ){
			UserInfo storage user = userInfo[i][_user];
			result = result.add(pendingLef(i,_user).add(user.rewardPaid));
		}
    function safeLefTransfer(address _to, uint256 _amount) internal {
        uint256 lefBal = lef.balanceOf(address(this));
        if (_amount > lefBal) {
            lef.transfer(_to, lefBal);
        } else {
            lef.transfer(_to, _amount);
        }
    function functionDelegateCall(address target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        require(isContract(target), "Address: delegate call to non-contract");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.delegatecall(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }
    function set(uint256 _pid, uint256 _allocPoint) public onlyOwner {

        totalAllocPoint = totalAllocPoint.sub(poolInfo[_pid].allocPoint).add(_allocPoint);
        poolInfo[_pid].allocPoint = _allocPoint;
    }
	function pendingAllLef(address _user) public view returns (uint256) {
		uint256  result = 0;
		for(uint256 i = 0;i< poolInfo.length;i++ ){
			result = result.add(pendingLef(i,_user));
		}
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        // We need to perform a low level call here, to bypass Solidity's return data size checking mechanism, since
        // we're implementing it ourselves. We use {Address.functionCall} to perform this call, which verifies that
        // the target address contains contract code and also asserts for success in the low-level call.

        bytes memory returndata = address(token).functionCall(data, "SafeERC20: low-level call failed");
        if (returndata.length > 0) { // Return data is optional
            // solhint-disable-next-line max-line-length
            require(abi.decode(returndata, (bool)), "SafeERC20: ERC20 operation did not succeed");
        }
    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
	function drawReferPending() public{
		require(isUserExists(msg.sender), "user exists");
		

		require(getAllDeposit(msg.sender) > drawPending_threshold,"must mt 2000 * 1e18");


		uint256 pengdingReward = 0;

		uint256 vip = getVipLevel(msg.sender);

		if(vip >0){		
			VipPoolInfo storage vipPool = vipPoolInfo[vip];
			User storage user = users[msg.sender];
			uint256 rewardPerTokenStored = vipPool.rewardPerTokenStored;
			uint256 lpSupply = vipPool.vipNumber;
			if (block.timestamp > vipPool.lastTime && lpSupply != 0) {
				uint256 multiplier = getMultiplier(vipPool.lastTime, block.timestamp);
				uint256 lefReward = multiplier.mul(rewardRate).mul(vipPool.allocPoint).div(totalAllocPoint);				
				rewardPerTokenStored = rewardPerTokenStored.add(lefReward.div(lpSupply));
			}				
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        // solhint-disable-next-line no-inline-assembly
        assembly { size := extcodesize(account) }
        return size > 0;
    }
    function functionCall(address target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function safeApprove(IERC20 token, address spender, uint256 value) internal {
        // safeApprove should only be called when setting an initial allowance,
        // or when resetting it to zero. To increase and decrease it, use
        // 'safeIncreaseAllowance' and 'safeDecreaseAllowance'
        // solhint-disable-next-line max-line-length
        require((value == 0) || (token.allowance(address(this), spender) == 0),
            "SafeERC20: approve from non-zero to non-zero allowance"
        );
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, value));
    }
	function setRewardRate(uint256 _rewardRate) public onlyOwner {
		rewardRate = _rewardRate;	
	} 
	function addVipPoolPoint(uint256 _vipIndex,uint256 _allocPoint) public onlyOwner {
        uint256 lastTime = block.timestamp > starttime ? block.timestamp : starttime;
		vipPoolInfo[_vipIndex].allocPoint = _allocPoint;
		if(vipPoolInfo[_vipIndex].lastTime == 0){
			vipPoolInfo[_vipIndex].lastTime = lastTime;
		}
    function withdraw(uint256 _pid, uint256 _amount) public checkhalve{
		
		
		UserInfo storage user = userInfo[_pid][msg.sender];
		if(_pid != 0 && _pid < 3){
			require(block.timestamp > DURATIONS[_pid].add(user.updateTime),"");	
		}
    function updatePool(uint256 _pid,address _user) internal {
        PoolInfo storage pool = poolInfo[_pid];
        if (block.timestamp <= pool.lastRewardTime) {
            return;
        }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }
	function setDrawReferThreshold(uint256 _threshold) public onlyOwner{
		drawPending_threshold = _threshold;
	}
    }   
	modifier checkhalve(){
        if (totalMinted >= 500000 *1e18) {
			
	//		initreward = initreward.mul(50).div(100);
           rewardRate = rewardRate.mul(90).div(100);
		   totalMinted = 0;
    //        periodFinish = periodFinish.add(DURATION);
           
        }
       _;
   }
	
	modifier checkStart(){
       require(block.timestamp  > starttime,"not start");
       _;
    }

    // Update dev address by the previous dev.

}