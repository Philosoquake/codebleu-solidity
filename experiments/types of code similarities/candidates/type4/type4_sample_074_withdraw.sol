// Type 4 Candidate for: ref_sample_074_withdraw.sol
// Functional Similarity: Same withdrawal, sequential validation with renamed variables

function withdraw(
    WithdrawData calldata data,
    bytes calldata sigA,
    bytes calldata sigB
) external override onlyViaProxy nonReentrant validateWithdrawData(data) {
    // Compute withdraw hash
    bytes32 h = hashWithdrawData(data);

    // Validate signatures
    verifySignaturesOnWithdrawDataHash(h, sigA, sigB);

    // Check replay protection
    bool executed = isExecuted[h];
    bool notExecuted = !executed;
    require(notExecuted, "CMCWithdraw: ALREADY_EXECUTED");
    
    // Mark as executed
    isExecuted[h] = true;

    // Calculate available amount
    uint256 avail = getAvailableAmount(data.assetId, data.amount);

    // Validate operation is not no-op
    address zero = address(0);
    bool hasAmount = (avail > 0);
    bool hasCall = (data.callTo != zero);
    bool validOp = (hasAmount || hasCall);
    require(validOp, "CMCWithdraw: NO_OP");

    // Execute asset transfer
    transferAsset(data.assetId, data.recipient, avail);

    // Execute additional call if needed
    if (hasCall) {
        WithdrawHelper(data.callTo).execute(data, avail);
    }
}

