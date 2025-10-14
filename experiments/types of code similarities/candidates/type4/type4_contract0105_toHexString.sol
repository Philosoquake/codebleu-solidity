// Type 4 Candidate for: ref_contract0105_toHexString.sol
// Functional Similarity: Same hex conversion, different variable names and flow

function toHexString(uint256 num) internal pure returns (string memory) {
    if (num == 0) {
        return "0x00";
    }
    
    uint256 temp = num;
    uint256 byteCount = 0;
    
    while (temp != 0) {
        byteCount = byteCount + 1;
        temp = temp >> 8;
    }
    
    bytes memory result = new bytes(2 * byteCount + 2);
    result[0] = "0";
    result[1] = "x";
    
    uint256 idx = 2 * byteCount + 1;
    uint256 remaining = num;
    while (idx > 1) {
        result[idx] = _HEX_SYMBOLS[remaining & 0xf];
        remaining = remaining >> 4;
        idx = idx - 1;
    }
    
    require(remaining == 0, "Strings: hex len insufficient");
    return string(result);
}

