#!/bin/bash
# On the Linux test VM (docs/HANDOFF.md, "The Linux build"), in its signed-in X11 session: the
# window's buttons (docs/features/linux.md X6) under three GTK button layouts -- Ubuntu's
# three at the right, GNOME's own Close alone, all three at the left -- each in four states:
# the address row, the address in the sidebar (the corner's buttons, sidebar Y54), the
# sidebar on the right with the address in it (its top line's, Y48), and the row hidden with
# the sidebar in the rail (T8, T22). The pointer rests at the window's top trailing corner
# before each capture, where Stedding's buttons show: 2 px under the window's visible top,
# below the shadow the window's _GTK_FRAME_EXTENTS give (10 px with Chromium's own frame, 19
# with GTK's, the theme a new profile takes on GNOME). Captures go to ~/buttons/<layout>-
# <state>.png, each of the browser's own window by its X11 id. GNOME's layout is set through
# gsd-xsettings' overrides and reset at the end. Usage: vm-buttons.sh
export DISPLAY=:0 XAUTHORITY=/run/user/1000/gdm/Xauthority DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
# The desktop is named as the session's own programs see it: over ssh nothing names it, and a
# fault that only GNOME's and XFCE's GTK frame met went unseen (GitHub issue 156, BACKLOG S-608).
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-ubuntu:GNOME}" XDG_SESSION_TYPE=x11
mkdir -p ~/buttons
FEAT="SteddingArcStyleWindow:extra_spaces/2/pin_tabs/1/folder_tabs/3"
shoot() {  # name prefs-json hover-inset from the visible trailing edge (0: no hover)
  local name="$1" prefs="$2" hover="$3" prof best="" area=0 id w h pids x y right top
  prof="$(mktemp -d /tmp/st-buttons.XXXXXX)"; mkdir -p "$prof/Default"
  printf '%s' "$prefs" > "$prof/Default/Preferences"
  /usr/bin/stedding --user-data-dir="$prof" --password-store=basic --no-default-browser-check \
    --no-first-run --enable-features="$FEAT" --window-size=1440,900 --window-position=80,60 \
    https://example.com/ > "$prof/log" 2>&1 &
  sleep 12
  pids=" $(pgrep -f "user-data-dir=$prof" | tr '\n' ' ') "
  for id in $(xwininfo -root -tree | grep -oE '^ +0x[0-9a-f]+' | tr -d ' '); do
    case "$pids" in *" $(xprop -id "$id" _NET_WM_PID 2>/dev/null | awk '{print $3}') "*) ;; *) continue ;; esac
    [ "$(xwininfo -id "$id" | awk '/Map State:/ {print $3}')" = IsViewable ] || continue
    read -r w h < <(xwininfo -id "$id" | awk '/Width:/ {w=$2} /Height:/ {h=$2} END {print w, h}')
    [ $((w*h)) -gt "$area" ] && { best="$id"; area=$((w*h)); }
  done
  if [ -n "$best" ]; then
    if [ "$hover" -gt 0 ]; then
      # The window's X11 box includes its shadow, whose size the frame's extents give (left,
      # right, top, bottom). A fixed 12 px down was inside the window with Chromium's frame
      # and in the shadow with GTK's, where no button shows (BACKLOG S-585).
      read -r x y w < <(xwininfo -id "$best" | awk '/Absolute upper-left X:/ {x=$4} /Absolute upper-left Y:/ {y=$4} /Width:/ {w=$2} END {print x, y, w}')
      read -r right top < <(xprop -id "$best" _GTK_FRAME_EXTENTS | awk -F'[=,]' 'NF >= 5 {print $3 + 0, $4 + 0}')
      right="${right:-0}"; top="${top:-0}"
      xdotool mousemove $((x + w - right - hover)) $((y + top + 2)); sleep 0.6
      xdotool mousemove $((x + w - right - hover - 1)) $((y + top + 3)); sleep 1.5
    fi
    import -window "$best" ~/buttons/"$name".png && echo "$name: $best"
    xdotool mousemove 960 1070
  else echo "$name: no window"; fi
  pkill -TERM -f "user-data-dir=$prof"; sleep 2; pkill -9 -f "user-data-dir=$prof" 2>/dev/null
  grep -iE "Check failed|FATAL:" "$prof/log" | head -2
  rm -rf "$prof"
}
LIGHT='"browser":{"theme":{"color_scheme2":1}}'
for layout in "ubuntu=:minimize,maximize,close" "gnome=appmenu:close" "left=close,minimize,maximize:"; do
  name="${layout%%=*}"
  gsettings set org.gnome.settings-daemon.plugins.xsettings overrides "{'Gtk/DecorationLayout': <'${layout#*=}'>}"
  sleep 2
  # Close alone makes the corner one button wide: the pointer goes nearer the edge.
  hover=54; [ "$name" = gnome ] && hover=18
  shoot "$name-row" "{$LIGHT}" 0
  shoot "$name-corner" "{\"stedding\":{\"sidebar\":{\"address_in_sidebar\":true}},$LIGHT}" "$hover"
  shoot "$name-right" "{\"stedding\":{\"sidebar\":{\"address_in_sidebar\":true,\"on_right\":true}},$LIGHT}" "$hover"
  shoot "$name-hidden" "{\"stedding\":{\"toolbar\":{\"hide_with_sidebar\":true}},\"vertical_tabs\":{\"collapsed_state\":true},$LIGHT}" "$hover"
done
gsettings reset org.gnome.settings-daemon.plugins.xsettings overrides
