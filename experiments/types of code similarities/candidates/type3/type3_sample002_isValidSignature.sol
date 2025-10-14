// Type 3 Candidate for: ref_sample_002_isValidSignature.sol
// Structural Modification: Extract contract check, separate EOA/contract paths, add intermediate variables

function isValidSignature(
    address signer,
    bytes32 hash,
    bytes memory signature
) internal view returns (bool) {
    // Check if signer is contract
    bool signerIsContract = Address.isContract(signer);
    
    if (signerIsContract) {
        // Contract signature validation path
        bytes4 selector = IERC1271.isValidSignature.selector;
        bytes memory callData = abi.encodeWithSelector(selector, hash, signature);
        
        // Execute static call
        (bool success, bytes memory returndata) = signer.staticcall(callData);
        
        // Validate response
        if (success) {
            bytes4 returnedSelector = abi.decode(returndata, (bytes4));
            bool selectorsMatch = (returnedSelector == selector);
            return selectorsMatch;
        } else {
            return false;
        }
    } else {
        // EOA signature validation path
        address recoveredSigner = ECDSA.recover(hash, signature);
        bool signatureValid = (recoveredSigner == signer);
        return signatureValid;
    }
}

