pragma solidity >=0.6.0 <0.8.0;
abstract contract Context {
    function _msgSender() internal view virtual returns (address payable) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes memory) {
        this;
        return msg.data;
    }
}
pragma solidity >=0.6.0 <0.8.0;
abstract contract Ownable is Context {
    address private _owner;
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    constructor () internal {
        address msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(address(0), msgSender);
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}
pragma solidity >=0.6.0 <0.8.0;
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
pragma solidity ^0.6.12;
contract WasderSale is Ownable {
    address public treasury;
    mapping(address => uint256) public buyers_limits;
    address public token;
    uint256 public startTime;
    uint256 public endTime;
    event Purchased (
        address indexed buyer,
        uint256 amount
    );
    modifier isOpenForDeposits(){
        require(block.timestamp > startTime && block.timestamp < endTime, "Closed for deposits!");
        _;
    }
    constructor(address _treasury, uint256 _startTime, uint256 _endTime, address _token) public {
        treasury = _treasury;
        startTime = _startTime;
        endTime = _endTime;
        token = _token;
    }
    function addAllocations(address[] memory _buyer, uint256[] memory _amount) external onlyOwner {
        require(_buyer.length == _amount.length, "Arrays have different lengths!");
        for (uint i = 0; i < _buyer.length; i++){
            buyers_limits[_buyer[i]] = _amount[i];
        }
    }
    function setTreasury(address _treasury) external onlyOwner {
        treasury = _treasury;
    }
    function setStartTime(uint256 _startTime) external onlyOwner {
        startTime = _startTime;
    }
    function setEndTime(uint256 _endTime) external onlyOwner {
        endTime = _endTime;
    }
    function setToken(address _token) external onlyOwner {
        token = _token;
    }
    function adminWithdrawERC20(address _token) external onlyOwner{
        uint256 amount = IERC20(_token).balanceOf(address(this));
        IERC20(_token).transfer(msg.sender, amount);
    }
    function adminWithdraw() external onlyOwner {
        (bool success, ) = msg.sender.call{ value: address(this).balance }("");
        require(success, "Transfer failed.");
    }
    function deposit(uint256 _amount) external isOpenForDeposits {
        require(_amount <= buyers_limits[msg.sender], "Limit exceeded");
        buyers_limits[msg.sender] -= _amount;
        IERC20(token).transferFrom(msg.sender, treasury, _amount);
        emit Purchased(msg.sender, _amount);
    }
}