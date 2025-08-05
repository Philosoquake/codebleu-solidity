#!/usr/bin/env python3
"""
AI-based Solidity Contract Classifier

This module provides intelligent contract classification based on contract content
analysis using pattern matching and keyword analysis.
"""

import re
import json
from typing import Dict, List, Tuple, Optional
from dataclasses import dataclass
from pathlib import Path

@dataclass
class ContractType:
    """Contract type definition with patterns and keywords."""
    name: str
    display_name: str
    keywords: List[str]
    patterns: List[str]
    description: str
    confidence_threshold: float = 0.6

class ContractClassifier:
    """AI-based contract classifier for Solidity smart contracts."""
    
    def __init__(self):
        self.contract_types = self._initialize_contract_types()
    
    def _initialize_contract_types(self) -> Dict[str, ContractType]:
        """Initialize contract type definitions with patterns and keywords."""
        return {
            "basic_contracts": ContractType(
                name="basic_contracts",
                display_name="Basic Contracts",
                keywords=[
                    "owner", "admin", "pause", "unpause", "upgrade", "initialize",
                    "set", "get", "update", "modifier", "onlyOwner", "constructor",
                    "public", "private", "internal", "external", "view", "pure",
                    "require", "assert", "revert", "mapping", "struct", "enum",
                    "event", "payable", "returns", "contract", "function"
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
                    r"bool\s+public\s+\w+"
                ],
                confidence_threshold=0.45,
                description="Basic utility contracts with simple functionality, owner controls, and standard Solidity patterns"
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
                    "balanceOfBatch", "safeBatchTransferFrom", "uri", "NFT"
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
                    # ERC-1155 patterns
                    r"function\s+balanceOf\s*\(\s*address\s+account,\s*uint256\s+id\s*\)",
                    r"function\s+balanceOfBatch\s*\(",
                    r"function\s+safeBatchTransferFrom\s*\("
                ],
                confidence_threshold=0.25,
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
                    "auctioneer", "reservePrice"
                ],
                patterns=[
                    # Governance patterns
                    r"function\s+propose\s*\(",
                    r"function\s+vote\s*\(",
                    r"function\s+execute\s*\(",
                    r"struct\s+Proposal",
                    r"mapping\s*\(\s*uint256\s*=>\s*Proposal\s*\)\s+proposals",
                    # Staking patterns
                    r"function\s+stake\s*\(",
                    r"function\s+unstake\s*\(",
                    r"function\s+claim\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+stakedBalance",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+rewards",
                    # Multi-sig patterns
                    r"mapping\s*\(\s*address\s*=>\s*bool\s*\)\s+isOwner",
                    r"function\s+confirm\s*\(",
                    r"function\s+revoke\s*\(",
                    r"function\s+execute\s*\(",
                    r"uint256\s+public\s+required",
                    # Auction patterns
                    r"function\s+placeBid\s*\(",
                    r"function\s+endAuction\s*\(",
                    r"function\s+withdraw\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+bids",
                    r"address\s+public\s+highestBidder"
                ],
                confidence_threshold=0.25,
                description="Complex contracts including governance, staking, multi-signature wallets, and auctions"
            ),
            
            "advanced_contracts": ContractType(
                name="advanced_contracts",
                display_name="Advanced Contracts",
                keywords=[
                    "borrow", "lend", "repay", "collateral", "interest", "liquidation",
                    "borrowRate", "supplyRate", "totalBorrows", "totalSupply", "reserves",
                    "swap", "addLiquidity", "removeLiquidity", "k", "price", "router",
                    "factory", "pair", "liquidity", "fee", "amm", "defi", "lending",
                    "yield", "flash", "flashloan", "oracle", "pricefeed", "chainlink"
                ],
                patterns=[
                    # DeFi Lending patterns
                    r"function\s+borrow\s*\(",
                    r"function\s+repay\s*\(",
                    r"function\s+liquidate\s*\(",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+borrowBalance",
                    r"mapping\s*\(\s*address\s*=>\s*uint256\s*\)\s+collateral",
                    # AMM patterns
                    r"function\s+swap\s*\(",
                    r"function\s+addLiquidity\s*\(",
                    r"function\s+removeLiquidity\s*\(",
                    r"uint256\s+public\s+reserve0",
                    r"uint256\s+public\s+reserve1",
                    # Flash loan patterns
                    r"function\s+flash\s*\(",
                    r"function\s+flashloan\s*\(",
                    # Oracle patterns
                    r"oracle\s+\w+",
                    r"pricefeed\s+\w+",
                    r"chainlink\s+\w+",
                    # Advanced DeFi patterns
                    r"yield\s+farming",
                    r"liquidity\s+mining",
                    r"governance\s+token"
                ],
                confidence_threshold=0.3,
                description="Advanced DeFi contracts including lending protocols, AMMs, flash loans, and oracles"
            )
        }
    
    def classify_contract(self, contract_content: str) -> Dict[str, any]:
        """
        Classify a Solidity contract based on its content.
        
        Args:
            contract_content: The Solidity contract source code
            
        Returns:
            Dictionary with classification results
        """
        if not contract_content or not isinstance(contract_content, str):
            return self._get_unknown_classification()
        
        contract_content = contract_content.strip()
        if len(contract_content) < 50:
            return self._get_unknown_classification()
        
        # Normalize content for analysis
        normalized_content = self._normalize_content(contract_content)
        
        # Analyze each contract type
        type_scores = {}
        for type_name, contract_type in self.contract_types.items():
            score = self._calculate_type_score(normalized_content, contract_type)
            type_scores[type_name] = score
        
        # Find the best match
        best_type = max(type_scores.items(), key=lambda x: x[1])
        best_type_name, best_score = best_type
        
        # Get classification result - be more lenient with classification
        if best_score >= self.contract_types[best_type_name].confidence_threshold:
            return {
                "contract_type": best_type_name,
                "display_name": self.contract_types[best_type_name].display_name,
                "confidence": best_score,
                "description": self.contract_types[best_type_name].description,
                "all_scores": type_scores,
                "classification_method": "ai_pattern_analysis"
            }
        elif best_score >= 0.3:  # Higher threshold for fallback classification
            # Check if we have any specific indicators before defaulting to basic
            normalized_content = self._normalize_content(contract_content)
            
            # Check for token indicators
            token_indicators = ["transfer", "balanceOf", "allowance", "totalSupply", "name", "symbol", "decimals"]
            token_patterns = [r"function\s+transfer", r"mapping.*balanceOf", r"event\s+Transfer"]
            
            token_keyword_matches = sum(1 for keyword in token_indicators if keyword.lower() in normalized_content)
            token_pattern_matches = sum(1 for pattern in token_patterns if re.search(pattern, normalized_content, re.IGNORECASE))
            
            if token_keyword_matches >= 2 or token_pattern_matches >= 1:
                return {
                    "contract_type": "token_contracts",
                    "display_name": "Token Contracts",
                    "confidence": best_score,
                    "description": "Token contracts including ERC-20, ERC-721, ERC-1155 and other token standards",
                    "all_scores": type_scores,
                    "classification_method": "ai_pattern_analysis_fallback_token"
                }
            
            # Check for complex indicators
            complex_indicators = ["proposal", "vote", "stake", "governance", "auction", "multisig"]
            complex_patterns = [r"function\s+propose", r"function\s+vote", r"function\s+stake"]
            
            complex_keyword_matches = sum(1 for keyword in complex_indicators if keyword.lower() in normalized_content)
            complex_pattern_matches = sum(1 for pattern in complex_patterns if re.search(pattern, normalized_content, re.IGNORECASE))
            
            if complex_keyword_matches >= 2 or complex_pattern_matches >= 1:
                return {
                    "contract_type": "complex_contracts",
                    "display_name": "Complex Contracts",
                    "confidence": best_score,
                    "description": "Complex contracts including governance, staking, multi-signature wallets, and auctions",
                    "all_scores": type_scores,
                    "classification_method": "ai_pattern_analysis_fallback_complex"
                }
            
            # Check for advanced indicators
            advanced_indicators = ["borrow", "lend", "swap", "amm", "defi", "flash", "oracle"]
            advanced_patterns = [r"function\s+borrow", r"function\s+swap", r"function\s+flash"]
            
            advanced_keyword_matches = sum(1 for keyword in advanced_indicators if keyword.lower() in normalized_content)
            advanced_pattern_matches = sum(1 for pattern in advanced_patterns if re.search(pattern, normalized_content, re.IGNORECASE))
            
            if advanced_keyword_matches >= 2 or advanced_pattern_matches >= 1:
                return {
                    "contract_type": "advanced_contracts",
                    "display_name": "Advanced Contracts",
                    "confidence": best_score,
                    "description": "Advanced DeFi contracts including lending protocols, AMMs, flash loans, and oracles",
                    "all_scores": type_scores,
                    "classification_method": "ai_pattern_analysis_fallback_advanced"
                }
            
            # Default to basic contracts only if no specific indicators found
            return {
                "contract_type": "basic_contracts",
                "display_name": "Basic Contracts",
                "confidence": best_score,
                "description": "Basic utility contracts with simple functionality, owner controls, and standard Solidity patterns",
                "all_scores": type_scores,
                "classification_method": "ai_pattern_analysis_fallback_basic"
            }
        else:
            return self._get_unknown_classification()
    
    def _normalize_content(self, content: str) -> str:
        """Normalize contract content for analysis."""
        # Remove comments
        content = re.sub(r'//.*$', '', content, flags=re.MULTILINE)
        content = re.sub(r'/\*.*?\*/', '', content, flags=re.DOTALL)
        
        # Remove extra whitespace
        content = re.sub(r'\s+', ' ', content)
        
        # Convert to lowercase for keyword matching
        return content.lower()
    
    def _calculate_type_score(self, normalized_content: str, contract_type: ContractType) -> float:
        """Calculate confidence score for a contract type."""
        score = 0.0
        total_checks = 0
        
        # Check keywords
        keyword_matches = 0
        for keyword in contract_type.keywords:
            if keyword.lower() in normalized_content:
                keyword_matches += 1
        total_checks += len(contract_type.keywords)
        
        # Check patterns
        pattern_matches = 0
        for pattern in contract_type.patterns:
            if re.search(pattern, normalized_content, re.IGNORECASE):
                pattern_matches += 1
        total_checks += len(contract_type.patterns)
        
        # Calculate weighted score with improved algorithm
        if total_checks > 0:
            keyword_weight = 0.35
            pattern_weight = 0.65  # Patterns are more important for classification
            
            keyword_score = keyword_matches / len(contract_type.keywords) if contract_type.keywords else 0
            pattern_score = pattern_matches / len(contract_type.patterns) if contract_type.patterns else 0
            
            # Base score
            score = (keyword_score * keyword_weight) + (pattern_score * pattern_weight)
            
            # Penalize basic contracts if they have token/complex/advanced patterns
            if contract_type.name == "basic_contracts":
                # Check if contract has token patterns (should not be basic)
                token_indicators = ["transfer", "balanceOf", "allowance", "totalSupply", "name", "symbol", "decimals"]
                token_patterns = [r"function\s+transfer", r"mapping.*balanceOf", r"event\s+Transfer"]
                
                token_keyword_matches = sum(1 for keyword in token_indicators if keyword.lower() in normalized_content)
                token_pattern_matches = sum(1 for pattern in token_patterns if re.search(pattern, normalized_content, re.IGNORECASE))
                
                if token_keyword_matches >= 2 or token_pattern_matches >= 1:
                    score *= 0.5  # Reduce score for basic contracts with token indicators
            
            # Boost score for contracts with multiple strong indicators
            if keyword_matches >= 3 and pattern_matches >= 2:
                score = min(score * 1.3, 1.0)
            
            # Special boost for token contracts with specific token patterns
            if contract_type.name == "token_contracts" and pattern_matches >= 3:
                score = min(score * 1.4, 1.0)
            
            # Special boost for complex contracts with governance/staking patterns
            if contract_type.name == "complex_contracts" and pattern_matches >= 2:
                score = min(score * 1.3, 1.0)
            
            # Special boost for advanced contracts with DeFi patterns
            if contract_type.name == "advanced_contracts" and pattern_matches >= 2:
                score = min(score * 1.3, 1.0)
        
        return min(score, 1.0)
    
    def _get_unknown_classification(self) -> Dict[str, any]:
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

# Global classifier instance
contract_classifier = ContractClassifier()

def classify_solidity_contract(contract_content: str) -> Dict[str, any]:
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

if __name__ == "__main__":
    # Test the classifier
    test_contract = """
    // SPDX-License-Identifier: MIT
    pragma solidity ^0.8.0;
    
    contract TestToken {
        string public name = "Test Token";
        string public symbol = "TEST";
        uint8 public decimals = 18;
        uint256 public totalSupply;
        
        mapping(address => uint256) public balanceOf;
        mapping(address => mapping(address => uint256)) public allowance;
        
        function transfer(address to, uint256 amount) public returns (bool) {
            require(balanceOf[msg.sender] >= amount, "Insufficient balance");
            balanceOf[msg.sender] -= amount;
            balanceOf[to] += amount;
            return true;
        }
        
        function approve(address spender, uint256 amount) public returns (bool) {
            allowance[msg.sender][spender] = amount;
            return true;
        }
        
        function transferFrom(address from, address to, uint256 amount) public returns (bool) {
            require(balanceOf[from] >= amount, "Insufficient balance");
            require(allowance[from][msg.sender] >= amount, "Insufficient allowance");
            balanceOf[from] -= amount;
            balanceOf[to] += amount;
            allowance[from][msg.sender] -= amount;
            return true;
        }
    }
    """
    
    result = classify_solidity_contract(test_contract)
    print("Classification Result:")
    print(json.dumps(result, indent=2)) 