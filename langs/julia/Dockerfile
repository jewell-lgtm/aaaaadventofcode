FROM julia:1.11
# Formatter: JuliaFormatter (aoc fmt), in its own project so solutions' env stays clean
RUN julia --project=/opt/jlfmt -e 'using Pkg; Pkg.add(name="JuliaFormatter", version="2.14.12"); Pkg.precompile(); using JuliaFormatter; format_text("x=1")'
ENV JULIA_PKG_OFFLINE=true
WORKDIR /aoc
