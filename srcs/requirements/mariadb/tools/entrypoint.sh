#!/bin/sh

# if anything fails, stop immediately
set -e

# if the database has already been initialised,
# skip creating it and run mariadb immediately
if [ -d /var/lib/mysql/mysql ]; then
	echo "[mariadb] existing data directory found, skipping initialisation"
	exec mariadbd --user=mysql
fi

# else, initialise it
echo "[mariadb] empty data directory, initialising"

# read the needed passwords
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
DB_PASSWORD=$(cat /run/secrets/db_password)

# ensure mysql user is the owner of /var/lib/mysql
chown mysql:mysql /var/lib/mysql
# setup tool of mariadb (run as user, set datadir, don't create test DB)
mariadb-install-db --user=mysql --datadir=/var/lib/mysql --skip-test-db

# set INIT_FILE
INIT_FILE=/etc/mysql/init.sql
# write SQL commands to INIT_FILE
	# set root password
	# create wordpress database
	# create regular user to be used by wordpress
	# give privileges to regular user to read and write
	# apply privileges
cat > "${INIT_FILE}" <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';
FLUSH PRIVILEGES;
EOF

# make mysql the only owner
chown mysql:mysql "${INIT_FILE}"
# make the owner the only one to be able to read and write
chmod 600 "${INIT_FILE}"

# announce init complete
echo "[mariadb] initialisation done"

# start mariadb with user=mysql, run INIT_FILE immediately
# exec replaces the process while keeping the same PID 1
exec mariadbd --user=mysql --init-file="${INIT_FILE}"
