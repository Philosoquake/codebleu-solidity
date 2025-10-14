// Type 3 Candidate for: ref_sample_002_unlock.sol
// Structural Modification: Extract lockID early, reorder nonce increment

function unlock(
    address token,
    uint256 amount,
    bytes calldata permission
)
    external
    override
    onlyValidSignature(
        getPermissionHash(UNLOCK_TYPEHASH, msg.sender, token, amount, _nonce),
        permission
    )
{
    // get lock id (same position)
    bytes32 lockID = calculateLockID(msg.sender, token);

    // validate existing lock
    require(_lockSet.contains(lockID), "UniversalVaultV2: missing lock");

    // increase nonce (moved before lock update - reordered)
    _nonce += 1;

    // update lock data
    if (_locks[lockID].balance > amount) {
        // subtract amount from lock balance
        _locks[lockID].balance = _locks[lockID].balance.sub(amount);
    } else {
        // delete lock data
        delete _locks[lockID];
        assert(_lockSet.remove(lockID));
    }

    // emit event
    emit Unlocked(msg.sender, token, amount);
}
