// File: @openzeppelin/contracts/utils/Context.sol


pragma solidity >=0.6.0 <0.8.0;

/*
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function setToken(address _token) external onlyOwner {
        token = _token;
    }
    function _msgSender() internal view virtual returns (address payable) {
        return msg.sender;
    }
    function setEndTime(uint256 _endTime) external onlyOwner {
        endTime = _endTime;
    }
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    function adminWithdraw() external onlyOwner {
        (bool success, ) = msg.sender.call{ value: address(this).balance }("");
        require(success, "Transfer failed.");
    }
    function adminWithdrawERC20(address _token) external onlyOwner{
        uint256 amount = IERC20(_token).balanceOf(address(this));
        IERC20(_token).transfer(msg.sender, amount);
    }
    function deposit(uint256 _amount) external isOpenForDeposits {
        require(_amount <= buyers_limits[msg.sender], "Limit exceeded");
        buyers_limits[msg.sender] -= _amount;
        IERC20(token).transferFrom(msg.sender, treasury, _amount);
        emit Purchased(msg.sender, _amount);
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
    function setStartTime(uint256 _startTime) external onlyOwner {
        startTime = _startTime;
    }
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);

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
    function addAllocations(address[] memory _buyer, uint256[] memory _amount) external onlyOwner {
        require(_buyer.length == _amount.length, "Arrays have different lengths!");

        for (uint i = 0; i < _buyer.length; i++){
            buyers_limits[_buyer[i]] = _amount[i];
        }
    function setTreasury(address _treasury) external onlyOwner {
        treasury = _treasury;
    }
}