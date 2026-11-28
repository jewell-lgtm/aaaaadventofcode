# Official racket/racket images are amd64-only; Debian trixie ships Racket 8.x for both arches.
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends racket ca-certificates && rm -rf /var/lib/apt/lists/*
# Formatter: raco fmt (sorawee/fmt), pinned to a commit, compiled at build time.
RUN raco pkg install --batch --auto --no-docs -i "https://github.com/sorawee/fmt.git#4e1ed68e596e656960b44a8244bb33eb4e65ec64" \
 && echo '#lang racket/base' | raco fmt >/dev/null
WORKDIR /aoc
