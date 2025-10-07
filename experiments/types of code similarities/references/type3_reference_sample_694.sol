pragma solidity >=0.7.0 <0.8.0;

library SafeMathChainlink {
    function init_session() onlyOperator public {
        
        require(currentSession == nextSession -1, 'SESSION_ALREADY_OPEN');
        // require(transmutation_sessions[currentSession].complete == true, 'WAIT_FOR_PREV_SESSION');
        
        currentSession = nextSession;
        
        token_prices[currentSession][0] = getUniTokenPrice(tokens[0].pairAddress, 0); // XPB
        token_prices[currentSession][1] = getUniTokenPrice(tokens[1].pairAddress, 0); // LINK
        token_prices[currentSession][2] = getUniTokenPrice(tokens[2].pairAddress, 0); // PRIA
        token_prices[currentSession][3] = getUniTokenPrice(tokens[3].pairAddress, 0); // GNO
        token_prices[currentSession][4] = getUniTokenPrice(tokens[4].pairAddress, 0); // COMP
        token_prices[currentSession][5] = getUniTokenPrice(tokens[5].pairAddress, 1);  // MEME
        token_prices[currentSession][6] = 1e9;                                            // WETH
        token_prices[currentSession][7] = getUniTokenPrice(tokens[7].pairAddress, 2); //WBTC
        
        transmutation_sessions[currentSession] = Transmute_registry_blueprint({ 
                                                                                randReqId: 0,
                                                                                randomness: 0,
                                                                                timestamp_init: uint32(block.timestamp),
                                                                                timestamp_end: 0,
                                                                                complete: false,
                                                                                vrf: false,
                                                                                total_entries: 0,
                                                                                total_xpb: 0
                                                                                                });
    }
  function _transferOwnership(address newOwner)  internal {
    owner = newOwner;
    
  }
  function rawFulfillRandomness(bytes32 requestId, uint256 randomness) external {
    require(msg.sender == vrfCoordinator, "Only VRFCoordinator can fulfill");
    fulfillRandomness(requestId, randomness);
  }
    function modify_token(uint8 _token, address _tokenAddress, address _pairAddress, uint64 _amount, bool _enabled  ) onlyOwner public {
        
        tokens[_token] = Tokens_blueprint({ 
                                                   tokenAddress: _tokenAddress,
                                                   pairAddress: _pairAddress,
                                                   amount: _amount, // 9 decs
                                                   enabled: _enabled
            
                                                                });
                                                                
                                                                // add events
    }
    function recoverERC20Tokens(address _token, address _to, uint _value) public onlyOwner() {
        IERC20(_token).transfer(_to, _value);
    }
    function submit_transmutation(uint8 formula, uint64 amount) public {
        
        require(EngineParameters.enabled == true, 'TRANSMUTATION_ENGINE_DISABLED');
        require(amount > 0, 'CMON_REALLY');
        require(currentSession == nextSession, 'SESSION_NOT_OPEN');
        require(tokens[formula].enabled == true, 'FORMULA_NOT_ENABLED');
        require(transmutation_sessions[currentSession].total_entries <= EngineParameters.maxAlchemists, 'ROUND_IS_FULL');
        
        
        IERC20(tokens[0].tokenAddress).transferFrom(msg.sender, EngineParameters.rewardsVault, amount*1e9);
        
        uint16 this_entry = transmutation_sessions[currentSession].total_entries + 1;
        uint64 total_xpb = transmutation_sessions[currentSession].total_xpb + amount;
        transmutation_sessions[currentSession].total_entries = this_entry;
        transmutation_sessions[currentSession].total_xpb = total_xpb;
        
        uint256 sentEtherValue = uint256(token_prices[currentSession][0]).mul(amount);  // 18dec 
        
        uint256 rewardEtherValue = uint256(token_prices[currentSession][formula]).mul(tokens[formula].amount).div(1e9);   
        
        uint256 transmuteChance = sentEtherValue.div(rewardEtherValue).mul(100-EngineParameters.alchemyCut).mul(65535).div(100).div(1e9);
        
        if(transmuteChance >= 65535){ 
            transmuteChance = 65535; 
        } 
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    
}
    function isOwner(address account) public view returns(bool) {
        return account == owner;
    }
    function modify_params(address _rewardsVault, uint8 _alchemyCut, uint8 _minAlchemists, uint16 _maxAlchemists, uint16 _minXpb, uint16 _minTime, bool _enabled  ) onlyOwner public {
        
        EngineParameters = Engine_params({ 
                                                   rewardsVault: _rewardsVault,
                                                   alchemyCut: _alchemyCut,
                                                   minAlchemists: _minAlchemists,
                                                   maxAlchemists: _maxAlchemists,
                                                   minXpb: _minXpb,
                                                   minTime: _minTime,
                                                   enabled: _enabled
                                                   
                                                                });
                                                                
    }
  function transferFrom(address from, address to, uint256 value) external returns (bool success);
}
    function fulfillRandomness(bytes32 requestId, uint randomness) internal override {
        
        if(transmutation_sessions[currentSession].randReqId == requestId){
            transmutation_sessions[currentSession].randomness = uint16(randomness);     // obtain 5 digit randomness (0 - 65535)
            transmutation_sessions[currentSession].vrf = true;
        }
  function mul(uint256 a, uint256 b) internal pure returns (uint256) {
    // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
    // benefit is lost if 'b' is also tested.
    // See: https://github.com/OpenZeppelin/openzeppelin-solidity/pull/522
    if (a == 0) {
      return 0;
    }
  function div(uint256 a, uint256 b) internal pure returns (uint256) {
    // Solidity only automatically asserts when dividing by 0
    require(b > 0, "SafeMath: division by zero");
    uint256 c = a / b;
    // assert(a == b * c + a % b); // There is no case in which this doesn't hold

    return c;
  }
  function _addOperator(address account) internal {
    operator = account;
    }
        bool vrf;      // marked as true when the VRF callback function is triggered and the transmutation attempt is complete
        bool complete;      
    }
    function isOperator(address account) public view returns(bool) {
    return account == operator;
    }
  function requestRandomness(bytes32 _keyHash, uint256 _fee, uint256 _seed)
    internal returns (bytes32 requestId)
  {
    LINK.transferAndCall(vrfCoordinator, _fee, abi.encode(_keyHash, _seed));
    // This is the seed passed to VRFCoordinator. The oracle will mix this with
    // the hash of the block containing this request to obtain the seed/input
    // which is finally passed to the VRF cryptographic machinery.
    uint256 vRFSeed  = makeVRFInputSeed(_keyHash, _seed, address(this), nonces[_keyHash]);
    // nonces[_keyHash] must stay in sync with
    // VRFCoordinator.nonces[_keyHash][this], which was incremented by the above
    // successful LINK.transferAndCall (in VRFCoordinator.randomnessRequest).
    // This provides protection against the user repeating their input seed,
    // which would result in a predictable/duplicate output, if multiple such
    // requests appeared in the same block.
    nonces[_keyHash] = nonces[_keyHash].add(1);
    return makeRequestId(_keyHash, vRFSeed);
  }
    function getUniTokenPrice(address  _pair, uint8 _exc) public view returns(uint64 price){
        
        (uint256 reserve0, uint256 reserve1, uint32 blockTimestampLast) = IUniswapV2Pair(_pair).getReserves();
        if(_exc == 1){
           price = uint64(reserve0.div(10*reserve1));
        } else if(_exc == 2){
            price = uint64(reserve1.div(10*reserve0));
        } else {
        price = uint64(reserve1.mul(1e9).div(reserve0));
    }
  function add(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a + b;
    require(c >= a, "SafeMath: addition overflow");

    return c;
  }
  function mod(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b != 0, "SafeMath: modulo by zero");
    return a % b;
  }
    function addOperator(address account) public onlyOwner {
    _addOperator(account);
    }
  function makeRequestId(
    bytes32 _keyHash, uint256 _vRFInputSeed) internal pure returns (bytes32) {
    return keccak256(abi.encodePacked(_keyHash, _vRFInputSeed));
  }
    function complete_session(bool _distribute) onlyOperator public {
        
        require(currentSession == nextSession-1, 'SESSION_STILL_OPEN');
        require(transmutation_sessions[currentSession].complete == false, 'NO');
        
        if(_distribute == false){
            
            // do manual distribution for this round. 
            
        } else {
            
        if(transmutation_sessions[currentSession].vrf == true){
            uint16 i = 0;
            for (i = 0; i <= transmutation_sessions[currentSession].total_entries ; i++) { 
         if(transmutation_sessions_entries[currentSession][i].chance >= transmutation_sessions[currentSession].randomness){
             
             address _rewardAddress = tokens[transmutation_sessions_entries[currentSession][i].reward].tokenAddress;
             address _alchemistAddress = transmutation_sessions_entries[currentSession][i].alchemist;
             uint256 _rewardAmt = tokens[transmutation_sessions_entries[currentSession][i].reward].amount*1e9;
             
             IERC20(_rewardAddress).transferFrom(EngineParameters.rewardsVault, _alchemistAddress, _rewardAmt);
         }      
  function makeVRFInputSeed(bytes32 _keyHash, uint256 _userSeed,
    address _requester, uint256 _nonce)
    internal pure returns (uint256)
  {
    return  uint256(keccak256(abi.encode(_keyHash, _userSeed, _requester, _nonce)));
  }
    function close_session() onlyOperator public {
        
        require(currentSession == nextSession, 'SESSION_NOT_OPEN');
        
        require(block.timestamp >= (transmutation_sessions[currentSession].timestamp_init + EngineParameters.minTime), 'MIN_TIME_NOT_ELAPSED' );
        
        bytes32 reqId = requestRandomness(keyHash, fee, block.timestamp);
        
        transmutation_sessions[currentSession].randReqId = reqId;
        
        transmutation_sessions[currentSession].timestamp_end = uint32(block.timestamp);
        
        nextSession = nextSession +1;
        
    }
    function initialize(address, address) external;
}
  function sub(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b <= a, "SafeMath: subtraction overflow");
    uint256 c = a - b;

    return c;
  }
    function transferOwnership(address newOwner) public onlyOwner  {
        
    _transferOwnership(newOwner);
    }
    
    

}