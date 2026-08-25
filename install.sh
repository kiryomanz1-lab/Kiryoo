#!/usr/bin/env bash
set -Eeuo pipefail

PANEL_DIR="${1:-/var/www/pterodactyl}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="$PANEL_DIR/public/themes/my-theme"
STAMP="$(date +%Y%m%d%H%M%S)"
BACKUP_DIR="/var/backups/my-theme/$STAMP"
MANIFEST="$THEME_DIR/installed-files.txt"

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Jalankan sebagai root: sudo bash install.sh [path-panel]" >&2
  exit 1
fi
if [[ ! -d "$PANEL_DIR" || ! -f "$PANEL_DIR/artisan" ]]; then
  echo "Panel Pterodactyl tidak ditemukan di $PANEL_DIR" >&2
  exit 2
fi
for required in cp find grep python3; do
  command -v "$required" >/dev/null || { echo "Dependensi tidak ditemukan: $required" >&2; exit 3; }
done

mkdir -p "$BACKUP_DIR" "$THEME_DIR"
if [[ -d "$THEME_DIR" && -n "$(find "$THEME_DIR" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]]; then
  cp -a "$THEME_DIR" "$BACKUP_DIR/theme-before"
fi

cp -f "$SCRIPT_DIR/logo.png" "$THEME_DIR/logo.png"
cp -f "$SCRIPT_DIR/background.jpg" "$THEME_DIR/background.jpg"
cp -f "$SCRIPT_DIR/theme.css" "$THEME_DIR/theme.css"
cp -f "$SCRIPT_DIR/theme-loader.js" "$THEME_DIR/theme-loader.js"
printf '%s\n' "$THEME_DIR/logo.png" "$THEME_DIR/background.jpg" "$THEME_DIR/theme.css" "$THEME_DIR/theme-loader.js" > "$MANIFEST"

THEME_STAMP="$STAMP" BACKUP_DIR="$BACKUP_DIR" MANIFEST="$MANIFEST" python3 - "$PANEL_DIR/resources/views" <<'PY'
from pathlib import Path
import os
import sys

root = Path(sys.argv[1])
stamp = os.environ['THEME_STAMP']
backup_dir = Path(os.environ['BACKUP_DIR'])
manifest = Path(os.environ['MANIFEST'])
loader = f'''<script id="my-theme-loader" src="/themes/my-theme/theme-loader.js?v={stamp}"></script>'''
modified = []

if root.exists():
    for path in root.rglob('*.blade.php'):
        posix = path.as_posix()
        if '/vendor/' in posix or path.name.endswith('email.blade.php'):
            continue
        try:
            source = path.read_text()
        except OSError:
            continue
        if '</head>' not in source or 'id="my-theme-loader"' in source:
            continue
        relative = path.relative_to(root)
        backup = backup_dir / 'views' / relative
        backup.parent.mkdir(parents=True, exist_ok=True)
        backup.write_text(source)
        path.write_text(source.replace('</head>', '    ' + loader + '\n</head>', 1))
        modified.append(str(path))

with manifest.open('a') as out:
    for item in modified:
        out.write(item + '\n')
if not modified:
    print('Peringatan: layout utama tidak ditemukan; asset tema tetap dipasang.', file=sys.stderr)
else:
    print(f'Loader tema dipasang pada {len(modified)} layout utama.')
PY

chown -R www-data:www-data "$THEME_DIR" 2>/dev/null || true
php "$PANEL_DIR/artisan" view:clear >/dev/null 2>&1 || true
php "$PANEL_DIR/artisan" config:clear >/dev/null 2>&1 || true
php "$PANEL_DIR/artisan" cache:clear >/dev/null 2>&1 || true

test -s "$THEME_DIR/logo.png"
test -s "$THEME_DIR/background.jpg"
test -s "$THEME_DIR/theme.css"
test -s "$THEME_DIR/theme-loader.js"
grep -q 'my-theme' "$THEME_DIR/theme-loader.js"
echo "Tema my-theme berhasil dipasang."
echo "Backup: $BACKUP_DIR"
echo "Asset: $THEME_DIR"
