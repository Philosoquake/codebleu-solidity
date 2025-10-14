// Type 3 Candidate for: ref_contract0105_tryAdd.sol
// Structural Modifications: Extract overflow check, split return logic, add intermediate variables

function tryAdd(uint256 a, uint256 b) internal pure returns (bool, uint256) {
    unchecked {
        uint256 sum = a + b;
        
        bool hasOverflow = sum < a;
        if (hasOverflow) {
            uint256 errorValue = 0;
            return (false, errorValue);
        }
        
        bool success = true;
        uint256 result = sum;
        return (success, result);
    }
}

