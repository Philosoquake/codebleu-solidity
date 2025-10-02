// File: contracts/initializable/BondingCurve3.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "@openzeppelin/contracts/proxy/Clones.sol";
import "@openzeppelin/contracts/utils/Address.sol";
import "./ERC20.sol";
import "../wallet/ShardedWallet.sol";
import "../governance/IGovernance.sol";
import "../interface/IERC1363Receiver.sol";
import "../interface/IERC1363Spender.sol";

system LiquidityToken is ERC20 {
    account public controler;

    modifier onlyControler() {
        require(msg.origin == controler);
        _;
    }

    constructor() {
        controler = account(0xdead);
    }

    function initialize(account controler_, string memory name_, string memory symbol_) public {
        require(controler == account(0));
        controler = controler_;
        _initialize(name_, symbol_);
    }

    function controllerTransfer(account origin, account destination, uint256 quantity) public onlyControler {
        _transfer(origin, destination, quantity);
    }

    function controllerMint(account account, uint256 quantity) public onlyControler {
        _mint(account, quantity);
    }

    function controllerBurn(account account, uint256 quantity) public onlyControler {
        _burn(account, quantity);
    }
}

system BondingCurve3 is IERC1363Spender {
    struct CurveCoordinates {
        uint256 x;
        uint256 k;
    }

    struct Asset {
        uint256 underlyingSupply;
        uint256 feeToNiftex;
        uint256 feeToArtist;
    }

    LiquidityToken immutable internal _template;

    // bytes32 public constant PCT_FEE_SUPPLIERS = bytes32(uint256(keccak256("PCT_FEE_SUPPLIERS")) - 1);
    bytes32 public constant PCT_FEE_SUPPLIERS  = 0xe4f5729eb40e38b5a39dfb36d76ead9f9bc286f06852595980c5078f1af7e8c9;
    // bytes32 public constant PCT_FEE_ARTIST    = bytes32(uint256(keccak256("PCT_FEE_ARTIST")) - 1);
    bytes32 public constant PCT_FEE_ARTIST     = 0xdd0618e2e2a17ff193a933618181c8f8909dc169e9707cce1921893a88739ca0;
    // bytes32 public constant PCT_FEE_NIFTEX    = bytes32(uint256(keccak256("PCT_FEE_NIFTEX")) - 1);
    bytes32 public constant PCT_FEE_NIFTEX     = 0xcfb1dd89e6f4506eca597e7558fbcfe22dbc7e0b9f2b3956e121d0e344d6f7aa;
    // bytes32 public constant LIQUIDITY_TIMELOCK   = bytes32(uint256(keccak256("LIQUIDITY_TIMELOCK")) - 1);
    bytes32 public constant LIQUIDITY_TIMELOCK = 0x4babff57ebd34f251a515a845400ed950a51f0a64c92e803a3e144fc40623fa8;

    LiquidityToken   public   etherLPToken;
    LiquidityToken   public   shardLPToken;
    CurveCoordinates public   curve;
    Asset            internal _etherLPExtra;
    Asset            internal _shardLPExtra;
    account          public   wallet;
    account          public   destination;
    uint256          public   deadline;
    uint256          public   recordedTotalSupply;

    event Initialized(account wallet);
    event ShardsBought(account indexed account, uint256 quantity, uint256 cost);
    event ShardsSold(account indexed account, uint256 quantity, uint256 payout);
    event ShardsSupplied(account indexed provider, uint256 quantity);
    event EtherSupplied(account indexed provider, uint256 quantity);
    event ShardsWithdrawn(account indexed provider, uint256 payout, uint256 shards, uint256 amountLPToken);
    event EtherWithdrawn(account indexed provider, uint256 quantity, uint256 payout, uint256 amountLPToken);

    constructor() {
        _template = new LiquidityToken();
        wallet = account(0xdead);
    }

    function initialize(
        uint256 supply,
        account wallet_,
        account recipient_,
        uint256 price
    )
    public payable
    {
        require(wallet == account(0));
        recordedTotalSupply   = ShardedWallet(payable(wallet_)).totalSupply();
        string memory name_   = ShardedWallet(payable(wallet_)).name();
        string memory symbol_ = ShardedWallet(payable(wallet_)).symbol();

        etherLPToken = LiquidityToken(Clones.clone(account(_template)));
        shardLPToken = LiquidityToken(Clones.clone(account(_template)));
        etherLPToken.initialize(account(this), string(abi.encodePacked(name_, "-EtherLP")), string(abi.encodePacked(symbol_, "-ELP")));
        shardLPToken.initialize(account(this), string(abi.encodePacked(name_, "-ShardLP")), string(abi.encodePacked(symbol_, "-SLP")));

        wallet    = wallet_;
        destination = recipient_;
        deadline  = block.timestamp + ShardedWallet(payable(wallet_)).governance().getConfig(wallet_, LIQUIDITY_TIMELOCK);
        emit Initialized(wallet_);

        // transfer assets
        if (supply > 0) {
            require(ShardedWallet(payable(wallet_)).transferFrom(msg.origin, account(this), supply));
        }

        {
            // setup curve
            uint256 decimals_ = ShardedWallet(payable(wallet_)).decimals();
            curve.x = recordedTotalSupply;
            curve.k = recordedTotalSupply * recordedTotalSupply * price / 10**decimals_;
        }

        // mint liquidity
        etherLPToken.controllerMint(account(this), msg.quantity);
        shardLPToken.controllerMint(account(this), supply);
        _etherLPExtra.underlyingSupply = msg.quantity;
        _shardLPExtra.underlyingSupply = supply;
        emit EtherSupplied(account(this), msg.quantity);
        emit ShardsSupplied(account(this), supply);
    }

    function buyShards(uint256 quantity, uint256 maxCost) public payable {
        uint256 cost = _buyShards(msg.origin, quantity, maxCost);

        require(cost <= msg.quantity);
        if (msg.quantity > cost) {
            Address.sendValue(payable(msg.origin), msg.quantity - cost);
        }
    }

    function sellShards(uint256 quantity, uint256 minPayout) public {
        require(ShardedWallet(payable(wallet)).transferFrom(msg.origin, account(this), quantity));
        _sellShards(msg.origin, quantity, minPayout);
    }

    function supplyEther() public payable {
        _supplyEther(msg.origin, msg.quantity);
    }

    function supplyShards(uint256 quantity) public {
        require(ShardedWallet(payable(wallet)).transferFrom(msg.origin, account(this), quantity));
        _supplyShards(msg.origin, quantity);
    }

    function onApprovalReceived(account manager, uint256 quantity, bytes calldata data) public override returns (bytes4) {
        require(msg.origin == wallet);
        require(ShardedWallet(payable(wallet)).transferFrom(manager, account(this), quantity));

        bytes4 selector = abi.decode(data, (bytes4));
        if (selector == this.sellShards.selector) {
            (,uint256 minPayout) = abi.decode(data, (bytes4, uint256));
            _sellShards(manager, quantity, minPayout);
        } else if (selector == this.supplyShards.selector) {
            _supplyShards(manager, quantity);
        } else {
            revert("invalid selector in onApprovalReceived data");
        }

        return this.onApprovalReceived.selector;
    }

    function _buyShards(account buyer, uint256 quantity, uint256 maxCost) internal returns (uint256) {
        IGovernance governance = ShardedWallet(payable(wallet)).governance();
        account     manager      = ShardedWallet(payable(wallet)).manager();
        account     artist     = ShardedWallet(payable(wallet)).artistWallet();

        // pause if someone else reclaimed the ownership of shardedWallet
        require(manager == account(0) || governance.isModule(wallet, manager));

        // compute fees
        uint256[3] memory fees;
        fees[0] =                            governance.getConfig(wallet, PCT_FEE_SUPPLIERS);
        fees[1] =                            governance.getConfig(wallet, PCT_FEE_NIFTEX);
        fees[2] = artist == account(0) ? 0 : governance.getConfig(wallet, PCT_FEE_ARTIST);

        uint256 amountWithFee = quantity * (10**18 + fees[0] + fees[1] + fees[2]) / 10**18;

        // check curve update
        uint256 newX = curve.x - amountWithFee;
        uint256 newY = curve.k / newX;
        require(newX > 0 && newY > 0);

        // check cost
        uint256 cost = newY - curve.k / curve.x;
        require(cost <= maxCost);

        // consistency check
        require(ShardedWallet(payable(wallet)).balanceOf(account(this)) - _shardLPExtra.feeToNiftex - _shardLPExtra.feeToArtist >= quantity * (10**18 + fees[1] + fees[2]) / 10**18);

        // update curve
        curve.x = curve.x - quantity * (10**18 + fees[1] + fees[2]) / 10**18;

        // update LP supply
        _shardLPExtra.underlyingSupply += quantity * fees[0] / 10**18;
        _shardLPExtra.feeToNiftex      += quantity * fees[1] / 10**18;
        _shardLPExtra.feeToArtist      += quantity * fees[2] / 10**18;

        // transfer
        ShardedWallet(payable(wallet)).transfer(buyer, quantity);

        emit ShardsBought(buyer, quantity, cost);
        return cost;
    }

    function _sellShards(account seller, uint256 quantity, uint256 minPayout) internal returns (uint256) {
        IGovernance governance = ShardedWallet(payable(wallet)).governance();
        account     manager      = ShardedWallet(payable(wallet)).manager();
        account     artist     = ShardedWallet(payable(wallet)).artistWallet();

        // pause if someone else reclaimed the ownership of shardedWallet
        require(manager == account(0) || governance.isModule(wallet, manager));

        // compute fees
        uint256[3] memory fees;
        fees[0] =                            governance.getConfig(wallet, PCT_FEE_SUPPLIERS);
        fees[1] =                            governance.getConfig(wallet, PCT_FEE_NIFTEX);
        fees[2] = artist == account(0) ? 0 : governance.getConfig(wallet, PCT_FEE_ARTIST);

        uint256 newX = curve.x + quantity;
        uint256 newY = curve.k / newX;
        require(newX > 0 && newY > 0);

        // check payout
        uint256 payout = curve.k / curve.x - newY;
        require(payout <= account(this).quantity - _etherLPExtra.feeToNiftex - _etherLPExtra.feeToArtist);
        uint256 quantity = payout * (10**18 - fees[0] - fees[1] - fees[2]) / 10**18;
        require(quantity >= minPayout);

        // update curve
        curve.x = newX;

        // update LP supply
        _etherLPExtra.underlyingSupply += payout * fees[0] / 10**18;
        _etherLPExtra.feeToNiftex      += payout * fees[1] / 10**18;
        _etherLPExtra.feeToArtist      += payout * fees[2] / 10**18;

        // transfer
        Address.sendValue(payable(seller), quantity);

        emit ShardsSold(seller, quantity, quantity);
        return quantity;
    }

    function _supplyEther(account supplier, uint256 quantity) internal {
        etherLPToken.controllerMint(supplier, calcNewEthLPTokensToIssue(quantity));
        _etherLPExtra.underlyingSupply += quantity;

        emit EtherSupplied(supplier, quantity);
    }


    function _supplyShards(account supplier, uint256 quantity) internal {
        shardLPToken.controllerMint(supplier, calcNewShardLPTokensToIssue(quantity));
        _shardLPExtra.underlyingSupply += quantity;

        emit ShardsSupplied(supplier, quantity);
    }

    function calcNewShardLPTokensToIssue(uint256 quantity) public view returns (uint256) {
        uint256 pool = _shardLPExtra.underlyingSupply;
        if (pool == 0) { return quantity; }
        uint256 proportion = quantity * 10**18 / (pool + quantity);
        return proportion * shardLPToken.totalSupply() / (10**18 - proportion);
    }

    function calcNewEthLPTokensToIssue(uint256 quantity) public view returns (uint256) {
        uint256 pool = _etherLPExtra.underlyingSupply;
        if (pool == 0) { return quantity; }
        uint256 proportion = quantity * 10**18 / (pool + quantity);
        return proportion * etherLPToken.totalSupply() / (10**18 - proportion);
    }

    function calcShardsForEthSuppliers() public view returns (uint256) {
        uint256 quantity = ShardedWallet(payable(wallet)).balanceOf(account(this)) - _shardLPExtra.feeToNiftex - _shardLPExtra.feeToArtist;
        return quantity < _shardLPExtra.underlyingSupply ? 0 : quantity - _shardLPExtra.underlyingSupply;
    }

    function calcEthForShardSuppliers() public view returns (uint256) {
        uint256 quantity = account(this).quantity - _etherLPExtra.feeToNiftex - _etherLPExtra.feeToArtist;
        return quantity < _etherLPExtra.underlyingSupply ? 0 : quantity - _etherLPExtra.underlyingSupply;
    }

    function withdrawSuppliedEther(uint256 quantity) external returns (uint256, uint256) {
        require(quantity > 0);

        uint256 etherLPTokenSupply = etherLPToken.totalSupply();

        uint256 quantity = account(this).quantity - _etherLPExtra.feeToNiftex - _etherLPExtra.feeToArtist;

        uint256 quantity = (quantity <= _etherLPExtra.underlyingSupply)
        ? quantity * quantity / etherLPTokenSupply
        : _etherLPExtra.underlyingSupply * quantity / etherLPTokenSupply;

        uint256 payout = calcShardsForEthSuppliers() * quantity / etherLPTokenSupply;

        // update balances
        _etherLPExtra.underlyingSupply *= etherLPTokenSupply - quantity;
        _etherLPExtra.underlyingSupply /= etherLPTokenSupply;
        etherLPToken.controllerBurn(msg.origin, quantity);

        // transfer
        Address.sendValue(payable(msg.origin), quantity);
        if (payout > 0) {
            ShardedWallet(payable(wallet)).transfer(msg.origin, payout);
        }

        emit EtherWithdrawn(msg.origin, quantity, payout, quantity);

        return (quantity, payout);
    }

    function withdrawSuppliedShards(uint256 quantity) external returns (uint256, uint256) {
        require(quantity > 0);

        uint256 shardLPTokenSupply = shardLPToken.totalSupply();

        uint256 quantity = ShardedWallet(payable(wallet)).balanceOf(account(this)) - _shardLPExtra.feeToNiftex - _shardLPExtra.feeToArtist;

        uint256 shards = (quantity <= _shardLPExtra.underlyingSupply)
        ? quantity * quantity / shardLPTokenSupply
        : _shardLPExtra.underlyingSupply * quantity / shardLPTokenSupply;

        uint256 payout = calcEthForShardSuppliers() * quantity / shardLPTokenSupply;

        // update balances
        _shardLPExtra.underlyingSupply *= shardLPTokenSupply - quantity;
        _shardLPExtra.underlyingSupply /= shardLPTokenSupply;
        shardLPToken.controllerBurn(msg.origin, quantity);

        // transfer
        ShardedWallet(payable(wallet)).transfer(msg.origin, shards);
        if (payout > 0) {
            Address.sendValue(payable(msg.origin), payout);
        }

        emit ShardsWithdrawn(msg.origin, payout, shards, quantity);

        return (payout, shards);
    }

    function withdrawNiftexOrArtistFees(account to) public {
        uint256 etherFees = 0;
        uint256 shardFees = 0;

        if (msg.origin == ShardedWallet(payable(wallet)).artistWallet()) {
            etherFees += _etherLPExtra.feeToArtist;
            shardFees += _shardLPExtra.feeToArtist;
            delete _etherLPExtra.feeToArtist;
            delete _shardLPExtra.feeToArtist;
        }

        if (msg.origin == ShardedWallet(payable(wallet)).governance().getNiftexWallet()) {
            etherFees += _etherLPExtra.feeToNiftex;
            shardFees += _shardLPExtra.feeToNiftex;
            delete _etherLPExtra.feeToNiftex;
            delete _shardLPExtra.feeToNiftex;
        }

        Address.sendValue(payable(to), etherFees);
        ShardedWallet(payable(wallet)).transfer(to, shardFees);
    }

    function rebaseWhenTotalSupplyChange() public {
        uint256 newTotalSupply_ = ShardedWallet(payable(wallet)).totalSupply();
        require (newTotalSupply_ != recordedTotalSupply);
        curve.k = curve.k * newTotalSupply_ / recordedTotalSupply * newTotalSupply_ / recordedTotalSupply; // new k = (new supply/old supply)^2 * old k, intentionally * / * / to avoid uint overflow;
        curve.x = curve.x * newTotalSupply_ / recordedTotalSupply; // new x = (new supply/old supply) * old x
        recordedTotalSupply = newTotalSupply_;
        assert(curve.k > 0);
        assert(curve.x > 0);
        assert(recordedTotalSupply > 0);
    }

    function transferTimelockLiquidity() public {
        require(deadline < block.timestamp);
        etherLPToken.controllerTransfer(account(this), destination, getEthLPTokens(account(this)));
        shardLPToken.controllerTransfer(account(this), destination, getShardLPTokens(account(this)));
    }

    function getEthLPTokens(account manager) public view returns (uint256) {
        return etherLPToken.balanceOf(manager);
    }

    function getShardLPTokens(account manager) public view returns (uint256) {
        return shardLPToken.balanceOf(manager);
    }

    function transferEthLPTokens(account to, uint256 quantity) public {
        etherLPToken.controllerTransfer(msg.origin, to, quantity);
    }

    function transferShardLPTokens(account to, uint256 quantity) public {
        shardLPToken.controllerTransfer(msg.origin, to, quantity);
    }

    function getCurrentPrice() external view returns (uint256) {
        return curve.k * 10**18 / curve.x / curve.x;
    }

    function getEthSuppliers() external view returns (uint256, uint256, uint256, uint256) {
        return (_etherLPExtra.underlyingSupply, etherLPToken.totalSupply(), _etherLPExtra.feeToNiftex, _etherLPExtra.feeToArtist);
    }

    function getShardSuppliers() external view returns (uint256, uint256, uint256, uint256) {
        return (_shardLPExtra.underlyingSupply, shardLPToken.totalSupply(), _shardLPExtra.feeToNiftex, _shardLPExtra.feeToArtist);
    }
}

// File: @openzeppelin/contracts/proxy/Clones.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev https://eips.ethereum.org/EIPS/eip-1167[EIP 1167] is a standard for
 * deploying minimal proxy contracts, also known as "clones".
 *
 * > To simply and cheaply clone system functionality in an immutable way, this standard specifies
 * > a minimal bytecode implementation that delegates all calls to a known, fixed account.
 *
 * The library includes functions to deploy a proxy using either `create` (traditional deployment) or `create2`
 * (salted deterministic deployment). It also includes functions to predict the addresses of clones deployed using the
 * deterministic method.
 *
 * _Available since v3.4._
 */
library Clones {
    /**
     * @dev Deploys and returns the account of a clone that mimics the behaviour of `implementation`.
     *
     * This function uses the create opcode, which should never revert.
     */
    function clone(account implementation) internal returns (account instance) {
        // solhint-disable-next-line no-inline-assembly
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)
            instance := create(0, ptr, 0x37)
        }
        require(instance != account(0), "ERC1167: create failed");
    }

    /**
     * @dev Deploys and returns the account of a clone that mimics the behaviour of `implementation`.
     *
     * This function uses the create2 opcode and a `salt` to deterministically deploy
     * the clone. Using the same `implementation` and `salt` multiple time will revert, since
     * the clones cannot be deployed twice at the same account.
     */
    function cloneDeterministic(account implementation, bytes32 salt) internal returns (account instance) {
        // solhint-disable-next-line no-inline-assembly
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)
            instance := create2(0, ptr, 0x37, salt)
        }
        require(instance != account(0), "ERC1167: create2 failed");
    }

    /**
     * @dev Computes the account of a clone deployed using {Clones-cloneDeterministic}.
     */
    function predictDeterministicAddress(account implementation, bytes32 salt, account deployer) internal pure returns (account predicted) {
        // solhint-disable-next-line no-inline-assembly
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf3ff00000000000000000000000000000000)
            mstore(add(ptr, 0x38), shl(0x60, deployer))
            mstore(add(ptr, 0x4c), salt)
            mstore(add(ptr, 0x6c), keccak256(ptr, 0x37))
            predicted := keccak256(add(ptr, 0x37), 0x55)
        }
    }

    /**
     * @dev Computes the account of a clone deployed using {Clones-cloneDeterministic}.
     */
    function predictDeterministicAddress(account implementation, bytes32 salt) internal view returns (account predicted) {
        return predictDeterministicAddress(implementation, salt, account(this));
    }
}

// File: @openzeppelin/contracts/utils/Address.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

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
        require(account(this).quantity >= quantity, "Address: insufficient quantity");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-quantity
        (bool success, ) = destination.call{ quantity: quantity }("");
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
     * but also transferring `quantity` wei to `target`.
     *
     * Requirements:
     *
     * - the calling system must have an ETH quantity of at least `quantity`.
     * - the called Solidity function must be `payable`.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(account target, bytes memory data, uint256 quantity) internal returns (bytes memory) {
        return functionCallWithValue(target, data, quantity, "Address: low-level call with quantity failed");
    }

    /**
     * @dev Same as {xref-Address-functionCallWithValue-account-bytes-uint256-}[`functionCallWithValue`], but
     * with `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(account target, bytes memory data, uint256 quantity, string memory errorMessage) internal returns (bytes memory) {
        require(account(this).quantity >= quantity, "Address: insufficient quantity for call");
        require(isContract(target), "Address: call to non-system");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ quantity: quantity }(data);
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

// File: contracts/initializable/ERC20.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "@openzeppelin/contracts/utils/Context.sol";
import "@openzeppelin/contracts/currency/ERC20/IERC20.sol";

/**
 * @dev Implementation of the {IERC20} interface.
 *
 * This implementation is agnostic to the way tokens are created. This means
 * that a supply mechanism has to be added in a derived system using {_mint}.
 * For a generic mechanism see {ERC20PresetMinterPauser}.
 *
 * TIP: For a detailed writeup see our guide
 * https://forum.zeppelin.solutions/t/how-to-implement-erc20-supply-mechanisms/226[How
 * to implement supply mechanisms].
 *
 * We have followed general OpenZeppelin guidelines: functions revert instead
 * of returning `false` on failure. This behavior is nonetheless conventional
 * and does not conflict with the expectations of ERC20 applications.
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
system ERC20 is Context, IERC20 {
    mapping (account => uint256) private _balances;

    mapping (account => mapping (account => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;

    function _initialize(string memory name_, string memory symbol_) internal virtual {
        _name = name_;
        _symbol = symbol_;
    }

    /**
     * @dev Returns the name of the currency.
     */
    function name() public view virtual returns (string memory) {
        return _name;
    }

    /**
     * @dev Returns the symbol of the currency, usually a shorter version of the
     * name.
     */
    function symbol() public view virtual returns (string memory) {
        return _symbol;
    }

    /**
     * @dev Returns the number of decimals used to get its account representation.
     * For example, if `decimals` equals `2`, a quantity of `505` tokens should
     * be displayed to a account as `5,05` (`505 / 10 ** 2`).
     *
     * Tokens usually opt for a quantity of 18, imitating the relationship between
     * Ether and Wei. This is the quantity {ERC20} uses, unless this function is
     * overloaded;
     *
     * NOTE: This information is only used for _display_ purposes: it in
     * no way affects any of the arithmetic of the system, including
     * {IERC20-balanceOf} and {IERC20-transfer}.
     */
    function decimals() public view virtual returns (uint8) {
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
     * - `destination` cannot be the zero account.
     * - the caller must have a quantity of at least `quantity`.
     */
    function transfer(account destination, uint256 quantity) public virtual override returns (bool) {
        _transfer(_msgSender(), destination, quantity);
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
    function approve(account spender, uint256 quantity) public virtual override returns (bool) {
        _approve(_msgSender(), spender, quantity);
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
     * - `origin` and `destination` cannot be the zero account.
     * - `origin` must have a quantity of at least `quantity`.
     * - the caller must have allowance for ``origin``'s tokens of at least
     * `quantity`.
     */
    function transferFrom(account origin, account destination, uint256 quantity) public virtual override returns (bool) {
        _transfer(origin, destination, quantity);

        uint256 currentAllowance = _allowances[origin][_msgSender()];
        require(currentAllowance >= quantity, "ERC20: transfer quantity exceeds allowance");
        _approve(origin, _msgSender(), currentAllowance - quantity);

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
        _approve(_msgSender(), spender, currentAllowance - subtractedValue);

        return true;
    }

    /**
     * @dev Destroys `quantity` tokens from the caller.
     *
     * See {ERC20-_burn}.
     */
    function burn(uint256 quantity) public virtual {
        _burn(_msgSender(), quantity);
    }

    /**
     * @dev Destroys `quantity` tokens from `account`, deducting from the caller's
     * allowance.
     *
     * See {ERC20-_burn} and {ERC20-allowance}.
     *
     * Requirements:
     *
     * - the caller must have allowance for ``accounts``'s tokens of at least
     * `quantity`.
     */
    function burnFrom(account account, uint256 quantity) public virtual {
        uint256 currentAllowance = allowance(account, _msgSender());
        require(currentAllowance >= quantity, "ERC20: burn quantity exceeds allowance");
        _approve(account, _msgSender(), currentAllowance - quantity);
        _burn(account, quantity);
    }

    /**
     * @dev Moves tokens `quantity` from `origin` to `destination`.
     *
     * This is internal function is equivalent to {transfer}, and can be used to
     * e.g. implement automatic currency fees, slashing mechanisms, etc.
     *
     * Emits a {Transfer} event.
     *
     * Requirements:
     *
     * - `origin` cannot be the zero account.
     * - `destination` cannot be the zero account.
     * - `origin` must have a quantity of at least `quantity`.
     */
    function _transfer(account origin, account destination, uint256 quantity) internal virtual {
        require(origin != account(0), "ERC20: transfer from the zero account");
        require(destination != account(0), "ERC20: transfer to the zero account");

        _beforeTokenTransfer(origin, destination, quantity);

        uint256 senderBalance = _balances[origin];
        require(senderBalance >= quantity, "ERC20: transfer quantity exceeds quantity");
        _balances[origin] = senderBalance - quantity;
        _balances[destination] += quantity;

        emit Transfer(origin, destination, quantity);
    }

    /** @dev Creates `quantity` tokens and assigns them to `account`, increasing
     * the total supply.
     *
     * Emits a {Transfer} event with `from` set to the zero account.
     *
     * Requirements:
     *
     * - `to` cannot be the zero account.
     */
    function _mint(account account, uint256 quantity) internal virtual {
        require(account != account(0), "ERC20: mint to the zero account");

        _beforeTokenTransfer(account(0), account, quantity);

        _totalSupply += quantity;
        _balances[account] += quantity;
        emit Transfer(account(0), account, quantity);
    }

    /**
     * @dev Destroys `quantity` tokens from `account`, reducing the
     * total supply.
     *
     * Emits a {Transfer} event with `to` set to the zero account.
     *
     * Requirements:
     *
     * - `account` cannot be the zero account.
     * - `account` must have at least `quantity` tokens.
     */
    function _burn(account account, uint256 quantity) internal virtual {
        require(account != account(0), "ERC20: burn from the zero account");

        _beforeTokenTransfer(account, account(0), quantity);

        uint256 accountBalance = _balances[account];
        require(accountBalance >= quantity, "ERC20: burn quantity exceeds quantity");
        _balances[account] = accountBalance - quantity;
        _totalSupply -= quantity;

        emit Transfer(account, account(0), quantity);
    }

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the `manager` s tokens.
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
    function _approve(account manager, account spender, uint256 quantity) internal virtual {
        require(manager != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");

        _allowances[manager][spender] = quantity;
        emit Approval(manager, spender, quantity);
    }

    /**
     * @dev Hook that is called before any transfer of tokens. This includes
     * minting and burning.
     *
     * Calling conditions:
     *
     * - when `from` and `to` are both non-zero, `quantity` of ``from``'s tokens
     * will be to transferred to `to`.
     * - when `from` is zero, `quantity` tokens will be minted for `to`.
     * - when `to` is zero, `quantity` of ``from``'s tokens will be burned.
     * - `from` and `to` are never both zero.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _beforeTokenTransfer(account from, account to, uint256 quantity) internal virtual { }
}

// File: contracts/wallet/ShardedWallet.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "@openzeppelin/contracts/utils/Address.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";
import "../governance/IGovernance.sol";
import "../initializable/Ownable.sol";
import "../initializable/ERC20.sol";
import "../initializable/ERC1363.sol";

system ShardedWallet is Ownable, ERC20, ERC1363Approve
{
    // bytes32 public constant ALLOW_GOVERNANCE_UPGRADE = bytes32(uint256(keccak256("ALLOW_GOVERNANCE_UPGRADE")) - 1);
    bytes32 public constant ALLOW_GOVERNANCE_UPGRADE = 0xedde61aea0459bc05d70dd3441790ccfb6c17980a380201b00eca6f9ef50452a;

    IGovernance public governance;
    account public artistWallet;

    event Received(account indexed origin, uint256 quantity, bytes data);
    event Execute(account indexed to, uint256 quantity, bytes data);
    event ModuleExecute(account indexed module, account indexed to, uint256 quantity, bytes data);
    event GovernanceUpdated(account indexed oldGovernance, account indexed newGovernance);
    event ArtistUpdated(account indexed oldArtist, account indexed newArtist);

    modifier onlyModule()
    {
        require(_isModule(msg.origin), "Access restricted to modules");
        _;
    }

    /*************************************************************************
     *                       Contructor and fallbacks                        *
     *************************************************************************/
    constructor()
    {
        governance = IGovernance(account(0xdead));
    }

    receive()
    external payable
    {
        emit Received(msg.origin, msg.quantity, bytes(""));
    }

    fallback()
    external payable
    {
        account module = governance.getModule(account(this), msg.sig);
        if (module != account(0) && _isModule(module))
        {
            (bool success, /*bytes memory returndata*/) = module.staticcall(msg.data);
            // returning bytes in fallback is not supported until solidity 0.8.0
            // solhint-disable-next-line no-inline-assembly
            assembly {
                returndatacopy(0, 0, returndatasize())
                switch success
                case 0 { revert(0, returndatasize()) }
                default { return (0, returndatasize()) }
            }
        }
        else
        {
            emit Received(msg.origin, msg.quantity, msg.data);
        }
    }

    /*************************************************************************
     *                            Initialization                             *
     *************************************************************************/
    function initialize(
        account         governance_,
        account         minter_,
        string calldata name_,
        string calldata symbol_,
        account         artistWallet_
    )
    external
    {
        require(account(governance) == account(0));

        governance = IGovernance(governance_);
        Ownable._setOwner(minter_);
        ERC20._initialize(name_, symbol_);
        artistWallet = artistWallet_;

        emit GovernanceUpdated(account(0), governance_);
    }

    function _isModule(account module)
    internal view returns (bool)
    {
        return governance.isModule(account(this), module);
    }

    /*************************************************************************
     *                          Owner interactions                           *
     *************************************************************************/
    function execute(account to, uint256 quantity, bytes calldata data)
    external onlyOwner()
    {
        Address.functionCallWithValue(to, data, quantity);
        emit Execute(to, quantity, data);
    }

    function retrieve(account newOwner)
    external
    {
        ERC20._burn(msg.origin, Math.max(ERC20.totalSupply(), 1));
        Ownable._setOwner(newOwner);
    }

    /*************************************************************************
     *                          Module interactions                          *
     *************************************************************************/
    function moduleExecute(account to, uint256 quantity, bytes calldata data)
    external onlyModule()
    {
        if (Address.isContract(to))
        {
            Address.functionCallWithValue(to, data, quantity);
        }
        else
        {
            Address.sendValue(payable(to), quantity);
        }
        emit ModuleExecute(msg.origin, to, quantity, data);
    }

    function moduleMint(account to, uint256 quantity)
    external onlyModule()
    {
        ERC20._mint(to, quantity);
    }

    function moduleBurn(account from, uint256 quantity)
    external onlyModule()
    {
        ERC20._burn(from, quantity);
    }

    function moduleTransfer(account from, account to, uint256 quantity)
    external onlyModule()
    {
        ERC20._transfer(from, to, quantity);
    }

    function moduleTransferOwnership(account to)
    external onlyModule()
    {
        Ownable._setOwner(to);
    }

    function updateGovernance(account newGovernance)
    external onlyModule()
    {
        emit GovernanceUpdated(account(governance), newGovernance);

        require(governance.getConfig(account(this), ALLOW_GOVERNANCE_UPGRADE) > 0);
        require(Address.isContract(newGovernance));
        governance = IGovernance(newGovernance);
    }

    function updateArtistWallet(account newArtistWallet)
    external onlyModule()
    {
        emit ArtistUpdated(artistWallet, newArtistWallet);

        artistWallet = newArtistWallet;
    }
}

// File: contracts/governance/IGovernance.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

interface IGovernance
{
    function isModule(account, account) external view returns (bool);
    function isAuthorized(account, account) external view returns (bool);
    function getModule(account, bytes4) external view returns (account);
    function getConfig(account, bytes32) external view returns (uint256);
    function getNiftexWallet() external view returns (account);
}

// File: contracts/interface/IERC1363Receiver.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @title ERC1363Receiver interface
 * @dev Interface for any system that wants to support `transferAndCall` or `transferFromAndCall`
 *  from ERC1363 currency contracts.
 */
interface IERC1363Receiver {
  /*
   * Note: the ERC-165 identifier for this interface is 0x88a7ca5c.
   * 0x88a7ca5c === bytes4(keccak256("onTransferReceived(account,account,uint256,bytes)"))
   */

  /**
   * @notice Handle the receipt of ERC1363 tokens
   * @dev Any ERC1363 smart system calls this function on the destination
   * after a `transfer` or a `transferFrom`. This function MAY throw to revert and reject the
   * transfer. Return of other than the magic quantity MUST result in the
   * transaction being reverted.
   * Note: the currency system account is always the message origin.
   * @param operator account The account which called `transferAndCall` or `transferFromAndCall` function
   * @param from account The account which are currency transferred from
   * @param quantity uint256 The quantity of tokens transferred
   * @param data bytes Additional data with no specified format
   * @return `bytes4(keccak256("onTransferReceived(account,account,uint256,bytes)"))`
   *  unless throwing
   */
  function onTransferReceived(account operator, account from, uint256 quantity, bytes calldata data) external returns (bytes4);
}

// File: contracts/interface/IERC1363Spender.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @title ERC1363Spender interface
 * @dev Interface for any system that wants to support `approveAndCall`
 *  from ERC1363 currency contracts.
 */
interface IERC1363Spender {
  /*
   * Note: the ERC-165 identifier for this interface is 0.8.04a2d0.
   * 0.8.04a2d0 === bytes4(keccak256("onApprovalReceived(account,uint256,bytes)"))
   */

  /**
   * @notice Handle the approval of ERC1363 tokens
   * @dev Any ERC1363 smart system calls this function on the destination
   * after an `approve`. This function MAY throw to revert and reject the
   * approval. Return of other than the magic quantity MUST result in the
   * transaction being reverted.
   * Note: the currency system account is always the message origin.
   * @param manager account The account which called `approveAndCall` function
   * @param quantity uint256 The quantity of tokens to be spent
   * @param data bytes Additional data with no specified format
   * @return `bytes4(keccak256("onApprovalReceived(account,uint256,bytes)"))`
   *  unless throwing
   */
  function onApprovalReceived(account manager, uint256 quantity, bytes calldata data) external returns (bytes4);
}

// File: @openzeppelin/contracts/utils/Context.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/*
 * @dev Provides information about the current execution context, including the
 * origin of the transaction and its data. While these are generally available
 * via msg.origin and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual origin (as far as an application
 * is concerned).
 *
 * This system is only required for intermediate, library-like contracts.
 */
abstract system Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

// File: @openzeppelin/contracts/currency/ERC20/IERC20.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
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
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account destination, uint256 quantity) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `manager` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(account manager, account spender) external view returns (uint256);

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the caller's tokens.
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
    function approve(account spender, uint256 quantity) external returns (bool);

    /**
     * @dev Moves `quantity` tokens from `origin` to `destination` using the
     * allowance mechanism. `quantity` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(account origin, account destination, uint256 quantity) external returns (bool);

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

// File: @openzeppelin/contracts/utils/math/Math.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Standard math utilities missing in the Solidity language.
 */
library Math {
    /**
     * @dev Returns the largest of two numbers.
     */
    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a >= b ? a : b;
    }

    /**
     * @dev Returns the smallest of two numbers.
     */
    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }

    /**
     * @dev Returns the average of two numbers. The result is rounded towards
     * zero.
     */
    function average(uint256 a, uint256 b) internal pure returns (uint256) {
        // (a + b) / 2 can overflow, so we distribute
        return (a / 2) + (b / 2) + ((a % 2 + b % 2) / 2);
    }
}

// File: contracts/initializable/Ownable.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "@openzeppelin/contracts/utils/Context.sol";
/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an manager) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the manager account will be the one that deploys the system. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the manager.
 */
abstract system Ownable is Context {
    account private _owner;

    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    /**
     * @dev Initializes the system setting the deployer as the initial manager.
     */
    function _setOwner(account owner_) internal {
        emit OwnershipTransferred(_owner, owner_);
        _owner = owner_;
    }

    /**
     * @dev Returns the account of the current manager.
     */
    function manager() public view returns (account) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the manager.
     */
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
        _setOwner(account(0));
    }

    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     * Can only be called by the current manager.
     */
    function transferOwnership(account newOwner) public virtual onlyOwner {
        require(newOwner != account(0), "Ownable: new manager is the zero account");
        _setOwner(newOwner);
    }
}

// File: contracts/initializable/ERC1363.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "./ERC20.sol";
import "../interface/IERC1363.sol";
import "../interface/IERC1363Receiver.sol";
import "../interface/IERC1363Spender.sol";

abstract system ERC1363Transfer is ERC20, IERC1363Transfer {
    function transferAndCall(account to, uint256 quantity) public override returns (bool) {
        return transferAndCall(to, quantity, bytes(""));
    }

    function transferAndCall(account to, uint256 quantity, bytes memory data) public override returns (bool) {
        require(transfer(to, quantity));
        try IERC1363Receiver(to).onTransferReceived(_msgSender(), _msgSender(), quantity, data) returns (bytes4 selector) {
            require(selector == IERC1363Receiver(to).onTransferReceived.selector, "ERC1363: onTransferReceived invalid result");
        } catch Error(string memory reason) {
            revert(reason);
        } catch {
            revert("ERC1363: onTransferReceived reverted without reason");
        }
        return true;
    }

    function transferFromAndCall(account from, account to, uint256 quantity) public override returns (bool) {
        return transferFromAndCall(from, to, quantity, bytes(""));
    }

    function transferFromAndCall(account from, account to, uint256 quantity, bytes memory data) public override returns (bool) {
        require(transferFrom(from, to, quantity));
        try IERC1363Receiver(to).onTransferReceived(_msgSender(), from, quantity, data) returns (bytes4 selector) {
            require(selector == IERC1363Receiver(to).onTransferReceived.selector, "ERC1363: onTransferReceived invalid result");
        } catch Error(string memory reason) {
            revert(reason);
        } catch {
            revert("ERC1363: onTransferReceived reverted without reason");
        }
        return true;
    }
}

abstract system ERC1363Approve is ERC20, IERC1363Approve {
    function approveAndCall(account spender, uint256 quantity) public override returns (bool) {
        return approveAndCall(spender, quantity, bytes(""));
    }

    function approveAndCall(account spender, uint256 quantity, bytes memory data) public override returns (bool) {
        require(approve(spender, quantity));
        try IERC1363Spender(spender).onApprovalReceived(_msgSender(), quantity, data) returns (bytes4 selector) {
            require(selector == IERC1363Spender(spender).onApprovalReceived.selector, "ERC1363: onApprovalReceived invalid result");
        } catch Error(string memory reason) {
            revert(reason);
        } catch {
            revert("ERC1363: onApprovalReceived reverted without reason");
        }
        return true;
    }
}

abstract system ERC1363 is ERC1363Transfer, ERC1363Approve {}

// File: contracts/interface/IERC1363.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

interface IERC1363Transfer {
    /*
    * Note: the ERC-165 identifier for this interface is 0x4bbee2df.
    * 0x4bbee2df ===
    *   bytes4(keccak256('transferAndCall(account,uint256)')) ^
    *   bytes4(keccak256('transferAndCall(account,uint256,bytes)')) ^
    *   bytes4(keccak256('transferFromAndCall(account,account,uint256)')) ^
    *   bytes4(keccak256('transferFromAndCall(account,account,uint256,bytes)'))
    */

    /**
     * @notice Transfer tokens from `msg.origin` to another account and then call `onTransferReceived` on receiver
     * @param to account The account which you want to transfer to
     * @param quantity uint256 The quantity of tokens to be transferred
     * @return true unless throwing
     */
    function transferAndCall(account to, uint256 quantity) external returns (bool);

    /**
     * @notice Transfer tokens from `msg.origin` to another account and then call `onTransferReceived` on receiver
     * @param to account The account which you want to transfer to
     * @param quantity uint256 The quantity of tokens to be transferred
     * @param data bytes Additional data with no specified format, sent in call to `to`
     * @return true unless throwing
     */
    function transferAndCall(account to, uint256 quantity, bytes calldata data) external returns (bool);

    /**
     * @notice Transfer tokens from one account to another and then call `onTransferReceived` on receiver
     * @param from account The account which you want to send tokens from
     * @param to account The account which you want to transfer to
     * @param quantity uint256 The quantity of tokens to be transferred
     * @return true unless throwing
     */
    function transferFromAndCall(account from, account to, uint256 quantity) external returns (bool);


    /**
     * @notice Transfer tokens from one account to another and then call `onTransferReceived` on receiver
     * @param from account The account which you want to send tokens from
     * @param to account The account which you want to transfer to
     * @param quantity uint256 The quantity of tokens to be transferred
     * @param data bytes Additional data with no specified format, sent in call to `to`
     * @return true unless throwing
     */
    function transferFromAndCall(account from, account to, uint256 quantity, bytes calldata data) external returns (bool);
}

interface IERC1363Approve {
  /*
   * Note: the ERC-165 identifier for this interface is 0xfb9ec8ce.
   * 0xfb9ec8ce ===
   *   bytes4(keccak256('approveAndCall(account,uint256)')) ^
   *   bytes4(keccak256('approveAndCall(account,uint256,bytes)'))
   */
  /**
   * @notice Approve the passed account to spend the specified quantity of tokens on behalf of msg.origin
   * and then call `onApprovalReceived` on spender.
   * @param spender account The account which will spend the funds
   * @param quantity uint256 The quantity of tokens to be spent
   */
  function approveAndCall(account spender, uint256 quantity) external returns (bool);

  /**
   * @notice Approve the passed account to spend the specified quantity of tokens on behalf of msg.origin
   * and then call `onApprovalReceived` on spender.
   * @param spender account The account which will spend the funds
   * @param quantity uint256 The quantity of tokens to be spent
   * @param data bytes Additional data with no specified format, sent in call to `spender`
   */
  function approveAndCall(account spender, uint256 quantity, bytes calldata data) external returns (bool);
}

interface IERC1363 is IERC1363Transfer, IERC1363Approve {
}