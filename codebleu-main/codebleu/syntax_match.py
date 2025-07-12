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
}


def calc_syntax_match(references, candidate, lang):
    return corpus_syntax_match([references], [candidate], lang)


def corpus_syntax_match(references, candidates, lang, tree_sitter_language=None):
    if not tree_sitter_language:
        tree_sitter_language = get_tree_sitter_language(lang)

    parser = Parser()
    parser.language = tree_sitter_language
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
    """Create a structural representation focusing on syntax, not content"""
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
    
    return f"({node.type} {' '.join(children_types)})"
