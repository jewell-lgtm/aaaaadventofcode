FROM rocker/r-ver:4.6.2
# Formatter: styler (aoc fmt)
RUN Rscript -e 'install.packages("remotes"); remotes::install_version("styler", "1.11.0", upgrade = "never"); library(styler)'
WORKDIR /aoc
