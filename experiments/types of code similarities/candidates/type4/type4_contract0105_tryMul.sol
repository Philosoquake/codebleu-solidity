// Type 4 Candidate for: ref_contract0105_tryMul.sol
// Functional Similarity: Same multiplication overflow check, reordered logic

function tryMul(uint256 a, uint256 b) internal pure returns (bool, uint256) {
    unchecked {
        if (a == 0) {
            return (true, 0);
        }
        
        uint256 product = a * b;
        bool overflowed = (product / a) != b;
        
        if (overflowed) {
            return (false, 0);
        }
        
        return (true, product);
    }
}

