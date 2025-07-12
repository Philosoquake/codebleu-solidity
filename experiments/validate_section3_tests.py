import os
from pathlib import Path
import json
import sys
import importlib.util
from datetime import datetime
import uuid
import difflib

# Add the codebleu-main directory to sys.path for import
sys.path.append(str(Path(__file__).parent.parent / "codebleu-main"))

try:
    from codebleu import calc_codebleu
except ImportError:
    # Try to import directly from codebleu/codebleu.py using importlib
    codebleu_path = Path(__file__).parent.parent / "codebleu-main" / "codebleu" / "codebleu.py"
    spec = importlib.util.spec_from_file_location("codebleu_module", codebleu_path)
    if spec is None or spec.loader is None:
        print("Failed to find codebleu/codebleu.py for dynamic import.")
        sys.exit(1)
    codebleu_module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(codebleu_module)
    calc_codebleu = codebleu_module.calc_codebleu

def interpret_score(score):
    if score >= 0.8:
        return "EXCELLENT - Matches patterns very well"
    elif score >= 0.6:
        return "GOOD - Follows patterns well"
    elif score >= 0.4:
        return "FAIR - Some patterns followed"
    else:
        return "POOR - Doesn't follow patterns"

def get_unified_diff(ref_code, hyp_code, ref_name="Reference", hyp_name="Hypothesis"):
    ref_lines = ref_code.splitlines(keepends=True)
    hyp_lines = hyp_code.splitlines(keepends=True)
    diff = difflib.unified_diff(ref_lines, hyp_lines, fromfile=ref_name, tofile=hyp_name)
    return ''.join(diff)

def explain_score(codebleu_score, ngram, weighted_ngram, syntax, dataflow):
    reasons = []
    if codebleu_score >= 0.8:
        reasons.append("Excellent overall match.")
    elif codebleu_score >= 0.6:
        reasons.append("Good match, but some differences exist.")
    elif codebleu_score >= 0.4:
        reasons.append("Partial match; some structure or logic differs.")
    else:
        reasons.append("Poor match; contracts are structurally or semantically different.")
    if syntax < 0.5:
        reasons.append("Low syntax (AST) match: code structure differs.")
    if dataflow < 0.5:
        reasons.append("Low dataflow match: variable dependencies differ.")
    if ngram < 0.5:
        reasons.append("Low n-gram match: token overlap is low.")
    if weighted_ngram < 0.5:
        reasons.append("Low weighted n-gram match: keyword/token overlap is low.")
    return ' '.join(reasons)

validation_dir = Path(__file__).parent / "validation_dataset"
dataset_dir = Path(__file__).parent / "dataset" / "basic_contracts"
results_dir = Path(__file__).parent / "results"
results_dir.mkdir(exist_ok=True)

# 1. test_basic_contract.sol vs all in basic_contracts
main_test = validation_dir / "test_basic_contract.sol"
if main_test.exists():
    for ref_path in sorted([f for f in dataset_dir.glob("*.sol") if f.is_file()]):
        hyp_file = main_test.name
        ref_file = ref_path.name
        with open(main_test, encoding="utf-8") as hyp_f, open(ref_path, encoding="utf-8") as ref_f:
            hyp_code = hyp_f.read()
            ref_code = ref_f.read()
            result = calc_codebleu(
                references=[[ref_code]],
                predictions=[hyp_code],
                lang="solidity",
                weights=(0.25, 0.25, 0.25, 0.25)
            )
            codebleu_score = result.get("codebleu", 0)
            ngram_match = result.get("ngram_match_score", 0)
            weighted_ngram = result.get("weighted_ngram_match_score", 0)
            syntax_match = result.get("syntax_match_score", 0)
            dataflow_match = result.get("dataflow_match_score", 0)
            validation_status = interpret_score(codebleu_score)
            diff = get_unified_diff(ref_code, hyp_code, ref_name=ref_file, hyp_name=hyp_file)
            score_explanation = explain_score(codebleu_score, ngram_match, weighted_ngram, syntax_match, dataflow_match)
            timestamp = datetime.now().isoformat()
            unique_id = str(uuid.uuid4())[:8]
            label = f"{hyp_file}_VS_{ref_file}"
            filename = f"pair_{label}_{timestamp.replace(':', '').replace('-', '').replace('.', '')}_{unique_id}.json"
            result_data = {
                "metadata": {
                    "timestamp": timestamp,
                    "validation_type": label,
                    "result_id": unique_id,
                    "filename": filename
                },
                "test_contract_validation": {
                    "codebleu_score": codebleu_score,
                    "ngram_match": ngram_match,
                    "weighted_ngram": weighted_ngram,
                    "syntax_match": syntax_match,
                    "dataflow_match": dataflow_match,
                    "validation_status": validation_status
                },
                "files": {
                    "test_contract": hyp_code,
                    "reference_contracts": {
                        f"reference_contract_0.sol": ref_code
                    }
                },
                "diff": diff,
                "score_explanation": score_explanation
            }
            out_path = results_dir / filename
            with open(out_path, "w", encoding="utf-8") as out_f:
                json.dump(result_data, out_f, indent=2, ensure_ascii=False)
            print(f"Saved: {out_path}")

# 2. ast_hyp.sol vs ast_ref.sol
ast_hyp = validation_dir / "ast_hyp.sol"
ast_ref = validation_dir / "ast_ref.sol"
if ast_hyp.exists() and ast_ref.exists():
    with open(ast_hyp, encoding="utf-8") as hyp_f, open(ast_ref, encoding="utf-8") as ref_f:
        hyp_code = hyp_f.read()
        ref_code = ref_f.read()
        result = calc_codebleu(
            references=[[ref_code]],
            predictions=[hyp_code],
            lang="solidity",
            weights=(0.25, 0.25, 0.25, 0.25)
        )
        codebleu_score = result.get("codebleu", 0)
        ngram_match = result.get("ngram_match_score", 0)
        weighted_ngram = result.get("weighted_ngram_match_score", 0)
        syntax_match = result.get("syntax_match_score", 0)
        dataflow_match = result.get("dataflow_match_score", 0)
        validation_status = interpret_score(codebleu_score)
        diff = get_unified_diff(ref_code, hyp_code, ref_name="ast_ref.sol", hyp_name="ast_hyp.sol")
        score_explanation = explain_score(codebleu_score, ngram_match, weighted_ngram, syntax_match, dataflow_match)
        timestamp = datetime.now().isoformat()
        unique_id = str(uuid.uuid4())[:8]
        label = "ast_hyp.sol_VS_ast_ref.sol"
        filename = f"pair_{label}_{timestamp.replace(':', '').replace('-', '').replace('.', '')}_{unique_id}.json"
        result_data = {
            "metadata": {
                "timestamp": timestamp,
                "validation_type": label,
                "result_id": unique_id,
                "filename": filename
            },
            "test_contract_validation": {
                "codebleu_score": codebleu_score,
                "ngram_match": ngram_match,
                "weighted_ngram": weighted_ngram,
                "syntax_match": syntax_match,
                "dataflow_match": dataflow_match,
                "validation_status": validation_status
            },
            "files": {
                "test_contract": hyp_code,
                "reference_contracts": {
                    "reference_contract_0.sol": ref_code
                }
            },
            "diff": diff,
            "score_explanation": score_explanation
        }
        out_path = results_dir / filename
        with open(out_path, "w", encoding="utf-8") as out_f:
            json.dump(result_data, out_f, indent=2, ensure_ascii=False)
        print(f"Saved: {out_path}")

# 3. df_hyp_bad.sol, df_hyp_good.sol, df_hyp.sol vs df_ref.sol
df_ref = validation_dir / "df_ref.sol"
for hyp_name in ["df_hyp_bad.sol", "df_hyp_good.sol", "df_hyp.sol"]:
    hyp_path = validation_dir / hyp_name
    if hyp_path.exists() and df_ref.exists():
        with open(hyp_path, encoding="utf-8") as hyp_f, open(df_ref, encoding="utf-8") as ref_f:
            hyp_code = hyp_f.read()
            ref_code = ref_f.read()
            result = calc_codebleu(
                references=[[ref_code]],
                predictions=[hyp_code],
                lang="solidity",
                weights=(0.25, 0.25, 0.25, 0.25)
            )
            codebleu_score = result.get("codebleu", 0)
            ngram_match = result.get("ngram_match_score", 0)
            weighted_ngram = result.get("weighted_ngram_match_score", 0)
            syntax_match = result.get("syntax_match_score", 0)
            dataflow_match = result.get("dataflow_match_score", 0)
            validation_status = interpret_score(codebleu_score)
            diff = get_unified_diff(ref_code, hyp_code, ref_name="df_ref.sol", hyp_name=hyp_name)
            score_explanation = explain_score(codebleu_score, ngram_match, weighted_ngram, syntax_match, dataflow_match)
            timestamp = datetime.now().isoformat()
            unique_id = str(uuid.uuid4())[:8]
            label = f"{hyp_name}_VS_df_ref.sol"
            filename = f"pair_{label}_{timestamp.replace(':', '').replace('-', '').replace('.', '')}_{unique_id}.json"
            result_data = {
                "metadata": {
                    "timestamp": timestamp,
                    "validation_type": label,
                    "result_id": unique_id,
                    "filename": filename
                },
                "test_contract_validation": {
                    "codebleu_score": codebleu_score,
                    "ngram_match": ngram_match,
                    "weighted_ngram": weighted_ngram,
                    "syntax_match": syntax_match,
                    "dataflow_match": dataflow_match,
                    "validation_status": validation_status
                },
                "files": {
                    "test_contract": hyp_code,
                    "reference_contracts": {
                        "reference_contract_0.sol": ref_code
                    }
                },
                "diff": diff,
                "score_explanation": score_explanation
            }
            out_path = results_dir / filename
            with open(out_path, "w", encoding="utf-8") as out_f:
                json.dump(result_data, out_f, indent=2, ensure_ascii=False)
            print(f"Saved: {out_path}") 