FROM gcc:15.3
# Formatter: clang-format 19 from Debian trixie (aoc fmt), with a baked-in style.
RUN apt-get update && apt-get install -y --no-install-recommends clang-format-19 \
 && rm -rf /var/lib/apt/lists/*
COPY clang-format.yml /etc/aoc-clang-format
WORKDIR /aoc
