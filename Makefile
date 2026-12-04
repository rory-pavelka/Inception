LOGIN = $(shell whoami)
DATA_PATH = /home/$(shell whoami)/data

COMPOSE := docker compose -f srcs/docker-compose.yml -p inception

all: srcs/.env secrets up

srcs/.env:
	cp srcs/.env.example srcs/.env
	@echo "Fill in srcs/.env, then run make again" && exit 1

secrets:
	cp -r secrets.example secrets
	@echo "Fill in the files in secrets/, then run make again" && exit 1

up:
	mkdir -p $(DATA_PATH)/mariadb $(DATA_PATH)/wordpress
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

clean:
	$(COMPOSE) down --volumes --rmi local

fclean: clean
	sudo rm -rf $(DATA_PATH)

re: fclean all

.PHONY: all up down clean fclean re
