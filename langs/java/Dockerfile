FROM eclipse-temurin:25.0.5.1_2-jdk-noble
# Formatter: google-java-format native image (aoc fmt), no JVM startup.
ARG GJF=2.0.0
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates && rm -rf /var/lib/apt/lists/* \
 && a=$(case "$(uname -m)" in aarch64) echo linux-arm64;; *) echo linux-x86-64;; esac) \
 && curl -fsSL -o /usr/local/bin/google-java-format "https://github.com/google/google-java-format/releases/download/v$GJF/google-java-format_$a" \
 && chmod +x /usr/local/bin/google-java-format
WORKDIR /aoc
