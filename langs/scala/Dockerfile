FROM eclipse-temurin:25.0.5.1_2-jdk-noble
ARG SCALA_CLI=1.18.0
ARG SCALAFMT=3.11.5
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates unzip && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL "https://github.com/VirtusLab/scala-cli/releases/download/v$SCALA_CLI/scala-cli-$(uname -m)-pc-linux.gz" | gzip -d > /usr/local/bin/scala-cli \
 && chmod +x /usr/local/bin/scala-cli \
 && a=$(case "$(uname -m)" in aarch64) echo aarch64;; *) echo x86_64;; esac) \
 && curl -fsSL -o /tmp/f.zip "https://github.com/scalameta/scalafmt/releases/download/v$SCALAFMT/scalafmt-$a-pc-linux.zip" \
 && unzip -q /tmp/f.zip -d /usr/local/bin && rm /tmp/f.zip && chmod +x /usr/local/bin/scalafmt
# Formatter: scalafmt native image (aoc fmt); config version must match the binary.
RUN printf 'version = "%s"\nrunner.dialect = scala3\n' "$SCALAFMT" > /etc/aoc-scalafmt.conf
# Pre-fetch the compiler, ujson and Bloop by compiling the template once.
COPY template /tmp/warm
RUN cd /tmp/warm && scala-cli --power config suppress-warning.outdated-dependencies-files true \
 && scala-cli compile . && scala-cli --power bloop exit && rm -rf /tmp/warm
WORKDIR /aoc
