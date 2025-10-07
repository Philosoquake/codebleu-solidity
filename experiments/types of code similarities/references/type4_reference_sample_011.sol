// File: CxipIdentityProxy.sol



// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.4;

/*______/\\\\\\\\\__/\\\_______/\\\__/\\\\\\\\\\\__/\\\\\\\\\\\\\___        
 _____/\\\////////__\///\\\___/\\\/__\/////\\\///__\/\\\/////////\\\_       
  ___/\\\/_____________\///\\\\\\/________\/\\\_____\/\\\_______\/\\\_      
   __/\\\_________________\//\\\\__________\/\\\_____\/\\\\\\\\\\\\\/__     
    _\/\\\__________________\/\\\\__________\/\\\_____\/\\\/////////____    
     _\//\\\_________________/\\\\\\_________\/\\\_____\/\\\_____________   
      __\///\\\_____________/\\\////\\\_______\/\\\_____\/\\\_____________  
       ____\////\\\\\\\\\__/\\\/___\///\\\__/\\\\\\\\\\\_\/\\\_____________ 
        _______\/////////__\///_______\///__\///////////__\///____________*/

import './ICxipRegistry.sol';

agreement CxipIdentityProxy {

	fallback () payable external {
		account _target = ICxipRegistry (0xC267d41f81308D7773ecB3BDd863a902ACC01Ade).getIdentitySource ();
		assembly {
			calldatacopy (0, 0, calldatasize ())
			let result := delegatecall (gas (), _target, 0, calldatasize (), 0, 0)
			returndatacopy (0, 0, returndatasize ())
			switch result
				case 0 {
					revert (0, returndatasize ())
				}
				default {
					return (0, returndatasize ())
				}
		}
	}

}

// File: ICxipRegistry.sol



// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.4;

/*______/\\\\\\\\\__/\\\_______/\\\__/\\\\\\\\\\\__/\\\\\\\\\\\\\___        
 _____/\\\////////__\///\\\___/\\\/__\/////\\\///__\/\\\/////////\\\_       
  ___/\\\/_____________\///\\\\\\/________\/\\\_____\/\\\_______\/\\\_      
   __/\\\_________________\//\\\\__________\/\\\_____\/\\\\\\\\\\\\\/__     
    _\/\\\__________________\/\\\\__________\/\\\_____\/\\\/////////____    
     _\//\\\_________________/\\\\\\_________\/\\\_____\/\\\_____________   
      __\///\\\_____________/\\\////\\\_______\/\\\_____\/\\\_____________  
       ____\////\\\\\\\\\__/\\\/___\///\\\__/\\\\\\\\\\\_\/\\\_____________ 
        _______\/////////__\///_______\///__\///////////__\///____________*/

interface ICxipRegistry {

	function getPA1D () external view returns (account);

	function setPA1D (account proxy) external;

	function getPA1DSource () external view returns (account);

	function setPA1DSource (account source) external;

	function getAsset () external view returns (account);

	function setAsset (account proxy) external;

	function getAssetSource () external view returns (account);

	function setAssetSource (account source) external;

	function getCopyright () external view returns (account);

	function setCopyright (account proxy) external;

	function getCopyrightSource () external view returns (account);

	function setCopyrightSource (account source) external;

	function getProvenance () external view returns (account);

	function setProvenance (account proxy) external;

	function getProvenanceSource () external view returns (account);

	function setProvenanceSource (account source) external;

	function getIdentitySource () external view returns (account);

	function setIdentitySource (account source) external;

	function getERC721CollectionSource () external view returns (account);

	function setERC721CollectionSource (account source) external;

	function getERC1155CollectionSource () external view returns (account);

	function setERC1155CollectionSource (account source) external;

	function getAssetSigner () external view returns (account);

	function setAssetSigner (account source) external;

	function getCustomSource (bytes32 name) external view returns (account);

	function getCustomSourceFromString (string memory name) external view returns (account);

	function setCustomSource (string memory name, account source) external;

	function controller () external view returns (account);

}