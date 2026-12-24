#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
[[ "$(uname -s):$(uname -m)" == Linux:x86_64 ]]
version_line=$(awk '$1=="version:" {print $2; exit}' "$root/pubspec.yaml")
version="${version_line%+*}"
build="${version_line##*+}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$build" =~ ^[1-9][0-9]*$ ]]
bundle="${CORTEX_LINUX_BUNDLE:-$root/build/linux/x64/release/bundle}"
output="${CORTEX_DESKTOP_DIST:-$root/dist}"
[[ -x "$bundle/cortex" && -d "$bundle/data/flutter_assets" && -f "$bundle/lib/libflutter_linux_gtk.so" ]]
if find "$bundle" ! -type f ! -type d -print -quit | grep -q .; then
  echo 'Cortex bundle contains a link or special file.' >&2; exit 1
fi
scratch=$(mktemp -d)
trap 'python3 -c "import shutil,sys; shutil.rmtree(sys.argv[1],ignore_errors=True)" "$scratch"' EXIT
cp -a "$bundle" "$scratch/bundle"
install -m755 "$root/scripts/install_linux_app.sh" "$scratch/bundle/install-cortex-desktop"
install -D -m644 "$root/web/icons/Icon-192.png" "$scratch/bundle/data/native/cortex.png"
printf '%s\n' "$version" >"$scratch/VERSION"
printf '%s\n' "$build" >"$scratch/BUILD_NUMBER"
mkdir -p "$output"
asset="$output/cortex-$version-linux-x64.tar.gz"
tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner   -czf "$asset.tmp" -C "$scratch" VERSION BUILD_NUMBER bundle
mv -T "$asset.tmp" "$asset"
sha256sum "$asset"
