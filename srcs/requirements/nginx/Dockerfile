FROM debian:bookworm

ARG DOMAIN_NAME
ARG NGINX_PORT
ARG PHP_FPM_HOST
ARG PHP_FPM_PORT

# install nginx and openssl, remove package lists to shrink the image
RUN apt-get update \
    && apt-get install -y --no-install-recommends nginx openssl \
    && rm -rf /var/lib/apt/lists/*

# generate a self-signed certificate
# -x509             output an actual certificate, not just a request
# -nodes            don't encrypt the private key with passphrase
# -newkey rsa:2048  generate a new key, 2048 bits
# -days 365         expiration
# -keyout / -out    where to save the private key and certificate
# -subj...          signing subject information, the most important is DOMAIN_NAME - has to match
RUN mkdir -p /etc/nginx/ssl \
    && openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=CZ/ST=Prague/L=Prague/O=42/OU=42/CN=${DOMAIN_NAME}"

# remove preinstalled config
RUN rm -f /etc/nginx/sites-enabled/default

# apt-get creates it during install
# delete the placeholder, wordpress volume provides the real one
RUN rm -rf /var/www/html/*

# place config from project into nginx' config directory
COPY conf/default.conf /etc/nginx/conf.d/default.conf
# replace placeholders with the actual values
RUN sed -i \
        -e "s|__DOMAIN_NAME__|${DOMAIN_NAME}|g" \
        -e "s|__NGINX_PORT__|${NGINX_PORT}|g" \
        -e "s|__PHP_FPM_HOST__|${PHP_FPM_HOST}|g" \
        -e "s|__PHP_FPM_PORT__|${PHP_FPM_PORT}|g" \
        /etc/nginx/conf.d/default.conf

# -g daemon off ensures the process stays in the foreground (PID=1)
ENTRYPOINT ["nginx", "-g", "daemon off;"]
