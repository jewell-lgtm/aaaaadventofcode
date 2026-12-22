# Sleigh is built from source: github.com/jewell-lgtm/sleigh, pinned to a commit. Bump SLEIGH_REV to upgrade.
FROM rust:1.99-slim-bookworm AS build
ARG SLEIGH_REV=8ce427946146c871c7fc67ec8037d13c4f80c19c
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/*
RUN CARGO_NET_GIT_FETCH_WITH_CLI=true cargo install --locked --root /out --git https://github.com/jewell-lgtm/sleigh --rev "$SLEIGH_REV"

FROM debian:bookworm-slim
COPY --from=build /out/bin/sleigh /usr/local/bin/sleigh
WORKDIR /aoc
