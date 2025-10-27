pragma solidity =0.6.11 >=0.6.11 <0.7.0;
struct CollateralOpts {
    bytes32 ilk;
    address gem;
    address join;
    address flip;
    address pip;
    bool    isLiquidatable;
    bool    isOSM;
    bool    whitelistOSM;
    uint256 ilkDebtCeiling;
    uint256 minVaultAmount;
    uint256 maxLiquidationAmount;
    uint256 liquidationPenalty;
    uint256 ilkStabilityFee;
    uint256 bidIncrease;
    uint256 bidDuration;
    uint256 auctionDuration;
    uint256 liquidationRatio;
}
interface Initializable {
    function init(bytes32) external;
}
interface Authorizable {
    function rely(address) external;
    function deny(address) external;
}
interface Fileable_1 {
    function file(bytes32, address) external;
    function file(bytes32, uint256) external;
    function file(bytes32, bytes32, uint256) external;
    function file(bytes32, bytes32, address) external;
}
interface Drippable {
    function drip() external returns (uint256);
    function drip(bytes32) external returns (uint256);
}
interface Pricing {
    function poke(bytes32) external;
}
interface ERC20 {
    function decimals() external returns (uint8);
}
interface DssVat {
    function hope(address) external;
    function nope(address) external;
    function ilks(bytes32) external returns (uint256 Art, uint256 rate, uint256 spot, uint256 line, uint256 dust);
    function Line() external view returns (uint256);
    function suck(address, address, uint) external;
}
interface AuctionLike {
    function vat() external returns (address);
    function cat() external returns (address);
    function beg() external returns (uint256);
    function pad() external returns (uint256);
    function ttl() external returns (uint256);
    function tau() external returns (uint256);
    function ilk() external returns (bytes32);
    function gem() external returns (bytes32);
}
interface JoinLike {
    function vat() external returns (address);
    function ilk() external returns (bytes32);
    function gem() external returns (address);
    function dec() external returns (uint256);
    function join(address, uint) external;
    function exit(address, uint) external;
}
interface OracleLike_2 {
    function src() external view returns (address);
    function lift(address[] calldata) external;
    function drop(address[] calldata) external;
    function setBar(uint256) external;
    function kiss(address) external;
    function diss(address) external;
    function kiss(address[] calldata) external;
    function diss(address[] calldata) external;
}
interface MomLike {
    function setOsm(bytes32, address) external;
}
interface RegistryLike {
    function add(address) external;
    function info(bytes32) external view returns (
        string memory, string memory, uint256, address, address, address, address
    );
    function ilkData(bytes32) external view returns (
        uint256       pos,
        address       gem,
        address       pip,
        address       join,
        address       flip,
        uint256       dec,
        string memory name,
        string memory symbol
    );
}
interface ChainlogLike {
    function setVersion(string calldata) external;
    function setIPFS(string calldata) external;
    function setSha256sum(string calldata) external;
    function getAddress(bytes32) external view returns (address);
    function setAddress(bytes32, address) external;
    function removeAddress(bytes32) external;
}
interface IAMLike {
    function ilks(bytes32) external view returns (uint256,uint256,uint48,uint48,uint48);
    function setIlk(bytes32,uint256,uint256,uint256) external;
    function remIlk(bytes32) external;
    function exec(bytes32) external returns (uint256);
}
library DssExecLib {
    function dai()        public view returns (address) {}
    function mkr()        public view returns (address) {}
    function vat()        public view returns (address) {}
    function cat()        public view returns (address) {}
    function jug()        public view returns (address) {}
    function pot()        public view returns (address) {}
    function vow()        public view returns (address) {}
    function end()        public view returns (address) {}
    function reg()        public view returns (address) {}
    function spotter()    public view returns (address) {}
    function flap()       public view returns (address) {}
    function flop()       public view returns (address) {}
    function osmMom()     public view returns (address) {}
    function govGuard()   public view returns (address) {}
    function flipperMom() public view returns (address) {}
    function pauseProxy() public view returns (address) {}
    function autoLine()   public view returns (address) {}
    function daiJoin()    public view returns (address) {}
    function flip(bytes32 ilk) public view returns (address _flip) {
    }
    function getChangelogAddress(bytes32 key) public view returns (address) {
    }
    function setChangelogAddress(bytes32 _key, address _val) public {
    }
    function setChangelogVersion(string memory _version) public {
    }
    function setChangelogIPFS(string memory _ipfsHash) public {
    }
    function setChangelogSHA256(string memory _SHA256Sum) public {
    }
    function authorize(address _base, address _ward) public {
    }
    function deauthorize(address _base, address _ward) public {
    }
    function delegateVat(address _usr) public {
    }
    function undelegateVat(address _usr) public {
    }
    function accumulateDSR() public {
    }
    function accumulateCollateralStabilityFees(bytes32 _ilk) public {
    }
    function updateCollateralPrice(bytes32 _ilk) public {
    }
    function setContract(address _base, bytes32 _what, address _addr) public {
    }
    function setContract(address _base, bytes32 _ilk, bytes32 _what, address _addr) public {
    }
    function setGlobalDebtCeiling(uint256 _amount) public {
    }
    function increaseGlobalDebtCeiling(uint256 _amount) public {
    }
    function decreaseGlobalDebtCeiling(uint256 _amount) public {
    }
    function setDSR(uint256 _rate) public {
    }
    function setSurplusAuctionAmount(uint256 _amount) public {
    }
    function setSurplusBuffer(uint256 _amount) public {
    }
    function setMinSurplusAuctionBidIncrease(uint256 _pct_bps) public {
    }
    function setSurplusAuctionBidDuration(uint256 _duration) public {
    }
    function setSurplusAuctionDuration(uint256 _duration) public {
    }
    function setDebtAuctionDelay(uint256 _duration) public {
    }
    function setDebtAuctionDAIAmount(uint256 _amount) public {
    }
    function setDebtAuctionMKRAmount(uint256 _amount) public {
    }
    function setMinDebtAuctionBidIncrease(uint256 _pct_bps) public {
    }
    function setDebtAuctionBidDuration(uint256 _duration) public {
    }
    function setDebtAuctionDuration(uint256 _duration) public {
    }
    function setDebtAuctionMKRIncreaseRate(uint256 _pct_bps) public {
    }
    function setMaxTotalDAILiquidationAmount(uint256 _amount) public {
    }
    function setEmergencyShutdownProcessingTime(uint256 _duration) public {
    }
    function setGlobalStabilityFee(uint256 _rate) public {
    }
    function setDAIReferenceValue(uint256 _value) public {
    }
    function setIlkDebtCeiling(bytes32 _ilk, uint256 _amount) public {
    }
    function increaseIlkDebtCeiling(bytes32 _ilk, uint256 _amount, bool _global) public {
    }
    function decreaseIlkDebtCeiling(bytes32 _ilk, uint256 _amount, bool _global) public {
    }
    function setIlkAutoLineParameters(bytes32 _ilk, uint256 _amount, uint256 _gap, uint256 _ttl) public {
    }
    function setIlkAutoLineDebtCeiling(bytes32 _ilk, uint256 _amount) public {
    }
    function removeIlkFromAutoLine(bytes32 _ilk) public {
    }
    function setIlkMinVaultAmount(bytes32 _ilk, uint256 _amount) public {
    }
    function setIlkLiquidationPenalty(bytes32 _ilk, uint256 _pct_bps) public {
    }
    function setIlkMaxLiquidationAmount(bytes32 _ilk, uint256 _amount) public {
    }
    function setIlkLiquidationRatio(bytes32 _ilk, uint256 _pct_bps) public {
    }
    function setIlkMinAuctionBidIncrease(bytes32 _ilk, uint256 _pct_bps) public {
    }
    function setIlkBidDuration(bytes32 _ilk, uint256 _duration) public {
    }
    function setIlkAuctionDuration(bytes32 _ilk, uint256 _duration) public {
    }
    function setIlkStabilityFee(bytes32 _ilk, uint256 _rate, bool _doDrip) public {
    }
    function addWritersToMedianWhitelist(address _median, address[] memory _feeds) public {
        OracleLike_2(_median).lift(_feeds);
    }
    function removeWritersFromMedianWhitelist(address _median, address[] memory _feeds) public {
        OracleLike_2(_median).drop(_feeds);
    }
    function addReadersToMedianWhitelist(address _median, address[] memory _readers) public {
        OracleLike_2(_median).kiss(_readers);
    }
    function addReaderToMedianWhitelist(address _median, address _reader) public {
        OracleLike_2(_median).kiss(_reader);
    }
    function removeReadersFromMedianWhitelist(address _median, address[] memory _readers) public {
    }
    function removeReaderFromMedianWhitelist(address _median, address _reader) public {
    }
    function setMedianWritersQuorum(address _median, uint256 _minQuorum) public {
    }
    function addReaderToOSMWhitelist(address _osm, address _reader) public {
    }
    function removeReaderFromOSMWhitelist(address _osm, address _reader) public {
    }
    function allowOSMFreeze(address _osm, bytes32 _ilk) public {
    }
    function addCollateralBase(
        bytes32 _ilk,
        address _gem,
        address _join,
        address _flip,
        address _pip
    ) public {
    }
    function sendPaymentFromSurplusBuffer(address _target, uint256 _amount) public {
    }
}
interface OracleLike_1 {
    function src() external view returns (address);
}
abstract contract DssAction {
    using DssExecLib for *;
    function officeHours() public virtual returns (bool) {
        return true;
    }
    function execute() external limited {
        actions();
    }
    function actions() public virtual;
    modifier limited {
        if (officeHours()) {
            uint day = (block.timestamp / 1 days + 3) % 7;
            require(day < 5, "Can only be cast on a weekday");
            uint hour = block.timestamp / 1 hours % 24;
            require(hour >= 14 && hour < 21, "Outside office hours");
        }
        _;
    }
    function addNewCollateral(CollateralOpts memory co) internal {
        DssExecLib.addCollateralBase(co.ilk, co.gem, co.join, co.flip, co.pip);
        address _flipperMom = DssExecLib.flipperMom();
        DssExecLib.authorize(co.flip, _flipperMom);
        if(!co.isLiquidatable) { DssExecLib.deauthorize(_flipperMom, co.flip); }
        if(co.isOSM) {
            DssExecLib.authorize(co.pip, DssExecLib.osmMom());
            if (co.whitelistOSM) {
                DssExecLib.addReaderToMedianWhitelist(address(OracleLike_1(co.pip).src()), co.pip);
            }
            DssExecLib.addReaderToOSMWhitelist(co.pip, DssExecLib.spotter());
            DssExecLib.addReaderToOSMWhitelist(co.pip, DssExecLib.end());
            DssExecLib.allowOSMFreeze(co.pip, co.ilk);
        }
        DssExecLib.increaseGlobalDebtCeiling(co.ilkDebtCeiling);
        DssExecLib.setIlkDebtCeiling(co.ilk, co.ilkDebtCeiling);
        DssExecLib.setIlkMinVaultAmount(co.ilk, co.minVaultAmount);
        DssExecLib.setIlkMaxLiquidationAmount(co.ilk, co.maxLiquidationAmount);
        DssExecLib.setIlkLiquidationPenalty(co.ilk, co.liquidationPenalty);
        DssExecLib.setIlkStabilityFee(co.ilk, co.ilkStabilityFee, true);
        DssExecLib.setIlkMinAuctionBidIncrease(co.ilk, co.bidIncrease);
        DssExecLib.setIlkBidDuration(co.ilk, co.bidDuration);
        DssExecLib.setIlkAuctionDuration(co.ilk, co.auctionDuration);
        DssExecLib.setIlkLiquidationRatio(co.ilk, co.liquidationRatio);
        DssExecLib.updateCollateralPrice(co.ilk);
    }
}
interface PauseAbstract {
    function delay() external view returns (uint256);
    function plot(address, bytes32, bytes calldata, uint256) external;
    function exec(address, bytes32, bytes calldata, uint256) external returns (bytes memory);
}
interface Changelog {
    function getAddress(bytes32) external view returns (address);
}
interface SpellAction {
    function officeHours() external view returns (bool);
}
contract DssExec {
    Changelog      constant public log   = Changelog(0xdA0Ab1e0017DEbCd72Be8599041a2aa3bA7e740F);
    uint256                 public eta;
    bytes                   public sig;
    bool                    public done;
    bytes32       immutable public tag;
    address       immutable public action;
    uint256       immutable public expiration;
    PauseAbstract immutable public pause;
    string                  public description;
    function officeHours() external view returns (bool) {
        return SpellAction(action).officeHours();
    }
    function nextCastTime() external view returns (uint256 castTime) {
        require(eta != 0, "DssExec/spell-not-scheduled");
        castTime = block.timestamp > eta ? block.timestamp : eta;
        if (SpellAction(action).officeHours()) {
            uint256 day    = (castTime / 1 days + 3) % 7;
            uint256 hour   = castTime / 1 hours % 24;
            uint256 minute = castTime / 1 minutes % 60;
            uint256 second = castTime % 60;
            if (day >= 5) {
                castTime += (6 - day) * 1 days;
                castTime += (24 - hour + 14) * 1 hours;
                castTime -= minute * 1 minutes + second;
            } else {
                if (hour >= 21) {
                    if (day == 4) castTime += 2 days;
                    castTime += (24 - hour + 14) * 1 hours;
                    castTime -= minute * 1 minutes + second;
                } else if (hour < 14) {
                    castTime += (14 - hour) * 1 hours;
                    castTime -= minute * 1 minutes + second;
                }
            }
        }
    }
    constructor(string memory _description, uint256 _expiration, address _spellAction) public {
        pause       = PauseAbstract(log.getAddress("MCD_PAUSE"));
        description = _description;
        expiration  = _expiration;
        action      = _spellAction;
        sig = abi.encodeWithSignature("execute()");
        bytes32 _tag;
        address _action = _spellAction;
        assembly { _tag := extcodehash(_action) }
        tag = _tag;
    }
    function schedule() public {
        require(now <= expiration, "This contract has expired");
        require(eta == 0, "This spell has already been scheduled");
        eta = now + PauseAbstract(pause).delay();
        pause.plot(action, tag, sig, eta);
    }
    function cast() public {
        require(!done, "spell-already-cast");
        done = true;
        pause.exec(action, tag, sig, eta);
    }
}
interface ChainlogAbstract_2 {
    function removeAddress(bytes32) external;
}
interface LPOracle {
    function orb0() external view returns (address);
    function orb1() external view returns (address);
}
interface Fileable_2 {
    function file(bytes32,uint256) external;
}
contract DssSpellAction is DssAction {
    string public constant description =
        "2021-02-26 MakerDAO Executive Spell | Hash: 0x4c91fafa587264790d3ad6498caf9c0070a810237c46bb7f3b2556e043ba7b23";
    uint256 constant FOUR_PCT           = 1000000001243680656318820312;
    uint256 constant FIVE_PT_FIVE_PCT   = 1000000001697766583380253701;
    uint256 constant NINE_PCT           = 1000000002732676825177582095;
    uint256 constant WAD        = 10**18;
    uint256 constant RAD        = 10**45;
    uint256 constant MILLION    = 10**6;
    address constant UNIV2DAIUSDT_GEM   = 0xB20bd5D04BE54f870D5C0d3cA85d82b34B836405;
    address constant UNIV2DAIUSDT_JOIN  = 0xAf034D882169328CAf43b823a4083dABC7EEE0F4;
    address constant UNIV2DAIUSDT_FLIP  = 0xD32f8B8aDbE331eC0CfADa9cfDbc537619622cFe;
    address constant UNIV2DAIUSDT_PIP   = 0x69562A7812830E6854Ffc50b992c2AA861D5C2d3;
    function actions() public override {
        DssExecLib.setIlkStabilityFee("ETH-A", FIVE_PT_FIVE_PCT, true);
        DssExecLib.setIlkStabilityFee("ETH-B", NINE_PCT, true);
        DssExecLib.addReaderToMedianWhitelist(
            LPOracle(UNIV2DAIUSDT_PIP).orb1(),
            UNIV2DAIUSDT_PIP
        );
        CollateralOpts memory UNIV2DAIUSDT_A = CollateralOpts({
            ilk: "UNIV2DAIUSDT-A",
            gem: UNIV2DAIUSDT_GEM,
            join: UNIV2DAIUSDT_JOIN,
            flip: UNIV2DAIUSDT_FLIP,
            pip: UNIV2DAIUSDT_PIP,
            isLiquidatable: true,
            isOSM: true,
            whitelistOSM: false,
            ilkDebtCeiling: 3 * MILLION,
            minVaultAmount: 2000,
            maxLiquidationAmount: 50000,
            liquidationPenalty: 1300,
            ilkStabilityFee: FOUR_PCT,
            bidIncrease: 300,
            bidDuration: 6 hours,
            auctionDuration: 6 hours,
            liquidationRatio: 12500
        });
        addNewCollateral(UNIV2DAIUSDT_A);
        DssExecLib.setChangelogAddress("UNIV2DAIUSDT",             UNIV2DAIUSDT_GEM);
        DssExecLib.setChangelogAddress("MCD_JOIN_UNIV2DAIUSDT_A",  UNIV2DAIUSDT_JOIN);
        DssExecLib.setChangelogAddress("MCD_FLIP_UNIV2DAIUSDT_A",  UNIV2DAIUSDT_FLIP);
        DssExecLib.setChangelogAddress("PIP_UNIV2DAIUSDT",         UNIV2DAIUSDT_PIP);
        Fileable_2(DssExecLib.getChangelogAddress("MCD_PSM_USDC_A")).file("tout", 4 * WAD / 10000);
        DssExecLib.setChangelogVersion("1.2.8");
    }
}
contract DssSpell is DssExec {
    DssSpellAction internal action_ = new DssSpellAction();
    constructor() DssExec(action_.description(), block.timestamp + 30 days, address(action_)) public {}
}