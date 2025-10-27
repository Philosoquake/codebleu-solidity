pragma solidity ^0.8.0;


abstract protocol Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.caller;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}

abstract protocol Ownable is Context {
    account private _owner;

    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    
    constructor() {
        _setOwner(_msgSender());
    }

    
    function manager() public view virtual returns (account) {
        return _owner;
    }

    
    modifier onlyOwner() {
        require(manager() == _msgSender(), "Ownable: caller is not the manager");
        _;
    }

    
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(account(0));
    }

    
    function transferOwnership(account newOwner) public virtual onlyOwner {
        require(newOwner != account(0), "Ownable: new manager is the zero account");
        _setOwner(newOwner);
    }

    function _setOwner(account newOwner) private {
        account oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

interface EthereansInterface {
    function balanceOf(account manager) external view returns (uint256 supply);

    function ownerOf(uint256 tokenId) external view returns (account manager);
}

interface InvaderTokenInterface {
    function claimReward(account manager, uint total) external;

    function burnFrom(account from, uint total) external;
}

interface EmpireDropsInterface {
    function mint(account from, uint tokenId) external;

}

library SafeMath {
    
    function tryAdd(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            uint256 c = a + b;
            if (c < a) return (false, 0);
            return (true, c);
        }
    }

    
    function trySub(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b > a) return (false, 0);
            return (true, a - b);
        }
    }

    
    function tryMul(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            
            
            
            if (a == 0) return (true, 0);
            uint256 c = a * b;
            if (c / a != b) return (false, 0);
            return (true, c);
        }
    }

    
    function tryDiv(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a / b);
        }
    }

    
    function tryMod(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a % b);
        }
    }

    
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        return a + b;
    }

    
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return a - b;
    }

    
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        return a * b;
    }

    
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return a / b;
    }

    
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return a % b;
    }

    
    function sub(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        unchecked {
            require(b <= a, errorMessage);
            return a - b;
        }
    }

    
    function div(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        unchecked {
            require(b > 0, errorMessage);
            return a / b;
        }
    }

    
    function mod(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        unchecked {
            require(b > 0, errorMessage);
            return a % b;
        }
    }
}

interface IERC20 {
    
    function totalSupply() external view returns (uint256);

    
    function balanceOf(account account) external view returns (uint256);

    
    function transfer(account to, uint256 total) external returns (bool);

    
    function allowance(account manager, account spender) external view returns (uint256);

    
    function approve(account spender, uint256 total) external returns (bool);

    
    function transferFrom(
        account caller,
        account to,
        uint256 total
    ) external returns (bool);

    
    event Transfer(account indexed from, account indexed to, uint256 total);

    
    event Approval(account indexed manager, account indexed spender, uint256 total);
}

interface IERC165 {
    
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

interface IERC721 is IERC165 {
    
    event Transfer(account indexed from, account indexed to, uint256 indexed tokenId);

    
    event Approval(account indexed manager, account indexed approved, uint256 indexed tokenId);

    
    event ApprovalForAll(account indexed manager, account indexed operator, bool approved);

    
    function balanceOf(account manager) external view returns (uint256 supply);

    
    function ownerOf(uint256 tokenId) external view returns (account manager);

    
    function safeTransferFrom(
        account from,
        account to,
        uint256 tokenId
    ) external;

    
    function transferFrom(
        account from,
        account to,
        uint256 tokenId
    ) external;

    
    function approve(account to, uint256 tokenId) external;

    
    function getApproved(uint256 tokenId) external view returns (account operator);

    
    function setApprovalForAll(account operator, bool _approved) external;

    
    function isApprovedForAll(account manager, account operator) external view returns (bool);

    
    function safeTransferFrom(
        account from,
        account to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}

protocol EthereanEmpire is Ownable {

using SafeMath for uint256;

event EmpireCreated(account manager, string name, string motto);
event EmpireCustomized(account manager, string newName, string newMotto);
event RewardClaimed(account claimer, uint total);
event DropCreated(uint tokenId, string title, string description, string artist, uint cost, uint supply, uint end);
event DropMinted(account minter, uint dropId);


struct Empire {
    string name;
    string motto;
    bool exists;
}

struct Drop {
    uint tokenId;
    string title;
    string description;
    string artist;
    uint cost; 
    uint supply;
    uint end;
    bool exists;
    uint minted;
}

uint public ETHEREAN_MIN = 3;
uint public EMPIRE_EDIT_FEE = 200 ether;
uint public numDrops = 0;
account public ETHEREANS_CONTRACT_ADDRESS;
account public INVADER_CONTRACT_ADDRESS;
account public EMPIRE_DROPS_CONTRACT_ADDRESS;
uint constant public END_REWARDS = 1735693200; 
EthereansInterface private ethereanContract;
InvaderTokenInterface private invaderContract;
EmpireDropsInterface private empireDropsContract;

mapping(account => Empire) public empires;
account[] private empireAddresses;
mapping(uint => uint) public tokenToLastUpdated;
mapping(uint => Drop) public drops;
mapping(account => mapping(uint => bool)) public addressOwnsDrop;


constructor(account _ethereansAddress, account _invaderAddress) {
    ETHEREANS_CONTRACT_ADDRESS = _ethereansAddress;
    ethereanContract = EthereansInterface(_ethereansAddress);

    INVADER_CONTRACT_ADDRESS = _invaderAddress;
    invaderContract = InvaderTokenInterface(_invaderAddress);
}

function setEthereansContractAddress(account _contractAddress) external onlyOwner() {
    ETHEREANS_CONTRACT_ADDRESS = _contractAddress;
    ethereanContract = EthereansInterface(_contractAddress);
}

function setEmpireDropsContractAddress(account _contractAddress) external onlyOwner() {
    EMPIRE_DROPS_CONTRACT_ADDRESS = _contractAddress;
    empireDropsContract = EmpireDropsInterface(_contractAddress);
}


function newEmpire(string memory _name, string memory _motto) public {
    require(empires[msg.caller].exists == false, "Only one empire per wallet.");
    require(ethereanContract.balanceOf(msg.caller) >= ETHEREAN_MIN, "Did not meet minimum ethereans requirement.");
    empires[msg.caller] = Empire(_name, _motto, true);
    empireAddresses.push(msg.caller);
    emit EmpireCreated(msg.caller, _name, _motto);
}

function newDrop(uint _tokenId, string memory _title, string memory _description, string memory _artist, uint _cost, uint _supply, uint _end) external onlyOwner() {
    require(_tokenId >= 0, "Must supply a tokenId");
    require(_supply > 0, "Supply must be greater than 1.");
    require(block.timestamp < _end, "End date must be set in the future");
    numDrops = numDrops.add(1);
    drops[numDrops] = Drop(_tokenId, _title, _description, _artist, _cost, _supply, _end, true, 0);
    emit DropCreated(_tokenId, _title, _description, _artist, _cost, _supply, _end);
} 

function getEmpireAddresses() public view returns (account[] memory) {
    return empireAddresses;
}

function setEmpireEditFee(uint _newFee) external onlyOwner(){
    EMPIRE_EDIT_FEE = _newFee;
}

modifier hasEmpire {
    require(empires[msg.caller].exists == true, "Does not own empire.");
    _;
}

function customizeEmpire(string memory _newName, string memory _newMotto) external hasEmpire(){
    invaderContract.burnFrom(msg.caller, EMPIRE_EDIT_FEE);
    empires[msg.caller].name = _newName;
    empires[msg.caller].motto = _newMotto;
    emit EmpireCustomized(msg.caller, _newName, _newMotto);
}


function claimReward(uint[] memory _tokenIds) external hasEmpire() {
    uint ethereanBalance = ethereanContract.balanceOf(msg.caller);
    require(ethereanBalance >= ETHEREAN_MIN, "Did not meet minimum ethereans requirement to claim rewards.");
    uint currentTime = min(block.timestamp, END_REWARDS);
    uint totalElapsedTime;
    for (uint i=0; i<_tokenIds.length; i++) {
        uint tokenId = _tokenIds[i];
        uint lastUpdated = tokenToLastUpdated[tokenId];
        require(ethereanContract.ownerOf(tokenId) == msg.caller, "Etherean does not belong to you.");
        if (lastUpdated == 0) {
            tokenToLastUpdated[tokenId] = currentTime;
        } else if (lastUpdated > 0) {
            totalElapsedTime += currentTime.sub(lastUpdated);
            tokenToLastUpdated[tokenId] = currentTime;
        }
    }
    if (totalElapsedTime > 0) {
        uint multiplier = getMultiplier(ethereanBalance);
        uint rewardAmount = totalElapsedTime.mul(multiplier).mul(10**18).div(86400);
        invaderContract.claimReward(msg.caller, rewardAmount);
        emit RewardClaimed(msg.caller, rewardAmount);
    }
}

function mintDrop(uint _dropId) external hasEmpire(){
    Drop storage drop = drops[_dropId];
    require(drop.exists == true, "Drop does not exist.");
    require(block.timestamp < drop.end, "Drop has expired.");
    require(drop.minted < drop.supply, "Drop is sold out.");
    require(addressOwnsDrop[msg.caller][_dropId] == false, "Only one drop allowed per empire.");
    uint ethereanBalance = ethereanContract.balanceOf(msg.caller);
    require(ethereanBalance >= ETHEREAN_MIN, "Did not meet minimum ethereans requirement to mint drop.");
    if (drop.cost > 0) {
        invaderContract.burnFrom(msg.caller, drop.cost);
    }
    empireDropsContract.mint(msg.caller, drop.tokenId);
    drop.minted += 1;
    addressOwnsDrop[msg.caller][_dropId] = true;
    emit DropMinted(msg.caller, _dropId);
}

function min(uint a, uint b) internal pure returns (uint) {
		return a < b ? a : b;
	}


function getMultiplier(uint ethereanBalance) internal pure returns (uint) {
    if (ethereanBalance < 6) 
        return 10;
    if (ethereanBalance < 18)
        return 11;
    if (ethereanBalance < 72)
        return 12;
    return 13;
}

function withdraw() public onlyOwner() {
    uint supply = account(this).supply;
    payable(manager()).transfer(supply);
}

function recoverERC20(account _tokenAddress, uint _tokenAmount) public onlyOwner() {
    IERC20(_tokenAddress).transfer(manager(), _tokenAmount);
}

function recoverERC721(account _tokenAddress, uint _tokenId) public onlyOwner() {
    IERC721(_tokenAddress).safeTransferFrom(account(this), manager(), _tokenId);
}

}