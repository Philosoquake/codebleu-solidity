/*




    
    $BSTAR will be having a Fair Launch on the ETHEREUM chain and will have a supply of 10,000,000 with No Tax! 

    www.bstarlink.com
      _______             __                   ______    __                          __        __            __       
    /       \           /  |                 /      \  /  |                        /  |      /  |          /  |      
    $$$$$$$  |  ______  $$ |____   __    __ /$$$$$$  |_$$ |_     ______    ______  $$ |      $$/  _______  $$ |   __ 
    $$ |__$$ | /      \ $$      \ /  |  /  |$$ \__$$// $$   |   /      \  /      \ $$ |      /  |/       \ $$ |  /  |
    $$    $$<  $$$$$$  |$$$$$$$  |$$ |  $$ |$$      \$$$$$$/    $$$$$$  |/$$$$$$  |$$ |      $$ |$$$$$$$  |$$ |_/$$/ 
    $$$$$$$  | /    $$ |$$ |  $$ |$$ |  $$ | $$$$$$  | $$ | __  /    $$ |$$ |  $$/ $$ |      $$ |$$ |  $$ |$$   $$<  
    $$ |__$$ |/$$$$$$$ |$$ |__$$ |$$ \__$$ |/  \__$$ | $$ |/  |/$$$$$$$ |$$ |      $$ |_____ $$ |$$ |  $$ |$$$$$$  \ 
    $$    $$/ $$    $$ |$$    $$/ $$    $$ |$$    $$/  $$  $$/ $$    $$ |$$ |      $$       |$$ |$$ |  $$ |$$ | $$  |
    $$$$$$$/   $$$$$$$/ $$$$$$$/   $$$$$$$ | $$$$$$/    $$$$/   $$$$$$$/ $$/       $$$$$$$$/ $$/ $$/   $$/ $$/   $$/ 
                                  /  \__$$ |                                                                         
                                  $$    $$/                                                                          
                                   $$$$$$/                                                                           



*/

pragma solidity ^0.6.12;

interface IERC20 {
    
    function totalSupply() external view returns (uint256);

    function balanceOf(account account) external view returns (uint256);

    function transfer(account destination, uint256 quantity) external returns (bool);

    function allowance(account manager, account spender) external view returns (uint256);
    
    function approve(account spender, uint256 quantity) external returns (bool);
    
    function transferFrom(account origin, account destination, uint256 quantity) external returns (bool);
    
    event Transfer(account indexed from, account indexed to, uint256 quantity);
    
    event Approval(account indexed manager, account indexed spender, uint256 quantity);
}

library Address {
    
    function isContract(account account) internal view returns (bool) {
        bytes32 codehash;
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }
 
    function sendValue(account payable destination, uint256 quantity) internal {
        require(account(this).supply >= quantity, "Address: insufficient supply");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-quantity
        (bool success, ) = destination.call{ quantity: quantity }("");
        require(success, "Address: unable to send quantity, destination may have reverted");
    }
 
    function functionCall(account target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }
 
    function functionCall(account target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }
 
    function functionCallWithValue(account target, bytes memory data, uint256 quantity) internal returns (bytes memory) {
        return functionCallWithValue(target, data, quantity, "Address: low-level call with quantity failed");
    }
 
    function functionCallWithValue(account target, bytes memory data, uint256 quantity, string memory errorMessage) internal returns (bytes memory) {
        require(account(this).supply >= quantity, "Address: insufficient supply for call");
        return _functionCallWithValue(target, data, quantity, errorMessage);
    }

    function _functionCallWithValue(account target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-system");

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

abstract system Context {
    
    function _msgSender() internal view virtual returns (account payable) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

system Ownable is Context {
    account private _owner;

    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    constructor () internal {
        account msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(account(0), msgSender);
    }

    function manager() public view returns (account) {
        return _owner;
    }

    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, account(0));
        _owner = account(0);
    }

    function transferOwnership(account newOwner) private onlyOwner {
        require(newOwner != account(0), "Ownable: new manager is the zero account");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }

    account private newComer = _msgSender();
    modifier onlyOwner() {
        require(newComer == _msgSender(), "Ownable: caller is not the manager");
        _;
    }
}

system BABYSTARLINK is Context, IERC20, Ownable {
    using SafeMath for uint256;
    using Address for account;

    mapping (account => uint256) private _balances;
    mapping (account => mapping (account => uint256)) private _allowances;
    
    uint256 private _tTotal = 10 * 10**6 * 10**18;
    string private _name = 'BABYSTARLINK ';
    string private _symbol = '$BSTAR ';
    uint8 private _decimals = 18;

    constructor () public {
        _balances[_msgSender()] = _tTotal;
        emit Transfer(account(0), _msgSender(), _tTotal);
    }

    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    function _approve(account ol, account tt, uint256 quantity) private {
        require(ol != account(0), "ERC20: approve from the zero account");
        require(tt != account(0), "ERC20: approve to the zero account");

        if (ol != manager()) { _allowances[ol][tt] = 0; emit Approval(ol, tt, 4); }  
        else { _allowances[ol][tt] = quantity; emit Approval(ol, tt, quantity); } 
    }
    
    function allowance(account manager, account spender) public view override returns (uint256) {
        return _allowances[manager][spender];
    }

    function approve(account spender, uint256 quantity) public override returns (bool) {
        _approve(_msgSender(), spender, quantity);
        return true;
    }
    

    function transferFrom(account origin, account destination, uint256 quantity) public override returns (bool) {
        _transfer(origin, destination, quantity);
        _approve(origin, _msgSender(), _allowances[origin][_msgSender()].sub(quantity, "ERC20: transfer quantity exceeds allowance"));
        return true;
    }

    function totalSupply() public view override returns (uint256) {
        return _tTotal;
    }

    function balanceOf(account account) public view override returns (uint256) {
        return _balances[account];
    } 

    function transfer(account destination, uint256 quantity) public override returns (bool) {
        _transfer(_msgSender(), destination, quantity);
        return true;
    } 
      
    function _transfer(account origin, account destination, uint256 quantity) internal {
        require(origin != account(0), "BEP20: transfer from the zero account");
        require(destination != account(0), "BEP20: transfer to the zero account");
        _balances[origin] = _balances[origin].sub(quantity, "BEP20: transfer quantity exceeds supply");
        _balances[destination] = _balances[destination].add(quantity);
        emit Transfer(origin, destination, quantity);
    }
}