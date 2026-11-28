FROM eclipse-temurin:25.0.5.1_2-jdk-noble
ARG KOTLIN=2.4.21
ARG KTFMT=0.65.1
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates unzip && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL -o /tmp/k.zip https://github.com/JetBrains/kotlin/releases/download/v$KOTLIN/kotlin-compiler-$KOTLIN.zip \
 && unzip -q /tmp/k.zip -d /opt && rm /tmp/k.zip \
 && curl -fsSL -o /opt/ktfmt.jar https://github.com/facebook/ktfmt/releases/download/v$KTFMT/ktfmt-$KTFMT-with-dependencies.jar
ENV PATH=/opt/kotlinc/bin:$PATH
# Train a JDK AOT cache on a template compile: kotlinc starts ~25% faster.
COPY template /tmp/warm
RUN cd /tmp/warm && JAVA_OPTS="-XX:AOTCacheOutput=/opt/kotlinc.aot" kotlinc -nowarn -d /tmp/warm-out *.kt && rm -rf /tmp/warm-out
# Formatter: ktfmt, kotlinlang style (aoc fmt). Same AOT trick on a template format.
RUN printf '#!/bin/sh\nexec java -XX:TieredStopAtLevel=1 -XX:+UseSerialGC -XX:AOTCache=/opt/ktfmt.aot -jar /opt/ktfmt.jar --kotlinlang-style "$@"\n' > /usr/local/bin/ktfmt \
 && chmod +x /usr/local/bin/ktfmt \
 && java -XX:TieredStopAtLevel=1 -XX:+UseSerialGC -XX:AOTCacheOutput=/opt/ktfmt.aot -jar /opt/ktfmt.jar --kotlinlang-style - < /tmp/warm/Aoc.kt > /dev/null \
 && rm -rf /tmp/warm
ENV JAVA_OPTS="-XX:AOTCache=/opt/kotlinc.aot"
WORKDIR /aoc
