// Type 4 Candidate for: ref_sample_002_stakeERC721.sol
// Functional Similarity: Same staking logic, sequential checks with renamed variables

function stakeERC721(
    address vlt,
    address vltFactory,
    address tok,
    uint256 id,
    bytes calldata perm
) external override onlyOnline {
    // Validate vault
    bool vaultValid = isValidVault(vlt, vltFactory);
    require(vaultValid, "UniStakerV2: vault is not valid");

    // Register vault
    _vaultSet.add(vlt);
    
    // Get vault storage
    VaultData storage vData = _vaults[vlt];

    // Check stake limit
    uint256 currentTokenCount = vData.tokens.length();
    bool belowLimit = (currentTokenCount < MAX_TOKENS_STAKED_PER_VAULT);
    require(belowLimit, "UniStakerV2: MAX_TOKENS_STAKED_PER_VAULT reached");

    // Update vault token tracking
    vData.tokens.add(tok);
    uint256 currentStake = vData.tokenStake[tok];
    vData.tokenStake[tok] = currentStake.add(1);

    // Update global token tracking
    _allStakedTokens.add(tok);
    uint256 globalStake = stakedTokenTotal[tok];
    stakedTokenTotal[tok] = globalStake.add(1);

    // Transfer NFT to vault
    IERC721(tok).safeTransferFrom(msg.sender, vlt, id);
    
    // Lock in vault
    IUniversalVaultV2(vlt).lockERC721(tok, id, perm);

    // Handle reward program if active
    bool rewardActive = (lmRewards[tok].startedAt != 0);
    if (rewardActive) {
        address calc = lmRewards[tok].rewardCalcInstance;
        (,uint earned,) = IERC2917(calc).increaseProductivity(msg.sender, 1);
        uint256 currentEarned = earnedLMRewards[msg.sender][tok];
        earnedLMRewards[msg.sender][tok] = currentEarned.add(earned);
    }

    // Fire staked event
    emit Staked(vlt, tok, id);
}

