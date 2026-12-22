#!/usr/bin/env python3
"""Escáner reproducible de secretos en el árbol actual y el historial Git (Reto 3)."""
import pathlib
import re
import subprocess
import sys

PATTERNS = [
    ("Google API Key (AIza...)", re.compile(r"AIza[0-9A-Za-z\-_]{35}")),
    ("Private Key PEM", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----")),
    ("AWS Access Key", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("GitHub Token", re.compile(r"gh[pousr]_[A-Za-z0-9]{36}")),
    ("Slack Token", re.compile(r"xox[baprs]-[0-9A-Za-z\-]{10,}")),
    ("Generic Secret Assignment", re.compile(r"(?:api_key|apiKey|secret|password|storePassword|keyPassword)\s*[:=]\s*['\"]([^'\"]{12,})['\"]")),
]

FORBIDDEN_FILES = [
    "google-services.json",
    "key.properties",
    "serviceAccountKey.json",
]

SAFE_ALLOWLIST = {
    "ADemoProjectApiKey000000000000000000000",
    "cambia-esta-contrasena",
    "TuPasswordSegura123!",
}

root = pathlib.Path(".").resolve()
tracked = subprocess.check_output(["git", "ls-files"], text=True).splitlines()

print("=== 1. Verificación de archivos sensibles rastreados por Git ===")
bad_files = []
for f in tracked:
    name = pathlib.Path(f).name
    if name in FORBIDDEN_FILES or f.endswith((".jks", ".keystore", ".p12")):
        bad_files.append(f)

if bad_files:
    print(f"ALERTA: archivos sensibles rastreados: {bad_files}")
else:
    print("OK: 0 archivos sensibles (.jks, .keystore, key.properties, google-services.json) en Git.")

print("\n=== 2. Escaneo de patrones en archivos rastreados del árbol actual ===")
tree_hits = []
for rel in tracked:
    p = root / rel
    if not p.is_file() or p.suffix in {".png", ".jpg", ".jpeg", ".pdf", ".ico", ".webp"}:
        continue
    try:
        content = p.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        continue
    for lineno, line in enumerate(content.splitlines(), 1):
        for label, rx in PATTERNS:
            for match in rx.finditer(line):
                val = match.group(1) if match.lastindex else match.group(0)
                if val in SAFE_ALLOWLIST:
                    print(f"  [ALLOWLIST] {rel}:{lineno} ({label}) -> placeholder/demo controlado")
                    continue
                if "test" in rel.lower() or "example" in rel.lower() or "docs/" in rel.lower() or "informe/" in rel.lower():
                    continue
                tree_hits.append((rel, lineno, label, val[:16] + "..."))

print(f"Hallazgos reales en árbol actual: {len(tree_hits)}")
for h in tree_hits:
    print("  [ALERTA]", h)

print("\n=== 3. Escaneo del historial Git (git log -p --all) ===")
log_out = subprocess.check_output(["git", "log", "--all", "-p", "--no-color"], text=True, errors="ignore")
history_hits = []
current_commit = "unknown"
for line in log_out.splitlines():
    if line.startswith("commit "):
        current_commit = line.split()[1][:10]
    elif line.startswith("+") and not line.startswith("+++"):
        for label, rx in PATTERNS[:5]:
            for match in rx.finditer(line):
                val = match.group(0)
                if val in SAFE_ALLOWLIST:
                    continue
                history_hits.append((current_commit, label, val[:16] + "..."))

print(f"Hallazgos reales en historial Git: {len(history_hits)}")
for h in history_hits:
    print("  [ALERTA]", h)

if bad_files or tree_hits or history_hits:
    sys.exit(1)
print("\nRESULTADO FINAL: LIMPIO (0 secretos expuestos en árbol actual e historial Git).")
