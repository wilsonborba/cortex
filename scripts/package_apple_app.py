#!/usr/bin/env python3
"""Verify a Mac release before packaging; never signs or publishes anything."""
import argparse
import hashlib
import json
from pathlib import Path
import plistlib
import re
import subprocess
import sys


def command(*args):
    return subprocess.run(args, check=True, text=True, capture_output=True).stdout.strip()


def inspect_bundle(app, required_arch):
    app = app.resolve(strict=True)
    info = plistlib.loads((app / 'Contents/Info.plist').read_bytes())
    if info.get('CFBundleIdentifier') != 'com.asodya.cortex':
        raise ValueError('Not the Cortex application')
    expected = Path(__file__).resolve().parents[1] / 'pubspec.yaml'
    version = next(line.split(':', 1)[1].strip() for line in expected.read_text().splitlines() if line.startswith('version:'))
    name, build = version.split('+', 1)
    if str(info.get('CFBundleShortVersionString')) != name or str(info.get('CFBundleVersion')) != build:
        raise ValueError('Bundle version/build differs from the release source')
    architectures = None
    machos = []
    for file in sorted(app.rglob('*')):
        if not file.is_file() or file.is_symlink():
            continue
        if 'Mach-O' not in command('file', '-b', str(file)):
            continue
        slices = set(command('lipo', '-archs', str(file)).split())
        architectures = slices if architectures is None else architectures & slices
        machos.append({'path': str(file.relative_to(app)), 'architectures': sorted(slices)})
    if not architectures or required_arch not in architectures:
        raise ValueError('A nested executable lacks the requested architecture')
    return app, info, architectures, machos


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--app', required=True, type=Path)
    parser.add_argument('--arch', required=True, choices=['arm64', 'x86_64'])
    parser.add_argument('--output', type=Path, default=Path('.cache/apple-dist'))
    parser.add_argument('--qa', action='store_true', help='Produce a labelled QA archive, never release-source metadata')
    parser.add_argument('--team-id', help='Expected public Apple team identifier for verified distribution')
    parser.add_argument('--notarization-id', help='Accepted notarization submission UUID')
    args = parser.parse_args()
    if sys.platform != 'darwin':
        parser.error('Verification requires the real Apple tools on macOS')
    app, info, architectures, machos = inspect_bundle(args.app, args.arch)
    args.output.mkdir(parents=True, exist_ok=True)
    mode = 'QA-NOT-DISTRIBUTION' if args.qa else 'verified'
    receipt = {'schema_version': 1, 'mode': mode, 'bundle_id': info['CFBundleIdentifier'],
               'version': info['CFBundleShortVersionString'], 'build_number': int(info['CFBundleVersion']),
               'architectures': sorted(architectures), 'executables': machos}
    if not args.qa:
        import uuid
        if not args.team_id or not re.fullmatch(r'[A-Z0-9]{10}', args.team_id) or not args.notarization_id:
            parser.error('A real team and accepted notarization UUID are required; use --qa for unsigned candidates')
        uuid.UUID(args.notarization_id)
        command('codesign', '--verify', '--deep', '--strict', str(app))
        signature = subprocess.run(['codesign', '-dvvv', str(app)], check=True, capture_output=True, text=True).stderr
        if f'TeamIdentifier={args.team_id}' not in signature or 'Authority=Developer ID Application:' not in signature:
            raise ValueError('Distribution signature does not match the approved Developer ID team')
        command('xcrun', 'stapler', 'validate', str(app))
        command('spctl', '--assess', '--type', 'execute', str(app))
        certificate = args.output / '.release-certificate'
        try:
            command('codesign', '-d', '--extract-certificates', str(certificate), str(app))
            identity = hashlib.sha256(Path(str(certificate) + '0').read_bytes()).hexdigest()
        finally:
            for file in args.output.glob('.release-certificate*'):
                file.unlink()
        receipt.update(signing_team_id=args.team_id, signing_identity_sha256=identity,
                       notarization_id=args.notarization_id)
    suffix = 'universal' if {'arm64', 'x86_64'} <= architectures else args.arch
    filename = f'cortex-macos-{suffix}' + ('-QA.zip' if args.qa else '.zip')
    archive = args.output / filename
    if archive.is_symlink() or archive.exists():
        raise ValueError('Refuse to overwrite an existing immutable candidate')
    command('ditto', '-c', '-k', '--sequesterRsrc', '--keepParent', str(app), str(archive))
    receipt.update(filename=filename, size_bytes=archive.stat().st_size,
                   sha256=hashlib.sha256(archive.read_bytes()).hexdigest())
    receipt_file = args.output / (filename + '.receipt.json')
    receipt_file.write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps({'filename': filename, 'architectures': sorted(architectures), 'mode': mode}))


if __name__ == '__main__':
    main()
