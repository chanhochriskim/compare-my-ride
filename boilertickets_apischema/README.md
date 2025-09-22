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
