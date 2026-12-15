#!/usr/bin/env bash
# One display line; source/build_number/deployed_at remain separate metadata.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec python3 "$SCRIPT_DIR/release_metadata.py" --label
