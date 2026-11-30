#!/bin/sh
set -eu
host="$1"; user="$2"; database="$3"
command -v psql >/dev/null
command -v sha256sum >/dev/null
plan="$(mktemp)"
trap 'rm -f "$plan"' EXIT HUP INT TERM
printf '%s\n' '\set ON_ERROR_STOP on' 'SELECT pg_advisory_lock(5411062026);' > "$plan"
has_ledger="$(psql -h "$host" -U "$user" -d "$database" -tAc "SELECT to_regclass('platform.schema_migration') IS NOT NULL")"
for file in db/migrations/*.sql; do
  version="$(basename "$file" | cut -d_ -f1)"
  checksum="$(sha256sum "$file" | cut -d' ' -f1)"
  applied=""; stored=""
  if [ "$has_ledger" = "t" ]; then
    applied="$(psql -h "$host" -U "$user" -d "$database" -tAc "SELECT 1 FROM platform.schema_migration WHERE version='$version'")"
    stored="$(psql -h "$host" -U "$user" -d "$database" -tAc "SELECT COALESCE(checksum_sha256,'') FROM platform.schema_migration WHERE version='$version'")"
  fi
  if [ -n "$stored" ] && [ "$stored" != "$checksum" ]; then echo "Checksum mismatch for applied migration $version" >&2; exit 1; fi
  if [ "$applied" = "1" ]; then echo "Skipping applied migration $version (checksum verified)"; else echo "Planning migration $version"; printf '\\i %s\n' "$file" >> "$plan"; has_ledger="t"; fi
  printf "UPDATE platform.schema_migration SET checksum_sha256='%s' WHERE version='%s' AND checksum_sha256 IS NULL;\n" "$checksum" "$version" >> "$plan"
done
printf '%s\n' 'SELECT pg_advisory_unlock(5411062026);' >> "$plan"
psql -v ON_ERROR_STOP=1 -h "$host" -U "$user" -d "$database" -f "$plan"
