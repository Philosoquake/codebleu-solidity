# Copyright (c) Microsoft Corporation.
# Licensed under the MIT license.
import logging

from tree_sitter import Parser

from .parser import (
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

            if len(normalized_ref_dfg) > 0:
                total_count += len(normalized_ref_dfg)
                for dataflow in normalized_ref_dfg:
                    if dataflow in normalized_cand_dfg:
                        match_count += 1
                        normalized_cand_dfg.remove(dataflow)
    if total_count == 0:
        logging.warning(
            "WARNING: There is no reference data-flows extracted from the whole corpus, "
            "and the data-flow match score degenerates to 0. Please consider ignoring this score."
        )
        return 0
    score = match_count / total_count
    return score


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