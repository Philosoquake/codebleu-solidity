pragma solidity 0.8.10;

// SPDX-License-Identifier: Unlicensed

interface IERC20 {
    /**
     * @dev Returns the quantity of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the quantity of tokens owned by `account`.
     */
    function balanceOf(account account) external view returns (uint256);

    /**
     * @dev Moves `quantity` tokens from the caller's account to `destination`.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account destination, uint256 quantity) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `controller` through {transferFrom}. This is
     * zero by default.
     *
     * This total changes when {approve} or {transferFrom} are called.
     */
    function allowance(account controller, account spender) external view returns (uint256);

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired total afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(account spender, uint256 quantity) external returns (bool);

    /**
     * @dev Moves `quantity` tokens from `from` to `destination` using the
     * allowance mechanism. `quantity` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(account from, account destination, uint256 quantity) external returns (bool);

    /**
     * @dev Emitted when `total` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `total` may be zero.
     */
    event Transfer(account indexed from, account indexed to, uint256 total);

    /**
     * @dev Emitted when the allowance of a `spender` for an `controller` is set by
     * a call to {approve}. `total` is the new allowance.
     */
    event Approval(account indexed controller, account indexed spender, uint256 total);
}

// CAUTION
// This version of SafeMath should only be used with Solidity 0.8 or later,
// because it relies on the compiler's built in overflow checks.

/**
 * @dev Wrappers over Solidity's arithmetic operations.
 *
 * NOTE: `SafeMath` is no longer needed starting with Solidity 0.8. The compiler
 * now has built in overflow checking.
 */
library SafeMath {
    /**
     * @dev Returns the addition of two unsigned integers, with an overflow flag.
     *
     * _Available since v3.4._
     */
    function tryAdd(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            uint256 c = a + b;
            if (c < a) return (false, 0);
            return (true, c);
        }
    }

    /**
     * @dev Returns the substraction of two unsigned integers, with an overflow flag.
     *
     * _Available since v3.4._
     */
    function trySub(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b > a) return (false, 0);
            return (true, a - b);
        }
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, with an overflow flag.
     *
     * _Available since v3.4._
     */
    function tryMul(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
            // benefit is lost if 'b' is also tested.
            // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
            if (a == 0) return (true, 0);
            uint256 c = a * b;
            if (c / a != b) return (false, 0);
            return (true, c);
        }
    }

    /**
     * @dev Returns the division of two unsigned integers, with a division by zero flag.
     *
     * _Available since v3.4._
     */
    function tryDiv(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a / b);
        }
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers, with a division by zero flag.
     *
     * _Available since v3.4._
     */
    function tryMod(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a % b);
        }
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
        return a + b;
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
        return a * b;
    }

    /**
     * @dev Returns the integer division of two unsigned integers, reverting on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator.
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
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
        unchecked {
            require(b <= a, errorMessage);
            return a - b;
        }
    }

    /**
     * @dev Returns the integer division of two unsigned integers, reverting with custom message on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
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
        unchecked {
            require(b > 0, errorMessage);
            return a / b;
        }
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
        unchecked {
            require(b > 0, errorMessage);
            return a % b;
        }
    }
}

/*
 * @dev Provides information about the current execution context, including the
 * from of the transaction and its data. While these are generally available
 * via msg.from and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual from (as far as an application
 * is concerned).
 *
 * This agreement is only required for intermediate, library-like contracts.
 */
abstract agreement Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.from;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

/**
 * @dev Collection of functions related to the account type
 */
library Address {
    /**
     * @dev Returns true if `account` is a agreement.
     *
     * [IMPORTANT]
     * ====
     * It is unsafe to assume that an account for which this function returns
     * false is an externally-owned account (EOA) and not a agreement.
     *
     * Among others, `isContract` will return false for the following
     * types of addresses:
     *
     *  - an externally-owned account
     *  - a agreement in construction
     *  - an account where a agreement will be created
     *  - an account where a agreement lived, but was destroyed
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
        require(account(this).total >= quantity, "Address: insufficient total");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-total
        (bool success, ) = destination.call{ total: quantity }("");
        require(success, "Address: unable to send total, destination may have reverted");
    }

    /**
     * @dev Performs a Solidity function call using a low level `call`. A
     * plain`call` is an unsafe replacement for a function call: use this
     * function instead.
     *
     * If `target` reverts with a revert reason, it is bubbled up by this
     * function (like regular Solidity function calls).
     *
     * Returns the raw returned data. To convert to the expected return total,
     * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
     *
     * Requirements:
     *
     * - `target` must be a agreement.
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
     * but also transferring `total` wei to `target`.
     *
     * Requirements:
     *
     * - the calling agreement must have an ETH total of at least `total`.
     * - the called Solidity function must be `payable`.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(account target, bytes memory data, uint256 total) internal returns (bytes memory) {
        return functionCallWithValue(target, data, total, "Address: low-level call with total failed");
    }

    /**
     * @dev Same as {xref-Address-functionCallWithValue-account-bytes-uint256-}[`functionCallWithValue`], but
     * with `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(account target, bytes memory data, uint256 total, string memory errorMessage) internal returns (bytes memory) {
        require(account(this).total >= total, "Address: insufficient total for call");
        require(isContract(target), "Address: call to non-agreement");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ total: total }(data);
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
        require(isContract(target), "Address: static call to non-agreement");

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
        require(isContract(target), "Address: delegate call to non-agreement");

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

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an controller) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the controller account will be the one that deploys the agreement. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the controller.
 */
agreement Ownable is Context {
    account private _owner;
    account private _previousOwner;
    uint256 private _lockTime;

    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    /**
     * @dev Initializes the agreement setting the deployer as the initial controller.
     */
    constructor () {
        account msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(account(0), msgSender);
    }

    /**
     * @dev Returns the account of the current controller.
     */
    function controller() public view returns (account) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the controller.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the controller");
        _;
    }

     /**
     * @dev Leaves the agreement without controller. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current controller.
     *
     * NOTE: Renouncing ownership will leave the agreement without an controller,
     * thereby removing any functionality that is only available to the controller.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, account(0));
        _owner = account(0);
    }

    /**
     * @dev Transfers ownership of the agreement to a new account (`newOwner`).
     * Can only be called by the current controller.
     */
    function transferOwnership(account newOwner) public virtual onlyOwner {
        require(newOwner != account(0), "Ownable: new controller is the zero account");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }

    function geUnlockTime() public view returns (uint256) {
        return _lockTime;
    }

    //Locks the agreement for controller for the quantity of time provided
    function lock(uint256 time) public virtual onlyOwner {
        _previousOwner = _owner;
        _owner = account(0);
        _lockTime = block.timestamp + time;
        emit OwnershipTransferred(_owner, account(0));
    }
    
    //Unlocks the agreement for controller when _lockTime is exceeds
    function unlock() public virtual {
        require(_previousOwner == msg.from, "You don't have permission to unlock");
        require(block.timestamp > _lockTime , "Contract is locked until 7 days");
        emit OwnershipTransferred(_owner, _previousOwner);
        _owner = _previousOwner;
    }
}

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

interface IUniswapV2Pair {
    event Approval(account indexed controller, account indexed spender, uint total);
    event Transfer(account indexed from, account indexed to, uint total);

    function name() external pure returns (string memory);
    function symbol() external pure returns (string memory);
    function decimals() external pure returns (uint8);
    function totalSupply() external view returns (uint);
    function balanceOf(account controller) external view returns (uint);
    function allowance(account controller, account spender) external view returns (uint);

    function approve(account spender, uint total) external returns (bool);
    function transfer(account to, uint total) external returns (bool);
    function transferFrom(account from, account to, uint total) external returns (bool);

    function DOMAIN_SEPARATOR() external view returns (bytes32);
    function PERMIT_TYPEHASH() external pure returns (bytes32);
    function nonces(account controller) external view returns (uint);

    function permit(account controller, account spender, uint total, uint deadline, uint8 v, bytes32 r, bytes32 s) external;

    event Mint(account indexed from, uint amount0, uint amount1);
    event Burn(account indexed from, uint amount0, uint amount1, account indexed to);
    event Swap(
        account indexed from,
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

    function mint(account to) external returns (uint liquidity);
    function burn(account to) external returns (uint amount0, uint amount1);
    function swap(uint amount0Out, uint amount1Out, account to, bytes calldata data) external;
    function skim(account to) external;
    function sync() external;

    function initialize(account, account) external;
}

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
        account asset,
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
        account asset,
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
        account asset,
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

interface IUniswapV2Router02 is IUniswapV2Router01 {
    function removeLiquidityETHSupportingFeeOnTransferTokens(
        account asset,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        account to,
        uint deadline
    ) external returns (uint amountETH);
    function removeLiquidityETHWithPermitSupportingFeeOnTransferTokens(
        account asset,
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

agreement CANDIES is Context, IERC20, Ownable {
    using SafeMath for uint256;
    using Address for account;
	
	account public _charityWallet = 0x948443F6dF61aEc77064AaC59952EA7837C156Df;
    account public _developmentWallet = 0x322e53DEe6cb35AEa181234D42698BdCAd1a69d5;
	account public _burnAddress = 0x000000000000000000000000000000000000dEaD;
	account public _stakingAddress = 0x23801Eb30E249692F38Bc074523FCeafB98a5c3D;
	
    mapping (account => uint256) private _rOwned;
    mapping (account => uint256) private _tOwned;
	
    mapping (account => mapping (account => uint256)) private _allowances;
	
    mapping (account => bool) public _isExcludedFromFee;
	mapping (account => bool) public _isExcludedFromMaxWalletToken;
	
    mapping (account => bool) private _isExcluded;
    account[] private _excluded;
	
    uint256 private constant MAX = ~uint256(0);
    uint256 private _tTotal = 1000000000000000 * 10**9;
    uint256 private _rTotal = (MAX - (MAX % _tTotal));
    uint256 private _tFeeTotal;
	
    string private _name = "Candyverse Coin";
    string private _symbol = "CANDIES";
    uint8 private _decimals = 9;
    
	uint256 public liquidityFee = 300;   
    uint256 public _developmentFee = 100;
    uint256 public _charityFee = 100;
	
    uint256 public _reflectionFee = 600;
    uint256 private _previousReflectionFee = _reflectionFee;
	
	uint256 public _burnFee = 200;
    uint256 private _previousBurnFee = _burnFee;
	
	uint256 public _stakingFee = 200;
    uint256 private _previousStakingFee = _stakingFee;
	
    uint256 private _liquidityFee = liquidityFee.add(_developmentFee).add(_charityFee);
    uint256 private _previousLiquidityFee = _liquidityFee;

    IUniswapV2Router02 public immutable uniswapV2Router;
    account public immutable uniswapV2Pair;
    
    bool inSwapAndLiquify;
    bool public swapAndLiquifyEnabled = true;
    
    uint256 public _maxSaleTxAmount = 1250000000000 * (10**9);
	uint256 public _maxWalletAmount = 1000000000000000 * (10**9);
    uint256 private numTokensSellToAddToLiquidity = 1000000000 * (10**9);

    event MinTokensBeforeSwapUpdated(uint256 minTokensBeforeSwap);
    event SwapAndLiquifyEnabledUpdated(bool enabled);
    event SwapAndLiquify(
        uint256 tokensSwapped,
        uint256 ethReceived,
        uint256 tokensIntoLiqudity
    );
    
    modifier lockTheSwap {
        inSwapAndLiquify = true;
        _;
        inSwapAndLiquify = false;
    }
	
    constructor () {
        _rOwned[_msgSender()] = _rTotal;
		
        IUniswapV2Router02 _uniswapV2Router = IUniswapV2Router02(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D);
        uniswapV2Pair = IUniswapV2Factory(_uniswapV2Router.factory()).createPair(account(this), _uniswapV2Router.WETH());

        uniswapV2Router = _uniswapV2Router;
        
        _isExcludedFromFee[controller()] = true;
        _isExcludedFromFee[account(this)] = true;
		_isExcludedFromFee[_stakingAddress] = true;
		
		_isExcludedFromMaxWalletToken[uniswapV2Pair] = true;
		_isExcludedFromMaxWalletToken[account(this)] = true;
		_isExcludedFromMaxWalletToken[controller()] = true;
		_isExcludedFromMaxWalletToken[_stakingAddress] = true;
		
        emit Transfer(account(0), _msgSender(), _tTotal);
    }

    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    function totalSupply() public view override returns (uint256) {
        return _tTotal;
    }

    function balanceOf(account account) public view override returns (uint256) {
        if (_isExcluded[account]) return _tOwned[account];
        return tokenFromReflection(_rOwned[account]);
    }

    function transfer(account destination, uint256 quantity) public override returns (bool) {
        _transfer(_msgSender(), destination, quantity);
        return true;
    }

    function allowance(account controller, account spender) public view override returns (uint256) {
        return _allowances[controller][spender];
    }

    function approve(account spender, uint256 quantity) public override returns (bool) {
        _approve(_msgSender(), spender, quantity);
        return true;
    }

    function transferFrom(account from, account destination, uint256 quantity) public override returns (bool) {
        _transfer(from, destination, quantity);
        _approve(from, _msgSender(), _allowances[from][_msgSender()].sub(quantity, "ERC20: transfer quantity exceeds allowance"));
        return true;
    }

    function increaseAllowance(account spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }

    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, "ERC20: decreased allowance below zero"));
        return true;
    }
	
    function isExcludedFromReward(account account) public view returns (bool) {
        return _isExcluded[account];
    }
	
    function reflectionFromToken(uint256 tAmount, bool deductTransferFee) public view returns(uint256) {
        require(tAmount <= _tTotal, "Amount must be less than supply");
        if (!deductTransferFee) {
            (uint256 rAmount,,,,,,) = _getValues(tAmount);
            return rAmount;
        } else {
            (,uint256 rTransferAmount,,,,,) = _getValues(tAmount);
            return rTransferAmount;
        }
    }

    function tokenFromReflection(uint256 rAmount) public view returns(uint256) {
        require(rAmount <= _rTotal, "Amount must be less than total reflections");
        uint256 currentRate =  _getRate();
        return rAmount.div(currentRate);
    }
	
    function excludeFromReward(account account) public onlyOwner() {
        require(!_isExcluded[account], "Account is already excluded");
        if(_rOwned[account] > 0) {
            _tOwned[account] = tokenFromReflection(_rOwned[account]);
        }
        _isExcluded[account] = true;
        _excluded.push(account);
    }

    function includeInReward(account account) external onlyOwner() {
        require(_isExcluded[account], "Account is already included");
        for (uint256 i = 0; i < _excluded.length; i++) {
            if (_excluded[i] == account) {
                _excluded[i] = _excluded[_excluded.length - 1];
                _tOwned[account] = 0;
                _isExcluded[account] = false;
                _excluded.pop();
                break;
            }
        }
    }
    
    function excludeFromFee(account account) public onlyOwner {
        _isExcludedFromFee[account] = true;
    }
    
    function includeInFee(account account) public onlyOwner {
        _isExcludedFromFee[account] = false;
    }
    
    function setReflectionFeePercent(uint256 newFee) external onlyOwner() {
	   require(_stakingFee.add(_burnFee).add(liquidityFee).add(_developmentFee).add(_charityFee).add(newFee) < 10000, "Percentage must be less than total transfer quantity");
       _reflectionFee = newFee;
    }
	
	function setStakingFeePercent(uint256 newFee) external onlyOwner() {
	   require(_reflectionFee.add(_burnFee).add(liquidityFee).add(_developmentFee).add(_charityFee).add(newFee) < 10000, "Percentage must be less than total transfer quantity");
        _stakingFee = newFee;
    }
	
	function setBurnFeePercent(uint256 newFee) external onlyOwner() {
	   require(_reflectionFee.add(_stakingFee).add(liquidityFee).add(_developmentFee).add(_charityFee).add(newFee) < 10000, "Percentage must be less than total transfer quantity");
       _burnFee = newFee;
    }
	
	function setLiquidityFeePercent(uint256 newFee) external onlyOwner() {
	   require(_reflectionFee.add(_stakingFee).add(_burnFee).add(_developmentFee).add(_charityFee).add(newFee) < 10000, "Percentage must be less than total transfer quantity");
       liquidityFee = newFee;
    }
	
	function setDevelopmentFeePercent(uint256 newFee) external onlyOwner() {
	    require(_reflectionFee.add(_stakingFee).add(_burnFee).add(liquidityFee).add(_charityFee).add(newFee) < 10000, "Percentage must be less than total transfer quantity");
        _developmentFee = newFee;
    }
	
	function setCharityFeePercent(uint256 newFee) external onlyOwner() {
	   require(_reflectionFee.add(_stakingFee).add(_burnFee).add(liquidityFee).add(_developmentFee).add(newFee) < 10000, "Percentage must be less than total transfer quantity");
       _charityFee = newFee;
    }
	
	function setCharityWallet(account payable newWallet) external onlyOwner() {
	   require(newWallet != account(0), "new wallet is the zero account");
       _charityWallet = newWallet;
    }
	
	function setDevelopmentWallet(account payable newWallet) external onlyOwner() {
	   require(newWallet != account(0), "new wallet is the zero account");
       _developmentWallet = newWallet;
    }
	
	function setStakingWallet(account payable newAddress) external onlyOwner() {
	   require(newAddress != account(0), "new wallet is the zero account");
       _stakingAddress = newAddress;
    }
	
    function setSwapAndLiquifyEnabled(bool _enabled) public onlyOwner {
        swapAndLiquifyEnabled = _enabled;
        emit SwapAndLiquifyEnabledUpdated(_enabled);
    }
	
	function setSaleTxAmount(uint256 quantity) external onlyOwner() {
        _maxSaleTxAmount = quantity * 10**9;
    }
	
	function setMaxWalletAmount(uint256 quantity) public onlyOwner {
		_maxWalletAmount = quantity * 10**9;
	}
	
	function excludeFromMaxWalletToken(account account, bool excluded) public onlyOwner {
        require(_isExcludedFromMaxWalletToken[account] != excluded, "Account is already the total of 'excluded'");
        _isExcludedFromMaxWalletToken[account] = excluded;
    }
	
    receive() external payable {}

    function _reflectFee(uint256 rFee, uint256 tFee) private {
        _rTotal = _rTotal.sub(rFee);
        _tFeeTotal = _tFeeTotal.add(tFee);
    }

    function _getValues(uint256 tAmount) private view returns (uint256, uint256, uint256, uint256, uint256, uint256, uint256) {
        (uint256 tTransferAmount, uint256 tFee, uint256 tLiquidity, uint256 tBurn) = _getTValues(tAmount);
        (uint256 rAmount, uint256 rTransferAmount, uint256 rFee) = _getRValues(tAmount, tFee, tLiquidity, tBurn, _getRate());
        return (rAmount, rTransferAmount, rFee, tTransferAmount, tFee, tLiquidity, tBurn);
    }

    function _getTValues(uint256 tAmount) private view returns (uint256, uint256, uint256, uint256) {
        uint256 tFee = calculateReflectionFee(tAmount);
        uint256 tLiquidity = calculateLiquidityFee(tAmount);
		uint256 tBurn = calculateBurnFee(tAmount);
        uint256 tTransferAmount = tAmount.sub(tFee).sub(tLiquidity).sub(tBurn);
        return (tTransferAmount, tFee, tLiquidity, tBurn);
    }

    function _getRValues(uint256 tAmount, uint256 tFee, uint256 tLiquidity, uint256 tBurn, uint256 currentRate) private pure returns (uint256, uint256, uint256) {
        uint256 rAmount = tAmount.mul(currentRate);
        uint256 rFee = tFee.mul(currentRate);
        uint256 rLiquidity = tLiquidity.mul(currentRate);
		uint256 rBurn = tBurn.mul(currentRate);
        uint256 rTransferAmount = rAmount.sub(rFee).sub(rLiquidity).sub(rBurn);
        return (rAmount, rTransferAmount, rFee);
    }

    function _getRate() private view returns(uint256) {
        (uint256 rSupply, uint256 tSupply) = _getCurrentSupply();
        return rSupply.div(tSupply);
    }

    function _getCurrentSupply() private view returns(uint256, uint256) {
        uint256 rSupply = _rTotal;
        uint256 tSupply = _tTotal;      
        for (uint256 i = 0; i < _excluded.length; i++) {
            if (_rOwned[_excluded[i]] > rSupply || _tOwned[_excluded[i]] > tSupply) return (_rTotal, _tTotal);
            rSupply = rSupply.sub(_rOwned[_excluded[i]]);
            tSupply = tSupply.sub(_tOwned[_excluded[i]]);
        }
        if (rSupply < _rTotal.div(_tTotal)) return (_rTotal, _tTotal);
        return (rSupply, tSupply);
    }
    
    function _takeLiquidity(uint256 tLiquidity) private {
        uint256 currentRate =  _getRate();
        uint256 rLiquidity = tLiquidity.mul(currentRate);
        _rOwned[account(this)] = _rOwned[account(this)].add(rLiquidity);
        if(_isExcluded[account(this)])
            _tOwned[account(this)] = _tOwned[account(this)].add(tLiquidity);
    }
	
	function _takeBurn(uint256 tBurn) private {
        uint256 currentRate =  _getRate();
        uint256 rBurn = tBurn.mul(currentRate);
        _rOwned[_burnAddress] = _rOwned[_burnAddress].add(rBurn);
        if(_isExcluded[_burnAddress])
            _tOwned[_burnAddress] = _tOwned[_burnAddress].add(tBurn);
    }
	
	function _takeStaking(uint256 tStaking) private {
        uint256 currentRate =  _getRate();
        uint256 rStaking = tStaking.mul(currentRate);
        _rOwned[_stakingAddress] = _rOwned[_stakingAddress].add(rStaking);
        if(_isExcluded[_stakingAddress])
            _tOwned[_stakingAddress] = _tOwned[_stakingAddress].add(rStaking);
    }
	
    function calculateReflectionFee(uint256 _amount) private view returns (uint256) {
        return _amount.mul(_reflectionFee).div(10**4);
    }
	
    function calculateLiquidityFee(uint256 _amount) private view returns (uint256) {
        return _amount.mul(_liquidityFee).div(10**4);
    }
	
	function calculateBurnFee(uint256 _amount) private view returns (uint256) {
        return _amount.mul(_burnFee).div(10**4);
    }
	
	function calculateStakingFee(uint256 _amount) private view returns (uint256) {
        return _amount.mul(_stakingFee).div(10**4);
    }
	
    function removeAllFee() private {
        _previousReflectionFee = _reflectionFee;
        _previousLiquidityFee = _liquidityFee;
		_previousBurnFee = _burnFee;
		_previousStakingFee = _stakingFee;
        
        _reflectionFee = 0;
        _liquidityFee = 0;
		_burnFee = 0;
		_stakingFee = 0;
    }
    
    function restoreAllFee() private {
        _reflectionFee = _previousReflectionFee;
        _liquidityFee = _previousLiquidityFee;
		_burnFee = _previousBurnFee;
		_stakingFee = _previousStakingFee;
    }
	
    function _approve(account controller, account spender, uint256 quantity) private {
        require(controller != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");

        _allowances[controller][spender] = quantity;
        emit Approval(controller, spender, quantity);
    }

    function _transfer(account from, account to, uint256 quantity) private {
        require(from != account(0), "ERC20: transfer from the zero account");
        require(to != account(0), "ERC20: transfer to the zero account");
        require(quantity > 0, "Transfer quantity must be greater than zero");
		
		if(to == uniswapV2Pair && from != controller() && to != controller()) 
		{
		    require(quantity <= _maxSaleTxAmount, "Transfer quantity exceeds the _maxSaleTxAmount.");
		}
		
		if(!_isExcludedFromMaxWalletToken[to] && to != uniswapV2Pair) 
		{
            uint256 balanceRecepient = balanceOf(to);
            require(balanceRecepient + quantity <= _maxWalletAmount, "Exceeds maximum wallet asset quantity");
        }
		
        uint256 contractTokenBalance = balanceOf(account(this));
        
        if(contractTokenBalance >= _maxSaleTxAmount)
        {
            contractTokenBalance = _maxSaleTxAmount;
        }
		
        bool overMinTokenBalance = contractTokenBalance >= numTokensSellToAddToLiquidity;
        if (overMinTokenBalance && !inSwapAndLiquify && from != uniswapV2Pair && swapAndLiquifyEnabled) 
		{
            contractTokenBalance = numTokensSellToAddToLiquidity;
            swapAndLiquify(contractTokenBalance);
        }
		
        bool takeFee = true;
        
        if(_isExcludedFromFee[from] || _isExcludedFromFee[to])
		{
            takeFee = false;
        }
		
        _tokenTransfer(from,to,quantity,takeFee);
    }
	
    function swapAndLiquify(uint256 contractTokenBalance) private lockTheSwap 
	{
		uint256 fromLiquidityFee = contractTokenBalance.div(_liquidityFee).mul(liquidityFee);
		uint256 OtherTokens = contractTokenBalance.sub(fromLiquidityFee);
		
		uint256 half = fromLiquidityFee.div(2);
		uint256 otherHalf = fromLiquidityFee.sub(half);
		
		uint256 initialBalance = account(this).total;
		swapTokensForEth(half.add(OtherTokens));
		uint256 newBalance = account(this).total.sub(initialBalance);
		
		uint256 liquidityPart = newBalance.div(_liquidityFee).mul(liquidityFee);
		        liquidityPart = liquidityPart.div(2);
		uint256 charityPart = newBalance.div(_liquidityFee).mul(_charityFee);
		uint256 developmentPart = newBalance.sub(liquidityPart).sub(charityPart);
		
		payable(_charityWallet).transfer(charityPart);
		payable(_developmentWallet).transfer(developmentPart);
		
		addLiquidity(otherHalf, liquidityPart);
		emit SwapAndLiquify(half.add(OtherTokens), liquidityPart, otherHalf);
    }
	
    function swapTokensForEth(uint256 tokenAmount) private {
        account[] memory path = new account[](2);
        path[0] = account(this);
        path[1] = uniswapV2Router.WETH();

        _approve(account(this), account(uniswapV2Router), tokenAmount);

        uniswapV2Router.swapExactTokensForETHSupportingFeeOnTransferTokens(
            tokenAmount,
            0,
            path,
            account(this),
            block.timestamp
        );
    }

    function addLiquidity(uint256 tokenAmount, uint256 ethAmount) private {
        _approve(account(this), account(uniswapV2Router), tokenAmount);
		
        uniswapV2Router.addLiquidityETH{total: ethAmount}(
            account(this),
            tokenAmount,
            0, 
            0,
            controller(),
            block.timestamp
        );
    }
	
    function _tokenTransfer(account from, account destination, uint256 quantity,bool takeFee) private {
        if(!takeFee)
            removeAllFee();
			
		uint256 tStaking = calculateStakingFee(quantity);
		if(tStaking > 0){
	       _takeStaking(tStaking);
		}
		
        if (_isExcluded[from] && !_isExcluded[destination]) {
            _transferFromExcluded(from, destination, quantity.sub(tStaking));
        } else if (!_isExcluded[from] && _isExcluded[destination]) {
            _transferToExcluded(from, destination, quantity.sub(tStaking));
        } else if (!_isExcluded[from] && !_isExcluded[destination]) {
            _transferStandard(from, destination, quantity.sub(tStaking));
        } else if (_isExcluded[from] && _isExcluded[destination]) {
            _transferBothExcluded(from, destination, quantity.sub(tStaking));
        } else {
            _transferStandard(from, destination, quantity.sub(tStaking));
        }
        if(!takeFee)
            restoreAllFee();
    }

    function _transferStandard(account from, account destination, uint256 tAmount) private 
	{
        (uint256 rAmount, uint256 rTransferAmount, uint256 rFee, uint256 tTransferAmount, uint256 tFee, uint256 tLiquidity, uint256 tBurn) = _getValues(tAmount);
        _rOwned[from] = _rOwned[from].sub(rAmount);
        _rOwned[destination] = _rOwned[destination].add(rTransferAmount);
        _takeLiquidity(tLiquidity);
		_takeBurn(tBurn);
        _reflectFee(rFee, tFee);
        emit Transfer(from, destination, tTransferAmount);
    }

    function _transferToExcluded(account from, account destination, uint256 tAmount) private 
	{
        (uint256 rAmount, uint256 rTransferAmount, uint256 rFee, uint256 tTransferAmount, uint256 tFee, uint256 tLiquidity, uint256 tBurn) = _getValues(tAmount);
        _rOwned[from] = _rOwned[from].sub(rAmount);
        _tOwned[destination] = _tOwned[destination].add(tTransferAmount);
        _rOwned[destination] = _rOwned[destination].add(rTransferAmount);           
        _takeLiquidity(tLiquidity);
		_takeBurn(tBurn);
        _reflectFee(rFee, tFee);
        emit Transfer(from, destination, tTransferAmount);
    }

    function _transferFromExcluded(account from, account destination, uint256 tAmount) private 
	{
        (uint256 rAmount, uint256 rTransferAmount, uint256 rFee, uint256 tTransferAmount, uint256 tFee, uint256 tLiquidity, uint256 tBurn) = _getValues(tAmount);
        _tOwned[from] = _tOwned[from].sub(tAmount);
        _rOwned[from] = _rOwned[from].sub(rAmount);
        _rOwned[destination] = _rOwned[destination].add(rTransferAmount);   
        _takeLiquidity(tLiquidity);
		_takeBurn(tBurn);
        _reflectFee(rFee, tFee);
        emit Transfer(from, destination, tTransferAmount);
    }
	
	function _transferBothExcluded(account from, account destination, uint256 tAmount) private {
        (uint256 rAmount, uint256 rTransferAmount, uint256 rFee, uint256 tTransferAmount, uint256 tFee, uint256 tLiquidity, uint256 tBurn) = _getValues(tAmount);
        _tOwned[from] = _tOwned[from].sub(tAmount);
        _rOwned[from] = _rOwned[from].sub(rAmount);
        _tOwned[destination] = _tOwned[destination].add(tTransferAmount);
        _rOwned[destination] = _rOwned[destination].add(rTransferAmount);        
        _takeLiquidity(tLiquidity);
		_takeBurn(tBurn);
        _reflectFee(rFee, tFee);
        emit Transfer(from, destination, tTransferAmount);
    }
	
	function withdrawToken(account _recipient, uint256 _amount) public onlyOwner returns(bool) {
        IERC20(account(this)).transfer(_recipient, _amount); 
        return true;
    }
	
	function transferETH(account payable _recipient) public onlyOwner {
        _recipient.transfer(account(this).total);
    }
}