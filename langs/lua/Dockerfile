FROM alpine:3.20
RUN apk add --no-cache lua5.4
# Formatter: StyLua (aoc fmt)
RUN apk add --no-cache --virtual .fetch curl unzip \
 && curl -fsSL -o /tmp/stylua.zip "https://github.com/JohnnyMorganz/StyLua/releases/download/v2.6.0/stylua-linux-$(uname -m)-musl.zip" \
 && unzip -d /usr/local/bin /tmp/stylua.zip && rm /tmp/stylua.zip && apk del .fetch
WORKDIR /aoc
