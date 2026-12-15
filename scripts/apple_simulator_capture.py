#!/usr/bin/env python3
"""Actual simulator launches; artifacts are QA evidence, never signed releases."""
import json
import os
from pathlib import Path
import subprocess
import time


def run(*args):
    return subprocess.check_output(args, text=True).strip()


def main():
    out = Path(os.environ.get('CORTEX_APPLE_ARTIFACTS',str(Path.home()/'.cache/cortex-apple-artifacts')))
    devices = json.loads(run('xcrun', 'simctl', 'list', 'devices', 'available', '--json'))
    receipt = []
    failures=[]
    for family in ['iPhone', 'iPad']:
        choices = [device for group in devices['devices'].values() for device in group
                   if device['name'].startswith(family) and device.get('isAvailable')]
        if not choices:
            raise SystemExit(f'No actual available {family} simulator')
        choices.sort(key=lambda device: ('13' not in device['name'], device['name']))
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
            frame_check = run('swift', 'scripts/apple_frame_check.swift', str(out / (family + '-first-frame.png')))
            run('xcrun','simctl','privacy',uid,'grant','microphone','com.asodya.cortex')
            label=run('bash','scripts/build_version.sh')
            subprocess.run(['flutter', 'drive', '--dart-define=CORTEX_APPLE_HOSTED_QA=true', '--driver=test_driver/apple_workflow_driver.dart', '--target=integration_test/apple_workflow_test.dart', '-d', uid,'--dart-define=BUILD_VERSION='+label], check=True, env={**os.environ,'CORTEX_APPLE_HOSTED_BROWSER_RETURN':'true','CORTEX_APPLE_SIMULATOR_UDID':uid})
            # Preserve distinct phone/tablet fixture artifacts.
            for name in ['apple-fixture-chat.png','apple-fixture-workspace.png','native-workflow.json']:
                artifact=out/name
                if artifact.exists(): artifact.rename(out/(family+'-'+name))
            receipt.append({'frame_check': frame_check, 'family': family, 'name': device['name'], 'launched': launched,
                            'evidence': family + '-first-frame.png',
                            'scope': 'actual simulator launch and screenshot; not authenticated acceptance'})
            (out / 'simulator-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
        except Exception as error:
            failures.append({'family':family,'error_type':type(error).__name__})
            (out/'simulator-failures.json').write_text(json.dumps(failures,indent=2)+'\n')
        finally:
            subprocess.run(['xcrun', 'simctl', 'shutdown', uid], check=False)

    if failures: raise SystemExit('One or more independent Apple simulator gates failed; inspect the preserved per-family evidence')

if __name__ == '__main__':
    main()
