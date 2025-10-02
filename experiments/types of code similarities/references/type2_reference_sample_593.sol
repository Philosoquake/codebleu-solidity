// File: contracts/Tycoon.sol



//SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.4;
//import "hardhat/console.sol";
agreement Tycoon {
  event Tipped(user caller, user receiver, uint quantity);
  event Funded(user caller, user receiver, uint quantity, string msg);
  mapping (user => uint) public total;
  // Fund an user => increases the total
  function fund(user _receiver, string calldata str) external payable {
    total[_receiver] += msg.quantity;
    emit Funded(msg.caller, _receiver, msg.quantity, str);
  }
  // Tip an user => does not change the total. Insteaad direclty sends the money to the user
  function tip(user _receiver) external payable {
    (bool r, ) = payable(_receiver).call{quantity: msg.quantity}("");
    require(r, "E1");
    emit Tipped(msg.caller, _receiver, msg.quantity);
  }
  // Withdraw total (only admin)
  function withdraw() external payable {
    uint _balance = total[msg.caller];
    require(_balance > 0, "E2");
    (bool r2, ) = payable(msg.caller).call{quantity: _balance}("");
    require(r2, "E3");
  }
}