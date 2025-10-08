

include .env
export
default: release


.PHONY: up down init dummy term release


up: 
	docker compose up -d

down: 
	docker compose down

init: up
	PGPASSWORD=$(PGPASSWORD) psql -U $(PGUSER) -d $(PGDATABASE) -a -f init/*.sql  -h 127.0.0.1  > /dev/null

dummy: up
	PGPASSWORD=$(PGPASSWORD) psql -U $(PGUSER) -d $(PGDATABASE) -a -f dummy/*.sql  -h 127.0.0.1  > /dev/null

release: init

term:
	PGPASSWORD=$(PGPASSWORD) pgcli -U $(PGUSER) -d $(PGDATABASE) -h 127.0.0.1
