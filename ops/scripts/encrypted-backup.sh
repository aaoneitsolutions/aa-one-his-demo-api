#!/bin/sh
set -eu
: "${PGHOST:?}" "${PGDATABASE:?}" "${PGUSER:?}" "${BACKUP_DIR:?}" "${AGE_RECIPIENT:?}"
umask 077
stamp="$(date -u +%Y%m%dT%H%M%SZ)"; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
pg_dump --format=custom --no-owner --no-acl --file="$tmp/database.dump" "$PGDATABASE"
pg_dumpall --globals-only --file="$tmp/globals.sql"
tar -C "$tmp" -cf - database.dump globals.sql | age -r "$AGE_RECIPIENT" -o "$BACKUP_DIR/aaone-$stamp.tar.age"
sha256sum "$BACKUP_DIR/aaone-$stamp.tar.age" > "$BACKUP_DIR/aaone-$stamp.tar.age.sha256"
echo "Encrypted backup created; copy it and its checksum to an independent offline or immutable target."
