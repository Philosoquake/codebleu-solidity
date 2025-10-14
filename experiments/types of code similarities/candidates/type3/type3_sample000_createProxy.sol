// Type 3 Candidate for: ref_sample000_createProxy.sol
// Structural Modifications: Extract assembly to separate block, change control flow, add intermediate variable

function createProxy(address singleton, bytes memory data) public returns (GnosisSafeProxy proxy) {
    GnosisSafeProxy newProxy = new GnosisSafeProxy(singleton);
    proxy = newProxy;
    
    bool hasData = data.length > 0;
    if (!hasData) {
        emit ProxyCreation(proxy, singleton);
        return proxy;
    }
    
    // Execute initialization call
    assembly {
        let dataLocation := add(data, 0x20)
        let dataSize := mload(data)
        let callSuccess := call(gas(), proxy, 0, dataLocation, dataSize, 0, 0)
        if eq(callSuccess, 0) {
            revert(0, 0)
        }
    }
    
    emit ProxyCreation(proxy, singleton);
}

