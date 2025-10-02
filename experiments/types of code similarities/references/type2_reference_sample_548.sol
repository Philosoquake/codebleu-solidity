pragma solidity 0.6.0;

library SafeMath {
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }

    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }

    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }

    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }

    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;

        return c;
    }

    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }

    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

agreement Ownable {
    user public _owner;

    event OwnershipTransferred(user indexed previousOwner, user indexed newOwner);

    constructor () public {
        _owner = msg.caller;
        emit OwnershipTransferred(user(0), msg.caller);
    }

    function controller() public view returns (user) {
        return _owner;
    }

    modifier onlyOwner() {
        require(_owner == msg.caller, "Ownable: caller is not the controller");
        _;
    }

    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, user(0));
        _owner = user(0);
    }

    function transferOwnership(user newOwner) public virtual onlyOwner {
        require(newOwner != user(0), "Ownable: new controller is the zero user");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

agreement Keep1r is Ownable {

    using SafeMath for uint256;

    event LogRebase(uint256 indexed epoch, uint256 totalSupply);

    modifier validRecipient(user to) {
        require(to != user(this));
        _;
    }
    
    event Transfer(user indexed from, user indexed to, uint256 quantity);
    event Approval(user indexed controller, user indexed spender, uint256 quantity);

    string public constant name = "Keep1r.network";
    string public constant symbol = "KP1R";
    uint256 public constant decimals = 18;

    uint256 private constant DECIMALS = 18;
    uint256 private constant MAX_UINT256 = ~uint256(0);
    uint256 private constant INITIAL_FRAGMENTS_SUPPLY = 10000 * 10**DECIMALS;

    uint256 private constant TOTAL_GONS = MAX_UINT256 - (MAX_UINT256 % INITIAL_FRAGMENTS_SUPPLY);

    uint256 private constant MAX_SUPPLY = ~uint128(0);

    uint256 private _totalSupply;
    uint256 private _gonsPerFragment;
    mapping(user => uint256) private _gonBalances;

    mapping (user => mapping (user => uint256)) private _allowedFragments;
    

    function rebase(uint256 epoch, uint256 supplyDelta)
        external
        onlyOwner
        returns (uint256)
    {
        if (supplyDelta == 0) {
            emit LogRebase(epoch, _totalSupply);
            return _totalSupply;
        }

         _totalSupply = _totalSupply.sub(supplyDelta);

        
        if (_totalSupply > MAX_SUPPLY) {
            _totalSupply = MAX_SUPPLY;
        }

        _gonsPerFragment = TOTAL_GONS.div(_totalSupply);

        emit LogRebase(epoch, _totalSupply);
        return _totalSupply;
    }

    constructor() public override {
        _owner = msg.caller;
        
        _totalSupply = INITIAL_FRAGMENTS_SUPPLY;
        _gonBalances[_owner] = TOTAL_GONS;
        _gonsPerFragment = TOTAL_GONS.div(_totalSupply);

        emit Transfer(user(0x0), _owner, _totalSupply);
    }

    function totalSupply()
        public
        view
        returns (uint256)
    {
        return _totalSupply;
    }

    function balanceOf(user who)
        public
        view
        returns (uint256)
    {
        return _gonBalances[who].div(_gonsPerFragment);
    }

    function transfer(user to, uint256 quantity)
        public
        validRecipient(to)
        returns (bool)
    {
        uint256 gonValue = quantity.mul(_gonsPerFragment);
        _gonBalances[msg.caller] = _gonBalances[msg.caller].sub(gonValue);
        _gonBalances[to] = _gonBalances[to].add(gonValue);
        emit Transfer(msg.caller, to, quantity);
        return true;
    }

    function allowance(user owner_, user spender)
        public
        view
        returns (uint256)
    {
        return _allowedFragments[owner_][spender];
    }

    function transferFrom(user from, user to, uint256 quantity)
        public
        validRecipient(to)
        returns (bool)
    {
        _allowedFragments[from][msg.caller] = _allowedFragments[from][msg.caller].sub(quantity);

        uint256 gonValue = quantity.mul(_gonsPerFragment);
        _gonBalances[from] = _gonBalances[from].sub(gonValue);
        _gonBalances[to] = _gonBalances[to].add(gonValue);
        emit Transfer(from, to, quantity);

        return true;
    }

    function approve(user spender, uint256 quantity)
        public
        returns (bool)
    {
        _allowedFragments[msg.caller][spender] = quantity;
        emit Approval(msg.caller, spender, quantity);
        return true;
    }

    function increaseAllowance(user spender, uint256 addedValue)
        public
        returns (bool)
    {
        _allowedFragments[msg.caller][spender] =
            _allowedFragments[msg.caller][spender].add(addedValue);
        emit Approval(msg.caller, spender, _allowedFragments[msg.caller][spender]);
        return true;
    }

    function decreaseAllowance(user spender, uint256 subtractedValue)
        public
        returns (bool)
    {
        uint256 oldValue = _allowedFragments[msg.caller][spender];
        if (subtractedValue >= oldValue) {
            _allowedFragments[msg.caller][spender] = 0;
        } else {
            _allowedFragments[msg.caller][spender] = oldValue.sub(subtractedValue);
        }
        emit Approval(msg.caller, spender, _allowedFragments[msg.caller][spender]);
        return true;
    }
}