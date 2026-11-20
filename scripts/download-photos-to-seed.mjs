// Скачивает фото ИЗ MinIO в папку seed-photos/ (файлы уже в бакете).
// Недостающие — пытается найти по Wikipedia (только для оставшихся ~14).
//   node scripts/download-photos-to-seed.mjs
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const API = 'http://127.0.0.1:8080/api'
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const seedDir = path.join(root, 'seed-photos')
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

async function savePhoto(entityId, kind, filepath, slug) {
  const apiPath = kind === 'movie' ? `/movies/${entityId}/images` : kind === 'character' ? `/characters/${entityId}/images` : `/people/${entityId}/images`
  const imgs = await fetch(API + apiPath).then(r => r.ok ? r.json() : [])
  const primary = imgs.find(i => i.primary) || imgs[0]
  if (!primary) return false

  // content endpoint работает для обоих типов (external 302 и MinIO stream)
  const r = await fetch(`${API}/media/${primary.mediaObjectId}/content`)
  if (!r.ok) return false
  const buf = Buffer.from(await r.arrayBuffer())
  if (buf.length < 500) return false
  fs.writeFileSync(filepath, buf)
  return true
}

async function main() {
  const movies = await fetch(API + '/movies').then(r => r.json())
  const characters = await fetch(API + '/characters').then(r => r.json())
  const people = await fetch(API + '/people').then(r => r.json())

  // --- фильмы ---
  fs.mkdirSync(path.join(seedDir, 'movies'), { recursive: true })
  let ok = 0
  for (const m of movies) {
    const file = path.join(seedDir, 'movies', m.slug + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    const got = await savePhoto(m.id, 'movie', file, m.slug)
    if (got) { ok++; console.log(`[+] movies/${m.slug}.jpg`) }
    else console.log(`  [-] movies/${m.slug}`)
  }
  console.log(`фильмы: ${ok}/${movies.length}`)

  // --- персонажи ---
  fs.mkdirSync(path.join(seedDir, 'characters'), { recursive: true })
  ok = 0
  for (const c of characters) {
    const file = path.join(seedDir, 'characters', c.slug + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    const got = await savePhoto(c.id, 'character', file, c.slug)
    if (got) { ok++; console.log(`[+] characters/${c.slug}.jpg`) }
    else console.log(`  [-] characters/${c.slug} — нет фото`)
  }
  console.log(`персонажи: ${ok}/${characters.length}`)

  // --- люди ---
  fs.mkdirSync(path.join(seedDir, 'people'), { recursive: true })
  ok = 0
  for (const p of people) {
    const file = path.join(seedDir, 'people', p.slug + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    const got = await savePhoto(p.id, 'person', file, p.slug)
    if (got) { ok++; console.log(`[+] people/${p.slug}.jpg`) }
    else console.log(`  [-] people/${p.slug} — нет фото`)
  }
  console.log(`люди: ${ok}/${people.length}`)

  // --- обложки саундтреков ---
  fs.mkdirSync(path.join(seedDir, 'covers'), { recursive: true })
  const moviesById = Object.fromEntries(movies.map(m => [m.id, m]))
  const soundtracks = await fetch(API + '/soundtracks').then(r => r.json())
  ok = 0
  for (const st of soundtracks) {
    if (!st.coverMediaId) continue
    const movie = moviesById[st.movieId]
    const file = path.join(seedDir, 'covers', (movie?.slug || 'st-' + st.id) + '.jpg')
    if (fs.existsSync(file) && fs.statSync(file).size > 500) { ok++; continue }
    const meta = await fetch(`${API}/media/${st.coverMediaId}`).then(r => r.json())
    if (meta.bucket !== 'marvel-photos') continue
    const buf = Buffer.from(await (await fetch(`${API}/media/${st.coverMediaId}/content`)).arrayBuffer())
    if (buf.length < 500) continue
    fs.writeFileSync(file, buf)
    ok++
    console.log(`[+] covers/${movie?.slug}.jpg`)
  }
  console.log(`обложки: ${ok}/${soundtracks.length}`)

  const totalFiles = ['movies', 'characters', 'people', 'covers'].reduce((sum, d) => {
    const dir = path.join(seedDir, d)
    return sum + (fs.existsSync(dir) ? fs.readdirSync(dir).length : 0)
  }, 0)
  console.log(`\nИТОГО файлов в seed-photos/: ${totalFiles}`)
}

main().catch(e => { console.error(e); process.exit(1) })
