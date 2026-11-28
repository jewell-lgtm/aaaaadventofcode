FROM haskell:9.12.4-slim-bookworm
# Formatter: fourmolu (aoc fmt), prebuilt binary, with an Ormolu-equivalent config baked in.
ARG TARGETARCH
ARG FOURMOLU=0.21.0.0
RUN apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/* \
 && arch=$([ "$TARGETARCH" = arm64 ] && echo arm64 || echo x86_64) \
 && curl -fsSL -o /tmp/f.zip "https://github.com/fourmolu/fourmolu/releases/download/v${FOURMOLU}/fourmolu-${FOURMOLU}-linux-${arch}.zip" \
 && unzip -q /tmp/f.zip -d /tmp/f && install -m755 $(find /tmp/f -type f -name 'fourmolu*' | head -1) /usr/local/bin/fourmolu \
 && rm -rf /tmp/f /tmp/f.zip
COPY fourmolu.yaml /etc/aoc-fourmolu.yaml
WORKDIR /aoc
