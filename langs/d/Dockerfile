# LDC (LLVM-based D compiler), pinned by the Debian release.
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ldc gcc libc6-dev \
    && rm -rf /var/lib/apt/lists/*
# Formatter: dfmt (aoc fmt), built from source with dub; not packaged for trixie.
ARG DFMT_VERSION=0.15.2
RUN apt-get update && apt-get install -y --no-install-recommends dub ca-certificates \
    && dub fetch -q dfmt@$DFMT_VERSION --cache=system \
    && dub build -q dfmt@$DFMT_VERSION --cache=system -b release --compiler=ldc2 \
    && cp "$(find /var/lib/dub -type f -name dfmt -perm -u+x | head -1)" /usr/local/bin/dfmt \
    && apt-get purge -y dub && apt-get autoremove -y && rm -rf /var/lib/apt/lists/* /var/lib/dub /root/.dub
WORKDIR /aoc
