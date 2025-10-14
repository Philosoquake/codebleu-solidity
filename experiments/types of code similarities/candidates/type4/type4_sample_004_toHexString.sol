// Type 4 Candidate for: ref_sample_004_toHexString.sol
// Functional Similarity: Same hex conversion, while loop with renamed variables

function toHexString(uint256 val, uint256 len)
    internal
    pure
    returns (string memory)
{
    // Calculate buffer size
    uint256 size = 2 * len + 2;
    bytes memory buf = new bytes(size);
    
    // Set hex prefix
    buf[0] = "0";
    buf[1] = "x";
    
    // Convert using while loop (instead of for)
    uint256 pos = 2 * len + 1;
    uint256 remaining = val;
    
    while (pos > 1) {
        uint256 digit = remaining & 0xf;
        buf[pos] = _HEX_SYMBOLS[digit];
        remaining = remaining >> 4;
        pos = pos - 1;
    }
    
    // Validate conversion complete
    bool complete = (remaining == 0);
    require(complete, "Strings: hex length insufficient");
    
    return string(buf);
}

