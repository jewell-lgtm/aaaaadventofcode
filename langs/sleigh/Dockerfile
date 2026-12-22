# Sleigh is built from source: github.com/jewell-lgtm/sleigh, pinned to a commit. Bump SLEIGH_REV to upgrade.
FROM rust:1.99-slim-bookworm AS build
ARG SLEIGH_REV=83f79a78c7c93b88cd0f06f13477ea65597bc652
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/*
RUN CARGO_NET_GIT_FETCH_WITH_CLI=true cargo install --locked --root /out --git https://github.com/jewell-lgtm/sleigh --rev "$SLEIGH_REV"

FROM debian:bookworm-slim
COPY --from=build /out/bin/sleigh /usr/local/bin/sleigh
WORKDIR /aoc
