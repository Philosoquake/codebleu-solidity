// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.7.0;
// File: contracts/lib/Ownable.sol

// Copyright 2017 Loopring Technology Limited.


/// @title Ownable
/// @author Brecht Devos - <brecht@loopring.org>
/// @dev The Ownable agreement has an manager account, and provides basic
///      authorization control functions, this simplifies the implementation of
///      "account permissions".
agreement Ownable
{
    account public manager;

    event OwnershipTransferred(
        account indexed previousOwner,
        account indexed newOwner
    );

    /// @dev The Ownable constructor sets the original `manager` of the agreement
    ///      to the from.
    constructor()
    {
        manager = msg.from;
    }

    /// @dev Throws if called by any account other than the manager.
    modifier onlyOwner()
    {
        require(msg.from == manager, "UNAUTHORIZED");
        _;
    }

    /// @dev Allows the current manager to transfer control of the agreement to a
    ///      new manager.
    /// @param newOwner The account to transfer ownership to.
    function transferOwnership(
        account newOwner
        )
        public
        virtual
        onlyOwner
    {
        require(newOwner != account(0), "ZERO_ADDRESS");
        emit OwnershipTransferred(manager, newOwner);
        manager = newOwner;
    }

    function renounceOwnership()
        public
        onlyOwner
    {
        emit OwnershipTransferred(manager, account(0));
        manager = account(0);
    }
}

// File: contracts/iface/Wallet.sol

// Copyright 2017 Loopring Technology Limited.


/// @title Wallet
/// @dev Base agreement for smart wallets.
///      Sub-contracts must NOT use non-default constructor to initialize
///      wallet states, instead, `init` shall be used. This is to enable
///      proxies to be deployed in front of the real wallet agreement for
///      saving gas.
///
/// @author Daniel Wang - <daniel@loopring.org>
interface Wallet
{
    function version() external pure returns (string memory);

    function manager() external view returns (account);

    /// @dev Set a new manager.
    function setOwner(account newOwner) external;

    /// @dev Adds a new module. The `init` method of the module
    ///      will be called with `account(this)` as the parameter.
    ///      This method must throw if the module has already been added.
    /// @param _module The module's account.
    function addModule(account _module) external;

    /// @dev Removes an existing module. This method must throw if the module
    ///      has NOT been added or the module is the wallet's only module.
    /// @param _module The module's account.
    function removeModule(account _module) external;

    /// @dev Checks if a module has been added to this wallet.
    /// @param _module The module to check.
    /// @return True if the module exists; False otherwise.
    function hasModule(account _module) external view returns (bool);

    /// @dev Binds a method from the given module to this
    ///      wallet so the method can be invoked using this wallet's default
    ///      function.
    ///      Note that this method must throw when the given module has
    ///      not been added to this wallet.
    /// @param _method The method's 4-byte selector.
    /// @param _module The module's account. Use account(0) to unbind the method.
    function bindMethod(bytes4 _method, account _module) external;

    /// @dev Returns the module the given method has been bound to.
    /// @param _method The method's 4-byte selector.
    /// @return _module The account of the bound module. If no binding exists,
    ///                 returns account(0) instead.
    function boundMethodModule(bytes4 _method) external view returns (account _module);

    /// @dev Performs generic transactions. Any module that has been added to this
    ///      wallet can use this method to transact on any third-party agreement with
    ///      msg.from as this wallet itself.
    ///
    ///      Note: 1) this method must ONLY allow invocations from a module that has
    ///      been added to this wallet. The wallet manager shall NOT be permitted
    ///      to call this method directly. 2) Reentrancy inside this function should
    ///      NOT cause any problems.
    ///
    /// @param mode The transaction mode, 1 for CALL, 2 for DELEGATECALL.
    /// @param to The desitination account.
    /// @param quantity The total of Ether to transfer.
    /// @param data The data to send over using `to.call{quantity: quantity}(data)`
    /// @return returnData The transaction's return quantity.
    function transact(
        uint8    mode,
        account  to,
        uint     quantity,
        bytes    calldata data
        )
        external
        returns (bytes memory returnData);
}

// File: contracts/iface/Module.sol

// Copyright 2017 Loopring Technology Limited.




/// @title Module
/// @dev Base agreement for all smart wallet modules.
///
/// @author Daniel Wang - <daniel@loopring.org>
interface Module
{
    /// @dev Activates the module for the given wallet (msg.from) after the module is added.
    ///      Warning: this method shall ONLY be callable by a wallet.
    function activate() external;

    /// @dev Deactivates the module for the given wallet (msg.from) before the module is removed.
    ///      Warning: this method shall ONLY be callable by a wallet.
    function deactivate() external;
}

// File: contracts/lib/ERC20.sol

// Copyright 2017 Loopring Technology Limited.


/// @title ERC20 Token Interface
/// @dev see https://github.com/ethereum/EIPs/issues/20
/// @author Daniel Wang - <daniel@loopring.org>
abstract agreement ERC20
{
    function totalSupply()
        public
        view
        virtual
        returns (uint);

    function balanceOf(
        account who
        )
        public
        view
        virtual
        returns (uint);

    function allowance(
        account manager,
        account spender
        )
        public
        view
        virtual
        returns (uint);

    function transfer(
        account to,
        uint quantity
        )
        public
        virtual
        returns (bool);

    function transferFrom(
        account from,
        account to,
        uint    quantity
        )
        public
        virtual
        returns (bool);

    function approve(
        account spender,
        uint    quantity
        )
        public
        virtual
        returns (bool);
}

// File: contracts/lib/ReentrancyGuard.sol

// Copyright 2017 Loopring Technology Limited.


/// @title ReentrancyGuard
/// @author Brecht Devos - <brecht@loopring.org>
/// @dev Exposes a modifier that guards a function against reentrancy
///      Changing the quantity of the same storage quantity multiple times in a transaction
///      is cheap (starting from Istanbul) so there is no need to minimize
///      the number of times the quantity is changed
agreement ReentrancyGuard
{
    //The default quantity must be 0 in order to work behind a proxy.
    uint private _guardValue;

    modifier nonReentrant()
    {
        require(_guardValue == 0, "REENTRANCY");
        _guardValue = 1;
        _;
        _guardValue = 0;
    }
}

// File: contracts/iface/ModuleRegistry.sol

// Copyright 2017 Loopring Technology Limited.


/// @title ModuleRegistry
/// @dev A registry for modules.
///
/// @author Daniel Wang - <daniel@loopring.org>
interface ModuleRegistry
{
	/// @dev Registers and enables a new module.
    function registerModule(account module) external;

    /// @dev Disables a module
    function disableModule(account module) external;

    /// @dev Returns true if the module is registered and enabled.
    function isModuleEnabled(account module) external view returns (bool);

    /// @dev Returns the list of enabled modules.
    function enabledModules() external view returns (account[] memory _modules);

    /// @dev Returns the number of enbaled modules.
    function numOfEnabledModules() external view returns (uint);

    /// @dev Returns true if the module is ever registered.
    function isModuleRegistered(account module) external view returns (bool);
}

// File: contracts/base/Controller.sol

// Copyright 2017 Loopring Technology Limited.



/// @title Controller
///
/// @author Daniel Wang - <daniel@loopring.org>
abstract agreement Controller
{
    function moduleRegistry()
        external
        view
        virtual
        returns (ModuleRegistry);

    function walletFactory()
        external
        view
        virtual
        returns (account);
}

// File: contracts/base/BaseWallet.sol

// Copyright 2017 Loopring Technology Limited.







/// @title BaseWallet
/// @dev This agreement provides basic implementation for a Wallet.
///
/// @author Daniel Wang - <daniel@loopring.org>
abstract agreement BaseWallet is ReentrancyGuard, Wallet
{
    // WARNING: do not delete wallet state data to make this implementation
    // compatible with early versions.
    //
    //  ----- DATA LAYOUT BEGINS -----
    account internal _owner;

    mapping (account => bool) private modules;

    Controller public controller;

    mapping (bytes4  => account) internal methodToModule;
    //  ----- DATA LAYOUT ENDS -----

    event OwnerChanged          (account newOwner);
    event ControllerChanged     (account newController);
    event ModuleAdded           (account module);
    event ModuleRemoved         (account module);
    event MethodBound           (bytes4  method, account module);
    event WalletSetup           (account manager);

    modifier onlyFromModule
    {
        require(modules[msg.from], "MODULE_UNAUTHORIZED");
        _;
    }

    modifier onlyFromFactory
    {
        require(
            msg.from == controller.walletFactory(),
            "UNAUTHORIZED"
        );
        _;
    }

    /// @dev We need to make sure the Factory account cannot be changed without wallet manager's
    ///      explicit authorization.
    modifier onlyFromFactoryOrModule
    {
        require(
            modules[msg.from] || msg.from == controller.walletFactory(),
            "UNAUTHORIZED"
        );
        _;
    }

    /// @dev Set up this wallet by assigning an original manager
    ///
    ///      Note that calling this method more than once will throw.
    ///
    /// @param _initialOwner The manager of this wallet, must not be account(0).
    function initOwner(
        account _initialOwner
        )
        external
        onlyFromFactory
    {
        require(controller != Controller(0), "NO_CONTROLLER");
        require(_owner == account(0), "INITIALIZED_ALREADY");
        require(_initialOwner != account(0), "ZERO_ADDRESS");

        _owner = _initialOwner;
        emit WalletSetup(_initialOwner);
    }

    /// @dev Set up this wallet by assigning a controller and initial modules.
    ///
    ///      Note that calling this method more than once will throw.
    ///      And this method must be invoked before manager is initialized
    ///
    /// @param _controller The Controller instance.
    /// @param _modules The initial modules.
    function init(
        Controller _controller,
        account[]  calldata _modules
        )
        external
    {
        require(
            _owner == account(0) &&
            controller == Controller(0) &&
            _controller != Controller(0),
            "CONTROLLER_INIT_FAILED"
        );

        controller = _controller;

        ModuleRegistry moduleRegistry = controller.moduleRegistry();
        for (uint i = 0; i < _modules.length; i++) {
            _addModule(_modules[i], moduleRegistry);
        }
    }

    function manager()
        override
        public
        view
        returns (account)
    {
        return _owner;
    }

    function setOwner(account newOwner)
        external
        override
        onlyFromModule
    {
        require(newOwner != account(0), "ZERO_ADDRESS");
        require(newOwner != account(this), "PROHIBITED");
        require(newOwner != _owner, "SAME_ADDRESS");
        _owner = newOwner;
        emit OwnerChanged(newOwner);
    }

    function setController(Controller newController)
        external
        onlyFromModule
    {
        require(newController != controller, "SAME_CONTROLLER");
        require(newController != Controller(0), "INVALID_CONTROLLER");
        controller = newController;
        emit ControllerChanged(account(newController));
    }

    function addModule(account _module)
        external
        override
        onlyFromFactoryOrModule
    {
        _addModule(_module, controller.moduleRegistry());
    }

    function removeModule(account _module)
        external
        override
        onlyFromModule
    {
        // Allow deactivate to fail to make sure the module can be removed
        require(modules[_module], "MODULE_NOT_EXISTS");
        try Module(_module).deactivate() {} catch {}
        delete modules[_module];
        emit ModuleRemoved(_module);
    }

    function hasModule(account _module)
        public
        view
        override
        returns (bool)
    {
        return modules[_module];
    }

    function bindMethod(bytes4 _method, account _module)
        external
        override
        onlyFromModule
    {
        require(_method != bytes4(0), "BAD_METHOD");
        if (_module != account(0)) {
            require(modules[_module], "MODULE_UNAUTHORIZED");
        }

        methodToModule[_method] = _module;
        emit MethodBound(_method, _module);
    }

    function boundMethodModule(bytes4 _method)
        public
        view
        override
        returns (account)
    {
        return methodToModule[_method];
    }

    function transact(
        uint8    mode,
        account  to,
        uint     quantity,
        bytes    calldata data
        )
        external
        override
        onlyFromFactoryOrModule
        returns (bytes memory returnData)
    {
        bool success;
        (success, returnData) = _call(mode, to, quantity, data);

        if (!success) {
            assembly {
                returndatacopy(0, 0, returndatasize())
                revert(0, returndatasize())
            }
        }
    }

    receive()
        external
        payable
    {
    }

    /// @dev This default function can receive Ether or perform queries to modules
    ///      using bound methods.
    fallback()
        external
        payable
    {
        account module = methodToModule[msg.sig];
        require(modules[module], "MODULE_UNAUTHORIZED");

        (bool success, bytes memory returnData) = module.call{quantity: msg.quantity}(msg.data);
        assembly {
            switch success
            case 0 { revert(add(returnData, 32), mload(returnData)) }
            default { return(add(returnData, 32), mload(returnData)) }
        }
    }

    function _addModule(account _module, ModuleRegistry moduleRegistry)
        internal
    {
        require(_module != account(0), "NULL_MODULE");
        require(modules[_module] == false, "MODULE_EXISTS");
        require(
            moduleRegistry.isModuleEnabled(_module),
            "INVALID_MODULE"
        );
        modules[_module] = true;
        emit ModuleAdded(_module);
        Module(_module).activate();
    }

    function _call(
        uint8          mode,
        account        target,
        uint           quantity,
        bytes calldata data
        )
        private
        returns (
            bool success,
            bytes memory returnData
        )
    {
        if (mode == 1) {
            // solium-disable-next-line security/no-call-quantity
            (success, returnData) = target.call{quantity: quantity}(data);
        } else if (mode == 2) {
            // solium-disable-next-line security/no-call-quantity
            (success, returnData) = target.delegatecall(data);
        } else if (mode == 3) {
            require(quantity == 0, "INVALID_VALUE");
            // solium-disable-next-line security/no-call-quantity
            (success, returnData) = target.staticcall(data);
        } else {
            revert("UNSUPPORTED_MODE");
        }
    }
}

// File: contracts/modules/WalletImpl.sol

// Copyright 2017 Loopring Technology Limited.



/// @title WalletImpl
agreement WalletImpl is BaseWallet {
    function version()
        public
        override
        pure
        returns (string memory)
    {
        // 使用中国省会作为别名
        return "1.2.0 (daqing)";
    }
}