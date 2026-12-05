#!/usr/bin/env bash
set -euo pipefail

# Restaure un fichier SQL dans une base distincte de test.
# Attention : le schema africa_business_test existant est supprime puis recree.
# Usage : MYSQL_HOST=localhost MYSQL_USER=restore_user ./restauration_test.sh fichier.sql
if [[ $# -ne 1 ]]; then
  echo "Usage : $0 chemin/vers/sauvegarde.sql" >&2
  exit 2
fi
DUMP_FILE="$1"
if [[ ! -f "$DUMP_FILE" ]]; then
  echo "Fichier introuvable : $DUMP_FILE" >&2
  exit 2
fi
HOST="${MYSQL_HOST:-localhost}"
USER="${MYSQL_USER:-root}"
TEST_DB="africa_business_test"

read -r -p "Le schema ${TEST_DB} sera supprime puis recree. Continuer ? [o/N] " CONFIRM
if [[ "$CONFIRM" != "o" && "$CONFIRM" != "O" ]]; then
  echo "Restauration annulee."
  exit 1
fi

mysql --host="$HOST" --user="$USER" --password \
  --execute="DROP DATABASE IF EXISTS ${TEST_DB}; CREATE DATABASE ${TEST_DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"

# Le dump genere par mysqldump sans --databases est importe dans le schema de test.
mysql --host="$HOST" --user="$USER" --password "$TEST_DB" < "$DUMP_FILE"

echo "Restauration terminee dans ${TEST_DB}."
