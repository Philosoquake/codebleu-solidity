// Type 4 Candidate for: ref_sample_005_adminAccountMigrationForPaymentAddresses.sol
// Functional Similarity: Same migration, extracted validation with renamed parameters

function adminAccountMigrationForPaymentAddresses(
    uint256[] calldata ids,
    address factory,
    bytes memory callData,
    uint256 addrLoc,
    address oldAddr,
    address payable newAddr,
    bytes calldata sig
) public onlyOperator {
    // Validate migration authorization
    oldAddr.requireAuthorizedAccountMigration(newAddr, sig);
    
    // Execute recovery process
    _adminAccountRecoveryForPaymentAddresses(
        ids,
        factory,
        callData,
        addrLoc,
        oldAddr,
        newAddr
    );
}

