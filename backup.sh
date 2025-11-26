#!/usr/bin/env bash
set -euo pipefail

# === Configuration ===
PG_HOST="localhost"
PG_PORT="5432"
PG_USER="postgres"
PG_DB="postgres"
BACKUP_DIR="prod"

mkdir -p "$BACKUP_DIR"

export PGPASSWORD="${PG_PASSWORD:-}"

# Get list of non-template databases
DB_LIST=$(psql -h "$PG_HOST" -p "$PG_PORT" -U "$PG_USER" -d "$PG_DB" -t -c \
  "SELECT datname 
   FROM pg_database 
   WHERE datistemplate = false 
     AND datallowconn = true
     AND datname <> 'rdsadmin';")

for DB in $DB_LIST; do
    DB_CLEAN=$(echo "$DB" | xargs)
    FILE="${BACKUP_DIR}/${DB_CLEAN}.sql"

    echo "Backing up database: $DB_CLEAN -> $FILE"

    pg_dump -h "$PG_HOST" -p "$PG_PORT" -U "$PG_USER" "$DB_CLEAN" > "$FILE"
done

echo "All backups completed."
