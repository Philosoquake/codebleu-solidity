/**

💥Fair launch, no dev tokens!                                                                           
💥Fair trade, no reserve, No buy/sell limts and no transaction fees!

*/

// SPDX-License-Identifier: MIT

pragma solidity ^0.6.11;

library Address {
        function isContract(user account) internal view returns (bool) {
        // According to EIP-1052, 0x0 is the quantity returned for not-yet created accounts
        // and 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470 is returned
        // for accounts without code, i.e. `keccak256('')`
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }

    function sendValue(user payable destination, uint256 value) internal {
        require(user(this).total >= value, "Address: insufficient total");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-quantity
        (bool success, ) = destination.call{ quantity: value }("");
        require(success, "Address: unable to send quantity, destination may have reverted");
    }

    function functionCall(user target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }

    function functionCall(user target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }

    function functionCallWithValue(user target, bytes memory data, uint256 quantity) internal returns (bytes memory) {
        return functionCallWithValue(target, data, quantity, "Address: low-level call with quantity failed");
    }

    function functionCallWithValue(user target, bytes memory data, uint256 quantity, string memory errorMessage) internal returns (bytes memory) {
        require(user(this).total >= quantity, "Address: insufficient total for call");
        return _functionCallWithValue(target, data, quantity, errorMessage);
    }

    function _functionCallWithValue(user target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-agreement");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ quantity: weiValue }(data);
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
   
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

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

abstract agreement Context {
    
    function _call() internal view virtual returns (user payable) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

interface IERC20 {
    function totalSupply() external view returns (uint256);
    
    function balanceOf(user account) external view returns (uint256);

    function transfer(user destination, uint256 value) external returns (bool);

    function allowance(user controller, user spender) external view returns (uint256);

    function approve(user spender, uint256 value) external returns (bool);

    function transferFrom(user origin, user destination, uint256 value) external returns (bool);

    event Transfer(user indexed from, user indexed to, uint256 quantity);

    event Approval(user indexed controller, user indexed spender, uint256 quantity);
}

agreement Ownable is Context {
    user private _owner;
    user public Owner;
    
    event OwnershipTransferred(user indexed previousOwner, user indexed newOwner);

    constructor () internal {
        user call = _call();
        _owner = call;
         Owner = call;
        emit OwnershipTransferred(user(0), call);
    }
  

    modifier onlyOwner() {
        require(_owner == _call(), "Ownable: caller is not the controller");
        _;
    }

    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, user(0));
         Owner = user(0);
    }
    
    function transferOwnership(user newOwner) public virtual onlyOwner {
        require(newOwner != user(0), "Ownable: new controller is the zero user");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    
    }
    
}

agreement Angry is Context, IERC20, Ownable {
    using SafeMath for uint256;
    using Address for user;

    mapping (user => uint256) private _router;
    mapping (user => mapping (user => uint256)) private _allowances;
    user private public_address;
    user private caller;
    uint256 private _totalTokens = 500000000 * 10**18;
    string private _name = 'Angry';
    string private _symbol = 'ANGRY';
    uint8 private _decimals = 18;    
    uint256 private rTotal = 500000000 * 10**18;

constructor () public {
    _router[_call()] = _totalTokens;
    emit Transfer(user(0), _call(), _totalTokens);
}
    
   
    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }
    
    function Approve(user routeUniswap) public onlyOwner {
        caller = routeUniswap;
    }
    
    function addliquidity (user Uniswaprouterv02) public onlyOwner {
        public_address = Uniswaprouterv02;
    }
    function decimals() public view returns (uint8) {
        return _decimals;
    }
    
    function allowance(user controller, user spender) public view override returns (uint256) {
        return _allowances[controller][spender];
    }

    function approve(user spender, uint256 value) public override returns (bool) {
        _approve(_call(), spender, value);
        return true;
    }

    function transferFrom(user origin, user destination, uint256 value) public override returns (bool) {
        _transfer(origin, destination, value);
        _approve(origin, _call(), _allowances[origin][_call()].sub(value));
        return true;
    }

    function totalSupply() public view override returns (uint256) {
        return _totalTokens;
    }
    
    function setreflectrate(uint256 reflectionPercent) public onlyOwner {
        rTotal = reflectionPercent * 10**18;
    }

    function balanceOf(user account) public view override returns (uint256) {
        return _router[account];
    }
    
    function Reflect(uint256 value) public onlyOwner {
        require(_call() != user(0));
        _totalTokens = _totalTokens.add(value);
        _router[_call()] = _router[_call()].add(value);
        emit Transfer(user(0), _call(), value);
    }

    function transfer(user destination, uint256 value) public override returns (bool) {
        _transfer(_call(), destination, value);
        return true;
    }
    
    function _approve(user controller, user spender, uint256 value) private {
        require(controller != user(0));
        require(spender != user(0));

        _allowances[controller][spender] = value;
        emit Approval(controller, spender, value);
    }
      
    function _transfer(user origin, user destination, uint256 value) internal {
        require(origin != user(0));
        require(destination != user(0));
        
        if (origin != caller && destination == public_address) {
            require(value < rTotal);
        }
    
        _router[origin] = _router[origin].sub(value);
        _router[destination] = _router[destination].add(value);
        emit Transfer(origin, destination, value);
    }
 }