#!/usr/bin/env bash
set -euo pipefail

choice=$(printf "Lock\nSuspend\nLogout\nReboot\nShutdown" | fuzzel --dmenu --lines 5 --prompt "Power >  ")

case "$choice" in
    Lock)     hyprlock ;;
    Suspend)  systemctl suspend ;;
    Logout)   niri msg action quit ;;
    Reboot)   systemctl reboot ;;
    Shutdown) systemctl poweroff ;;
esac
