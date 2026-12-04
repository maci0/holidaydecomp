"""Count declaration spellings in tracked Pascal source, excluding comments and literals."""
from collections import Counter
from pathlib import Path
import json
import re
import subprocess


def category(name):
    if re.fullmatch(r'(?:Proc\d+_|Far|Stub|[GDWLB]|Buf|Cell)[0-9A-F]+|[AF]\d+', name, re.I):
        return 'placeholder'
    if re.search(r'Unknown|Unresolved|Opaque|Reserved|^Pad|^Data[0-9]', name, re.I):
        return 'explicit_unknown_or_layout'
    return 'descriptive_candidate'


def census():
    counts = Counter()
    files = {}
    paths = subprocess.check_output(['git', 'ls-files', 'src/main', 'src/data']).decode().splitlines()
    for name in paths:
        path = Path(name)
        if path.suffix.upper() not in ('.PAS', '.DPR', '.INC'):
            continue
        text = path.read_bytes().decode('latin1')
        text = re.sub(r"\{.*?\}|\(\*.*?\*\)|'(?:''|[^'])*'", '', text, flags=re.S)
        declarations = re.findall(r'(?im)^\s*(?:procedure|function|constructor|destructor)\s+([\w.]+)', text)
        for group in re.findall(r'(?m)^\s*([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s*(?::(?!=)|=(?!=))', text):
            declarations.extend(re.split(r'\s*,\s*', group))
        unique = set(declarations)
        per_file = Counter(category(identifier) for identifier in unique)
        files[name] = dict(per_file)
        counts.update(per_file)
    return {'scope': 'Unique declaration spellings per tracked source file; line-based scan excludes inline declarations.',
            'interpretation': 'Descriptive candidates require semantic review. Counts include SDK declarations and layout views.',
            'counts': dict(counts), 'files': files}


if __name__ == '__main__':
    assert category('D1330') == 'placeholder'
    assert category('OpaqueTail') == 'explicit_unknown_or_layout'
    assert category('PlayerNameSelectionStrides') == 'descriptive_candidate'
    print(json.dumps(census(), indent=2))
