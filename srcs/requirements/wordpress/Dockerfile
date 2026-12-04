FROM debian:bookworm

ARG PHP_FPM_PORT

# php-fpm: runs PHP, talked to by nginx
# php-mysql: lets PHP connect to mariadb
# -cli/-curl/-gd/-mbstring/-xml/-zip: required by wp-cli and wordpress
# mariadb-client: gives entrypoint 'mariadb-admin' to wait for the DB
# curl/ca-certificates: needed to fetch wp-cli
# remove package lists to shrink the image
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        php8.2-cli \
        php8.2-fpm \
        php8.2-mysql \
        php8.2-curl \
        php8.2-gd \
        php8.2-mbstring \
        php8.2-xml \
        php8.2-zip \
        mariadb-client \
        curl \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# download WP-CLI and make it executable using 'wp'
RUN curl -o /usr/local/bin/wp \
        https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

# place config from project into wordpress' config directory
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
# replace literal "__PHP_FPM_PORT__" with the actual port number
RUN sed -i "s|__PHP_FPM_PORT__|${PHP_FPM_PORT}|g" /etc/php/8.2/fpm/pool.d/www.conf

# place the startup script into the image
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
# make the script executable
RUN chmod +x /usr/local/bin/entrypoint.sh

# create directory for runtime files
RUN mkdir -p /run/php

# change the current directory to this one (applies in entrypoint.sh as well)
WORKDIR /var/www/html

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
