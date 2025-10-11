# Boiler Tickets API Schema

## Description

OpenAPI schema for our api server. Defines paths, their verbs, their responses, and the structures that each use.

## Usage

To generate docs, run `make docs`

To generate java/spring boot, run `make java`

To generate dart, run `make dart`

Or just run `make`. Generated code has built in structure, parsing, validation, and auth.

You should rebuild (`make`) every time you make a change to a schema. If all goes well, corresponding code will be generated and put in `target/{java/docs/dart}`. Java and dart code will be copied over by their projects' individaul build systems whenever they are built.

To set up your environment for the other build systems to run correctly (i.e. for `./mvnw package` to succeed), run `source configure.sh`. This can be run from any directory, but the script should not be moved. Alternatively, you can simply set the environment variables yourself or hardcode them.

## Installation

The makefile takes care of setup and installation

## Development

`schema.yaml` is currently the only schema being used. So far, it defines the authentication api.


# Testing Environment & Setup Guide

1. Database Setup

Ensure PostgreSQL is installed and running locally.

In terminal:

cd /Users/<yourname>/Desktop/boilertickets/boilertickets_apischema/database
psql -d postgres
CREATE DATABASE boilertickets_db;
\q


Run schema and seed dummy data:

psql -d boilertickets_db -f schema.sql


Verify data:

psql -d boilertickets_db
SELECT * FROM users;
SELECT * FROM friendships;

2. Backend (FastAPI) Setup

Navigate to backend folder:

cd ~/Desktop/boilertickets/boilertickets_apischema


Install dependencies:

pip install fastapi uvicorn psycopg2-binary


Start FastAPI server:

uvicorn main:app --reload


Test endpoint: (chris example)

Visit: http://127.0.0.1:8000/friends/chris

Expected:

{"username": "chris", "friends": ["ben"]}

3. Frontend (Flutter) Setup

Navigate to mobile app:

cd ~/Desktop/boilertickets/mobile/boilertickets


Ensure dependencies are installed:

flutter pub get


Run the app:

flutter run


Tap “Go to Profile” to see:

Friends:
ben

**!! Works only if backend is running and using 10.0.2.2 for emulator.

4. Emulator Notes

If using Android emulator: API URL = http://10.0.2.2:8000/friends/chris

If using iOS simulator or web preview: API URL = http://127.0.0.1:8000/friends/chris