FROM erlang:28.1-slim
# Formatter: erlfmt (aoc fmt), built into an escript with a pinned rebar3.
ARG ERLFMT=1.9.0
ADD https://github.com/erlang/rebar3/releases/download/3.25.1/rebar3 /tmp/rebar3
ADD https://github.com/WhatsApp/erlfmt/archive/refs/tags/v${ERLFMT}.tar.gz /tmp/erlfmt.tgz
RUN cd /tmp && tar xzf erlfmt.tgz && cd erlfmt-${ERLFMT} \
 && HOME=/tmp escript /tmp/rebar3 as release escriptize \
 && install -m755 _build/release/bin/erlfmt /usr/local/bin/erlfmt \
 && rm -rf /tmp/erlfmt* /tmp/rebar3 /tmp/.cache
WORKDIR /aoc
