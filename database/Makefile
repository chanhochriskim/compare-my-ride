# Makefile for DB setup and Spring Boot run
# Usage:
#   make run        -> run app with env vars
#   make db-connect -> open psql connection
#   make db-status  -> check DB service status

# Load .env
export $(shell sed 's/=.*//' .env)

include .env
export
default: release


.PHONY: up down init dummy term release

# Default target
run:
	@echo "Starting Spring Boot with environment variables from .env..."
	set -a && source .env && set +a && cd ../boilertickets_apiserver && ./mvnw spring-boot:run

db-connect:
	psql -U $(PGUSER) -d $(PGDATABASE)

db-status:
	brew services list | grep postgres


up: 
	docker compose up -d

down: 
	docker compose down


init:
	for file in init/*.sql; do \
		PGPASSWORD=$(PGPASSWORD) psql -p $(PGPORT) -U $(PGUSER) -d $(PGDATABASE) -a -f  $$file -h 127.0.0.1  > /dev/null ; \
	done 

dummy: 
	for file in dummy/*.sql; do \
		PGPASSWORD=$(PGPASSWORD) psql -p $(PGPORT) -U $(PGUSER) -d $(PGDATABASE) -a -f  $$file -h 127.0.0.1  > /dev/null ; \
	done

release: init

term:
	PGPASSWORD=$(PGPASSWORD) pgcli  -p $(PGPORT) -U $(PGUSER) -d $(PGDATABASE) -h 127.0.0.1












# include .env
# export
# default: release


# .PHONY: up down init dummy term release


# up: 
# 	docker compose up -d

# down: 
# 	docker compose down

# init:
# 	for file in init/*.sql; do \
# 		PGPASSWORD=$(PGPASSWORD) psql -U $(PGUSER) -d $(PGDATABASE) -a -f  $$file -h 127.0.0.1  > /dev/null ; \
# 	done 

# dummy: 
# 	for file in dummy/*.sql; do \
# 		PGPASSWORD=$(PGPASSWORD) psql -U $(PGUSER) -d $(PGDATABASE) -a -f  $$file -h 127.0.0.1  > /dev/null ; \
# 	done

# release: init

# term:
# 	PGPASSWORD=$(PGPASSWORD) pgcli -U $(PGUSER) -d $(PGDATABASE) -h 127.0.0.1
