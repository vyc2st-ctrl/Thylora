#!/usr/bin/env bash
# Local-only validation: fabric 680 + autonomy tick on a throwaway PostgreSQL.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; F="${1:-$HERE/../0001_fabric_autonomous_tick.sql}"; DB=autonomy_check_$$
psql -q -c "create database $DB" >/dev/null
psql -q -v ON_ERROR_STOP=1 -d $DB -f "$HERE/stub.sql" >/dev/null || exit 1
psql -q -v ON_ERROR_STOP=1 -d $DB -f "$HERE/../../execution-fabric-680/0001_execution_fabric.sql" >/dev/null || { echo fabric failed; exit 1; }
for p in 1 2; do psql -q -v ON_ERROR_STOP=1 -d $DB -f "$F" >/dev/null 2>&1 && echo "apply pass $p OK" || { echo "apply pass $p FAIL"; psql -q -d $DB -f "$F" 2>&1 | grep ERROR | head -3; }; done
psql -tA -d $DB -f "$HERE/scenarios.sql" 2>&1 | grep -E '^(N1|H[0-9]|R |psql.*ERROR)' 
psql -q -c "drop database $DB" >/dev/null
