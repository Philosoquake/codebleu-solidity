// Type 3 Candidate for: ref_contract_0106_toHexString.sol
// Structural Modification: Extract buffer initialization, reorder require statement

function toHexString(uint256 value, uint256 length)
    internal
    pure
    returns (string memory)
{
    // Extract buffer size calculation
    uint256 bufferLength = 2 * length + 2;
    bytes memory buffer = new bytes(bufferLength);
    buffer[0] = "0";
    buffer[1] = "x";
    
    for (uint256 i = 2 * length + 1; i > 1; --i) {
        buffer[i] = _HEX_SYMBOLS[value & 0xf];
        value >>= 4;
    }
    
    // Validation (same logic, same position)
    require(value == 0, "Strings: hex length insufficient");
    return string(buffer);
}
