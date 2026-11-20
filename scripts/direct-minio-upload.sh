#!/bin/bash
# Прямая загрузка всех изображений в MinIO минуя бекенд.
# curl (скачивание) → docker cp (в контейнер) → mc (в MinIO) → psql (обновление БД)
#   bash scripts/direct-minio-upload.sh


API="http://localhost:8080/api"
DB="docker exec marvel-db-1 psql -U marvel -d marvel -t -A -c"
MINIO_CONTAINER="marvel-minio-1"
BUCKET="marvel-photos"
TMPDIR_LOCAL="/tmp/marvel-minio-sync"
mkdir -p "$TMPDIR_LOCAL"

TOKEN=$(curl -s -X POST "$API/auth/login" -H "Content-Type: application/json" -d '{"login":"admin","password":"admin"}' | sed 's/.*"token":"\([^"]*\)".*/\1/')
AUTH="Authorization: Bearer $TOKEN"

# все external media: id | url | mime
$DB "select id, object_key, mime_type from media_objects where bucket='external' order by id" > "$TMPDIR_LOCAL/external-media.txt"
TOTAL=$(wc -l < "$TMPDIR_LOCAL/external-media.txt" | tr -d ' ')
echo "external изображений: $TOTAL"

OK=0; FAIL=0; SKIP=0
while IFS='|' read -r MID URL MIME; do
  MID=$(echo "$MID" | tr -d ' ')
  URL=$(echo "$URL" | tr -d ' ')
  MIME=$(echo "$MIME" | tr -d ' ')
  [ -z "$MID" ] && continue

  # имя файла в MinIO
  EXT="${URL##*.}"
  EXT="${EXT%%\?*}"
  EXT=$(echo "$EXT" | tr 'A-Z' 'a-z' | head -c 5)
  OBJKEY="img-$MID.$EXT"

  # 1. скачать
  HTTP=""
  for RETRY in 1 2 3; do
    HTTP=$(curl -sL --max-time 30 -o "$TMPDIR_LOCAL/$MID.img" -w "%{http_code}" -A "Mozilla/5.0" "$URL" 2>/dev/null)
    [ "$HTTP" = "200" ] && break
    echo "  retry $RETRY: $MID got $HTTP"
    sleep $((RETRY * 5))
  done
  FSIZE=$(wc -c < "$TMPDIR_LOCAL/$MID.img" 2>/dev/null || echo 0)
  if [ "$HTTP" != "200" ] || [ "$FSIZE" -lt 500 ]; then
    echo "  [-] $MID: download $HTTP ($FSIZE bytes)"
    FAIL=$((FAIL+1)); rm -f "$TMPDIR_LOCAL/$MID.img"; continue
  fi

  # 2. загрузить в MinIO через mc (внутри контейнера marvel-minio-1)
  docker cp "$TMPDIR_LOCAL/$MID.img" "$MINIO_CONTAINER:/tmp/img-$MID.img"
  docker exec "$MINIO_CONTAINER" mc cp "/tmp/img-$MID.img" "local/$BUCKET/$OBJKEY" 2>/dev/null
  docker exec "$MINIO_CONTAINER" rm -f "/tmp/img-$MID.img" 2>/dev/null || true

  # 3. обновить запись в БД (bucket → marvel-photos, object_key → имя файла)
  $DB "update media_objects set bucket='$BUCKET', object_key='$OBJKEY', size_bytes=$FSIZE where id=$MID" > /dev/null 2>&1

  OK=$((OK+1))
  rm -f "$TMPDIR_LOCAL/$MID.img"
  if [ $((OK % 20)) -eq 0 ]; then echo "  прогресс: $OK/$TOTAL"; fi
  sleep 2
done < "$TMPDIR_LOCAL/external-media.txt"

echo "ИТОГ: загружено в MinIO $OK, ошибок $FAIL"
