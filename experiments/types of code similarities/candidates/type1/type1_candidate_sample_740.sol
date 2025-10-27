pragma solidity 0.8.10;
import {Ownable} from "../../lib/Ownable.sol";
import {Pausable} from "../../lib/Pausable.sol";
import {Reentrancy} from "../../lib/Reentrancy.sol";
import {ERC721, IERC721, IERC165} from "../../lib/ERC721/ERC721.sol";
import {IERC721Metadata} from "../../lib/ERC721/interface/IERC721.sol";
import {IERC2309} from "../../lib/ERC2309/interface/IERC2309.sol";
import {IERC2981} from "../../lib/ERC2981/interface/IERC2981.sol";
import {IEditions, IEditionsEvents} from "./interface/IEditions.sol";
import {IRenderer} from "./interface/IRenderer.sol";
import {ITreasuryConfig} from "../../treasury/interface/ITreasuryConfig.sol";
import {IMirrorTreasury} from "../../treasury/interface/IMirrorTreasury.sol";
import {IMirrorFeeConfig} from "../../fee-config/MirrorFeeConfig.sol";
contract Editions is
    Ownable,
    Pausable,
    Reentrancy,
    ERC721,
    IERC721Metadata,
    IERC2309,
    IERC2981,
    IEditions,
    IEditionsEvents
{
    address public immutable override factory;
    address public immutable override feeConfig;
    address public immutable override treasuryConfig;
    string public override name;
    string public override symbol;
    uint256 internal currentTokenId;
    string internal _contractURI;
    string internal contentURI;
    uint256 public override price;
    uint256 public override limit;
    bytes32 public override contentHash;
    address public override royaltyRecipient;
    uint256 public override royaltyBPS;
    address public override renderer;
    address internal allocationRecipient;
    uint256 internal allocationCount;
    constructor(
        address factory_,
        address feeConfig_,
        address treasuryConfig_
    ) Ownable(address(0)) Pausable(false) {
        factory = factory_;
        feeConfig = feeConfig_;
        treasuryConfig = treasuryConfig_;
    }
    function initialize(
        address owner_,
        string memory name_,
        string memory symbol_,
        string memory contentURI_,
        string memory contractURI_,
        Edition memory edition_,
        bool paused_
    ) external override {
        require(msg.sender == factory, "unauthorized caller");
        name = name_;
        symbol = symbol_;
        contentURI = contentURI_;
        _contractURI = contractURI_;
        price = edition_.price;
        limit = edition_.limit;
        contentHash = edition_.contentHash;
        if (paused_) {
            _pause();
        }
        _setOwner(address(0), owner_);
        royaltyRecipient = owner_;
        royaltyBPS = 1000;
    }
    function unpause() external override onlyOwner {
        _unpause();
    }
    function pause() external override onlyOwner {
        _pause();
    }
    function allocate(address recipient, uint256 count)
        external
        override
        onlyOwner
    {
        require(
            currentTokenId == 0 && (limit == 0 || count <= limit),
            "cannot allocate"
        );
        allocationRecipient = recipient;
        allocationCount = count;
        currentTokenId = count;
        _balances[recipient] = count;
        emit ConsecutiveTransfer(
            1,
            count,
            address(0),
            recipient
        );
    }
    function ownerOf(uint256 tokenId) public view override returns (address) {
        address _owner = _owners[tokenId];
        if (_owner == address(0) && tokenId < allocationCount) {
            return allocationRecipient;
        }
        require(_owner != address(0), "ERC721: query for nonexistent token");
        return _owner;
    }
    function purchase(address recipient)
        external
        payable
        override
        whenNotPaused
        returns (uint256 tokenId)
    {
        require(msg.value == price, "incorrect value");
        return _purchase(recipient);
    }
    function mint(address recipient)
        external
        override
        onlyOwner
        returns (uint256 tokenId)
    {
        tokenId = _getTokenIdAndMint(recipient);
    }
    function setLimit(uint256 limit_) external override onlyOwner {
        require(
            limit == 0 || limit_ < limit,
            "limit must be < than current limit"
        );
        emit EditionLimitSet(
            limit,
            limit_
        );
        limit = limit_;
    }
    function royaltyInfo(uint256 _tokenId, uint256 _salePrice)
        external
        view
        override
        returns (address receiver, uint256 royaltyAmount)
    {
        receiver = royaltyRecipient;
        royaltyAmount = (_salePrice * royaltyBPS) / 10_000;
    }
    function setRoyaltyInfo(
        address payable royaltyRecipient_,
        uint256 royaltyBPS_
    ) external override onlyOwner {
        require(
            royaltyBPS_ <= 10_000,
            "bps must be less than or equal to 10,000"
        );
        emit RoyaltyChange(
            royaltyRecipient,
            royaltyBPS,
            royaltyRecipient_,
            royaltyBPS_
        );
        royaltyRecipient = royaltyRecipient_;
        royaltyBPS = royaltyBPS_;
    }
    function setRenderer(address renderer_) external override onlyOwner {
        require(renderer == address(0), "renderer already set");
        renderer = renderer_;
        emit RendererSet(
            renderer_
        );
    }
    function contractURI() external view override returns (string memory) {
        if (renderer != address(0)) {
            return IRenderer(renderer).contractURI();
        }
        return _contractURI;
    }
    function tokenURI(uint256 tokenId)
        public
        view
        override
        returns (string memory)
    {
        require(_exists(tokenId), "ERC721: query for nonexistent token");
        if (renderer != address(0)) {
            return IRenderer(renderer).tokenURI(tokenId);
        }
        return string(abi.encodePacked(contentURI, _toString(tokenId)));
    }
    function setPrice(uint256 price_) external override onlyOwner {
        price = price_;
        emit PriceSet(
            price_
        );
    }
    function withdraw(uint16 feeBPS, address fundingRecipient)
        external
        onlyOwner
        nonReentrant
    {
        require(fundingRecipient != address(0), "must set fundingRecipient");
        _withdraw(feeBPS, fundingRecipient);
    }
    function supportsInterface(bytes4 interfaceId)
        public
        pure
        override
        returns (bool)
    {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            interfaceId == type(IERC165).interfaceId ||
            interfaceId == type(IERC2981).interfaceId;
    }
    function _withdraw(uint16 feeBPS, address fundingRecipient) internal {
        require(IMirrorFeeConfig(feeConfig).isFeeValid(feeBPS), "invalid fee");
        uint256 fee = _feeAmount(address(this).balance, feeBPS);
        if (fee != 0) {
            _sendEther(ITreasuryConfig(treasuryConfig).treasury(), fee);
        }
        emit Withdrawal(
            fundingRecipient,
            address(this).balance,
            fee
        );
        _sendEther(payable(fundingRecipient), address(this).balance);
    }
    function _sendEther(address payable recipient_, uint256 amount) internal {
        require(address(this).balance >= amount, "insufficient balance");
        (bool success, ) = recipient_.call{value: amount, gas: gasleft()}("");
        require(success, "recipient reverted");
    }
    function _feeAmount(uint256 amount, uint16 fee)
        internal
        pure
        returns (uint256)
    {
        return (amount * fee) / 10_000;
    }
    function _exists(uint256 tokenId) internal view override returns (bool) {
        return _owners[tokenId] != address(0) || tokenId < allocationCount;
    }
    function _purchase(address recipient) internal returns (uint256 tokenId) {
        tokenId = _getTokenIdAndMint(recipient);
        emit EditionPurchased(
            tokenId,
            recipient,
            msg.value
        );
    }
    function _getTokenIdAndMint(address recipient)
        internal
        returns (uint256 tokenId)
    {
        tokenId = ++currentTokenId;
        require(limit == 0 || tokenId < limit + 1, "sold out");
        _mint(recipient, tokenId);
    }
    function _toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }
}
pragma solidity 0.8.10;
interface IOwnableEvents {
    event OwnershipTransferred(
        address indexed previousOwner,
        address indexed newOwner
    );
}
contract Ownable is IOwnableEvents {
    address public owner;
    address private nextOwner;
    modifier onlyOwner() {
        require(isOwner(), "caller is not the owner.");
        _;
    }
    modifier onlyNextOwner() {
        require(isNextOwner(), "current owner must set caller as next owner.");
        _;
    }
    constructor(address owner_) {
        owner = owner_;
        emit OwnershipTransferred(address(0), owner);
    }
    function transferOwnership(address nextOwner_) external onlyOwner {
        require(nextOwner_ != address(0), "Next owner is the zero address.");
        nextOwner = nextOwner_;
    }
    function cancelOwnershipTransfer() external onlyOwner {
        delete nextOwner;
    }
    function acceptOwnership() external onlyNextOwner {
        delete nextOwner;
        owner = msg.sender;
        emit OwnershipTransferred(owner, msg.sender);
    }
    function renounceOwnership() external onlyOwner {
        _renounceOwnership();
    }
    function isOwner() public view returns (bool) {
        return msg.sender == owner;
    }
    function isNextOwner() public view returns (bool) {
        return msg.sender == nextOwner;
    }
    function _setOwner(address previousOwner, address newOwner) internal {
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, owner);
    }
    function _renounceOwnership() internal {
        emit OwnershipTransferred(owner, address(0));
        owner = address(0);
    }
}
pragma solidity 0.8.10;
interface IPausableEvents {
    event Paused(address account);
    event Unpaused(address account);
}
interface IPausable {
    function paused() external returns (bool);
}
contract Pausable is IPausable, IPausableEvents {
    bool public override paused;
    modifier whenNotPaused() {
        require(!paused, "Pausable: paused");
        _;
    }
    modifier whenPaused() {
        require(paused, "Pausable: not paused");
        _;
    }
    constructor(bool paused_) {
        paused = paused_;
    }
    function _pause() internal whenNotPaused {
        paused = true;
        emit Paused(msg.sender);
    }
    function _unpause() internal whenPaused {
        paused = false;
        emit Unpaused(msg.sender);
    }
}
pragma solidity 0.8.10;
contract Reentrancy {
    uint256 internal constant REENTRANCY_NOT_ENTERED = 1;
    uint256 internal constant REENTRANCY_ENTERED = 2;
    uint256 internal reentrancyStatus;
    modifier nonReentrant() {
        require(reentrancyStatus != REENTRANCY_ENTERED, "Reentrant call");
        reentrancyStatus = REENTRANCY_ENTERED;
        _;
        reentrancyStatus = REENTRANCY_NOT_ENTERED;
    }
}
pragma solidity 0.8.10;
import {IERC721, IERC721Events, IERC721Metadata, IERC721Receiver} from "./interface/IERC721.sol";
import {IERC165} from "../ERC165/interface/IERC165.sol";
abstract contract ERC165 is IERC165 {
    function supportsInterface(bytes4 interfaceId)
        public
        view
        virtual
        override
        returns (bool)
    {
        return interfaceId == type(IERC165).interfaceId;
    }
}
contract ERC721 is ERC165, IERC721, IERC721Events {
    mapping(uint256 => address) internal _owners;
    mapping(address => uint256) internal _balances;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;
    function supportsInterface(bytes4 interfaceId)
        public
        view
        virtual
        override
        returns (bool)
    {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            super.supportsInterface(interfaceId);
    }
    function balanceOf(address owner)
        public
        view
        virtual
        override
        returns (uint256)
    {
        require(
            owner != address(0),
            "ERC721: balance query for the zero address"
        );
        return _balances[owner];
    }
    function ownerOf(uint256 tokenId) public view virtual returns (address) {
        address owner = _owners[tokenId];
        require(
            owner != address(0),
            "ERC721: owner query for nonexistent token"
        );
        return owner;
    }
    function _baseURI() internal view virtual returns (string memory) {
        return "";
    }
    function approve(address to, uint256 tokenId) public virtual override {
        address owner = ownerOf(tokenId);
        require(to != owner, "ERC721: approval to current owner");
        require(
            msg.sender == owner || isApprovedForAll(owner, msg.sender),
            "ERC721: approve caller is not owner nor approved for all"
        );
        _approve(to, tokenId);
    }
    function getApproved(uint256 tokenId)
        public
        view
        virtual
        override
        returns (address)
    {
        require(
            _exists(tokenId),
            "ERC721: approved query for nonexistent token"
        );
        return _tokenApprovals[tokenId];
    }
    function setApprovalForAll(address operator, bool approved)
        public
        virtual
        override
    {
        require(operator != msg.sender, "ERC721: approve to caller");
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }
    function isApprovedForAll(address owner, address operator)
        public
        view
        virtual
        override
        returns (bool)
    {
        return _operatorApprovals[owner][operator];
    }
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        require(
            _isApprovedOrOwner(msg.sender, tokenId),
            "ERC721: transfer caller is not owner nor approved"
        );
        _transfer(from, to, tokenId);
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) public virtual override {
        require(
            _isApprovedOrOwner(msg.sender, tokenId),
            "ERC721: transfer caller is not owner nor approved"
        );
        _safeTransfer(from, to, tokenId, _data);
    }
    function _safeTransfer(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) internal virtual {
        _transfer(from, to, tokenId);
        require(
            _checkOnERC721Received(from, to, tokenId, _data),
            "ERC721: transfer to non ERC721Receiver implementer"
        );
    }
    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return _owners[tokenId] != address(0);
    }
    function _isApprovedOrOwner(address spender, uint256 tokenId)
        internal
        view
        virtual
        returns (bool)
    {
        require(
            _exists(tokenId),
            "ERC721: operator query for nonexistent token"
        );
        address owner = ownerOf(tokenId);
        return (spender == owner ||
            getApproved(tokenId) == spender ||
            isApprovedForAll(owner, spender));
    }
    function _safeMint(address to, uint256 tokenId) internal virtual {
        _safeMint(to, tokenId, "");
    }
    function _safeMint(
        address to,
        uint256 tokenId,
        bytes memory _data
    ) internal virtual {
        _mint(to, tokenId);
        require(
            _checkOnERC721Received(address(0), to, tokenId, _data),
            "ERC721: transfer to non ERC721Receiver implementer"
        );
    }
    function _mint(address to, uint256 tokenId) internal virtual {
        require(to != address(0), "ERC721: mint to the zero address");
        require(!_exists(tokenId), "ERC721: token already minted");
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(address(0), to, tokenId);
    }
    function _burn(uint256 tokenId) internal virtual {
        address owner = ownerOf(tokenId);
        _approve(address(0), tokenId);
        _balances[owner] -= 1;
        delete _owners[tokenId];
        emit Transfer(owner, address(0), tokenId);
    }
    function _transfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {
        require(
            ownerOf(tokenId) == from,
            "ERC721: transfer of token that is not own"
        );
        require(to != address(0), "ERC721: transfer to the zero address");
        _approve(address(0), tokenId);
        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
    }
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ownerOf(tokenId), to, tokenId);
    }
    function _checkOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) private returns (bool) {
        if (isContract(to)) {
            try
                IERC721Receiver(to).onERC721Received(
                    msg.sender,
                    from,
                    tokenId,
                    _data
                )
            returns (bytes4 retval) {
                return retval == IERC721Receiver(to).onERC721Received.selector;
            } catch (bytes memory reason) {
                if (reason.length == 0) {
                    revert(
                        "ERC721: transfer to non ERC721Receiver implementer"
                    );
                } else {
                    assembly {
                        revert(add(32, reason), mload(reason))
                    }
                }
            }
        } else {
            return true;
        }
    }
    function isContract(address account) internal view returns (bool) {
        uint256 size;
        assembly {
            size := extcodesize(account)
        }
        return size > 0;
    }
}
pragma solidity 0.8.10;
interface IERC721 {
    function balanceOf(address owner) external view returns (uint256 balance);
    function ownerOf(uint256 tokenId) external view returns (address owner);
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;
    function approve(address to, uint256 tokenId) external;
    function getApproved(uint256 tokenId)
        external
        view
        returns (address operator);
    function setApprovalForAll(address operator, bool _approved) external;
    function isApprovedForAll(address owner, address operator)
        external
        view
        returns (bool);
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}
interface IERC721Events {
    event Transfer(
        address indexed from,
        address indexed to,
        uint256 indexed tokenId
    );
    event Approval(
        address indexed owner,
        address indexed approved,
        uint256 indexed tokenId
    );
    event ApprovalForAll(
        address indexed owner,
        address indexed operator,
        bool approved
    );
}
interface IERC721Metadata {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function tokenURI(uint256 tokenId) external view returns (string memory);
}
interface IERC721Burnable is IERC721 {
    function burn(uint256 tokenId) external;
}
interface IERC721Receiver {
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}
interface IERC721Royalties {
    function getFeeRecipients(uint256 id)
        external
        view
        returns (address payable[] memory);
    function getFeeBps(uint256 id) external view returns (uint256[] memory);
}
pragma solidity 0.8.10;
interface IERC2309 {
    event ConsecutiveTransfer(
        uint256 indexed fromTokenId,
        uint256 toTokenId,
        address indexed fromAddress,
        address indexed toAddress
    );
}
pragma solidity 0.8.10;
interface IERC2981 {
    function royaltyInfo(uint256 _tokenId, uint256 _salePrice)
        external
        view
        returns (address receiver, uint256 royaltyAmount);
}
pragma solidity 0.8.10;
interface IEditionsEvents {
    event EditionPurchased(
        uint256 indexed tokenId,
        address indexed nftRecipient,
        uint256 amountPaid
    );
    event RoyaltyChange(
        address indexed oldRoyaltyRecipient,
        uint256 oldRoyaltyBPS,
        address indexed newRoyaltyRecipient,
        uint256 newRoyaltyBPS
    );
    event RendererSet(address indexed renderer);
    event EditionLimitSet(uint256 oldLimit, uint256 newLimit);
    event Withdrawal(address indexed recipient, uint256 amount, uint256 fee);
    event FundingRecipientSet(
        address indexed oldFundingRecipient,
        address indexed newFundingRecipient
    );
    event PriceSet(uint256 price);
}
interface IEditions {
    struct Edition {
        uint256 price;
        uint256 limit;
        bytes32 contentHash;
    }
    function factory() external returns (address);
    function feeConfig() external returns (address);
    function treasuryConfig() external returns (address);
    function price() external returns (uint256);
    function limit() external returns (uint256);
    function contentHash() external returns (bytes32);
    function royaltyRecipient() external returns (address);
    function royaltyBPS() external returns (uint256);
    function renderer() external view returns (address);
    function initialize(
        address owner_,
        string memory name_,
        string memory symbol_,
        string memory contentURI_,
        string memory contractURI_,
        Edition memory edition_,
        bool paused_
    ) external;
    function unpause() external;
    function pause() external;
    function allocate(address recipient, uint256 count) external;
    function purchase(address recipient)
        external
        payable
        returns (uint256 tokenId);
    function mint(address recipient) external returns (uint256 tokenId);
    function setLimit(uint256 limit_) external;
    function setRoyaltyInfo(
        address payable royaltyRecipient_,
        uint256 royaltyPercentage_
    ) external;
    function setRenderer(address renderer_) external;
    function contractURI() external view returns (string memory);
    function setPrice(uint256 price_) external;
    function withdraw(uint16 feeBPS, address fundingRecipient) external;
}
pragma solidity 0.8.10;
interface IRenderer {
    function tokenURI(uint256 tokenId) external view returns (string calldata);
    function contractURI() external view returns (string calldata);
}
pragma solidity 0.8.10;
interface ITreasuryConfig {
    function treasury() external returns (address payable);
    function distributionModel() external returns (address);
}
pragma solidity 0.8.10;
interface IMirrorTreasury {
    function transferFunds(address payable to, uint256 value) external;
    function transferERC20(
        address token,
        address to,
        uint256 value
    ) external;
    function contributeWithTributary(address tributary) external payable;
    function contribute(uint256 amount) external payable;
}
pragma solidity 0.8.10;
import {Ownable} from "../lib/Ownable.sol";
interface IMirrorFeeConfig {
    function maxFee() external returns (uint16);
    function minFee() external returns (uint16);
    function isFeeValid(uint16) external view returns (bool);
    function updateMaxFee(uint16 newFee) external;
    function updateMinFee(uint16 newFee) external;
}
contract MirrorFeeConfig is IMirrorFeeConfig, Ownable {
    uint16 public override maxFee = 500;
    uint16 public override minFee = 250;
    constructor(address owner_) Ownable(owner_) {}
    function updateMaxFee(uint16 newFee) external override onlyOwner {
        maxFee = newFee;
    }
    function updateMinFee(uint16 newFee) external override onlyOwner {
        minFee = newFee;
    }
    function isFeeValid(uint16 fee)
        external
        view
        returns (bool isBeweenMinAndMax)
    {
        isBeweenMinAndMax = (minFee <= fee) && (fee <= maxFee);
    }
}
pragma solidity 0.8.10;
interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
abstract contract ERC165 is IERC165 {
    function supportsInterface(bytes4 interfaceId)
        public
        view
        virtual
        override
        returns (bool)
    {
        return interfaceId == type(IERC165).interfaceId;
    }
}