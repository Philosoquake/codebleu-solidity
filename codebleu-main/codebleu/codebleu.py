# Copyright (c) Microsoft Corporation.
# Copyright (c) 2023 Konstantin Chernyshev.
# Licensed under the MIT license.
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple, Union

from . import bleu, dataflow_match, syntax_match, weighted_ngram_match
from .utils import AVAILABLE_LANGS, get_tree_sitter_language

PACKAGE_DIR = Path(__file__).parent


def calc_codebleu(
    references: Union[List[str], List[List[str]]],
    predictions: List[str],
    lang: str,
    weights: Tuple[float, float, float, float] = (0.25, 0.25, 0.25, 0.25),
    tokenizer: Optional[Callable] = None,
    keywords_dir: Path = PACKAGE_DIR / "keywords",
) -> Dict[str, float]:
    """Calculate CodeBLEU score

    Args:
        predictions: list of predictions
        references: list of lists with references
        lang: input language, one of AVAILABLE_LANGS
        weights: weights of the ngram_match, weighted_ngram_match, syntax_match, and dataflow_match respectively
        tokenizer: tokenizer function, Defaults to lambda s: s.split()
        keywords_dir: path to the directory with keywords files
        lang_so_file: path to the .so file with the parser for the language

    Return:
        Scores dict
    """
    assert len(references) == len(predictions), "Number of references and predictions should be the same"
    assert lang in AVAILABLE_LANGS, f"Language {lang} is not supported (yet). Available languages: {AVAILABLE_LANGS}"
    assert len(weights) == 4, "weights should be a tuple of 4 floats (alpha, beta, gamma, theta)"
    assert keywords_dir.exists(), f"keywords_dir {keywords_dir} does not exist"

    # preprocess inputs
    references = [[x.strip() for x in ref] if isinstance(ref, list) else [ref.strip()] for ref in references]
    hypothesis = [x.strip() for x in predictions]

    # remove comments from all source code to ensure consistency across all metrics
    from .parser import remove_comments_and_docstrings
    
    # Remove comments from hypothesis
    clean_hypothesis = []
    for hyp in hypothesis:
        try:
            clean_hyp = remove_comments_and_docstrings(hyp, lang)
            clean_hypothesis.append(clean_hyp)
        except Exception:
            # If comment removal fails, use original
            clean_hypothesis.append(hyp)
    
    # Remove comments from references
    clean_references = []
    for ref_list in references:
        clean_ref_list = []
        for ref in ref_list:
            try:
                clean_ref = remove_comments_and_docstrings(ref, lang)
                clean_ref_list.append(clean_ref)
            except Exception:
                # If comment removal fails, use original
                clean_ref_list.append(ref)
        clean_references.append(clean_ref_list)

    # calculate ngram match (BLEU)
    # IMPROVEMENT: Context-aware tokenization for Solidity
    if tokenizer is None:
        if lang == "solidity":
            def tokenizer(s):
                """
                Solidity-aware tokenization with identifier normalization.
                Normalizes user-defined identifiers to <VAR> to focus on code structure
                rather than variable naming, improving detection of functionally similar code.
                """
                import re
                
                # Solidity language keywords (not user-defined names)
                solidity_keywords = {
                    # Core language constructs
                    'function', 'contract', 'modifier', 'event', 'struct', 'enum',
                    'interface', 'library', 'constructor', 'fallback', 'receive',
                    'abstract', 'is', 'using', 'import', 'pragma',
                    # Control flow
                    'if', 'else', 'for', 'while', 'do', 'break', 'continue', 'return',
                    'require', 'assert', 'revert', 'emit', 'throw', 'try', 'catch',
                    # Visibility & state mutability
                    'public', 'private', 'internal', 'external',
                    'view', 'pure', 'payable', 'virtual', 'override',
                    # Data locations
                    'memory', 'storage', 'calldata', 'constant', 'immutable',
                    # Types (basic)
                    'address', 'bool', 'string', 'bytes', 'mapping',
                    'uint', 'uint8', 'uint16', 'uint32', 'uint64', 'uint128', 'uint256',
                    'int', 'int8', 'int16', 'int32', 'int64', 'int128', 'int256',
                    'bytes1', 'bytes2', 'bytes4', 'bytes8', 'bytes16', 'bytes32',
                    # Special keywords
                    'msg', 'block', 'tx', 'this', 'super',
                    'sender', 'value', 'data', 'gas', 'timestamp',
                    # Operators & literals
                    'true', 'false', 'null', 'new', 'delete', 'type'
                }
                
                # Simple tokenization by whitespace
                tokens = s.split()
                
                # Normalize user-defined identifiers
                normalized_tokens = []
                for token in tokens:
                    # Keep Solidity keywords and non-alphabetic tokens (operators, punctuation)
                    if token in solidity_keywords or not token[0].isalpha():
                        normalized_tokens.append(token)
                    else:
                        # Normalize user-defined identifiers to <VAR>
                        normalized_tokens.append('<VAR>')
                
                return normalized_tokens
        else:
            def tokenizer(s):
                return s.split()

    tokenized_hyps = [tokenizer(x) for x in clean_hypothesis]
    tokenized_refs = [[tokenizer(x) for x in reference] for reference in clean_references]

    ngram_match_score = bleu.corpus_bleu(tokenized_refs, tokenized_hyps)

    # calculate weighted ngram match
    with open(keywords_dir / (lang + ".txt"), "r", encoding="utf-8") as f:
        keywords = [x.strip() for x in f.readlines()]

    # Original CodeBLEU keyword weighting (unchanged)
    def make_weights(reference_tokens, key_word_list):
        """
        Create token weights: keywords get 1.0, others get 0.2
        This is the original CodeBLEU weighting strategy.
        """
        return {token: 1 if token in key_word_list else 0.2 for token in reference_tokens}

    tokenized_refs_with_weights = [
        [[reference_tokens, make_weights(reference_tokens, keywords)] for reference_tokens in reference]
        for reference in tokenized_refs
    ]

    weighted_ngram_match_score = weighted_ngram_match.corpus_bleu(tokenized_refs_with_weights, tokenized_hyps)

    # calculate syntax match with error handling
    syntax_match_score = 0.0
    try:
        # get the tree-sitter language for a given language
        tree_sitter_language = get_tree_sitter_language(lang)
        syntax_match_score = syntax_match.corpus_syntax_match(
            clean_references, clean_hypothesis, lang, tree_sitter_language=tree_sitter_language
        )
    except Exception as e:
        print(f"Warning: Syntax match calculation failed for {lang}: {e}")
        syntax_match_score = 0.0

    # calculate dataflow match with error handling
    dataflow_match_score = 0.0
    try:
        # get the tree-sitter language for a given language (reuse if already obtained)
        if 'tree_sitter_language' not in locals():
            tree_sitter_language = get_tree_sitter_language(lang)
        dataflow_match_score = dataflow_match.corpus_dataflow_match(
            clean_references, clean_hypothesis, lang, tree_sitter_language=tree_sitter_language,keywords=keywords
        )
    except Exception as e:
        print(f"Warning: Dataflow match calculation failed for {lang}: {e}")
        dataflow_match_score = 0.0

    alpha, beta, gamma, theta = weights
    code_bleu_score = (
        alpha * ngram_match_score
        + beta * weighted_ngram_match_score
        + gamma * syntax_match_score
        + theta * dataflow_match_score
    )

    return {
        "codebleu": code_bleu_score,
        "ngram_match_score": ngram_match_score,
        "weighted_ngram_match_score": weighted_ngram_match_score,
        "syntax_match_score": syntax_match_score,
        "dataflow_match_score": dataflow_match_score,
    }
