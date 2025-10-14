// Type 4 Candidate for: ref_sample_074_verifySignaturesOnWithdrawDataHash.sol
// Functional Similarity: Same signature check, explicit verification with renamed variables

function verifySignaturesOnWithdrawDataHash(
    bytes32 hash,
    bytes calldata sigA,
    bytes calldata sigB
) internal view {
    // Create commitment
    bytes32 typeHash = CommitmentType.WithdrawData;
    bytes32 commit = keccak256(abi.encode(typeHash, hash));
    
    // Check Alice signature
    address aliceAddr = alice;
    bool aliceOk = commit.checkSignature(sigA, aliceAddr);
    require(aliceOk, "CMCWithdraw: INVALID_ALICE_SIG");
    
    // Check Bob signature
    address bobAddr = bob;
    bool bobOk = commit.checkSignature(sigB, bobAddr);
    require(bobOk, "CMCWithdraw: INVALID_BOB_SIG");
}

