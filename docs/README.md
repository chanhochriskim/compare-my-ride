# Documentation

## Goals

See `Design Document.pdf` for a full design. `Backlog.pdf` holds a full list of the user stories we intend to implement. `CS 307 Charter.pdf` is a simple proposal for our project, maintained for posterity.

See `TICKET_RESERVATIONS.md` for how ticket purchases prevent overselling under concurrent requests (PostgreSQL pessimistic locking + Java synchronization).

## Contributing

To add plantuml charts, simply place your desired plantuml chart source in `/docs/charts/src`. The makefile will handle cross platform compilation.

## Setup

### Local

There are four independent pieces to the project right now.

#### Frontend (a flutter app)

In order to launch the frontend, head to the [flutter website](https://docs.flutter.dev/get-started). This may be very resource intensive. 

To build the source, we must first generate our api libraries. To do this, comment out the `*_api` dependencies in `mobile/boilertickets/pubspec.yaml` and run

```shell
dart run build_runner build
```

To build the app, uncomment the libraries and run as usual with `flutter run`, or whatever you prefer. You will have to repeat this everytime you need to regen the api libraries.

To connect the frontend into your API Server, look at `mobile/boilertickets/lib/main.dart`. You will see that the main method refers to `http://localhost:8080` as the url to the api server. This is true if you are using the ios emulator. If you have launched the app via the android emulator, this will not work. This is because the localhost on the android emulator points back into the emulator, as opposed to your host device (laptop). To point it to your host device, replace localhost with your computer's ip (`$` `ipconfig getifaddr en0` on mac).

#### API Server (a spring boot web server)

In order to run the API Server, you can just change into the `boilertickets_apiserver` directory and pop the following into your shell:

```bash
./mvnw spring-boot:run
```

However, to get the server to connect to the database, you'll have to do a number of things. First, you will need a .env file. This will contain your database credentials as follows:

```text
PGPASSWORD=default
PGUSER=<your name | ben robert minh thomas vlad chris>
PGDATABASE=<your name>
PGPORT=5432
```

 I recommend putting this into the `/database` directory, as the makefile there has several neat utilities. To configure your api server to use these credentials, run the following:

```bash
set -a
source database/.env # <- or wherever you put your .env
set +a
```

This exports the configuration to your terminal session. Now, if you start the sever, it will try to connect to your `psql://localhost:5432`. However, chances are you do not have postgres running locally. So, we need to make sure we have a database available.

#### Database (a set of tables loaded into postgres)

If you really want to run postgres locally (dont) you can read the makefile to see how we used docker to do that.

Otherwise, we will use the remote server (currently ec2). The ip is `100.27.223.241`. The most convenient way to use the server is to port forward to it. This means that we map our connections so that whenever a connection is opened in your computer to `localhost:5432` it gets redirected to the ec2 instance's `localhost:5432`, where postgres is hosted. The command to do this is as follows:

```bash
ssh -i ~/.ss/<the ssh key you gave me> -N -L 5432:localhost:5432 <ben|minh|...>@100.27.223.241 &
# -L makes it so that it's not an interactive remote ssh terminal, just opens a connection
# -N determines the port mapping: your localhost:5432 -> ec2's localhost:5432
```

You can verify the port forward is working and that you've set your credentials correctly by going into the database folder and (assuming your .env file is there) running `make term`. If this brings up an interactive sql terminal, you're in.

Leave this running in the background.
#### Scraper (a python program that spits out into our database)

Yeah idk make robert do this part

### Troubleshooting

#### APISERVER: SCRAM BASED AUTHENTICATION

You need to do the set -a thing again. Likely your terminal reloaded and cleared the variables. 

#### APISERVER: UNABLE TO CONNECT TO DB

Probably your port forward is down. Restart it.