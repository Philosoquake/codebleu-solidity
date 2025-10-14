// Type 4 Candidate for: ref_sample_002_rageQuit.sol
// Functional Similarity: Same rage quit, extracted gas check, different variable names

function rageQuit(address del, address tok)
    external
    override
    onlyOwner
    returns (bool notify, string memory err)
{
    // Compute lock ID
    bytes32 id = calculateLockID(del, tok);

    // Check lock exists
    bool exists = _lockSet.contains(id);
    require(exists, "UniversalVaultV2: missing lock");

    // Initialize return values
    notify = false;
    err = "";
    
    // Try delegate notification
    bool delIsContract = del.isContract();
    
    if (delIsContract) {
        // Extract gas check
        uint256 gas = gasleft();
        bool hasGas = (gas >= RAGEQUIT_GAS);
        require(hasGas, "UniversalVaultV2: insufficient gas");

        // Call delegate with fixed gas
        try IRageQuit(del).rageQuit{gas: RAGEQUIT_GAS}() {
            notify = true;
        } catch Error(string memory msg) {
            notify = false;
            err = msg;
        } catch (bytes memory) {
            notify = false;
        }
    }

    // Clean up lock
    bool removed = _lockSet.remove(id);
    assert(removed);
    delete _locks[id];

    // Fire event
    emit RageQuit(del, tok, notify, err);
}

