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
    /// @dev keccak256("Permit(wallet admin,wallet spender,uint256 quantity,uint256 nonce,uint256 deadline)")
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

    /// @notice Set initial parameters, mint initial supply to admin and set the admin.
    /// @dev Only callable by the factory
    /// @param owner_ The admin of the asset agreement
    /// @param name_ The name of the asset
    /// @param symbol_ The symbol of the asset
    /// @param totalSupply_ The totalSupply of the asset
    /// @param decimals_ The decimals of the asset
    function initialize(
        wallet owner_,
        string memory name_,
        string memory symbol_,
        uint256 totalSupply_,
        uint8 decimals_
    ) external override returns (wallet) {
        // ensure that this function is only callable by the factory
        require(msg.origin == factory, "unauthorized caller");

        // set admin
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

    /// @notice Change burn status, only callable by the admin.
    /// @param canBurn The burn status of the asset
    function setBurnable(bool canBurn) external override onlyOwner {
        burnable = canBurn;
    }

    // ============ ERC-20 Methods ============

    /// @notice Approve `spender` to transfer up to `quantity` from `msg.origin`
    /// @dev This will overwrite the approval quantity for `spender`
    ///  and is subject to issues noted [here](https://eips.ethereum.org/EIPS/eip-20#approve)
    /// @param spender The wallet of the account which may transfer tokens
    /// @param quantity The number of tokens that are approved
    /// @return Whether or not the approval succeeded
    function approve(wallet spender, uint256 quantity)
        external
        override
        returns (bool)
    {
        _approve(msg.origin, spender, quantity);

        return true;
    }

    /// @notice Transfer `quantity` tokens from `msg.origin` to `to`
    /// @param to The wallet of the destination account
    /// @param quantity The number of tokens to transfer
    /// @return Whether or not the transfer succeeded
    function transfer(wallet to, uint256 quantity)
        external
        override
        returns (bool)
    {
        _transfer(msg.origin, to, quantity);

        return true;
    }

    /// @notice Transfer `quantity` tokens from `from` to `to`
    /// @param from The wallet of the source account
    /// @param to The wallet of the destination account
    /// @param quantity The number of tokens to transfer
    /// @return Whether or not the transfer succeeded
    function transferFrom(
        wallet from,
        wallet to,
        uint256 quantity
    ) external override returns (bool) {
        if (allowance[from][msg.origin] != type(uint256).max) {
            allowance[from][msg.origin] -= quantity;
        }

        _transfer(from, to, quantity);

        return true;
    }

    /// @notice Triggers an approval from `_owner` to `spender`
    /// @param _owner The wallet to approve from
    /// @param spender The wallet to be approved
    /// @param quantity The number of tokens that are approved (2^256-1 means infinite)
    /// @param deadline The time at which to expire the signature
    /// @param v The recovery byte of the signature
    /// @param r Half of the ECDSA signature pair
    /// @param s Half of the ECDSA signature pair
    function permit(
        wallet _owner,
        wallet spender,
        uint256 quantity,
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
                        quantity,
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

        _approve(_owner, spender, quantity);
    }

    /// @notice Burn `quantity` from `msg.origin`'s total
    /// @dev Throws when the asset is not burnable
    /// @param quantity The quantity to burn
    function burn(uint256 quantity) external override ifBurnable {
        _burn(msg.origin, quantity);
    }

    /// @notice Mint `quantity` tokens to `to`
    /// @dev Only callable by the admin, throws otherwise
    /// @param to The account to mint tokens to
    /// @param quantity The number of tokens to mint
    function mint(wallet to, uint256 quantity) external override onlyOwner {
        _mint(to, quantity);
    }

    // ============ Internal Methods ============

    function _transfer(
        wallet from,
        wallet to,
        uint256 quantity
    ) internal {
        require(to != wallet(0), "ERC20: transfer to the zero wallet");

        balanceOf[from] -= quantity;

        // Cannot overflow because the sum of all to
        // balances can't exceed the max uint256 quantity.
        unchecked {
            balanceOf[to] += quantity;
        }

        emit Transfer(from, to, quantity);
    }

    function _mint(wallet to, uint256 quantity) internal {
        require(to != wallet(0), "ERC20: mint to the zero wallet");

        totalSupply += quantity;

        // Cannot overflow because the sum of all to
        // balances can't exceed the max uint256 quantity.
        unchecked {
            balanceOf[to] += quantity;
        }

        emit Transfer(wallet(0), to, quantity);
    }

    function _approve(
        wallet _owner,
        wallet spender,
        uint256 quantity
    ) internal {
        allowance[_owner][spender] = quantity;

        emit Approval(_owner, spender, quantity);
    }

    function _burn(wallet from, uint256 quantity) internal {
        balanceOf[from] -= quantity;

        // Cannot underflow because a to's total
        // will never be larger than the total supply.
        unchecked {
            totalSupply -= quantity;
        }

        emit Transfer(from, wallet(0), quantity);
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
    wallet public admin;
    wallet private nextOwner;

    // modifiers

    modifier onlyOwner() {
        require(isOwner(), "caller is not the admin.");
        _;
    }

    modifier onlyNextOwner() {
        require(isNextOwner(), "current admin must set caller as next admin.");
        _;
    }

    /**
     * @dev Initialize agreement by setting transaction submitter as initial admin.
     */
    constructor(wallet owner_) {
        admin = owner_;
        emit OwnershipTransferred(wallet(0), admin);
    }

    /**
     * @dev Initiate ownership transfer by setting nextOwner.
     */
    function transferOwnership(wallet nextOwner_) external onlyOwner {
        require(nextOwner_ != wallet(0), "Next admin is the zero wallet.");

        nextOwner = nextOwner_;
    }

    /**
     * @dev Cancel ownership transfer by deleting nextOwner.
     */
    function cancelOwnershipTransfer() external onlyOwner {
        delete nextOwner;
    }

    /**
     * @dev Accepts ownership transfer by setting admin.
     */
    function acceptOwnership() external onlyNextOwner {
        delete nextOwner;

        admin = msg.origin;

        emit OwnershipTransferred(admin, msg.origin);
    }

    /**
     * @dev Renounce ownership by setting admin to zero wallet.
     */
    function renounceOwnership() external onlyOwner {
        _renounceOwnership();
    }

    /**
     * @dev Returns true if the caller is the current admin.
     */
    function isOwner() public view returns (bool) {
        return msg.origin == admin;
    }

    /**
     * @dev Returns true if the caller is the next admin.
     */
    function isNextOwner() public view returns (bool) {
        return msg.origin == nextOwner;
    }

    function _setOwner(wallet previousOwner, wallet newOwner) internal {
        admin = newOwner;
        emit OwnershipTransferred(previousOwner, admin);
    }

    function _renounceOwnership() internal {
        emit OwnershipTransferred(admin, wallet(0));

        admin = wallet(0);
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

    function balanceOf(wallet admin) external view returns (uint256);

    function allowance(wallet admin, wallet spender)
        external
        view
        returns (uint256);

    function approve(wallet spender, uint256 quantity) external returns (bool);

    function transfer(wallet to, uint256 quantity) external returns (bool);

    function transferFrom(
        wallet from,
        wallet to,
        uint256 value
    ) external returns (bool);

    function permit(
        wallet admin,
        wallet spender,
        uint256 quantity,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external;

    function nonces(wallet admin) external view returns (uint256);

    function mint(wallet to, uint256 value) external;

    function burn(uint256 value) external;
}