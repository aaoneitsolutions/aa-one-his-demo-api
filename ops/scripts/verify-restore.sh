#!/bin/sh
set -eu
: "${VERIFY_DATABASE:?}" "${BACKUP_FILE:?}" "${AGE_IDENTITY_FILE:?}"
case "$VERIFY_DATABASE" in aaone_verify_*) ;; *) echo "VERIFY_DATABASE must start with aaone_verify_" >&2; exit 2;; esac
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
age -d -i "$AGE_IDENTITY_FILE" "$BACKUP_FILE" | tar -C "$tmp" -xf -
dropdb --if-exists "$VERIFY_DATABASE"
createdb "$VERIFY_DATABASE"
pg_restore --exit-on-error --no-owner --no-acl --dbname="$VERIFY_DATABASE" "$tmp/database.dump"
psql --set=ON_ERROR_STOP=1 --dbname="$VERIFY_DATABASE" --file=db/tests/001_constraints.sql
psql --set=ON_ERROR_STOP=1 --dbname="$VERIFY_DATABASE" --command="SELECT count(*) AS applied_migrations FROM platform.schema_migration;"
echo "Restore verification completed in isolated database $VERIFY_DATABASE; review all output before recording a pass."
