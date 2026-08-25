#!/usr/bin/env bash
set -Eeuo pipefail

PANEL_DIR="${1:-/var/www/pterodactyl}"
THEME_DIR="$PANEL_DIR/public/themes/my-theme"
BACKUP_ROOT="/var/backups/my-theme"

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Jalankan sebagai root: sudo bash uninstall.sh [path-panel]" >&2
  exit 1
fi
if [[ ! -d "$PANEL_DIR" || ! -f "$PANEL_DIR/artisan" ]]; then
  echo "Panel Pterodactyl tidak ditemukan di $PANEL_DIR" >&2
  exit 2
fi

LATEST=""
if [[ -d "$BACKUP_ROOT" ]]; then
  LATEST="$(find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -type d -printf '%T@ %p\n' 2>/dev/null | sort -nr | head -n 1 | cut -d' ' -f2- || true)"
fi

if [[ -n "$LATEST" && -d "$LATEST/views" ]]; then
  while IFS= read -r -d '' backup; do
    relative="${backup#"$LATEST/views/"}"
    target="$PANEL_DIR/resources/views/$relative"
    mkdir -p "$(dirname "$target")"
    cp -f "$backup" "$target"
  done < <(find "$LATEST/views" -type f -print0)
fi

if [[ -d "$THEME_DIR" ]]; then
  rm -rf -- "$THEME_DIR"
fi

php "$PANEL_DIR/artisan" view:clear >/dev/null 2>&1 || true
php "$PANEL_DIR/artisan" config:clear >/dev/null 2>&1 || true
php "$PANEL_DIR/artisan" cache:clear >/dev/null 2>&1 || true

chown -R www-data:www-data "$PANEL_DIR/resources/views" 2>/dev/null || true
if [[ -n "$LATEST" && -d "$LATEST/views" ]]; then
  echo "Tema my-theme dihapus dan layout dipulihkan dari: $LATEST"
else
  echo "Tema my-theme dihapus. Tidak ada backup layout yang ditemukan."
fi
