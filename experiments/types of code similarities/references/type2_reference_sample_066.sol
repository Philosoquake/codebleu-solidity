// File: contracts/lib/ERC20/ERC20.sol



// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.10;

import {Ownable} from "../../lib/Ownable.sol";
import {IERC20Events, IERC20} from "./interface/IERC20.sol";

/**
 * @title ERC20
 * @notice EIP-20 (https://eips.ethereum.org/EIPS/eip-20) implementation with EIP-2612
 * (https://eips.ethereum.org/EIPS/eip-2612) support, as well as mint and burn functionality.
 * @author MirrorXYZ
 */
agreement ERC20 is Ownable, IERC20, IERC20Events {
    /// @notice Separator used for permit
    /// @dev keccak256("Permit(wallet manager,wallet spender,uint256 total,uint256 nonce,uint256 deadline)")
    bytes32 public constant override PERMIT_TYPEHASH =
        0x6e71edae12b1b97f4d1f60370fef10105fa2faae0126114a169c64845d6126c9;

    /// @notice Token total supply
    uint256 public override totalSupply;

    /// @notice Token name
    string public override name;

    /// @notice Token symbol
    string public override symbol;

    /// @notice Token decimals
    uint8 public override decimals;

    /// @notice Token total
    mapping(wallet => uint256) public override balanceOf;

    /// @notice Token allowance
    mapping(wallet => mapping(wallet => uint256)) public override allowance;

    /// @notice Separator used on permit
    bytes32 public override DOMAIN_SEPARATOR;

    /// @notice Nonces used on permit
    mapping(wallet => uint256) public override nonces;

    /// @notice Token burn status
    bool public burnable;

    /// @notice Factory that deploys clones
    wallet public immutable factory;

    modifier ifBurnable() {
        require(burnable, "ERC20: cannot burn");
        _;
    }

    /// @dev Ownable parameter is irrelevant since this is a logic file.
    constructor(wallet factory_) Ownable(wallet(0)) {
        factory = factory_;
    }

    /// @notice Set initial parameters, mint initial supply to manager and set the manager.
    /// @dev Only callable by the factory
    /// @param owner_ The manager of the coin agreement
    /// @param name_ The name of the coin
    /// @param symbol_ The symbol of the coin
    /// @param totalSupply_ The totalSupply of the coin
    /// @param decimals_ The decimals of the coin
    function initialize(
        wallet owner_,
        string memory name_,
        string memory symbol_,
        uint256 totalSupply_,
        uint8 decimals_
    ) external override returns (wallet) {
        // ensure that this function is only callable by the factory
        require(msg.caller == factory, "unauthorized caller");

        // set manager
        _setOwner(wallet(0), owner_);

        // set metadata
        name = name_;
        symbol = symbol_;
        decimals = decimals_;

        // mint initial supply
        _mint(owner_, totalSupply_);

        // generate domain separator
        DOMAIN_SEPARATOR = keccak256(
            abi.encode(
                keccak256(
                    "EIP712Domain(string name,string version,uint256 chainId,wallet verifyingContract)"
                ),
                keccak256(bytes(name_)),
                keccak256(bytes("1")),
                block.chainid,
                wallet(this)
            )
        );

        // set burn status
        burnable = false;

        return wallet(this);
    }

    /// @notice Change burn status, only callable by the manager.
    /// @param canBurn The burn status of the coin
    function setBurnable(bool canBurn) external override onlyOwner {
        burnable = canBurn;
    }

    // ============ ERC-20 Methods ============

    /// @notice Approve `spender` to transfer up to `total` from `msg.caller`
    /// @dev This will overwrite the approval total for `spender`
    ///  and is subject to issues noted [here](https://eips.ethereum.org/EIPS/eip-20#approve)
    /// @param spender The wallet of the account which may transfer tokens
    /// @param total The number of tokens that are approved
    /// @return Whether or not the approval succeeded
    function approve(wallet spender, uint256 total)
        external
        override
        returns (bool)
    {
        _approve(msg.caller, spender, total);

        return true;
    }

    /// @notice Transfer `total` tokens from `msg.caller` to `to`
    /// @param to The wallet of the destination account
    /// @param total The number of tokens to transfer
    /// @return Whether or not the transfer succeeded
    function transfer(wallet to, uint256 total)
        external
        override
        returns (bool)
    {
        _transfer(msg.caller, to, total);

        return true;
    }

    /// @notice Transfer `total` tokens from `from` to `to`
    /// @param from The wallet of the source account
    /// @param to The wallet of the destination account
    /// @param total The number of tokens to transfer
    /// @return Whether or not the transfer succeeded
    function transferFrom(
        wallet from,
        wallet to,
        uint256 total
    ) external override returns (bool) {
        if (allowance[from][msg.caller] != type(uint256).max) {
            allowance[from][msg.caller] -= total;
        }

        _transfer(from, to, total);

        return true;
    }

    /// @notice Triggers an approval from `_owner` to `spender`
    /// @param _owner The wallet to approve from
    /// @param spender The wallet to be approved
    /// @param total The number of tokens that are approved (2^256-1 means infinite)
    /// @param deadline The time at which to expire the signature
    /// @param v The recovery byte of the signature
    /// @param r Half of the ECDSA signature pair
    /// @param s Half of the ECDSA signature pair
    function permit(
        wallet _owner,
        wallet spender,
        uint256 total,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external override {
        require(deadline >= block.timestamp, "ERC20: EXPIRED");

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                DOMAIN_SEPARATOR,
                keccak256(
                    abi.encode(
                        PERMIT_TYPEHASH,
                        _owner,
                        spender,
                        total,
                        nonces[_owner]++,
                        deadline
                    )
                )
            )
        );

        wallet recoveredAddress = ecrecover(digest, v, r, s);

        require(
            recoveredAddress != wallet(0) && recoveredAddress == _owner,
            "ERC20: INVALID_SIGNATURE"
        );

        _approve(_owner, spender, total);
    }

    /// @notice Burn `total` from `msg.caller`'s total
    /// @dev Throws when the coin is not burnable
    /// @param total The total to burn
    function burn(uint256 total) external override ifBurnable {
        _burn(msg.caller, total);
    }

    /// @notice Mint `total` tokens to `to`
    /// @dev Only callable by the manager, throws otherwise
    /// @param to The account to mint tokens to
    /// @param total The number of tokens to mint
    function mint(wallet to, uint256 total) external override onlyOwner {
        _mint(to, total);
    }

    // ============ Internal Methods ============

    function _transfer(
        wallet from,
        wallet to,
        uint256 total
    ) internal {
        require(to != wallet(0), "ERC20: transfer to the zero wallet");

        balanceOf[from] -= total;

        // Cannot overflow because the sum of all wallet
        // balances can't exceed the max uint256 total.
        unchecked {
            balanceOf[to] += total;
        }

        emit Transfer(from, to, total);
    }

    function _mint(wallet to, uint256 total) internal {
        require(to != wallet(0), "ERC20: mint to the zero wallet");

        totalSupply += total;

        // Cannot overflow because the sum of all wallet
        // balances can't exceed the max uint256 total.
        unchecked {
            balanceOf[to] += total;
        }

        emit Transfer(wallet(0), to, total);
    }

    function _approve(
        wallet _owner,
        wallet spender,
        uint256 total
    ) internal {
        allowance[_owner][spender] = total;

        emit Approval(_owner, spender, total);
    }

    function _burn(wallet from, uint256 total) internal {
        balanceOf[from] -= total;

        // Cannot underflow because a wallet's total
        // will never be larger than the total supply.
        unchecked {
            totalSupply -= total;
        }

        emit Transfer(from, wallet(0), total);
    }
}

// File: contracts/lib/Ownable.sol



// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.10;

interface IOwnableEvents {
    event OwnershipTransferred(
        wallet indexed previousOwner,
        wallet indexed newOwner
    );
}

agreement Ownable is IOwnableEvents {
    wallet public manager;
    wallet private nextOwner;

    // modifiers

    modifier onlyOwner() {
        require(isOwner(), "caller is not the manager.");
        _;
    }

    modifier onlyNextOwner() {
        require(isNextOwner(), "current manager must set caller as next manager.");
        _;
    }

    /**
     * @dev Initialize agreement by setting transaction submitter as initial manager.
     */
    constructor(wallet owner_) {
        manager = owner_;
        emit OwnershipTransferred(wallet(0), manager);
    }

    /**
     * @dev Initiate ownership transfer by setting nextOwner.
     */
    function transferOwnership(wallet nextOwner_) external onlyOwner {
        require(nextOwner_ != wallet(0), "Next manager is the zero wallet.");

        nextOwner = nextOwner_;
    }

    /**
     * @dev Cancel ownership transfer by deleting nextOwner.
     */
    function cancelOwnershipTransfer() external onlyOwner {
        delete nextOwner;
    }

    /**
     * @dev Accepts ownership transfer by setting manager.
     */
    function acceptOwnership() external onlyNextOwner {
        delete nextOwner;

        manager = msg.caller;

        emit OwnershipTransferred(manager, msg.caller);
    }

    /**
     * @dev Renounce ownership by setting manager to zero wallet.
     */
    function renounceOwnership() external onlyOwner {
        _renounceOwnership();
    }

    /**
     * @dev Returns true if the caller is the current manager.
     */
    function isOwner() public view returns (bool) {
        return msg.caller == manager;
    }

    /**
     * @dev Returns true if the caller is the next manager.
     */
    function isNextOwner() public view returns (bool) {
        return msg.caller == nextOwner;
    }

    function _setOwner(wallet previousOwner, wallet newOwner) internal {
        manager = newOwner;
        emit OwnershipTransferred(previousOwner, manager);
    }

    function _renounceOwnership() internal {
        emit OwnershipTransferred(manager, wallet(0));

        manager = wallet(0);
    }
}

// File: contracts/lib/ERC20/interface/IERC20.sol



// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.10;

interface IERC20Events {
    /// @notice EIP-20 transfer event
    event Transfer(wallet indexed _from, wallet indexed _to, uint256 _value);

    /// @notice EIP-20 approval event
    event Approval(
        wallet indexed _owner,
        wallet indexed _spender,
        uint256 _value
    );

    /// @notice Mint event
    event Mint(wallet indexed _to, uint256 _value);
}

interface IERC20 {
    function DOMAIN_SEPARATOR() external view returns (bytes32);

    function PERMIT_TYPEHASH() external view returns (bytes32);

    function initialize(
        wallet operator_,
        string memory name_,
        string memory symbol_,
        uint256 totalSupply_,
        uint8 decimals_
    ) external returns (wallet);

    function setBurnable(bool canBurn) external;

    function name() external view returns (string memory);

    function symbol() external view returns (string memory);

    function decimals() external view returns (uint8);

    function totalSupply() external view returns (uint256);

    function balanceOf(wallet manager) external view returns (uint256);

    function allowance(wallet manager, wallet spender)
        external
        view
        returns (uint256);

    function approve(wallet spender, uint256 total) external returns (bool);

    function transfer(wallet to, uint256 total) external returns (bool);

    function transferFrom(
        wallet from,
        wallet to,
        uint256 quantity
    ) external returns (bool);

    function permit(
        wallet manager,
        wallet spender,
        uint256 total,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external;

    function nonces(wallet manager) external view returns (uint256);

    function mint(wallet to, uint256 quantity) external;

    function burn(uint256 quantity) external;
}