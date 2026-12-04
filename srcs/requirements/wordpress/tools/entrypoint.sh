#!/bin/sh

# if anything fails, stop immediately
set -e

# read the needed passwords
DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

# if the port is standard 443, just use the address
# else, append :port to the end of the address
if [ "${NGINX_PORT}" = "443" ]; then
	WP_URL="https://${DOMAIN_NAME}"
else
	WP_URL="https://${DOMAIN_NAME}:${NGINX_PORT}"
fi

# mariadb is told to start first, but we can't guarantee that the setup finishes first
# we try 30 times, then give up and exit
echo "[wordpress] waiting for ${DB_HOST}:${DB_PORT}"
attempt=0
while [ "${attempt}" -lt 30 ]; do
	if mariadb-admin ping \
		--host="${DB_HOST}" --port="${DB_PORT}" \
		--user="${DB_USER}" --password="${DB_PASSWORD}" --silent; then
		break
	fi
	attempt=$((attempt + 1))
	sleep 1
done

# if the mariadb container wasn't responding, exit
# since we have set restart: unless-stopped, it tries again
if [ "${attempt}" -eq 30 ]; then
	echo "[wordpress] database unreachable, giving up"
	exit 1
fi

# if wp-config.php does not exist (this is a new volume),
# create it and fill it with DB details
if [ ! -f wp-config.php ]; then
	echo "[wordpress] downloading and configuring WordPress"
	wp core download --allow-root
	wp config create --allow-root \
		--dbname="${DB_NAME}" \
		--dbuser="${DB_USER}" \
		--dbpass="${DB_PASSWORD}" \
		--dbhost="${DB_HOST}:${DB_PORT}"
fi

# in case of a change, reapply
wp config set DB_HOST     "${DB_HOST}:${DB_PORT}" --allow-root

# if wp core is not installed, install it:
	# create DB tables, admin account
	# then create a regular user
if ! wp core is-installed --allow-root; then
	echo "[wordpress] installing site at ${WP_URL}"
	wp core install --allow-root \
		--url="${WP_URL}" \
		--title="${WP_TITLE}" \
		--admin_user="${WP_ADMIN_USER}" \
		--admin_password="${WP_ADMIN_PASSWORD}" \
		--admin_email="${WP_ADMIN_EMAIL}" \
		--skip-email
	wp user create --allow-root \
		"${WP_USER}" "${WP_USER_EMAIL}" \
		--role=author \
		--user_pass="${WP_USER_PASSWORD}"
else
	echo "[wordpress] site already installed, skipping"
fi

# reapply the WP_URL in case it changed
wp option update siteurl "${WP_URL}" --allow-root
wp option update home    "${WP_URL}" --allow-root

# recursively make www-data the owner of every file in /var/www/html
chown -R www-data:www-data /var/www/html

# start wordpress (the .php files we downloaded), -F is for running in the foreground
# exec replaces the process while keeping the same PID 1
exec php-fpm8.2 -F
