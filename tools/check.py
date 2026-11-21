#!/usr/bin/env python3
"""Sprawdza, czy pl-PL.json i exception_pl-PL.json pasują do oryginałów firmware.

Użycie: python3 tools/check.py <en-GB.json> <exception_en-GB.json>
Pliki angielskie pochodzą z firmware Snapmakera (/home/lava/resource/locales/ oraz /resource/text/) —
nie są częścią tego repo.
"""
import json, re, sys

def load(p): return json.load(open(p, encoding='utf-8'))

def tokens(s): return sorted(re.findall(r'%[sd]|\{[^}]*\}', s))

def check(en, pl, name):
    ok = True
    missing = [k for k in en if k not in pl]; extra = [k for k in pl if k not in en]
    if missing: ok = False; print(f'{name}: brakuje kluczy: {missing[:10]}')
    if extra: ok = False; print(f'{name}: nadmiarowe klucze: {extra[:10]}')
    for k in en:
        if k in pl and isinstance(en[k], str) and tokens(en[k]) != tokens(pl[k]):
            ok = False; print(f'{name}: niezgodne znaczniki w "{k}"')
    print(f'{name}: {"OK" if ok else "BŁĘDY"} ({len(pl)} kluczy)')
    return ok

if len(sys.argv) != 3: sys.exit(__doc__)
a = check(load(sys.argv[1]), load('pl-PL.json'), 'pl-PL.json')
b = check(load(sys.argv[2]), load('exception_pl-PL.json'), 'exception_pl-PL.json')
sys.exit(0 if a and b else 1)
