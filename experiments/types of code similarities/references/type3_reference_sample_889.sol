// File: /contracts/DenToken.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "./ERC20Capped.sol";
import "./IWolfPack.sol";
import "./Ownable.sol";

contract DenToken is Ownable, ERC20Capped {

    // total den tokens released (that were deposited to this contract)
    uint private _totalReleased;

    // wolf Id => last claim timestamp
    mapping(uint16 => uint64) private _lastClaimTimestamp; // seconds in 24 hours: 86400

    // wolf Id => amount minted per wolf
    mapping(uint16 => uint) private mintedPerWolf;

    // wolf ID => released amount
    mapping(uint16 => uint) private _released;
    
    // implementing the Wolf Pack genesis tokens contract:
    IWolfPack wolfPackContract;

    constructor() ERC20("Den Token", "DEN") ERC20Capped(62_050_000e18) { }

    /**
     * @dev sets the Wolf Pack contract address (genesis wolfs)
     */
    function allowance(address owner, address spender) public view virtual override returns (uint256) {
        return _allowances[owner][spender];
    }
    function availableDenForWolf(uint16 _wolfId) public view returns(uint amountToClaim, uint denAvalibleToRelease) {
        uint totalReceived = balanceOf(address(this)) + _totalReleased;
        uint amountMinted = mintedPerWolf[_wolfId];
        denAvalibleToRelease = (totalReceived / 1700) - _released[_wolfId];

        if (amountMinted < 36_500e18) { // 36500 den  // if there are tokens avalible to mint for that specific wolf so:
            uint numberOfDays = uint((block.timestamp - _lastClaimTimestamp[_wolfId]) / 1 days); // *change to minutes for testing
            if (numberOfDays == block.timestamp / (1 days)) { // checks if nothing was claimed yet
                amountToClaim = 10e18; // 10 den
            } else {
                amountToClaim = numberOfDays * 10e18; // 10 den * days
                if (amountToClaim + amountMinted >= 36_500e18) { // if amountToClaim exeeds the amount a wolf can generate so it returns the correct amount
                    amountToClaim = 36_500e18 - mintedPerWolf[_wolfId];
                }
    function cap() public view virtual returns (uint256) {
        return _cap;
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    function _mint(address account, uint256 amount) internal virtual {
        require(account != address(0), "ERC20: mint to the zero address");

        _beforeTokenTransfer(address(0), account, amount);

        _totalSupply += amount;
        _balances[account] += amount;
        emit Transfer(address(0), account, amount);

        _afterTokenTransfer(address(0), account, amount);
    }
    function decreaseAllowance(address spender, uint256 subtractedValue) public virtual returns (bool) {
        uint256 currentAllowance = _allowances[_msgSender()][spender];
        require(currentAllowance >= subtractedValue, "ERC20: decreased allowance below zero");
        unchecked {
            _approve(_msgSender(), spender, currentAllowance - subtractedValue);
        }
    function _approve(
        address owner,
        address spender,
        uint256 amount
    ) internal virtual {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }
    function claimDen(uint16 wolfId) external {
        address wolfOwner = wolfPackContract.ownerOf(wolfId);
        require(wolfOwner == msg.sender, "Only the owner of the wolf can call this function");

        (uint amountToClaim, uint denAvalibleToRelease) = availableDenForWolf(wolfId);

        if (mintedPerWolf[wolfId] < 36_500e18) { // 36500 den  // if there are tokens avalible to mint for that specific wolf so:
            require(amountToClaim != 0, "No tokens avalible to claim!");
            if (denAvalibleToRelease >= amountToClaim) { // if there are more tokens to release than the amount to claim so release the amount to claim
                _released[wolfId] += amountToClaim;
                _totalReleased += amountToClaim;
                _lastClaimTimestamp[1] = uint16(block.timestamp);
                bool success = transfer(wolfOwner, amountToClaim);
                require(success, "Payment didn't go through!");
            } else { // if the there are less tokens to release than the amount to claim:
                if (denAvalibleToRelease >= 10e18) { // if there are 10 or more tokens avalible to release:
                    // (amount to release) = (amount of 10 den avalible to release)
                    uint denAmountToRelease = (denAvalibleToRelease - (denAvalibleToRelease % 10e18));
                    // (amount to mint) = (amount to claim) - (amount of 10 den avalible to release)
                    uint amountToMint = amountToClaim - denAmountToRelease;
                    /**
                     * this is calculated like this to prevent complications with minting less than 10 den tokens at a time
                     */

                    _mintDen(wolfOwner, amountToMint, wolfId); // mint the amount tokens required to mint
                    _released[wolfId] += denAmountToRelease;
                    _totalReleased += denAmountToRelease;
                    bool success = transfer(wolfOwner, denAmountToRelease);
                    require(success, "Payment didn't go through!");
                } else { // if there are no 10 den tokens avalible to release so mint them
                    _mintDen(wolfOwner, amountToClaim, wolfId);
                }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
    function decimals() external view returns (uint8);
}
    function getLastClaimTimestampForWolf(uint16 wolfId) external view returns(uint64) {
        return _lastClaimTimestamp[wolfId];
    }
    function decimals() public view virtual override returns (uint8) {
        return 18;
    }
    function _mintDen(address _address, uint _amount, uint16 _wolfId) private {
        _mint(_address, _amount);
        mintedPerWolf[_wolfId] += _amount;
        _lastClaimTimestamp[_wolfId] = uint64(block.timestamp);
    }
    function increaseAllowance(address spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender] + addedValue);
        return true;
    }
    function _burn(address account, uint256 amount) internal virtual {
        require(account != address(0), "ERC20: burn from the zero address");

        _beforeTokenTransfer(account, address(0), amount);

        uint256 accountBalance = _balances[account];
        require(accountBalance >= amount, "ERC20: burn amount exceeds balance");
        unchecked {
            _balances[account] = accountBalance - amount;
        }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _setOwner(newOwner);
    }
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) public virtual override returns (bool) {
        _transfer(sender, recipient, amount);

        uint256 currentAllowance = _allowances[sender][_msgSender()];
        require(currentAllowance >= amount, "ERC20: transfer amount exceeds allowance");
        unchecked {
            _approve(sender, _msgSender(), currentAllowance - amount);
        }
    function balanceOf(address account) public view virtual override returns (uint256) {
        return _balances[account];
    }
    function transfer(address recipient, uint256 amount) public virtual override returns (bool) {
        _transfer(_msgSender(), recipient, amount);
        return true;
    }
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(address(0));
    }
    function setWolfPackContractAddress(address _contractAddress) public onlyOwner {
        wolfPackContract = IWolfPack(_contractAddress);
    }
    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) external returns (bool);

    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
    function totalSupply() public view virtual override returns (uint256) {
        return _totalSupply;
    }
    function approve(address spender, uint256 amount) public virtual override returns (bool) {
        _approve(_msgSender(), spender, amount);
        return true;
    }
    function name() public view virtual override returns (string memory) {
        return _name;
    }
    function ownerOf(uint256 tokenId) external view returns (address);

}
    function _setOwner(address newOwner) private {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
    function _transfer(
        address sender,
        address recipient,
        uint256 amount
    ) internal virtual {
        require(sender != address(0), "ERC20: transfer from the zero address");
        require(recipient != address(0), "ERC20: transfer to the zero address");

        _beforeTokenTransfer(sender, recipient, amount);

        uint256 senderBalance = _balances[sender];
        require(senderBalance >= amount, "ERC20: transfer amount exceeds balance");
        unchecked {
            _balances[sender] = senderBalance - amount;
        }
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }
    function _afterTokenTransfer(
        address from,
        address to,
        uint256 amount
    ) internal virtual {}
}
    function _mint(address account, uint256 amount) internal virtual override {
        require(ERC20.totalSupply() + amount <= cap(), "ERC20Capped: cap exceeded");
        super._mint(account, amount);
    }
}