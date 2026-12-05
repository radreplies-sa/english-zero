#!/usr/bin/env python3
"""Pre-release check for app_f/assets/dict.tsv (schema: en, pos, ar, ipa).
Usage: validate_dict.py [dict.tsv] [--report /path/prefix]
Exit 1 on structural problems. Duplicate word+POS and flagged terms are reported as warnings."""
import re, sys, json, unicodedata, os
from collections import defaultdict
args = [a for a in sys.argv[1:] if not a.startswith('--')]
path = args[0] if args else 'app_f/assets/dict.tsv'
prefix = sys.argv[sys.argv.index('--report') + 1] if '--report' in sys.argv else None
raw = open(path, encoding='utf-8').read()
errs, warns = [], []
if not raw.endswith('\n'): errs.append('no trailing newline')
terms = {'en': set(), 'ar': set()}
tp = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'flagged_terms.txt')
if os.path.exists(tp):
    for l in open(tp, encoding='utf-8'):
        l = l.strip()
        if l and not l.startswith('#') and ':' in l:
            k, v = l.split(':', 1); terms[k].add(v)
seen = defaultdict(list); rows = 0; blank = 0
for n, line in enumerate(raw.split('\n')[:-1], 1):
    if not line.strip(): blank += 1; errs.append(f'{n}: blank line'); continue
    p = line.split('\t'); rows += 1
    if len(p) != 4: errs.append(f'{n}: {len(p)} columns'); continue
    en, pos, ar, ipa = p
    seen[(en, pos)].append(n)
    if not en or not pos or not ar.strip(): errs.append(f'{n}: empty field')
    for i, c in enumerate(p):
        if c != c.strip() or '  ' in c: errs.append(f'{n}: stray whitespace in column {i+1}')
        if any(unicodedata.category(ch) in ('Cc', 'Cf') for ch in c): errs.append(f'{n}: control/hidden char in column {i+1}')
    if ipa and (ipa.count('/') != 2 or not (ipa.startswith('/') and ipa.endswith('/')) or ipa.count('(') != ipa.count(')') or ipa.count('[') != ipa.count(']')):
        errs.append(f'{n}: IPA not balanced: {ipa}')
    if re.search(r' [،؛؟]', ar): errs.append(f'{n}: space before Arabic punctuation')
    if en in terms['en']: warns.append(f'{n}: flagged English term {en} ({pos})')
    for item in re.split(r'[،؛]', ar):
        if item.strip() in terms['ar']: warns.append(f'{n}: flagged Arabic term in {en} ({pos}): {item.strip()}')
for k, v in seen.items():
    if len(v) > 1: warns.append(f'duplicate word+POS {k[0]} ({k[1]}) lines {v}')
summary = {'rows': rows, 'blank_lines': blank, 'problems': len(errs), 'warnings': len(warns)}
print(json.dumps(summary))
for e in errs[:50]: print('  ERROR', e)
for w in warns[:20]: print('  WARN', w)
if prefix:
    json.dump({'summary': summary, 'errors': errs, 'warnings': warns}, open(prefix + '.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    open(prefix + '.txt', 'w', encoding='utf-8').write(json.dumps(summary) + '\n' + '\n'.join(['ERROR ' + e for e in errs] + ['WARN ' + w for w in warns]) + '\n')
sys.exit(1 if errs else 0)
