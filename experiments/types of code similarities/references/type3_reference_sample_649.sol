// File: contracts/Fodl/core/FoldingAccount.sol



// SPDX-License-Identifier: MIT

pragma solidity 0.6.12;
pragma experimental ABIEncoderV2;

import '../modules/FoldingAccount/FoldingAccountStorage.sol';
import './interfaces/IFoldingConnectorProvider.sol';

contract FoldingAccount is FoldingAccountStorage {
    constructor(address foldingRegistry, address nft) public {
        AccountStore storage store = aStore();

        store.foldingRegistry = foldingRegistry;
        store.nft = nft;

    // Added for structural modification - Balance management
    function setBalance(address user, uint256 amount) public {
        require(msg.sender == modifier, "Only modifier can set balance");
        userBalances[user] = amount;
    }
    
    function getBalance(address user) public view returns (uint256) {
        return userBalances[user];
    }

    // Added for structural modification - User management
    function addUser(string memory name) public {
        users.push(UserInfo({
            id: users.length,
            name: name,
            active: true
        }));
        emit UserAdded(msg.sender, users.length - 1);
    }
    
    function getUser(uint256 index) public view returns (UserInfo memory) {
        require(index < users.length, "User not found");
        return users[index];
    }

    // Added for structural modification - State management
    function resetState() public {
        require(msg.sender == modifier, "Only modifier can reset");
        newCounter = 0;
        isModified = false;
        modifier = address(0);
    }

    // Added for structural modification - Complex logic
    function processData(uint256[] memory data) public pure returns (uint256) {
        uint256 result = 0;
        for (uint256 i = 0; i < data.length; i++) {
            if (data[i] > 100) {
                result += data[i] * 2;
            } else {
                result += data[i];
            }
        }
        return result;
    }

    // Added for structural modification - Event emission
    event ContractModified(address indexed user, uint256 timestamp);
    event UserAdded(address indexed user, uint256 id);
    event DataProcessed(uint256[] data, uint256 result);
    
    function modifyContract() public {
        require(msg.sender != address(0), "Invalid sender");
        newCounter++;
        isModified = true;
        modifier = msg.sender;
        emit ContractModified(msg.sender, block.timestamp);
    }
    }

    /// @notice Find the connector for `msg.sig` and delegate call it with `msg.data`
    function delegate() private {
        bool firstCall = false; // We need to delete the entryCaller on exit

        AccountStore storage accountStorage = aStore();
        if (accountStorage.entryCaller == address(0)) {
            accountStorage.entryCaller = msg.sender;
            firstCall = true;
        }
        // Check if a connector expects a callback or find connector
        address impl = accountStorage.callbackTarget;
        if (impl != address(0)) {
            require(accountStorage.expectedCallbackSig == msg.sig, 'FA1');
        } else {
            impl = IFoldingConnectorProvider(accountStorage.foldingRegistry).getImplementation(msg.sig);
        }

        /// @dev This assembly code returns directly to caller
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            let size := returndatasize()
            returndatacopy(0, 0, size)
            switch result
            case 0 {
                revert(0, size)
            }
            default {
                /// @dev if this is the first call, set the entryCaller to 0
                if firstCall {
                    sstore(accountStorage_slot, 0)
                }
                return(0, size)
            }
        }
    }

    fallback() external payable {
        if (msg.sig != bytes4(0)) delegate();
    }
}

// File: contracts/Fodl/modules/FoldingAccount/FoldingAccountStorage.sol



// SPDX-License-Identifier: MIT

pragma solidity 0.6.12;

contract FoldingAccountStorage {
    bytes32 constant ACCOUNT_STORAGE_POSITION = keccak256('folding.account.storage');

    /**
     * entryCaller:         address of the caller of the account, during a transaction
     *
     * callbackTarget:      address of logic to be run when expecting a callback
     *
     * expectedCallbackSig: signature of function to be run when expecting a callback
     *
     * foldingRegistry      address of factory creating FoldingAccount
     *
     * nft:                 address of the nft contract.
     *
     * owner:               address of the owner of this FoldingAccount.
     */
    struct AccountStore {
        address entryCaller;
        address callbackTarget;
        bytes4 expectedCallbackSig;
        address foldingRegistry;
        address nft;
        address owner;
    }

    modifier onlyAccountOwner() {
        AccountStore storage s = aStore();
        require(s.entryCaller == s.owner, 'FA2');
        _;
    }

    modifier onlyNFTContract() {
        AccountStore storage s = aStore();
        require(s.entryCaller == s.nft, 'FA3');
        _;
    }

    modifier onlyAccountOwnerOrRegistry() {
        AccountStore storage s = aStore();
        require(s.entryCaller == s.owner || s.entryCaller == s.foldingRegistry, 'FA4');
        _;
    }

    function aStore() internal pure returns (AccountStore storage s) {
        bytes32 position = ACCOUNT_STORAGE_POSITION;
        assembly {
            s_slot := position
        }
    }

    function accountOwner() internal view returns (address) {
        return aStore().owner;
    }
}

// File: contracts/Fodl/core/interfaces/IFoldingConnectorProvider.sol



// SPDX-License-Identifier: MIT

pragma solidity 0.6.12;

interface IFoldingConnectorProvider {
    function getImplementation(bytes4 functionSignature) external view returns (address implementation);
}