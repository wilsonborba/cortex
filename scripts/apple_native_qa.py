#!/usr/bin/env python3
"""Focused genuine-Apple QA packaging; no account, signing identity, or publication."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import plistlib
import shutil
import subprocess


def run(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.STDOUT).strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--kind', required=True, choices=['macos', 'device'])
    args = parser.parse_args()
    source = args.source.resolve(strict=True)
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    raw = next(line.split(':', 1)[1].strip() for line in (source / 'pubspec.yaml').read_text().splitlines() if line.startswith('version:'))
    version, build = raw.split('+', 1)
    receipt = {'source_commit': run('git', '-C', str(source), 'rev-parse', 'HEAD'),
               'verification_commit': os.environ.get('GITHUB_SHA'), 'version': version, 'build_number': build,
               'kind': args.kind, 'public_distribution': False}
    if args.kind == 'device':
        app = source / 'build/ios/iphoneos/Runner.app'
        info = plistlib.loads((app / 'Info.plist').read_bytes())
        if info.get('CFBundleIdentifier') != 'com.asodya.cortex' or info.get('CFBundleSupportedPlatforms') != ['iPhoneOS']:
            raise ValueError('Not the production Cortex device app')
        if not {1, 2}.issubset(set(info.get('UIDeviceFamily', []))):
            raise ValueError('Both iPhone and iPad are required')
        if (info.get('CFBundleShortVersionString'), str(info.get('CFBundleVersion'))) != (version, build):
            raise ValueError('Device app version mismatch')
        executable = app / info['CFBundleExecutable']
        architectures = run('lipo', '-archs', str(executable)).split()
        if 'arm64' not in architectures:
            raise ValueError('Missing generic device arm64')
        archive = out / f'cortex-ios-{version}-{build}-UNSIGNED-NOT-INSTALLABLE.zip'
        if archive.exists():
            raise ValueError('Refuse to replace an existing candidate')
        run('ditto', '-c', '-k', '--sequesterRsrc', '--keepParent', str(app), str(archive))
        receipt.update(scope='Generic iPhone+iPad release compilation only; unsigned, cannot install on hardware',
                       bundle_id=info['CFBundleIdentifier'], device_families=info['UIDeviceFamily'],
                       supported_platforms=info['CFBundleSupportedPlatforms'], architectures=architectures,
                       main_build_platform=run('xcrun', 'vtool', '-show-build', str(executable)),
                       filename=archive.name, size_bytes=archive.stat().st_size,
                       sha256=hashlib.sha256(archive.read_bytes()).hexdigest())
    else:
        original = source / 'build/macos/Build/Products/Release/Cortex.app'
        verification = subprocess.run(['codesign', '--verify', '--deep', '--strict', str(original)], capture_output=True, text=True)
        (out / 'as-built-codesign.txt').write_text(verification.stdout + verification.stderr)
        chosen = original
        receipt['as_built_seal_valid'] = verification.returncode == 0
        receipt['resealed_for_development'] = False
        if verification.returncode:
            # Preserve the original build. A separate ad-hoc development copy
            # receives bottom-up signatures; no Gatekeeper/quarantine changes.
            chosen = out / 'development/Cortex.app'
            chosen.parent.mkdir(parents=True)
            run('ditto', str(original), str(chosen))
            files = sorted((p for p in chosen.rglob('*') if p.is_file() and not p.is_symlink()), key=lambda p: len(p.parts), reverse=True)
            for file in files:
                if 'Mach-O' in run('file', '-b', str(file)):
                    run('codesign', '--force', '--sign', '-', str(file))
            containers = sorted((p for p in chosen.rglob('*') if p.is_dir() and not p.is_symlink() and p.suffix in {'.framework', '.bundle', '.xpc', '.app'}), key=lambda p: len(p.parts), reverse=True)
            for container in containers:
                run('codesign', '--force', '--sign', '-', str(container))
            run('codesign', '--force', '--sign', '-', '--entitlements', str(source / 'macos/Runner/Release.entitlements'), str(chosen))
            receipt['resealed_for_development'] = True
        run('codesign', '--verify', '--deep', '--strict', str(chosen))
        receipt['final_seal_valid'] = True
        receipt['scope'] = 'Ad-hoc development QA only; no Developer ID, notarization or public installability claim'
        receipt['signature'] = run('codesign', '-dvvv', str(chosen))
        receipt['main_sha256'] = hashlib.sha256((chosen / 'Contents/MacOS/Cortex').read_bytes()).hexdigest()
        run('python3', str(source / 'scripts/package_apple_app.py'), '--app', str(chosen), '--arch', 'x86_64', '--qa', '--output', str(out))
        receipt['chosen_app'] = str(chosen)
        with open(os.environ['GITHUB_ENV'], 'a') as env:
            env.write('CORTEX_MAC_QA_APP=' + str(chosen) + '\n')
    (out / (args.kind + '-qa-receipt.json')).write_text(json.dumps(receipt, indent=2) + '\n')


if __name__ == '__main__':
    main()
