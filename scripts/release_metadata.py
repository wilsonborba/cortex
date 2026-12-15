#!/usr/bin/env python3
"""Stamp Flutter metadata from the same version and explicit release-run instant."""
import argparse
import datetime as dt
import json
import os
from pathlib import Path
import subprocess

ROOT=Path(__file__).resolve().parents[1]

def metadata():
    raw=next(line.split(':',1)[1].strip() for line in (ROOT/'pubspec.yaml').read_text().splitlines() if line.startswith('version:'))
    version,build=raw.split('+',1)
    instant=os.environ.get('CORTEX_DEPLOYED_AT')
    if not instant:
        instant=dt.datetime.now(dt.timezone.utc).isoformat(timespec='seconds')
    parsed=dt.datetime.fromisoformat(instant.replace('Z','+00:00'))
    if parsed.tzinfo is None: raise ValueError('Release-run timestamp must have an explicit timezone')
    bangkok=parsed.astimezone(dt.timezone(dt.timedelta(hours=7)))
    source=subprocess.check_output(['git','-C',str(ROOT),'rev-parse','HEAD'],text=True).strip()
    tree=subprocess.check_output(['git','-C',str(ROOT),'rev-parse','HEAD^{tree}'],text=True).strip()
    return {'app_id':'cortex','app_name':'cortex','package_name':'com.asodya.cortex','version':version,'build_number':build,'deployed_at':bangkok.isoformat(timespec='seconds'),'source_commit':source,'source_tree':tree},f'v{version} · {bangkok:%Y-%m-%d %H:%M:%S} ICT'

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--label',action='store_true')
    parser.add_argument('--native',action='store_true')
    parser.add_argument('--web-root',type=Path)
    args=parser.parse_args();data,label=metadata()
    if args.label: print(label)
    if args.native:
        (ROOT/'lib/dal/data/version.json').write_text(json.dumps(data,indent=2)+'\n')
    if args.web_root:
        target=args.web_root/'version.json';existing=json.loads(target.read_text())
        if existing.get('version')!=data['version'] or str(existing.get('build_number'))!=data['build_number']:
            raise ValueError('Flutter build version does not match the committed release metadata')
        existing.update({key:value for key,value in data.items() if key not in {'app_name','package_name'}});target.write_text(json.dumps(existing,indent=2)+'\n')

if __name__=='__main__':main()
