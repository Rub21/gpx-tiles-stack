#!/bin/sh
# Applies the expire files to the stored vector tiles, every EVERY seconds.
#
# gpxtiler writes one file per year of the lines that changed:
# /data/expire/vector/2019/expire-<time>.txt has the tiles to draw again in
# the tileset gps-2019, and only there. For each year folder this makes a
# copy of the config of /config with that year (like variant.sh) and gives
# the tiles to Tilekiln:
#   zoom EXPIRED_MIN to EXPIRED_MAX: drawn again
#   zooms above: deleted, "serve live" draws them on the next request
#   zooms below: left for tilekiln-daily, which only draws the tileset of
#     DAILY_YEAR. For the other years they are drawn again here, from zoom 0.
# A year that has no stored tileset is skipped, and its file is deleted.
set -u
while true; do
  for dir in /data/expire/vector/*/; do
    [ -d "$dir" ] || continue
    year=$(basename "$dir")
    case "$year" in *[!0-9]*) continue ;; esac
    cfg=/tmp/config-$year
    mkdir -p "$cfg"
    sed "s/^  id: gps-[0-9]*$/  id: gps-$year/" /config/config.yaml > "$cfg/config.yaml"
    sed "s/set year = [0-9]* /set year = $year /" /config/traces.sql.jinja2 > "$cfg/traces.sql.jinja2"
    store="--config $cfg/config.yaml --storage-host db --storage-dbname gpxtiler"
    lo=$EXPIRED_MIN
    [ "$year" = "$DAILY_YEAR" ] || lo=0
    for f in "$dir"expire-*.txt; do
      [ -e "$f" ] || continue
      awk -F/ -v lo="$lo" -v hi="$EXPIRED_MAX" '$1 >= lo && $1 <= hi' "$f" \
        | tilekiln generate tiles $store $SRC --num-threads "$THREADS" --no-progress \
        || echo "gps-$year: $(basename "$f") not applied (no stored tileset for this year?)"
      awk -F/ -v hi="$EXPIRED_MAX" '$1 > hi' "$f" | tilekiln storage tiledelete $store || true
      rm -f "$f"
    done
  done
  sleep "$EVERY"
done
