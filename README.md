# Inception

This project is a small web infrastructure built with **Docker Compose**.

It serves a WordPress website over HTTPS, with every service running in its own container built from my own Dockerfile on top of Debian.

## The project consists of

- `nginx` — the only entry point, port 443 with TLSv1.2/TLSv1.3
- `wordpress` — WordPress with php-fpm, without nginx
- `mariadb` — the database, without nginx
- two named volumes for the database and the website files, stored in `/home/<login>/data`
- one docker network connecting the containers
- Docker secrets for all passwords

## Instructions

To point the domain to your machine, add this line to `/etc/hosts`
```
127.0.0.1    <login>.42.fr
```

To create `srcs/.env` and `secrets/` from the templates, run
```
make
```

Fill in the user names in `srcs/.env` and the passwords in `secrets/`, then to build and start the containers, run
```
make
```

To stop the containers, run
```
make down
```

To remove everything including the data, run
```
make fclean
```

## Sample usage

Open the website in the browser
```
https://<login>.42.fr
```
-> the certificate is self-signed, so accept the warning

Open the admin panel
```
https://<login>.42.fr/wp-admin
```

Check the containers, logs and volumes
```
docker ps
```
```
docker compose -p inception logs
```
```
docker volume ls
```
