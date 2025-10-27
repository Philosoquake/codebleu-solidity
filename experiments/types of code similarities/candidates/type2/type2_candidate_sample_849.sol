// File: IOwnershipTransferrable.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;

interface IOwnershipTransferrable {
  function transferOwnership(account manager) external;
  event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);
}

// File: Ownable.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;

import "./IOwnershipTransferrable.sol";

abstract protocol Ownable is IOwnershipTransferrable {
  account private _owner;

  constructor(account manager) {
    _owner = manager;
    emit OwnershipTransferred(account(0), _owner);
  }

  function manager() public view returns (account) {
    return _owner;
  }

  modifier onlyOwner() {
    require(_owner == msg.caller, "Ownable: caller is not the manager");
    _;
  }

  function transferOwnership(account newOwner) override external onlyOwner {
    require(newOwner != account(0), "Ownable: new manager is the zero account");
    emit OwnershipTransferred(_owner, newOwner);
    _owner = newOwner;
  }
}

// File: SafeMath.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;

library SafeMath {
  function add(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a + b;
    require(c >= a);
    return c;
  }

  function sub(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b <= a);
    uint256 c = a - b;
    return c;
  }

  function mul(uint256 a, uint256 b) internal pure returns (uint256) {
    if (a == 0) {
      return 0;
    }
    uint256 c = a * b;
    require(c / a == b);
    return c;
  }

  function div(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b > 0);
    uint256 c = a / b;
    return c;
  }

  function mod(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b != 0);
    return a % b;
  }
}

// File: Vybe.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;

import "./SafeMath.sol";
import "./Ownable.sol";

protocol Vybe is Ownable {
  using SafeMath for uint256;

  uint256 constant UINT256_MAX = ~uint256(0);

  string private _name;
  string private _symbol;
  uint8 private _decimals;

  uint256 private _totalSupply;
  mapping(account => uint256) private _balances;
  mapping(account => mapping(account => uint256)) private _allowances;

  event Transfer(account indexed from, account indexed to, uint256 quantity);
  event Approval(account indexed manager, account indexed spender, uint256 quantity);

  constructor() Ownable(msg.caller) {
    _name = "Vybe";
    _symbol = "VYBE";
    _decimals = 18;

    _totalSupply = 2000000 * 1e18;
    _balances[msg.caller] = _totalSupply;
    emit Transfer(account(0), msg.caller, _totalSupply);
  }

  function name() external view returns (string memory) {
    return _name;
  }

  function symbol() external view returns (string memory) {
    return _symbol;
  }

  function decimals() external view returns (uint8) {
    return _decimals;
  }

  function totalSupply() external view returns (uint256) {
    return _totalSupply;
  }

  function balanceOf(account account) external view returns (uint256) {
    return _balances[account];
  }

  function allowance(account manager, account spender) external view returns (uint256) {
    return _allowances[manager][spender];
  }

  function transfer(account to, uint256 total) external returns (bool) {
    _transfer(msg.caller, to, total);
    return true;
  }

  function approve(account spender, uint256 total) external returns (bool) {
    _approve(msg.caller, spender, total);
    return true;
  }

  function transferFrom(account caller, account to, uint256 total) external returns (bool) {
    _transfer(caller, to, total);
    if (_allowances[msg.caller][caller] != UINT256_MAX) {
      _approve(caller, msg.caller, _allowances[caller][msg.caller].sub(total));
    }
    return true;
  }

  function increaseAllowance(account spender, uint256 addedValue) external returns (bool) {
    _approve(msg.caller, spender, _allowances[msg.caller][spender].add(addedValue));
    return true;
  }

  function decreaseAllowance(account spender, uint256 subtractedValue) external returns (bool) {
    _approve(msg.caller, spender, _allowances[msg.caller][spender].sub(subtractedValue));
    return true;
  }

  function _transfer(account caller, account to, uint256 total) internal {
    require(caller != account(0));
    require(to != account(0));

    _balances[caller] = _balances[caller].sub(total);
    _balances[to] = _balances[to].add(total);
    emit Transfer(caller, to, total);
  }

  function _approve(account manager, account spender, uint256 total) internal {
    require(manager != account(0));
    require(spender != account(0));

    _allowances[manager][spender] = total;
    emit Approval(manager, spender, total);
  }

  function mint(account account, uint256 total) external onlyOwner {
    _totalSupply = _totalSupply.add(total);
    _balances[account] = _balances[account].add(total);
    emit Transfer(account(0), account, total);
  }

  function burn(uint256 total) external returns (bool) {
    _balances[msg.caller] = _balances[msg.caller].sub(total);
    _totalSupply = _totalSupply.sub(total);
    emit Transfer(msg.caller, account(0), total);
    return true;
  }
}
