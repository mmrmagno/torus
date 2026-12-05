#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/lib.sh"
command -v magick > /dev/null && command -v cliphist > /dev/null || { echo "clipstore: skipped (no magick or cliphist)"; exit 0; }

F=$(mktemp -d)
trap 'rm -rf "$F"' EXIT
export XDG_CACHE_HOME=$F/cache XDG_CONFIG_HOME=$F/config XDG_RUNTIME_DIR=$F/run HOME=$F
mkdir -p "$F/cache" "$F/config" "$F/run"
S=$REPO/home/.local/bin/torus-clipstore
last() { cliphist list | sed -n 1p | cliphist decode; }
B=$F/stub
mkdir -p "$B"
cat > "$B/wl-paste" <<STUB
#!/bin/sh
case "\$*" in
  *--list-types*) [ -s "$F/html" ] && echo text/html; echo image/png ;;
  *text/html*) cat "$F/html" ;;
esac
STUB
cat > "$B/getent" <<STUB
#!/bin/sh
echo "\$(cat "$F/ip") STREAM \$2"
STUB
cat > "$B/curl" <<STUB
#!/bin/sh
echo "\$*" >> "$F/curl.log"
while [ \$# -gt 1 ]; do [ "\$1" = -o ] && cp "$F/served.gif" "\$2"; shift; done
STUB
chmod +x "$B"/*
export PATH=$B:$PATH
: > "$F/html"
echo 93.184.215.14 > "$F/ip"

magick -size 64x64 plasma:red-blue "png:$F/small.png"
"$S" < "$F/small.png"
cmp -s "$F/small.png" <(last) || fail "a small picture is stored untouched"

magick -size 2200x1400 xc: +noise Random "png:$F/big.png"
(($(stat -c %s "$F/big.png") > 5000000)) || fail "fixture: the big picture is too small"
cliphist store < "$F/big.png"
assert_eq 1 "$(cliphist list | wc -l)" "cliphist alone drops it, else this helper is not needed"
"$S" < "$F/big.png"
assert_eq 2 "$(cliphist list | wc -l)" "a picture over 5 MB reaches the history"
last > "$F/got"
assert_eq "image/jpeg 2200x1400" "$(file -b --mime-type "$F/got") $(magick identify -format '%wx%h' "$F/got")" "as a JPEG of the same size"

CLIPBOARD_STATE=sensitive "$S" < "$F/small.png" || true
magick -size 2201x1400 xc: +noise Random "png:$F/secret.png"
CLIPBOARD_STATE=sensitive "$S" < "$F/secret.png" || true
assert_eq 2 "$(cliphist list | wc -l)" "a sensitive picture never reaches the history"

{ printf '<svg xmlns="http://www.w3.org/2000/svg">'; head -c 6000000 /dev/zero | tr '\0' ' '; printf '</svg>'; } > "$F/big.svg"
mkdir -p "$F/bin"; printf '#!/bin/sh\necho ran >> "%s/magick"\nexit 1\n' "$F" > "$F/bin/magick"; chmod +x "$F/bin/magick"
PATH=$F/bin:$PATH "$S" < "$F/big.svg" || true
assert_absent "$F/magick"
PATH=$F/bin:$PATH "$S" < "$F/big.png" || true
assert_eq 2 "$(cliphist list | wc -l)" "a failed conversion stores nothing broken"
assert_eq "" "$(ls -A "$F/run")" "nothing left behind"
grep -q '"wl-paste --type image --watch torus-clipstore"' "$REPO/home/.config/hypr/torus/autostart.lua" || fail "the picture watcher uses it"

magick -size 64x64 plasma:red-blue "png:$F/frame.png"
magick -delay 10 -size 64x64 xc:red xc:blue xc:green -loop 0 "gif:$F/served.gif"
printf '<meta charset="utf-8"><img src="https://media.example.com/a/cat.gif?x=1&amp;y=2" alt="cat">' > "$F/html"
n=$(cliphist list | wc -l)
"$S" < "$F/frame.png"
last > "$F/got"
cmp -s "$F/served.gif" "$F/got" || fail "a browser GIF copy stores the animation, not the still frame"
grep -q -- "--resolve media.example.com:443:93.184.215.14" "$F/curl.log" || fail "the address is pinned to the checked IP"
grep -q -- "--proto =https" "$F/curl.log" && grep -q -- "--max-redirs 0" "$F/curl.log" || fail "https only, no redirects"
grep -q -- "cat.gif?x=1&y=2" "$F/curl.log" || fail "the HTML entity in the link is decoded"

still() {
  rm -f "$F/curl.log"
  "$S" < "$F/frame.png"
  cmp -s "$F/frame.png" <(last) || fail "$1: the still frame is stored"
}
echo 192.168.1.10 > "$F/ip"; still "a link to a private address"; assert_absent "$F/curl.log"
echo 127.0.0.1 > "$F/ip"; still "a link to this machine"; assert_absent "$F/curl.log"
echo 93.184.215.14 > "$F/ip"
printf '<img src="http://media.example.com/cat.gif">' > "$F/html"; still "plain http"; assert_absent "$F/curl.log"
printf '<img src="https://media.example.com/cat.png">' > "$F/html"; still "not a GIF link"; assert_absent "$F/curl.log"
printf '<img src="https://a.example.com/1.gif"><img src="https://a.example.com/2.gif">' > "$F/html"; still "two pictures"; assert_absent "$F/curl.log"
printf '<img src="https://media.example.com/cat.gif">' > "$F/html"
magick -size 64x64 xc:red "gif:$F/served.gif"; still "a GIF with one frame"
magick -delay 10 -size 200x50 xc:red xc:blue -loop 0 "gif:$F/served.gif"; still "a GIF of another shape"
printf 'GIF89a<html>' > "$F/served.gif"; still "junk that starts like a GIF"
magick -delay 10 -size 64x64 xc:red xc:blue -loop 0 "gif:$F/served.gif"
rm -f "$F/curl.log"
n=$(cliphist list | wc -l)
CLIPBOARD_STATE=sensitive "$S" < "$F/frame.png" || true
assert_absent "$F/curl.log"
assert_eq "$n" "$(cliphist list | wc -l)" "a private window copy is never fetched or stored"
: > "$F/html"; still "no HTML at all"
assert_eq "" "$(ls -A "$F/run")" "nothing left behind after a fetch"
echo "clipstore: ok"
