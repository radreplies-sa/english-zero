#!/usr/bin/env python3
"""Pre-release check for app_f/assets/dict.tsv. Exit 1 on any problem."""
import re, sys, unicodedata
path = sys.argv[1] if len(sys.argv) > 1 else 'app_f/assets/dict.tsv'
raw = open(path, encoding='utf-8').read()
errs = []
if not raw.endswith('\n'): errs.append('no trailing newline')
for n, line in enumerate(raw.split('\n')[:-1], 1):
    p = line.split('\t')
    if len(p) != 4: errs.append(f'{n}: {len(p)} columns'); continue
    en, pos, ar, ipa = p
    if not en or not pos or not ar.strip(): errs.append(f'{n}: empty field')
    for i, c in enumerate(p):
        if c != c.strip() or '  ' in c: errs.append(f'{n}: stray whitespace in column {i+1}')
        if any(unicodedata.category(ch) in ('Cc', 'Cf') for ch in c): errs.append(f'{n}: control/hidden char in column {i+1}')
    if ipa and (ipa.count('/') != 2 or not (ipa.startswith('/') and ipa.endswith('/')) or ipa.count('(') != ipa.count(')') or ipa.count('[') != ipa.count(']')):
        errs.append(f'{n}: IPA not balanced: {ipa}')
    if re.search(r' [،؛؟]', ar): errs.append(f'{n}: space before Arabic punctuation')
print(f'{len(raw.splitlines())} rows checked, {len(errs)} problems')
for e in errs[:50]: print(' ', e)
sys.exit(1 if errs else 0)
