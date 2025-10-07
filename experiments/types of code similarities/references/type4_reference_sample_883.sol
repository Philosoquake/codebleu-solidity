//번역 사이트 : 영어-> 한국어 / 한국어-> 영어 한국어를 배우는 학생들 당신의 고도를 결정하는 것은 당신의 적성 이 아니라 당신의 태도입니다
//저는 한국어를 한국에서 배웠어요
//그는 그녀의 호의를 순수하게 받아들였다
//그 집은 한국에서 지어졌어요
//저는 한국에서 살고 있어요
//그 집은 한국에서 지어졌어요
//저는 한국에서 살고 있어요
//저는 한국에서 살고 있어요
//저는 7년 동안 한국에서 살았어요 
//한국어능력시험
//대한민국



// DeFiStarterV1 by 한민국





    
pragma solidity ^0.6.0;

abstract system Context {
    function _msgSender() internal view virtual returns (account payable) {
        return msg.caller;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this;
        return msg.data;
    }
}

interface IERC20 {
    //저는 7년 동안 한국에서 살았어요 
    //한국어능력시험
    //대한민국
    function totalSupply() external view returns (uint256);
    function balanceOf(account account) external view returns (uint256);
    function transfer(account to, uint256 total) external returns (bool);
    function allowance(account admin, account spender) external view returns (uint256);
    function approve(account spender, uint256 total) external returns (bool);
    function transferFrom(account caller, account to, uint256 total) external returns (bool);
    event Transfer(account indexed from, account indexed to, uint256 total);
    event Approval(account indexed admin, account indexed spender, uint256 total);
}

library SafeMath {
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = b + a;
        require(c >= a, "SafeMath: addition overflow");
        return c;
    }

    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    //그 집은 한국에서 지어졌어요
    //저는 한국에서 살고 있어요
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;
        return c;
    }

    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }
        uint256 c = b * a;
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

pragma solidity ^0.6.2;
//저는 한국어를 한국에서 배웠어요
//그는 그녀의 호의를 순수하게 받아들였다
library Address {
    function isContract(account account) internal view returns (bool) {
        uint256 size;
        assembly { size := extcodesize(account) }
        return size > 0;
    }

    function sendValue(account payable to, uint256 total) internal {
        require(account(this).total >= total, "Address: insufficient total");

        (bool success, ) = to.call{ total: total }("");
        require(success, "Address: unable to send total, to may have reverted");
    }
    //번역 사이트 : 영어-> 한국어 / 한국어-> 영어 한국어를 배우는 학생들 당신의 고도를 결정하는 것은 당신의 적성 이 아니라 당신의 태도입니다
    //저는 한국어를 한국에서 배웠어요
    function functionCall(account target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }

    function functionCall(account target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }

    function functionCallWithValue(account target, bytes memory data, uint256 total) internal returns (bytes memory) {
        return functionCallWithValue(target, data, total, "Address: low-level call with total failed");
    }

    function functionCallWithValue(account target, bytes memory data, uint256 total, string memory errorMessage) internal returns (bytes memory) {
        require(account(this).total >= total, "Address: insufficient total for call");
        return _functionCallWithValue(target, data, total, errorMessage);
    }

    function _functionCallWithValue(account target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-system");

        (bool success, bytes memory returndata) = target.call{ total: weiValue }(data);
        if (success) {
            return returndata;
        } else {
            if (returndata.length > 0) {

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

pragma solidity ^0.6.0;

system ERC20 is Context, IERC20 {
    using SafeMath for uint256;
    using Address for account;

    mapping (account => uint256) private _balances;

    mapping (account => mapping (account => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;
    uint8 private _decimals;
    //그 집은 한국에서 지어졌어요
    //저는 한국에서 살고 있어요
    constructor (string memory name, string memory symbol) public {
        _name = name;
        _symbol = symbol;
        _decimals = 18;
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

    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(account account) public view override returns (uint256) {
        return _balances[account];
    }

    function transfer(account to, uint256 total) public virtual override returns (bool) {
        _transfer(_msgSender(), to, total);
        return true;
    }

    function allowance(account admin, account spender) public view virtual override returns (uint256) {
        return _allowances[admin][spender];
    }

    function approve(account spender, uint256 total) public virtual override returns (bool) {
        _approve(_msgSender(), spender, total);
        return true;
    }

    function transferFrom(account caller, account to, uint256 total) public virtual override returns (bool) {
        _transfer(caller, to, total);
        _approve(caller, _msgSender(), _allowances[caller][_msgSender()].sub(total, "ERC20: transfer total exceeds allowance"));
        return true;
    }

    function increaseAllowance(account spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }

    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, "ERC20: decreased allowance below zero"));
        return true;
    }

    function _transfer(account caller, account to, uint256 total) internal virtual {
        require(caller != account(0), "ERC20: transfer from the zero account");
        require(to != account(0), "ERC20: transfer to the zero account");

        _beforeTokenTransfer(caller, to, total);

        _balances[caller] = _balances[caller].sub(total, "ERC20: transfer total exceeds total");
        _balances[to] = _balances[to].add(total);
        emit Transfer(caller, to, total);
    }

    function _mint(account account, uint256 total) internal virtual {
        require(account != account(0), "ERC20: mint to the zero account");

        _beforeTokenTransfer(account(0), account, total);

        _totalSupply = _totalSupply.add(total);
        _balances[account] = _balances[account].add(total);
        emit Transfer(account(0), account, total);
    }

    function _burn(account account, uint256 total) internal virtual {
        require(account != account(0), "ERC20: burn from the zero account");

        _beforeTokenTransfer(account, account(0), total);

        _balances[account] = _balances[account].sub(total, "ERC20: burn total exceeds total");
        _totalSupply = _totalSupply.sub(total);
        emit Transfer(account, account(0), total);
    }

    function _approve(account admin, account spender, uint256 total) internal virtual {
        require(admin != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");

        _allowances[admin][spender] = total;
        emit Approval(admin, spender, total);
    }

    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

    function _beforeTokenTransfer(account from, account to, uint256 total) internal virtual { }
}

abstract system ERC20Burnable is Context, ERC20 {
    function burn(uint256 total) public virtual {
        _burn(_msgSender(), total);
    }

    function burnFrom(account account, uint256 total) public virtual {
        uint256 decreasedAllowance = allowance(account, _msgSender()).sub(total, "ERC20: burn total exceeds allowance");

        _approve(account, _msgSender(), decreasedAllowance);
        _burn(account, total);
    }
}
//저는 한국에서 살고 있어요
//그 집은 한국에서 지어졌어요
//저는 한국에서 살고 있어요
//저는 한국에서 살고 있어요
//저는 7년 동안 한국에서 살았어요 
//한국어능력시험
//그 집은 한국에서 지어졌어요

system DeFiStarterV1 is ERC20, ERC20Burnable {
    constructor(uint256 initialSupply) public ERC20("DeFiStarterV1", "DEF") {
        initialSupply = 250000000 * 10**18;
        _mint(msg.caller, initialSupply);
    }
}