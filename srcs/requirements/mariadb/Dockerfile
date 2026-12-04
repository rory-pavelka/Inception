FROM debian:bookworm

ARG DB_PORT

# install mariadb, remove package lists to shrink the image
RUN apt-get update \
    && apt-get install -y --no-install-recommends mariadb-server \
    && rm -rf /var/lib/apt/lists/*

# place config from project into mariadb's config directory
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
# replace literal "__DB_PORT__" with the actual port number
RUN sed -i "s|__DB_PORT__|${DB_PORT}|g" /etc/mysql/mariadb.conf.d/50-server.cnf

# place the startup script into the image
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
# make the script executable
RUN chmod +x /usr/local/bin/entrypoint.sh

# create directory for runtime files & make mysql user (created automatically) the owner of it
RUN mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld

# apt-get creates it during install
# delete it, entrypoint will create it fresh
RUN rm -rf /var/lib/mysql/*

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
