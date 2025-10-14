// Extracted from: token_contracts/contract_0105.sol
// Contract: SafeMath library
// Function: tryDiv

function tryDiv(uint256 a, uint256 b) internal pure returns (bool, uint256) {
    unchecked {
        if (b == 0) return (false, 0);
        return (true, a / b);
    }
}
