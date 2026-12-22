#!/bin/bash
# On the Linux test VM (docs/HANDOFF.md, "The Linux build"), in its signed-in X11 session:
# the installed Stedding in each state below, a fresh profile each, captured by its own X11
# window id into ~/states/<name>.png (light, dark, command, rail, right, address, hidden,
# private, welcome, newtab; a chrome:// address on the command line opens a new tab instead). The visual review of a Linux build reads these beside the
# Mac's and Windows' captures. Usage: vm-states.sh [name...]
export DISPLAY=:0 XAUTHORITY=/run/user/1000/gdm/Xauthority DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
# The desktop is named as the session's own programs see it: over ssh nothing names it, and a
# fault that only GNOME's and XFCE's GTK frame met went unseen (GitHub issue 156, BACKLOG S-608).
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-ubuntu:GNOME}" XDG_SESSION_TYPE=x11
mkdir -p ~/states
URLS=(https://example.com/ https://en.wikipedia.org/wiki/Web_browser https://github.com/)
FEAT="SteddingArcStyleWindow:extra_spaces/2/pin_tabs/1/folder_tabs/3"
shoot() {  # name prefs-json settle extra-args...
  local name="$1" prefs="$2" settle="$3"; shift 3
  local prof; prof="$(mktemp -d /tmp/st-state.XXXXXX)"; mkdir -p "$prof/Default"
  [ -n "$prefs" ] && printf '%s' "$prefs" > "$prof/Default/Preferences"
  /usr/bin/stedding --user-data-dir="$prof" --password-store=basic --no-default-browser-check \
    --window-size=1440,900 --window-position=80,60 "$@" > "$prof/log" 2>&1 &
  sleep "$settle"
  local pids best="" area=0 id w h
  pids=" $(pgrep -f "user-data-dir=$prof" | tr '\n' ' ') "
  for id in $(xwininfo -root -tree | grep -oE '^ +0x[0-9a-f]+' | tr -d ' '); do
    case "$pids" in *" $(xprop -id "$id" _NET_WM_PID 2>/dev/null | awk '{print $3}') "*) ;; *) continue ;; esac
    [ "$(xwininfo -id "$id" | awk '/Map State:/ {print $3}')" = IsViewable ] || continue
    read -r w h < <(xwininfo -id "$id" | awk '/Width:/ {w=$2} /Height:/ {h=$2} END {print w, h}')
    [ $((w*h)) -gt "$area" ] && { best="$id"; area=$((w*h)); }
  done
  if [ -n "$best" ]; then import -window "$best" ~/states/"$name".png && echo "$name: $best"; else echo "$name: no window"; fi
  pkill -TERM -f "user-data-dir=$prof"; sleep 2; pkill -9 -f "user-data-dir=$prof" 2>/dev/null
  grep -iE "FATAL|Check failed" "$prof/log" | head -2
  rm -rf "$prof"
}
WANT="$*"
run() { local n="$1"; shift; [ -z "$WANT" ] || [[ " $WANT " == *" $n "* ]] || return 0; shoot "$n" "$@"; }
run light   '{"browser":{"theme":{"color_scheme2":1}}}' 14 --no-first-run --enable-features="$FEAT" "${URLS[@]}"
# Choosing Dark in Settings leaves the desktop's GTK theme first, which always follows the desktop.
run dark    '{"browser":{"theme":{"color_scheme2":2}},"extensions":{"theme":{"system_theme":0}}}' 14 --no-first-run --enable-features="$FEAT" "${URLS[@]}"
run command '{"browser":{"theme":{"color_scheme2":1}}}' 14 --no-first-run --enable-features="$FEAT/open_command_bar/true" "${URLS[@]}"
run rail    '{"vertical_tabs":{"collapsed_state":true},"browser":{"theme":{"color_scheme2":1}}}' 14 --no-first-run --enable-features="$FEAT" "${URLS[@]}"
run right   '{"stedding":{"sidebar":{"on_right":true}},"browser":{"theme":{"color_scheme2":1}}}' 14 --no-first-run --enable-features="$FEAT" "${URLS[@]}"
run address '{"stedding":{"sidebar":{"address_in_sidebar":true}},"browser":{"theme":{"color_scheme2":1}}}' 14 --no-first-run --enable-features="$FEAT" "${URLS[@]}"
run hidden  '{"stedding":{"toolbar":{"hide_in_compact":true}},"vertical_tabs":{"collapsed_state":true},"browser":{"theme":{"color_scheme2":1}}}' 14 --no-first-run --enable-features="$FEAT" "${URLS[@]}"
run private '{"browser":{"theme":{"color_scheme2":1}}}' 12 --no-first-run --incognito https://example.com/
run welcome '' 14 --stedding-welcome
run newtab  '{"browser":{"theme":{"color_scheme2":1}}}' 12 --no-first-run
