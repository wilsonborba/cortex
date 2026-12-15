#!/usr/bin/env python3
"""Only the corrected native OS-launch/Keychain test; never approves an account."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess


def run(*args):
    return subprocess.check_output(args, text=True).strip()


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source', required=True, type=Path)
    p.add_argument('--verification', required=True, type=Path)
    p.add_argument('--output', required=True, type=Path)
    p.add_argument('--platform', choices=['macos', 'ios'], required=True)
    args = p.parse_args()
    source, verification, out = args.source.resolve(), args.verification.resolve(), args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    cache = source / '.cache/apple-startup-qa'
    cache.mkdir(parents=True, exist_ok=True)
    for src, name in [('integration_test/apple_startup_test.dart', 'startup_test.dart'), ('test_driver/apple_workflow_driver.dart', 'driver.dart')]:
        shutil.copy2(verification / src, cache / name)
    diff = subprocess.run(['diff', '-u', str(source / 'integration_test/apple_startup_test.dart'), str(cache / 'startup_test.dart')], capture_output=True, text=True)
    if diff.returncode not in (0, 1):
        raise RuntimeError('Unable to record test-only delta')
    (out / 'test-only.diff').write_text(diff.stdout)
    label = run('bash', str(source / 'scripts/build_version.sh'))
    base = ['flutter', 'drive', '--no-pub', '--driver=.cache/apple-startup-qa/driver.dart', '--target=.cache/apple-startup-qa/startup_test.dart', '--dart-define=CORTEX_APPLE_HOSTED_QA=true', '--dart-define=BUILD_VERSION=' + label]
    environment = {**os.environ, 'CORTEX_APPLE_ARTIFACTS': str(out), 'CORTEX_APPLE_HOSTED_BROWSER_RETURN': 'true'}
    if args.platform == 'macos':
        subprocess.run(base + ['-d', 'macos'], cwd=source, env=environment, check=True)
        return
    devices = json.loads(run('xcrun', 'simctl', 'list', 'devices', 'available', '--json'))
    failures = []
    for family in ['iPhone', 'iPad']:
        choices = [d for group in devices['devices'].values() for d in group if d['name'].startswith(family) and d.get('isAvailable')]
        if not choices:
            failures.append({'family': family, 'reason': 'no simulator'})
            continue
        choices.sort(key=lambda d: ('13' not in d['name'], d['name']))
        device = choices[0]
        uid = device['udid']
        try:
            if device['state'] != 'Booted': run('xcrun', 'simctl', 'boot', uid)
            run('xcrun', 'simctl', 'bootstatus', uid, '-b')
            subprocess.run(base + ['-d', uid], cwd=source,
                           env={**environment, 'CORTEX_APPLE_SIMULATOR_UDID': uid}, check=True)
            receipt = out / 'native-workflow.json'
            if receipt.exists(): receipt.rename(out / (family + '-native-startup.json'))
        except Exception as error:
            failures.append({'family': family, 'error_type': type(error).__name__})
        finally:
            subprocess.run(['xcrun', 'simctl', 'shutdown', uid], check=False)
    (out / 'startup-failures.json').write_text(json.dumps(failures, indent=2) + '\n')
    if failures: raise SystemExit('Focused OS startup test failed; inspect per-family receipts')


if __name__ == '__main__':
    main()
