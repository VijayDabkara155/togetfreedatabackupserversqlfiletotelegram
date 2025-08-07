#!/bin/bash

# === Configuration ===
DB_CONTAINER="vijay_db_1"
DB_NAME="DummyDB"
DB_USER="root"
DB_PASSWORD="notSecureChangeMe"
SQL_FILE="DummyDB.sql"
ZIP_FILE="DummyDB.zip"
CHUNK_SIZE="5m"

# === Telegram Configuration ===
BOT_TOKEN="8333263091:AAF1KuTck-Hdums5HIzfZCo3lbcoHBoX56g"
CHAT_ID="1435343034"
TG_API="https://api.telegram.org/bot${BOT_TOKEN}/sendDocument"

# === Timestamp for logs ===
echo "🕒 $(date) - Starting DB backup..." >> backup.log

# === Backup the database from container ===
docker exec "$DB_CONTAINER" mysqldump -u"$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" > "$SQL_FILE"

if [ $? -ne 0 ]; then
  echo "❌ $(date) - Backup failed." >> backup.log
  exit 1
fi

# === Compress the backup ===
zip -q "$ZIP_FILE" "$SQL_FILE"

# === Split the file if too big ===
split -b "$CHUNK_SIZE" "$ZIP_FILE" "${ZIP_FILE}_part_"

# === Send all split files to Telegram ===
for PART in ${ZIP_FILE}_part_*
do
  echo "📤 Sending $PART to Telegram..." >> backup.log
  curl -s -X POST "$TG_API" -F chat_id="$CHAT_ID" -F document=@"$PART"
done

# === Cleanup ===
rm -f "$SQL_FILE" "$ZIP_FILE" ${ZIP_FILE}_part_*

echo "✅ $(date) - Backup and upload completed." >> backup.log
