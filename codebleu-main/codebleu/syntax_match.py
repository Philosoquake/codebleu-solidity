# Copyright (c) Microsoft Corporation.
# Licensed under the MIT license.

from tree_sitter import Parser

from .parser import (
    DFG_csharp,
    DFG_go,
    DFG_java,
    DFG_javascript,
    DFG_php,
    DFG_python,
    DFG_ruby,
    DFG_solidity,
)
from .utils import get_tree_sitter_language

dfg_function = {
    "python": DFG_python,
    "java": DFG_java,
    "ruby": DFG_ruby,
    "go": DFG_go,
    "php": DFG_php,
    "javascript": DFG_javascript,
    "c_sharp": DFG_csharp,
    "solidity": DFG_solidity,
}


def calc_syntax_match(references, candidate, lang):
    return corpus_syntax_match([references], [candidate], lang)


def corpus_syntax_match(references, candidates, lang, tree_sitter_language=None):
    if not tree_sitter_language:
        try:
            tree_sitter_language = get_tree_sitter_language(lang)
        except Exception as e:
            print(f"Warning: Syntax match calculation failed for {lang}: {str(e)}")
            return 0.0

    parser = Parser()
    try:
        parser.language = tree_sitter_language
    except Exception as e:
        print(f"Warning: Syntax match calculation failed for {lang}: {str(e)}")
        return 0.0
    total_candidate_matches = 0
    total_reference_subtrees = 0

    for i in range(len(candidates)):
        references_sample = references[i]
        candidate = candidates[i]
        
        # Process candidate once
        # Comments are now removed centrally in calc_codebleu function
        candidate_tree = parser.parse(bytes(candidate, "utf8")).root_node
        cand_subtrees = get_structural_subtrees(candidate_tree)
        
        # Process all references for this candidate
        all_ref_subtrees = set()
        for reference in references_sample:
            # Comments are now removed centrally in calc_codebleu function
            reference_tree = parser.parse(bytes(reference, "utf8")).root_node
            ref_subtrees = get_structural_subtrees(reference_tree)
            all_ref_subtrees.update(ref_subtrees)
        
        # Count matches: candidate subtrees that appear in any reference
        candidate_matches = sum(1 for subtree in cand_subtrees if subtree in all_ref_subtrees)
        
        total_candidate_matches += candidate_matches
        total_reference_subtrees += len(all_ref_subtrees)

    if total_reference_subtrees == 0:
        return 0.0
    
    return total_candidate_matches / total_reference_subtrees


def get_structural_subtrees(root_node):
    """Extract structural subtrees, excluding leaf nodes and focusing on syntax structure"""
    subtrees = set()
    
    def traverse(node):
        # Skip leaf nodes (no children)
        if len(node.children) == 0:
            return
        
        # Create structural representation (type only, not content)
        # This focuses on syntax structure, not variable names/literals
        structural_repr = create_structural_representation(node)
        subtrees.add(structural_repr)
        
        # Recursively process children
        for child in node.children:
            traverse(child)
    
    traverse(root_node)
    return subtrees


def create_structural_representation(node):
    """Create a structural representation focusing on syntax, not content
    Enhanced for Solidity with contract-specific normalization"""
    # Use node type instead of full string representation
    # This excludes variable names and literals as per paper
    if len(node.children) == 0:
        return node.type
    
    # Create hierarchical structure representation
    children_types = []
    for child in node.children:
        if len(child.children) > 0:  # Only include non-leaf children
            children_types.append(create_structural_representation(child))
        else:
            children_types.append(child.type)  # Leaf nodes just contribute their type
    
    # Canonicalize the representation to handle equivalent structures
    canonical_repr = canonicalize_structure(node.type, children_types)
    
    return canonical_repr


def canonicalize_structure(node_type, children_types):
    """
    Canonicalize structural representations to handle equivalent syntactic constructs.
    This helps identify equivalent code structures that differ only in minor details.
    
    IMPROVEMENT: Enhanced AST Pattern Equivalence
    - Recognizes for ↔ while loop equivalence
    - Recognizes require ↔ if/revert equivalence
    - Normalizes intermediate variable patterns
    """
    # IMPROVEMENT 2A: Normalize loop constructs (for ↔ while ↔ do-while)
    if node_type in ["for_statement", "while_statement", "do_while_statement"]:
        # All loops are equivalent at structural level
        node_type = "loop_construct"
        # Focus on loop body, not initialization/condition details
        normalized_children = []
        for child_type in children_types:
            if child_type not in ["variable_declaration", "update_expression", "binary_expression"]:
                normalized_children.append(child_type)
        children_types = normalized_children
    
    # IMPROVEMENT 2B: Normalize validation constructs (require ↔ if/revert)
    if node_type == "call_expression":
        # Check if this is a require/assert call
        if any("require" in str(ct) or "assert" in str(ct) for ct in children_types):
            node_type = "validation_construct"
    elif node_type == "if_statement":
        # Check if this is if + revert pattern (equivalent to require)
        if any("revert" in str(ct) for ct in children_types):
            node_type = "validation_construct"
    
    # Sort children for commutative operations to ensure consistent representation
    if node_type in ["binary_expression", "expression", "parenthesized_expression"]:
        # For expressions, sort children to handle commutative operations
        children_types = sorted(children_types)
    
    # Solidity-specific structural normalization
    if node_type == "function_definition":
        # Focus on the core function structure, not parameter details
        core_children = []
        for child_type in children_types:
            if child_type not in ["parameter_list", "parameter_declaration"]:
                core_children.append(child_type)
        children_types = core_children
    
    # Normalize Solidity-specific constructs
    elif node_type == "contract_definition":
        # Focus on contract structure, normalize visibility modifiers
        normalized_children = []
        for child_type in children_types:
            if child_type in ["public", "private", "internal", "external"]:
                normalized_children.append("visibility_modifier")
            elif child_type in ["view", "pure", "payable"]:
                normalized_children.append("state_modifier")
            else:
                normalized_children.append(child_type)
        children_types = normalized_children
    
    # Normalize variable declarations
    elif node_type == "variable_declaration":
        # Focus on variable type and structure, not name
        normalized_children = []
        for child_type in children_types:
            if child_type in ["uint256", "uint8", "uint32", "uint64", "uint128"]:
                normalized_children.append("uint_type")
            elif child_type in ["int256", "int8", "int32", "int64", "int128"]:
                normalized_children.append("int_type")
            elif child_type in ["bytes32", "bytes16", "bytes8", "bytes4", "bytes1"]:
                normalized_children.append("bytes_type")
            elif child_type in ["public", "private", "internal", "external"]:
                normalized_children.append("visibility_modifier")
            else:
                normalized_children.append(child_type)
        children_types = normalized_children
    
    # Handle Solidity-specific modifiers and keywords
    elif node_type in ["modifier_definition", "event_definition", "struct_definition"]:
        # Normalize Solidity-specific definitions
        normalized_children = []
        for child_type in children_types:
            if child_type in ["indexed", "anonymous"]:
                normalized_children.append("event_modifier")
            elif child_type in ["public", "private", "internal", "external"]:
                normalized_children.append("visibility_modifier")
            else:
                normalized_children.append(child_type)
        children_types = normalized_children
    
    # Handle function calls and member expressions
    elif node_type in ["call_expression", "member_expression"]:
        # Normalize common Solidity patterns
        normalized_children = []
        for child_type in children_types:
            if child_type in ["msg", "block", "tx", "this"]:
                normalized_children.append("blockchain_context")
            elif child_type in ["require", "assert", "revert"]:
                normalized_children.append("validation_call")
            elif child_type in ["transfer", "send", "call", "delegatecall", "staticcall"]:
                normalized_children.append("external_call")
            else:
                normalized_children.append(child_type)
        children_types = normalized_children
    
    # IMPROVEMENT 2C: Handle variable declarations more flexibly (normalize intermediate variables)
    if node_type in ["variable_declaration", "variable_declaration_statement"]:
        # Focus on the declaration structure, not the specific variable name
        # This allows matching: "uint x = a;" with "uint temp = a; uint x = temp;"
        core_children = []
        for child_type in children_types:
            if child_type not in ["identifier"]:
                core_children.append(child_type)
        children_types = core_children
    
    # Handle return statements more flexibly
    if node_type == "return_statement":
        # Focus on the return structure, not the specific expression
        core_children = []
        for child_type in children_types:
            if child_type not in ["identifier", "number_literal", "binary_expression"]:
                core_children.append(child_type)
        children_types = core_children
    
    # Handle contract definitions more flexibly
    if node_type == "contract_declaration":
        # Focus on the contract structure, not specific identifiers
        core_children = []
        for child_type in children_types:
            if child_type not in ["identifier"]:
                core_children.append(child_type)
        children_types = core_children
    
    # Handle pragma directives more flexibly
    if node_type == "pragma_directive":
        # Focus on the pragma structure, not specific version numbers
        core_children = []
        for child_type in children_types:
            if child_type not in ["number_literal", "string_literal"]:
                core_children.append(child_type)
        children_types = core_children
    
    # Handle function parameters more flexibly
    if node_type in ["parameter_list", "parameter_declaration"]:
        # Focus on the parameter structure, not specific names
        core_children = []
        for child_type in children_types:
            if child_type not in ["identifier"]:
                core_children.append(child_type)
        children_types = core_children
    
    # Handle function bodies more flexibly
    if node_type == "block":
        # Focus on the block structure, not specific statements
        core_children = []
        for child_type in children_types:
            if child_type not in ["return_statement", "variable_declaration_statement"]:
                core_children.append(child_type)
        children_types = core_children
    
    # Create the canonical representation
    if children_types:
        return f"({node_type} {' '.join(children_types)})"
    else:
        return node_type
