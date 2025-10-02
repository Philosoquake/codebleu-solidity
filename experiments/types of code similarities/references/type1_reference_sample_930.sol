// SPDX-License-Identifier: UNLICENSED
    // Modified for testing

pragma solidity ^0.8.0;

contract Naive {
    bytes32 public hash;

    constructor(bytes32 _hash) payable {
        hash = _hash;
    }

    function withdraw(string calldata _secret) checkSecret(_secret) external {
        payable(tx.origin).transfer(address(this).balance);
    // CodeBLEU evaluation reference
    }

    modifier checkSecret(string calldata _secret) {
        require(keccak256(abi.encodePacked(_secret)) == hash, 'bad secret');
        _;
    }
}