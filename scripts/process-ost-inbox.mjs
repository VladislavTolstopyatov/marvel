// Обрабатывает ost-inbox/: загружает mp3 в MinIO (marvel-photos/audio/<slug>/...),
// читает длительности из mp3-заголовков и генерирует миграцию
// V26__local_soundtracks.sql — реальные трек-листы для фильмов из папок.
//   node scripts/process-ost-inbox.mjs
import fs from 'node:fs'
import path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const inbox = path.join(root, 'ost-inbox')
// аргументы: [фильтр папки] [имя файла миграции] — по умолчанию все папки, V26
const onlySlug = process.argv[2] || null
const outFile = path.join(root, 'src/main/resources/db/migration', process.argv[3] || 'V26__local_soundtracks.sql')

const BROWSER_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'

// ---------- парсер длительности mp3 (суммируем MPEG-кадры) ----------
function mp3Duration(buf) {
  let off = 0
  if (buf.length > 10 && buf.slice(0, 3).toString('latin1') === 'ID3') {
    off = 10 + (buf[6] << 21 | buf[7] << 14 | buf[8] << 7 | buf[9])
  }
  const L3 = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0]
  const SR = { 3: [44100, 48000, 32000], 2: [22050, 24000, 16000] } // MPEG1 / MPEG2
  let dur = 0
  let i = off
  while (i < buf.length - 4) {
    if (buf[i] === 0xFF && (buf[i + 1] & 0xE0) === 0xE0) {
      const ver = (buf[i + 1] >> 3) & 3       // 3=MPEG1, 2=MPEG2
      const layer = (buf[i + 1] >> 1) & 3     // 1=Layer3
      const brIdx = (buf[i + 2] >> 4) & 15
      const srIdx = (buf[i + 2] >> 2) & 3
      const pad = (buf[i + 2] >> 1) & 1
      if ((ver === 3 || ver === 2) && layer === 1 && brIdx > 0 && brIdx < 15 && srIdx < 3) {
        const bitrate = (ver === 3 ? L3[brIdx] : L3[brIdx] / 2) * 1000
        const srate = SR[ver][srIdx]
        const frameLen = Math.floor((ver === 3 ? 144 : 72) * bitrate / srate) + pad
        if (frameLen <= 0 || i + frameLen > buf.length) { i++; continue }
        dur += (ver === 3 ? 1152 : 576) / srate
        i += frameLen
        continue
      }
    }
    i++
  }
  return dur > 0 ? Math.round(dur) : null
}

// ---------- имя трека из имени файла ----------
function trackMeta(fname) {
  let base = fname.replace(/\.mp3$/i, '').replace(/_/g, ' ')
  base = base.replace(/\(musify\.club\)/gi, '').replace(/\(OST[^)]*\)/gi, '').replace(/\s+/g, ' ').trim()
  let artist = null
  const dash = base.indexOf(' - ')
  if (dash > 0) {
    artist = base.slice(0, dash).trim()
    base = base.slice(dash + 3).trim()
  }
  base = base.replace(/^\d+[.\-\s]+/, '').trim() // ведущие номера
  return { title: base || fname, artist }
}

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

// ---------- сборка ----------
async function main() {
  const folders = fs.readdirSync(inbox)
    .filter(d => fs.statSync(path.join(inbox, d)).isDirectory())
    .filter(d => !onlySlug || d === onlySlug)
  console.log(`папок с саундтреками: ${folders.length}`)

  const albums = [] // { slug, tracks: [{num, title, artist, seconds, size, key}] }
  for (const slug of folders) {
    const dir = path.join(inbox, slug)
    const files = fs.readdirSync(dir).filter(f => /\.mp3$/i.test(f))
      .sort((a, b) => a.localeCompare(b, undefined, { numeric: true }))
    if (!files.length) continue
    const tracks = files.map((f, idx) => {
      const buf = fs.readFileSync(path.join(dir, f))
      const meta = trackMeta(f)
      return {
        num: idx + 1,
        title: meta.title,
        artist: meta.artist,
        seconds: mp3Duration(buf),
        size: buf.length,
        key: `audio/${slug}/${f}`
      }
    })
    albums.push({ slug, tracks })
    console.log(`${slug}: ${tracks.length} треков`)
  }

  const total = albums.reduce((s, a) => s + a.tracks.length, 0)
  console.log(`всего треков: ${total}`)

  // ---------- загрузка в MinIO одним контейнером ----------
  // NB: execSync на Windows зовёт cmd.exe — он не конвертирует пути, как git-bash
  execSync(
    `docker run --rm --network marvel_default --entrypoint /bin/sh` +
    ` -v "${root.replace(/\\/g, '/')}/ost-inbox:/seed-audio:ro" minio/mc -c` +
    ` "mc alias set local http://minio:9000 minioadmin minioadmin >/dev/null &&` +
    ` mc cp --recursive /seed-audio/ local/marvel-photos/audio/"`,
    { stdio: 'inherit' }
  )

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- ${path.basename(outFile)}: саундтреки из ost-inbox (файлы предоставлены пользователем).`)
  lines.push(`-- Аудио лежит в MinIO: marvel-photos/audio/<фильм>/<файл>.mp3;`)
  lines.push(`-- файлы заливаются контейнером minio-init (./ost-inbox:/seed-audio).`)
  lines.push(`-- Заменяют прежние треки перечисленных фильмов; the-marvels и прочие`)
  lines.push(`-- без папок не тронуты. Сгенерировано scripts/process-ost-inbox.mjs.`)
  lines.push(`-- ============================================================================`)
  lines.push(``)
  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const rows = []
  for (const a of albums) for (const t of a.tracks) {
    rows.push(`    ('marvel-photos', ${q(t.key)}, 'audio/mpeg', ${t.size})`)
  }
  lines.push(rows.join(',\n') + '\non conflict (bucket, object_key) do nothing;')
  lines.push(``)

  for (const a of albums) {
    lines.push(`-- ${a.slug}`)
    lines.push(`delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = ${q(a.slug)});`)
    lines.push(`insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)`)
    lines.push(`select s.id, t.title, t.num, t.secs, t.artist, mo.id`)
    lines.push(`from (values`)
    lines.push(a.tracks.map(t => `    (${q(t.title)}, ${t.num}, ${t.seconds ?? 'null'}, ${t.artist ? q(t.artist) : 'null'}, ${q(t.key)})`).join(',\n'))
    lines.push(`) as t(title, num, secs, artist, key)`)
    lines.push(`join movies m on m.slug = ${q(a.slug)}`)
    lines.push(`join soundtracks s on s.movie_id = m.id`)
    lines.push(`join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;`)
    lines.push(``)
  }

  // чистим осиротевшие аудио ostmusic этих фильмов
  lines.push(`delete from media_objects mo`)
  lines.push(`where not exists (select 1 from movie_images x where x.media_object_id = mo.id)`)
  lines.push(`  and not exists (select 1 from character_images x where x.media_object_id = mo.id)`)
  lines.push(`  and not exists (select 1 from person_images x where x.media_object_id = mo.id)`)
  lines.push(`  and not exists (select 1 from soundtracks x where x.cover_media_id = mo.id)`)
  lines.push(`  and not exists (select 1 from tracks x where x.audio_media_id = mo.id);`)

  fs.writeFileSync(outFile, lines.join('\n') + '\n', 'utf8')
  console.log('\nмиграция записана: ' + outFile)
}

main().catch(e => { console.error(e); process.exit(1) })
