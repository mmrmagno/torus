#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/lib.sh"

F=$REPO/home/.config/quickshell/torus/island/DynamicIsland.qml
win=$(grep -m1 -oP '^    implicitWidth: \K[0-9]+' "$F")
widest=$(sed -n '/readonly property int pillWidth: {/,/^    }/p' "$F" | grep -oP 'return \K[0-9]+' | sort -n | tail -n 1)
cap=$(grep -oP 'readonly property int maxPill: \K[0-9]+' "$F" || true)
[[ -n $cap ]] || fail "the island has no widest pill (maxPill)"
((cap > widest)) && widest=$cap
for m in osd progress timer sharing; do
  grep -qE "case \"$m\": return Math.min\(maxPill, " "$F" || fail "the $m pill can grow past maxPill"
  r=${m}Row
  grep -qE "^ +id: $r\$" "$F" || fail "no $r"
  body=$(sed -n "/^            id: $r\$/,/^        }\$/p" "$F")
  grep -q "width: Math.min(implicitWidth, root.maxPill - " <<< "$body" || fail "$r can be wider than its pill"
  grep -q "elide: Text.Elide" <<< "$body" || fail "$r has no text that gives way"
  grep -q "Layout.fillWidth: true" <<< "$body" || fail "$r has no text that can shrink"
done
[[ -n $win && -n $widest ]] || fail "could not read the widths"
((widest + 20 <= win)) || fail "the island window ($win px) is narrower than its widest pill ($widest px) plus room for the bounce"
echo "island width: ok"
