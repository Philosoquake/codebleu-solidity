// Type 3 Candidate for: ref_contract_0105_executeMetaTransaction.sol
// Structural Modification: Reorder event emission, extract one call variable

function executeMetaTransaction(
    address userAddress,
    bytes memory functionSignature,
    bytes32 sigR,
    bytes32 sigS,
    uint8 sigV
) public payable returns (bytes memory) {
    MetaTransaction memory metaTx = MetaTransaction({
        nonce: nonces[userAddress],
        from: userAddress,
        functionSignature: functionSignature
    });

    require(verify(userAddress, metaTx, sigR, sigS, sigV)); // signature do not match"

    // increase nonce for user (to avoid re-use)
    nonces[userAddress] = nonces[userAddress].add(1);

    // Append userAddress and relayer address at the end to extract it from calling context
    bytes memory callData = abi.encodePacked(functionSignature, userAddress);
    (bool success, bytes memory returnData) = address(this).call(callData);
    require(success); // should be successful

    // Emit event after execution (reordered)
    emit MetaTransactionExecuted(
        userAddress,
        payable(msg.sender),
        functionSignature
    );

    return returnData;
}
