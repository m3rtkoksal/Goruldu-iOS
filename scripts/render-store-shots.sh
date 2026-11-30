#!/usr/bin/env bash
# Renders Marketing/app-store/shots.html into every iPhone App Store size with headless Chrome.
# Output: Marketing/app-store/iphone/<size>/NN-name.png and the 6.9" set again in Marketing/app-store/tr/.
set -euo pipefail

cd "$(dirname "$0")/../Marketing/app-store"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
NAMES=(sohbetinin-karnesi cenesi-dusuk goruldu-krali odul-toreni gece-kusu sozluk)
SIZES=(
  6.9-1320x2868 6.9-1290x2796 6.9-1260x2736 6.5-1284x2778 6.5-1242x2688
  6.3-1206x2622 6.3-1179x2556 6.1-1170x2532 6.1-1125x2436 6.1-1080x2340
  5.5-1242x2208 4.7-750x1334
)

render() { # size index
  local size=$1 n=$2 dims w h out
  dims=${size#*-}; w=${dims%x*}; h=${dims#*x}
  out="iphone/$size/$(printf %02d "$n")-${NAMES[$((n - 1))]}.png"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --allow-file-access-from-files --virtual-time-budget=3000 --window-size="$w,$h" \
    --screenshot="$out" "file://$PWD/shots.html?n=$n&w=$w&h=$h" >/dev/null 2>&1
}

for size in "${SIZES[@]}"; do
  mkdir -p "iphone/$size"
  rm -f "iphone/$size"/*.png
  for n in 1 2 3 4 5 6; do render "$size" "$n" & done
  wait
done

rm -f tr/*.png
cp iphone/6.9-1320x2868/*.png tr/
echo "Rendered ${#SIZES[@]} sizes × ${#NAMES[@]} shots."
