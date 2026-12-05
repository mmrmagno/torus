#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/lib.sh"

F=$(mktemp -d)
trap 'kill $(jobs -p) 2> /dev/null; rm -rf "$F"' EXIT
P=$REPO/home/.local/bin/torus-pad

L=$F/leds
mkdir -p "$L/input9:rgb:indicator" "$L/input8:rgb:indicator" "$L/input3::capslock"
for d in "$L"/input9:rgb:indicator "$L"/input8:rgb:indicator; do
  echo "red green blue" > "$d/multi_index"
  echo "0 0 0" > "$d/multi_intensity"
  echo 0 > "$d/brightness"
done
echo 0 > "$L/input3::capslock/brightness"
chmod 444 "$L/input8:rgb:indicator/multi_intensity"
[[ $(TORUS_LEDS=$L "$P" light '#b4befe') == 1 ]] || fail "light writes only the indicators it may write"
[[ $(cat "$L/input9:rgb:indicator/multi_intensity") == "185 70 255" ]] || fail "lavender matches the window border on the LED in multi_index order [$(cat "$L/input9:rgb:indicator/multi_intensity")]"
echo "blue green red" > "$L/input9:rgb:indicator/multi_index"
TORUS_LEDS=$L "$P" light '#fab387' > /dev/null
[[ $(cat "$L/input9:rgb:indicator/multi_intensity") == "1 40 255" ]] || fail "peach is orange on the LED, channels in the driver's order [$(cat "$L/input9:rgb:indicator/multi_intensity")]"
for c in 7287fd babbf1 B7BDF8; do
  TORUS_LEDS=$L "$P" light "#$c" > /dev/null
  [[ $(cat "$L/input9:rgb:indicator/multi_intensity") == "255 70 185" ]] || fail "every flavor's lavender is the same on the LED [$c]"
done
TORUS_LEDS=$L "$P" light '#ffffff' > /dev/null
[[ $(cat "$L/input9:rgb:indicator/multi_intensity") == "255 255 255" ]] || fail "white stays white"
[[ $(cat "$L/input9:rgb:indicator/brightness") == 255 ]] || fail "light turns the bar on"
[[ $(cat "$L/input3::capslock/brightness") == 0 ]] || fail "light leaves other LEDs alone"
TORUS_LEDS=$L "$P" light 'red' > /dev/null 2>&1 && fail "light refuses a non hex color"
[[ $(TORUS_LEDS=$F/none "$P" light 'b4befe') == 0 ]] || fail "light with no pad does nothing"

B=$F/stub
mkdir -p "$B"
printf '#!/bin/sh\necho "$*" >> %s/bt.log\n' "$F" > "$B/bluetoothctl"
chmod +x "$B/bluetoothctl"
PATH=$B:$PATH "$P" off 14:3a:9a:c0:a2:d8
[[ $(cat "$F/bt.log") == "disconnect 14:3A:9A:C0:A2:D8" ]] || fail "off disconnects the pad by its MAC"
PATH=$B:$PATH "$P" off 'aa:bb;reboot' 2> /dev/null && fail "off refuses a non MAC"
PATH=$B:$PATH "$P" off '' 2> /dev/null && fail "off refuses an empty MAC"
[[ $(wc -l < "$F/bt.log") == 1 ]] || fail "a refused off never calls bluetoothctl"

I=$F/input
D=$F/dev
mkdir -p "$I/event7/device/capabilities" "$I/event7/device/id" "$I/event3/device/capabilities" "$D"
echo "1003000000000000 0 0 0 0" > "$I/event7/device/capabilities/key"
echo "14:3A:9A:C0:A2:D8" > "$I/event7/device/uniq"
echo 0005 > "$I/event7/device/id/bustype"
echo "40000000" > "$I/event3/device/capabilities/key"
mkfifo "$D/event7" "$D/event3"
python3 - "$D/event7" > /dev/null 2>&1 <<'PY' &
import os, struct, sys, time
fd = os.open(sys.argv[1], os.O_RDWR)
def ev(t, c, v): os.write(fd, struct.pack("llHHi", 0, 0, t, c, v) + struct.pack("llHHi", 0, 0, 0, 0, 0))
time.sleep(0.6)
ev(1, 0x13C, 1); ev(1, 0x13C, 0)
ev(1, 0x130, 1); ev(1, 0x130, 0)
ev(1, 0x131, 1); ev(1, 0x131, 0)
ev(3, 0x11, -1); time.sleep(0.05); ev(3, 0x11, 0)
time.sleep(0.1)
ev(3, 0, 255); time.sleep(0.75); ev(3, 0, 128)
time.sleep(0.3)
ev(3, 0, 160)
time.sleep(4)
PY
TORUS_INPUT=$I TORUS_DEV=$D timeout 4.6 "$P" watch > "$F/out" &
sleep 2.3
rm -rf "$I/event7"
wait %2 || true
out=$(cat "$F/out")
[[ $(sed -n 1p "$F/out") == "pad 14:3a:9a:c0:a2:d8 bt" ]] || fail "watch finds the pad by its buttons, MAC lower case [$out]"
grep -qx "ps 14:3a:9a:c0:a2:d8" <<<"$out" || fail "PS prints ps"
grep -qx "a 14:3a:9a:c0:a2:d8" <<<"$out" || fail "Cross prints a"
grep -qx "b 14:3a:9a:c0:a2:d8" <<<"$out" || fail "Circle prints b"
grep -qx "up 14:3a:9a:c0:a2:d8" <<<"$out" || fail "D-pad up prints up"
r=$(grep -cx "right 14:3a:9a:c0:a2:d8" <<<"$out" || true)
((r >= 3 && r <= 6)) || fail "a held stick moves once, then repeats [$r]"
[[ $(grep -c "^active" <<<"$out") == 1 ]] || fail "activity is reported at most once a minute"
grep -qx "gone 14:3a:9a:c0:a2:d8" <<<"$out" || fail "an unplugged pad is reported gone [$out]"
[[ $(grep -c "^pad" <<<"$out") == 1 ]] || fail "a keyboard is not a pad, and a pad is announced once"
"$P" bogus 2> /dev/null && fail "unknown commands are refused"
echo "pad: ok"
