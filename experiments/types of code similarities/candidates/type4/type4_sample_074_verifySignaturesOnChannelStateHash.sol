// Type 4 Candidate for: ref_sample_074_verifySignaturesOnChannelStateHash.sol
// Functional Similarity: Same verification, step-by-step with renamed variables

function verifySignaturesOnChannelStateHash(
    CoreChannelState calldata state,
    bytes32 hash,
    bytes calldata sigA,
    bytes calldata sigB
) internal pure {
    // Build commitment hash
    bytes32 typeHash = CommitmentType.ChannelState;
    bytes32 commit = keccak256(abi.encode(typeHash, hash));
    
    // Verify Alice's signature
    address alice = state.alice;
    bool aliceValid = commit.checkSignature(sigA, alice);
    require(aliceValid, "CMCAdjudicator: INVALID_ALICE_SIG");
    
    // Verify Bob's signature
    address bob = state.bob;
    bool bobValid = commit.checkSignature(sigB, bob);
    require(bobValid, "CMCAdjudicator: INVALID_BOB_SIG");
}

