// Type 4 Candidate for: ref_contract0105_toHexStringFixed.sol
// Functional Similarity: Same hex conversion, completely different loop structure

function toHexString(uint256 val, uint256 len) internal pure returns (string memory) {
    bytes memory output = new bytes(2 * len + 2);
    output[0] = "0";
    output[1] = "x";
    
    uint256 position = 2 * len + 1;
    uint256 remaining = val;
    
    while (position > 1) {
        uint256 hexDigit = remaining & 0xf;
        output[position] = _HEX_SYMBOLS[hexDigit];
        remaining = remaining >> 4;
        position = position - 1;
    }
    
    require(remaining == 0, "Strings: hex length insufficient");
    return string(output);
}

