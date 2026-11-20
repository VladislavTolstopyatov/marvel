// Скачивает все изображения через curl (надёжно) в папку seed-photos/.
//   node scripts/download-to-seed.mjs
import { execSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const API = 'http://127.0.0.1:8080/api'
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const seedDir = path.join(root, 'seed-photos')
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

function curlJson(url) {
  const raw = execSync(`curl -s --max-time 15 "${url}"`, { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 })
  return JSON.parse(raw)
}

function curlDownload(url, filepath) {
  execSync(`curl -sL --max-time 30 -o "${filepath}" "${url}"`, { encoding: 'utf8', timeout: 35000 })
  const stat = fs.statSync(filepath)
  if (stat.size < 500) throw new Error(`too small: ${stat.size}`)
}

function mkdirSafe(dir) { fs.mkdirSync(dir, { recursive: true }) }

async function main() {
  const movies = curlJson(API + '/movies')
  const characters = curlJson(API + '/characters')
  const people = curlJson(API + '/people')

  // --- фильмы ---
  mkdirSafe(path.join(seedDir, 'movies'))
  let ok = 0
  for (const m of movies) {
    const file = path.join(seedDir, 'movies', m.slug + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    try {
      const imgs = curlJson(`${API}/movies/${m.id}/images`)
      const poster = imgs.find(i => i.primary && i.role === 'POSTER') || imgs.find(i => i.role === 'POSTER') || imgs[0]
      if (!poster) continue
      curlDownload(`${API}/media/${poster.mediaObjectId}/content`, file)
      ok++; console.log(`[+] movies/${m.slug}.jpg`)
    } catch (e) { console.log(`  [-] movie ${m.slug}: ${e.message?.slice(0, 60)}`) }
    await sleep(100)
  }
  console.log(`фильмы: ${ok}/${movies.length}`)

  // --- персонажи ---
  mkdirSafe(path.join(seedDir, 'characters'))
  ok = 0
  for (const c of characters) {
    const file = path.join(seedDir, 'characters', c.slug + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    try {
      const imgs = curlJson(`${API}/characters/${c.id}/images`)
      const portrait = imgs.find(i => i.primary) || imgs[0]
      if (!portrait) { console.log(`  [-] ${c.slug} — нет фото в БД`); continue }
      curlDownload(`${API}/media/${portrait.mediaObjectId}/content`, file)
      ok++; console.log(`[+] characters/${c.slug}.jpg`)
    } catch (e) { console.log(`  [-] char ${c.slug}: ${e.message?.slice(0, 60)}`) }
    await sleep(100)
  }
  console.log(`персонажи: ${ok}/${characters.length}`)

  // --- люди ---
  mkdirSafe(path.join(seedDir, 'people'))
  ok = 0
  for (const p of people) {
    const file = path.join(seedDir, 'people', p.slug + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    try {
      const imgs = curlJson(`${API}/people/${p.id}/images`)
      const portrait = imgs.find(i => i.primary) || imgs[0]
      if (!portrait) { console.log(`  [-] ${p.slug} — нет фото в БД`); continue }
      curlDownload(`${API}/media/${portrait.mediaObjectId}/content`, file)
      ok++; console.log(`[+] people/${p.slug}.jpg`)
    } catch (e) { console.log(`  [-] people ${p.slug}: ${e.message?.slice(0, 60)}`) }
    await sleep(100)
  }
  console.log(`люди: ${ok}/${people.length}`)

  // --- обложки ---
  mkdirSafe(path.join(seedDir, 'covers'))
  const soundtracks = curlJson(API + '/soundtracks')
  const movieById = Object.fromEntries(movies.map(m => [m.id, m]))
  ok = 0
  for (const st of soundtracks) {
    if (!st.coverMediaId) continue
    const movie = movieById[st.movieId]
    const file = path.join(seedDir, 'covers', (movie?.slug || 'st-' + st.id) + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    try {
      curlDownload(`${API}/media/${st.coverMediaId}/content`, file)
      ok++; console.log(`[+] covers/${movie?.slug}.jpg`)
    } catch (e) { console.log(`  [-] cover ${st.id}: ${e.message?.slice(0, 60)}`) }
    await sleep(100)
  }
  console.log(`обложки: ${ok}/${soundtracks.length}`)

  const total = ['movies', 'characters', 'people', 'covers'].reduce((sum, d) => {
    const dir = path.join(seedDir, d)
    return sum + (fs.existsSync(dir) ? fs.readdirSync(dir).length : 0)
  }, 0)
  console.log(`\nИТОГО в seed-photos/: ${total} файлов`)
}

main().catch(e => { console.error(e); process.exit(1) })
