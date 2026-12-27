FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl gnupg xz-utils python3 procps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Run the official Mainnet installer non-interactively.
# It fetches LATEST, verifies the release key, installs into /root/zecnero,
# and does NOT start mining.
RUN ZECNERO_NETWORK=mainnet \
    ZECNERO_MODE=pool \
    ZECNERO_POOL_LOGIN=nu15pgvjf5v24jxc69p7e7q5pju2qddsjweuypr0hgypm53t66mksp9vrm5q3wusckynw6dz6z9nq7phygxpdf4cp8dj9vuyyj57q9qucxz \
    ZECNERO_WORKER=render-01 \
    ZECNERO_ASSUME_SAVED=1 \
    ZECNERO_AUTOSTART=no \
    ZECNERO_NO_START=1 \
    ZECNERO_HUGEPAGES=no \
    ZECNERO_MINER_THREADS=1 \
    bash -c "curl -fsSL https://downloads.zecnero.org/mainnet/install-miner.sh -o /tmp/install.sh && bash /tmp/install.sh"

# Copy the installed binary to a generic name
RUN BIN="$(find /root/zecnero -name xmrig-zecnero -type f | head -n1)" && \
    test -n "$BIN" && \
    cp "$BIN" /usr/local/bin/node-worker && \
    chmod 0755 /usr/local/bin/node-worker

COPY server.py .
COPY entrypoint.sh .
RUN chmod 0755 /entrypoint.sh

EXPOSE 10000
ENTRYPOINT ["/entrypoint.sh"]
