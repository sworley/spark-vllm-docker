# DeepSeek-V4.1-Flash-1214 — research reference

This directory vendors the **research-provided reference implementation** for the
`deepseek-ai/DeepSeek-V4.1-Flash-1214` vision-language model, which is served by
`../../recipes/deepseek-v4.1-flash-1214-exp.yaml`.

Only the *reference source* (inference + encoding code, config, examples) is
vendored for documentation and offline reference. The model **weights are not**
checked in; they live in the Hugging Face cache as
`deepseek-ai/DeepSeek-V4.1-Flash-1214`
(`models--deepseek-ai--DeepSeek-V4.1-Flash-1214/snapshots/<revision>/`), which the
recipe resolves via `--load-format b12x`.

## Provenance

- Upstream HF repo: `https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214`
- Local checkout this was copied from:
  `/home/sworley/files/repos/huggingface.co/DeepSeek-V4.1-Flash-1214`
- Copied verbatim on: 2026-12-17 (no edits), excluding `.git` and the
  `model-*.safetensors` weight shards.

## Contents

| Path | What it is |
| --- | --- |
| `config.json` | Model/architecture config (`DeepseekV41ForCausalLM`, `deepseek_v41` text + vision, FP8 weights / FP4 experts, DSpark + engram knobs). |
| `inference/` | Read-only reference serving kernels: `convert.py` (HF → tensor-parallel checkpoint), `model.py`, `vision.py`, `engram.py`, `image_processor.py`, `kernel.py`, `generate.py`, `run.sh`, `config.json`, `requirements.txt`, `examples/` (text + two-image prompts). |
| `encoding/` | Standalone prompt-format reference: `encoding.py`, `README.md`, `test_encoding.py`, `tests/`. |

## Why this matters for the recipe

The `encoding/README.md` documents the three V4.1 prompt-format changes relative to
V4 that drive the serving flags:

1. **DSML tool-call tags use a leading space** — `<system>`/`<thinking>`/`<debate>` etc.
   (V4 used `<...>` without the space). This is why the recipe uses the
   `deepseek_v41` tool-call and reasoning parsers (`--tool-call-parser deepseek_v41`,
   `--reasoning-parser deepseek_v41`) instead of `deepseek_v4`.
2. **Reasoning effort is a numeric budget (1–100)** — string aliases map `low`→50,
   `high`→75, `max`→100; the default is `high`. The chat template reads
   `thinking_mode`/`reasoning_effort`.
3. **Mid-conversation system messages** via a special `│` token.

The `inference/convert.py` shows the model-parallel checkpoint conversion used by the
standalone runner; the B12X serving path loads the HF repo directly with
`--load-format b12x`, so `convert.py` is not used by the recipe.

## Reference back to the live deployment

The recipe mirrors the *currently running* V4-Flash-Vision-Exp deployment on the
`sworley.ai.attempt.4.DS` branch:

- `recipes/deepseek-v4-flash-vision-exp.yaml` — the running recipe
- `systemd/deepseek-v4-flash-vision-exp.service` — the live systemd user unit

That deployment serves `deepseek-ai/DeepSeek-V4-Flash-Vision-Exp` on the same
2-node Spark cluster with the same `vllm-node-b12x` container, `--exp-b12x` build,
and DSpark speculative decoding. The new recipe keeps that topology and B12X stack
while swapping in the V4.1 model, parsers, engram config, and ROCE/B12X env.
