FROM php:8.3-cli
# Formatter: PHP-CS-Fixer (aoc fmt), PER-CS ruleset baked in
RUN curl -fsSL -o /usr/local/bin/php-cs-fixer https://github.com/PHP-CS-Fixer/PHP-CS-Fixer/releases/download/v3.95.32/php-cs-fixer.phar \
 && chmod +x /usr/local/bin/php-cs-fixer
COPY php-cs-fixer.php /etc/aoc-php-cs-fixer.php
WORKDIR /aoc
