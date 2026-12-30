#!/bin/bash
# Puts a Windows 11 title bar on window captures.
#
#   frame.sh <title> <icon.png> <out dir> <light|dark> shot.png ... [<light|dark> more.png ...]
#
# Each shot is a capture of the window's content at 2x. The framed copy goes to
# <out dir> under the same name, 64px taller. The shot itself is rewritten with
# any see-through corners filled. Needs Google Chrome. macOS only.
set -eu
[ $# -ge 5 ] || { sed -n '2,9p' "$0"; exit 2; }
TITLE=$1; ICON=$2; OUT=$3; shift 3
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -x "$CHROME" ] || { echo "Google Chrome is needed"; exit 1; }
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
cp "$ICON" "$WORK/icon.png"
TITLE=${TITLE//&/&amp;}; TITLE=${TITLE//</&lt;}

render() { # <height> <out.png>
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
    --user-data-dir="$WORK/chrome" --window-size="$W","$1" --screenshot="$2" "file://$WORK/frame.html" >/dev/null 2>&1
}
page() { # <bar html>
  cat > "$WORK/frame.html" <<HTML
<!doctype html><meta charset="utf-8"><style>
*{margin:0;padding:0}
body{width:${W}px;overflow:hidden;background:$bg;font:12px "Segoe UI",-apple-system,sans-serif;color:$fg}
.bar{height:32px;display:flex;align-items:center}
.bar img{width:16px;height:16px;margin:0 10px 0 12px}
.b{width:46px;height:32px}
.b:first-of-type{margin-left:auto}
.b svg{display:block;margin:11px 18px;stroke:$fg;fill:none;stroke-width:1}
.shot{display:block;width:${W}px;height:${H}px}
</style>$1<img class="shot" src="in.png">
HTML
}
BAR="<div class=bar><img src=icon.png>$TITLE
<span class=b><svg width=10 height=10><path d='M0 5.5h10'/></svg></span>
<span class=b><svg width=10 height=10><rect x=.5 y=.5 width=9 height=9 rx=1.5 /></svg></span>
<span class=b><svg width=10 height=10><path d='M0 0l10 10M10 0L0 10'/></svg></span></div>"

bg=""
for a in "$@"; do
  case $a in
    light) bg='#f3f3f3'; fg='#1b1b1b'; continue ;;
    dark) bg='#202020'; fg='#ffffff'; continue ;;
  esac
  [ -n "$bg" ] || { echo "Say light or dark before the first shot"; exit 2; }
  W=$(( $(sips -g pixelWidth "$a" | awk '/pixelWidth/{print $2}') / 2 ))
  H=$(( $(sips -g pixelHeight "$a" | awk '/pixelHeight/{print $2}') / 2 ))
  src="$(cd "$(dirname "$a")" && pwd)/$(basename "$a")"
  cp "$src" "$WORK/in.png"
  page "$BAR"; render $((H + 32)) "$OUT/$(basename "$a")"
  page ""; render "$H" "$src"
  echo "$OUT/$(basename "$a")"
done
