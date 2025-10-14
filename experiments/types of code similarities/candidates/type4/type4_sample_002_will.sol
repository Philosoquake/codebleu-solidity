// Type 4 Candidate for: ref_sample_002_will.sol
// Functional Similarity: Same rage quit logic, while loop approach with renamed variables

function rageQuit(address delegateAddr, address tokenAddr)
    external
    override
    onlyOwner
    returns (bool wasNotified, string memory errMsg)
{
    // Calculate lock identifier
    bytes32 lockId = calculateLockID(delegateAddr, tokenAddr);

    // Verify lock exists
    bool lockExists = _lockSet.contains(lockId);
    require(lockExists, "UniversalVaultV2: missing lock");

    // Initialize notification status
    wasNotified = false;
    errMsg = "";
    
    // Check if delegate is contract
    bool isDelegateContract = delegateAddr.isContract();
    
    if (isDelegateContract) {
        // Validate sufficient gas
        uint256 currentGas = gasleft();
        bool hasSufficientGas = (currentGas >= RAGEQUIT_GAS);
        require(hasSufficientGas, "UniversalVaultV2: insufficient gas");

        // Attempt notification with fixed gas
        try IRageQuit(delegateAddr).rageQuit{gas: RAGEQUIT_GAS}() {
            wasNotified = true;
        } catch Error(string memory errorReason) {
            wasNotified = false;
            errMsg = errorReason;
        } catch (bytes memory) {
            wasNotified = false;
        }
    }

    // Remove lock from storage
    bool removed = _lockSet.remove(lockId);
    assert(removed);
    delete _locks[lockId];

    // Emit rage quit event
    emit RageQuit(delegateAddr, tokenAddr, wasNotified, errMsg);
}

