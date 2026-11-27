#!/usr/bin/env bash
set -euo pipefail

pick=$(cliphist list | fuzzel --dmenu --prompt "Clipboard >  ")
if [[ -n "${pick:-}" ]]; then
    printf '%s' "$pick" | cliphist decode | wl-copy
fi
