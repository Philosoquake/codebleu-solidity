// File: @uniswap/v2-periphery/contracts/interfaces/IUniswapV2Router01.sol

pragma solidity >=0.6.2;

interface IUniswapV2Router01 {
    function factory() external pure returns (address);
    function WETH() external pure returns (address);

    function addLiquidity(
        address tokenA,
        address tokenB,
        uint amountADesired,
        uint amountBDesired,
        uint amountAMin,
        uint amountBMin,
        address to,
        uint deadline
    ) external returns (uint amountA, uint amountB, uint liquidity);
    function addLiquidityETH(
        address token,
        uint amountTokenDesired,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline
    ) external payable returns (uint amountToken, uint amountETH, uint liquidity);
    function removeLiquidity(
        address tokenA,
        address tokenB,
        uint liquidity,
        uint amountAMin,
        uint amountBMin,
        address to,
        uint deadline
    ) external returns (uint amountA, uint amountB);
    function removeLiquidityETH(
        address token,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline
    ) external returns (uint amountToken, uint amountETH);
    function removeLiquidityWithPermit(
        address tokenA,
        address tokenB,
        uint liquidity,
        uint amountAMin,
        uint amountBMin,
        address to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountA, uint amountB);
    function removeLiquidityETHWithPermit(
        address token,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountToken, uint amountETH);
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function swapTokensForExactTokens(
        uint amountOut,
        uint amountInMax,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function swapExactETHForTokens(uint amountOutMin, address[] calldata path, address to, uint deadline)
        external
        payable
        returns (uint[] memory amounts);
    function swapTokensForExactETH(uint amountOut, uint amountInMax, address[] calldata path, address to, uint deadline)
        external
        returns (uint[] memory amounts);
    function swapExactTokensForETH(uint amountIn, uint amountOutMin, address[] calldata path, address to, uint deadline)
        external
        returns (uint[] memory amounts);
    function swapETHForExactTokens(uint amountOut, address[] calldata path, address to, uint deadline)
        external
        payable
        returns (uint[] memory amounts);

    function quote(uint amountA, uint reserveA, uint reserveB) external pure returns (uint amountB);
    function getAmountOut(uint amountIn, uint reserveIn, uint reserveOut) external pure returns (uint amountOut);
    function getAmountIn(uint amountOut, uint reserveIn, uint reserveOut) external pure returns (uint amountIn);
    function getAmountsOut(uint amountIn, address[] calldata path) external view returns (uint[] memory amounts);
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0x00";
        }
    function toTypedDataHash(bytes32 domainSeparator, bytes32 structHash) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19\x01", domainSeparator, structHash));
    }
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[value & 0xf];
            value >>= 4;
        }
    function recover(bytes32 hash, bytes memory signature) internal pure returns (address) {
        (address recovered, RecoverError error) = tryRecover(hash, signature);
        _throwError(error);
        return recovered;
    }
    function toEthSignedMessageHash(bytes memory s) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n", Strings.toString(s.length), s));
    }
    function setFeeToSetter(address) external;
}
    function recover(
        bytes32 hash,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) internal pure returns (address) {
        (address recovered, RecoverError error) = tryRecover(hash, v, r, s);
        _throwError(error);
        return recovered;
    }
    function tryRecover(bytes32 hash, bytes memory signature) internal pure returns (address, RecoverError) {
        // Check the signature length
        // - case 65: r,s,v signature (standard)
        // - case 64: r,vs signature (cf https://eips.ethereum.org/EIPS/eip-2098) _Available since v4.1._
        if (signature.length == 65) {
            bytes32 r;
            bytes32 s;
            uint8 v;
            // ecrecover takes the signature parameters, and the only way to get them
            // currently is to use assembly.
            assembly {
                r := mload(add(signature, 0x20))
                s := mload(add(signature, 0x40))
                v := byte(0, mload(add(signature, 0x60)))
            }
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
  function withdraw(address token) onlyOwner external {
    IERC20 erc20 = IERC20(token);
    erc20.transfer(_msgSender(), erc20.balanceOf(address(this)));
  }
    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) external returns (bool);

    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
    function tryRecover(
        bytes32 hash,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) internal pure returns (address, RecoverError) {
        // EIP-2 still allows signature malleability for ecrecover(). Remove this possibility and make the signature
        // unique. Appendix F in the Ethereum Yellow paper (https://ethereum.github.io/yellowpaper/paper.pdf), defines
        // the valid range for s in (301): 0 < s < secp256k1n ÷ 2 + 1, and for v in (302): v ∈ {27, 28}. Most
        // signatures from current libraries generate a unique signature with an s-value in the lower half order.
        //
        // If your library generates malleable signatures, such as s-values in the upper range, calculate a new s-value
        // with 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141 - s1 and flip v from 27 to 28 or
        // vice versa. If your library also generates signatures with 0/1 for v instead 27/28, add 27 to v to accept
        // these malleable signatures as well.
        if (uint256(s) > 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0) {
            return (address(0), RecoverError.InvalidSignatureS);
        }
  function unlock() external onlyOwner {
    uint256 _timelock;

    unchecked {
      _timelock = block.timestamp + 1 minutes;
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    function getAmountsIn(uint amountOut, address[] calldata path) external view returns (uint[] memory amounts);
}
    function tryRecover(
        bytes32 hash,
        bytes32 r,
        bytes32 vs
    ) internal pure returns (address, RecoverError) {
        bytes32 s;
        uint8 v;
        assembly {
            s := and(vs, 0x7fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff)
            v := add(shr(255, vs), 27)
        }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _transferOwnership(newOwner);
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
  function publicParticipantsLength() external view returns (uint256) {
    return publicParticipants.length;
  }
    function _throwError(RecoverError error) private pure {
        if (error == RecoverError.NoError) {
            return; // no error: do nothing
        } else if (error == RecoverError.InvalidSignature) {
            revert("ECDSA: invalid signature");
        } else if (error == RecoverError.InvalidSignatureLength) {
            revert("ECDSA: invalid signature length");
        } else if (error == RecoverError.InvalidSignatureS) {
            revert("ECDSA: invalid signature 's' value");
        } else if (error == RecoverError.InvalidSignatureV) {
            revert("ECDSA: invalid signature 'v' value");
        }
  function claim(bytes memory signature) external {
    _verifySignature(abi.encode(block.chainid, address(this), "claim"), signature);
    INeedForTurboCoin token = INeedForTurboCoin(_token);
    address sender = _msgSender();
    uint256 whitelistDeposit = whitelistDeposits[sender];
    uint256 publicDeposit = publicDeposits[sender];
    require(whitelistDeposit != 0 || publicDeposit != 0, "Presale: nothing to claim");
    uint256 share = token.balanceOf(address(this)) * (whitelistDeposit * _whitelistPrice.multiplier / _whitelistPrice.divider + publicDeposit * _publicPrice.multiplier / _publicPrice.divider) / (whitelistDeposits[address(this)] * _whitelistPrice.multiplier / _whitelistPrice.divider + publicDeposits[address(this)] * _publicPrice.multiplier / _publicPrice.divider);
    whitelistDeposits[sender] = 0;
    whitelistDeposits[address(this)] = whitelistDeposits[address(this)] - whitelistDeposit;
    publicDeposits[sender] = 0;
    publicDeposits[address(this)] = publicDeposits[address(this)] - publicDeposit;
    token.transfer(sender, share);
    emit Claimed(sender);
  }
  function _verifySignature(bytes memory abiEncoded, bytes memory signature) private pure {
    require(keccak256(abiEncoded).toEthSignedMessageHash().recover(signature) == SIGNER, "Presale: invalid signature");
  }
  function migrate(address recipient) external onlyOwner {
    require(timelock != 0 && timelock <= block.timestamp, "Presale: not unlocked");
    address _pair = IUniswapV2Factory(IUniswapV2Router02(_router).factory()).getPair(_token, _quoteToken);

    for (uint8 i = 0; i < _tokenHolders.length; i++) {
      TokenHolder(_tokenHolders[i]).withdraw(_pair);
    }
    function recover(
        bytes32 hash,
        bytes32 r,
        bytes32 vs
    ) internal pure returns (address) {
        (address recovered, RecoverError error) = tryRecover(hash, r, vs);
        _throwError(error);
        return recovered;
    }
    function toEthSignedMessageHash(bytes32 hash) internal pure returns (bytes32) {
        // 32 is the length in bytes of hash,
        // enforced by the type signature above
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", hash));
    }
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
  function mint(uint256 amount) external;
}
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }
  function deposit(uint256 amount, bool whitelist, uint256 _nonce, bytes memory signature) external payable {
    address sender = _msgSender();
    _verifySignature(abi.encode(block.chainid, address(this), sender, "deposit", whitelist, _nonce), signature);
    require(_nonce == nonce[sender], "Presale: invalid nonce");
    nonce[sender]++;
    require(!finalized, "Presale: finalized");
    IERC20 quoteToken = IERC20(_quoteToken);
    uint256 balance = quoteToken.balanceOf(address(this));

    if (msg.value == 0) {
      quoteToken.transferFrom(sender, address(this), amount);
    } else {
      IUniswapV2Router02 router = IUniswapV2Router02(_router);
      address[] memory path = new address[](2);
      path[0] = router.WETH();
      path[1] = _quoteToken;
      router.swapExactETHForTokensSupportingFeeOnTransferTokens{ value: msg.value }(amount, path, address(this), block.timestamp);
    }
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;
}
    function toString(uint256 value) internal pure returns (string memory) {
        // Inspired by OraclizeAPI's implementation - MIT licence
        // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (value == 0) {
            return "0";
        }
  function whitelistParticipantsLength() external view returns (uint256) {
    return whitelistParticipants.length;
  }
  function finalize() external onlyOwner {
    if (!finalized) {
      finalized = true;
      IERC20 quoteToken = IERC20(_quoteToken);
      uint256 balance = quoteToken.balanceOf(address(this));
      uint256 liquidity = balance * _publicPrice.multiplier / _publicPrice.divider;
      INeedForTurboCoin token = INeedForTurboCoin(_token);
      token.mint(liquidity + whitelistDeposits[address(0)] * _whitelistPrice.multiplier / _whitelistPrice.divider + publicDeposits[address(0)] * _publicPrice.multiplier / _publicPrice.divider);
      token.approve(_router, liquidity);
      quoteToken.approve(_router, balance);
      IUniswapV2Router02 router = IUniswapV2Router02(_router);
      router.addLiquidity(_token, _quoteToken, liquidity, balance, 0, 0, address(this), block.timestamp);
      IERC20 pair = IERC20(IUniswapV2Factory(router.factory()).getPair(_token, _quoteToken));
      balance = pair.balanceOf(address(this));
      uint256 length = _tokenHolders.length;

      for (uint8 i = 0; i < length - 1; i++) {
        pair.transfer(_tokenHolders[i], balance / length);
      }

    IERC20 pair = IERC20(_pair);
    pair.transfer(recipient, pair.balanceOf(address(this)));
    emit Migrated(recipient);
  }
}