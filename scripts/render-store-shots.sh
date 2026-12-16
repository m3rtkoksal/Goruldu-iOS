#!/usr/bin/env bash
# Renders Marketing/app-store/shots.html into every iPhone App Store size with headless Chrome.
# Output: Marketing/app-store/iphone/<size>/NN-name.png and the 6.9" set again in Marketing/app-store/tr/.
# English (Groupwrap) set: iphone-en/<size>/ and en/, rendered only when screens/en/ holds all six
# English simulator captures (kapak, cenesi-dusuk, goruldu-krali, odul-toreni, gece-kusu, sozluk).
# LANGS="en" renders only the English set.
set -euo pipefail

cd "$(dirname "$0")/../Marketing/app-store"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
NAMES=(sohbetinin-karnesi cenesi-dusuk goruldu-krali odul-toreni gece-kusu sozluk)
SIZES=(
  6.9-1320x2868 6.9-1290x2796 6.9-1260x2736 6.5-1284x2778 6.5-1242x2688
  6.3-1206x2622 6.3-1179x2556 6.1-1170x2532 6.1-1125x2436 6.1-1080x2340
  5.5-1242x2208 4.7-750x1334
)

SCREENS=(kapak cenesi-dusuk goruldu-krali odul-toreni gece-kusu sozluk)
LANGS=(${LANGS:-tr en})

render() { # lang size index
  local lang=$1 size=$2 n=$3 dims w h out dir
  dims=${size#*-}; w=${dims%x*}; h=${dims#*x}
  dir=$([ "$lang" = tr ] && echo iphone || echo "iphone-$lang")
  out="$dir/$size/$(printf %02d "$n")-${NAMES[$((n - 1))]}.png"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --allow-file-access-from-files --virtual-time-budget=3000 --window-size="$w,$h" \
    --screenshot="$out" "file://$PWD/shots.html?n=$n&w=$w&h=$h&lang=$lang" >/dev/null 2>&1
}

for lang in "${LANGS[@]}"; do
  if [ "$lang" != tr ]; then
    missing=0
    for s in "${SCREENS[@]}"; do [ -f "screens/$lang/$s.png" ] || missing=1; done
    if [ $missing = 1 ]; then echo "Skipping $lang: screens/$lang/ needs ${SCREENS[*]} (.png)."; continue; fi
  fi
  dir=$([ "$lang" = tr ] && echo iphone || echo "iphone-$lang")
  for size in "${SIZES[@]}"; do
    mkdir -p "$dir/$size"
    rm -f "$dir/$size"/*.png
    for n in 1 2 3 4 5 6; do render "$lang" "$size" "$n" & done
    wait
  done
  mkdir -p "$lang"
  rm -f "$lang"/*.png
  cp "$dir"/6.9-1320x2868/*.png "$lang"/
  echo "Rendered $lang: ${#SIZES[@]} sizes × ${#NAMES[@]} shots."
done
