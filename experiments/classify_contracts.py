#!/usr/bin/env python3
"""
Classify and Organize Solidity Contracts

This script classifies all contracts in the dataset/ directory by type and 
organizes them into subdirectories for better analysis.

Classification Categories:
- Basic Contracts: Utility, factory, proxy contracts
- Token Contracts: ERC-20, ERC-721, ERC-1155 tokens
- Complex Contracts: Governance, staking, multi-sig, auctions
- Advanced Contracts: DeFi protocols, AMMs, lending, flash loans

Usage:
    python classify_contracts.py
    
    Or import as module:
    from classify_contracts import classify_solidity_contract
    
Output:
    - Organizes contracts into dataset/[type]/ subdirectories
    - Saves classification results to contract_classification_results.json
    - Displays comprehensive summary statistics
"""

import re
import json
from typing import Dict, List, Tuple, Optional, Any
from dataclasses import dataclass
from pathlib import Path
from collections import Counter

@dataclass
class ContractType:
    """Enhanced contract type definition with patterns and keywords."""
    name: str
    display_name: str
    keywords: List[str]
    patterns: List[str]
    strong_patterns: List[str]  # High-confidence patterns
    weak_patterns: List[str]    # Low-confidence patterns
    anti_patterns: List[str]    # Patterns that indicate this is NOT this type
    description: str
    confidence_threshold: float = 0.6
    min_contract_size: int = 100  # Minimum lines for reliable classification

class EnhancedContractClassifier:
    """Enhanced AI-based contract classifier for Solidity smart contracts."""
    
    def __init__(self):
        self.contract_types = self._initialize_contract_types()
        self.common_libraries = self._initialize_common_libraries()
        self.classification_cache = {}  # Cache for performance
        self.stats = {
            "total_classified": 0,
            "type_counts": {},
            "confidence_distribution": {"high": 0, "medium": 0, "low": 0, "unknown": 0}
        }
    
    def _initialize_common_libraries(self) -> Dict[str, List[str]]:
        """Initialize common Solidity libraries and frameworks."""
        return {
            "openzeppelin": [
                "@openzeppelin/contracts", "OpenZeppelin", "openzeppelin",
                "ERC20", "ERC721", "ERC1155", "Ownable", "Pausable", "ReentrancyGuard"
            ],
            "hardhat": ["hardhat", "Hardhat", "HH"],
            "foundry": ["forge", "Foundry", "cast", "anvil"],
            "chainlink": ["@chainlink/contracts", "Chainlink", "chainlink", "oracle"],
            "uniswap": ["@uniswap", "Uniswap", "uniswap", "swap", "router"],
            "aave": ["@aave", "Aave", "aave", "lending", "borrow"],
            "compound": ["@compound", "Compound", "compound", "cToken"]
        }
    
    def _initialize_contract_types(self) -> Dict[str, ContractType]:
        """Initialize enhanced contract type definitions."""
        return {
            "basic_contracts": ContractType(
                name="basic_contracts",
                display_name="Basic Contracts",
                keywords=[
                    "owner", "admin", "pause", "unpause", "upgrade", "initialize",
                    "set", "get", "update", "modifier", "onlyOwner", "constructor",
                    "public", "private", "internal", "external", "view", "pure",
                    "require", "assert", "revert", "mapping", "struct", "enum",
                    "event", "payable", "returns", "contract", "function",
                    "factory", "clone", "create", "deploy", "assembly", "proxy",
                    "forwarder", "multicall", "batch", "utility", "helper"
                ],
                patterns=[
                    r"address\s+public\s+owner",
                    r"modifier\s+onlyOwner",
                    r"function\s+pause\s*\(",
                    r"function\s+unpause\s*\(",
                    r"bool\s+public\s+paused",
                    r"constructor\s*\(",
                    r"function\s+set\w*\s*\(",
                    r"function\s+get\w*\s*\(",
                    r"function\s+update\w*\s*\(",
                    r"modifier\s+\w+",
                    r"event\s+\w+\s*\(",
                    r"contract\s+\w+\s*\{",
                    r"function\s+\w+\s*\(",
                    r"require\s*\(",
                    r"assert\s*\(",
                    r"revert\s*\(",
                    r"mapping\s*\(",
                    r"struct\s+\w+",
                    r"enum\s+\w+",
                    r"uint256\s+public\s+\w+",
                    r"string\s+public\s+\w+",
                    r"bool\s+public\s+\w+",
                    # Factory and utility patterns
                    r"function\s+create\w*\s*\(",
                    r"function\s+deploy\w*\s*\(",
                    r"function\s+clone\w*\s*\(",
                    r"assembly\s*\{",
                    r"contract\s+\w+Factory",
                    r"contract\s+\w+Proxy",
                    r"contract\s+CloneFactory",
                    # Proxy-specific patterns
                    r"fallback\s*\(\s*\)\s*external\s+payable",
                    r"receive\s*\(\s*\)\s*external\s+payable",
                    r"delegatecall\s*\(",
                    r"implementation\s*=",
                    r"address\s+implementation",
                    # Forwarder patterns
                    r"contract\s+\w+Forwarder",
                    r"function\s+execute\s*\(",
                    r"function\s+executeBatch\s*\(",
                    # Utility patterns
                    r"function\s+multicall\s*\(",
                    r"function\s+batch\w*\s*\(",
                    r"library\s+\w+",
                    r"interface\s+\w+"
                ],
                strong_patterns=[
                    r"contract\s+\w+Proxy\s*\{",
                    r"contract\s+\w+Factory\s*\{",
                    r"contract\s+\w+Forwarder\s*\{",
                    r"library\s+\w+\s*\{",
                    r"fallback\s*\(\s*\)\s*external\s+payable",
                    r"delegatecall\s*\(",
                    r"assembly\s*\{"
                ],
                weak_patterns=[
                    r"function\s+\w+\s*\(",
                    r"mapping\s*\(",
                    r"struct\s+\w+",
                    r"event\s+\w+\s*\("
                ],
                anti_patterns=[
                    r"function\s+transfer\s*\(\s*address\s+to",
                    r"function\s+balanceOf\s*\(",
                    r"function\s+totalSupply\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+balanceOf",
                    r"string\s+public\s+name\s*=",
                    r"string\s+public\s+symbol\s*=",
                    r"uint8\s+public\s+decimals\s*=",
                    r"function\s+propose\s*\(",
                    r"function\s+vote\s*\(",
                    r"function\s+stake\s*\(",
                    r"function\s+borrow\s*\(",
                    r"function\s+swap\s*\("
                ],
                confidence_threshold=0.25,
                min_contract_size=50,
                description="Basic utility contracts with simple functionality, owner controls, factory patterns, proxies, and standard Solidity patterns"
            ),
            
            "token_contracts": ContractType(
                name="token_contracts",
                display_name="Token Contracts",
                keywords=[
                    "transfer", "transferFrom", "approve", "allowance", "balanceOf",
                    "totalSupply", "mint", "burn", "decimals", "symbol", "name",
                    "IERC20", "ERC20", "ERC721", "ERC1155", "token", "fungible", "non-fungible",
                    "balances", "allowances", "tokenId", "ownerOf", "safeTransferFrom",
                    "getApproved", "isApprovedForAll", "setApprovalForAll", "tokenURI",
                    "balanceOfBatch", "safeBatchTransferFrom", "uri", "NFT", "tokenURI",
                    "royalties", "metadata", "collection", "series", "mint", "burn"
                ],
                patterns=[
                    # ERC-20 patterns
                    r"function\s+transfer\s*\(\s*address\s+to",
                    r"function\s+transferFrom\s*\(\s*address\s+from",
                    r"function\s+approve\s*\(\s*address\s+spender",
                    r"function\s+allowance\s*\(",
                    r"function\s+balanceOf\s*\(",
                    r"function\s+totalSupply\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+balanceOf",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+balances",
                    r"mapping\s*\(\s*address\s*=>\s*mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s*\)\s+allowance",
                    r"string\s+public\s+name\s*=",
                    r"string\s+public\s+symbol\s*=",
                    r"uint8\s+public\s+decimals\s*=",
                    r"totalSupply\s*=",
                    r"balanceOf\[",
                    r"allowance\[",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+public\s+balanceOf",
                    r"mapping\s*\(\s*address\s*=>\s*mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s*\)\s+public\s+allowance",
                    r"event\s+Transfer\s*\(",
                    r"event\s+Approval\s*\(",
                    # ERC-721 patterns
                    r"function\s+ownerOf\s*\(\s*uint256\s+tokenId\s*\)",
                    r"function\s+tokenURI\s*\(\s*uint256\s+tokenId\s*\)",
                    r"function\s+getApproved\s*\(\s*uint256\s+tokenId\s*\)",
                    r"mapping\s*\(\s*uint256\s*=>\s*address\s*\)\s+_owners",
                    r"mapping\s*\(\s*uint256\s*=>\s*string\s*\)\s+_tokenURIs",
                    r"function\s+safeTransferFrom\s*\(",
                    r"function\s+setApprovalForAll\s*\(",
                    r"function\s+isApprovedForAll\s*\(",
                    # ERC-1155 patterns
                    r"function\s+balanceOf\s*\(\s*address\s+account,\s*uint256\s+id\s*\)",
                    r"function\s+balanceOfBatch\s*\(",
                    r"function\s+safeBatchTransferFrom\s*\(",
                    # NFT-specific patterns
                    r"function\s+mint\s*\(",
                    r"function\s+burn\s*\(",
                    r"function\s+tokenURI\s*\(",
                    r"mapping\s*\(\s*uint256\s*=>\s*string\s*\)\s+_tokenURIs",
                    r"string\s+baseURI",
                    r"function\s+setBaseURI\s*\(",
                    # Royalty patterns
                    r"function\s+royaltyInfo\s*\(",
                    r"function\s+getRaribleV2Royalties\s*\(",
                    r"mapping\s*\(\s*uint256\s*=>\s*LibPart\.Part\[\]\s*\)\s+royalties"
                ],
                strong_patterns=[
                    r"contract\s+\w+Token\s*\{",
                    r"contract\s+\w+NFT\s*\{",
                    r"contract\s+\w+ERC\w+\s*\{",
                    r"function\s+transfer\s*\(\s*address\s+to",
                    r"function\s+balanceOf\s*\(",
                    r"function\s+totalSupply\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+balanceOf",
                    r"string\s+public\s+name\s*=",
                    r"string\s+public\s+symbol\s*=",
                    r"uint8\s+public\s+decimals\s*=",
                    r"function\s+ownerOf\s*\(\s*uint256\s+tokenId\s*\)",
                    r"function\s+tokenURI\s*\(\s*uint256\s+tokenId\s*\)",
                    r"event\s+Transfer\s*\(",
                    r"event\s+Approval\s*\("
                ],
                weak_patterns=[
                    r"function\s+\w+\s*\(",
                    r"mapping\s*\(",
                    r"uint256\s+public\s+\w+",
                    r"address\s+public\s+\w+"
                ],
                anti_patterns=[
                    r"function\s+propose\s*\(",
                    r"function\s+vote\s*\(",
                    r"function\s+stake\s*\(",
                    r"function\s+borrow\s*\(",
                    r"function\s+swap\s*\(",
                    r"function\s+execute\s*\(",
                    r"function\s+confirm\s*\(",
                    r"function\s+placeBid\s*\("
                ],
                confidence_threshold=0.25,
                min_contract_size=100,
                description="Token contracts including ERC-20, ERC-721, ERC-1155 and other token standards"
            ),
            
            "complex_contracts": ContractType(
                name="complex_contracts",
                display_name="Complex Contracts",
                keywords=[
                    "proposal", "vote", "governance", "quorum", "executor", "proposer",
                    "votingPower", "delegate", "propose", "execute", "cancel", "queue",
                    "stake", "unstake", "reward", "claim", "staking", "rewards",
                    "stakedBalance", "rewardRate", "lastUpdateTime", "rewardPerToken",
                    "owners", "required", "confirm", "revoke", "submit", "confirmations",
                    "threshold", "multisig", "wallet", "bid", "auction", "highestBidder",
                    "highestBid", "endTime", "startTime", "placeBid", "withdraw", "endAuction",
                    "auctioneer", "reservePrice", "timelock", "guardian", "council"
                ],
                patterns=[
                    # Governance patterns
                    r"function\s+propose\s*\(",
                    r"function\s+vote\s*\(",
                    r"function\s+execute\s*\(",
                    r"function\s+cancel\s*\(",
                    r"function\s+queue\s*\(",
                    r"struct\s+Proposal",
                    r"mapping\s*\(\s*uint256\s*=>\s*Proposal\s*\)\s+proposals",
                    r"uint256\s+public\s+proposalCount",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+votingPower",
                    r"function\s+delegate\s*\(",
                    # Staking patterns
                    r"function\s+stake\s*\(",
                    r"function\s+unstake\s*\(",
                    r"function\s+claim\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+stakedBalance",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+rewards",
                    r"uint256\s+public\s+rewardRate",
                    r"uint256\s+public\s+lastUpdateTime",
                    r"function\s+rewardPerToken\s*\(",
                    # Multi-sig patterns
                    r"mapping\s*\(\s*address\s*=>\s*bool\s*\)\s+isOwner",
                    r"function\s+confirm\s*\(",
                    r"function\s+revoke\s*\(",
                    r"function\s+execute\s*\(",
                    r"uint256\s+public\s+required",
                    r"mapping\s*\(\s*bytes32\s*=>\s*mapping\s*\(\s*address\s*=>\s*bool\s*\)\s*\)\s+confirmations",
                    # Auction patterns
                    r"function\s+placeBid\s*\(",
                    r"function\s+endAuction\s*\(",
                    r"function\s+withdraw\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+bids",
                    r"address\s+public\s+highestBidder",
                    r"uint256\s+public\s+highestBid",
                    r"uint256\s+public\s+endTime",
                    r"uint256\s+public\s+startTime",
                    r"uint256\s+public\s+reservePrice",
                    # Timelock patterns
                    r"function\s+queueTransaction\s*\(",
                    r"function\s+executeTransaction\s*\(",
                    r"uint256\s+public\s+delay",
                    r"mapping\s*\(\s*bytes32\s*=>\s*uint256\s*\)\s+queuedTransactions"
                ],
                strong_patterns=[
                    r"contract\s+\w+Governor\s*\{",
                    r"contract\s+\w+Timelock\s*\{",
                    r"contract\s+\w+MultiSig\s*\{",
                    r"contract\s+\w+Staking\s*\{",
                    r"contract\s+\w+Auction\s*\{",
                    r"function\s+propose\s*\(",
                    r"function\s+vote\s*\(",
                    r"function\s+stake\s*\(",
                    r"function\s+placeBid\s*\(",
                    r"struct\s+Proposal",
                    r"mapping\s*\(\s*uint256\s*=>\s*Proposal\s*\)\s+proposals"
                ],
                weak_patterns=[
                    r"function\s+\w+\s*\(",
                    r"mapping\s*\(",
                    r"uint256\s+public\s+\w+",
                    r"address\s+public\s+\w+"
                ],
                anti_patterns=[
                    r"function\s+transfer\s*\(\s*address\s+to",
                    r"function\s+balanceOf\s*\(",
                    r"function\s+totalSupply\s*\(",
                    r"string\s+public\s+name\s*=",
                    r"string\s+public\s+symbol\s*=",
                    r"function\s+borrow\s*\(",
                    r"function\s+swap\s*\(",
                    r"function\s+addLiquidity\s*\("
                ],
                confidence_threshold=0.25,
                min_contract_size=150,
                description="Complex contracts including governance, staking, multi-signature wallets, timelocks, and auctions"
            ),
            
            "advanced_contracts": ContractType(
                name="advanced_contracts",
                display_name="Advanced Contracts",
                keywords=[
                    "borrow", "lend", "repay", "collateral", "interest", "liquidation",
                    "borrowRate", "supplyRate", "totalBorrows", "totalSupply", "reserves",
                    "swap", "addLiquidity", "removeLiquidity", "k", "price", "router",
                    "factory", "pair", "liquidity", "fee", "amm", "defi", "lending",
                    "yield", "flash", "flashloan", "oracle", "pricefeed", "chainlink",
                    "reward", "rewards", "accrue", "flywheel", "booster", "strategy",
                    "claim", "claimRewards", "accrueRewards", "rewardsAccrued",
                    "vault", "strategy", "harvest", "compound", "rebalance", "rewards",
                    "leverage", "margin", "position", "liquidate", "healthFactor"
                ],
                patterns=[
                    # DeFi Lending patterns
                    r"function\s+borrow\s*\(",
                    r"function\s+repay\s*\(",
                    r"function\s+liquidate\s*\(",
                    r"function\s+supply\s*\(",
                    r"function\s+withdraw\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+borrowBalance",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+collateral",
                    r"uint256\s+public\s+borrowRate",
                    r"uint256\s+public\s+supplyRate",
                    r"uint256\s+public\s+totalBorrows",
                    r"uint256\s+public\s+totalSupply",
                    r"uint256\s+public\s+reserves",
                    # AMM patterns
                    r"function\s+swap\s*\(",
                    r"function\s+addLiquidity\s*\(",
                    r"function\s+removeLiquidity\s*\(",
                    r"uint256\s+public\s+reserve0",
                    r"uint256\s+public\s+reserve1",
                    r"uint256\s+public\s+k",
                    r"uint256\s+public\s+price0CumulativeLast",
                    r"uint256\s+public\s+price1CumulativeLast",
                    # Flash loan patterns
                    r"function\s+flash\s*\(",
                    r"function\s+flashloan\s*\(",
                    r"function\s+flashSwap\s*\(",
                    # Oracle patterns
                    r"oracle\s+\w+",
                    r"pricefeed\s+\w+",
                    r"chainlink\s+\w+",
                    r"AggregatorV3Interface",
                    r"function\s+latestRoundData\s*\(",
                    # Advanced DeFi patterns
                    r"yield\s+farming",
                    r"liquidity\s+mining",
                    r"governance\s+token",
                    # Rewards and flywheel patterns
                    r"function\s+accrue\s*\(",
                    r"function\s+claimRewards\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+rewardsAccrued",
                    r"contract\s+\w+Flywheel",
                    r"contract\s+\w+Rewards",
                    r"event\s+AccrueRewards",
                    r"event\s+ClaimRewards",
                    # Vault and Strategy patterns
                    r"function\s+harvest\s*\(",
                    r"function\s+compound\s*\(",
                    r"function\s+rebalance\s*\(",
                    r"function\s+deposit\s*\(",
                    r"function\s+withdraw\s*\(",
                    r"uint256\s+public\s+totalAssets",
                    r"uint256\s+public\s+totalDebt",
                    # Leverage and Margin patterns
                    r"function\s+leverage\s*\(",
                    r"function\s+deleverage\s*\(",
                    r"function\s+openPosition\s*\(",
                    r"function\s+closePosition\s*\(",
                    r"uint256\s+public\s+leverageRatio",
                    r"uint256\s+public\s+healthFactor"
                ],
                strong_patterns=[
                    r"contract\s+\w+Lending\s*\{",
                    r"contract\s+\w+AMM\s*\{",
                    r"contract\s+\w+Router\s*\{",
                    r"contract\s+\w+Factory\s*\{",
                    r"contract\s+\w+Vault\s*\{",
                    r"contract\s+\w+Strategy\s*\{",
                    r"contract\s+\w+Flywheel\s*\{",
                    r"function\s+borrow\s*\(",
                    r"function\s+swap\s*\(",
                    r"function\s+addLiquidity\s*\(",
                    r"function\s+flash\s*\(",
                    r"function\s+accrue\s*\(",
                    r"AggregatorV3Interface",
                    r"uint256\s+public\s+reserve0",
                    r"uint256\s+public\s+reserve1"
                ],
                weak_patterns=[
                    r"function\s+\w+\s*\(",
                    r"mapping\s*\(",
                    r"uint256\s+public\s+\w+",
                    r"address\s+public\s+\w+"
                ],
                anti_patterns=[
                    r"function\s+transfer\s*\(\s*address\s+to",
                    r"function\s+balanceOf\s*\(",
                    r"function\s+totalSupply\s*\(",
                    r"string\s+public\s+name\s*=",
                    r"string\s+public\s+symbol\s*=",
                    r"function\s+propose\s*\(",
                    r"function\s+vote\s*\(",
                    r"function\s+stake\s*\("
                ],
                confidence_threshold=0.3,
                min_contract_size=200,
                description="Advanced DeFi contracts including lending protocols, AMMs, flash loans, oracles, vaults, and yield strategies"
            )
        }
    
    def classify_contract(self, contract_content: str, contract_name: str = None) -> Dict[str, Any]:
        """
        Enhanced classification of a Solidity contract based on its content.
        
        Args:
            contract_content: The Solidity contract source code
            contract_name: Optional name of the contract for caching
            
        Returns:
            Dictionary with classification results
        """
        # Check cache first
        if contract_name and contract_name in self.classification_cache:
            return self.classification_cache[contract_name]
        
        if not contract_content or not isinstance(contract_content, str):
            result = self._get_unknown_classification()
        else:
            contract_content = contract_content.strip()
            if len(contract_content) < 30:
                result = self._get_unknown_classification()
            else:
                # Analyze contract structure
                contract_analysis = self._analyze_contract_structure(contract_content)
                
                # Normalize content for analysis
                normalized_content = self._normalize_content(contract_content)
                
                # Analyze each contract type with enhanced scoring
                type_scores = {}
                for type_name, contract_type in self.contract_types.items():
                    score = self._calculate_enhanced_type_score(
                        normalized_content, contract_type, contract_analysis
                    )
                    type_scores[type_name] = score
                
                # Find the best match
                best_type = max(type_scores.items(), key=lambda x: x[1])
                best_type_name, best_score = best_type
                
                # Enhanced classification logic with adaptive thresholds
                adaptive_threshold = self._get_adaptive_threshold(best_type_name, contract_analysis)
                
                if best_score >= adaptive_threshold:
                    result = self._create_classification_result(
                        best_type_name, best_score, type_scores, "enhanced_ai_analysis"
                    )
                elif best_score >= 0.15:  # Lower threshold for fallback
                    result = self._fallback_classification(normalized_content, type_scores, best_score)
                else:
                    result = self._get_unknown_classification()
        
        # Update statistics
        self._update_stats(result)
        
        # Cache result if contract name provided
        if contract_name:
            self.classification_cache[contract_name] = result
            
        return result
    
    def _analyze_contract_structure(self, content: str) -> Dict[str, Any]:
        """Analyze contract structure for better classification."""
        lines = content.split('\n')
        line_count = len(lines)
        
        # Count various elements
        function_count = len(re.findall(r'function\s+\w+\s*\(', content))
        contract_count = len(re.findall(r'contract\s+\w+', content))
        interface_count = len(re.findall(r'interface\s+\w+', content))
        library_count = len(re.findall(r'library\s+\w+', content))
        
        # Analyze imports and dependencies
        imports = re.findall(r'import\s+["\']([^"\']+)["\']', content)
        import_analysis = self._analyze_imports(imports)
        
        # Analyze contract inheritance
        inheritance = re.findall(r'contract\s+\w+\s+is\s+([^{]+)', content)
        
        # Analyze function complexity
        complex_functions = len(re.findall(r'function\s+\w+[^{]*\{[^}]*assembly[^}]*\}', content, re.DOTALL))
        
        return {
            "line_count": line_count,
            "function_count": function_count,
            "contract_count": contract_count,
            "interface_count": interface_count,
            "library_count": library_count,
            "imports": imports,
            "import_analysis": import_analysis,
            "inheritance": inheritance,
            "complex_functions": complex_functions,
            "is_small_contract": line_count < 100,
            "is_large_contract": line_count > 1000,
            "has_assembly": "assembly" in content.lower(),
            "has_imports": len(imports) > 0
        }
    
    def _analyze_imports(self, imports: List[str]) -> Dict[str, Any]:
        """Analyze imports to identify libraries and frameworks."""
        analysis = {
            "libraries": {},
            "total_imports": len(imports),
            "has_openzeppelin": False,
            "has_chainlink": False,
            "has_uniswap": False,
            "has_aave": False,
            "has_compound": False
        }
        
        for imp in imports:
            imp_lower = imp.lower()
            for lib_name, lib_keywords in self.common_libraries.items():
                if any(keyword.lower() in imp_lower for keyword in lib_keywords):
                    analysis["libraries"][lib_name] = analysis["libraries"].get(lib_name, 0) + 1
                    if lib_name == "openzeppelin":
                        analysis["has_openzeppelin"] = True
                    elif lib_name == "chainlink":
                        analysis["has_chainlink"] = True
                    elif lib_name == "uniswap":
                        analysis["has_uniswap"] = True
                    elif lib_name == "aave":
                        analysis["has_aave"] = True
                    elif lib_name == "compound":
                        analysis["has_compound"] = True
        
        return analysis
    
    def _calculate_enhanced_type_score(self, normalized_content: str, contract_type: ContractType, 
                                     contract_analysis: Dict[str, Any]) -> float:
        """Calculate enhanced confidence score for a contract type."""
        score = 0.0
        
        # Check keywords
        keyword_matches = sum(1 for keyword in contract_type.keywords 
                            if keyword.lower() in normalized_content)
        keyword_score = keyword_matches / len(contract_type.keywords) if contract_type.keywords else 0
        
        # Check patterns with different weights
        strong_pattern_matches = sum(1 for pattern in contract_type.strong_patterns 
                                   if re.search(pattern, normalized_content, re.IGNORECASE))
        pattern_matches = sum(1 for pattern in contract_type.patterns 
                            if re.search(pattern, normalized_content, re.IGNORECASE))
        weak_pattern_matches = sum(1 for pattern in contract_type.weak_patterns 
                                 if re.search(pattern, normalized_content, re.IGNORECASE))
        
        # Check anti-patterns (penalize)
        anti_pattern_matches = sum(1 for pattern in contract_type.anti_patterns 
                                 if re.search(pattern, normalized_content, re.IGNORECASE))
        
        # Calculate weighted pattern score
        strong_pattern_score = strong_pattern_matches / len(contract_type.strong_patterns) if contract_type.strong_patterns else 0
        pattern_score = pattern_matches / len(contract_type.patterns) if contract_type.patterns else 0
        weak_pattern_score = weak_pattern_matches / len(contract_type.weak_patterns) if contract_type.weak_patterns else 0
        
        # Weighted combination
        pattern_score = (strong_pattern_score * 0.6 + pattern_score * 0.3 + weak_pattern_score * 0.1)
        
        # Base score
        keyword_weight = 0.25
        pattern_weight = 0.75
        score = (keyword_score * keyword_weight) + (pattern_score * pattern_weight)
        
        # Apply anti-pattern penalty
        if anti_pattern_matches > 0:
            penalty = min(anti_pattern_matches * 0.2, 0.8)  # Max 80% penalty
            score *= (1 - penalty)
        
        # Size-based adjustments
        if contract_analysis["line_count"] < contract_type.min_contract_size:
            score *= 0.7  # Reduce confidence for small contracts
        
        # Library-based boosts
        if contract_type.name == "token_contracts" and contract_analysis["import_analysis"]["has_openzeppelin"]:
            score = min(score * 1.2, 1.0)
        
        if contract_type.name == "advanced_contracts" and contract_analysis["import_analysis"]["has_chainlink"]:
            score = min(score * 1.15, 1.0)
        
        # Inheritance-based adjustments
        inheritance_text = " ".join(contract_analysis["inheritance"]).lower()
        if contract_type.name == "token_contracts" and any(token in inheritance_text for token in ["erc20", "erc721", "erc1155"]):
            score = min(score * 1.3, 1.0)
        
        # Function complexity adjustments
        if contract_analysis["complex_functions"] > 0 and contract_type.name == "advanced_contracts":
            score = min(score * 1.1, 1.0)
        
        return min(score, 1.0)
    
    def _fallback_classification(self, normalized_content: str, type_scores: Dict[str, float], 
                               best_score: float) -> Dict[str, Any]:
        """Enhanced fallback classification logic."""
        # Check for specific indicators with higher confidence
        if self._has_strong_token_indicators(normalized_content):
            return self._create_classification_result(
                "token_contracts", best_score, type_scores, "fallback_token_analysis"
            )
        
        if self._has_strong_complex_indicators(normalized_content):
            return self._create_classification_result(
                "complex_contracts", best_score, type_scores, "fallback_complex_analysis"
            )
        
        if self._has_strong_advanced_indicators(normalized_content):
            return self._create_classification_result(
                "advanced_contracts", best_score, type_scores, "fallback_advanced_analysis"
            )
        
        # Default to basic contracts
        return self._create_classification_result(
            "basic_contracts", best_score, type_scores, "fallback_basic_analysis"
        )
    
    def _has_strong_token_indicators(self, content: str) -> bool:
        """Check for strong token contract indicators."""
        strong_indicators = [
            r"function\s+transfer\s*\(\s*address\s+to",
            r"function\s+balanceOf\s*\(",
            r"function\s+totalSupply\s*\(",
            r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+balanceOf",
            r"string\s+public\s+name\s*=",
            r"string\s+public\s+symbol\s*=",
            r"uint8\s+public\s+decimals\s*=",
            r"function\s+ownerOf\s*\(\s*uint256\s+tokenId\s*\)",
            r"event\s+Transfer\s*\("
        ]
        
        matches = sum(1 for pattern in strong_indicators if re.search(pattern, content, re.IGNORECASE))
        return matches >= 2
    
    def _has_strong_complex_indicators(self, content: str) -> bool:
        """Check for strong complex contract indicators."""
        strong_indicators = [
            r"function\s+propose\s*\(",
            r"function\s+vote\s*\(",
            r"function\s+stake\s*\(",
            r"function\s+placeBid\s*\(",
            r"struct\s+Proposal",
            r"mapping\s*\(\s*uint256\s*=>\s*Proposal\s*\)\s+proposals"
        ]
        
        matches = sum(1 for pattern in strong_indicators if re.search(pattern, content, re.IGNORECASE))
        return matches >= 2
    
    def _has_strong_advanced_indicators(self, content: str) -> bool:
        """Check for strong advanced contract indicators."""
        strong_indicators = [
            r"function\s+borrow\s*\(",
            r"function\s+swap\s*\(",
            r"function\s+addLiquidity\s*\(",
            r"function\s+flash\s*\(",
            r"function\s+accrue\s*\(",
            r"AggregatorV3Interface",
            r"uint256\s+public\s+reserve0",
            r"uint256\s+public\s+reserve1"
        ]
        
        matches = sum(1 for pattern in strong_indicators if re.search(pattern, content, re.IGNORECASE))
        return matches >= 2
    
    def _create_classification_result(self, contract_type: str, confidence: float, 
                                    all_scores: Dict[str, float], method: str) -> Dict[str, Any]:
        """Create a standardized classification result."""
        return {
            "contract_type": contract_type,
            "display_name": self.contract_types[contract_type].display_name,
            "confidence": confidence,
            "description": self.contract_types[contract_type].description,
            "all_scores": all_scores,
            "classification_method": method
        }
    
    def _normalize_content(self, content: str) -> str:
        """Enhanced content normalization."""
        # Remove comments
        content = re.sub(r'//.*$', '', content, flags=re.MULTILINE)
        content = re.sub(r'/\*.*?\*/', '', content, flags=re.DOTALL)
        
        # Remove SPDX and pragma lines
        content = re.sub(r'// SPDX-License-Identifier:.*$', '', content, flags=re.MULTILINE)
        content = re.sub(r'pragma solidity.*$', '', content, flags=re.MULTILINE)
        
        # Remove import statements
        content = re.sub(r'import\s+["\'][^"\']+["\'];?', '', content)
        
        # Remove extra whitespace
        content = re.sub(r'\s+', ' ', content)
        
        # Convert to lowercase for keyword matching
        return content.lower()
    
    def _get_unknown_classification(self) -> Dict[str, Any]:
        """Return classification for unknown contract type."""
        return {
            "contract_type": "unknown",
            "display_name": "Unknown",
            "confidence": 0.0,
            "description": "Contract type could not be determined",
            "all_scores": {},
            "classification_method": "unknown"
        }
    
    def get_all_contract_types(self) -> List[Dict[str, str]]:
        """Get list of all available contract types for UI."""
        return [
            {
                "value": type_name,
                "label": contract_type.display_name,
                "description": contract_type.description
            }
            for type_name, contract_type in self.contract_types.items()
        ]
    
    def _get_adaptive_threshold(self, contract_type_name: str, contract_analysis: Dict[str, Any]) -> float:
        """Get adaptive confidence threshold based on contract characteristics."""
        base_threshold = self.contract_types[contract_type_name].confidence_threshold
        
        # Adjust threshold based on contract size
        line_count = contract_analysis["line_count"]
        if line_count < 100:
            return base_threshold * 0.7  # Lower threshold for small contracts
        elif line_count > 1000:
            return base_threshold * 1.1  # Higher threshold for large contracts
        else:
            return base_threshold
    
    def _update_stats(self, result: Dict[str, Any]):
        """Update classification statistics."""
        self.stats["total_classified"] += 1
        
        contract_type = result["contract_type"]
        confidence = result["confidence"]
        
        # Update type counts
        if contract_type not in self.stats["type_counts"]:
            self.stats["type_counts"][contract_type] = 0
        self.stats["type_counts"][contract_type] += 1
        
        # Update confidence distribution
        if confidence >= 0.7:
            self.stats["confidence_distribution"]["high"] += 1
        elif confidence >= 0.4:
            self.stats["confidence_distribution"]["medium"] += 1
        elif confidence > 0:
            self.stats["confidence_distribution"]["low"] += 1
        else:
            self.stats["confidence_distribution"]["unknown"] += 1
    
    def classify_dataset(self, dataset_path: str) -> Dict[str, Any]:
        """
        Classify all contracts in a dataset directory.
        
        Args:
            dataset_path: Path to the dataset directory
            
        Returns:
            Dictionary with classification results for all contracts
        """
        dataset_path = Path(dataset_path)
        if not dataset_path.exists():
            raise ValueError(f"Dataset path does not exist: {dataset_path}")
        
        results = {
            "contracts": {},
            "summary": {},
            "statistics": self.stats.copy()
        }
        
        # Find all Solidity files
        sol_files = list(dataset_path.rglob("*.sol"))
        total_files = len(sol_files)
        
        print(f" Classifying {total_files} contracts...")
        
        for i, file_path in enumerate(sol_files, 1):
            try:
                with open(file_path, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                # Classify the contract
                classification = self.classify_contract(content, file_path.name)
                
                # Store result
                results["contracts"][file_path.name] = {
                    "path": str(file_path),
                    "classification": classification,
                    "size": len(content.split('\n'))
                }
                
                # Progress update
                if i % 50 == 0 or i == total_files:
                    print(f"   Progress: {i}/{total_files} ({i/total_files*100:.1f}%)")
                    
            except Exception as e:
                print(f"  Error processing {file_path.name}: {e}")
                results["contracts"][file_path.name] = {
                    "path": str(file_path),
                    "classification": self._get_unknown_classification(),
                    "size": 0,
                    "error": str(e)
                }
        
        # Generate summary
        results["summary"] = self._generate_summary(results["contracts"])
        results["statistics"] = self.stats.copy()
        
        return results
    
    def _generate_summary(self, contracts: Dict[str, Any]) -> Dict[str, Any]:
        """Generate summary statistics from classification results."""
        summary = {
            "total_contracts": len(contracts),
            "by_type": {},
            "by_confidence": {"high": 0, "medium": 0, "low": 0, "unknown": 0},
            "size_distribution": {"small": 0, "medium": 0, "large": 0},
            "top_contracts_by_confidence": [],
            "problematic_contracts": []
        }
        
        # Analyze each contract
        for contract_name, contract_data in contracts.items():
            classification = contract_data["classification"]
            contract_type = classification["contract_type"]
            confidence = classification["confidence"]
            size = contract_data["size"]
            
            # Count by type
            if contract_type not in summary["by_type"]:
                summary["by_type"][contract_type] = {"count": 0, "avg_confidence": 0, "confidences": []}
            summary["by_type"][contract_type]["count"] += 1
            summary["by_type"][contract_type]["confidences"].append(confidence)
            
            # Count by confidence
            if confidence >= 0.7:
                summary["by_confidence"]["high"] += 1
            elif confidence >= 0.4:
                summary["by_confidence"]["medium"] += 1
            elif confidence > 0:
                summary["by_confidence"]["low"] += 1
            else:
                summary["by_confidence"]["unknown"] += 1
            
            # Size distribution
            if size < 200:
                summary["size_distribution"]["small"] += 1
            elif size < 1000:
                summary["size_distribution"]["medium"] += 1
            else:
                summary["size_distribution"]["large"] += 1
            
            # Track high-confidence contracts
            if confidence >= 0.8:
                summary["top_contracts_by_confidence"].append({
                    "name": contract_name,
                    "type": contract_type,
                    "confidence": confidence
                })
            
            # Track problematic contracts
            if confidence == 0 or "error" in contract_data:
                summary["problematic_contracts"].append({
                    "name": contract_name,
                    "type": contract_type,
                    "confidence": confidence,
                    "error": contract_data.get("error", "Unknown")
                })
        
        # Calculate average confidences
        for contract_type, data in summary["by_type"].items():
            if data["confidences"]:
                data["avg_confidence"] = sum(data["confidences"]) / len(data["confidences"])
            del data["confidences"]  # Remove raw data to save space
        
        # Sort top contracts by confidence
        summary["top_contracts_by_confidence"].sort(key=lambda x: x["confidence"], reverse=True)
        summary["top_contracts_by_confidence"] = summary["top_contracts_by_confidence"][:20]  # Top 20
        
        return summary
    
    def organize_dataset_by_type(self, dataset_path: str, output_path: str = None) -> Dict[str, Any]:
        """
        Organize dataset contracts into folders by their classification type.
        
        Args:
            dataset_path: Path to the input dataset directory
            output_path: Path to create organized folders (defaults to dataset_path + '_organized')
            
        Returns:
            Dictionary with organization results
        """
        dataset_path = Path(dataset_path)
        if output_path is None:
            output_path = dataset_path.parent / f"{dataset_path.name}_organized"
        else:
            output_path = Path(output_path)
        
        # Create organized directory structure
        output_path.mkdir(exist_ok=True)
        
        # Classify all contracts first
        classification_results = self.classify_dataset(dataset_path)
        
        # Create type directories and copy files
        organization_results = {
            "organized_path": str(output_path),
            "type_directories": {},
            "copied_files": {},
            "errors": []
        }
        
        for contract_name, contract_data in classification_results["contracts"].items():
            try:
                classification = contract_data["classification"]
                contract_type = classification["contract_type"]
                source_path = Path(contract_data["path"])
                
                # Create type directory if it doesn't exist
                type_dir = output_path / contract_type
                type_dir.mkdir(exist_ok=True)
                
                if contract_type not in organization_results["type_directories"]:
                    organization_results["type_directories"][contract_type] = 0
                
                # Copy file to appropriate directory
                dest_path = type_dir / source_path.name
                import shutil
                shutil.copy2(source_path, dest_path)
                
                organization_results["type_directories"][contract_type] += 1
                
                if contract_type not in organization_results["copied_files"]:
                    organization_results["copied_files"][contract_type] = []
                organization_results["copied_files"][contract_type].append(contract_name)
                
            except Exception as e:
                organization_results["errors"].append({
                    "contract": contract_name,
                    "error": str(e)
                })
        
        return organization_results

# Global classifier instance
contract_classifier = EnhancedContractClassifier()

def classify_solidity_contract(contract_content: str) -> Dict[str, Any]:
    """
    Convenience function to classify a Solidity contract.
    
    Args:
        contract_content: The Solidity contract source code
        
    Returns:
        Classification result dictionary
    """
    return contract_classifier.classify_contract(contract_content)

def get_contract_types() -> List[Dict[str, str]]:
    """
    Get list of all available contract types.
    
    Returns:
        List of contract type dictionaries
    """
    return contract_classifier.get_all_contract_types()

def classify_dataset_contracts(dataset_path: str, save_results: bool = True) -> Dict[str, Any]:
    """
    Convenience function to classify all contracts in a dataset.
    
    Args:
        dataset_path: Path to the dataset directory
        save_results: Whether to save results to a JSON file
        
    Returns:
        Dictionary with classification results
    """
    results = contract_classifier.classify_dataset(dataset_path)
    
    if save_results:
        import json
        from datetime import datetime
        
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        results_file = Path(dataset_path).parent / "classification_data" / "contract_classification_results.json"
        
        with open(results_file, 'w') as f:
            json.dump(results, f, indent=2)
        
        print(f" Results saved to: {results_file}")
    
    return results

def organize_dataset_by_type(dataset_path: str, output_path: str = None) -> Dict[str, Any]:
    """
    Convenience function to organize dataset by contract types.
    
    Args:
        dataset_path: Path to the input dataset directory
        output_path: Path to create organized folders
        
    Returns:
        Dictionary with organization results
    """
    return contract_classifier.organize_dataset_by_type(dataset_path, output_path)

if __name__ == "__main__":
    # Test the enhanced classifier
    test_contract = """
    // SPDX-License-Identifier: MIT
    pragma solidity ^0.8.0;
    
    import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
    import "@openzeppelin/contracts/access/Ownable.sol";
    
    contract TestToken is ERC20, Ownable {
        constructor() ERC20("Test Token", "TEST") {}
        
        function mint(address to, uint256 amount) public onlyOwner {
            _mint(to, amount);
        }
        
        function transfer(address to, uint256 amount) public override returns (bool) {
            return super.transfer(to, amount);
        }
    }
    """
    
    result = classify_solidity_contract(test_contract)
    print("Enhanced Classification Result:")
    print(json.dumps(result, indent=2)) 