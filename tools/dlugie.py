#!/usr/bin/env python3
"""Wypisuje napisy, które po polsku są dużo dłuższe niż po angielsku (kandydaci na „wychodzi poza ekran").

Użycie: python3 tools/dlugie.py <en-GB.json> [współczynnik, domyślnie 1.5]
Porównuje najdłuższą linię (ekran łamie tekst na \\n). Plik en-GB.json pochodzi z firmware Snapmakera.
"""
import json, sys
if len(sys.argv) < 2: sys.exit(__doc__)
ratio = float(sys.argv[2]) if len(sys.argv) > 2 else 1.5
en = json.load(open(sys.argv[1], encoding='utf-8')); pl = json.load(open('pl-PL.json', encoding='utf-8'))
width = lambda s: max((len(x) for x in s.split('\n')), default=0)
rows = sorted(((width(pl[k]) / max(width(v), 1), width(v), width(pl[k]), k, pl[k]) for k, v in en.items()
               if isinstance(v, str) and not k.startswith('_') and k != 'language_name' and k in pl and width(pl[k]) >= 22), reverse=True)
for r, e, p, k, t in rows:
    if r >= ratio: print(f'{r:.1f}x  EN {e:>3}  PL {p:>3}  {k}: {t[:70]!r}')
