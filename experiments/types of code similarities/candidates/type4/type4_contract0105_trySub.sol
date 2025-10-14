// Type 4 Candidate for: ref_contract0105_trySub.sol
// Functional Similarity: Same subtraction check, different validation order

function trySub(uint256 a, uint256 b) internal pure returns (bool, uint256) {
    unchecked {
        bool isValid = b <= a;
        if (!isValid) {
            return (false, 0);
        }
        uint256 difference = a - b;
        return (true, difference);
    }
}

