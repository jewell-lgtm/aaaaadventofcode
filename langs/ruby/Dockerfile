FROM ruby:3.4-slim
# Formatter: RuboCop with autocorrect (aoc fmt). build-essential for its native extensions.
RUN apt-get update && apt-get install -y --no-install-recommends build-essential \
 && gem install rubocop -v '~> 1.80' --no-document \
 && apt-get purge -y build-essential && apt-get autoremove -y && rm -rf /var/lib/apt/lists/*
COPY rubocop.yml /etc/aoc-rubocop.yml
WORKDIR /aoc
