pragma solidity ^0.8.0;
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./IRoyaltyEngineV1.sol";
contract NFTFloorMarket is ReentrancyGuard, Ownable {
    event OfferPlaced(
        uint256 _offerId,
        address indexed _contract,
        address _offerer,
        uint256 _value
    );
    event OfferWithdrawn(
        uint256 _offerId,
        address indexed _contract,
        address _offerer,
        uint256 _value
    );
    event OfferAccepted(
        uint256 _offerId,
        address indexed _contract,
        address _offerer,
        address _seller,
        uint256 _tokenId,
        uint256 _value
    );
    struct Offer {
        address _contract;
        address _offerer;
        uint256 _value;
        uint128 _contractListIndex;
        uint128 _offererListIndex;
    }
    struct OfferDetails {
        uint256 _offerId;
        address _contract;
        address _offerer;
        uint256 _value;
    }
    uint256 public lastOfferId = 0;
    mapping(uint256 => Offer) public offers;
    mapping(address => uint128[]) public offersByContract;
    mapping(address => uint128[]) public offersByOfferer;
    address public MANIFOLD_ROYALTY_ENGINE;
    uint256 public MINIMUM_BUY_OFFER = 10000000000000000;
    function setRoyaltyEngineAddress(address _addr) public onlyOwner {
        MANIFOLD_ROYALTY_ENGINE = _addr;
    }
    function setMinimumBuyOffer(uint256 _minValue) public onlyOwner {
        MINIMUM_BUY_OFFER = _minValue;
    }
    constructor(
        address _MANIFOLD_ROYALTY_ENGINE,
        uint256 _MINIMUM_BUY_OFFER
    ) {
        setRoyaltyEngineAddress(_MANIFOLD_ROYALTY_ENGINE);
        setMinimumBuyOffer(_MINIMUM_BUY_OFFER);
    }
    function getRoyalties(
        address _contract,
        uint256 _tokenId,
        uint256 _value
    )
        public
        view
        returns (
            address payable[] memory recipients,
            uint256[] memory amounts
        )
    {
        if (MANIFOLD_ROYALTY_ENGINE != address(0)) {
            try IRoyaltyEngineV1(MANIFOLD_ROYALTY_ENGINE).getRoyaltyView(_contract, _tokenId, _value) returns(address payable[] memory _recipients, uint256[] memory _amounts) {
                return (_recipients, _amounts);
            } catch {}
        }
    }
    function makeOffer(
        address _contract
    )
        public
        payable
        nonReentrant
    {
        require(IERC721(_contract).supportsInterface(0x80ac58cd), "Not a valid ERC-721 Contract");
        require(msg.value >= MINIMUM_BUY_OFFER, "Buy order too low");
        offers[lastOfferId] = Offer(
            _contract,
            msg.sender,
            msg.value,
            uint128(offersByContract[_contract].length),
            uint128(offersByOfferer[msg.sender].length)
        );
        offersByContract[_contract].push(uint128(lastOfferId));
        offersByOfferer[msg.sender].push(uint128(lastOfferId));
        emit OfferPlaced(lastOfferId, _contract, msg.sender, msg.value);
        lastOfferId += 1;
    }
    function withdrawOffer(
        uint256 _offerId
    )
        public
        nonReentrant
    {
        Offer memory _offer = offers[_offerId];
        require(_offer._offerer == msg.sender, "Sender does not own offer");
        _removeOffer(_offer, _offerId);
        msg.sender.call{value: _offer._value}('');
        emit OfferWithdrawn(_offerId, _offer._contract, msg.sender, _offer._value);
    }
    function takeOffer(
        uint256 _offerId,
        uint256 _tokenId
    )
        public
        nonReentrant
    {
        Offer memory _offer = offers[_offerId];
        require(_offer._contract != address(0), "Offer does not exist");
        _removeOffer(_offer, _offerId);
        IERC721(_offer._contract).safeTransferFrom(msg.sender, _offer._offerer, _tokenId, "");
        uint256 totalRoyaltyFee;
        (address payable[] memory _recipients, uint256[] memory _amounts) = getRoyalties(_offer._contract, _tokenId, _offer._value);
        if (_recipients.length > 0 && _amounts.length > 0 && _amounts.length == _recipients.length) {
            for (uint256 idx; idx < _recipients.length; idx++) {
                totalRoyaltyFee += _amounts[idx];
                _recipients[idx].call{value: _amounts[idx]}('');
            }
        }
        uint256 sellerValue = _offer._value - totalRoyaltyFee;
        msg.sender.call{value: sellerValue}('');
        emit OfferAccepted(_offerId, _offer._contract, _offer._offerer, msg.sender, _tokenId, _offer._value);
    }
    function getOffersByContractCount(
        address _contract
    )
        public
        view
        returns (uint256 _length)
    {
        return offersByContract[_contract].length;
    }
    function getOffersByContract(
        address _contract,
        uint256 _limit,
        uint256 _offset
    )
        public
        view
        returns (OfferDetails[] memory _offers)
    {
        if (_limit == 0) {
            _limit = 1;
        }
        _offers = new OfferDetails[](_limit);
        uint256 offerIdx;
        for (uint256 idx = _offset * _limit; idx < offersByContract[_contract].length && offerIdx < _limit; idx++) {
            _offers[offerIdx++] = OfferDetails(
                offersByContract[_contract][idx],
                offers[offersByContract[_contract][idx]]._contract,
                offers[offersByContract[_contract][idx]]._offerer,
                offers[offersByContract[_contract][idx]]._value
            );
        }
        return _offers;
    }
    function getOffersByOffererCount(
        address _offerer
    )
        public
        view
        returns (uint256 _length)
    {
        return offersByOfferer[_offerer].length;
    }
    function getOffersByOfferer(
        address _offerer,
        uint256 _limit,
        uint256 _offset
    )
        public
        view
        returns (OfferDetails[] memory _offers)
    {
        if (_limit == 0) {
            _limit = 1;
        }
        _offers = new OfferDetails[](_limit);
        uint256 offerIdx;
        for (uint256 idx = _offset * _limit; idx < offersByOfferer[_offerer].length && offerIdx < _limit; idx++) {
            _offers[offerIdx++] = OfferDetails(
                offersByOfferer[_offerer][idx],
                offers[offersByOfferer[_offerer][idx]]._contract,
                offers[offersByOfferer[_offerer][idx]]._offerer,
                offers[offersByOfferer[_offerer][idx]]._value
            );
        }
        return _offers;
    }
    function _removeOffer(Offer memory _offer, uint256 _offerId) private {
        _removeFromContractList(_offer._contract, _offer._contractListIndex);
        _removeFromOffererList(_offer._offerer, _offer._offererListIndex);
        delete offers[_offerId];
    }
    function _removeFromContractList(address _contract, uint128 index) private {
        uint256 _length = offersByContract[_contract].length;
        if (index < _length - 1) {
            uint128 otherOfferId = offersByContract[_contract][_length - 1];
            offersByContract[_contract][index] = otherOfferId;
            offers[otherOfferId]._contractListIndex = index;
        }
        offersByContract[_contract].pop();
    }
    function _removeFromOffererList(address offerer, uint128 index) private {
        uint256 _length = offersByOfferer[offerer].length;
        if (index < _length - 1) {
            uint128 otherOfferId = offersByOfferer[offerer][_length - 1];
            offersByOfferer[offerer][index] = otherOfferId;
            offers[otherOfferId]._offererListIndex = index;
        }
        offersByOfferer[offerer].pop();
    }
    receive() external payable {
        revert("No value accepted");
    }
}
pragma solidity ^0.8.0;
import "../../utils/introspection/IERC165.sol";
interface IERC721 is IERC165 {
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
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
    function getApproved(uint256 tokenId) external view returns (address operator);
    function setApprovalForAll(address operator, bool _approved) external;
    function isApprovedForAll(address owner, address operator) external view returns (bool);
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}
pragma solidity ^0.8.0;
abstract contract ReentrancyGuard {
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;
    uint256 private _status;
    constructor() {
        _status = _NOT_ENTERED;
    }
    modifier nonReentrant() {
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");
        _status = _ENTERED;
        _;
        _status = _NOT_ENTERED;
    }
}
pragma solidity ^0.8.0;
import "../utils/Context.sol";
abstract contract Ownable is Context {
    address private _owner;
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    constructor() {
        _setOwner(_msgSender());
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(address(0));
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _setOwner(newOwner);
    }
    function _setOwner(address newOwner) private {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}
pragma solidity ^0.8.0;
import "@openzeppelin/contracts/utils/introspection/IERC165.sol";
interface IRoyaltyEngineV1 is IERC165 {
    function getRoyalty(address tokenAddress, uint256 tokenId, uint256 value) external returns(address payable[] memory recipients, uint256[] memory amounts);
    function getRoyaltyView(address tokenAddress, uint256 tokenId, uint256 value) external view returns(address payable[] memory recipients, uint256[] memory amounts);
}
pragma solidity ^0.8.0;
interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
pragma solidity ^0.8.0;
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}