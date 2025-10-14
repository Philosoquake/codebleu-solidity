// Type 3 Candidate for: ref_sample_002_isValidSignature.sol
// Structural Modification: Extract selector, reorder contract/EOA checks

function isValidSignature(
    address signer,
    bytes32 hash,
    bytes memory signature
) internal view returns (bool) {
    // Extract selector early
    bytes4 selector = IERC1271.isValidSignature.selector;
    
    if (Address.isContract(signer)) {
        (bool success, bytes memory returndata) =
            signer.staticcall(abi.encodeWithSelector(selector, hash, signature));
        return success && abi.decode(returndata, (bytes4)) == selector;
    } else {
        return ECDSA.recover(hash, signature) == signer;
    }
}
