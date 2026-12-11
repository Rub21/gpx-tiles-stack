# Tilekiln, the vector tile server ops uses on vector.openstreetmap.org.
# The config comes from gpx-vector-tiles, mounted on /config.
# Python 3.13: from 3.14 the worker processes of "tilekiln generate" start
# another way (forkserver) and Tilekiln 0.8.4 fails there.
FROM python:3.13-slim
RUN pip install --no-cache-dir "tilekiln==0.8.4" "psycopg[binary]"
COPY variant.sh expired.sh /usr/local/bin/
ENTRYPOINT ["tilekiln"]
