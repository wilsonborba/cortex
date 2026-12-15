#!/usr/bin/env python3
"""Correct only the authorized development signature on an immutable built app."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import plistlib
import struct
import subprocess

EXPECTED = '6238a44f742549a60b630c120b13fc1e8f33ae03dc35aaafb7c8906f3da7ab7e'
ALLOWED = {'com.apple.security.app-sandbox': True,
           'com.apple.security.network.client': True,
           'com.apple.security.files.user-selected.read-only': True,
           'com.apple.security.device.audio-input': True}


def run(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.STDOUT).strip()


def text_hashes(data):
    # Compare actual executable instruction sections, excluding code signatures.
    if data[:4] == bytes.fromhex('cafebabe'):
        count = struct.unpack_from('>I', data, 4)[0]
        slices = [struct.unpack_from('>IIIII', data, 8 + 20 * i)[2:4] for i in range(count)]
    else:
        slices = [(0, len(data))]
    result = {}
    for base, size in slices:
        if data[base:base+4] != bytes.fromhex('cffaedfe'):
            raise ValueError('Expected 64-bit Mach-O')
        cpu, commands = struct.unpack_from('<I', data, base+4)[0], struct.unpack_from('<I', data, base+16)[0]
        position = base+32
        for _ in range(commands):
            kind, length = struct.unpack_from('<II', data, position)
            if kind == 0x19:
                sections = struct.unpack_from('<I', data, position+64)[0]
                for n in range(sections):
                    section = position+72+n*80
                    if data[section:section+16].rstrip(b'\0') == b'__text' and data[section+16:section+32].rstrip(b'\0') == b'__TEXT':
                        count = struct.unpack_from('<Q', data, section+40)[0]
                        offset = struct.unpack_from('<I', data, section+48)[0]
                        result[str(cpu)] = hashlib.sha256(data[base+offset:base+offset+count]).hexdigest()
            position += length
    if not result: raise ValueError('No executable instruction sections found')
    return result


def entitlements(app):
    result = subprocess.run(['codesign', '-d', '--entitlements', ':-', str(app)], capture_output=True, check=True)
    return plistlib.loads(result.stdout) if result.stdout.strip() else {}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--input', type=Path, required=True)
    p.add_argument('--output', type=Path, required=True)
    p.add_argument('--entitlements', type=Path, required=True)
    a = p.parse_args()
    if hashlib.sha256(a.input.read_bytes()).hexdigest() != EXPECTED:
        raise ValueError('Not the reviewed immutable source archive')
    safe = plistlib.loads(a.entitlements.read_bytes())
    if safe != ALLOWED: raise ValueError('Development entitlement allowlist differs')
    out = a.output.resolve();out.mkdir(parents=True,exist_ok=True)
    stage = out/'stage';stage.mkdir()
    run('ditto', '-x', '-k', str(a.input.resolve()), str(stage))
    app = stage/'Cortex.app';main = app/'Contents/MacOS/Cortex'
    before = text_hashes(main.read_bytes());original_entitlements = entitlements(app)
    # Existing nested signatures are retained. Only this separate outer app
    # copy is re-signed; there is no Gatekeeper or quarantine manipulation.
    run('codesign', '--force', '--sign', '-', '--entitlements', str(a.entitlements.resolve()), str(app))
    run('codesign', '--verify', '--deep', '--strict', str(app))
    achieved = entitlements(app)
    if achieved != ALLOWED: raise ValueError('Signed entitlements differ from allowlist')
    after = text_hashes(main.read_bytes())
    if before != after: raise ValueError('Executable instructions changed during reseal')
    info = plistlib.loads((app/'Contents/Info.plist').read_bytes())
    if info['CFBundleIdentifier'] != 'com.asodya.cortex' or info['CFBundleShortVersionString'] != '2.9.1' or str(info['CFBundleVersion']) != '23':
        raise ValueError('Original app identity/version changed')
    archive = out/'cortex-macos-universal-QA-classic-keychain.zip'
    run('ditto', '-c', '-k', '--sequesterRsrc', '--keepParent', str(app), str(archive))
    receipt = {'mode':'QA development signature correction; no public distribution',
               'source_commit':'a32537e906104af29885139ebf8ee9b98f5bf7a0',
               'verification_commit':os.environ.get('GITHUB_SHA'),
               'version':'2.9.1','build_number':'23','bundle_id':info['CFBundleIdentifier'],
               'original_zip_sha256':EXPECTED,'filename':archive.name,
               'sha256':hashlib.sha256(archive.read_bytes()).hexdigest(),'size_bytes':archive.stat().st_size,
               'original_entitlements':original_entitlements,'achieved_entitlements':achieved,
               'deep_strict_seal':'passed on genuine macOS','instruction_hashes_before':before,
               'instruction_hashes_after':after,'recompiled':False,'gatekeeper_or_quarantine_modified':False,
               'signature':run('codesign','-dvvv',str(app))}
    (out/'checked-reseal-receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
    with open(os.environ['GITHUB_ENV'],'a') as env:env.write('CORTEX_RESEALED_APP='+str(app)+'\n')


if __name__ == '__main__': main()
