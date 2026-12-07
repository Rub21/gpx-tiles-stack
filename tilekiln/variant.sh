#!/bin/sh
# Serves the vector tiles as another tileset, from a copy of the config of
# /config with the id VARIANT_ID, so the tiles have their own URL
# (/VARIANT_ID/) and storage. The copy can change:
#   DIR_STEPS: the number of directions, to compare the options
#   FIRST_YEAR, LAST_YEAR: a fixed block of years, for the older traces
set -eu
mkdir -p /tmp/config
sed "s/^  id: gps$/  id: $VARIANT_ID/" /config/config.yaml > /tmp/config/config.yaml
cp /config/traces.sql.jinja2 /tmp/config/traces.sql.jinja2
if [ -n "${DIR_STEPS:-}" ]; then
  sed -i "s/set dir_steps = [0-9]* /set dir_steps = $DIR_STEPS /" /tmp/config/traces.sql.jinja2
fi
if [ -n "${FIRST_YEAR:-}" ]; then
  sed -i -e "s/set first_year = [0-9]* /set first_year = $FIRST_YEAR /" -e "s/set last_year = [0-9]* /set last_year = $LAST_YEAR /" /tmp/config/traces.sql.jinja2
fi
STORE="--config /tmp/config/config.yaml --storage-host db --storage-dbname gpxtiler"
# Fails when the storage is already there: that is fine.
tilekiln storage init $STORE || true
exec tilekiln serve live $STORE $SRC --bind-host 0.0.0.0 --bind-port 8000 --num-threads "$THREADS" --base-url "$BASE_URL"
