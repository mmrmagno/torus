#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/lib.sh"

F=$(mktemp -d)
P=""
trap '[[ -n $P ]] && kill "$P" 2> /dev/null; rm -rf "$F"' EXIT
mkdir -p "$F/bin" "$F/dl"
printf '#!/bin/sh\necho "notify $*" >> "%s/log"\necho open\n' "$F" > "$F/bin/notify-send"
printf '#!/bin/sh\necho "launch $*" >> "%s/log"\n' "$F" > "$F/bin/torus-launch"
chmod +x "$F/bin/"*
export PATH=$F/bin:$PATH TORUS_DOWNLOADS=$F/dl
"$REPO/home/.local/bin/torus-downloads" follow > "$F/ev" &
P=$!
sleep 0.5
wait_for() { for _ in $(seq 50); do grep -q "$1" "$2" 2> /dev/null && return 0; sleep 0.1; done; return 1; }

: > "$F/dl/song.flac"
head -c 100000 /dev/urandom > "$F/dl/song.flac.part"
sleep 1.1
head -c 300000 /dev/urandom >> "$F/dl/song.flac.part"
wait_for '"speed": "[0-9]' "$F/ev" || fail "progress with size and speed: $(cat "$F/ev")"
mv "$F/dl/song.flac.part" "$F/dl/song.flac"
wait_for '"state": "done"' "$F/ev" || fail "firefox rename finishes: $(cat "$F/ev")"
jq -e 'select(.state == "running") | .pct == -1 and .name == "song.flac"' "$F/ev" > /dev/null || fail "running job named after the final file"
wait_for "launch xdg-open $F/dl/song.flac" "$F/log" || fail "Open from the notification opens the file: $(cat "$F/log")"
grep -q 'notify -a Downloads -i folder-download -A open=Open -A folder=Show in folder Downloaded song.flac' "$F/log" || fail "notification with Open and Show in folder"

head -c 5000 /dev/urandom > "$F/dl/Unconfirmed 4711.crdownload"
sleep 0.3
mv "$F/dl/Unconfirmed 4711.crdownload" "$F/dl/setup.iso.crdownload"
head -c 5000 /dev/urandom >> "$F/dl/setup.iso.crdownload"
sleep 0.3
mv "$F/dl/setup.iso.crdownload" "$F/dl/setup.iso"
wait_for '"name": "setup.iso", "path"' "$F/ev" || fail "chromium rename chain finishes: $(cat "$F/ev")"

: > "$F/dl/big.zip"
head -c 5000 /dev/urandom > "$F/dl/big.zip.part"
sleep 0.3
rm "$F/dl/big.zip.part" "$F/dl/big.zip"
wait_for '"state": "stopped", "id": "big.zip.part"' "$F/ev" || fail "a canceled download just stops: $(cat "$F/ev")"
[[ $(grep -c 'notify ' "$F/log") == 2 ]] || fail "no notification for a canceled one: $(cat "$F/log")"

: > "$F/dl/W7VYcwWc.txt.part"
wait_for '"id": "W7VYcwWc.txt.part", "name": "W7VYcwWc.txt"' "$F/ev" || fail "a fresh empty part shows: $(cat "$F/ev")"
: > "$F/dl/licenses.txt"
mv "$F/dl/W7VYcwWc.txt.part" "$F/dl/licenses.txt.part"
head -c 5000 /dev/urandom >> "$F/dl/licenses.txt.part"
wait_for '"name": "licenses.txt", "size"' "$F/ev" || fail "the real name shows after the rename: $(cat "$F/ev")"
mv "$F/dl/licenses.txt.part" "$F/dl/licenses.txt"
wait_for '"name": "licenses.txt", "path"' "$F/ev" || fail "zen rename chain finishes: $(cat "$F/ev")"

mkdir -p "$F/elsewhere"
head -c 5000 /dev/urandom > "$F/dl/moved.zip.part"
wait_for '"name": "moved.zip"' "$F/ev" || fail "a part that gets moved shows first"
mv "$F/dl/moved.zip.part" "$F/elsewhere/moved.zip"
for _ in $(seq 90); do grep -q '"state": "stopped", "id": "moved.zip.part"' "$F/ev" && break; sleep 0.1; done
grep -q '"state": "stopped", "id": "moved.zip.part"' "$F/ev" || fail "a part moved to another folder ends: $(cat "$F/ev")"

head -c 5000 /dev/urandom > "$F/dl/first.iso.part"
head -c 5000 /dev/urandom > "$F/dl/tmpname.iso.part"
wait_for '"id": "tmpname.iso.part"' "$F/ev" && wait_for '"id": "first.iso.part"' "$F/ev" || fail "two parts show"
mv "$F/dl/tmpname.iso.part" "$F/dl/first.iso.part"
wait_for '"state": "stopped", "id": "first.iso.part"' "$F/ev" || fail "a part that is overwritten ends: $(cat "$F/ev")"
mv "$F/dl/first.iso.part" "$F/dl/first.iso"
wait_for '"name": "first.iso", "path"' "$F/ev" || fail "the one that overwrote it finishes"

head -c 5000 /dev/urandom > "$F/dl/slow.bin.part"
sleep 5
head -c 5000 /dev/urandom >> "$F/dl/slow.bin.part"
sleep 0.5
grep -q '"state": "stopped", "id": "slow.bin.part"' "$F/ev" && fail "a quiet download is not dropped"
rm "$F/dl/slow.bin.part"
wait_for '"state": "stopped", "id": "slow.bin.part"' "$F/ev" || fail "and stops when it is deleted"
open_ids=$(jq -rs 'reduce .[] as $e ({}; .[$e.id] = $e.state) | to_entries[] | select(.value == "running") | .key' "$F/ev")
assert_eq "" "$open_ids" "every download that showed on the island also leaves it"
echo "downloads: ok"
