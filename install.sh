#!/usr/bin/env bash
set -euo pipefail

[[ "$(id -u)" -eq 0 ]] && { echo "Run as normal user, not root." >&2; exit 1; }

DOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0; HOME_ONLY=0; NO_PKGS=0

for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=1 ;;
    --home)       HOME_ONLY=1 ;;
    --no-pkgs)    NO_PKGS=1 ;;
    -h|--help)    echo "Usage: $0 [--dry-run] [--home] [--no-pkgs]"; exit 0 ;;
    *)            echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

run() {
  if (( DRY_RUN )); then echo "[PLAN] $*"; else "$@"; fi
}

if (( ! HOME_ONLY && ! NO_PKGS )) && [[ -f "$DOT_DIR/system/inventory/pkglist.txt" ]]; then
  echo "==> Installing official packages..."
  mapfile -t pkgs < <(grep -v '^[[:space:]]*$' "$DOT_DIR/system/inventory/pkglist.txt")
  (( ${#pkgs[@]} > 0 )) && run sudo pacman -S --needed "${pkgs[@]}"
fi

echo "==> Stowing home/ packages..."
run mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.icons"
stow_pkgs=()
for d in "$DOT_DIR/home"/*; do [[ -d "$d" ]] && stow_pkgs+=("$(basename "$d")"); done
run stow -R -v -d "$DOT_DIR/home" -t "$HOME" "${stow_pkgs[@]}"

if (( ! HOME_ONLY )) && [[ -d "$DOT_DIR/system/etc" ]]; then
  echo "==> Deploying system/etc configs..."
  while IFS= read -r src; do
    rel="${src#"$DOT_DIR/system/"}"
    dst="/$rel"
    mode=644
    if [[ "$rel" == etc/sudoers.d/* ]]; then
      mode=440
      sudo visudo -cf "$src" >/dev/null
    fi
    run sudo install -D -m "$mode" -o root -g root "$src" "$dst"
  done < <(find "$DOT_DIR/system/etc" -type f | sort)
  (( ! DRY_RUN )) && sudo sysctl --system >/dev/null
fi

echo "Done."
