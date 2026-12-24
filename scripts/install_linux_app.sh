#!/usr/bin/env bash
set -euo pipefail

fail() { printf '%s\n' "$*" >&2; exit 1; }
[[ "$(uname -s):$(uname -m)" == Linux:x86_64 ]] || fail 'Cortex Desktop requires Linux x86-64.'
gateway=https://api.asodya.com/apps/cortex/v1/downloads/linux-x64
data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
bin_home="${XDG_BIN_HOME:-$HOME/.local/bin}"
[[ "$data_home" == /* && "$bin_home" == /* ]] || fail 'Use absolute XDG paths.'
app="$data_home/cortex-desktop"
current="$app/current"
launcher="$bin_home/cortex-desktop"
desktop="$data_home/applications/com.asodya.cortex.desktop"
marker=cortex-desktop-v1
umask 077
scratch=$(mktemp -d)
staging=
registered_launcher=false
registered_desktop=false
committed=false
cleanup() {
  if ! $committed; then
    if $registered_launcher; then unlink "$launcher"; fi
    if $registered_desktop; then unlink "$desktop"; fi
  fi
  [[ -z "$staging" ]] || python3 -c 'import shutil,sys; shutil.rmtree(sys.argv[1],ignore_errors=True)' "$staging"
  python3 -c 'import shutil,sys; shutil.rmtree(sys.argv[1],ignore_errors=True)' "$scratch"
}
trap cleanup EXIT

if [[ $# == 0 ]]; then
  curl -fsS --max-time 15 --max-filesize 65536 "$gateway" >"$scratch/catalog.json"
  python3 - "$scratch/catalog.json" <<'PY' >"$scratch/metadata"
import json,re,sys
data=json.load(open(sys.argv[1])).get('data')
if not isinstance(data,dict) or data.get('available') is not True or data.get('platform')!='linux-x64':
    raise SystemExit('No Linux x64 desktop release is available.')
if data.get('distribution')!='managed_archive' or data.get('download_path')!='/apps/cortex/v1/downloads/linux-x64/tar.gz':
    raise SystemExit('Invalid desktop download channel.')
sha=data.get('sha256'); version=data.get('version')
if not isinstance(sha,str) or not re.fullmatch(r'[0-9a-f]{64}',sha):
    raise SystemExit('Invalid archive checksum.')
if not isinstance(version,str) or not re.fullmatch(r'(0|[1-9][0-9]{0,8})(\.(0|[1-9][0-9]{0,8})){2}',version):
    raise SystemExit('Invalid desktop version.')
size=data.get('size_bytes'); build=data.get('build_number')
if type(size) is not int or not 0<size<=67108864:
    raise SystemExit('Invalid archive size.')
if build is not None and (type(build) is not int or build<=0):
    raise SystemExit('Invalid desktop build.')
print(data['sha256'],data['version'],size,build if build is not None else '-')
PY
  read -r expected version size build <"$scratch/metadata"
  archive="$scratch/cortex.tar.gz"
  curl -fsS --max-time 480 --max-filesize "$size" "$gateway/tar.gz" -o "$archive"
  [[ "$(stat -c %s "$archive")" == "$size" ]] || fail 'Archive size differs from release metadata.'
elif [[ "$1" == --archive && ( $# == 4 || $# == 5 ) ]]; then
  archive="$2"; expected="$3"; version="$4"; build="${5:--}"
else
  fail 'Usage: install_linux_app.sh'
fi
[[ "$expected" =~ ^[0-9a-f]{64}$ && "$version" =~ ^(0|[1-9][0-9]{0,8})(\.(0|[1-9][0-9]{0,8})){2}$ ]] || fail 'Invalid release metadata.'
actual="$(sha256sum <"$archive")"
[[ "${actual%% *}" == "$expected" ]] || fail 'Archive checksum mismatch.'
python3 - "$archive" <<'PY'
import re,sys,tarfile
with tarfile.open(sys.argv[1], 'r:gz') as tar:
    paths=set(); total=0
    for entry in tar:
        name=entry.name
        if not (entry.isdir() or entry.isfile()) or not (
           name in {'VERSION','BUILD_NUMBER','bundle'} or name.startswith('bundle/')):
            raise SystemExit('Unsupported archive entry')
        if name in paths or any(part in {'','.','..'} for part in name.split('/')) or re.search(r'[\x00-\x1f\x7f]',name):
            raise SystemExit('Unsafe archive path')
        paths.add(name); total+=entry.size
        if total>1024**3 or len(paths)>50000: raise SystemExit('Expanded desktop archive is too large')
PY

mkdir -p "$app" "$bin_home" "$data_home/applications"
[[ ! -L "$app" && ! -L "$current" ]] || fail 'Cortex installation path is a link.'
[[ ! -L "$app/install.lock" ]] || fail 'Installation lock is a link.'
exec 9>"$app/install.lock"
flock -x 9
if [[ -e "$current" ]]; then
  [[ -f "$current/.cortex-installed" && "$(cat "$current/.cortex-installed")" == "$marker" ]] || fail 'Existing Cortex directory is unmanaged.'
fi
if [[ -e "$launcher" || -L "$launcher" ]]; then
  [[ -L "$launcher" && "$(readlink "$launcher")" == "$current/bundle/cortex" ]] || fail 'Existing Cortex launcher is unmanaged.'
fi
if [[ -e "$desktop" || -L "$desktop" ]]; then
  [[ ! -L "$desktop" ]] && grep -Fxq "X-Cortex-Install=$marker" "$desktop" || fail 'Existing Cortex desktop entry is unmanaged.'
fi
staging=$(mktemp -d "$app/stage.XXXXXX")
tar --no-same-owner --no-same-permissions -xzf "$archive" -C "$staging"
[[ -x "$staging/bundle/cortex" && -x "$staging/bundle/install-cortex-desktop" && -d "$staging/bundle/data/flutter_assets" ]] || fail 'Cortex Desktop archive is incomplete.'
[[ "$(cat "$staging/VERSION")" == "$version" ]] || fail 'Archive version differs from release metadata.'
package_build="$(cat "$staging/BUILD_NUMBER")"
[[ "$package_build" =~ ^[1-9][0-9]*$ && ( "$build" == - || "$build" == "$package_build" ) ]] || fail 'Archive build differs from release metadata.'
if [[ -d "$current" ]]; then
  python3 - "$current/VERSION" "$current/BUILD_NUMBER" "$version" "$package_build" <<'PY'
from pathlib import Path
import sys
old=tuple(map(int,Path(sys.argv[1]).read_text().strip().split('.')))+(int(Path(sys.argv[2]).read_text()),)
new=tuple(map(int,sys.argv[3].split('.')))+(int(sys.argv[4]),)
if new < old: raise SystemExit('Refusing to downgrade Cortex Desktop.')
PY
fi
printf '%s\n' "$marker" > "$staging/.cortex-installed"
if [[ ! -L "$launcher" ]]; then
  ln -s "$current/bundle/cortex" "$launcher"
  registered_launcher=true
fi
if [[ ! -f "$desktop" ]]; then
python3 - "$desktop" "$current/bundle/cortex" "$marker" <<'PY'
from pathlib import Path
import sys,tempfile,os
out=Path(sys.argv[1]); command=sys.argv[2]; marker=sys.argv[3]
if '\n' in command or '\r' in command: raise SystemExit('Invalid launcher path')
icon=command.rsplit('/',1)[0]+'/data/native/cortex.png'
icon=icon.replace('\\','\\\\')
command=command.replace('\\','\\\\').replace('"','\\"').replace('$','\\$').replace('`','\\`').replace('%','%%')
with tempfile.NamedTemporaryFile('w', dir=out.parent, delete=False) as f:
    f.write(f'[Desktop Entry]\nType=Application\nName=Cortex\nExec="{command}"\nIcon={icon}\nTerminal=false\nCategories=Utility;\nX-Cortex-Install={marker}\n')
try:
    os.link(f.name,out)
finally:
    os.unlink(f.name)
PY
  registered_desktop=true
fi
previous=
if [[ -d "$current" ]]; then
  previous=$(mktemp -d "$app/previous.XXXXXX")
  rmdir "$previous"
  mv -T "$current" "$previous"
fi
if ! mv -T "$staging" "$current"; then
  [[ -z "$previous" ]] || mv -T "$previous" "$current"
  fail 'Could not activate Cortex Desktop.'
fi
staging=
committed=true
if [[ -n "$previous" ]]; then
  python3 -c 'import shutil,sys; shutil.rmtree(sys.argv[1])' "$previous"
fi
printf 'Cortex Desktop %s is installed at %s\n' "$version" "$launcher"
