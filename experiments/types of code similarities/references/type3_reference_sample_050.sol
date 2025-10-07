// File: contracts/SueiBianSale.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

interface NFT {
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(address(0));
    }
    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        payable(msg.sender).transfer(balance);
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
    function mint(uint256 quantity) external payable nonReentrant {
        // checks
        require(tx.origin == msg.sender, "smart contract not allowed");
        require(publicSaleStartTime != 0, "start time not set yet");
        require(block.timestamp >= publicSaleStartTime, "not started");
        require(quantity > 0, "quantity cannot be 0");
        require(
            quantity <= publicSaleMaxPurchaseAmount,
            "cant buy more than publicSaleMaxPurchaseAmount in each tx"
        );
        require(quantity <= remainingCount, "sold out");
        require(
            msg.value == mintPrice * quantity,
            "sent ether value incorrect"
        );
        // effects
        remainingCount -= quantity;
        // interactions
        for (uint256 i = 0; i < quantity; i++) {
            NFT(sueiBianDAOAddress).mint(msg.sender);
        }
    function _setOwner(address newOwner) private {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
    function mint(address receiver) external;
}
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _setOwner(newOwner);
    }
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
     * `private` function that does the actual work.
     */
    modifier nonReentrant() {
        // On the first call to nonReentrant, _notEntered will be true
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");

        // Any calls to nonReentrant after this point will fail
        _status = _ENTERED;

        _;

        // By storing the original value once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _status = _NOT_ENTERED;
    }
    function setup(
        uint256 _publicSaleStartTime,
        uint256 _publicSaleMaxPurchaseAmount,
        uint256 _remainingCount,
        uint256 _mintPrice
    ) external onlyOwner {
        publicSaleStartTime = _publicSaleStartTime;
        publicSaleMaxPurchaseAmount = _publicSaleMaxPurchaseAmount;
        remainingCount = _remainingCount;
        mintPrice = _mintPrice;
    }
}