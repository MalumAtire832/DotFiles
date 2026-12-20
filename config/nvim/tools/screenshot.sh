#!/bin/bash
# screenshot.sh: screenshots of this nvim setup as it really renders.
#
# Starts a throwaway headless sway session (its own Wayland display, nothing
# appears on the desktop), runs kitty in it with the user's kitty config, and
# starts nvim inside kitty. A scenario script then drives nvim and asks for
# screenshots, which grim takes of the headless output.
#
# Checking windows and buffers from inside nvim is not enough for anything
# visual: a popup drawn as a strip along the bottom of the screen, or a file
# name left in a corner, passes every such check. Look at the pictures.
#
# Usage:
#   screenshot.sh [-o OUT_DIR] [-f FONT_SIZE] [-s WIDTHxHEIGHT] [-b BACKGROUND] SCENARIO.lua PROJECT_DIR [NVIM_ARGS...]
#
#   SCENARIO.lua  Lua run inside nvim; see tools/scenarios/ for examples. It
#                 gets pause(ms), press(keys) and shot(name) from shot.lua.
#   PROJECT_DIR   the folder nvim starts in.
#   NVIM_ARGS     passed to nvim, e.g. "." for the IDE layout.
#   -o            where the PNGs go; default a new temporary folder, printed
#                 at the end. Never point this inside the repository.
#   -f            kitty font size; default 16.
#   -s            output size; default 3840x2160, the TV the layout is for.
#   -b            what sits behind kitty: an image path or a colour such as
#                 "#ff0000"; default black. kitty is slightly see-through and
#                 nvim's background is transparent, so a wallpaper here shows
#                 the screen as it really looks.
#
# Needs sway, kitty and grim.
#
# The pictures show whatever is on screen, the panel's shell prompt
# (user@host, the working directory) included. They are written outside the
# repository on purpose; look at them before publishing any.
set -eu

out=""
font=16
size=3840x2160
background="#000000"
while getopts "o:f:s:b:" opt; do
    case $opt in
        o) out=$OPTARG ;;
        f) font=$OPTARG ;;
        s) size=$OPTARG ;;
        b) background=$OPTARG ;;
        *) sed -n '2,/^set -eu/p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
[ $# -ge 2 ] || { echo "usage: $0 [-o OUT_DIR] [-f FONT_SIZE] [-s WxH] SCENARIO.lua PROJECT_DIR [NVIM_ARGS...]" >&2; exit 2; }

scenario=$(realpath "$1")
project=$(realpath "$2")
shift 2
here=$(dirname "$(realpath "$0")")
runtime=${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}

for tool in sway kitty grim; do
    command -v "$tool" >/dev/null || { echo "$tool is not installed" >&2; exit 1; }
done

[ -n "$out" ] || out=$(mktemp -d -t nvim-screenshots.XXXXXX)
mkdir -p "$out"
out=$(realpath "$out")
rm -f "$out"/*.request "$out"/done "$out"/error.txt

work=$(mktemp -d -t nvim-screenshot-session.XXXXXX)
case $background in
    \#*) backdrop="$background solid_color" ;;
    *) backdrop="$(realpath "$background") fill" ;;
esac
cat >"$work/sway.conf" <<EOF
output HEADLESS-1 resolution $size position 0 0 bg $backdrop
default_border none
EOF

# The displays that exist before ours starts, to tell ours apart afterwards.
ls "$runtime" | grep -E '^wayland-[0-9]+$' | sort >"$work/before" || true

WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 \
    sway -c "$work/sway.conf" >"$work/sway.log" 2>&1 &
sway_pid=$!
cleanup() {
    kill "$sway_pid" 2>/dev/null || true
    wait "$sway_pid" 2>/dev/null || true
    rm -rf "$work"
}
trap cleanup EXIT

display=""
for _ in $(seq 100); do
    display=$(ls "$runtime" | grep -E '^wayland-[0-9]+$' | sort | comm -13 "$work/before" - | head -1 || true)
    [ -n "$display" ] && break
    kill -0 "$sway_pid" 2>/dev/null || { cat "$work/sway.log" >&2; exit 1; }
    sleep 0.1
done
[ -n "$display" ] || { echo "the headless sway session did not start" >&2; cat "$work/sway.log" >&2; exit 1; }

# kitty listens on a private socket so the scenario's key() can send real
# key presses through it, which tests what kitty passes on to nvim; press()
# injects keys inside nvim and cannot show that.
WAYLAND_DISPLAY=$display SHOT_DIR=$out SHOT_SCENARIO=$scenario \
    SHOT_KITTY="unix:$work/kitty.sock" \
    kitty -o font_size="$font" -o allow_remote_control=socket-only \
    --listen-on "unix:$work/kitty.sock" --directory "$project" \
    nvim "$@" +"luafile $here/shot.lua" >"$work/kitty.log" 2>&1 &

# Answer each screenshot request until the scenario says it is done, for at
# most five minutes.
for _ in $(seq 3000); do
    for request in "$out"/*.request; do
        [ -e "$request" ] || continue
        name=$(basename "$request" .request)
        sleep 0.3 # let kitty finish drawing
        WAYLAND_DISPLAY=$display grim "$out/$name.png"
        rm -f "$request"
    done
    [ -e "$out/done" ] && break
    sleep 0.1
done

if [ -e "$out/error.txt" ]; then
    echo "scenario failed:" >&2
    cat "$out/error.txt" >&2
    exit 1
fi
[ -e "$out/done" ] || { echo "timed out waiting for the scenario" >&2; exit 1; }
rm -f "$out/done"
ls "$out"/*.png 2>/dev/null || echo "the scenario took no screenshots"
echo "screenshots in $out"
