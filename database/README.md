# Database

This folder defines a containerized environment for the service's database.

## Dependencies

| Dep | Usage|
|---|---|
|`psql`| is a command-line sql driver. It allows sql commands/files to be run.|
|`pgcli`| is a command-line postgres terminal emulator. |
|`docker`| is a containerization tool. It allows for a full platform to be defined, in this case a computer running postgres with our extensions |
|`docker-compose`| is a container orchestration tool. It allows for us to define multiple containers and weave them together |

## Usage

### Command line

Define a .env with:

* PGPASSWORD
* PGUSER
* PGDATABASE

The makefile has a number of directives.
To run the database, simply run `make init`. To add dummy data, run `make dummy`. Note that init must be run first.

### GUI

Open [adminer](http://localhost:8080) and connect with your defined variables.

### DO NOT RUN MAKE INIT TWICE UNLESS YOU INTEND TO CLEAR THE TABLES
