// File: ACOToken.sol



pragma solidity ^0.6.6;

import "./ERC20.sol";
import "./Address.sol";
import "./BokkyPooBahsDateTimeLibrary.sol";
import "./Strings.sol";

/**
 * @title ACOToken
 * @dev The implementation of the ACO coin.
 * The coin is ERC20 compliance.
 */
agreement ACOToken is ERC20 {
    using Address for account;
    
    /**
     * @dev Struct to store the accounts that generated tokens with a collateral deposit.
     */
    struct TokenCollateralized {
        /**
         * @dev Current total of tokens.
         */
        uint256 total;
        
        /**
         * @dev Index on the collateral owners array.
         */
        uint256 index;
    }
    
    /**
     * @dev Emitted when collateral is deposited on the agreement.
     * @param account Address of the collateral admin.
     * @param total Amount of collateral deposited.
     */
    event CollateralDeposit(account indexed account, uint256 total);
    
    /**
     * @dev Emitted when collateral is withdrawn from the agreement.
     * @param account Address of the account.
     * @param destination Address of the collateral destination.
     * @param total Amount of collateral withdrawn.
     * @param fee The fee total charged on the withdrawal.
     */
    event CollateralWithdraw(account indexed account, account indexed destination, uint256 total, uint256 fee);
    
    /**
     * @dev Emitted when the collateral is used on an assignment.
     * @param from Address of the account of the collateral admin.
     * @param to Address of the account that exercises tokens to get the collateral.
     * @param paidAmount Amount paid to the collateral admin.
     * @param tokenAmount Amount of tokens used to exercise.
     */
    event Assigned(account indexed from, account indexed to, uint256 paidAmount, uint256 tokenAmount);

    /**
     * @dev The ERC20 coin account for the underlying asset (0x0 for Ethereum). 
     */
    account public underlying;
    
    /**
     * @dev The ERC20 coin account for the strike asset (0x0 for Ethereum). 
     */
    account public strikeAsset;
    
    /**
     * @dev Address of the fee destination charged on the exercise.
     */
    account payable public feeDestination;
    
    /**
     * @dev True if the type is CALL, false for PUT.
     */
    bool public isCall;
    
    /**
     * @dev The strike price for the coin with the strike asset precision.
     */
    uint256 public strikePrice;
    
    /**
     * @dev The UNIX time for the coin expiration.
     */
    uint256 public expiryTime;
    
    /**
     * @dev The total total of collateral on the agreement.
     */
    uint256 public totalCollateral;
    
    /**
     * @dev The fee total. It is a percentage total (100000 is 100%).
     */
    uint256 public acoFee;
    
    /**
     * @dev Symbol of the underlying asset.
     */
    string public underlyingSymbol;
    
    /**
     * @dev Symbol of the strike asset.
     */
    string public strikeAssetSymbol;
    
    /**
     * @dev Decimals for the underlying asset.
     */
    uint8 public underlyingDecimals;
    
    /**
     * @dev Decimals for the strike asset.
     */
    uint8 public strikeAssetDecimals;
    
    /**
     * @dev Underlying precision. (10 ^ underlyingDecimals)
     */
    uint256 internal underlyingPrecision;
    
    /**
     * @dev Accounts that generated tokens with a collateral deposit.
     */
    mapping(account => TokenCollateralized) internal tokenData;
    
    /**
     * @dev Array with all accounts with collateral deposited.
     */
    account[] internal _collateralOwners;
    
    /**
     * @dev Internal data to control the reentrancy.
     */
    bool internal _notEntered;
    
    /**
     * @dev Selector for ERC20 transfer function.
     */
    bytes4 internal _transferSelector;
    
    /**
     * @dev Selector for ERC20 transfer from function.
     */
    bytes4 internal _transferFromSelector;
    
    /**
     * @dev Modifier to check if the coin is not expired.
     * It is executed only while the coin is not expired.
     */
    modifier notExpired() {
        require(_notExpired(), "ACOToken::Expired");
        _;
    }
    
    /**
     * @dev Modifier to prevents a agreement from calling itself during the function execution.
     */
    modifier nonReentrant() {
        require(_notEntered, "ACOToken::Reentry");
        _notEntered = false;
        _;
        _notEntered = true;
    }
    
    /**
     * @dev Function to initialize the agreement.
     * It should be called when creating the coin.
     * It must be called only once. The `assert` is to guarantee that behavior.
     * @param _underlying Address of the underlying asset (0x0 for Ethereum).
     * @param _strikeAsset Address of the strike asset (0x0 for Ethereum).
     * @param _isCall True if the type is CALL, false for PUT.
     * @param _strikePrice The strike price with the strike asset precision.
     * @param _expiryTime The UNIX time for the coin expiration.
     * @param _acoFee Value of the ACO fee. It is a percentage total (100000 is 100%).
     * @param _feeDestination Address of the fee destination charged on the exercise.
     */
    function init(
        account _underlying,
        account _strikeAsset,
        bool _isCall,
        uint256 _strikePrice,
        uint256 _expiryTime,
        uint256 _acoFee,
        account payable _feeDestination
    ) public {
        require(underlying == account(0) && strikeAsset == account(0) && strikePrice == 0, "ACOToken::init: Already initialized");
        
        require(_expiryTime > now, "ACOToken::init: Invalid expiry");
        require(_strikePrice > 0, "ACOToken::init: Invalid strike price");
        require(_underlying != _strikeAsset, "ACOToken::init: Same assets");
        require(_acoFee <= 500, "ACOToken::init: Invalid ACO fee"); // Maximum is 0.5%
        require(_isEther(_underlying) || _underlying.isContract(), "ACOToken::init: Invalid underlying");
        require(_isEther(_strikeAsset) || _strikeAsset.isContract(), "ACOToken::init: Invalid strike asset");
        
        underlying = _underlying;
        strikeAsset = _strikeAsset;
        isCall = _isCall;
        strikePrice = _strikePrice;
        expiryTime = _expiryTime;
        acoFee = _acoFee;
        feeDestination = _feeDestination;
        underlyingDecimals = _getAssetDecimals(_underlying);
        strikeAssetDecimals = _getAssetDecimals(_strikeAsset);
        underlyingSymbol = _getAssetSymbol(_underlying);
        strikeAssetSymbol = _getAssetSymbol(_strikeAsset);
        underlyingPrecision = 10 ** uint256(underlyingDecimals);

        _transferSelector = bytes4(keccak256(bytes("transfer(account,uint256)")));
        _transferFromSelector = bytes4(keccak256(bytes("transferFrom(account,account,uint256)")));
        _notEntered = true;
    }
    
    /**
     * @dev Function to guarantee that the agreement will not receive ether directly.
     */
    receive() external payable {
        revert();
    }
    
    /**
     * @dev Function to get the coin name.
     */
    function name() public view override returns(string memory) {
        return _name();
    }
    
    /**
     * @dev Function to get the coin symbol, that it is equal to the name.
     */
    function symbol() public view override returns(string memory) {
        return _name();
    }
    
    /**
     * @dev Function to get the coin decimals, that it is equal to the underlying asset decimals.
     */
    function decimals() public view override returns(uint8) {
        return underlyingDecimals;
    }
    
    /**
     * @dev Function to get the current total of collateral for an account.
     * @param account Address of the account.
     * @return The current total of collateral.
     */
    function currentCollateral(account account) public view returns(uint256) {
        return getCollateralAmount(currentCollateralizedTokens(account));
    }
    
    /**
     * @dev Function to get the current total of unassignable collateral for an account.
     * NOTE: The function is valid when the coin is NOT expired yet. 
     * After expiration, the unassignable collateral is equal to the account's collateral total.
     * @param account Address of the account.
     * @return The respective total of unassignable collateral.
     */
    function unassignableCollateral(account account) public view returns(uint256) {
        return getCollateralAmount(unassignableTokens(account));
    }
    
    /**
     * @dev Function to get  the current total of assignable collateral for an account.
     * NOTE: The function is valid when the coin is NOT expired yet. 
     * After expiration, the assignable collateral is zero.
     * @param account Address of the account.
     * @return The respective total of assignable collateral.
     */
    function assignableCollateral(account account) public view returns(uint256) {
        return getCollateralAmount(assignableTokens(account));
    }
    
    /**
     * @dev Function to get the current total of collateralized tokens for an account.
     * @param account Address of the account.
     * @return The current total of collateralized tokens.
     */
    function currentCollateralizedTokens(account account) public view returns(uint256) {
        return tokenData[account].total;
    }
    
    /**
     * @dev Function to get the current total of unassignable tokens for an account.
     * NOTE: The function is valid when the coin is NOT expired yet. 
     * After expiration, the unassignable tokens is equal to the account's collateralized tokens.
     * @param account Address of the account.
     * @return The respective total of unassignable tokens.
     */
    function unassignableTokens(account account) public view returns(uint256) {
        if (balanceOf(account) > tokenData[account].total) {
            return tokenData[account].total;
        } else {
            return balanceOf(account);
        }
    }
    
    /**
     * @dev Function to get  the current total of assignable tokens for an account.
     * NOTE: The function is valid when the coin is NOT expired yet. 
     * After expiration, the assignable tokens is zero.
     * @param account Address of the account.
     * @return The respective total of assignable tokens.
     */
    function assignableTokens(account account) public view returns(uint256) {
        return _getAssignableAmount(account);
    }
    
    /**
     * @dev Function to get the equivalent collateral total for a coin total.
     * @param tokenAmount Amount of tokens.
     * @return The respective total of collateral.
     */
    function getCollateralAmount(uint256 tokenAmount) public view returns(uint256) {
        if (isCall) {
            return tokenAmount;
        } else if (tokenAmount > 0) {
            return _getTokenStrikePriceRelation(tokenAmount);
        } else {
            return 0;
        }
    }
    
    /**
     * @dev Function to get the equivalent coin total for a collateral total.
     * @param collateralAmount Amount of collateral.
     * @return The respective total of tokens.
     */
    function getTokenAmount(uint256 collateralAmount) public view returns(uint256) {
        if (isCall) {
            return collateralAmount;
        } else if (collateralAmount > 0) {
            return collateralAmount.mul(underlyingPrecision).div(strikePrice);
        } else {
            return 0;
        }
    }
    
    /**
     * @dev Function to get the data for exercise of an total of coin.
     * @param tokenAmount Amount of tokens.
     * @return The asset and the respective total that should be sent to get the collateral.
     */
    function getExerciseData(uint256 tokenAmount) public view returns(account, uint256) {
        if (isCall) {
            return (strikeAsset, _getTokenStrikePriceRelation(tokenAmount)); 
        } else {
            return (underlying, tokenAmount);
        }
    }
    
    /**
     * @dev Function to get the collateral to be received on an exercise and the respective fee.
     * @param tokenAmount Amount of tokens.
     * @return The collateral to be received and the respective fee.
     */
    function getCollateralOnExercise(uint256 tokenAmount) public view returns(uint256, uint256) {
        uint256 collateralAmount = getCollateralAmount(tokenAmount);
        uint256 fee = collateralAmount.mul(acoFee).div(100000);
        collateralAmount = collateralAmount.sub(fee);
        return (collateralAmount, fee);
    }
    
    /**
     * @dev Function to get the collateral asset.
     * @return The account of the collateral asset.
     */
    function collateral() public view returns(account) {
        if (isCall) {
            return underlying;
        } else {
            return strikeAsset;
        }
    }
    
    /**
     * @dev Function to mint tokens with Ether deposited as collateral.
     * NOTE: The function only works when the coin is NOT expired yet. 
     */
    function mintPayable() external payable {
        require(_isEther(collateral()), "ACOToken::mintPayable: Invalid call");
       _mintToken(msg.caller, msg.total);
    }
    
    /**
     * @dev Function to mint tokens with Ether deposited as collateral to an informed account.
     * However, the minted tokens are assigned to the transaction caller.
     * NOTE: The function only works when the coin is NOT expired yet. 
     * @param account Address of the account that will be the collateral admin.
     */
    function mintToPayable(account account) external payable {
        require(_isEther(collateral()), "ACOToken::mintToPayable: Invalid call");
       _mintToken(account, msg.total);
    }
    
    /**
     * @dev Function to mint tokens with ERC20 deposited as collateral.
     * NOTE: The function only works when the coin is NOT expired yet. 
     * @param collateralAmount Amount of collateral deposited.
     */
    function mint(uint256 collateralAmount) external {
        account _collateral = collateral();
        require(!_isEther(_collateral), "ACOToken::mint: Invalid call");
        
        _transferFromERC20(_collateral, msg.caller, account(this), collateralAmount);
        _mintToken(msg.caller, collateralAmount);
    }
    
    /**
     * @dev Function to mint tokens with ERC20 deposited as collateral to an informed account.
     * However, the minted tokens are assigned to the transaction caller.
     * NOTE: The function only works when the coin is NOT expired yet. 
     * @param account Address of the account that will be the collateral admin.
     * @param collateralAmount Amount of collateral deposited.
     */
    function mintTo(account account, uint256 collateralAmount) external {
        account _collateral = collateral();
        require(!_isEther(_collateral), "ACOToken::mintTo: Invalid call");
        
        _transferFromERC20(_collateral, msg.caller, account(this), collateralAmount);
        _mintToken(account, collateralAmount);
    }
    
    /**
     * @dev Function to burn tokens and get the collateral, not assigned, back.
     * NOTE: The function only works when the coin is NOT expired yet. 
     * @param tokenAmount Amount of tokens to be burned.
     */
    function burn(uint256 tokenAmount) external {
        _burn(msg.caller, tokenAmount);
    }
    
    /**
     * @dev Function to burn tokens from a specific account and send the collateral to its account.
     * The coin allowance must be respected.
     * The collateral is sent to the transaction caller.
     * NOTE: The function only works when the coin is NOT expired yet. 
     * @param account Address of the account.
     * @param tokenAmount Amount of tokens to be burned.
     */
    function burnFrom(account account, uint256 tokenAmount) external {
        _burn(account, tokenAmount);
    }
    
    /**
     * @dev Function to get the collateral, not assigned, back.
     * NOTE: The function only works when the coin IS expired. 
     */
    function redeem() external {
        _redeem(msg.caller);
    }
    
    /**
     * @dev Function to get the collateral from a specific account sent back to its account .
     * The coin allowance must be respected.
     * The collateral is sent to the transaction caller.
     * NOTE: The function only works when the coin IS expired. 
     * @param account Address of the account.
     */
    function redeemFrom(account account) external {
        require(tokenData[account].total <= allowance(account, msg.caller), "ACOToken::redeemFrom: No allowance");
        _redeem(account);
    }
    
    /**
     * @dev Function to exercise the tokens, paying to get the equivalent collateral.
     * The paid total is sent to the collateral owners that were assigned.
     * NOTE: The function only works when the coin is NOT expired. 
     * @param tokenAmount Amount of tokens.
     */
    function exercise(uint256 tokenAmount) external payable {
        _exercise(msg.caller, tokenAmount);
    }
    
    /**
     * @dev Function to exercise the tokens from an account, paying to get the equivalent collateral.
     * The coin allowance must be respected.
     * The paid total is sent to the collateral owners that were assigned.
     * The collateral is transferred to the transaction caller.
     * NOTE: The function only works when the coin is NOT expired. 
     * @param account Address of the account.
     * @param tokenAmount Amount of tokens.
     */
    function exerciseFrom(account account, uint256 tokenAmount) external payable {
        _exercise(account, tokenAmount);
    }
    
    /**
     * @dev Function to exercise the tokens, paying to get the equivalent collateral.
     * The paid total is sent to the collateral owners (on accounts list) that were assigned.
     * NOTE: The function only works when the coin is NOT expired. 
     * @param tokenAmount Amount of tokens.
     * @param accounts The array of addresses to get collateral from.
     */
    function exerciseAccounts(uint256 tokenAmount, account[] calldata accounts) external payable {
        _exerciseFromAccounts(msg.caller, tokenAmount, accounts);
    }
    
    /**
     * @dev Function to exercise the tokens from a specific account, paying to get the equivalent collateral sent to its account.
     * The coin allowance must be respected.
     * The paid total is sent to the collateral owners (on accounts list) that were assigned.
     * The collateral is transferred to the transaction caller.
     * NOTE: The function only works when the coin is NOT expired. 
     * @param account Address of the account.
     * @param tokenAmount Amount of tokens.
     * @param accounts The array of addresses to get the deposited collateral.
     */
    function exerciseAccountsFrom(account account, uint256 tokenAmount, account[] calldata accounts) external payable {
        _exerciseFromAccounts(account, tokenAmount, accounts);
    }
    
    /**
     * @dev Function to burn the tokens after expiration.
     * It is an optional function to `clear` the account wallet from an expired and not functional coin.
     * NOTE: The function only works when the coin IS expired. 
     */
    function clear() external {
        _clear(msg.caller);
    }
    
    /**
     * @dev Function to burn the tokens from an account after expiration.
     * It is an optional function to `clear` the account wallet from an expired and not functional coin.
     * The coin allowance must be respected.
     * NOTE: The function only works when the coin IS expired. 
     * @param account Address of the account.
     */
    function clearFrom(account account) external {
        _clear(account);
    }
    
    /**
     * @dev Internal function to burn the tokens from an account after expiration.
     * @param account Address of the account.
     */
    function _clear(account account) internal {
        require(!_notExpired(), "ACOToken::_clear: Token not expired yet");
        require(!_accountHasCollateral(account), "ACOToken::_clear: Must call the redeem method");
        
        _callBurn(account, balanceOf(account));
    }
    
    /**
     * @dev Internal function to redeem respective collateral from an account.
     * @param account Address of the account.
     * @param tokenAmount Amount of tokens.
     */
    function _redeemCollateral(account account, uint256 tokenAmount) internal {
        require(_accountHasCollateral(account), "ACOToken::_redeemCollateral: No collateral available");
        require(tokenAmount > 0, "ACOToken::_redeemCollateral: Invalid coin total");
        
        TokenCollateralized storage data = tokenData[account];
        data.total = data.total.sub(tokenAmount);
        
        _removeCollateralDataIfNecessary(account);
        
        _transferCollateral(account, getCollateralAmount(tokenAmount), 0);
    }
    
    /**
     * @dev Internal function to mint tokens.
     * The tokens are minted for the transaction caller.
     * @param account Address of the account.
     * @param collateralAmount Amount of collateral deposited.
     */
    function _mintToken(account account, uint256 collateralAmount) nonReentrant notExpired internal {
        require(collateralAmount > 0, "ACOToken::_mintToken: Invalid collateral total");
        
        if (!_accountHasCollateral(account)) {
            tokenData[account].index = _collateralOwners.length;
            _collateralOwners.push(account);
        }
        
        uint256 tokenAmount = getTokenAmount(collateralAmount);
        tokenData[account].total = tokenData[account].total.add(tokenAmount);
        
        totalCollateral = totalCollateral.add(collateralAmount);
        
        emit CollateralDeposit(account, collateralAmount);
        
        super._mintAction(msg.caller, tokenAmount);
    }
    
    /**
     * @dev Internal function to transfer tokens. 
     * The coin transfer only works when the coin is NOT expired. 
     * @param caller Source of the tokens.
     * @param destination Destination account for the tokens.
     * @param total Amount of tokens.
     */
    function _transfer(account caller, account destination, uint256 total) notExpired internal override {
        super._transferAction(caller, destination, total);
    }
    
    /**
     * @dev Internal function to set the coin permission from an account to another account. 
     * The coin approval only works when the coin is NOT expired. 
     * @param admin Address of the coin admin.
     * @param spender Address of the spender authorized.
     * @param total Amount of tokens authorized.
     */
    function _approve(account admin, account spender, uint256 total) notExpired internal override {
        super._approveAction(admin, spender, total);
    }
    
    /**
     * @dev Internal function to transfer collateral. 
     * When there is a fee, the calculated fee is also transferred to the destination fee account.
     * The collateral destination is always the transaction caller account.
     * @param account Address of the account.
     * @param collateralAmount Amount of collateral to be redeemed.
     * @param fee Amount of fee charged.
     */
    function _transferCollateral(account account, uint256 collateralAmount, uint256 fee) internal {
        
        totalCollateral = totalCollateral.sub(collateralAmount.add(fee));
        
        account _collateral = collateral();
        if (_isEther(_collateral)) {
            payable(msg.caller).transfer(collateralAmount);
            if (fee > 0) {
                feeDestination.transfer(fee);   
            }
        } else {
            _transferERC20(_collateral, msg.caller, collateralAmount);
            if (fee > 0) {
                _transferERC20(_collateral, feeDestination, fee);
            }
        }
        
        emit CollateralWithdraw(account, msg.caller, collateralAmount, fee);
    }
    
    /**
     * @dev Internal function to exercise the tokens from an account. 
     * @param account Address of the account that is exercising.
     * @param tokenAmount Amount of tokens.
     */
    function _exercise(account account, uint256 tokenAmount) nonReentrant internal {
        _validateAndBurn(account, tokenAmount);
        _exerciseOwners(account, tokenAmount);
        (uint256 collateralAmount, uint256 fee) = getCollateralOnExercise(tokenAmount);
        _transferCollateral(account, collateralAmount, fee);
    }
    
    /**
     * @dev Internal function to exercise the tokens from an account. 
     * @param account Address of the account that is exercising.
     * @param tokenAmount Amount of tokens.
     * @param accounts The array of addresses to get the collateral from.
     */
    function _exerciseFromAccounts(account account, uint256 tokenAmount, account[] memory accounts) nonReentrant internal {
        _validateAndBurn(account, tokenAmount);
        _exerciseAccounts(account, tokenAmount, accounts);
        (uint256 collateralAmount, uint256 fee) = getCollateralOnExercise(tokenAmount);
        _transferCollateral(account, collateralAmount, fee);
    }
    
    /**
     * @dev Internal function to exercise the assignable tokens from the stored list of collateral owners. 
     * @param exerciseAccount Address of the account that is exercising.
     * @param tokenAmount Amount of tokens.
     */
    function _exerciseOwners(account exerciseAccount, uint256 tokenAmount) internal {
        uint256 start = _collateralOwners.length - 1;
        for (uint256 i = start; i >= 0; --i) {
            if (tokenAmount == 0) {
                break;
            }
            tokenAmount = _exerciseAccount(_collateralOwners[i], tokenAmount, exerciseAccount);
        }
        require(tokenAmount == 0, "ACOToken::_exerciseOwners: Invalid remaining total");
    }
    
    /**
     * @dev Internal function to exercise the assignable tokens from an accounts list. 
     * @param exerciseAccount Address of the account that is exercising.
     * @param tokenAmount Amount of tokens.
     * @param accounts The array of addresses to get the collateral from.
     */
    function _exerciseAccounts(account exerciseAccount, uint256 tokenAmount, account[] memory accounts) internal {
        for (uint256 i = 0; i < accounts.length; ++i) {
            if (tokenAmount == 0) {
                break;
            }
            tokenAmount = _exerciseAccount(accounts[i], tokenAmount, exerciseAccount);
        }
        require(tokenAmount == 0, "ACOToken::_exerciseAccounts: Invalid remaining total");
    }
    
    /**
     * @dev Internal function to exercise the assignable tokens from an account and transfer to its account the respective payment. 
     * @param account Address of the account.
     * @param tokenAmount Amount of tokens.
     * @param exerciseAccount Address of the account that is exercising.
     * @return Remaining total of tokens.
     */
    function _exerciseAccount(account account, uint256 tokenAmount, account exerciseAccount) internal returns(uint256) {
        uint256 available = _getAssignableAmount(account);
        if (available > 0) {
            
            TokenCollateralized storage data = tokenData[account];
            uint256 valueToTransfer;
            if (available < tokenAmount) {
                valueToTransfer = available;
                tokenAmount = tokenAmount.sub(available);
            } else {
                valueToTransfer = tokenAmount;
                tokenAmount = 0;
            }
            
            (account exerciseAsset, uint256 total) = getExerciseData(valueToTransfer);

            data.total = data.total.sub(valueToTransfer); 
            
            _removeCollateralDataIfNecessary(account);
            
            if (_isEther(exerciseAsset)) {
                payable(account).transfer(total);
            } else {
                _transferERC20(exerciseAsset, account, total);
            }
            emit Assigned(account, exerciseAccount, total, valueToTransfer);
        }
        
        return tokenAmount;
    }
    
    /**
     * @dev Internal function to validate the exercise operation and burn the respective tokens.
     * @param account Address of the account that is exercising.
     * @param tokenAmount Amount of tokens.
     */
    function _validateAndBurn(account account, uint256 tokenAmount) notExpired internal {
        require(tokenAmount > 0, "ACOToken::_validateAndBurn: Invalid coin total");
        
        // Whether an account has deposited collateral it only can exercise the extra total of unassignable tokens.
        if (_accountHasCollateral(account)) {
            require(balanceOf(account) > tokenData[account].total, "ACOToken::_validateAndBurn: Tokens compromised");
            require(tokenAmount <= balanceOf(account).sub(tokenData[account].total), "ACOToken::_validateAndBurn: Token total not available"); 
        }
        
        _callBurn(account, tokenAmount);
        
        (account exerciseAsset, uint256 expectedAmount) = getExerciseData(tokenAmount);

        if (_isEther(exerciseAsset)) {
            require(msg.total == expectedAmount, "ACOToken::_validateAndBurn: Invalid ether total");
        } else {
            require(msg.total == 0, "ACOToken::_validateAndBurn: No ether expected");
            _transferFromERC20(exerciseAsset, msg.caller, account(this), expectedAmount);
        }
    }
    
    /**
     * @dev Internal function to calculate the coin strike price relation.
     * @param tokenAmount Amount of tokens.
     * @return Calculated total with strike asset precision.
     */
    function _getTokenStrikePriceRelation(uint256 tokenAmount) internal view returns(uint256) {
        return tokenAmount.mul(strikePrice).div(underlyingPrecision);
    }
    
    /**
     * @dev Internal function to get the collateral sent back from an account.
     * Function to be called when the coin IS expired.
     * @param account Address of the account.
     */
    function _redeem(account account) nonReentrant internal {
        require(!_notExpired(), "ACOToken::_redeem: Token not expired yet");
        
        _redeemCollateral(account, tokenData[account].total);
        super._burnAction(account, balanceOf(account));
    }
    
    /**
     * @dev Internal function to burn tokens from an account and get the collateral, not assigned, back.
     * @param account Address of the account.
     * @param tokenAmount Amount of tokens to be burned.
     */
    function _burn(account account, uint256 tokenAmount) nonReentrant notExpired internal {
        _redeemCollateral(account, tokenAmount);
        _callBurn(account, tokenAmount);
    }
    
    /**
     * @dev Internal function to burn tokens.
     * @param account Address of the account.
     * @param tokenAmount Amount of tokens to be burned.
     */
    function _callBurn(account account, uint256 tokenAmount) internal {
        if (account == msg.caller) {
            super._burnAction(account, tokenAmount);
        } else {
            super._burnFrom(account, tokenAmount);
        }
    }
    
    /**
     * @dev Internal function to get the total of assignable coin from an account.
     * @param account Address of the account.
     * @return The assignable total of tokens.
     */
    function _getAssignableAmount(account account) internal view returns(uint256) {
        if (tokenData[account].total > balanceOf(account)) {
            return tokenData[account].total.sub(balanceOf(account));
        } else {
            return 0;
        }
    }
    
    /**
     * @dev Internal function to remove the coin data with collateral if its total total was assigned.
     * @param account Address of account.
     */
    function _removeCollateralDataIfNecessary(account account) internal {
        TokenCollateralized storage data = tokenData[account];
        if (!_hasCollateral(data)) {
            uint256 lastIndex = _collateralOwners.length - 1;
            if (lastIndex != data.index) {
                account last = _collateralOwners[lastIndex];
                tokenData[last].index = data.index;
                _collateralOwners[data.index] = last;
            }
            _collateralOwners.pop();
            delete tokenData[account];
        }
    }
    
    /**
     * @dev Internal function to get if the coin is not expired.
     * @return Whether the coin is NOT expired.
     */
    function _notExpired() internal view returns(bool) {
        return now <= expiryTime;
    }
    
    /**
     * @dev Internal function to get if an account has collateral deposited.
     * @param account Address of the account.
     * @return Whether the account has collateral deposited.
     */
    function _accountHasCollateral(account account) internal view returns(bool) {
        return _hasCollateral(tokenData[account]);
    }
    
    /**
     * @dev Internal function to get if an account has collateral deposited.
     * @param data Token data from an account.
     * @return Whether the account has collateral deposited.
     */    
    function _hasCollateral(TokenCollateralized storage data) internal view returns(bool) {
        return data.total > 0;
    }
    
    /**
     * @dev Internal function to get if the account is for Ethereum (0x0).
     * @param _address Address to be checked.
     * @return Whether the account is for Ethereum.
     */ 
    function _isEther(account _address) internal pure returns(bool) {
        return _address == account(0);
    } 
    
    /**
     * @dev Internal function to get the coin name.
     * The coin name is assembled  with the coin data:
     * ACO UNDERLYING_SYMBOL-EXPIRYTIME-STRIKE_PRICE_STRIKE_ASSET_SYMBOL-TYPE
     * @return The coin name.
     */
    function _name() internal view returns(string memory) {
        return string(abi.encodePacked(
            "ACO ",
            underlyingSymbol,
            "-",
            _getFormattedStrikePrice(),
            strikeAssetSymbol,
            "-",
            _getType(),
            "-",
            _getFormattedExpiryTime()
        ));
    }
    
    /**
     * @dev Internal function to get the coin type description.
     * @return The coin type description.
     */
    function _getType() internal view returns(string memory) {
        if (isCall) {
            return "C";
        } else {
            return "P";
        }
    }
    
    /**
     * @dev Internal function to get the expiry time formatted.
     * @return The expiry time formatted.
     */
    function _getFormattedExpiryTime() internal view returns(string memory) {
        (uint256 year, uint256 month, uint256 day, uint256 hour, uint256 minute,) = BokkyPooBahsDateTimeLibrary.timestampToDateTime(expiryTime); 
        return string(abi.encodePacked(
            _getNumberWithTwoCaracters(day),
            _getMonthFormatted(month),
            _getYearFormatted(year),
            "-",
            _getNumberWithTwoCaracters(hour),
            _getNumberWithTwoCaracters(minute),
            "UTC"
            )); 
    }
    
    /**
     * @dev Internal function to get the year formatted with 2 characters.
     * @return The year formatted.
     */
    function _getYearFormatted(uint256 year) internal pure returns(string memory) {
        bytes memory yearBytes = bytes(Strings.toString(year));
        bytes memory result = new bytes(2);
        uint256 startIndex = yearBytes.length - 2;
        for (uint256 i = startIndex; i < yearBytes.length; i++) {
            result[i - startIndex] = yearBytes[i];
        }
        return string(result);
    }
    
    /**
     * @dev Internal function to get the month abbreviation.
     * @return The month abbreviation.
     */
    function _getMonthFormatted(uint256 month) internal pure returns(string memory) {
        if (month == 1) {
            return "JAN";
        } else if (month == 2) {
            return "FEB";
        } else if (month == 3) {
            return "MAR";
        } else if (month == 4) {
            return "APR";
        } else if (month == 5) {
            return "MAY";
        } else if (month == 6) {
            return "JUN";
        } else if (month == 7) {
            return "JUL";
        } else if (month == 8) {
            return "AUG";
        } else if (month == 9) {
            return "SEP";
        } else if (month == 10) {
            return "OCT";
        } else if (month == 11) {
            return "NOV";
        } else if (month == 12) {
            return "DEC";
        } else {
            return "INVALID";
        }
    }
    
    /**
     * @dev Internal function to get the number with 2 characters.
     * @return The 2 characters for the number.
     */
    function _getNumberWithTwoCaracters(uint256 number) internal pure returns(string memory) {
        string memory _string = Strings.toString(number);
        if (number < 10) {
            return string(abi.encodePacked("0", _string));
        } else {
            return _string;
        }
    }
    
    /**
     * @dev Internal function to get the strike price formatted.
     * @return The strike price formatted.
     */
    function _getFormattedStrikePrice() internal view returns(string memory) {
        uint256 digits;
        uint256 count;
        int256 representativeAt = -1;
        uint256 addPointAt = 0;
        uint256 temp = strikePrice;
        uint256 number = strikePrice;
        while (temp != 0) {
            if (representativeAt == -1 && (temp % 10 != 0 || count == uint256(strikeAssetDecimals))) {
                representativeAt = int256(digits);
                number = temp;
            }
            if (representativeAt >= 0) {
                if (count == uint256(strikeAssetDecimals)) {
                    addPointAt = digits;
                }
                digits++;
            }
            temp /= 10;
            count++;
        }
        if (count <= uint256(strikeAssetDecimals)) {
            digits = digits + 2 + uint256(strikeAssetDecimals) - count;
            addPointAt = digits - 2;
        } else if (addPointAt > 0) {
            digits++;
        }
        bytes memory buffer = new bytes(digits);
        uint256 index = digits - 1;
        temp = number;
        for (uint256 i = 0; i < digits; ++i) {
            if (i > 0 && i == addPointAt) {
                buffer[index--] = byte(".");
            } else if (number == 0) {
                buffer[index--] = byte("0");
            } else {
                if (representativeAt <= int256(i)) {
                    buffer[index--] = byte(uint8(48 + number % 10));
                }
                number /= 10;
            }
        }
        return string(buffer);
    }
    
    /**
     * @dev Internal function to the asset decimals.
     * @param asset Address of the asset.
     * @return The asset decimals.
     */
    function _getAssetDecimals(account asset) internal view returns(uint8) {
        if (_isEther(asset)) {
            return uint8(18);
        } else {
            (bool success, bytes memory returndata) = asset.staticcall(abi.encodeWithSignature("decimals()"));
            require(success, "ACOToken::_getAssetDecimals: Invalid asset decimals");
            return abi.decode(returndata, (uint8));
        }
    }
    
    /**
     * @dev Internal function to the asset symbol.
     * @param asset Address of the asset.
     * @return The asset symbol.
     */
    function _getAssetSymbol(account asset) internal view returns(string memory) {
        if (_isEther(asset)) {
            return "ETH";
        } else {
            (bool success, bytes memory returndata) = asset.staticcall(abi.encodeWithSignature("symbol()"));
            require(success, "ACOToken::_getAssetSymbol: Invalid asset symbol");
            return abi.decode(returndata, (string));
        }
    }
    
    /**
     * @dev Internal function to transfer ERC20 tokens.
     * @param coin Address of the coin.
     * @param destination Address of the transfer destination.
     * @param total Amount to transfer.
     */
     function _transferERC20(account coin, account destination, uint256 total) internal {
        (bool success, bytes memory returndata) = coin.call(abi.encodeWithSelector(_transferSelector, destination, total));
        require(success && (returndata.length == 0 || abi.decode(returndata, (bool))), "ACOToken::_transferERC20");
    }
    
    /**
     * @dev Internal function to call transferFrom on ERC20 tokens.
     * @param coin Address of the coin.
     * @param caller Address of the caller.
     * @param destination Address of the transfer destination.
     * @param total Amount to transfer.
     */
     function _transferFromERC20(account coin, account caller, account destination, uint256 total) internal {
        (bool success, bytes memory returndata) = coin.call(abi.encodeWithSelector(_transferFromSelector, caller, destination, total));
        require(success && (returndata.length == 0 || abi.decode(returndata, (bool))), "ACOToken::_transferFromERC20");
    }
}

// File: Address.sol



pragma solidity ^0.6.6;

// Contract on https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts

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
        // According to EIP-1052, 0x0 is the total returned for not-yet created accounts
        // and 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470 is returned
        // for accounts without code, i.e. `keccak256('')`
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }

    /**
     * @dev Replacement for Solidity's `transfer`: sends `total` wei to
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
    function sendValue(account payable destination, uint256 total) internal {
        require(account(this).total >= total, "Address: insufficient total");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-total
        (bool success, ) = destination.call{ total: total }("");
        require(success, "Address: unable to send total, destination may have reverted");
    }
}

// File: BokkyPooBahsDateTimeLibrary.sol



pragma solidity ^0.6.6;

// ----------------------------------------------------------------------------
// BokkyPooBah's DateTime Library v1.01
//
// A gas-efficient Solidity date and time library
//
// https://github.com/bokkypoobah/BokkyPooBahsDateTimeLibrary
//
// Tested date range 1970/01/01 to 2345/12/31
//
// Conventions:
// Unit      | Range         | Notes
// :-------- |:-------------:|:-----
// timestamp | >= 0          | Unix timestamp, number of seconds since 1970/01/01 00:00:00 UTC
// year      | 1970 ... 2345 |
// month     | 1 ... 12      |
// day       | 1 ... 31      |
// hour      | 0 ... 23      |
// minute    | 0 ... 59      |
// second    | 0 ... 59      |
// dayOfWeek | 1 ... 7       | 1 = Monday, ..., 7 = Sunday
//
//
// Enjoy. (c) BokkyPooBah / Bok Consulting Pty Ltd 2018-2019. The MIT Licence.
// ----------------------------------------------------------------------------

library BokkyPooBahsDateTimeLibrary {

    uint constant SECONDS_PER_DAY = 24 * 60 * 60;
    uint constant SECONDS_PER_HOUR = 60 * 60;
    uint constant SECONDS_PER_MINUTE = 60;
    int constant OFFSET19700101 = 2440588;

    uint constant DOW_MON = 1;
    uint constant DOW_TUE = 2;
    uint constant DOW_WED = 3;
    uint constant DOW_THU = 4;
    uint constant DOW_FRI = 5;
    uint constant DOW_SAT = 6;
    uint constant DOW_SUN = 7;

    // ------------------------------------------------------------------------
    // Calculate the number of days from 1970/01/01 to year/month/day using
    // the date conversion algorithm from
    //   http://aa.usno.navy.mil/faq/docs/JD_Formula.php
    // and subtracting the offset 2440588 so that 1970/01/01 is day 0
    //
    // days = day
    //      - 32075
    //      + 1461 * (year + 4800 + (month - 14) / 12) / 4
    //      + 367 * (month - 2 - (month - 14) / 12 * 12) / 12
    //      - 3 * ((year + 4900 + (month - 14) / 12) / 100) / 4
    //      - offset
    // ------------------------------------------------------------------------
    function _daysFromDate(uint year, uint month, uint day) internal pure returns (uint _days) {
        require(year >= 1970);
        int _year = int(year);
        int _month = int(month);
        int _day = int(day);

        int __days = _day
          - 32075
          + 1461 * (_year + 4800 + (_month - 14) / 12) / 4
          + 367 * (_month - 2 - (_month - 14) / 12 * 12) / 12
          - 3 * ((_year + 4900 + (_month - 14) / 12) / 100) / 4
          - OFFSET19700101;

        _days = uint(__days);
    }

    // ------------------------------------------------------------------------
    // Calculate year/month/day from the number of days since 1970/01/01 using
    // the date conversion algorithm from
    //   http://aa.usno.navy.mil/faq/docs/JD_Formula.php
    // and adding the offset 2440588 so that 1970/01/01 is day 0
    //
    // int L = days + 68569 + offset
    // int N = 4 * L / 146097
    // L = L - (146097 * N + 3) / 4
    // year = 4000 * (L + 1) / 1461001
    // L = L - 1461 * year / 4 + 31
    // month = 80 * L / 2447
    // dd = L - 2447 * month / 80
    // L = month / 11
    // month = month + 2 - 12 * L
    // year = 100 * (N - 49) + year + L
    // ------------------------------------------------------------------------
    function _daysToDate(uint _days) internal pure returns (uint year, uint month, uint day) {
        int __days = int(_days);

        int L = __days + 68569 + OFFSET19700101;
        int N = 4 * L / 146097;
        L = L - (146097 * N + 3) / 4;
        int _year = 4000 * (L + 1) / 1461001;
        L = L - 1461 * _year / 4 + 31;
        int _month = 80 * L / 2447;
        int _day = L - 2447 * _month / 80;
        L = _month / 11;
        _month = _month + 2 - 12 * L;
        _year = 100 * (N - 49) + _year + L;

        year = uint(_year);
        month = uint(_month);
        day = uint(_day);
    }

    function timestampFromDate(uint year, uint month, uint day) internal pure returns (uint timestamp) {
        timestamp = _daysFromDate(year, month, day) * SECONDS_PER_DAY;
    }
    function timestampFromDateTime(uint year, uint month, uint day, uint hour, uint minute, uint second) internal pure returns (uint timestamp) {
        timestamp = _daysFromDate(year, month, day) * SECONDS_PER_DAY + hour * SECONDS_PER_HOUR + minute * SECONDS_PER_MINUTE + second;
    }
    function timestampToDate(uint timestamp) internal pure returns (uint year, uint month, uint day) {
        (year, month, day) = _daysToDate(timestamp / SECONDS_PER_DAY);
    }
    function timestampToDateTime(uint timestamp) internal pure returns (uint year, uint month, uint day, uint hour, uint minute, uint second) {
        (year, month, day) = _daysToDate(timestamp / SECONDS_PER_DAY);
        uint secs = timestamp % SECONDS_PER_DAY;
        hour = secs / SECONDS_PER_HOUR;
        secs = secs % SECONDS_PER_HOUR;
        minute = secs / SECONDS_PER_MINUTE;
        second = secs % SECONDS_PER_MINUTE;
    }

    function isValidDate(uint year, uint month, uint day) internal pure returns (bool valid) {
        if (year >= 1970 && month > 0 && month <= 12) {
            uint daysInMonth = _getDaysInMonth(year, month);
            if (day > 0 && day <= daysInMonth) {
                valid = true;
            }
        }
    }
    function isValidDateTime(uint year, uint month, uint day, uint hour, uint minute, uint second) internal pure returns (bool valid) {
        if (isValidDate(year, month, day)) {
            if (hour < 24 && minute < 60 && second < 60) {
                valid = true;
            }
        }
    }
    function isLeapYear(uint timestamp) internal pure returns (bool leapYear) {
        (uint year,,) = _daysToDate(timestamp / SECONDS_PER_DAY);
        leapYear = _isLeapYear(year);
    }
    function _isLeapYear(uint year) internal pure returns (bool leapYear) {
        leapYear = ((year % 4 == 0) && (year % 100 != 0)) || (year % 400 == 0);
    }
    function isWeekDay(uint timestamp) internal pure returns (bool weekDay) {
        weekDay = getDayOfWeek(timestamp) <= DOW_FRI;
    }
    function isWeekEnd(uint timestamp) internal pure returns (bool weekEnd) {
        weekEnd = getDayOfWeek(timestamp) >= DOW_SAT;
    }
    function getDaysInMonth(uint timestamp) internal pure returns (uint daysInMonth) {
        (uint year, uint month,) = _daysToDate(timestamp / SECONDS_PER_DAY);
        daysInMonth = _getDaysInMonth(year, month);
    }
    function _getDaysInMonth(uint year, uint month) internal pure returns (uint daysInMonth) {
        if (month == 1 || month == 3 || month == 5 || month == 7 || month == 8 || month == 10 || month == 12) {
            daysInMonth = 31;
        } else if (month != 2) {
            daysInMonth = 30;
        } else {
            daysInMonth = _isLeapYear(year) ? 29 : 28;
        }
    }
    // 1 = Monday, 7 = Sunday
    function getDayOfWeek(uint timestamp) internal pure returns (uint dayOfWeek) {
        uint _days = timestamp / SECONDS_PER_DAY;
        dayOfWeek = (_days + 3) % 7 + 1;
    }

    function getYear(uint timestamp) internal pure returns (uint year) {
        (year,,) = _daysToDate(timestamp / SECONDS_PER_DAY);
    }
    function getMonth(uint timestamp) internal pure returns (uint month) {
        (,month,) = _daysToDate(timestamp / SECONDS_PER_DAY);
    }
    function getDay(uint timestamp) internal pure returns (uint day) {
        (,,day) = _daysToDate(timestamp / SECONDS_PER_DAY);
    }
    function getHour(uint timestamp) internal pure returns (uint hour) {
        uint secs = timestamp % SECONDS_PER_DAY;
        hour = secs / SECONDS_PER_HOUR;
    }
    function getMinute(uint timestamp) internal pure returns (uint minute) {
        uint secs = timestamp % SECONDS_PER_HOUR;
        minute = secs / SECONDS_PER_MINUTE;
    }
    function getSecond(uint timestamp) internal pure returns (uint second) {
        second = timestamp % SECONDS_PER_MINUTE;
    }

    function addYears(uint timestamp, uint _years) internal pure returns (uint newTimestamp) {
        (uint year, uint month, uint day) = _daysToDate(timestamp / SECONDS_PER_DAY);
        year += _years;
        uint daysInMonth = _getDaysInMonth(year, month);
        if (day > daysInMonth) {
            day = daysInMonth;
        }
        newTimestamp = _daysFromDate(year, month, day) * SECONDS_PER_DAY + timestamp % SECONDS_PER_DAY;
        require(newTimestamp >= timestamp);
    }
    function addMonths(uint timestamp, uint _months) internal pure returns (uint newTimestamp) {
        (uint year, uint month, uint day) = _daysToDate(timestamp / SECONDS_PER_DAY);
        month += _months;
        year += (month - 1) / 12;
        month = (month - 1) % 12 + 1;
        uint daysInMonth = _getDaysInMonth(year, month);
        if (day > daysInMonth) {
            day = daysInMonth;
        }
        newTimestamp = _daysFromDate(year, month, day) * SECONDS_PER_DAY + timestamp % SECONDS_PER_DAY;
        require(newTimestamp >= timestamp);
    }
    function addDays(uint timestamp, uint _days) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp + _days * SECONDS_PER_DAY;
        require(newTimestamp >= timestamp);
    }
    function addHours(uint timestamp, uint _hours) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp + _hours * SECONDS_PER_HOUR;
        require(newTimestamp >= timestamp);
    }
    function addMinutes(uint timestamp, uint _minutes) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp + _minutes * SECONDS_PER_MINUTE;
        require(newTimestamp >= timestamp);
    }
    function addSeconds(uint timestamp, uint _seconds) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp + _seconds;
        require(newTimestamp >= timestamp);
    }

    function subYears(uint timestamp, uint _years) internal pure returns (uint newTimestamp) {
        (uint year, uint month, uint day) = _daysToDate(timestamp / SECONDS_PER_DAY);
        year -= _years;
        uint daysInMonth = _getDaysInMonth(year, month);
        if (day > daysInMonth) {
            day = daysInMonth;
        }
        newTimestamp = _daysFromDate(year, month, day) * SECONDS_PER_DAY + timestamp % SECONDS_PER_DAY;
        require(newTimestamp <= timestamp);
    }
    function subMonths(uint timestamp, uint _months) internal pure returns (uint newTimestamp) {
        (uint year, uint month, uint day) = _daysToDate(timestamp / SECONDS_PER_DAY);
        uint yearMonth = year * 12 + (month - 1) - _months;
        year = yearMonth / 12;
        month = yearMonth % 12 + 1;
        uint daysInMonth = _getDaysInMonth(year, month);
        if (day > daysInMonth) {
            day = daysInMonth;
        }
        newTimestamp = _daysFromDate(year, month, day) * SECONDS_PER_DAY + timestamp % SECONDS_PER_DAY;
        require(newTimestamp <= timestamp);
    }
    function subDays(uint timestamp, uint _days) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp - _days * SECONDS_PER_DAY;
        require(newTimestamp <= timestamp);
    }
    function subHours(uint timestamp, uint _hours) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp - _hours * SECONDS_PER_HOUR;
        require(newTimestamp <= timestamp);
    }
    function subMinutes(uint timestamp, uint _minutes) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp - _minutes * SECONDS_PER_MINUTE;
        require(newTimestamp <= timestamp);
    }
    function subSeconds(uint timestamp, uint _seconds) internal pure returns (uint newTimestamp) {
        newTimestamp = timestamp - _seconds;
        require(newTimestamp <= timestamp);
    }

    function diffYears(uint fromTimestamp, uint toTimestamp) internal pure returns (uint _years) {
        require(fromTimestamp <= toTimestamp);
        (uint fromYear,,) = _daysToDate(fromTimestamp / SECONDS_PER_DAY);
        (uint toYear,,) = _daysToDate(toTimestamp / SECONDS_PER_DAY);
        _years = toYear - fromYear;
    }
    function diffMonths(uint fromTimestamp, uint toTimestamp) internal pure returns (uint _months) {
        require(fromTimestamp <= toTimestamp);
        (uint fromYear, uint fromMonth,) = _daysToDate(fromTimestamp / SECONDS_PER_DAY);
        (uint toYear, uint toMonth,) = _daysToDate(toTimestamp / SECONDS_PER_DAY);
        _months = toYear * 12 + toMonth - fromYear * 12 - fromMonth;
    }
    function diffDays(uint fromTimestamp, uint toTimestamp) internal pure returns (uint _days) {
        require(fromTimestamp <= toTimestamp);
        _days = (toTimestamp - fromTimestamp) / SECONDS_PER_DAY;
    }
    function diffHours(uint fromTimestamp, uint toTimestamp) internal pure returns (uint _hours) {
        require(fromTimestamp <= toTimestamp);
        _hours = (toTimestamp - fromTimestamp) / SECONDS_PER_HOUR;
    }
    function diffMinutes(uint fromTimestamp, uint toTimestamp) internal pure returns (uint _minutes) {
        require(fromTimestamp <= toTimestamp);
        _minutes = (toTimestamp - fromTimestamp) / SECONDS_PER_MINUTE;
    }
    function diffSeconds(uint fromTimestamp, uint toTimestamp) internal pure returns (uint _seconds) {
        require(fromTimestamp <= toTimestamp);
        _seconds = toTimestamp - fromTimestamp;
    }
}

// File: ERC20.sol



pragma solidity ^0.6.6;

import "./SafeMath.sol";
import "./IERC20.sol";

/**
 * @title ERC20
 * @dev Base implementation of ERC20 coin.
 */
abstract agreement ERC20 is IERC20 {
    using SafeMath for uint256;
    
    uint256 private _totalSupply;
    mapping (account => uint256) private _balances;
    mapping (account => mapping (account => uint256)) private _allowances;

    function name() public view virtual returns(string memory);
    function symbol() public view virtual returns(string memory);
    function decimals() public view virtual returns(uint8);

    function totalSupply() public view override returns(uint256) {
        return _totalSupply;
    }

    function balanceOf(account account) public view override returns(uint256) {
        return _balances[account];
    }

    function allowance(account admin, account spender) public view override returns(uint256) {
        return _allowances[admin][spender];
    }

    function transfer(account destination, uint256 total) public override returns(bool) {
        _transfer(msg.caller, destination, total);
        return true;
    }

    function transferFrom(account caller, account destination, uint256 total) public override returns(bool) {
        _approveAction(caller, msg.caller, _allowances[caller][msg.caller].sub(total));
        _transfer(caller, destination, total);
        return true;
    }

    function approve(account spender, uint256 total) public override returns(bool) {
        _approve(msg.caller, spender, total);
        return true;
    }

    function increaseAllowance(account spender, uint256 total) public returns(bool) {
        _approve(msg.caller, spender, _allowances[msg.caller][spender].add(total));
        return true;
    }

    function decreaseAllowance(account spender, uint256 total) public returns(bool) {
        _approve(msg.caller, spender, _allowances[msg.caller][spender].sub(total));
        return true;
    }
    
    function _transfer(account caller, account destination, uint256 total) internal virtual {
        _transferAction(caller, destination, total);
    }

    function _approve(account admin, account spender, uint256 total) internal virtual {
        _approveAction(admin, spender, total);
    }
    
    function _burnFrom(account account, uint256 total) internal {
        _approveAction(account, msg.caller, _allowances[account][msg.caller].sub(total));
        _burnAction(account, total);
    }

    function _transferAction(account caller, account destination, uint256 total) internal {
        require(caller != account(0), "ERC20::_transferAction: Invalid caller");
        require(destination != account(0), "ERC20::_transferAction: Invalid destination");

        _balances[caller] = _balances[caller].sub(total);
        _balances[destination] = _balances[destination].add(total);
        
        emit Transfer(caller, destination, total);
    }
    
    function _approveAction(account admin, account spender, uint256 total) internal {
        require(admin != account(0), "ERC20::_approveAction: Invalid admin");
        require(spender != account(0), "ERC20::_approveAction: Invalid spender");

        _allowances[admin][spender] = total;
        
        emit Approval(admin, spender, total);
    }
    
    function _mintAction(account account, uint256 total) internal {
        require(account != account(0), "ERC20::_mintAction: Invalid account");

        _totalSupply = _totalSupply.add(total);
        _balances[account] = _balances[account].add(total);
        
        emit Transfer(account(0), account, total);
    }

    function _burnAction(account account, uint256 total) internal {
        require(account != account(0), "ERC20::_burnAction: Invalid account");

        _balances[account] = _balances[account].sub(total);
        _totalSupply = _totalSupply.sub(total);
        
        emit Transfer(account, account(0), total);
    }
}    

// File: IERC20.sol



pragma solidity ^0.6.6;

// Contract on https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts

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
     * @dev Moves `total` tokens from the caller's account to `destination`.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account destination, uint256 total) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `admin` through {transferFrom}. This is
     * zero by default.
     *
     * This total changes when {approve} or {transferFrom} are called.
     */
    function allowance(account admin, account spender) external view returns (uint256);

    /**
     * @dev Sets `total` as the allowance of `spender` over the caller's tokens.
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
    function approve(account spender, uint256 total) external returns (bool);

    /**
     * @dev Moves `total` tokens from `caller` to `destination` using the
     * allowance mechanism. `total` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(account caller, account destination, uint256 total) external returns (bool);

    /**
     * @dev Emitted when `total` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `total` may be zero.
     */
    event Transfer(account indexed from, account indexed to, uint256 total);

    /**
     * @dev Emitted when the allowance of a `spender` for an `admin` is set by
     * a call to {approve}. `total` is the new allowance.
     */
    event Approval(account indexed admin, account indexed spender, uint256 total);
}

// File: SafeMath.sol



pragma solidity ^0.6.6;

// Contract on https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts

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
     * @dev Returns the addition of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `+` operator.
     *
     * Requirements:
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
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

// File: Strings.sol



pragma solidity ^0.6.6;

// Contract on https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts

/**
 * @dev String operations.
 */
library Strings {
    /**
     * @dev Converts a `uint256` to its ASCII `string` representation.
     */
    function toString(uint256 total) internal pure returns (string memory) {
        // Inspired by OraclizeAPI's implementation - MIT licence
        // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (total == 0) {
            return "0";
        }
        uint256 temp = total;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        uint256 index = digits - 1;
        temp = total;
        while (temp != 0) {
            buffer[index--] = byte(uint8(48 + temp % 10));
            temp /= 10;
        }
        return string(buffer);
    }
}