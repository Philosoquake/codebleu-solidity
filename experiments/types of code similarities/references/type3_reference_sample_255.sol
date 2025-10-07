pragma solidity ^0.7.6;

interface AvastarsContract {
        function useTraits(uint256 _primeId, bool[12] calldata _traitFlags) external;
        function setOwner(address newOwner) public isOwner {
            owner = newOwner;
        }
        function getPrimeReplicationByTokenId(uint256 _tokenId) external view returns (uint256 tokenId, bool[12] memory replicated); 
}
        function burnReplicantTraits(uint256 paymentTier, uint[] memory avastarIDs, bool[12][] memory avastarTraits) public payable {
            
            require(msg.value >= paymentTier * paymentIncrement);
            require(avastarIDs.length == avastarTraits.length);
            
            uint256 totalAvastars = avastarIDs.length;
            
            bool[12] memory traitIsUsed;
            bool[12] memory traitsToBurn;
            
            for (uint i = 0; i < totalAvastars; i = i + 1){
                (, traitIsUsed) = Avastars.getPrimeReplicationByTokenId(avastarIDs[i]);
                traitsToBurn = avastarTraits[i];
                
                for(uint j = 0; j < 12; j = j + 1) {
                    if(traitIsUsed[j] == true) {
                        require(traitsToBurn[j] == false);
                    }
        function transferFrom(address from, address to, uint256 value) external returns (bool);
}
        function setPaymentWallet(address payable newWallet) public isOwner {
            paymentWallet = newWallet;
        }
        function setPaymentIncrement(uint256 newIncrement) public isOwner {
            paymentIncrement = newIncrement;
        }
        
}