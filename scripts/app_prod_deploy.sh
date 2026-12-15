#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR=$(cd "$SCRIPT_DIR/.." && pwd)

export CORTEX_DEPLOYED_AT="${CORTEX_DEPLOYED_AT:-$(date -u +'%Y-%m-%dT%H:%M:%SZ')}"
python3 "$SCRIPT_DIR/release_metadata.py" --native

# Calculate current Bangkok time (+07) automatically
BKK_TIMESTAMP=$(TZ="Asia/Bangkok" date +"%Y-%m-%d %H:%M +07")
# The version shown in the app comes from pubspec.yaml and the commit.
BUILD_VERSION=$("$SCRIPT_DIR/build_version.sh")

echo "=== Building Cortex Web ($BUILD_VERSION) ==="
cd "$REPO_DIR"

flutter build web \
  --release \
  --no-tree-shake-icons \
  --dart-define=DEVELOPMENT_MODE=false \
  --dart-define=BUILD_VERSION="$BUILD_VERSION"

python3 "$SCRIPT_DIR/release_metadata.py" --web-root "$REPO_DIR/build/web"

echo "=== Deploying to Cloudflare Pages (cortex.asodya.com) ==="
python3 -c "
import sys, os
from pathlib import Path

# Import deployment logic
sys.path.insert(0, '$SCRIPT_DIR')
from cloudflare_deployer import deploy_pages_project

deploy_pages_project(
    project_name='asodya-cortex',
    build_dir='$REPO_DIR/build/web',
    custom_domain='cortex.asodya.com',
    branch='main',
    timestamp_str='$BKK_TIMESTAMP'
)
"
