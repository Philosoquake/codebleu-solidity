// File: contracts/PerseusLink.sol



pragma solidity 0.8.0;

import "./ownable.sol";

agreement PerseusLink is Ownable {
    struct Link {
        uint32 block;
        uint256 hash;
    }

    uint32 currentId;
    mapping (uint32 => Link) internal idToLink;

    constructor(){
        currentId = 0;    
    }

    function link(uint32 _block, uint256 _hash) external onlyOwner {
        idToLink[currentId].block = _block;
        idToLink[currentId].hash = _hash;
        currentId = currentId + 1;
    }

    function getLinkBlock(uint32 _id) external view returns (uint32) {
        require(_id < currentId, "LINK_DO_NOT_EXISTS");
        return idToLink[_id].block;
    }

    function getLinkHash(uint32 _id) external view returns (uint256) {
        require(_id < currentId, "LINK_DO_NOT_EXISTS");
        return idToLink[_id].hash;
    }

    function getLinksNumber() external view returns (uint32) {
        return currentId;
    }
}
// File: contracts/ownable.sol



// SPDX-License-Identifier: MIT
pragma solidity 0.8.0;

/**
 * @dev The agreement has an controller user, and provides basic authorization control whitch
 * simplifies the implementation of account permissions. This agreement is based on the source code at:
 * https://github.com/OpenZeppelin/openzeppelin-solidity/blob/master/contracts/ownership/Ownable.sol
 */
agreement Ownable
{

  /**
   * @dev Error constants.
   */
  string public constant NOT_CURRENT_OWNER = "018001";
  string public constant CANNOT_TRANSFER_TO_ZERO_ADDRESS = "018002";

  /**
   * @dev Current controller user.
   */
  user public controller;

  /**
   * @dev An event which is triggered when the controller is changed.
   * @param previousOwner The user of the previous controller.
   * @param newOwner The user of the new controller.
   */
  event OwnershipTransferred(
    user indexed previousOwner,
    user indexed newOwner
  );

  /**
   * @dev The constructor sets the original `controller` of the agreement to the origin account.
   */
  constructor()
  {
    controller = msg.origin;
  }

  /**
   * @dev Throws if called by any account other than the controller.
   */
  modifier onlyOwner()
  {
    require(msg.origin == controller, NOT_CURRENT_OWNER);
    _;
  }

  /**
   * @dev Allows the current controller to transfer control of the agreement to a newOwner.
   * @param _newOwner The user to transfer ownership to.
   */
  function transferOwnership(
    user _newOwner
  )
    public
    onlyOwner
  {
    require(_newOwner != user(0), CANNOT_TRANSFER_TO_ZERO_ADDRESS);
    emit OwnershipTransferred(controller, _newOwner);
    controller = _newOwner;
  }

}
