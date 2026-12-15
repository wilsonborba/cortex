#!/usr/bin/env python3
"""Archive and launch an actual production-entrypoint simulator build; never a device installer."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import plistlib
import subprocess
import time


def run(*args):
    return subprocess.check_output(args, text=True).strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--launch', action='store_true')
    args = parser.parse_args()
    source = args.source.resolve(strict=True)
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    app = source / 'build/ios/iphonesimulator/Runner.app'
    info = plistlib.loads((app / 'Info.plist').read_bytes())
    if info.get('CFBundleIdentifier') != 'com.asodya.cortex':
        raise ValueError('Wrong application identity')
    if info.get('CFBundleSupportedPlatforms') != ['iPhoneSimulator']:
        raise ValueError('This is not a simulator app')
    if not {1, 2}.issubset(set(info.get('UIDeviceFamily', []))):
        raise ValueError('Both iPhone and iPad must be supported')
    version, build = next(line.split(':', 1)[1].strip() for line in
                          (source / 'pubspec.yaml').read_text().splitlines()
                          if line.startswith('version:')).split('+', 1)
    if (info.get('CFBundleShortVersionString'), str(info.get('CFBundleVersion'))) != (version, build):
        raise ValueError('Simulator bundle differs from committed version')
    architectures = None
    executables = []
    for file in sorted(app.rglob('*')):
        if not file.is_file() or file.is_symlink():
            continue
        if 'Mach-O' not in run('file', '-b', str(file)):
            continue
        slices = set(run('lipo', '-archs', str(file)).split())
        architectures = slices if architectures is None else architectures & slices
        executables.append({'path': str(file.relative_to(app)), 'architectures': sorted(slices)})
    if not architectures or not architectures <= {'arm64', 'x86_64'}:
        raise ValueError('No usable common simulator architecture')
    archive = output / 'cortex-ios-SIMULATOR-NOT-DEVICE.zip'
    if archive.exists():
        raise ValueError('Refuse to replace an existing candidate')
    run('ditto', '-c', '-k', '--sequesterRsrc', '--keepParent', str(app), str(archive))
    receipt = {
        'scope': 'actual production entrypoint on Xcode simulators; not installable on iPhone/iPad hardware',
        'source_commit': run('git', '-C', str(source), 'rev-parse', 'HEAD'),
        'verification_commit': os.environ.get('GITHUB_SHA'),
        'bundle_id': info['CFBundleIdentifier'], 'version': version, 'build_number': build,
        'supported_platforms': info['CFBundleSupportedPlatforms'],
        'device_families': info['UIDeviceFamily'], 'minimum_os_version': info.get('MinimumOSVersion'),
        'architectures': sorted(architectures), 'executables': executables,
        'runner_architecture': run('uname', '-m'),
        'main_build_platform': run('xcrun', 'vtool', '-show-build', str(app / info['CFBundleExecutable'])),
        'filename': archive.name, 'size_bytes': archive.stat().st_size,
        'sha256': hashlib.sha256(archive.read_bytes()).hexdigest(),
    }
    (output / 'simulator-archive-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    if not args.launch:
        return
    devices = json.loads(run('xcrun', 'simctl', 'list', 'devices', 'available', '--json'))
    launches = []
    failures = []
    for family in ['iPhone', 'iPad']:
        choices = [device for group in devices['devices'].values() for device in group
                   if device['name'].startswith(family) and device.get('isAvailable')]
        if not choices:
            failures.append({'family': family, 'reason': 'No available simulator'})
            continue
        choices.sort(key=lambda device: ('13' not in device['name'], device['name']))
        device = choices[0]
        uid = device['udid']
        try:
            if device['state'] != 'Booted':
                run('xcrun', 'simctl', 'boot', uid)
            run('xcrun', 'simctl', 'bootstatus', uid, '-b')
            run('xcrun', 'simctl', 'install', uid, str(app))
            launched = run('xcrun', 'simctl', 'launch', uid, 'com.asodya.cortex')
            time.sleep(15)
            image = output / (family + '-production-first-frame.png')
            run('xcrun', 'simctl', 'io', uid, 'screenshot', str(image))
            check = run('swift', str(source / 'scripts/apple_frame_check.swift'), str(image))
            launches.append({'family': family, 'simulator': device['name'], 'launch': launched,
                             'image': image.name, 'frame_check': check})
        except Exception as error:
            failures.append({'family': family, 'error_type': type(error).__name__})
        finally:
            subprocess.run(['xcrun', 'simctl', 'shutdown', uid], check=False)
    (output / 'production-startup-receipt.json').write_text(json.dumps(
        {'scope': 'actual native first frame only; no account or login approval',
         'launches': launches, 'failures': failures}, indent=2) + '\n')
    if failures:
        raise SystemExit('A simulator startup gate failed; archive and per-device evidence are preserved')


if __name__ == '__main__':
    main()
