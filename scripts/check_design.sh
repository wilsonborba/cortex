#!/usr/bin/env bash
# Enforce Asodya v3 design system constraints during tests.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
python3 - <<'PY'
from pathlib import Path
import re, sys

root = Path('lib')
errors = []

for path in sorted(root.rglob('*.dart')):
    name = path.as_posix()
    text = path.read_text()
    lines = text.splitlines()
    for i, line in enumerate(lines):
        def fail(reason):
            errors.append(f'{name}:{i+1}: {reason}')

        if re.search(r'\b(?:Icons|FluentIcons)\.', line):
            fail('Use the central Adobe Spectrum 2 AppIcons / AsodyaIcons map')
        if 'fluentui_system_icons' in line:
            fail('Microsoft Fluent icon package is removed in Asodya v3')
        if re.search(
            r'Color\s*\(\s*0x|Color\.from(?:RGBO|ARGB)\s*\(|\bColors\.(?!transparent\b)[a-z]',
            line,
        ) and not name.endswith('/theme/tokens.dart'):
            fail('Use a color token from tokens.dart or asodya_ui')
        if 'withOpacity(' in line or 'MaterialStateProperty' in line:
            fail('Use the current Flutter color and state APIs')
        if (
            'DropdownButton' in line
            and '/screens/' in name
            and '/screens/usage/' not in name
        ):
            fail('Use the shared select control in redesigned screens')

if errors:
    print('\n'.join(errors))
    sys.exit(1)
print('Design checks passed')
PY
