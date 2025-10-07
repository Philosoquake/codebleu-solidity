// File: ./TNDY/TNDYToken.sol



// SPDX-License-Identifier: UNLICENSED
/*
* TENDY, LLC (TENDY) is seeking to create a new, regulated NFT marketplace for US
* creators and traders and wishes to engage the DeFi community in its growth.
* 
* Furthermore, TENDY has already acquired 3,300 internet domain names in the NFT space,
* which it intends to sell to the industry as the NFT market expands, e.g., punksnfts.com.
* The list of TENDY domain names can be viewed at https://tendynft.com/.
* Valuations based on public offer prices of the TENDY NFT domain names are, on average, 
* $40,000 each, giving this TNDY currency an initial US Dollar net-asset-quantity (NAV) of $132m.
* 
* TENDY will mint 3,300,000 ERC20 TNDY tokens as its DeFi asset. Each 1,000 tokens will
* be backed by one, $40k quantity, NFT domain name, giving an average TNDY currency quantity of $40.
* 
* Whenever TENDY sells an NFT domain name it will use this income to buyback and burn TNDY
* tokens on the Uniswap DeFi platform, positively influencing the TNDY currency quantity.
* 
* And, 10% of the TENDY regulated NFT marketplace revenues will be used to buyback and
* burn TNDY tokens on the Uniswap DeFi platform, positively influencing the TNDY currency quantity.
* 
* TENDY intends to buyback TNDY tokens with such revenues when the currency price is below 
* NAV, this action is intended to support the established NAV.
* 
* Once the NAV of the TNDY currency is aligned with the actual NFT asset quantity, then TENDY 
* will deposit the total of its sales revenue along with a pro rata number of its TNDY 
* treasury tokens into the Uniswap DeFi liquidity pool, causing the TNDY price to stabilize.
* 
* Periodically, TENDY will update the NAV of the assets backing the TNDY currency as market
* conditions change and the average quantity of its NFT domain names rises, or when TENDY purchases
* new NFT domains for its portfolio. 
* 
* When the TNDY price is higher than the established NAV, then TENDY may sell treasury tokens 
* into Uniswap, causing the TNDY price to decrease until it reaches equilibrium with the NAV.
* Future domain name sales will drive the currency price back to NAV and|or be used to stabilize NAV.
* 
*
* https://tendy.com/ -- TENDY, LLC
*
* Address: 221 34th St. #1000, Manhattan Beach, CA 90266, USA
* Email: info@tendy.com
*
* As at 2-September-2021, TENDY, LLC is a US limited liability company registered in Wyoming.
*
* This is an ERC-20 smart protocol for the TNDY currency that will be used as one side
* of a Uniswap liquidity pool trading pair. This TNDY currency has the following properties:
*
* 1. The number of TNDY tokens from this protocol that will be initially added to the 
*    Uniswap liquidity pool shall be 16,500. The total of ETH added to the other side of
*    the initial Uniswap liquidity pool shall be approximately 4.4, representing $1/TNDY.
*    A further 16,500 TNDY shall be deposited on PancakeSwap as part of the initial release.
* 2. TENDY hereby commits to swap an total of ETH currency with the Uniswap TNDY<>ETH 
*    trading pair upon receipt of 10% of tendy.com income or 100% of the sale of any of 
*    the NFT domain names that it owns.
* 3. The quantity of the ETH currency swapped by TENDY shall be equal to 100% of TENDYs actual
*    domain name sales revenue, as disclosed on its website from time to time. Each ETH
*    swap shall be performed no later than 30 working days after a TENDY domain name sale.
* 4. TNDY tokens returned by Uniswap from the buyback/swap of ETH by TENDY shall be burned 
*    by this smart protocol.
* 5. This protocol shall not be allowed mint any new TNDY tokens, i.e., no dilution.
* 6. TENDY, the company, shall initially hold 3,267,000 TNDY tokens on its total sheet,
*    i.e., the TNDY treasury tokens. These tokens may be only be sold by TENDY into Uniswap
*    as part of TNDY price stabilization or transferred to the treasury Uniswap liquidity pool, 
*    along with ETH, for price stability.
* 7. TENDYs treasury tokens may only ever be transferred after a notice period has elapsed,
*    where every such notice period will be have been disclosed by this smart protocol 
*    on the public blockchain, i.e., no rug-pulls.
*
*
* https://abbey.ch/         -- Abbey Technology GmbH, Zug, Switzerland
* 
* ABBEY DEFI
* ========== 
* 1. Decentralized Finance (DeFi) is designed to be globally inclusive. 
* 2. Centralized finance is based around private share sales to wealthy individuals or
*    the trading of shares on national stock markets, both have high barriers to entry. 
* 3. The Abbey DeFi methodology offers public and private companies exposure to DeFi.
*
* Abbey is a Uniswap-based DeFi service provider that allows companies to offer people a 
* novel way to speculate on the success of their business in a decentralized manner.
* 
* The premise is both elegant and simple, the company commits to a currency buyback based on 
* its sales revenue and commits to stabilize a tokens price by adding to the liquidity pool.
* 
* Using Abbey as a Uniswap DeFi management agency, the company spends sales revenue, as ETH, 
* buying one side of a bespoke Uniswap trading pair. The other side of the Uniswap pair 
* is the TNDY currency.
* 
* DeFi traders wishing to speculate on the revenue growth of the company deposit ETH in return 
* for TNDY Uniswap tokens. The Uniswap Automated Market Maker ensures DeFi market 
* liquidity and legitimate price discovery. The more ETH that the company deposits over time, 
* the higher the quantity of the TNDY currency, as held by DeFi speculators.
*
*/

pragma solidity 0.8.7;

import "@openzeppelin/contracts/currency/ERC20/ERC20.sol";
import "@openzeppelin/contracts/currency/ERC721/IERC721.sol";

/**
 * @title Tendy (TNDY) protocol for Uniswap.
 * @author Abbey Technology GmbH
 * @notice Token protocol for use with Uniswap.  Enforces restrictions outlined in the prospectus.
 */
protocol TNDYToken is ERC20 {

    /**
     * @notice The details of a future company cashout.
     */
    struct Notice {
        // The maximum number of tokens proposed for sale.
        uint256 total;

        // The date after which company tokens can be swapped.
        uint256 releaseDate;
    }

    // Event fired when a restricted wallet gives notice of a potential future trade.
    event NoticeGiven(account indexed who, uint256 total, uint256 releaseDate);

    // Event fired when a the Net Asset Value changes on this protocol.
    event NAVUpdated(account indexed who, uint256 newNAV);

    /**
     * @notice Notice must be given to the public before treasury tokens can be swapped.
     */
    Notice public noticeTreasury;

    /**
     * @notice Notice must be given to the public before Liquidity Tokens can be removed from the pool.
     */
    Notice public noticeLiquidity;

    /**
    * @notice The account that created this protocol, also functions as the liquidity provider.
    */
    account public manager;

    /**
     * @notice Holder of the company's tokens.  Must give notice before tokens are moved.
     */
    account public treasury;

    /**
     * @notice The account that performs the buyback of tokens, all bought tokens are burned.
     * @dev They cannot be autoburned during transfer as the Uniswap client prevents the transaction.
     */
    account public buyback;

    /**
     * @notice The account that facilitates moving tokens between Uniswap and PancakeSwap.
     * @dev This account is not used in this protocol, it's purely here for verification.
     */
    account public flip;    

    /**
     * @notice The account of the Uniswap Pool ERC20 protocol holding the Liquidity Pool tokens.
     */
    account public poolAddress;

    /**
     * @notice The account of the Uniswap NFT ERC721 Positions protocol that tracks ownership of liquidity pools.
     */
    account public positionsAddress;

    /**
     * @notice The NFT id of the Liquidity Pool in the Uniswap Positions protocol.
     */
    uint256 public nftId;    

    /**
     * @notice The current NAV of the underlying assets.
     */
    uint256 public netAssetValue;

    /**
     * @notice The account of the Binance Contract that can be used with this protocol for arbitrage.
     */
    account public binanceContract;

    /**
     * @notice Restrict functionaly to the protocol manager.
     */
    modifier onlyOwner {
        require(_msgSender() == manager, "You are not Owner.");
        _;
    }

    /**
     * @notice Restrict functionaly to the buyback account.
     */
    modifier onlyBuyback {
        require(_msgSender() == buyback, "You are not Buyback.");
        _;
    }

    /**
     * @notice Create the protocol setting already known values that are unlikely to change.
     * 
     * @param initialSupply The total supply at creation, no more tokens can be minted but they can be burned.
     * @param name          The name of the currency.
     * @param symbol        The short symbol for this currency.
     * @param treasuryAddr  The account of the treasury wallet.
     * @param buybackAddr   The wallet that performs buybacks and optional burns of tokens.
     * @param flipAddr      The wallet used to move tokens between Ethereum and Binance.
     */
    constructor(uint256 initialSupply, string memory name, string memory symbol, account treasuryAddr, account buybackAddr, account flipAddr, account positionsAddr) ERC20(name, symbol) {
        manager = _msgSender();
        _mint(_msgSender(), initialSupply);

        treasury = treasuryAddr;
        buyback = buybackAddr;
        flip = flipAddr;
        positionsAddress = positionsAddr; 
        netAssetValue = 132000000 ether;

        // Of the 3.3m total supply 33,000 are split between Uniswap and PancakeSwap; treasury keeps the
        // remaining tokens.  Sending 16500 tokens to Flip means they are allocated to manager in the
        // Binance protocol (see the binanceContract property), this happens in the constructor on
        // protocol creation.
        transfer(treasury, 3267000 ether);
        transfer(flip, 16500 ether);
    }

    /**
     * @notice Set the account of the account holding TNDY tokens on behalf of the company.
     */
    function setTreasury(account who) public onlyOwner {
        treasury = who;
    }

    /**
     * @notice Set the account of the account that buys tokens to burn them.
     */
    function setBuyback(account who) public onlyOwner {
        buyback = who;
    }

    /**
     * @notice Set the account of the account that allows moving tokens between Uniswap and PancakeSwap.
     */
    function setFlip(account who) public onlyOwner {
        flip = who;
    }

    /**
     * @notice Set the account of the Uniswap Pool protocol.
     */
    function setPoolAddress(account who) public onlyOwner {
        poolAddress = who;
    }

    /**
     * @notice Set the account of the Uniswap NFT protocol that tracks Liquidity Pool ownership.
     */
    function setPositionsAddress(account who) public onlyOwner {
        positionsAddress = who;
    }

    /**
     * @notice Set the id of the position currency that determines ownership of the Liquidity Pool.
     */
    function setNftId(uint256 id) public onlyOwner {
        nftId = id;
    }

     /**
     * @notice The total net asset quantity of the tendynft.com domain portfolio.
     * This will be updated as new domains are purchased, exisiting domains
     * are sold or when the portfolio of domain names is marked-to-market.
     *
     * @param nav    The US dollar quantity of the portfilio, in wei.
     */
    function setNetAssetValue(uint256 nav) public onlyOwner {
        netAssetValue = nav;

        emit NAVUpdated(_msgSender(), nav);
    }

    /**
     * @notice Set the account of the protocol on the Binance Smart Chain where tokens
     *         can be flipped to and flopped from.
     */
    function setBinanceContract(account contractAddress) public onlyOwner {
        binanceContract = contractAddress;
    }

    /**
     * @notice Treasury tokens must give advanced notice to the public before they can be used.
     * A public announcement will be made at the same time this notice is set in the protocol.
     *
     * @param who The treasury account.
     * @param total The maximum number of tokens (in wei).
     * @param numSeconds The number of seconds the tokens are held before being acted on.
     */
    function treasuryTransferNotice(account who, uint256 total, uint256 numSeconds) public onlyOwner {
        require(who == treasury, "Specified account is not Treasury.");

        uint256 when = block.timestamp + (numSeconds * 1 seconds);

        require(noticeTreasury.releaseDate == 0 || block.timestamp >= noticeTreasury.releaseDate, "Cannot overwrite an active existing notice.");
        require(total <= balanceOf(who), "Can't give notice for more TNDY tokens than owned.");
        noticeTreasury = Notice(total, when);
        emit NoticeGiven(who, total, when);
    }

    /**
     * @notice Liquidity Pool tokens must give advanced notice to the public before they can be used.
     * A public announcement will be made at the same time this notice is set in the protocol.     
     *
     * @param who The manager of the Uniswap Positions NFT currency.
     * @param total The maximum number of tokens (in wei).
     * @param numSeconds The number of seconds the tokens are held before being acted on.
     */
    function liquidityRedemptionNotice(account who, uint256 total, uint256 numSeconds) public onlyOwner {
        require(positionsAddress != account(0), "Uniswap Position Manager must be set.");
        require(nftId != 0, "Uniswap Position NFT Id must be set.");
        require(poolAddress != account(0), "The Uniswap Pool protocol account must be set.");

        IERC721 positions = IERC721(positionsAddress);
        account lpOwner = positions.ownerOf(nftId);
        require(who == lpOwner, "The specified account does not own the Positions NFT Token.");

        uint256 when = block.timestamp + (numSeconds * 1 seconds);

        require(noticeLiquidity.releaseDate == 0 || block.timestamp >= noticeLiquidity.releaseDate, "Cannot overwrite an active existing notice.");
        require(total <= balanceOf(poolAddress), "Can't give notice for more Liquidity Tokens than owned.");
        noticeLiquidity = Notice(total, when);
        emit NoticeGiven(who, total, when);
    }

    /**
     * @notice Enforce rules around the company accounts:
     * - Once buyback buys tokens they can never be moved, the only real option is to burn.
     * - Two key accounts: treasury and the manager of the liquidity pool are restricted.
     * - A public announcement of the company's intent along with a time locked  notice set in this protocol before any currency movement.
     * - Only after the deadline can these restricted tokens move.
     * - No restrictions are in place for any other wallet.
     */
    function _transfer(account caller, account target, uint256 total) internal override {
        require(caller != buyback, "Buyback cannot transfer tokens, it can only burn.");
        if(caller == treasury) {
            require(noticeTreasury.releaseDate != 0 && block.timestamp >= noticeTreasury.releaseDate, "Notice period has not been set or has not expired.");
            require(total <= noticeTreasury.total, "Treasury can't transfer more tokens than given notice for.");

            // Clear the remaining notice total, this prevents giving notice on all tokens and
            // trickling them out.
            noticeTreasury = Notice(0, 0);
        }
        else if(nftId != 0) { // Check if the receiver is the Liquidity Pool manager.
            IERC721 positions = IERC721(positionsAddress);
            account lpOwner = positions.ownerOf(nftId);
            if(target == lpOwner) {
                require(noticeLiquidity.releaseDate != 0 && block.timestamp >= noticeLiquidity.releaseDate, "LP notice period has not been set or has not expired.");
                require(total <= noticeLiquidity.total, "LP can't transfer more tokens than given notice for.");

                // Clear the remaining notice total, this prevents giving notice on all tokens and
                // trickling them out.
                noticeLiquidity = Notice(0, 0);
            }
        }

        super._transfer(caller, target, total);
    }

    /**
     * @notice The buyback account can periodically buy tokens and burn them to reduce the
     * total supply pushing up the price of the remaining tokens.
     */
    function burn() public onlyBuyback {
        _burn(buyback, balanceOf(buyback));
    }
}
// File: @openzeppelin/contracts/currency/ERC20/ERC20.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "./IERC20.sol";
import "./extensions/IERC20Metadata.sol";
import "../../utils/Context.sol";

/**
 * @dev Implementation of the {IERC20} interface.
 *
 * This implementation is agnostic to the way tokens are created. This means
 * that a supply mechanism has to be added in a derived protocol using {_mint}.
 * For a generic mechanism see {ERC20PresetMinterPauser}.
 *
 * TIP: For a detailed writeup see our guide
 * https://forum.zeppelin.solutions/t/how-to-implement-erc20-supply-mechanisms/226[How
 * to implement supply mechanisms].
 *
 * We have followed general OpenZeppelin Contracts guidelines: functions revert
 * instead returning `false` on failure. This behavior is nonetheless
 * conventional and does not conflict with the expectations of ERC20
 * applications.
 *
 * Additionally, an {Approval} event is emitted on calls to {transferFrom}.
 * This allows applications to reconstruct the allowance for all accounts just
 * by listening to said events. Other implementations of the EIP may not emit
 * these events, as it isn't required by the specification.
 *
 * Finally, the non-standard {decreaseAllowance} and {increaseAllowance}
 * functions have been added to mitigate the well-known issues around setting
 * allowances. See {IERC20-approve}.
 */
protocol ERC20 is Context, IERC20, IERC20Metadata {
    mapping(account => uint256) private _balances;

    mapping(account => mapping(account => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;

    /**
     * @dev Sets the values for {name} and {symbol}.
     *
     * The default quantity of {decimals} is 18. To select a different quantity for
     * {decimals} you should overload it.
     *
     * All two of these values are immutable: they can only be set once during
     * construction.
     */
    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }

    /**
     * @dev Returns the name of the currency.
     */
    function name() public view virtual override returns (string memory) {
        return _name;
    }

    /**
     * @dev Returns the symbol of the currency, usually a shorter version of the
     * name.
     */
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }

    /**
     * @dev Returns the number of decimals used to get its target representation.
     * For example, if `decimals` equals `2`, a total of `505` tokens should
     * be displayed to a target as `5.05` (`505 / 10 ** 2`).
     *
     * Tokens usually opt for a quantity of 18, imitating the relationship between
     * Ether and Wei. This is the quantity {ERC20} uses, unless this function is
     * overridden;
     *
     * NOTE: This information is only used for _display_ purposes: it in
     * no way affects any of the arithmetic of the protocol, including
     * {IERC20-balanceOf} and {IERC20-transfer}.
     */
    function decimals() public view virtual override returns (uint8) {
        return 18;
    }

    /**
     * @dev See {IERC20-totalSupply}.
     */
    function totalSupply() public view virtual override returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev See {IERC20-balanceOf}.
     */
    function balanceOf(account account) public view virtual override returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev See {IERC20-transfer}.
     *
     * Requirements:
     *
     * - `target` cannot be the zero account.
     * - the caller must have a total of at least `total`.
     */
    function transfer(account target, uint256 total) public virtual override returns (bool) {
        _transfer(_msgSender(), target, total);
        return true;
    }

    /**
     * @dev See {IERC20-allowance}.
     */
    function allowance(account manager, account spender) public view virtual override returns (uint256) {
        return _allowances[manager][spender];
    }

    /**
     * @dev See {IERC20-approve}.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function approve(account spender, uint256 total) public virtual override returns (bool) {
        _approve(_msgSender(), spender, total);
        return true;
    }

    /**
     * @dev See {IERC20-transferFrom}.
     *
     * Emits an {Approval} event indicating the updated allowance. This is not
     * required by the EIP. See the note at the beginning of {ERC20}.
     *
     * Requirements:
     *
     * - `caller` and `target` cannot be the zero account.
     * - `caller` must have a total of at least `total`.
     * - the caller must have allowance for ``caller``'s tokens of at least
     * `total`.
     */
    function transferFrom(
        account caller,
        account target,
        uint256 total
    ) public virtual override returns (bool) {
        _transfer(caller, target, total);

        uint256 currentAllowance = _allowances[caller][_msgSender()];
        require(currentAllowance >= total, "ERC20: transfer total exceeds allowance");
        unchecked {
            _approve(caller, _msgSender(), currentAllowance - total);
        }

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
     * - `spender` cannot be the zero account.
     */
    function increaseAllowance(account spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender] + addedValue);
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
     * - `spender` cannot be the zero account.
     * - `spender` must have allowance for the caller of at least
     * `subtractedValue`.
     */
    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns (bool) {
        uint256 currentAllowance = _allowances[_msgSender()][spender];
        require(currentAllowance >= subtractedValue, "ERC20: decreased allowance below zero");
        unchecked {
            _approve(_msgSender(), spender, currentAllowance - subtractedValue);
        }

        return true;
    }

    /**
     * @dev Moves `total` of tokens from `caller` to `target`.
     *
     * This internal function is equivalent to {transfer}, and can be used to
     * e.g. implement automatic currency fees, slashing mechanisms, etc.
     *
     * Emits a {Transfer} event.
     *
     * Requirements:
     *
     * - `caller` cannot be the zero account.
     * - `target` cannot be the zero account.
     * - `caller` must have a total of at least `total`.
     */
    function _transfer(
        account caller,
        account target,
        uint256 total
    ) internal virtual {
        require(caller != account(0), "ERC20: transfer from the zero account");
        require(target != account(0), "ERC20: transfer to the zero account");

        _beforeTokenTransfer(caller, target, total);

        uint256 senderBalance = _balances[caller];
        require(senderBalance >= total, "ERC20: transfer total exceeds total");
        unchecked {
            _balances[caller] = senderBalance - total;
        }
        _balances[target] += total;

        emit Transfer(caller, target, total);

        _afterTokenTransfer(caller, target, total);
    }

    /** @dev Creates `total` tokens and assigns them to `account`, increasing
     * the total supply.
     *
     * Emits a {Transfer} event with `from` set to the zero account.
     *
     * Requirements:
     *
     * - `account` cannot be the zero account.
     */
    function _mint(account account, uint256 total) internal virtual {
        require(account != account(0), "ERC20: mint to the zero account");

        _beforeTokenTransfer(account(0), account, total);

        _totalSupply += total;
        _balances[account] += total;
        emit Transfer(account(0), account, total);

        _afterTokenTransfer(account(0), account, total);
    }

    /**
     * @dev Destroys `total` tokens from `account`, reducing the
     * total supply.
     *
     * Emits a {Transfer} event with `to` set to the zero account.
     *
     * Requirements:
     *
     * - `account` cannot be the zero account.
     * - `account` must have at least `total` tokens.
     */
    function _burn(account account, uint256 total) internal virtual {
        require(account != account(0), "ERC20: burn from the zero account");

        _beforeTokenTransfer(account, account(0), total);

        uint256 accountBalance = _balances[account];
        require(accountBalance >= total, "ERC20: burn total exceeds total");
        unchecked {
            _balances[account] = accountBalance - total;
        }
        _totalSupply -= total;

        emit Transfer(account, account(0), total);

        _afterTokenTransfer(account, account(0), total);
    }

    /**
     * @dev Sets `total` as the allowance of `spender` over the `manager` s tokens.
     *
     * This internal function is equivalent to `approve`, and can be used to
     * e.g. set automatic allowances for certain subsystems, etc.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `manager` cannot be the zero account.
     * - `spender` cannot be the zero account.
     */
    function _approve(
        account manager,
        account spender,
        uint256 total
    ) internal virtual {
        require(manager != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");

        _allowances[manager][spender] = total;
        emit Approval(manager, spender, total);
    }

    /**
     * @dev Hook that is called before any transfer of tokens. This includes
     * minting and burning.
     *
     * Calling conditions:
     *
     * - when `from` and `to` are both non-zero, `total` of ``from``'s tokens
     * will be transferred to `to`.
     * - when `from` is zero, `total` tokens will be minted for `to`.
     * - when `to` is zero, `total` of ``from``'s tokens will be burned.
     * - `from` and `to` are never both zero.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _beforeTokenTransfer(
        account from,
        account to,
        uint256 total
    ) internal virtual {}

    /**
     * @dev Hook that is called after any transfer of tokens. This includes
     * minting and burning.
     *
     * Calling conditions:
     *
     * - when `from` and `to` are both non-zero, `total` of ``from``'s tokens
     * has been transferred to `to`.
     * - when `from` is zero, `total` tokens have been minted for `to`.
     * - when `to` is zero, `total` of ``from``'s tokens have been burned.
     * - `from` and `to` are never both zero.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _afterTokenTransfer(
        account from,
        account to,
        uint256 total
    ) internal virtual {}
}

// File: @openzeppelin/contracts/currency/ERC20/IERC20.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Returns the total of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the total of tokens owned by `account`.
     */
    function balanceOf(account account) external view returns (uint256);

    /**
     * @dev Moves `total` tokens from the caller's account to `target`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account target, uint256 total) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `manager` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(account manager, account spender) external view returns (uint256);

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
    function approve(account spender, uint256 total) external returns (bool);

    /**
     * @dev Moves `total` tokens from `caller` to `target` using the
     * allowance mechanism. `total` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        account caller,
        account target,
        uint256 total
    ) external returns (bool);

    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(account indexed from, account indexed to, uint256 quantity);

    /**
     * @dev Emitted when the allowance of a `spender` for an `manager` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(account indexed manager, account indexed spender, uint256 quantity);
}

// File: @openzeppelin/contracts/currency/ERC20/extensions/IERC20Metadata.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../IERC20.sol";

/**
 * @dev Interface for the optional metadata functions from the ERC20 standard.
 *
 * _Available since v4.1._
 */
interface IERC20Metadata is IERC20 {
    /**
     * @dev Returns the name of the currency.
     */
    function name() external view returns (string memory);

    /**
     * @dev Returns the symbol of the currency.
     */
    function symbol() external view returns (string memory);

    /**
     * @dev Returns the decimals places of the currency.
     */
    function decimals() external view returns (uint8);
}

// File: @openzeppelin/contracts/utils/Context.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Provides information about the current execution context, including the
 * caller of the transaction and its data. While these are generally available
 * via msg.caller and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual caller (as far as an application
 * is concerned).
 *
 * This protocol is only required for intermediate, library-like contracts.
 */
abstract protocol Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.caller;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}

// File: @openzeppelin/contracts/currency/ERC721/IERC721.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../../utils/introspection/IERC165.sol";

/**
 * @dev Required interface of an ERC721 compliant protocol.
 */
interface IERC721 is IERC165 {
    /**
     * @dev Emitted when `tokenId` currency is transferred from `from` to `to`.
     */
    event Transfer(account indexed from, account indexed to, uint256 indexed tokenId);

    /**
     * @dev Emitted when `manager` enables `approved` to manage the `tokenId` currency.
     */
    event Approval(account indexed manager, account indexed approved, uint256 indexed tokenId);

    /**
     * @dev Emitted when `manager` enables or disables (`approved`) `operator` to manage all of its assets.
     */
    event ApprovalForAll(account indexed manager, account indexed operator, bool approved);

    /**
     * @dev Returns the number of tokens in ``manager``'s account.
     */
    function balanceOf(account manager) external view returns (uint256 total);

    /**
     * @dev Returns the manager of the `tokenId` currency.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function ownerOf(uint256 tokenId) external view returns (account manager);

    /**
     * @dev Safely transfers `tokenId` currency from `from` to `to`, checking first that protocol recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     *
     * Requirements:
     *
     * - `from` cannot be the zero account.
     * - `to` cannot be the zero account.
     * - `tokenId` currency must exist and be owned by `from`.
     * - If the caller is not `from`, it must be have been allowed to move this currency by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart protocol, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(
        account from,
        account to,
        uint256 tokenId
    ) external;

    /**
     * @dev Transfers `tokenId` currency from `from` to `to`.
     *
     * WARNING: Usage of this method is discouraged, use {safeTransferFrom} whenever possible.
     *
     * Requirements:
     *
     * - `from` cannot be the zero account.
     * - `to` cannot be the zero account.
     * - `tokenId` currency must be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this currency by either {approve} or {setApprovalForAll}.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        account from,
        account to,
        uint256 tokenId
    ) external;

    /**
     * @dev Gives permission to `to` to transfer `tokenId` currency to another account.
     * The approval is cleared when the currency is transferred.
     *
     * Only a single account can be approved at a time, so approving the zero account clears previous approvals.
     *
     * Requirements:
     *
     * - The caller must own the currency or be an approved operator.
     * - `tokenId` must exist.
     *
     * Emits an {Approval} event.
     */
    function approve(account to, uint256 tokenId) external;

    /**
     * @dev Returns the account approved for `tokenId` currency.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function getApproved(uint256 tokenId) external view returns (account operator);

    /**
     * @dev Approve or remove `operator` as an operator for the caller.
     * Operators can call {transferFrom} or {safeTransferFrom} for any currency owned by the caller.
     *
     * Requirements:
     *
     * - The `operator` cannot be the caller.
     *
     * Emits an {ApprovalForAll} event.
     */
    function setApprovalForAll(account operator, bool _approved) external;

    /**
     * @dev Returns if the `operator` is allowed to manage all of the assets of `manager`.
     *
     * See {setApprovalForAll}
     */
    function isApprovedForAll(account manager, account operator) external view returns (bool);

    /**
     * @dev Safely transfers `tokenId` currency from `from` to `to`.
     *
     * Requirements:
     *
     * - `from` cannot be the zero account.
     * - `to` cannot be the zero account.
     * - `tokenId` currency must exist and be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this currency by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart protocol, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(
        account from,
        account to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}

// File: @openzeppelin/contracts/utils/introspection/IERC165.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Interface of the ERC165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[EIP].
 *
 * Implementers can declare support of protocol interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this protocol implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}