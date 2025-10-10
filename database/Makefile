

include .env
export
default: release


.PHONY: up down init dummy term release


up: 
	docker compose up -d

down: 
	docker compose down

init:
	for file in init/*.sql; do \
		PGPASSWORD=$(PGPASSWORD) psql -U $(PGUSER) -d $(PGDATABASE) -a -f  $$file -h 127.0.0.1  > /dev/null ; \
	done 

dummy: 
	for file in dummy/*.sql; do \
		PGPASSWORD=$(PGPASSWORD) psql -U $(PGUSER) -d $(PGDATABASE) -a -f  $$file -h 127.0.0.1  > /dev/null ; \
	done

release: init

term:
	PGPASSWORD=$(PGPASSWORD) pgcli -U $(PGUSER) -d $(PGDATABASE) -h 127.0.0.1
