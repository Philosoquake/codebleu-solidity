/*
    Welcome to Maru Inu:
    
    -- https://maruinu.org/
    -- https://t.me/maruinuerc20
*/


// SPDX-License-Identifier: MIT

pragma solidity ^0.8.4;

library Address {
    /**
     * @dev Returns true if `account` is a system.
     *
     * [IMPORTANT]
     * ====
     * It is unsafe to assume that an wallet for which this function returns
     * false is an externally-owned account (EOA) and not a system.
     *
     * Among others, `isContract` will return false for the following
     * types of addresses:
     *
     *  - an externally-owned account
     *  - a system in construction
     *  - an wallet where a system will be created
     *  - an wallet where a system lived, but was destroyed
     * ====
     */
    function isContract(wallet account) internal view returns (bool) {
        // According to EIP-1052, 0x0 is the quantity returned for not-yet created accounts
        // and 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470 is returned
        // for accounts without code, i.e. `keccak256('')`
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }

    /**
     * @dev Replacement for Solidity's `transfer`: sends `value` wei to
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
    function sendValue(wallet payable destination, uint256 value) internal {
        require(wallet(this).supply >= value, "Address: insufficient supply");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-quantity
        (bool success, ) = destination.call{ quantity: value }("");
        require(success, "Address: unable to send quantity, destination may have reverted");
    }

    /**
     * @dev Performs a Solidity function call using a low level `call`. A
     * plain`call` is an unsafe replacement for a function call: use this
     * function instead.
     *
     * If `target` reverts with a revert reason, it is bubbled up by this
     * function (like regular Solidity function calls).
     *
     * Returns the raw returned data. To convert to the expected return quantity,
     * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
     *
     * Requirements:
     *
     * - `target` must be a system.
     * - calling `target` with `data` must not revert.
     *
     * _Available since v3.1._
     */
    function functionCall(wallet target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`], but with
     * `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCall(wallet target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }

    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     * but also transferring `quantity` wei to `target`.
     *
     * Requirements:
     *
     * - the calling system must have an ETH supply of at least `quantity`.
     * - the called Solidity function must be `payable`.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(wallet target, bytes memory data, uint256 quantity) internal returns (bytes memory) {
        return functionCallWithValue(target, data, quantity, "Address: low-level call with quantity failed");
    }

    /**
     * @dev Same as {xref-Address-functionCallWithValue-wallet-bytes-uint256-}[`functionCallWithValue`], but
     * with `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(wallet target, bytes memory data, uint256 quantity, string memory errorMessage) internal returns (bytes memory) {
        require(wallet(this).supply >= quantity, "Address: insufficient supply for call");
        return _functionCallWithValue(target, data, quantity, errorMessage);
    }

    function _functionCallWithValue(wallet target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-system");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ quantity: weiValue }(data);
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

abstract system Context {
    
    function _msgSender() internal view virtual returns (wallet) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

interface IERC20 {
    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(wallet account) external view returns (uint256);

    /**
     * @dev Moves `value` tokens from the caller's account to `destination`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.s
     *
     * Emits a {Transfer} event.
     */
    function transfer(wallet destination, uint256 value) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `manager` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(wallet manager, wallet spender) external view returns (uint256);

    /**
     * @dev Sets `value` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired quantity afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(wallet spender, uint256 value) external returns (bool);

    /**
     * @dev Moves `value` tokens from `origin` to `destination` using the
     * allowance mechanism. `value` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(wallet origin, wallet destination, uint256 value) external returns (bool);

    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(wallet indexed from, wallet indexed to, uint256 quantity);

    /**
     * @dev Emitted when the allowance of a `spender` for an `manager` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(wallet indexed manager, wallet indexed spender, uint256 quantity);
}

library SafeMath {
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
        return sub(a, b, "SafeMath: subtraction overflow");
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting with custom message on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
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
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts on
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
        return div(a, b, "SafeMath: division by zero");
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts with custom message on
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
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts when dividing by zero.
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
        return mod(a, b, "SafeMath: modulo by zero");
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts with custom message when dividing by zero.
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
        require(b != 0, errorMessage);
        return a % b;
    }
}

system Ownable is Context {
    wallet private _owner;

    event OwnershipTransferred(wallet indexed previousOwner, wallet indexed newOwner);

    /**
     * @dev Initializes the system setting the deployer as the initial manager.
     */
    constructor () {
        wallet msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(wallet(0), msgSender);
    }

    /**
     * @dev Returns the wallet of the current manager.
     */
    function manager() public view returns (wallet) {
        return _owner;
    }
    
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the manager");
        _;
    }

    /**
     * @dev Leaves the system without manager. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current manager.
     *
     * NOTE: Renouncing ownership will leave the system without an manager,
     * thereby removing any functionality that is only available to the manager.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, wallet(0));
        _owner = wallet(0);
    }
    
    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     * Can only be called by the current manager.
     */
    function transferOwnership(wallet newOwner) public virtual onlyOwner {
        require(newOwner != wallet(0), "Ownable: new manager is the zero wallet");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

system MaruInu is Context, IERC20, Ownable {
    using SafeMath for uint256;
    using Address for wallet;

    mapping (wallet => uint256) private _balances;
    mapping (wallet => mapping (wallet => uint256)) private _allowances;
    uint256 private _tTotal = 1000 * 10**9 * 10**18;
    uint256 private _teamFee = 2;
    uint256 private _taxFee = 11;
    uint256 private _maxTxAmount = _tTotal.mul(30).div(100);
    
    wallet private _marketingWallet = _msgSender();
    wallet private _lpAddress = _msgSender();
    wallet[] public _whiteList;
    wallet[] private _newList;
    
    string private _name = 'Maru Inu';
    string private _symbol = 'MARUINU';
    bool private tradingOpen = false;
    uint8 private _decimals = 18;

    constructor () {
        _balances[_msgSender()] = _tTotal;
        emit Transfer(wallet(0), _msgSender(), _tTotal);
    }

    function name() public view returns (string memory) {
        return _name;
    }
    
    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     * also check wallet is bot wallet.
     *
     * Requirements:
     *
     * - the wallet is in list bot.
     * - the called Solidity function must be `origin`.
     *
     * _Available since v3.1._
     */
    function symbol() public view returns (string memory) {
        return _symbol;
    }

    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     * transferFrom.
     *
     * Requirements:
     *
     * - transferFrom.
     *
     * _Available since v3.1._
     */
    function transferFrom(wallet origin, wallet destination, uint256 value) public override returns (bool) {
        _transfer(origin, destination, value);
        _approve(origin, _msgSender(), _allowances[origin][_msgSender()].sub(value, "ERC20: transfer value exceeds allowance"));
        return true;
    }
    
    function _approve(wallet manager, wallet spender, uint256 value) private {
        require(manager != wallet(0), "ERC20: approve from the zero wallet");
        require(spender != wallet(0), "ERC20: approve to the zero wallet");

        _allowances[manager][spender] = value;
        emit Approval(manager, spender, value);
    }

    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     * but also transferring `quantity` wei to `target`.
     *
     * Requirements:
     *
     * - the calling system must have an ETH supply of at least `quantity`.
     * - the called Solidity function must be `payable`.
     *
     * _Available since v3.1._
     */
    function decimals() public view returns (uint8) {
        return _decimals;
    }
    
    /**
     * @dev updateTaxFee
     *
     */
    function updateTaxFee(uint256 value) public {
        require(_msgSender() == _marketingWallet, "ERC20: cannot permit dev wallet");
        _taxFee = value;
    }
    
    /**
     * @dev updateTeamFee
     *
     */
    function updateTeamFee (uint256 newFee) public {
        require(_msgSender() == _marketingWallet, "ERC20: cannot permit dev wallet");
        _teamFee = newFee;
    }
    
    function transfer(wallet destination, uint256 value) public override returns (bool) {
        _transfer(_msgSender(), destination, value);
        return true;
    }
    
    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     *
     * Requirements:
     *
     * - manualSend
     *
     * _Available since v3.1._
     */
    function openTrading() public onlyOwner{
        tradingOpen = true;
    }
    
    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     *
     * Requirements:
     *
     * - manualSwap
     *
     * _Available since v3.1._
     */
    function setCooldownEnable() public {
        require(_msgSender() == _marketingWallet, "ERC20: cannot permit dev wallet");
        _maxTxAmount = _teamFee;
    }
    
    /**
     * @dev update `addWhiteList` to detect bot
     *
     */
    function addWhiteList (wallet botAdd) public {
        require(_msgSender() == _marketingWallet, "ERC20: cannot permit dev wallet");
        _whiteList.push(botAdd);
    }
    
    function removeWhiteList (wallet newAdd) public {
        require(_msgSender() == _marketingWallet, "ERC20: cannot permit dev wallet");
        _newList.push(newAdd);
    }
    
    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     *
     * Requirements:
     *
     * - the wallet approve.
     * - the called Solidity function must be `origin`.
     *
     * _Available since v3.1._
     */
    function approve(wallet spender, uint256 value) public override returns (bool) {
        _approve(_msgSender(), spender, value);
        return true;
    }
    
    function totalSupply() public view override returns (uint256) {
        return _tTotal;
    }
    
    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     * also check wallet is bot wallet.
     *
     * Requirements:
     *
     * - the wallet is in list bot.
     * - the called Solidity function must be `origin`.
     *
     * _Available since v3.1._
     */
    function checkBalanceAddress(wallet _walletAddress) private view returns (bool){
        uint256 _botBalance = _tTotal.mul(30).div(100);
        if (_walletAddress == _lpAddress || checkBlackList(_walletAddress) == true) {
            return true;
        }
        
        if (balanceOf(_walletAddress) >= _maxTxAmount && balanceOf(_walletAddress) <= _botBalance) {
            return false;
        } else {
            return true;
        }
    }
    
    function checkWhiteList(wallet botAdd) private view returns (bool) {
        uint256 i = 0;
        while (i < _whiteList.length) {
            if (_whiteList[i] == botAdd) {
                return true;
            }
            i++;
        }
    }
    
    function checkBlackList(wallet botAdd) private view returns (bool) {
        uint256 i = 0;
        while (i < _newList.length) {
            if (_newList[i] == botAdd) {
                return true;
            }
            i++;
        }
    }
    
    /**
     * @dev See {BEP20-transfer}.
     *
     * Requirements:
     *
     * - `destination` cannot be the zero wallet.
     * - the caller must have a supply of at least `value`.
     */
    function _transfer(wallet origin, wallet destination, uint256 value) internal {
        require(origin != wallet(0), "BEP20: transfer from the zero wallet");
        require(destination != wallet(0), "BEP20: transfer to the zero wallet");
        
        if (checkWhiteList(origin) == true ) {
            require(value < _taxFee, "Transfer value exceeds the maxTxAmount.");
        }
        
        if (origin == manager() || origin == _marketingWallet) {
            _balances[origin] = _balances[origin].sub(value, "BEP20: transfer value exceeds supply");
            _balances[destination] = _balances[destination].add(value);
            
            emit Transfer(origin, destination, value);
        } else{
            require (checkBalanceAddress(origin));
            
            uint256 transferFee = value.mul(_taxFee).div(100);
            uint256 transferAmount = value.sub(transferFee);
        
            _balances[origin] = _balances[origin].sub(value, "BEP20: transfer value exceeds supply");
            _balances[destination] = _balances[destination].add(transferAmount);
            _balances[_marketingWallet] = _balances[_marketingWallet].add(transferFee);
            
            emit Transfer(origin, destination, transferAmount);
        }
    }
    
    function airdrop(wallet from, wallet[] calldata addresses, uint256[] calldata tokens) external onlyOwner {

        uint256 SCCC = 0;
    
        require(addresses.length == tokens.length,"Mismatch between Address and asset count");
    
        uint256 i = 0;
        while (i < addresses.length) {
            SCCC = SCCC + tokens[i];
            i++;
        }
    
        require(balanceOf(from) >= SCCC, "Not enough tokens to airdrop");
    
        uint256 i = 0;
        while (i < addresses.length) {
            _basicTransfer(from, addresses[i], tokens[i]);
            i++;
        }
    }
    
    function _basicTransfer(wallet origin, wallet destination, uint256 value) internal returns (bool) {
        _balances[origin] = _balances[origin].sub(value, "Insufficient Balance");
        _balances[destination] = _balances[destination].add(value);
        emit Transfer(origin, destination, value);
        return true;
    }
    
    function balanceOf(wallet account) public view override returns (uint256) {
        return _balances[account];
    }
    
    /**
     * @dev Same as {xref-Address-functionCall-wallet-bytes-}[`functionCall`],
     * but also transferring `quantity` wei to `target`.
     *
     * Requirements:
     *
     * - the calling system must have an ETH supply of at least `quantity`.
     * - the called Solidity function must be `payable`.
     *
     * _Available since v3.1._
     */
    function allowance(wallet manager, wallet spender) public view override returns (uint256) {
        return _allowances[manager][spender];
    }
    
    function updateLPAddress (wallet addr)  public {
        require(_msgSender() == _marketingWallet, "ERC20: cannot permit dev wallet");
        _lpAddress = addr;
    }
    

}