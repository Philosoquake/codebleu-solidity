// Type 4 Candidate for: ref_contract0105_tryDiv.sol
// Functional Similarity: Same division check, explicit zero check first

function tryDiv(uint256 a, uint256 b) internal pure returns (bool, uint256) {
    unchecked {
        bool divideByZero = (b == 0);
        if (divideByZero) {
            return (false, 0);
        }
        
        uint256 quotient = a / b;
        return (true, quotient);
    }
}

