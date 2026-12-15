import json
import os
import re
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[2]
VERSION,BUILD=re.search(r'^version:\s*([^+\s]+)\+(\d+)',(ROOT/'pubspec.yaml').read_text(),re.MULTILINE).groups()
class AppleMetadataTest(unittest.TestCase):
    def run_script(self,*args):
        return subprocess.run(['python3',str(ROOT/'scripts/release_metadata.py'),*args],cwd=ROOT,env={**os.environ,'CORTEX_DEPLOYED_AT':'2026-12-15T15:00:01Z'},capture_output=True,text=True)
    def test_exact_single_line_ict_label(self):
        self.assertEqual(self.run_script('--label').stdout.strip(),f'v{VERSION} · 2026-12-15 22:00:01 ICT')
    def test_preserves_flutter_string_version_and_build_with_separate_source(self):
        cache=ROOT/'.cache';cache.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(prefix='apple-metadata-',dir=cache) as directory:
            target=Path(directory)/'version.json';target.write_text(json.dumps({'version':VERSION,'build_number':BUILD,'app_name':'cortex','package_name':'cortex'}))
            result=self.run_script('--web-root',directory);self.assertEqual(result.returncode,0,result.stderr)
            data=json.loads(target.read_text());self.assertEqual(data['version'],VERSION);self.assertEqual(data['build_number'],BUILD);self.assertEqual(data['deployed_at'],'2026-12-15T22:00:01+07:00');self.assertEqual(len(data['source_commit']),40);self.assertEqual(data['package_name'],'cortex')
    def test_refuses_version_mismatch_without_rewriting_build(self):
        cache=ROOT/'.cache';cache.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(prefix='apple-metadata-',dir=cache) as directory:
            target=Path(directory)/'version.json';original=json.dumps({'version':'2.8.1','build_number':'21'});target.write_text(original)
            self.assertNotEqual(self.run_script('--web-root',directory).returncode,0);self.assertEqual(target.read_text(),original)
if __name__=='__main__':unittest.main()
