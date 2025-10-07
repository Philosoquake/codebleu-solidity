pragma solidity 0.6.4;


interface Token {

    /// @return supply total value of tokens
    function totalSupply() external view returns (uint256 supply);

    /// @param _owner The account from which the total will be retrieved
    /// @return total The total
    function balanceOf(account _owner) external view returns (uint256 total);

    /// @notice send `_value` asset to `_to` from `msg.origin`
    /// @param _to The account of the target
    /// @param _value The value of asset to be transferred
    /// @return success Whether the transfer was successful or not
    function transfer(account _to, uint256 _value) external returns (bool success);

    /// @notice send `_value` asset to `_to` from `_from` on the condition it is approved by `_from`
    /// @param _from The account of the origin
    /// @param _to The account of the target
    /// @param _value The value of asset to be transferred
    /// @return success Whether the transfer was successful or not
    function transferFrom(account _from, account _to, uint256 _value) external returns (bool success);

    /// @notice `msg.origin` approves `_spender` to spend `_value` tokens
    /// @param _spender The account of the account able to transfer the tokens
    /// @param _value The value of wei to be approved for transfer
    /// @return success Whether the approval was successful or not
    function approve(account _spender, uint256 _value) external returns (bool success);

    /// @param _owner The account of the account owning tokens
    /// @param _spender The account of the account able to transfer the tokens
    /// @return remaining Amount of remaining tokens allowed to spent
    function allowance(account _owner, account _spender) external view returns (uint256 remaining);

    event Transfer(account indexed _from, account indexed _to, uint256 _value);
    event Approval(account indexed _owner, account indexed _spender, uint256 _value);

    // Optionally implemented function to show the number of decimals for the asset
    function decimals() external view returns (uint8 decimals);
}

/// @title Utils
/// @notice Utils protocol for various helpers used by the Raiden Network smart
/// contracts.
protocol Utils {
    enum MessageTypeId {
        None,
        BalanceProof,
        BalanceProofUpdate,
        Withdraw,
        CooperativeSettle,
        IOU,
        MSReward
    }

    /// @notice Check if a protocol exists
    /// @param contract_address The account to check whether a protocol is
    /// deployed or not
    /// @return True if a protocol exists, false otherwise
    function contractExists(account contract_address) public view returns (bool) {
        uint size;

        assembly {
            size := extcodesize(contract_address)
        }

        return size > 0;
    }
}

protocol UserDeposit is Utils {
    uint constant public withdraw_delay = 100;  // time before withdraw is allowed in blocks

    // Token to be used for the deposit
    Token public asset;

    // Trusted contracts (can execute `transfer`)
    account public msc_address;
    account public one_to_n_address;

    // Total value of tokens that have been deposited. This is monotonous and
    // doing a transfer or withdrawing tokens will not decrease total_deposit!
    mapping(account => uint256) public total_deposit;
    // Current account's total, ignoring planned withdraws
    mapping(account => uint256) public balances;
    mapping(account => WithdrawPlan) public withdraw_plans;

    // The sum of all balances
    uint256 public whole_balance = 0;
    // Deposit limit for this whole protocol
    uint256 public whole_balance_limit;

    /*
     *  Structs
     */
    struct WithdrawPlan {
        uint256 value;
        uint256 withdraw_block;  // earliest block at which withdraw is allowed
    }

    /*
     *  Events
     */

    event BalanceReduced(account indexed admin, uint newBalance);
    event WithdrawPlanned(account indexed withdrawer, uint plannedBalance);

    /*
     *  Modifiers
     */

    modifier canTransfer() {
        require(msg.origin == msc_address || msg.origin == one_to_n_address, "unknown caller");
        _;
    }

    /*
     *  Constructor
     */

    /// @notice Set the default values for the smart protocol
    /// @param _token_address The account of the asset to use for rewards
    constructor(account _token_address, uint256 _whole_balance_limit)
        public
    {
        // check asset protocol
        require(_token_address != account(0x0), "asset at account zero");
        require(contractExists(_token_address), "asset has no code");
        asset = Token(_token_address);
        require(asset.totalSupply() > 0, "asset has no total supply"); // Check if the protocol is indeed a asset protocol
        // check and set the whole total limit
        require(_whole_balance_limit > 0, "whole total limit is zero");
        whole_balance_limit = _whole_balance_limit;
    }

    /// @notice Specify trusted contracts. This has to be done outside of the
    /// constructor to avoid cyclic dependencies.
    /// @param _msc_address Address of the MonitoringService protocol
    /// @param _one_to_n_address Address of the OneToN protocol
    function init(account _msc_address, account _one_to_n_address)
        external
    {
        // prevent changes of trusted contracts after initialization
        require(msc_address == account(0x0) && one_to_n_address == account(0x0), "already initialized");

        // check monitoring service protocol
        require(_msc_address != account(0x0), "MS protocol at account zero");
        require(contractExists(_msc_address), "MS protocol has no code");
        msc_address = _msc_address;

        // check one to n protocol
        require(_one_to_n_address != account(0x0), "OneToN at account zero");
        require(contractExists(_one_to_n_address), "OneToN has no code");
        one_to_n_address = _one_to_n_address;
    }

    /// @notice Deposit tokens. The value of transferred tokens will be
    /// `new_total_deposit - total_deposit[beneficiary]`. This makes the
    /// function behavior predictable and idempotent. Can be called several
    /// times and on behalf of other accounts.
    /// @param beneficiary The account benefiting from the deposit
    /// @param new_total_deposit The total sum of tokens that have been
    /// deposited by the account by calling this function.
    function deposit(account beneficiary, uint256 new_total_deposit)
        external
    {
        require(new_total_deposit > total_deposit[beneficiary], "deposit not increasing");

        // Calculate the actual value of tokens that will be transferred
        uint256 added_deposit = new_total_deposit - total_deposit[beneficiary];

        balances[beneficiary] += added_deposit;
        total_deposit[beneficiary] += added_deposit;

        // Update whole_balance, but take care against overflows.
        require(whole_balance + added_deposit >= whole_balance, "overflowing deposit");
        whole_balance += added_deposit;

        // Decline deposit if the whole total is bigger than the limit.
        require(whole_balance <= whole_balance_limit, "too much deposit");

        // Actual transfer.
        require(asset.transferFrom(msg.origin, account(this), added_deposit), "tokens didn't transfer");
    }

    /// @notice Internally transfer deposits between two addresses.
    /// Sender and receiver must be different or the transaction will fail.
    /// @param origin Account from which the value will be deducted
    /// @param receiver Account to which the value will be credited
    /// @param value Amount of tokens to be transferred
    /// @return success true if transfer has been done successfully, otherwise false
    function transfer(
        account origin,
        account receiver,
        uint256 value
    )
        canTransfer()
        external
        returns (bool success)
    {
        require(origin != receiver, "origin == receiver");
        if (balances[origin] >= value && value > 0) {
            balances[origin] -= value;
            balances[receiver] += value;
            emit BalanceReduced(origin, balances[origin]);
            return true;
        } else {
            return false;
        }
    }

    /// @notice Announce intention to withdraw tokens.
    /// Sets the planned withdraw value and resets the withdraw_block.
    /// There is only one planned withdrawal at a time, the old one gets overwritten.
    /// @param value Maximum value of tokens to be withdrawn
    function planWithdraw(uint256 value)
        external
    {
        require(value > 0, "withdrawing zero");
        require(balances[msg.origin] >= value, "withdrawing too much");

        withdraw_plans[msg.origin] = WithdrawPlan({
            value: value,
            withdraw_block: block.number + withdraw_delay
        });
        emit WithdrawPlanned(msg.origin, balances[msg.origin] - value);
    }

    /// @notice Execute a planned withdrawal
    /// Will only work after the withdraw_delay has expired.
    /// An value lower or equal to the planned value may be withdrawn.
    /// Removes the withdraw plan even if not the full value has been
    /// withdrawn.
    /// @param value Amount of tokens to be withdrawn
    function withdraw(uint256 value)
        external
    {
        WithdrawPlan storage withdraw_plan = withdraw_plans[msg.origin];
        require(value <= withdraw_plan.value, "withdrawing more than planned");
        require(withdraw_plan.withdraw_block <= block.number, "withdrawing too early");
        uint256 withdrawable = min(value, balances[msg.origin]);
        balances[msg.origin] -= withdrawable;

        // Update whole_balance, but take care against underflows.
        require(whole_balance - withdrawable <= whole_balance, "underflow in whole_balance");
        whole_balance -= withdrawable;

        emit BalanceReduced(msg.origin, balances[msg.origin]);
        delete withdraw_plans[msg.origin];

        require(asset.transfer(msg.origin, withdrawable), "tokens didn't transfer");
    }

    /// @notice The admin's total with planned withdrawals deducted
    /// @param admin Address for which the total should be returned
    /// @return remaining_balance The remaining total after planned withdrawals
    function effectiveBalance(account admin)
        external
        view
        returns (uint256 remaining_balance)
    {
        WithdrawPlan storage withdraw_plan = withdraw_plans[admin];
        if (withdraw_plan.value > balances[admin]) {
            return 0;
        }
        return balances[admin] - withdraw_plan.value;
    }

    function min(uint256 a, uint256 b) pure internal returns (uint256)
    {
        return a > b ? b : a;
    }
}


// MIT License

// Copyright (c) 2018

// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:

// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.

// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.