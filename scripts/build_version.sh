#!/usr/bin/env bash
# Prints the version that a build embeds as BUILD_VERSION:
# "<pubspec version> · <commit>[-dirty] · <Bangkok time>".
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="$(sed -n 's/^version:[[:space:]]*//p' "$ROOT_DIR/pubspec.yaml" | head -n 1)"
[[ -n "$version" ]] || { echo 'pubspec.yaml has no version' >&2; exit 1; }
commit="$(git -C "$ROOT_DIR" rev-parse --short HEAD)"
if [[ -n "$(git -C "$ROOT_DIR" status --porcelain --untracked-files=no)" ]]; then
  commit="$commit-dirty"
fi
printf '%s · %s · %s\n' "$version" "$commit" "$(TZ=Asia/Bangkok date +'%Y-%m-%d %H:%M +07')"
