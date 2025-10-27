pragma solidity ^0.6.10;
pragma experimental ABIEncoderV2;
contract OpenOracleData {
    function source(bytes memory message, bytes memory signature) public pure returns (address) {
        (bytes32 r, bytes32 s, uint8 v) = abi.decode(signature, (bytes32, bytes32, uint8));
        bytes32 hash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", keccak256(message)));
        return ecrecover(hash, v, r, s);
    }
}
pragma solidity ^0.6.10;
contract OpenOraclePriceData is OpenOracleData {
    event Write(address indexed source, string key, uint64 timestamp, uint64 value);
    event NotWritten(uint64 priorTimestamp, uint256 messageTimestamp, uint256 blockTimestamp);
    struct Datum {
        uint64 timestamp;
        uint64 value;
    }
    mapping(address => mapping(string => Datum)) private data;
    function put(bytes calldata message, bytes calldata signature) external returns (string memory) {
        (address source, uint64 timestamp, string memory key, uint64 value) = decodeMessage(message, signature);
        return putInternal(source, timestamp, key, value);
    }
    function putInternal(address source, uint64 timestamp, string memory key, uint64 value) internal returns (string memory) {
        Datum storage prior = data[source][key];
        if (timestamp > prior.timestamp && timestamp < block.timestamp + 60 minutes && source != address(0)) {
            data[source][key] = Datum(timestamp, value);
            emit Write(source, key, timestamp, value);
        } else {
            emit NotWritten(prior.timestamp, timestamp, block.timestamp);
        }
        return key;
    }
    function decodeMessage(bytes calldata message, bytes calldata signature) internal pure returns (address, uint64, string memory, uint64) {
        address source = source(message, signature);
        (string memory kind, uint64 timestamp, string memory key, uint64 value) = abi.decode(message, (string, uint64, string, uint64));
        require(keccak256(abi.encodePacked(kind)) == keccak256(abi.encodePacked("prices")), "Kind of data must be 'prices'");
        return (source, timestamp, key, value);
    }
    function get(address source, string calldata key) external view returns (uint64, uint64) {
        Datum storage datum = data[source][key];
        return (datum.timestamp, datum.value);
    }
    function getPrice(address source, string calldata key) external view returns (uint64) {
        return data[source][key].value;
    }
}
pragma solidity ^0.6.10;
interface SLErc20 {
    function underlying() external view returns (address);
}
contract UniswapConfig {
    enum PriceSource {
        FIXED_ETH,
        FIXED_USD,
        REPORTER
    }
    struct TokenConfig {
        address slToken;
        address underlying;
        bytes32 symbolHash;
        uint256 baseUnit;
        PriceSource priceSource;
        uint256 fixedPrice;
        address uniswapMarket;
        address sashimiswapMarket;
        bool isUniswapReversed;
        bool isSashimiswapReversed;
        uint256 uniswapWeight;
        uint256 sashimiswapWeight;
        bool isDoubleAnchorTolerance;
    }
    uint public constant maxTokens = 30;
    uint public immutable numTokens;
    TokenConfig[] internal tokenConfigs;
    address internal immutable slToken00;
    address internal immutable slToken01;
    address internal immutable slToken02;
    address internal immutable slToken03;
    address internal immutable slToken04;
    address internal immutable slToken05;
    address internal immutable slToken06;
    address internal immutable slToken07;
    address internal immutable slToken08;
    address internal immutable slToken09;
    address internal immutable slToken10;
    address internal immutable slToken11;
    address internal immutable slToken12;
    address internal immutable slToken13;
    address internal immutable slToken14;
    address internal immutable slToken15;
    address internal immutable slToken16;
    address internal immutable slToken17;
    address internal immutable slToken18;
    address internal immutable slToken19;
    address internal immutable slToken20;
    address internal immutable slToken21;
    address internal immutable slToken22;
    address internal immutable slToken23;
    address internal immutable slToken24;
    address internal immutable slToken25;
    address internal immutable slToken26;
    address internal immutable slToken27;
    address internal immutable slToken28;
    address internal immutable slToken29;
    address internal immutable underlying00;
    address internal immutable underlying01;
    address internal immutable underlying02;
    address internal immutable underlying03;
    address internal immutable underlying04;
    address internal immutable underlying05;
    address internal immutable underlying06;
    address internal immutable underlying07;
    address internal immutable underlying08;
    address internal immutable underlying09;
    address internal immutable underlying10;
    address internal immutable underlying11;
    address internal immutable underlying12;
    address internal immutable underlying13;
    address internal immutable underlying14;
    address internal immutable underlying15;
    address internal immutable underlying16;
    address internal immutable underlying17;
    address internal immutable underlying18;
    address internal immutable underlying19;
    address internal immutable underlying20;
    address internal immutable underlying21;
    address internal immutable underlying22;
    address internal immutable underlying23;
    address internal immutable underlying24;
    address internal immutable underlying25;
    address internal immutable underlying26;
    address internal immutable underlying27;
    address internal immutable underlying28;
    address internal immutable underlying29;
    bytes32 internal immutable symbolHash00;
    bytes32 internal immutable symbolHash01;
    bytes32 internal immutable symbolHash02;
    bytes32 internal immutable symbolHash03;
    bytes32 internal immutable symbolHash04;
    bytes32 internal immutable symbolHash05;
    bytes32 internal immutable symbolHash06;
    bytes32 internal immutable symbolHash07;
    bytes32 internal immutable symbolHash08;
    bytes32 internal immutable symbolHash09;
    bytes32 internal immutable symbolHash10;
    bytes32 internal immutable symbolHash11;
    bytes32 internal immutable symbolHash12;
    bytes32 internal immutable symbolHash13;
    bytes32 internal immutable symbolHash14;
    bytes32 internal immutable symbolHash15;
    bytes32 internal immutable symbolHash16;
    bytes32 internal immutable symbolHash17;
    bytes32 internal immutable symbolHash18;
    bytes32 internal immutable symbolHash19;
    bytes32 internal immutable symbolHash20;
    bytes32 internal immutable symbolHash21;
    bytes32 internal immutable symbolHash22;
    bytes32 internal immutable symbolHash23;
    bytes32 internal immutable symbolHash24;
    bytes32 internal immutable symbolHash25;
    bytes32 internal immutable symbolHash26;
    bytes32 internal immutable symbolHash27;
    bytes32 internal immutable symbolHash28;
    bytes32 internal immutable symbolHash29;
    constructor(TokenConfig[] memory configs) public {
        require(configs.length <= maxTokens, "too many configs");
        numTokens = configs.length;
        for(uint i = 0; i < configs.length; i++){
            tokenConfigs.push(configs[i]);
        }
        slToken00 = get(configs, 0).slToken;
        slToken01 = get(configs, 1).slToken;
        slToken02 = get(configs, 2).slToken;
        slToken03 = get(configs, 3).slToken;
        slToken04 = get(configs, 4).slToken;
        slToken05 = get(configs, 5).slToken;
        slToken06 = get(configs, 6).slToken;
        slToken07 = get(configs, 7).slToken;
        slToken08 = get(configs, 8).slToken;
        slToken09 = get(configs, 9).slToken;
        slToken10 = get(configs, 10).slToken;
        slToken11 = get(configs, 11).slToken;
        slToken12 = get(configs, 12).slToken;
        slToken13 = get(configs, 13).slToken;
        slToken14 = get(configs, 14).slToken;
        slToken15 = get(configs, 15).slToken;
        slToken16 = get(configs, 16).slToken;
        slToken17 = get(configs, 17).slToken;
        slToken18 = get(configs, 18).slToken;
        slToken19 = get(configs, 19).slToken;
        slToken20 = get(configs, 20).slToken;
        slToken21 = get(configs, 21).slToken;
        slToken22 = get(configs, 22).slToken;
        slToken23 = get(configs, 23).slToken;
        slToken24 = get(configs, 24).slToken;
        slToken25 = get(configs, 25).slToken;
        slToken26 = get(configs, 26).slToken;
        slToken27 = get(configs, 27).slToken;
        slToken28 = get(configs, 28).slToken;
        slToken29 = get(configs, 29).slToken;
        underlying00 = get(configs, 0).underlying;
        underlying01 = get(configs, 1).underlying;
        underlying02 = get(configs, 2).underlying;
        underlying03 = get(configs, 3).underlying;
        underlying04 = get(configs, 4).underlying;
        underlying05 = get(configs, 5).underlying;
        underlying06 = get(configs, 6).underlying;
        underlying07 = get(configs, 7).underlying;
        underlying08 = get(configs, 8).underlying;
        underlying09 = get(configs, 9).underlying;
        underlying10 = get(configs, 10).underlying;
        underlying11 = get(configs, 11).underlying;
        underlying12 = get(configs, 12).underlying;
        underlying13 = get(configs, 13).underlying;
        underlying14 = get(configs, 14).underlying;
        underlying15 = get(configs, 15).underlying;
        underlying16 = get(configs, 16).underlying;
        underlying17 = get(configs, 17).underlying;
        underlying18 = get(configs, 18).underlying;
        underlying19 = get(configs, 19).underlying;
        underlying20 = get(configs, 20).underlying;
        underlying21 = get(configs, 21).underlying;
        underlying22 = get(configs, 22).underlying;
        underlying23 = get(configs, 23).underlying;
        underlying24 = get(configs, 24).underlying;
        underlying25 = get(configs, 25).underlying;
        underlying26 = get(configs, 26).underlying;
        underlying27 = get(configs, 27).underlying;
        underlying28 = get(configs, 28).underlying;
        underlying29 = get(configs, 29).underlying;
        symbolHash00 = get(configs, 0).symbolHash;
        symbolHash01 = get(configs, 1).symbolHash;
        symbolHash02 = get(configs, 2).symbolHash;
        symbolHash03 = get(configs, 3).symbolHash;
        symbolHash04 = get(configs, 4).symbolHash;
        symbolHash05 = get(configs, 5).symbolHash;
        symbolHash06 = get(configs, 6).symbolHash;
        symbolHash07 = get(configs, 7).symbolHash;
        symbolHash08 = get(configs, 8).symbolHash;
        symbolHash09 = get(configs, 9).symbolHash;
        symbolHash10 = get(configs, 10).symbolHash;
        symbolHash11 = get(configs, 11).symbolHash;
        symbolHash12 = get(configs, 12).symbolHash;
        symbolHash13 = get(configs, 13).symbolHash;
        symbolHash14 = get(configs, 14).symbolHash;
        symbolHash15 = get(configs, 15).symbolHash;
        symbolHash16 = get(configs, 16).symbolHash;
        symbolHash17 = get(configs, 17).symbolHash;
        symbolHash18 = get(configs, 18).symbolHash;
        symbolHash19 = get(configs, 19).symbolHash;
        symbolHash20 = get(configs, 20).symbolHash;
        symbolHash21 = get(configs, 21).symbolHash;
        symbolHash22 = get(configs, 22).symbolHash;
        symbolHash23 = get(configs, 23).symbolHash;
        symbolHash24 = get(configs, 24).symbolHash;
        symbolHash25 = get(configs, 25).symbolHash;
        symbolHash26 = get(configs, 26).symbolHash;
        symbolHash27 = get(configs, 27).symbolHash;
        symbolHash28 = get(configs, 28).symbolHash;
        symbolHash29 = get(configs, 29).symbolHash;
    }
    function get(TokenConfig[] memory configs, uint i) internal pure returns (TokenConfig memory) {
        if (i < configs.length)
            return configs[i];
        return TokenConfig({
            slToken: address(0),
            underlying: address(0),
            symbolHash: bytes32(0),
            baseUnit: uint256(0),
            priceSource: PriceSource(0),
            fixedPrice: uint256(0),
            uniswapMarket: address(0),
            sashimiswapMarket: address(0),
            isUniswapReversed: false,
            isSashimiswapReversed: false,
            uniswapWeight: 0,
            sashimiswapWeight: 0,
            isDoubleAnchorTolerance: false
        });
    }
    function getSLTokenIndex(address slToken) internal view returns (uint) {
        if (slToken == slToken00) return 0;
        if (slToken == slToken01) return 1;
        if (slToken == slToken02) return 2;
        if (slToken == slToken03) return 3;
        if (slToken == slToken04) return 4;
        if (slToken == slToken05) return 5;
        if (slToken == slToken06) return 6;
        if (slToken == slToken07) return 7;
        if (slToken == slToken08) return 8;
        if (slToken == slToken09) return 9;
        if (slToken == slToken10) return 10;
        if (slToken == slToken11) return 11;
        if (slToken == slToken12) return 12;
        if (slToken == slToken13) return 13;
        if (slToken == slToken14) return 14;
        if (slToken == slToken15) return 15;
        if (slToken == slToken16) return 16;
        if (slToken == slToken17) return 17;
        if (slToken == slToken18) return 18;
        if (slToken == slToken19) return 19;
        if (slToken == slToken20) return 20;
        if (slToken == slToken21) return 21;
        if (slToken == slToken22) return 22;
        if (slToken == slToken23) return 23;
        if (slToken == slToken24) return 24;
        if (slToken == slToken25) return 25;
        if (slToken == slToken26) return 26;
        if (slToken == slToken27) return 27;
        if (slToken == slToken28) return 28;
        if (slToken == slToken29) return 29;
        return uint(-1);
    }
    function getUnderlyingIndex(address underlying) internal view returns (uint) {
        if (underlying == underlying00) return 0;
        if (underlying == underlying01) return 1;
        if (underlying == underlying02) return 2;
        if (underlying == underlying03) return 3;
        if (underlying == underlying04) return 4;
        if (underlying == underlying05) return 5;
        if (underlying == underlying06) return 6;
        if (underlying == underlying07) return 7;
        if (underlying == underlying08) return 8;
        if (underlying == underlying09) return 9;
        if (underlying == underlying10) return 10;
        if (underlying == underlying11) return 11;
        if (underlying == underlying12) return 12;
        if (underlying == underlying13) return 13;
        if (underlying == underlying14) return 14;
        if (underlying == underlying15) return 15;
        if (underlying == underlying16) return 16;
        if (underlying == underlying17) return 17;
        if (underlying == underlying18) return 18;
        if (underlying == underlying19) return 19;
        if (underlying == underlying20) return 20;
        if (underlying == underlying21) return 21;
        if (underlying == underlying22) return 22;
        if (underlying == underlying23) return 23;
        if (underlying == underlying24) return 24;
        if (underlying == underlying25) return 25;
        if (underlying == underlying26) return 26;
        if (underlying == underlying27) return 27;
        if (underlying == underlying28) return 28;
        if (underlying == underlying29) return 29;
        return uint(-1);
    }
    function getSymbolHashIndex(bytes32 symbolHash) internal view returns (uint) {
        if (symbolHash == symbolHash00) return 0;
        if (symbolHash == symbolHash01) return 1;
        if (symbolHash == symbolHash02) return 2;
        if (symbolHash == symbolHash03) return 3;
        if (symbolHash == symbolHash04) return 4;
        if (symbolHash == symbolHash05) return 5;
        if (symbolHash == symbolHash06) return 6;
        if (symbolHash == symbolHash07) return 7;
        if (symbolHash == symbolHash08) return 8;
        if (symbolHash == symbolHash09) return 9;
        if (symbolHash == symbolHash10) return 10;
        if (symbolHash == symbolHash11) return 11;
        if (symbolHash == symbolHash12) return 12;
        if (symbolHash == symbolHash13) return 13;
        if (symbolHash == symbolHash14) return 14;
        if (symbolHash == symbolHash15) return 15;
        if (symbolHash == symbolHash16) return 16;
        if (symbolHash == symbolHash17) return 17;
        if (symbolHash == symbolHash18) return 18;
        if (symbolHash == symbolHash19) return 19;
        if (symbolHash == symbolHash20) return 20;
        if (symbolHash == symbolHash21) return 21;
        if (symbolHash == symbolHash22) return 22;
        if (symbolHash == symbolHash23) return 23;
        if (symbolHash == symbolHash24) return 24;
        if (symbolHash == symbolHash25) return 25;
        if (symbolHash == symbolHash26) return 26;
        if (symbolHash == symbolHash27) return 27;
        if (symbolHash == symbolHash28) return 28;
        if (symbolHash == symbolHash29) return 29;
        return uint(-1);
    }
    function getTokenConfig(uint i) public view returns (TokenConfig memory) {
        require(i < numTokens, "token config not found");
        return tokenConfigs[i];}
    function getTokenConfigBySymbol(string memory symbol) public view returns (TokenConfig memory) {
        return getTokenConfigBySymbolHash(keccak256(abi.encodePacked(symbol)));
    }
    function getTokenConfigBySymbolHash(bytes32 symbolHash) public view returns (TokenConfig memory) {
        uint index = getSymbolHashIndex(symbolHash);
        if (index != uint(-1)) {
            return getTokenConfig(index);
        }
        revert("token config not found");
    }
    function getTokenConfigBySLToken(address slToken) public view returns (TokenConfig memory) {
        uint index = getSLTokenIndex(slToken);
        if (index != uint(-1)) {
            return getTokenConfig(index);
        }
        return getTokenConfigByUnderlying(SLErc20(slToken).underlying());
    }
    function getTokenConfigByUnderlying(address underlying) public view returns (TokenConfig memory) {
        uint index = getUnderlyingIndex(underlying);
        if (index != uint(-1)) {
            return getTokenConfig(index);
        }
        revert("token config not found");
    }
}
pragma solidity ^0.6.10;
library FixedPoint {
    struct uq112x112 {
        uint224 _x;
    }
    function fraction(uint112 numerator, uint112 denominator) internal pure returns (uq112x112 memory) {
        require(denominator > 0, "FixedPoint: DIV_BY_ZERO");
        return uq112x112((uint224(numerator) << 112) / denominator);
    }
    function decode112with18(uq112x112 memory self) internal pure returns (uint) {
        return uint(self._x) / 5192296858534827;
    }
}
library UniswapV2OracleLibrary {
    using FixedPoint for *;
    function currentBlockTimestamp() internal view returns (uint32) {
        return uint32(block.timestamp % 2 ** 32);
    }
    function currentCumulativePrices(
        address pair
    ) internal view returns (uint price0Cumulative, uint price1Cumulative, uint32 blockTimestamp) {
        blockTimestamp = currentBlockTimestamp();
        price0Cumulative = IUniswapV2Pair(pair).price0CumulativeLast();
        price1Cumulative = IUniswapV2Pair(pair).price1CumulativeLast();
        (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast) = IUniswapV2Pair(pair).getReserves();
        if (blockTimestampLast != blockTimestamp) {
            uint32 timeElapsed = blockTimestamp - blockTimestampLast;
            price0Cumulative += uint(FixedPoint.fraction(reserve1, reserve0)._x) * timeElapsed;
            price1Cumulative += uint(FixedPoint.fraction(reserve0, reserve1)._x) * timeElapsed;
        }
    }
}
interface IUniswapV2Pair {
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
    function price0CumulativeLast() external view returns (uint);
    function price1CumulativeLast() external view returns (uint);
}
pragma solidity ^0.6.10;
struct Observation {
    uint timestamp;
    uint acc;
}
contract UniswapAnchoredView is UniswapConfig {
    using FixedPoint for *;
    OpenOraclePriceData public immutable priceData;
    uint public constant ethBaseUnit = 1e18;
    uint public constant expScale = 1e18;
    address public immutable reporter;
    uint public immutable upperBoundAnchorRatio;
    uint public immutable lowerBoundAnchorRatio;
    uint public immutable upperBoundAnchorRatio2;
    uint public immutable lowerBoundAnchorRatio2;
    uint public immutable anchorPeriod;
    mapping(bytes32 => uint) public prices;
    bool public reporterInvalidated;
    mapping(bytes32 => Observation) public oldUniswapObservations;
    mapping(bytes32 => Observation) public newUniswapObservations;
    mapping(bytes32 => Observation) public oldSashimiswapObservations;
    mapping(bytes32 => Observation) public newSashimiswapObservations;
    event PriceGuarded(string symbol, uint reporter, uint anchor);
    event PriceUpdated(string symbol, uint price);
    event AnchorPriceUpdated(string symbol, uint anchorPrice, uint oldTimestamp, uint newTimestamp);
    event UniswapWindowUpdated(bytes32 indexed symbolHash, uint oldTimestamp, uint newTimestamp, uint oldPrice, uint newPrice);
    event SashimiswapWindowUpdated(bytes32 indexed symbolHash, uint oldTimestamp, uint newTimestamp, uint oldPrice, uint newPrice);
    event ReporterInvalidated(address reporter);
    bytes32 constant ethHash = keccak256(abi.encodePacked("ETH"));
    bytes32 constant rotateHash = keccak256(abi.encodePacked("rotate"));
    constructor(OpenOraclePriceData priceData_,
                address reporter_,
                uint anchorToleranceMantissa_,
                uint anchorPeriod_,
                TokenConfig[] memory configs) UniswapConfig(configs) public {
        priceData = priceData_;
        reporter = reporter_;
        anchorPeriod = anchorPeriod_;
        upperBoundAnchorRatio = anchorToleranceMantissa_ > uint(-1) - 100e16 ? uint(-1) : 100e16 + anchorToleranceMantissa_;
        lowerBoundAnchorRatio = anchorToleranceMantissa_ < 100e16 ? 100e16 - anchorToleranceMantissa_ : 1;
        uint doubleAnchorToleranceMantissa = mul(anchorToleranceMantissa_, 2);
        upperBoundAnchorRatio2 = doubleAnchorToleranceMantissa > uint(-1) - 100e16 ? uint(-1) : 100e16 + doubleAnchorToleranceMantissa;
        lowerBoundAnchorRatio2 = doubleAnchorToleranceMantissa < 100e16 ? 100e16 - doubleAnchorToleranceMantissa : 1;
        for (uint i = 0; i < configs.length; i++) {
            TokenConfig memory config = configs[i];
            require(config.baseUnit > 0, "baseUnit must be greater than zero");
            address uniswapMarket = config.uniswapMarket;
            if (config.priceSource == PriceSource.REPORTER) {
                require(uniswapMarket != address(0), "reported prices must have an anchor");
                bytes32 symbolHash = config.symbolHash;
                uint uniswapCumulativePrice = currentCumulativePrice(config.uniswapMarket, config.isUniswapReversed);
                oldUniswapObservations[symbolHash].timestamp = block.timestamp;
                newUniswapObservations[symbolHash].timestamp = block.timestamp;
                oldUniswapObservations[symbolHash].acc = uniswapCumulativePrice;
                newUniswapObservations[symbolHash].acc = uniswapCumulativePrice;
                emit UniswapWindowUpdated(symbolHash, block.timestamp, block.timestamp, uniswapCumulativePrice, uniswapCumulativePrice);
                if(config.sashimiswapMarket != address(0)){
                    uint sashimiswapCumulativePrice = currentCumulativePrice(config.sashimiswapMarket, config.isSashimiswapReversed);
                    oldSashimiswapObservations[symbolHash].timestamp = block.timestamp;
                    newSashimiswapObservations[symbolHash].timestamp = block.timestamp;
                    oldSashimiswapObservations[symbolHash].acc = sashimiswapCumulativePrice;
                    newSashimiswapObservations[symbolHash].acc = sashimiswapCumulativePrice;
                    emit SashimiswapWindowUpdated(symbolHash, block.timestamp, block.timestamp, sashimiswapCumulativePrice, sashimiswapCumulativePrice);
                }
            } else {
                require(uniswapMarket == address(0), "only reported prices utilize an anchor");
            }
        }
    }
    function price(string memory symbol) external view returns (uint) {
        TokenConfig memory config = getTokenConfigBySymbol(symbol);
        return priceInternal(config);
    }
    function priceInternal(TokenConfig memory config) internal view returns (uint) {
        if (config.priceSource == PriceSource.REPORTER) return prices[config.symbolHash];
        if (config.priceSource == PriceSource.FIXED_USD) return config.fixedPrice;
        if (config.priceSource == PriceSource.FIXED_ETH) {
            uint usdPerEth = prices[ethHash];
            require(usdPerEth > 0, "ETH price not set, cannot convert to dollars");
            return mul(usdPerEth, config.fixedPrice) / ethBaseUnit;
        }
    }
    function getUnderlyingPrice(address slToken) external view returns (uint) {
        TokenConfig memory config = getTokenConfigBySLToken(slToken);
        return mul(1e30, priceInternal(config)) / config.baseUnit;
    }
    function postPrices(bytes[] calldata messages, bytes[] calldata signatures, string[] calldata symbols) external {
        require(messages.length == signatures.length, "messages and signatures must be 1:1");
        for (uint i = 0; i < messages.length; i++) {
            priceData.put(messages[i], signatures[i]);
        }
        uint ethPrice = fetchEthPrice();
        for (uint i = 0; i < symbols.length; i++) {
            postPriceInternal(symbols[i], ethPrice);
        }
    }
    function postPriceInternal(string memory symbol, uint ethPrice) internal {
        TokenConfig memory config = getTokenConfigBySymbol(symbol);
        require(config.priceSource == PriceSource.REPORTER, "only reporter prices get posted");
        bytes32 symbolHash = keccak256(abi.encodePacked(symbol));
        uint reporterPrice = priceData.getPrice(reporter, symbol);
        uint anchorPrice;
        if (symbolHash == ethHash) {
            anchorPrice = ethPrice;
        } else {
            anchorPrice = fetchAnchorPrice(symbol, config, ethPrice);
        }
        if (reporterInvalidated) {
            prices[symbolHash] = anchorPrice;
            emit PriceUpdated(symbol, anchorPrice);
        } else if (isWithinAnchor(reporterPrice, anchorPrice, config)) {
            prices[symbolHash] = reporterPrice;
            emit PriceUpdated(symbol, reporterPrice);
        } else {
            emit PriceGuarded(symbol, reporterPrice, anchorPrice);
        }
    }
    function isWithinAnchor(uint reporterPrice, uint anchorPrice, TokenConfig memory config) internal view returns (bool) {
        if (reporterPrice > 0) {
            uint anchorRatio = mul(anchorPrice, 100e16) / reporterPrice;
            if(config.isDoubleAnchorTolerance){
                return anchorRatio <= upperBoundAnchorRatio2 && anchorRatio >= lowerBoundAnchorRatio2;
            }
            return anchorRatio <= upperBoundAnchorRatio && anchorRatio >= lowerBoundAnchorRatio;
        }
        return false;
    }
    function currentCumulativePrice(address swapMarket, bool isSwapReversed) internal view returns (uint) {
        (uint cumulativePrice0, uint cumulativePrice1,) = UniswapV2OracleLibrary.currentCumulativePrices(swapMarket);
        if (isSwapReversed) {
            return cumulativePrice1;
        } else {
            return cumulativePrice0;
        }
    }
    function fetchEthPrice() internal returns (uint) {
        return fetchAnchorPrice("ETH", getTokenConfigBySymbolHash(ethHash), ethBaseUnit);
    }
    function fetchAnchorPrice(string memory symbol, TokenConfig memory config, uint conversionFactor) internal virtual returns (uint) {
        (uint nowCumulativePrice, uint oldCumulativePrice, uint oldTimestamp) = pokeUniswapWindowValues(config.symbolHash, config.uniswapMarket,config.isUniswapReversed);
        uint priceAverage = getPriceAverage(nowCumulativePrice, oldCumulativePrice, oldTimestamp);
        if(config.sashimiswapMarket != address(0)){
            (uint nowSashimiswapCumulativePrice, uint oldSashimiswapCumulativePrice, uint oldSashimiswapTimestamp) = pokeSashimiswapWindowValues(config.symbolHash, config.sashimiswapMarket,config.isSashimiswapReversed);
            uint sashimiswapPriceAverage = getPriceAverage(nowSashimiswapCumulativePrice, oldSashimiswapCumulativePrice, oldSashimiswapTimestamp);
            if(sashimiswapPriceAverage > 0){
                priceAverage = (mul(priceAverage, config.uniswapWeight) + mul(sashimiswapPriceAverage, config.sashimiswapWeight)) / 10000;
            }
        }
        uint unscaledPriceMantissa = mul(priceAverage, conversionFactor);
        uint anchorPrice;
        if (config.isUniswapReversed) {
            anchorPrice = unscaledPriceMantissa / config.baseUnit;
        } else {
            anchorPrice = mul(unscaledPriceMantissa, config.baseUnit) / ethBaseUnit / expScale;
        }
        emit AnchorPriceUpdated(symbol, anchorPrice, oldTimestamp, block.timestamp);
        return anchorPrice;
    }
    function getPriceAverage(uint nowCumulativePrice, uint oldCumulativePrice, uint oldTimestamp) internal view returns (uint){
        require(block.timestamp > oldTimestamp, "now must come after before");
        uint timeElapsed = block.timestamp - oldTimestamp;
        FixedPoint.uq112x112 memory priceAverage = FixedPoint.uq112x112(uint224((nowCumulativePrice - oldCumulativePrice) / timeElapsed));
        uint rawSwapPriceMantissa = priceAverage.decode112with18();
        return rawSwapPriceMantissa;
    }
    function pokeUniswapWindowValues(bytes32 symbolHash, address swapMarket,bool isSwapReversed) internal returns (uint, uint, uint) {
        uint cumulativePrice = currentCumulativePrice(swapMarket, isSwapReversed);
        Observation memory newObservation = newUniswapObservations[symbolHash];
        uint timeElapsed = block.timestamp - newObservation.timestamp;
        if (timeElapsed >= anchorPeriod) {
            oldUniswapObservations[symbolHash].timestamp = newObservation.timestamp;
            oldUniswapObservations[symbolHash].acc = newObservation.acc;
            newUniswapObservations[symbolHash].timestamp = block.timestamp;
            newUniswapObservations[symbolHash].acc = cumulativePrice;
            emit UniswapWindowUpdated(symbolHash, newObservation.timestamp, block.timestamp, newObservation.acc, cumulativePrice);
        }
        return (cumulativePrice, oldUniswapObservations[symbolHash].acc, oldUniswapObservations[symbolHash].timestamp);
    }
    function pokeSashimiswapWindowValues(bytes32 symbolHash, address swapMarket,bool isSwapReversed) internal returns (uint, uint, uint) {
        uint cumulativePrice = currentCumulativePrice(swapMarket, isSwapReversed);
        Observation memory newObservation = newSashimiswapObservations[symbolHash];
        uint timeElapsed = block.timestamp - newObservation.timestamp;
        if (timeElapsed >= anchorPeriod) {
            oldSashimiswapObservations[symbolHash].timestamp = newObservation.timestamp;
            oldSashimiswapObservations[symbolHash].acc = newObservation.acc;
            newSashimiswapObservations[symbolHash].timestamp = block.timestamp;
            newSashimiswapObservations[symbolHash].acc = cumulativePrice;
            emit SashimiswapWindowUpdated(symbolHash, newObservation.timestamp, block.timestamp, newObservation.acc, cumulativePrice);
        }
        return (cumulativePrice, oldSashimiswapObservations[symbolHash].acc, oldSashimiswapObservations[symbolHash].timestamp);
    }
    function invalidateReporter(bytes memory message, bytes memory signature) external {
        (string memory decodedMessage, ) = abi.decode(message, (string, address));
        require(keccak256(abi.encodePacked(decodedMessage)) == rotateHash, "invalid message must be 'rotate'");
        require(source(message, signature) == reporter, "invalidation message must come from the reporter");
        reporterInvalidated = true;
        emit ReporterInvalidated(reporter);
    }
    function source(bytes memory message, bytes memory signature) public pure returns (address) {
        (bytes32 r, bytes32 s, uint8 v) = abi.decode(signature, (bytes32, bytes32, uint8));
        bytes32 hash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", keccak256(message)));
        return ecrecover(hash, v, r, s);
    }
    function mul(uint a, uint b) internal pure returns (uint) {
        if (a == 0) return 0;
        uint c = a * b;
        require(c / a == b, "multiplication overflow");
        return c;
    }
}