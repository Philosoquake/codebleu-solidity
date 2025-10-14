// Extracted from: token_contracts/contract_0105.sol
// Contract: SafeMath library
// Function: tryAdd
// Approximate lines: ~50-56

function tryAdd(uint256 a, uint256 b) internal pure returns (bool, uint256) {
    unchecked {
        uint256 c = a + b;
        if (c < a) return (false, 0);
        return (true, c);
    }
}

