#!/usr/bin/env bash
set -euo pipefail

# Sauvegarde logique complete (schema, donnees, triggers et procedures).
# Usage : MYSQL_HOST=localhost MYSQL_USER=backup_user ./sauvegarde.sh [dossier]
DB_NAME="africa_business"
BACKUP_DIR="${1:-./sauvegardes}"
HOST="${MYSQL_HOST:-localhost}"
USER="${MYSQL_USER:-root}"
STAMP="$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"
OUT="$BACKUP_DIR/${DB_NAME}_${STAMP}.sql"

mysqldump --host="$HOST" --user="$USER" --password \
  --single-transaction --routines --triggers --events \
  --hex-blob --default-character-set=utf8mb4 \
  "$DB_NAME" > "$OUT"

echo "Sauvegarde creee : $OUT"
