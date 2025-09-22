#!/usr/bin/env bash

### THIS WILL ONLY SET YOUR ENV VARS IF RUN WITH `source`

echo $0
CURDIR=$(pwd)
SCRIPT_DIR=$( cd $(dirname -- $0) && pwd )
cd "$SCRIPT_DIR" || exit
echo $SCRIPT_DIR
make
export BOILERTICKETS_API_GENERATED_JAVA=${SCRIPT_DIR}/target/java
export BOILERTICKETS_API_GENERATED_DART=${SCRIPT_DIR}/target/dart
export SchemaRoot=${SCRIPT_DIR}
cd $CURDIR