#!/bin/bash
# 提交前隐私检查：确认 EFI config 已脱敏，且文本文件中没有 MAC 地址/邮箱/密钥。
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f EFI/OC/config.plist ]; then
  echo "ERROR: EFI/OC/config.plist not found" >&2
  exit 1
fi

/usr/bin/python3 - <<'PY'
import plistlib, re, pathlib, sys

errors = []
cfg = pathlib.Path('EFI/OC/config.plist')
try:
    with open(cfg, 'rb') as f:
        d = plistlib.load(f)
except Exception as e:
    print(f"ERROR: cannot parse {cfg}: {e}")
    sys.exit(1)

g = d.get('PlatformInfo', {}).get('Generic', {})
if not str(g.get('SystemSerialNumber', '')).startswith('REPLACE_WITH_'):
    errors.append('SystemSerialNumber is not a placeholder')
if not str(g.get('MLB', '')).startswith('REPLACE_WITH_'):
    errors.append('MLB is not a placeholder')
if str(g.get('SystemUUID', '')) != '00000000-0000-0000-0000-000000000000':
    errors.append('SystemUUID is not the all-zero placeholder')
rom = g.get('ROM', b'')
if not isinstance(rom, bytes) or rom != b'\x00' * 6:
    errors.append('ROM is not the 6-byte all-zero placeholder')

text_exts = {'.md', '.txt', '.sh', '.plist', '.json', '.yml', '.yaml', '.cfg', '.conf'}
skip_parts = {'.git'}
mac_re = re.compile(r'(?i)\b(?:[0-9a-f]{2}:){5}[0-9a-f]{2}\b')
email_re = re.compile(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}')
secret_re = re.compile(r'BEGIN (?:OPENSSH|RSA|EC|PRIVATE) PRIVATE KEY|ANTHROPIC_AUTH_TOKEN|ssh_password')

self_path = pathlib.Path('scripts/check-privacy.sh')
for p in pathlib.Path('.').rglob('*'):
    if not p.is_file() or any(part in skip_parts for part in p.parts):
        continue
    if p in (cfg, self_path) or p.suffix.lower() not in text_exts:
        continue
    try:
        t = p.read_text(errors='ignore')
    except Exception:
        continue
    for m in mac_re.finditer(t):
        errors.append(f'MAC-like string in {p}: {m.group(0)}')
    for m in email_re.finditer(t):
        errors.append(f'email-like string in {p}: {m.group(0)}')
    for m in secret_re.finditer(t):
        errors.append(f'possible secret pattern in {p}: {m.group(0)}')

if errors:
    print('Privacy check FAILED:')
    for e in errors:
        print(' -', e)
    sys.exit(1)

print('Privacy check passed: SMBIOS placeholders intact; no MAC/email/secret patterns found in text files.')
PY
