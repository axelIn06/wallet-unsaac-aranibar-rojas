#!/usr/bin/env python3
"""Resumen de cobertura a partir de coverage/lcov.info (alternativa portable a lcov --summary)."""
import pathlib
import sys

lcov_path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "coverage/lcov.info")
if not lcov_path.exists():
    print(f"No se encontró {lcov_path}", file=sys.stderr)
    sys.exit(1)

files = []
current = None
lf = lh = 0

for line in lcov_path.read_text(encoding="utf-8").splitlines():
    if line.startswith("SF:"):
        current = line[3:]
        lf = lh = 0
    elif line.startswith("LF:"):
        lf = int(line[3:])
    elif line.startswith("LH:"):
        lh = int(line[3:])
    elif line == "end_of_record" and current is not None:
        pct = (lh / lf * 100.0) if lf else 100.0
        files.append((current, lh, lf, pct))
        current = None

total_lh = sum(item[1] for item in files)
total_lf = sum(item[2] for item in files)
total_pct = (total_lh / total_lf * 100.0) if total_lf else 0.0

print(f"TOTAL: {total_lh} / {total_lf} líneas ({total_pct:.1f} %) en {len(files)} archivos")
print("-" * 88)
print(f"{'Archivo':62s} {'Cub.':>6s} {'Tot.':>6s} {'%':>7s}")
print("-" * 88)
for path, hit, found, pct in sorted(files, key=lambda x: x[3]):
    short = path if len(path) <= 62 else "..." + path[-59:]
    print(f"{short:62s} {hit:6d} {found:6d} {pct:6.1f}%")
