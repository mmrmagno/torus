#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/lib.sh"

F=$(mktemp -d)
trap 'rm -rf "$F"' EXIT
mkdir -p "$F/bin" "$F/Videos/Clips/hades" "$F/Videos/Clips/counter-strike-2"
export PATH=$F/bin:$PATH HOME=$F XDG_STATE_HOME=$F/state XDG_CACHE_HOME=$F/cache XDG_CONFIG_HOME=$F/config XDG_VIDEOS_DIR=$F/Videos
printf '#!/bin/sh\nprintf "730\\tCounter-Strike 2\\t0\\t0\\t\\n1145360\\tHades\\t0\\t0\\t\\n"\n' > "$F/bin/torus-games"
printf '#!/bin/sh\nfor a; do o=$a; done; touch "$o"\n' > "$F/bin/ffmpeg"
chmod +x "$F/bin/torus-games" "$F/bin/ffmpeg"
P=$REPO/home/.local/bin/torus-play
H=$F/Videos/Clips/hades/hades-2026-11-10-100000.mp4
A=$F/Videos/Clips/counter-strike-2/counter-strike-2-ace-2026-11-12-100000.mp4
M=$F/Videos/Clips/counter-strike-2/counter-strike-2-2026-11-11-100000.mp4
for f in "$H" "$A" "$M"; do head -c 1000 /dev/urandom > "$f"; done
touch -d '2026-11-10 10:00' "$H"; touch -d '2026-11-11 10:00' "$M"; touch -d '2026-11-12 10:00' "$A"

out=$("$P" library)
assert_eq "counter-strike-2-ace-2026-11-12-100000.mp4|ace|counter-strike-2|Counter-Strike 2|0
counter-strike-2-2026-11-11-100000.mp4||counter-strike-2|Counter-Strike 2|0
hades-2026-11-10-100000.mp4||hades|Hades|0" "$(awk -F'\t' '{ n = split($1, p, "/"); print p[n] "|" $5 "|" $6 "|" $7 "|" $8 }' <<< "$out")" "every game's clips, newest first, with game and auto badge"
[[ -z $(cut -f3 <<< "$out" | tr -d '\n') ]] || fail "library lists at once, without making thumbnails"
assert_eq 3 "$("$P" thumbs)" "thumbs makes the missing ones"
assert_eq 0 "$("$P" thumbs)" "and only once"
[[ -n $("$P" library | head -1 | cut -f3) ]] || fail "thumb listed once it exists"
touch -d '+1 hour' "$A"
assert_eq "" "$("$P" library | awk -F'\t' -v a="$A" '$1 == a { print $3 }')" "a thumbnail older than its clip is not shown"
before=$(ls "$F/cache/torus/clip-thumbs" | wc -l)
assert_eq 1 "$("$P" thumbs)" "and made again"
assert_eq "$before" "$(ls "$F/cache/torus/clip-thumbs" | wc -l)" "in place of the old one"
touch -d '2026-11-12 10:00' "$A"

assert_eq on "$("$P" fav "$H" on)" "star"
assert_eq "1" "$("$P" library | awk -F'\t' -v h="$H" '$1 == h { print $8 }')" "star survives a restart (stored, not in memory)"
jq -e --arg h "$H" 'index($h) != null' "$F/state/torus/clip-favorites.json" > /dev/null || fail "favorites are a list of paths"
assert_eq off "$("$P" fav "$H" toggle)" "toggle"
assert_eq on "$("$P" fav "$H" toggle)" "toggle back"
assert_eq "1" "$("$P" clips 1145360 | cut -f6)" "the dock's clip strip knows the star too"

N=$("$P" rename "$H" "boss fight")
assert_eq "$F/Videos/Clips/hades/boss fight.mp4" "$N" "rename keeps the folder and the extension"
[[ -f $N && ! -e $H ]] || fail "rename moved the file"
jq -e --arg n "$N" 'index($n) != null' "$F/state/torus/clip-favorites.json" > /dev/null || fail "a renamed favorite keeps its star"
assert_eq "$N" "$("$P" rename "$N" "boss fight.mp4")" "the same name is fine"
assert_fails "$P" rename "$N" "../escape"
assert_fails "$P" rename "$N" ""
assert_fails "$P" rename "$N" ".hidden"
assert_fails "$P" rename "$F/state/torus/clip-favorites.json" "x"
cp "$N" "$F/Videos/Clips/hades/taken.mp4"
assert_fails "$P" rename "$N" "taken"
[[ -f $N ]] || fail "a refused rename left the clip alone"

printf '#!/bin/sh\nprintf "11\\t原神\\t0\\t0\\t\\n12\\t東方\\t0\\t0\\t\\n"\n' > "$F/bin/torus-games"
echo '{"name": "原神"}' > "$F/state/torus/play-session.json"
printf '#!/bin/sh\n' > "$F/bin/qs"; chmod +x "$F/bin/qs"
head -c 100 /dev/urandom > "$F/Videos/one.mp4"; head -c 100 /dev/urandom > "$F/Videos/two.mp4"
one=$("$P" saved "$F/Videos/one.mp4")
echo '{"name": "東方"}' > "$F/state/torus/play-session.json"
two=$("$P" saved "$F/Videos/two.mp4")
[[ $(dirname "$one") != "$(dirname "$two")" ]] || fail "two games without Latin letters share a folder: $one"
assert_eq "原神 東方" "$("$P" library | awk -F'\t' -v a="$one" -v b="$two" '$1 == a || $1 == b { print $7 }' | sort | paste -sd' ')" "and each clip knows its game"
out=$(node --test "$REPO/tests/components/favs.test.mjs" 2>&1) || { printf '%s\n' "$out" | grep -E "^not ok|expected|actual" >&2; fail "stars across a reload"; }
grep -q 'F.keep(lib.favs' "$REPO/home/.config/quickshell/torus/games/ClipLibrary.qml" || fail "the clip list does not keep a fresh star over a reload"
echo "library: ok"
