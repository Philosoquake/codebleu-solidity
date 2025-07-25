# Copyright (c) Microsoft Corporation.
# Licensed under the MIT license.
import logging

from tree_sitter import Parser

from .parser import (

# VERSION_INFO: ENHANCED_DATAFLOW_MATCHING_v1.0
# Added: eliminate_intermediate_variables, semantic_dataflow_match, canonicalize_dataflow
# Date: 2025-07-25
# Features: Intermediate variable elimination, semantic matching, enhanced normalization

    DFG_csharp,
    DFG_go,
    DFG_java,
    DFG_javascript,
    DFG_php,
    DFG_python,
    DFG_ruby,
    DFG_rust,
    DFG_solidity,
    index_to_code_token,
    remove_comments_and_docstrings,
    tree_to_token_index,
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
    "c": DFG_csharp,  # XLCoST uses C# parser for C
    "cpp": DFG_csharp,  # XLCoST uses C# parser for C++
    "rust": DFG_rust,
    "solidity": DFG_solidity,
}


def calc_dataflow_match(references, candidate, lang, langso_so_file, keywords=None):
    return corpus_dataflow_match([references], [candidate], lang, langso_so_file, keywords)


def corpus_dataflow_match(references, candidates, lang, tree_sitter_language=None,keywords=None):
    if not tree_sitter_language:
        tree_sitter_language = get_tree_sitter_language(lang)

    parser = Parser()
    parser.language = tree_sitter_language
    parser = [parser, dfg_function[lang]]
    match_count = 0
    total_count = 0

    for i in range(len(candidates)):
        references_sample = references[i]
        candidate = candidates[i]
        for reference in references_sample:
            # Comments are now removed centrally in calc_codebleu function
            cand_dfg = get_data_flow(candidate, parser, keywords)
            ref_dfg = get_data_flow(reference, parser, keywords)

            normalized_cand_dfg = normalize_dataflow(cand_dfg)
            normalized_ref_dfg = normalize_dataflow(ref_dfg)

            # Apply intermediate variable elimination
            normalized_cand_dfg = eliminate_intermediate_variables(normalized_cand_dfg)
            normalized_ref_dfg = eliminate_intermediate_variables(normalized_ref_dfg)

            if len(normalized_ref_dfg) > 0:
                # Use semantic matching instead of exact matching
                semantic_score = semantic_dataflow_match(normalized_ref_dfg, normalized_cand_dfg)
                total_count += 1
                match_count += semantic_score
    if total_count == 0:
        logging.warning(
            "WARNING: There is no reference data-flows extracted from the whole corpus, "
            "and the data-flow match score degenerates to 0. Please consider ignoring this score."
        )
        return 0
    score = match_count / total_count
    return score


def eliminate_intermediate_variables(dataflow):
    """
    Eliminate intermediate variables that are just pass-through variables.
    This helps identify equivalent dataflows that differ only in intermediate variable usage.
    
    Args:
        dataflow: List of dataflow tuples (var_name, relationship, par_vars_name_list)
        
    Returns:
        List of dataflow tuples with intermediate variables eliminated
    """
    if not dataflow:
        return dataflow
    
    # Create a mapping of variables to their dependencies
    var_deps = {}
    var_relationships = {}
    
    # Build dependency graph
    for item in dataflow:
        var_name, relationship, par_vars = item
        var_deps[var_name] = par_vars
        var_relationships[var_name] = relationship
    
    # Find intermediate variables (variables that are used only once and are simple pass-through)
    intermediate_vars = set()
    var_usage_count = {}
    
    # Count how many times each variable is used
    for item in dataflow:
        var_name, relationship, par_vars = item
        for par_var in par_vars:
            var_usage_count[par_var] = var_usage_count.get(par_var, 0) + 1
    
    # Identify intermediate variables - improved logic
    for item in dataflow:
        var_name, relationship, par_vars = item
        # Check if this variable is computed from other variables and has simple dependencies
        if (relationship == "computedFrom" and 
            len(par_vars) > 0 and
            len(par_vars) <= 2):  # Simple operations (1-2 operands)
            # Check if it's a simple pass-through or simple computation
            # For now, consider variables with 1-2 dependencies as potential intermediates
            intermediate_vars.add(var_name)
    
    # Eliminate intermediate variables by replacing them with their dependencies
    new_dataflow = []
    for item in dataflow:
        var_name, relationship, par_vars = item
        
        # Skip intermediate variables
        if var_name in intermediate_vars:
            continue
        
        # Replace intermediate variables in parameter lists with their dependencies
        new_par_vars = []
        for par_var in par_vars:
            if par_var in intermediate_vars:
                # Replace with the dependencies of the intermediate variable
                new_par_vars.extend(var_deps.get(par_var, [par_var]))
            else:
                new_par_vars.append(par_var)
        
        # Remove duplicates while preserving order
        seen = set()
        final_par_vars = []
        for var in new_par_vars:
            if var not in seen:
                final_par_vars.append(var)
                seen.add(var)
        
        new_dataflow.append((var_name, relationship, final_par_vars))
    
    return new_dataflow


def semantic_dataflow_match(ref_dataflow, cand_dataflow):
    """
    Perform semantic matching of dataflows, considering equivalent structures.
    
    Args:
        ref_dataflow: Reference dataflow list
        cand_dataflow: Candidate dataflow list
        
    Returns:
        float: Semantic similarity score between 0 and 1
    """
    if not ref_dataflow or not cand_dataflow:
        return 0.0
    
    # Create canonical representations of dataflows
    ref_canonical = canonicalize_dataflow(ref_dataflow)
    cand_canonical = canonicalize_dataflow(cand_dataflow)
    
    # Count matches using semantic equivalence
    matches = 0
    total_ref = len(ref_canonical)
    
    for ref_item in ref_canonical:
        for cand_item in cand_canonical:
            if semantic_equivalent(ref_item, cand_item):
                matches += 1
                cand_canonical.remove(cand_item)  # Remove to avoid double counting
                break
    
    return matches / total_ref if total_ref > 0 else 0.0


def canonicalize_dataflow(dataflow):
    """
    Create canonical representation of dataflow by sorting and normalizing.
    """
    # Sort by relationship type and then by dependencies
    canonical = []
    for item in dataflow:
        var_name, relationship, par_vars = item
        # Sort parameter variables for consistent representation
        sorted_par_vars = sorted(par_vars)
        canonical.append((var_name, relationship, sorted_par_vars))
    
    # Sort the entire dataflow
    canonical.sort(key=lambda x: (x[1], x[0], x[2]))
    return canonical


def semantic_equivalent(item1, item2):
    """
    Check if two dataflow items are semantically equivalent.
    """
    var1, rel1, par1 = item1
    var2, rel2, par2 = item2
    
    # Check if relationships match
    if rel1 != rel2:
        return False
    
    # Check if parameter lists are equivalent (same variables, possibly different order)
    if set(par1) != set(par2):
        return False
    
    return True


def get_data_flow(code, parser, keywords=None):
    try:
        tree = parser[0].parse(bytes(code, "utf8"))
        root_node = tree.root_node
        tokens_index = tree_to_token_index(root_node)
        code = code.split("\n")
        code_tokens = [index_to_code_token(x, code) for x in tokens_index]
        index_to_code = {}
        for idx, (index, code) in enumerate(zip(tokens_index, code_tokens)):
            index_to_code[index] = (idx, code)
        try:
            DFG, _ = parser[1](root_node, index_to_code, {})
        except Exception:
            DFG = []
        DFG = sorted(DFG, key=lambda x: x[1])
        indexs = set()
        for d in DFG:
            if len(d[-1]) != 0:
                indexs.add(d[1])
            for x in d[-1]:
                indexs.add(x)
        
        # Also include identifiers that are used in expressions (even without explicit dependencies)
        # but exclude pragma directives and contract-level identifiers using generic patterns
        for d in DFG:
            if d[2] == "comesFrom" and len(d[-1]) == 0:
                identifier = d[0]
                
                # Skip if it's likely a pragma directive or contract-level element
                if _is_structural_identifier(identifier, keywords):
                    continue
                    
                # Include if it's likely a function-level variable or parameter
                indexs.add(d[1])
        
        new_DFG = []
        for d in DFG:
            if d[1] in indexs:
                new_DFG.append(d)
        dfg = new_DFG
    except Exception:
        code.split()
        dfg = []
    # merge nodes
    dic = {}
    for d in dfg:
        if d[1] not in dic:
            dic[d[1]] = d
        else:
            dic[d[1]] = (
                d[0],
                d[1],
                d[2],
                list(set(dic[d[1]][3] + d[3])),
                list(set(dic[d[1]][4] + d[4])),
            )
    DFG = []
    for d in dic:
        DFG.append(dic[d])
    dfg = DFG
    return dfg


def normalize_dataflow_item(dataflow_item):
    var_name = dataflow_item[0]
    dataflow_item[1]
    relationship = dataflow_item[2]
    par_vars_name_list = dataflow_item[3]
    dataflow_item[4]

    var_names = list(set(par_vars_name_list + [var_name]))
    norm_names = {}
    for i in range(len(var_names)):
        norm_names[var_names[i]] = "var_" + str(i)

    norm_var_name = norm_names[var_name]
    relationship = dataflow_item[2]
    norm_par_vars_name_list = [norm_names[x] for x in par_vars_name_list]

    return (norm_var_name, relationship, norm_par_vars_name_list)


def _is_structural_identifier(identifier, keywords=None):
    """
    Determine if an identifier is a structural element (pragma, contract, etc.) 
    that should be excluded from dataflow analysis.
    
    Args:
        identifier: The identifier string to check
        keywords: Optional set/list of language-specific keywords to exclude
        
    Returns:
        bool: True if the identifier should be excluded from dataflow analysis
    """
    # Skip empty or whitespace-only identifiers
    if not identifier or not identifier.strip():
        return True
    
    # Use passed keywords if provided, otherwise use default patterns
    if keywords is not None:
        # Convert to lowercase for case-insensitive matching
        if isinstance(keywords, (list, tuple)):
            keywords_lower = [k.lower() for k in keywords]
        else:
            keywords_lower = [k.lower() for k in keywords] if hasattr(keywords, '__iter__') else []
        
        if identifier.lower() in keywords_lower:
            return True
    
    # These patterns are applied regardless of whether keywords are provided
    # Skip version specifiers and operators (e.g., '^', '>=', '0.8.0', '0.7.0')
    if identifier.startswith(('^', '>=', '<=', '>', '<', '=')):
        return True
    
    # Skip version numbers (pattern: starts with digit and contains dots)
    if identifier and identifier[0].isdigit() and '.' in identifier:
        return True
    
    # Skip operators and punctuation
    operators = {'+', '-', '*', '/', '%', '==', '!=', '<', '>', '<=', '>=', 
                '&&', '||', '!', '&', '|', '^', '<<', '>>', '~', 
                '(', ')', '{', '}', '[', ']', ';', ',', '.', ':', '?'}
    if identifier in operators:
        return True
    
    # Skip license identifiers (common in SPDX comments)
    if identifier.upper().startswith('SPDX-') or identifier.upper() in ['MIT', 'GPL', 'LGPL', 'BSD', 'APACHE']:
        return True
    
    # Skip single character identifiers that are likely operators or punctuation
    if len(identifier) == 1 and not identifier.isalnum():
        return True
    
    # If none of the above, it's likely a function-level identifier
    return False


def normalize_dataflow(dataflow):
    var_dict = {}
    i = 0
    normalized_dataflow = []
    for item in dataflow:
        var_name = item[0]
        relationship = item[2]
        par_vars_name_list = item[3]
        for name in par_vars_name_list:
            if name not in var_dict:
                var_dict[name] = "var_" + str(i)
                i += 1
        if var_name not in var_dict:
            var_dict[var_name] = "var_" + str(i)
            i += 1
        normalized_dataflow.append(
            (
                var_dict[var_name],
                relationship,
                [var_dict[x] for x in par_vars_name_list],
            )
        )
    return normalized_dataflow