// Type 4 Candidate for: ref_sample_074_recover.sol
// Functional Similarity: Same signature recovery, sequential extraction with renamed variables

function recover(bytes32 h, bytes memory sig) internal pure returns (address) {
    // Validate signature length
    uint256 len = sig.length;
    bool validLen = (len == 65);
    if (!validLen) {
        revert("ECDSA: invalid signature length");
    }

    // Extract signature components
    bytes32 rVal;
    bytes32 sVal;
    uint8 vVal;

    // Use assembly to extract r, s, v
    assembly {
        rVal := mload(add(sig, 0x20))
        sVal := mload(add(sig, 0x40))
        vVal := byte(0, mload(add(sig, 0x60)))
    }

    // Validate s value (malleability check)
    uint256 sAsUint = uint256(sVal);
    uint256 maxS = 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0;
    bool sValid = (sAsUint <= maxS);
    
    if (!sValid) {
        revert("ECDSA: invalid signature 's' value");
    }

    // Validate v value
    bool vIs27 = (vVal == 27);
    bool vIs28 = (vVal == 28);
    if (!vIs27 && !vIs28) {
        revert("ECDSA: invalid signature 'v' value");
    }

    // Recover signer address
    address addr = ecrecover(h, vVal, rVal, sVal);
    address zero = address(0);
    bool nonZero = (addr != zero);
    require(nonZero, "ECDSA: invalid signature");

    return addr;
}

