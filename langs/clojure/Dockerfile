FROM eclipse-temurin:25.0.5.1_2-jdk-noble
ARG CLOJURE_CLI=1.12.7.1681
ARG CLJFMT=0.16.6
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL https://download.clojure.org/install/linux-install-$CLOJURE_CLI.sh | bash \
 && a=$(case "$(uname -m)" in aarch64) echo linux-aarch64;; *) echo linux-amd64-static;; esac) \
 && curl -fsSL "https://github.com/weavejester/cljfmt/releases/download/$CLJFMT/cljfmt-$CLJFMT-$a.tar.gz" | tar -xz -C /usr/local/bin
# Pre-fetch deps (clojure + data.json) into ~/.m2.
COPY template/deps.edn /tmp/warm/deps.edn
RUN cd /tmp/warm && clojure -P && rm -rf /tmp/warm
WORKDIR /aoc
