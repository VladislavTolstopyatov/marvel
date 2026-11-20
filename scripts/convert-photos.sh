#!/bin/bash
# Конвертация всех external изображений в MinIO
# curl (скачивание) → API upload (MinIO) → psql (обновление ссылок)
set -e
API="http://localhost:8080/api"
DB="docker exec marvel-db-1 psql -U marvel -d marvel -t -A -c"

TOKEN=$(curl -s -X POST "$API/auth/login" -H "Content-Type: application/json" -d '{"login":"admin","password":"admin"}' | sed 's/.*"token":"\([^"]*\)".*/\1/')
AUTH="Authorization: Bearer $TOKEN"

# список external media: id | url | mime
$DB "select id, object_key, mime_type from media_objects where bucket='external' order by id" > /tmp/ext-media.txt
TOTAL=$(wc -l < /tmp/ext-media.txt | tr -d ' ')
echo "конвертируем $TOTAL файлов…"

OK=0; FAIL=0; SKIP=0
while IFS='|' read -r MID URL MIME; do
  MID=$(echo $MID | tr -d ' ')
  URL=$(echo $URL | tr -d ' ')
  MIME=$(echo $MIME | tr -d ' ')
  [ -z "$MID" ] && continue

  # 1. скачать (с паузами и ретраями против rate-limit)
  TMPF="/tmp/marvel-img-$MID"
  CLEAN_URL=$(echo "$URL" | sed 's/\?.*//')
  HTTP=""
  for RETRY in 1 2 3 4 5; do
    HTTP=$(curl -sL --max-time 30 -o "$TMPF" -w "%{http_code}" -A "Mozilla/5.0 (compatible; MarvelCatalogBot)" "$CLEAN_URL" 2>/dev/null)
    [ "$HTTP" = "200" ] && break
    echo "  retry $RETRY: $MID got $HTTP — ждём $((RETRY*10))с…"
    sleep $((RETRY*10))
  done
  if [ "$HTTP" != "200" ] || [ ! -s "$TMPF" ] || [ $(wc -c < "$TMPF") -lt 500 ]; then
    echo "  [-] $MID: download $HTTP (после 5 попыток)"
    FAIL=$((FAIL+1)); rm -f "$TMPF"; continue
  fi

  # 2. загрузить в MinIO через API
  EXT="${URL##*.}"
  EXT=$(echo "$EXT" | tr 'A-Z' 'a-z' | cut -c1-5)
  NEW_ID=$(curl -s -X POST "$API/media/upload" -H "$AUTH" -F "file=@$TMPF;type=$MIME" | sed 's/.*"id":\([0-9]*\).*/\1/')
  rm -f "$TMPF"

  if [ -z "$NEW_ID" ] || [ "$NEW_ID" = "$NEW_ID" ] && ! echo "$NEW_ID" | grep -qE '^[0-9]+$'; then
    echo "  [-] $MID: upload failed"
    FAIL=$((FAIL+1)); continue
  fi

  # 3. обновить ссылки в БД
  $DB "update movie_images set media_object_id = $NEW_ID where media_object_id = $MID" > /dev/null 2>&1
  $DB "update character_images set media_object_id = $NEW_ID where media_object_id = $MID" > /dev/null 2>&1
  $DB "update person_images set media_object_id = $NEW_ID where media_object_id = $MID" > /dev/null 2>&1
  $DB "update soundtracks set cover_media_id = $NEW_ID where cover_media_id = $MID" > /dev/null 2>&1
  $DB "update tracks set audio_media_id = $NEW_ID where audio_media_id = $MID" > /dev/null 2>&1

  # 4. удалить старую external запись
  $DB "delete from media_objects where id = $MID" > /dev/null 2>&1

  OK=$((OK+1))
  if [ $((OK % 20)) -eq 0 ]; then echo "  прогресс: $OK/$TOTAL"; fi
  # пауза против rate-limit
  sleep 3
done < /tmp/ext-media.txt

echo "ИТОГ: конвертировано $OK, ошибок $FAIL"
