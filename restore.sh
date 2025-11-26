#!/usr/bin/env bash
set -euo pipefail

# === Configuration ===
PG_HOST="localhost"
PG_PORT="5432"
PG_USER="postgres"
PG_DB="postgres"
BACKUP_DIR="uat"

export PGPASSWORD="${PG_PASSWORD:-}"

# Loop through every .sql file
for FILE in "$BACKUP_DIR"/*.sql; do
    DB_NAME=$(basename "$FILE" .sql)

    # Skip rdsadmin (AWS RDS)
    if [ "$DB_NAME" = "rdsadmin" ]; then
        echo "Skipping rdsadmin database."
        continue
    fi

    echo "Restoring database: $DB_NAME from $FILE"

    # # Drop the DB if it exists
    # psql -h "$PG_HOST" -p "$PG_PORT" -U "$PG_USER" -d "$PG_DB" \
    #     -c "DROP DATABASE IF EXISTS \"$DB_NAME\";"

    # Recreate the DB
    psql -h "$PG_HOST" -p "$PG_PORT" -U "$PG_USER" -d "$PG_DB" \
        -c "CREATE DATABASE \"$DB_NAME\";"

    # Restore using psql
    psql -h "$PG_HOST" -p "$PG_PORT" -U "$PG_USER" -d "$DB_NAME" < "$FILE"

    echo "✔ Restored $DB_NAME"
done

echo "All databases restored."