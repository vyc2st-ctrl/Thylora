#!/usr/bin/env bash
# Code-gate strength proof: run the same hostile cases on the baseline and on the final DDL.
# A case is PASS for a version when that version REJECTS it (row absent / unchanged).
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BASE="${1:?baseline sql}"; FINAL="${2:-$HERE/../0001_execution_fabric.sql}"
for label in baseline final; do
  f=$BASE; [ $label = final ] && f=$FINAL
  DB=fabric_strength_$label
  psql -q -c "drop database if exists $DB" >/dev/null 2>&1; psql -q -c "create database $DB" >/dev/null 2>&1
  psql -q -v ON_ERROR_STOP=1 -d $DB -f "$HERE/stub.sql" >/dev/null
  psql -q -v ON_ERROR_STOP=1 -d $DB -f "$f" >/dev/null 2>&1 || { echo "$label: apply failed"; exit 1; }
  echo "== $label: $(psql -tA -d $DB -f "$HERE/strength.sql" 2>/dev/null | tail -1)"
  psql -q -c "drop database $DB" >/dev/null 2>&1
done
for label in baseline final; do
  f=$BASE; [ $label = final ] && f=$FINAL
  DB=fabric_s5_$label
  psql -q -c "drop database if exists $DB" >/dev/null 2>&1; psql -q -c "create database $DB" >/dev/null 2>&1
  psql -q -d $DB -f "$HERE/stub.sql" >/dev/null; psql -q -d $DB -f "$f" >/dev/null 2>&1
  echo "== S5 $label: security_invoker=$(psql -tA -d $DB -c "select coalesce(array_to_string(reloptions,','),'none') from pg_class where relname='thylora_execution_truth_v1'")"
  psql -q -c "drop database $DB" >/dev/null 2>&1
done
