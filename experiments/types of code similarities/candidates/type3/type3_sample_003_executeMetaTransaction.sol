// Type 3 Candidate for: ref_sample_003_executeMetaTransaction.sol
// Structural Modification: Extract nonce operations, separate signature verification, reorder event emission

function executeMetaTransaction(
    address userAddress,
    bytes memory functionSignature,
    bytes32 sigR,
    bytes32 sigS,
    uint8 sigV
) public payable returns (bytes memory) {
    // Get current nonce
    uint256 currentNonce = nonces[userAddress];
    
    // Build meta transaction
    MetaTransaction memory metaTx = MetaTransaction({
        nonce: currentNonce,
        from: userAddress,
        functionSignature: functionSignature
    });

    // Verify signature (extracted)
    bool signatureValid = verify(userAddress, metaTx, sigR, sigS, sigV);
    require(signatureValid); // signature do not match

    // Prepare call data
    bytes memory callData = abi.encodePacked(functionSignature, userAddress);
    address target = address(this);
    
    // Execute call
    (bool success, bytes memory returnData) = target.call(callData);
    require(success); // should be successful

    // Update nonce after successful execution (reordered)
    uint256 nextNonce = currentNonce.add(1);
    nonces[userAddress] = nextNonce;

    // Emit event after execution (moved)
    address relayer = payable(msg.sender);
    emit MetaTransactionExecuted(userAddress, relayer, functionSignature);

    return returnData;
}

