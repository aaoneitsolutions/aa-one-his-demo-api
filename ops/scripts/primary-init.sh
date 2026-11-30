#!/bin/sh
set -eu
password="$(cat "$REPLICATION_PASSWORD_FILE")"
psql --set=ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" --set=replication_user="$REPLICATION_USER" --set=replication_password="$password" <<'SQL'
SELECT format('CREATE ROLE %I WITH REPLICATION LOGIN PASSWORD %L', :'replication_user', :'replication_password') \gexec
SQL
printf '%s\n' 'host replication all all scram-sha-256' >> "$PGDATA/pg_hba.conf"
