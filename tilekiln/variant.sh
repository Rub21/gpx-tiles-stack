#!/bin/sh
# Serves the vector tiles with another dir_steps, to compare the options.
# It copies the config of /config with the id VARIANT_ID and the value
# DIR_STEPS, so the tiles have their own URL (/VARIANT_ID/) and storage.
set -eu
mkdir -p /tmp/config
sed "s/^  id: gps$/  id: $VARIANT_ID/" /config/config.yaml > /tmp/config/config.yaml
sed "s/set dir_steps = [0-9]* /set dir_steps = $DIR_STEPS /" /config/traces.sql.jinja2 > /tmp/config/traces.sql.jinja2
STORE="--config /tmp/config/config.yaml --storage-host db --storage-dbname gpxtiler"
# Fails when the storage is already there: that is fine.
tilekiln storage init $STORE || true
exec tilekiln serve live $STORE $SRC --bind-host 0.0.0.0 --bind-port 8000 --num-threads "$THREADS" --base-url "$BASE_URL"
