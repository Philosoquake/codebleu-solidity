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
    remove_comments_and_docstrings,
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
    parser.set_language(tree_sitter_language)
    match_count = 0
    match_count_candidate_to_reference = 0
    total_count = 0

    for i in range(len(candidates)):
        references_sample = references[i]
        candidate = candidates[i]
        for reference in references_sample:
            # For Solidity, skip comment/docstring removal (regex may break code structure)
            if lang.lower() != "solidity":
                try:
                    candidate = remove_comments_and_docstrings(candidate, lang)
                except Exception:
                    pass
                try:
                    reference = remove_comments_and_docstrings(reference, lang)
                except Exception:
                    pass
            # Parse code
            candidate_tree = parser.parse(bytes(candidate, "utf8")).root_node
            reference_tree = parser.parse(bytes(reference, "utf8")).root_node
            # Debug: print the S-expression of the trees
            print(f"[DEBUG] Candidate tree SEXP: {candidate_tree.sexp()}")
            print(f"[DEBUG] Reference tree SEXP: {reference_tree.sexp()}")
            def get_all_sub_trees(root_node):
                node_stack = []
                sub_tree_sexp_list = []
                depth = 1
                node_stack.append([root_node, depth])
                while len(node_stack) != 0:
                    cur_node, cur_depth = node_stack.pop()
                    # For Solidity, use S-expression for subtree comparison
                    sub_tree_sexp_list.append([cur_node.sexp() if hasattr(cur_node, 'sexp') else str(cur_node), cur_depth])
                    for child_node in cur_node.children:
                        if len(child_node.children) != 0:
                            depth = cur_depth + 1
                            node_stack.append([child_node, depth])
                return sub_tree_sexp_list
            cand_sexps = [x[0] for x in get_all_sub_trees(candidate_tree)]
            ref_sexps = [x[0] for x in get_all_sub_trees(reference_tree)]
            # Fallback: if trees are trivial, skip scoring
            if not cand_sexps or not ref_sexps or (len(cand_sexps) == 1 and len(ref_sexps) == 1):
                print("[DEBUG] Trivial or empty tree detected, skipping this pair.")
                continue
            for sub_tree in ref_sexps:
                if sub_tree in cand_sexps:
                    match_count += 1
            for sub_tree in cand_sexps:
                if sub_tree in ref_sexps:
                    match_count_candidate_to_reference += 1
            total_count += len(ref_sexps)
    score = match_count / total_count if total_count > 0 else 0.0
    print(f"[DEBUG] Syntax match score: {score} (matches: {match_count}, total: {total_count})")
    return score
