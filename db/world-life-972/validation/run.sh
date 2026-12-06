#!/bin/bash
# usage: run.sh [migration.sql]  (default: ../0001_world_life.sql)
F=${1:-$(dirname "$0")/../0001_world_life.sql}; D=wl_$$
createdb $D || exit 1
psql -q -d $D -f $(dirname "$0")/stub.sql >/dev/null
psql -q -v ON_ERROR_STOP=1 -d $D -f "$F" >/dev/null && echo "apply pass 1 OK"
psql -q -v ON_ERROR_STOP=1 -d $D -f "$F" >/dev/null && echo "apply pass 2 OK"
psql -At -d $D -f $(dirname "$0")/scenarios.sql 2>&1 | grep -E '^(N[0-9]|H[0-9]|psql.*ERROR)'
dropdb $D
