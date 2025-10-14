// Type 3 Candidate for: ref_contract0105_toString.sol
// Structural Modifications: Split loops, extract digit counting, change loop structure

function toString(uint256 value) internal pure returns (string memory) {
    if (value == 0) {
        return "0";
    }
    
    // Count digits first
    uint256 digitCount = 0;
    uint256 tempValue = value;
    while (tempValue > 0) {
        digitCount = digitCount + 1;
        tempValue = tempValue / 10;
    }
    
    // Create buffer
    bytes memory result = new bytes(digitCount);
    
    // Fill buffer from right to left
    uint256 currentValue = value;
    uint256 position = digitCount;
    while (currentValue > 0) {
        position = position - 1;
        uint256 digit = currentValue % 10;
        uint8 asciiCode = uint8(48 + digit);
        result[position] = bytes1(asciiCode);
        currentValue = currentValue / 10;
    }
    
    return string(result);
}

