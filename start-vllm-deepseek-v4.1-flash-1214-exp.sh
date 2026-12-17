#!/usr/bin/env bash
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

# Keep the process in the foreground so systemd (or another supervisor) can track
# it and restart it if needed. On stop/termination ('systemctl stop', or an
# interrupt), tear the WHOLE cluster down — not just the head. The stop script
# runs 'launch-cluster.sh stop', which reads the pinned .env
# (CLUSTER_NODES=10.20.0.11,10.20.0.12) and stops both the head and the
# tensor-parallel worker (over ssh).
# NOTE: do NOT use `exec` here — the trap must fire.
trap './stop-vllm-deepseek-v4.1-flash-1214-exp.sh' EXIT INT TERM

./run-recipe.sh recipes/deepseek-v4.1-flash-1214-exp.yaml
