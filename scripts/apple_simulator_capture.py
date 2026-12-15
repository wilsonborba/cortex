#!/usr/bin/env python3
"""Actual simulator launches; artifacts are QA evidence, never signed releases."""
import json
from pathlib import Path
import subprocess
import time


def run(*args):
    return subprocess.check_output(args, text=True).strip()


def main():
    out = Path('.cache/apple-artifacts')
    devices = json.loads(run('xcrun', 'simctl', 'list', 'devices', 'available', '--json'))
    receipt = []
    for family in ['iPhone', 'iPad']:
        choices = [device for group in devices['devices'].values() for device in group
                   if device['name'].startswith(family) and device.get('isAvailable')]
        if not choices:
            raise SystemExit(f'No actual available {family} simulator')
        device = choices[0]
        uid = device['udid']
        try:
            if device['state'] != 'Booted':
                run('xcrun', 'simctl', 'boot', uid)
            run('xcrun', 'simctl', 'bootstatus', uid, '-b')
            run('xcrun', 'simctl', 'install', uid, 'build/ios/iphonesimulator/Runner.app')
            launched = run('xcrun', 'simctl', 'launch', uid, 'com.asodya.cortex')
            time.sleep(15)
            run('xcrun', 'simctl', 'io', uid, 'screenshot', str(out / (family + '-first-frame.png')))
            receipt.append({'family': family, 'name': device['name'], 'launched': launched,
                            'evidence': family + '-first-frame.png',
                            'scope': 'actual simulator launch and screenshot; not authenticated acceptance'})
            (out / 'simulator-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
        finally:
            subprocess.run(['xcrun', 'simctl', 'shutdown', uid], check=False)


if __name__ == '__main__':
    main()
