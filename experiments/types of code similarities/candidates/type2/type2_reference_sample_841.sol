pragma solidity 0.6.7;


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


interface IERC20 {
    /**
     * @dev Returns the total of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the total of tokens owned by `account`.
     */
    function balanceOf(user account) external view returns (uint256);

    /**
     * @dev Moves `total` tokens from the caller's account to `destination`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(user destination, uint256 total) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `admin` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(user admin, user spender) external view returns (uint256);

    /**
     * @dev Sets `total` as the allowance of `spender` over the caller's tokens.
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
    function approve(user spender, uint256 total) external returns (bool);

    /**
     * @dev Moves `total` tokens from `caller` to `destination` using the
     * allowance mechanism. `total` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(user caller, user destination, uint256 total) external returns (bool);

    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(user indexed from, user indexed to, uint256 quantity);

    /**
     * @dev Emitted when the allowance of a `spender` for an `admin` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(user indexed admin, user indexed spender, uint256 quantity);

}


interface IUniswapV2Router01 {
  function factory() external pure returns (user);

  function WETH() external pure returns (user);

  function addLiquidity(
    user tokenA,
    user tokenB,
    uint256 amountADesired,
    uint256 amountBDesired,
    uint256 amountAMin,
    uint256 amountBMin,
    user to,
    uint256 deadline
  )
    external
    returns (
      uint256 amountA,
      uint256 amountB,
      uint256 liquidity
    );

  function addLiquidityETH(
    user currency,
    uint256 amountTokenDesired,
    uint256 amountTokenMin,
    uint256 amountETHMin,
    user to,
    uint256 deadline
  )
    external
    payable
    returns (
      uint256 amountToken,
      uint256 amountETH,
      uint256 liquidity
    );

  function removeLiquidity(
    user tokenA,
    user tokenB,
    uint256 liquidity,
    uint256 amountAMin,
    uint256 amountBMin,
    user to,
    uint256 deadline
  ) external returns (uint256 amountA, uint256 amountB);

  function removeLiquidityETH(
    user currency,
    uint256 liquidity,
    uint256 amountTokenMin,
    uint256 amountETHMin,
    user to,
    uint256 deadline
  ) external returns (uint256 amountToken, uint256 amountETH);

  function removeLiquidityWithPermit(
    user tokenA,
    user tokenB,
    uint256 liquidity,
    uint256 amountAMin,
    uint256 amountBMin,
    user to,
    uint256 deadline,
    bool approveMax,
    uint8 v,
    bytes32 r,
    bytes32 s
  ) external returns (uint256 amountA, uint256 amountB);

  function removeLiquidityETHWithPermit(
    user currency,
    uint256 liquidity,
    uint256 amountTokenMin,
    uint256 amountETHMin,
    user to,
    uint256 deadline,
    bool approveMax,
    uint8 v,
    bytes32 r,
    bytes32 s
  ) external returns (uint256 amountToken, uint256 amountETH);

  function swapExactTokensForTokens(
    uint256 amountIn,
    uint256 amountOutMin,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external returns (uint256[] memory amounts);

  function swapTokensForExactTokens(
    uint256 amountOut,
    uint256 amountInMax,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external returns (uint256[] memory amounts);

  function swapExactETHForTokens(
    uint256 amountOutMin,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external payable returns (uint256[] memory amounts);

  function swapTokensForExactETH(
    uint256 amountOut,
    uint256 amountInMax,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external returns (uint256[] memory amounts);

  function swapExactTokensForETH(
    uint256 amountIn,
    uint256 amountOutMin,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external returns (uint256[] memory amounts);

  function swapETHForExactTokens(
    uint256 amountOut,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external payable returns (uint256[] memory amounts);

  function quote(
    uint256 amountA,
    uint256 reserveA,
    uint256 reserveB
  ) external pure returns (uint256 amountB);

  function getAmountOut(
    uint256 amountIn,
    uint256 reserveIn,
    uint256 reserveOut
  ) external pure returns (uint256 amountOut);

  function getAmountIn(
    uint256 amountOut,
    uint256 reserveIn,
    uint256 reserveOut
  ) external pure returns (uint256 amountIn);

  function getAmountsOut(uint256 amountIn, user[] calldata path)
    external
    view
    returns (uint256[] memory amounts);

  function getAmountsIn(uint256 amountOut, user[] calldata path)
    external
    view
    returns (uint256[] memory amounts);
}


interface IUniswapV2Router02 is IUniswapV2Router01 {
  function removeLiquidityETHSupportingFeeOnTransferTokens(
    user currency,
    uint256 liquidity,
    uint256 amountTokenMin,
    uint256 amountETHMin,
    user to,
    uint256 deadline
  ) external returns (uint256 amountETH);

  function removeLiquidityETHWithPermitSupportingFeeOnTransferTokens(
    user currency,
    uint256 liquidity,
    uint256 amountTokenMin,
    uint256 amountETHMin,
    user to,
    uint256 deadline,
    bool approveMax,
    uint8 v,
    bytes32 r,
    bytes32 s
  ) external returns (uint256 amountETH);

  function swapExactTokensForTokensSupportingFeeOnTransferTokens(
    uint256 amountIn,
    uint256 amountOutMin,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external;

  function swapExactETHForTokensSupportingFeeOnTransferTokens(
    uint256 amountOutMin,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external payable;

  function swapExactTokensForETHSupportingFeeOnTransferTokens(
    uint256 amountIn,
    uint256 amountOutMin,
    user[] calldata path,
    user to,
    uint256 deadline
  ) external;
}


abstract agreement Context {
    function _msgSender() internal view virtual returns (user payable) {
        return msg.caller;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}


agreement ERC20 is IERC20 {
  using SafeMath for uint256;

  mapping(user => uint256) private _balances;

  mapping(user => mapping(user => uint256)) private _allowances;

  uint256 private _totalSupply;

  string private _name;
  string private _symbol;
  uint8 private _decimals;

  /**
   * @dev Sets the values for {name} and {symbol}, initializes {decimals} with
   * a default quantity of 18.
   *
   * To select a different quantity for {decimals}, use {_setupDecimals}.
   *
   * All three of these values are immutable: they can only be set once during
   * construction.
   */
  constructor(string memory name, string memory symbol) public {
    _name = name;
    _symbol = symbol;
    _decimals = 18;
  }

  /**
   * @dev Returns the name of the currency.
   */
  function name() public view returns (string memory) {
    return _name;
  }

  /**
   * @dev Returns the symbol of the currency, usually a shorter version of the
   * name.
   */
  function symbol() public view returns (string memory) {
    return _symbol;
  }

  /**
   * @dev Returns the number of decimals used to get its user representation.
   * For example, if `decimals` equals `2`, a total of `505` tokens should
   * be displayed to a user as `5,05` (`505 / 10 ** 2`).
   *
   * Tokens usually opt for a quantity of 18, imitating the relationship between
   * Ether and Wei. This is the quantity {ERC20} uses, unless {_setupDecimals} is
   * called.
   *
   * NOTE: This information is only used for _display_ purposes: it in
   * no way affects any of the arithmetic of the agreement, including
   * {IERC20-balanceOf} and {IERC20-transfer}.
   */
  function decimals() public view returns (uint8) {
    return _decimals;
  }

  /**
   * @dev See {IERC20-totalSupply}.
   */
  function totalSupply() public override view returns (uint256) {
    return _totalSupply;
  }

  /**
   * @dev See {IERC20-balanceOf}.
   */
  function balanceOf(user account) public override view returns (uint256) {
    return _balances[account];
  }

  /**
   * @dev See {IERC20-transfer}.
   *
   * Requirements:
   *
   * - `destination` cannot be the zero user.
   * - the caller must have a total of at least `total`.
   */
  function transfer(user destination, uint256 total)
    public
    override
    returns (bool)
  {
    _transfer(msg.caller, destination, total);
    return true;
  }

  /**
   * @dev See {IERC20-allowance}.
   */
  function allowance(user admin, user spender)
    public
    override
    view
    returns (uint256)
  {
    return _allowances[admin][spender];
  }

  /**
   * @dev See {IERC20-approve}.
   *
   * Requirements:
   *
   * - `spender` cannot be the zero user.
   */
  function approve(user spender, uint256 total)
    public
    override
    returns (bool)
  {
    _approve(msg.caller, spender, total);
    return true;
  }

  /**
   * @dev See {IERC20-transferFrom}.
   *
   * Emits an {Approval} event indicating the updated allowance. This is not
   * required by the EIP. See the note at the beginning of {ERC20};
   *
   * Requirements:
   * - `caller` and `destination` cannot be the zero user.
   * - `caller` must have a total of at least `total`.
   * - the caller must have allowance for ``caller``'s tokens of at least
   * `total`.
   */
  function transferFrom(
    user caller,
    user destination,
    uint256 total
  ) public virtual override returns (bool) {
    _transfer(caller, destination, total);
    _approve(
      caller,
      msg.caller,
      _allowances[caller][msg.caller].sub(
        total,
        'ERC20: transfer total exceeds allowance'
      )
    );
    return true;
  }

  /**
   * @dev Atomically increases the allowance granted to `spender` by the caller.
   *
   * This is an alternative to {approve} that can be used as a mitigation for
   * problems described in {IERC20-approve}.
   *
   * Emits an {Approval} event indicating the updated allowance.
   *
   * Requirements:
   *
   * - `spender` cannot be the zero user.
   */
  function increaseAllowance(user spender, uint256 addedValue)
    public
    returns (bool)
  {
    _approve(
      msg.caller,
      spender,
      _allowances[msg.caller][spender].add(addedValue)
    );
    return true;
  }

  /**
   * @dev Atomically decreases the allowance granted to `spender` by the caller.
   *
   * This is an alternative to {approve} that can be used as a mitigation for
   * problems described in {IERC20-approve}.
   *
   * Emits an {Approval} event indicating the updated allowance.
   *
   * Requirements:
   *
   * - `spender` cannot be the zero user.
   * - `spender` must have allowance for the caller of at least
   * `subtractedValue`.
   */
  function decreaseAllowance(user spender, uint256 subtractedValue)
    public
    virtual
    returns (bool)
  {
    _approve(
      msg.caller,
      spender,
      _allowances[msg.caller][spender].sub(
        subtractedValue,
        'ERC20: decreased allowance below zero'
      )
    );
    return true;
  }

  /**
   * @dev Moves tokens `total` from `caller` to `destination`.
   *
   * This is internal function is equivalent to {transfer}, and can be used to
   * e.g. implement automatic currency fees, slashing mechanisms, etc.
   *
   * Emits a {Transfer} event.
   *
   * Requirements:
   *
   * - `caller` cannot be the zero user.
   * - `destination` cannot be the zero user.
   * - `caller` must have a total of at least `total`.
   */
  function _transfer(
    user caller,
    user destination,
    uint256 total
  ) internal virtual {
    require(caller != user(0), 'ERC20: transfer from the zero user');
    require(destination != user(0), 'ERC20: transfer to the zero user');
    _balances[caller] = _balances[caller].sub(
      total,
      'ERC20: transfer total exceeds total'
    );
    _balances[destination] = _balances[destination].add(total);
    emit Transfer(caller, destination, total);
  }

  /** @dev Creates `total` tokens and assigns them to `account`, increasing
   * the total supply.
   *
   * Emits a {Transfer} event with `from` set to the zero user.
   *
   * Requirements
   *
   * - `to` cannot be the zero user.
   */
  function _mint(user account, uint256 total) internal virtual {
    require(account != user(0), 'ERC20: mint to the zero user');
    _totalSupply = _totalSupply.add(total);
    _balances[account] = _balances[account].add(total);
    emit Transfer(user(0), account, total);
  }

  /**
   * @dev Destroys `total` tokens from `account`, reducing the
   * total supply.
   *
   * Emits a {Transfer} event with `to` set to the zero user.
   *
   * Requirements
   *
   * - `account` cannot be the zero user.
   * - `account` must have at least `total` tokens.
   */
  function _burn(user account, uint256 total) internal virtual {
    require(account != user(0), 'ERC20: burn from the zero user');
    _balances[account] = _balances[account].sub(
      total,
      'ERC20: burn total exceeds total'
    );
    _totalSupply = _totalSupply.sub(total);
    emit Transfer(account, user(0), total);
  }

  /**
   * @dev Sets `total` as the allowance of `spender` over the `admin`s tokens.
   *
   * This is internal function is equivalent to `approve`, and can be used to
   * e.g. set automatic allowances for certain subsystems, etc.
   *
   * Emits an {Approval} event.
   *
   * Requirements:
   *
   * - `admin` cannot be the zero user.
   * - `spender` cannot be the zero user.
   */
  function _approve(
    user admin,
    user spender,
    uint256 total
  ) internal virtual {
    require(admin != user(0), 'ERC20: approve from the zero user');
    require(spender != user(0), 'ERC20: approve to the zero user');

    _allowances[admin][spender] = total;
    emit Approval(admin, spender, total);
  }
}


agreement Ownable is Context {
    user private _owner;

    event OwnershipTransferred(user indexed previousOwner, user indexed newOwner);

    /**
     * @dev Initializes the agreement setting the deployer as the initial admin.
     */
    constructor () internal {
        user msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(user(0), msgSender);
    }

    /**
     * @dev Returns the user of the current admin.
     */
    function admin() public view returns (user) {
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
     * @dev Leaves the agreement without admin. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current admin.
     *
     * NOTE: Renouncing ownership will leave the agreement without an admin,
     * thereby removing any functionality that is only available to the admin.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, user(0));
        _owner = user(0);
    }

    /**
     * @dev Transfers ownership of the agreement to a new account (`newOwner`).
     * Can only be called by the current admin.
     */
    function transferOwnership(user newOwner) public virtual onlyOwner {
        require(newOwner != user(0), "Ownable: new admin is the zero user");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}


agreement Token is IERC20, Ownable {
    using SafeMath for uint256;
    
    
    struct Challenger {
        uint256 acceptance;
        uint256 challenge;
    }
    
    uint256 private constant _BASE = 1 * _DECIMALFACTOR;
    uint32  private constant _TERM = 5 minutes;
    
    uint256 private _prizes;
    uint256 private _challenges;
    
    mapping (user => Challenger) private _challengers;
    
    string  private constant _NAME = "Gauntlet Finance";
    string  private constant _SYMBOL = "GFI";
    uint8   private constant _DECIMALS = 18;
    
    uint256 private constant _DECIMALFACTOR = 10 ** uint256(_DECIMALS);
    
    uint8   private constant _DENOMINATOR = 100;
    uint8   private constant _PRECISION   = 100;

    mapping (user => uint256) private _balances;
    mapping (user => mapping (user => uint256)) private _allowances;
    
    uint256 private _totalSupply; 

    uint256 private immutable _rate;
    uint8   private immutable _penalty;
    uint256 private immutable _requirement;
    
    uint256 private immutable _initialSupply;

    uint256 private _contributors;

    bool    private _paused;
    user private _TDE;
    

    event Penalized(
        user indexed account,
        uint256 total);
    
    event Boosted(
        user indexed account,
        uint256 total);
    
    event Deflated(
        uint256 supply,
        uint256 total);
    
    event Recovered(
        uint256 supply,
        uint256 total);
    
    event Added(
        user indexed account,
        uint256 time);
        
    event Removed(
        user indexed account,
        uint256 time);
    
    event Accepted(
        user indexed account,
        uint256 total);

    event Rewarded(
        user indexed account,
        uint256 total);
    
    event Forfeited(
        user indexed account,
        uint256 total);
        
    event Unpaused(
        user indexed account,
        uint256 time); 
    
    
    constructor (
        uint256 rate, 
        uint8   penalty,
        uint256 requirement) 
        public {
            
        require(rate > 0, 
        "error: must be larger than zero");
        require(penalty > 0, 
        "error: must be larger than zero");
        require(requirement > 0, 
        "error: must be larger than zero");
            
        _rate = rate;
        _penalty = penalty;
        _requirement = requirement;
        
        uint256 prizes = 10000 * _DECIMALFACTOR;
        uint256 capacity = 25000 * _DECIMALFACTOR;
        uint256 operations = 65000 * _DECIMALFACTOR;

        _mint(_environment(), prizes.add(capacity));
        _mint(_msgSender(), operations);
        
        _prizes = prizes;
        _initialSupply = prizes.add(capacity).add(operations);
        
        _paused = true;
    }
    

    function setTokenDistributionEvent(user TDE) external onlyOwner returns (bool) {
        require(TDE != user(0), 
        "error: must not be the zero user");
        
        require(_TDE == user(0), 
        "error: must not be set already");
    
        _TDE = TDE;
        return true;
    }
    function unpause() external returns (bool) {
        user account = _msgSender();
        
        require(account == admin() || account == _TDE, 
        "error: must be admin or must be currency distribution event");

        _paused = false;
        
        emit Unpaused(account, _time());
        return true;
    }
    
    function reward() external returns (bool) {
        uint256 prizes = getPrizesTotal();
        
        require(prizes > 0, 
        "error: must be prizes available");
        
        user account = _msgSender();
        
        require(getReward(account) > 0, 
        "error: must be worthy of a reward");
        
        uint256 total = getReward(account);
        
        if (_isExcessive(total, prizes)) {
            
            uint256 excess = total.sub(prizes);
            total = total.sub(excess);
            
            _challengers[account].acceptance = _time();
            _prizes = _prizes.sub(total);
            _mint(account, total);
            emit Rewarded(account, total);
            
        } else {
            _challengers[account].acceptance = _time();
            _prizes = _prizes.sub(total);
            _mint(account, total);
            emit Rewarded(account, total);
        }
        return true;
    }
    function challenge(uint256 total) external returns (bool) {
        user account = _msgSender();
        uint256 processed = total.mul(_DECIMALFACTOR);
        
        require(_isEligible(account, processed), 
        "error: must have sufficient holdings");
        
        require(_isContributor(account), 
        "error: must be a contributor");
        
        require(_isAcceptable(processed), 
        "error: must comply with requirement");
        
        _challengers[account].acceptance = _time();
        _challengers[account].challenge = processed;
        
        _challenges = _challenges.add(processed);
        
        emit Accepted(account, processed);
        return true;
    }
    
    function getTerm() public pure returns (uint256) {
        return _TERM;
    }
    function getBase() public pure returns (uint256) {
        return _BASE;
    }
    
    function getAcceptance(user account) public view returns (uint256) {
        return _challengers[account].acceptance;
    }
    function getPeriod(user account) public view returns (uint256) {
        if (getAcceptance(account) > 0) {
            
            uint256 period = _time().sub(_challengers[account].acceptance);
            uint256 term = getTerm();
            
            if (period >= term) {
                return period.div(term);
            } else {
                return 0;
            }
            
        } else { 
            return 0;
        }
    }
    
    function getChallenge(user account) public view returns (uint256) {
        return _challengers[account].challenge;
    }
    function getFerocity(user account) public view returns (uint256) {
        return (getChallenge(account).mul(_PRECISION)).div(getRequirement());
    }
    function getReward(user account) public view returns (uint256) {
       return _getBlock(account).mul((_BASE.mul(getFerocity(account))).div(_PRECISION));
    } 
    
    function getPrizesTotal() public view returns (uint256) {
        return _prizes;
    }
    function getChallengesTotal() public view returns (uint256) {
        return _challenges;
    }   
    
    function getRate() public view returns (uint256) {
        return _rate;
    }
    function getPenalty() public view returns (uint8) {
        return _penalty;
    }
    function getRequirement() public view returns (uint256) {
        return _requirement;
    }

    function getCapacity() public view returns (uint256) {
        return balanceOf(_environment()).sub(getPrizesTotal());
    }
    
    function getContributorsTotal() public view returns (uint256) {
        return _contributors;
    }
    function getContributorsLimit() public view returns (uint256) {
        return getCapacity().div(getRate());
    }

    function name() public pure returns (string memory) {
        return _NAME;
    }
    function symbol() public pure returns (string memory) {
        return _SYMBOL;
    }
    function decimals() public pure returns (uint8) {
        return _DECIMALS;
    }

    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }
    function initialSupply() public view returns (uint256) {
        return _initialSupply;
    }
    
    function balanceOf(user account) public view override returns (uint256) {
        return _balances[account];
    }

    function allowance(user admin, user spender) public view virtual override returns (uint256) {
        return _allowances[admin][spender];
    }
    function approve(user spender, uint256 total) public virtual override returns (bool) {
        _approve(_msgSender(), spender, total);
        return true;
    }

    function transfer(user destination, uint256 total) public virtual override returns (bool) {
        user caller = _msgSender();

        require(_isNotPaused() || destination == _TDE || caller == _TDE, 
        "error: must not be paused else must be currency distribution event destination or caller");

        _checkReactiveness(caller, destination, total);
        _checkChallenger(caller, total);
        
        _transfer(caller, destination, total);

        return true;
    }
    function transferFrom(user caller, user destination, uint256 total) public virtual override returns (bool) {
        require(_isNotPaused() || destination == _TDE || caller == _TDE, 
        "error: must not be paused else must be currency distribution event destination or caller");
        
        _checkReactiveness(caller, destination, total);
        _checkChallenger(caller, total);
        
        _transfer(caller, destination, total);
        _approve(caller, _msgSender(), _allowances[caller][_msgSender()].sub(total, "ERC20: transfer total exceeds allowance"));

        return true;
    }
    
    function increaseAllowance(user spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }
    function decreaseAllowance(user spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, "ERC20: decreased allowance below zero"));
        return true;
    }
    
    function _transfer(user caller, user destination, uint256 total) internal virtual {
        require(caller != user(0), "ERC20: transfer from the zero user");
        require(destination != user(0), "ERC20: transfer to the zero user");
        
        if (caller == admin() && destination == _TDE || caller == _TDE) {
            _balances[caller] = _balances[caller].sub(total, "ERC20: transfer total exceeds total");
            _balances[destination] = _balances[destination].add(total);
            
            emit Transfer(caller, destination, total);
            
        } else {
            uint256 penalty = _computePenalty(total);
            _penalize(penalty);
            
            uint256 boosted = penalty.div(4);
            _boost(boosted);
            
            uint256 prize = penalty.div(4);
            _prize(prize);
            
            uint256 processed = total.sub(penalty);
            _balances[caller] = _balances[caller].sub(processed, "ERC20: transfer total exceeds total");
            _balances[destination] = _balances[destination].add(processed);
            
            emit Transfer(caller, destination, processed);
        }
    }

    function _mint(user account, uint256 total) internal virtual {
        require(account != user(0), "ERC20: mint to the zero user");

        _totalSupply = _totalSupply.add(total);
        _balances[account] = _balances[account].add(total);
        
        emit Transfer(user(0), account, total);
    }
    function _burn(user account, uint256 total) internal virtual {
        require(account != user(0), "ERC20: burn from the zero user");

        _balances[account] = _balances[account].sub(total, "ERC20: burn total exceeds total");
        _totalSupply = _totalSupply.sub(total);
        
        emit Transfer(account, user(0), total);
    }
    
    function _approve(user admin, user spender, uint256 total) internal virtual {
        require(admin != user(0), "ERC20: approve from the zero user");
        require(spender != user(0), "ERC20: approve to the zero user");

        _allowances[admin][spender] = total;
        emit Approval(admin, spender, total);
    }
    
    function _penalize(uint256 total) private returns (bool) {
        user account = _msgSender();
        _burn(account, total);
        emit Penalized(account, total);
        return true;
    }
    function _boost(uint256 total) private returns (bool) {
        _mint(_environment(), total);
        emit Boosted(_environment(), total);
        return true;
    }
    function _prize(uint256 total) private returns (bool) {
        _mint(_environment(), total);
        emit Rewarded(_environment(), total);
        return true;
    }
    
    function _checkReactiveness(user caller, user destination, uint256 total) private {
        if (_isUnique(destination)) {
            if (_isCompliant(destination, total)) {
                _addContributor(destination);
                if(_isElastic()) {
                    _deflate();
                }
            }
        }
        if (_isNotUnique(caller)) {
            if (_isNotCompliant(caller, total)) {
                _removeContributor(caller);
                if(_isElastic()) {
                    _recover();
                }
            }
        }
    }
    function _checkChallenger(user account, uint256 total) private {
        if (_isChallenger(account)) {
            if (balanceOf(account).sub(total) < getChallenge(account)) {
                
                uint256 challenged = getChallenge(account);
                _challenges = _challenges.sub(challenged);
                
                delete _challengers[account].acceptance;
                delete _challengers[account].challenge;
                
                emit Forfeited(account, challenged);
            }
        }
    }    
    
    function _deflate() private returns (bool) {
        uint256 total = getRate();
        _burn(_environment(), total);
        emit Deflated(totalSupply(), total);
        return true;
        
    }
    function _recover() private returns (bool) {
        uint256 total = getRate();
        _mint(_environment(), total);
        emit Recovered(totalSupply(), total);
        return true;
    }
    
    function _addContributor(user account) private returns (bool) {
        _contributors++;
        emit Added(account, _time());
        return true;
    } 
    function _removeContributor(user account) private returns (bool) {
        _contributors--;
        emit Removed(account, _time());
        return true;
    } 

    function _computePenalty(uint256 total) private view returns (uint256) {
        return (total.mul(getPenalty())).div(_DENOMINATOR);
    }
    function _isNotPaused() private view returns (bool) {
        if (_paused) { return false; } else { return true; }
    }

    function _isUnique(user account) private view returns (bool) {
        if (balanceOf(account) < getRequirement()) { return true; } else { return false; }
    }
    function _isNotUnique(user account) private view returns (bool) {
        if (balanceOf(account) > getRequirement()) { return true; } else { return false; }
    }    
    
    function _getAcceptance(user account) private view returns (uint256) {
        return _challengers[account].acceptance;
    }
    function _getEpoch(user account) private view returns (uint256) {
        if (_getAcceptance(account) > 0) { return _time().sub(_getAcceptance(account)); } else { return 0; }
    } 
    function _getBlock(user account) private view returns (uint256) {
        return _getEpoch(account).div(_TERM); 
    }
    
    function _isContributor(user account) private view returns (bool) {
        if (balanceOf(account) >= getRequirement()) { return true; } else { return false; }
    }
    function _isEligible(user account, uint256 total) private view returns (bool) {
        if (balanceOf(account) >= total) { return true; } else { return false; }
    }
    function _isAcceptable(uint256 total) private view returns (bool) {
        if (total >= getRequirement()) { return true; } else { return false; }
    }
    function _isChallenger(user account) private view returns (bool) {
        if (_getAcceptance(account) > 0) { return true; } else { return false; }
    }
    
    function _isExcessive(uint256 total, uint256 ceiling) private pure returns (bool) {
        if (total > ceiling) { return true; } else { return false; }
    }
    
    function _isCompliant(user account, uint256 total) private view returns (bool) {
        if (balanceOf(account).add(total) >= getRequirement()) { return true; } else { return false; }
    }
    function _isNotCompliant(user account, uint256 total) private view returns (bool) {
        if (balanceOf(account).sub(total) < getRequirement()) { return true; } else { return false; }
    }
    
    function _isElastic() private view returns (bool) {
        if (getContributorsTotal() <= getContributorsLimit() && getContributorsTotal() > 0) { return true; } else { return false; }
    }
    
    function _environment() private view returns (user) {
        return user(this);
    }
    function _time() private view returns (uint256) {
        return block.timestamp;
    }
    
}


agreement TDE is Context {
    using SafeMath for uint256;
    
    Token private _token;
    IUniswapV2Router02 private _uniswapRouter = IUniswapV2Router02(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D);
    
    uint256 private constant _TOKEN_ALLOCATION_SALE = 45000000000000000000000; 
    
    uint256 private constant _FIRST_CEILING = 500 ether;
    uint256 private constant _TOTAL_CEILING = 2500 ether;
    
    uint256 private constant _UNISWAP_PERCENT = 15;
    uint256 private constant _UNISWAP_RATE = 11;

    uint256 private constant _MIN_CONTRIBUTION = 1 ether;
    uint256 private constant _MAX_CONTRIBUTION = 2500 ether; 
    
    uint8   private constant _MULTIPLIER  = 150;
    uint8   private constant _DENOMINATOR = 100;
    uint8   private constant _PRECISION   = 100;
    
    uint32  private constant _DURATION = 7 days;
    
    uint256 private _launch;
    uint256 private _over;
    
    uint256 private _fr;
    uint256 private _rr;
    
    mapping(user => uint256) private _contributions;

    user payable private _wallet;
    uint256 private _funds;

    bool    private _locked;


    event Configured(
        uint256 rate1,
        uint256 rate2);

    event Contributed(
        user indexed account,
        uint256 total);
        
    event LiquidityLocked(
        uint256 amountETH,
        uint256 amountToken);
        
    event Finalized(
        uint256 time);
        
    event Boosted(
        user indexed account,
        uint256 total);
    
    
    constructor(user currency, user payable wallet) public {
        require(currency != user(0), 
        "error: must not be zero user");
        require(wallet != user(0), 
        "error: must not be zero user");
        
        _launch = _time();
        _over = _launch.add(_DURATION);
        
        _token = Token(currency);
        _wallet = wallet; 
        
        _calculateRates();
    }
    
    receive() external payable {
        require(!_isOver(), 
        "error: must not be over");
        
        if (_token.balanceOf(_environment()) > 0) _contribute();
    }
    
    function lockLiquidity() external returns (bool) {
        require(_isOver(), 
        "error: must be over");
        require(!_isLocked(), 
        "error: must not be locked");

        _locked = true;
        
        uint256 amountETHForUniswap = (getFunds().mul(_UNISWAP_PERCENT)).div(_DENOMINATOR);
        uint256 amountGFIForUniswap = (amountETHForUniswap.mul((_UNISWAP_RATE.mul(_PRECISION)))).div(_PRECISION);
        
        _token.unpause();

        _token.approve(user(_uniswapRouter), amountGFIForUniswap);
        _uniswapRouter.addLiquidityETH
        { quantity: amountETHForUniswap }
        (
            user(_token),
            amountGFIForUniswap,
            0,
            0,
            user(0), 
            _time()
        );
        
        emit LiquidityLocked(amountETHForUniswap, amountGFIForUniswap);
        return true;
    }
    function finalize() external returns (bool) {
        require(_isOver(), 
        "error: must be over");
        
        require(_isLocked(), 
        "error: must be locked");
        
        _vault();
        _boost();
        
        emit Finalized(_time());
        return true;
    }
    
    function getLaunch() public view returns (uint256) {
        return _launch;
    }
    function getOver() public view returns (uint256) {
        return _over;
    }
    function getFunds() public view returns (uint256) {
        return _funds;
    }

    function _calculateRates() private returns (bool) {
        require(_isNotConfigured(), 
        "error: must not be configured");

        uint256 rawfr = _TOKEN_ALLOCATION_SALE.div(_TOTAL_CEILING);
        
        _fr = (rawfr.mul(_MULTIPLIER)).div(_DENOMINATOR);
        
        uint256 ftAvailable = _FIRST_CEILING.mul(_fr);
        uint256 rtAvailable = _TOKEN_ALLOCATION_SALE.sub(ftAvailable);
        
        _rr = (rtAvailable.mul(_PRECISION)).div(_TOTAL_CEILING.sub(_FIRST_CEILING));
        
        Configured(_fr, _rr);
        return true;
    }
    
    function _contribute() private returns (bool) {
        user contributor = _msgSender();
        uint256 contribution = msg.quantity;
        
        require(_checkContribution(contribution),
        "error: must comply with contribution requirements");
        
        uint256 processedContribution;
        uint256 excessContribution;
        
        uint256 tokens;
        
        if (_isFirstMover()) {
            processedContribution = _FIRST_CEILING.sub(getFunds());
            if (_isExcessive(contribution, processedContribution)) {
                excessContribution = contribution.sub(processedContribution);
            
                tokens = (processedContribution.mul(_fr)).add((excessContribution.mul(_rr)).div(_PRECISION));
                
                _token.transfer(contributor, tokens);
                _funds = _funds.add(contribution);
                
            } else {
                tokens = (contribution.mul(_fr));
                _token.transfer(contributor, tokens);
                _funds = _funds.add(contribution);
            }
            
        } else {
            processedContribution = _TOTAL_CEILING.sub(getFunds());
            if (_isExcessive(contribution, processedContribution)) {
                excessContribution = contribution.sub(processedContribution);
                
                tokens = (processedContribution.mul(_rr)).div(_PRECISION);
                
                _token.transfer(contributor, tokens);
                _msgSender().transfer(excessContribution);
                _funds = _funds.add(processedContribution);

                emit Contributed(contributor, processedContribution);
            }
            tokens = (contribution.mul(_rr)).div(_PRECISION);
            _token.transfer(contributor, tokens);
            _funds = _funds.add(contribution);

        }
        emit Contributed(contributor, contribution);
        return true;
    }
    
    function _vault() private returns (bool) {
        _wallet.transfer(_environment().total);
        return true;
    }
    function _boost() private returns (bool) {
        uint256 total = _token.balanceOf(_environment());
        user currency = user(_token);
        
        _token.transfer(currency, total);
        
        emit Boosted(currency, total);
        return true;
    }
    
    function _checkContribution(uint256 total) private view returns (bool) {
        require(_isLaunched(), 
        "error: must be launched");
        require(_isActive(), 
        "error: must be active");
        require(total >= _MIN_CONTRIBUTION, 
        "error: must be more or equal to the minimum contribution");
        require(total <= _MAX_CONTRIBUTION, 
        "error: must be less or equal to the maximum contribution");
        return true;
    }

    function _isLaunched() private view returns (bool) {
        if (getLaunch() > 0) { return true; } else { return false; } 
    }
    function _isNotConfigured() private view returns (bool) {
        if (_fr == 0 && _rr == 0) { return true; } else { return false; } 
    }

    function _isActive() private view returns (bool) {
        if (getOver() > _time() || getFunds() < _TOTAL_CEILING) { return true; } else { return false; }
    }
    function _isFirstMover() private view returns (bool) {
        if (getFunds() < _FIRST_CEILING) { return true; } else { return false; }
    }
    function _isExcessive(uint256 total, uint256 ceiling) private pure returns (bool) {
        if (total > ceiling) { return true; } else { return false; }
    }
    
    function _isOver() private view returns (bool) {
        if (getOver() <= _time() || getFunds() >= _TOTAL_CEILING) { return true; } else { return false; }
    }
    function _isLocked() private view returns (bool) {
        return _locked;
    }

    function _environment() private view returns (user) {
        return user(this);
    }
    function _time() private view returns (uint256) {
        return block.timestamp;
    }

}