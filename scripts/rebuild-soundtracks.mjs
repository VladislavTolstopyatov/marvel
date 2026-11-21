// Пересобирает трек-листы саундтреков из ostmusic.org: на каждый фильм — альбом,
// 5-6 реальных треков (имя, длительность) с прямыми mp3 (external URL, 302).
// Фильмы без найденного альбома остаются со старыми треками и выводятся в отчёт.
//   node scripts/rebuild-soundtracks.mjs
import fs from 'node:fs'
import path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V16__real_soundtracks.sql')

const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
const sleep = (ms) => new Promise(res => setTimeout(res, ms))
const TRACKS_PER_MOVIE = 6

async function curlJson(url, attempt = 1) {
  try {
    const raw = execSync(`curl -s --max-time 20 -A "${UA}" "${url}"`,
      { encoding: 'utf8', maxBuffer: 30 * 1024 * 1024 })
    if (process.env.DEBUG_OST) console.log('  [raw ' + attempt + '] url=' + url.slice(80, 130) + ' resp=' + raw.slice(0, 120))
    return JSON.parse(raw)
  } catch (e) {
    if (process.env.DEBUG_OST) console.log('  [curl ERR attempt ' + attempt + ']: ' + String(e.message).slice(0, 160))
    if (attempt < 3) { await sleep(1500 * attempt); return curlJson(url, attempt + 1) }
    return null
  }
}

/** альбом скачиваем? (range-запрос первых 100КБ, браузерные заголовки) */
async function mp3Ok(url) {
  for (let attempt = 1; attempt <= 2; attempt++) {
    try {
      const out = execSync(
        `curl -s -o NUL -w "%{http_code}" -A "${UA}" -e "https://www.ostmusic.org/" -r 0-99999 --max-time 25 "${url}"`,
        { encoding: 'utf8' })
      if (out.trim() === '200' || out.trim() === '206') return true
    } catch { /* повтор */ }
    if (attempt < 2) await sleep(1200)
  }
  return false
}

async function searchAlbums(word) {
  const url = 'https://www.ostmusic.org/index.php?option=com_muscol&task=search'
    + '&search=albums&searchword=' + encodeURIComponent(word)
  const j = await curlJson(url)
  if (process.env.DEBUG_OST) console.log('  [debug] search', word, '->', Array.isArray(j) ? j.length + ' альбомов: ' + j.slice(0, 3).map(a => a.id + ' ' + a.name + ' ' + a.year).join('; ') : 'NOT-ARRAY: ' + JSON.stringify(j)?.slice(0, 200))
  return Array.isArray(j) ? j : []
}

async function albumSongs(albumId) {
  const url = 'https://www.ostmusic.org/index.php?option=com_muscol&task=get_album_songs&id=' + albumId
  const j = await curlJson(url)
  return Array.isArray(j) ? j : []
}

/** выбираем лучший альбом под фильм: совпадение года важнее, потом num_songs */
function pickAlbum(candidates, movie) {
  const year = parseInt(movie.year, 10)
  const scored = candidates
    .filter(a => parseInt(a.num_songs, 10) >= 3)
    .map(a => {
      const ay = parseInt(a.year, 10)
      let score = 0
      if (ay === year) score += 10
      else if (Math.abs(ay - year) === 1) score += 4
      const name = (a.name || '').toLowerCase()
      const ru = movie.title.toLowerCase().split(':')[0].trim()
      const en = (movie.originalTitle || '').toLowerCase().split(':')[0].trim()
      if (name.includes(ru)) score += 6
      if (en && name.includes(en)) score += 6
      score += Math.min(parseInt(a.num_songs, 10), 20) / 20
      return { album: a, score }
    })
    .sort((x, y) => y.score - x.score)
  return scored.length && scored[0].score >= 8 ? scored[0].album : null
}

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

// ---------- сборка ----------
async function main() {
  const raw = execSync(
    `docker exec -i marvel-db-1 psql -U marvel -d marvel -t -A -F#`,
    { input: "select m.slug, m.title, coalesce(m.original_title,''), extract(year from m.release_date)::int, s.id\n" +
      "from movies m join soundtracks s on s.movie_id = m.id order by m.id;",
      encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 })
  const movies = raw.trim().split('\n').filter(Boolean).map(line => {
    const [slug, title, originalTitle, year, soundtrackId] = line.replace(/\r$/, '').split('#')
    return { slug, title, originalTitle, year, soundtrackId }
  })
  console.log(`фильмов со саундтреками: ${movies.length}`)

  const done = []      // { movie, album, tracks: [{name, seconds, url}] }
  const failed = []    // { movie, reason }
  let n = 0

  for (const movie of movies) {
    n++
    let album = pickAlbum(await searchAlbums(movie.title), movie)
    if (!album && movie.originalTitle) album = pickAlbum(await searchAlbums(movie.originalTitle), movie)

    if (!album) { failed.push({ movie, reason: 'альбом не найден' }); continue }

    const songs = (await albumSongs(album.id))
      .filter(s => s.file && s.name)
      .slice(0, TRACKS_PER_MOVIE)

    const tracks = []
    for (const s of songs) {
      const url = encodeURI(s.file)
      if (await mp3Ok(url)) tracks.push({ name: s.name.trim(), seconds: parseInt(s.length, 10) || null, url, artist: (s.artist_name || '').trim() })
      await sleep(120)
    }

    if (tracks.length < 3) { failed.push({ movie, reason: `в альбоме «${album.name}» мало проверенных треков (${tracks.length})` }); continue }
    done.push({ movie, album, tracks })
    console.log(`[${n}/${movies.length}] ${movie.slug}: «${album.name}» (${album.year}, ${album.artist_name}) — ${tracks.length} треков`)
  }

  console.log(`\nсобрано: ${done.length}, без альбома/треков: ${failed.length}`)
  for (const f of failed) console.log(`  [-] ${f.movie.slug} (${f.movie.title}): ${f.reason}`)

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- V16: реальные трек-листы саундтреков с ostmusic.org — на каждый фильм 5-6`)
  lines.push(`-- треков с реальными названиями и длительностями, аудио — прямые mp3 сайта`)
  lines.push(`-- (external URL, GET /api/media/{id}/content отдаёт 302, плеер проигрывает`)
  lines.push(`-- целиком). Фильмы без альбома на сайте оставили прежние треки.`)
  lines.push(`-- Сгенерировано скриптом scripts/rebuild-soundtracks.mjs.`)
  lines.push(`-- ============================================================================`)
  lines.push(``)
  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const seen = new Set()
  const mediaRows = []
  for (const t of done.flatMap(d => d.tracks)) {
    if (!seen.has(t.url)) { seen.add(t.url); mediaRows.push(`    ('external', ${q(t.url)}, 'audio/mpeg', 0)`) }
  }
  lines.push(mediaRows.join(',\n') + '\non conflict (bucket, object_key) do nothing;')
  lines.push(``)

  for (const d of done) {
    lines.push(`-- ${d.movie.slug}: ${d.album.name} (${d.album.year}, ${d.album.artist_name})`)
    lines.push(`delete from tracks where soundtrack_id = ${d.movie.soundtrackId};`)
    lines.push(`insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)`)
    lines.push(`select ${d.movie.soundtrackId}, t.title, t.num, t.secs, t.artist, mo.id`)
    lines.push(`from (values`)
    lines.push(d.tracks.map((t, i) => `    (${q(t.name)}, ${i + 1}, ${t.seconds ?? 'null'}, ${q(t.artist || null)}, ${q(t.url)})`)
      .join(',\n'))
    lines.push(`) as t(title, num, secs, artist, url)`)
    lines.push(`join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';`)
    lines.push(``)
  }

  // чистим аудио, которые больше нигде не используются (старые commons-заглушки)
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
