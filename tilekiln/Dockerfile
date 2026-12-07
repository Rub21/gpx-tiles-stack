# Tilekiln, the vector tile server ops uses on vector.openstreetmap.org.
# The config comes from gpx-vector-tiles, mounted on /config.
FROM python:3.15-slim
RUN pip install --no-cache-dir "tilekiln==0.8.4" "psycopg[binary]"
COPY variant.sh /usr/local/bin/variant.sh
ENTRYPOINT ["tilekiln"]
