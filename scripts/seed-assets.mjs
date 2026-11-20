// Заливает постеры/портреты/обложки и аудио треков в MinIO через API бекенда.
// Запуск: node backend/scripts/seed-assets.mjs [baseUrl]
// Идемпотентен: сущности с уже прикреплёнными файлами пропускаются.
import fs from 'node:fs'
import path from 'node:path'
import zlib from 'node:zlib'
import os from 'node:os'
import { fileURLToPath } from 'node:url'

const API = (process.argv[2] || 'http://127.0.0.1:8080') + '/api'
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'marvel-assets-'))

// ---------- генераторы ----------
function crc32(buf) {
  crc32.table ||= (() => {
    const t = []
    for (let n = 0; n < 256; n++) {
      let c = n
      for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1
      t[n] = c >>> 0
    }
    return t
  })()
  let c = 0xffffffff
  for (const b of buf) c = crc32.table[(c ^ b) & 0xff] ^ (c >>> 8)
  return (c ^ 0xffffffff) >>> 0
}

function chunk(type, data) {
  const len = Buffer.alloc(4)
  len.writeUInt32BE(data.length)
  const body = Buffer.concat([Buffer.from(type, 'ascii'), data])
  const crc = Buffer.alloc(4)
  crc.writeUInt32BE(crc32(body))
  return Buffer.concat([len, body, crc])
}

function png(width, height, [r, g, b], [ar, ag, ab]) {
  const ihdr = Buffer.alloc(13)
  ihdr.writeUInt32BE(width, 0)
  ihdr.writeUInt32BE(height, 4)
  ihdr[8] = 8
  ihdr[9] = 2
  const rows = []
  for (let y = 0; y < height; y++) {
    const row = Buffer.alloc(1 + width * 3)
    const t = y / (height - 1)
    const rr = Math.round(r + (ar - r) * t)
    const gg = Math.round(g + (ag - g) * t)
    const bb = Math.round(b + (ab - b) * t)
    for (let x = 0; x < width; x++) {
      row[1 + x * 3] = rr
      row[2 + x * 3] = gg
      row[3 + x * 3] = bb
    }
    rows.push(row)
  }
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(Buffer.concat(rows))),
    chunk('IEND', Buffer.alloc(0)),
  ])
}

function wav(seconds) {
  const rate = 8000
  const samples = Math.floor(rate * seconds)
  const buf = Buffer.alloc(44 + samples * 2)
  buf.write('RIFF', 0)
  buf.writeUInt32LE(36 + samples * 2, 4)
  buf.write('WAVEfmt ', 8)
  buf.writeUInt32LE(16, 16)
  buf.writeUInt16LE(1, 20)
  buf.writeUInt16LE(1, 22)
  buf.writeUInt32LE(rate, 24)
  buf.writeUInt32LE(rate * 2, 28)
  buf.writeUInt16LE(2, 32)
  buf.writeUInt16LE(16, 34)
  buf.write('data', 36)
  buf.writeUInt32LE(samples * 2, 40)
  for (let i = 0; i < samples; i++) {
    const t = i / rate
    const v = Math.round(Math.sin(2 * Math.PI * 330 * t) * 12000 * (0.6 + 0.4 * Math.sin(2 * Math.PI * 1.5 * t)))
    buf.writeInt16LE(v, 44 + i * 2)
  }
  return buf
}

// ---------- API ----------
const login = await fetch(`${API}/auth/login`, {
  method: 'POST', headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ login: 'admin', password: 'admin' })
}).then(r => r.json())
const auth = { Authorization: `Bearer ${login.token}` }

async function multipart(method, endpoint, request, file, mime) {
  const form = new FormData()
  form.append('request', new Blob([JSON.stringify(request)], { type: 'application/json' }))
  if (file) form.append('file', new Blob([file], { type: mime }), file.name)
  const r = await fetch(API + endpoint, { method, headers: auth, body: form })
  if (!r.ok && r.status !== 409) throw new Error(`${method} ${endpoint}: ${r.status} ${await r.text()}`)
  return r.status
}

const movies = await fetch(`${API}/movies`).then(r => r.json())
const characters = await fetch(`${API}/characters`).then(r => r.json())
const people = await fetch(`${API}/people`).then(r => r.json())
const soundtracks = await fetch(`${API}/soundtracks`).then(r => r.json())

// цвета постеров: у каждого фильма своя палитра (базовый -> акцент)
const MOVIE_COLORS = {
  'iron-man': [[178, 34, 34], [226, 54, 54]],
  'the-incredible-hulk': [[24, 90, 50], [74, 222, 128]],
  'iron-man-2': [[150, 60, 10], [240, 150, 60]],
  'thor': [[40, 60, 140], [110, 150, 240]],
  'captain-america-first-avenger': [[30, 60, 130], [80, 140, 230]],
  'the-avengers': [[30, 40, 90], [110, 140, 240]],
  'iron-man-3': [[160, 40, 20], [240, 120, 80]],
  'thor-the-dark-world': [[60, 30, 90], [150, 100, 220]],
  'captain-america-the-winter-soldier': [[25, 45, 70], [140, 170, 200]],
  'guardians-of-the-galaxy': [[80, 30, 110], [220, 120, 200]],
  'avengers-age-of-ultron': [[60, 60, 60], [220, 120, 60]],
  'ant-man': [[110, 30, 30], [230, 90, 90]],
  'captain-america-civil-war': [[60, 30, 30], [150, 160, 220]],
  'doctor-strange': [[100, 20, 80], [240, 130, 60]],
  'guardians-of-the-galaxy-vol-2': [[90, 40, 100], [240, 160, 90]],
  'spider-man-homecoming': [[160, 20, 20], [230, 180, 40]],
  'thor-ragnarok': [[120, 30, 90], [90, 200, 220]],
  'black-panther': [[50, 30, 90], [160, 110, 220]],
  'avengers-infinity-war': [[30, 30, 60], [140, 120, 220]],
  'ant-man-and-the-wasp': [[120, 30, 90], [240, 180, 90]],
  'captain-marvel': [[40, 50, 110], [230, 170, 60]],
  'avengers-endgame': [[25, 25, 45], [200, 160, 80]],
  'spider-man-far-from-home': [[140, 30, 90], [80, 190, 230]],
}
const CHARACTER_COLORS = {
  'tony-stark': [[190, 30, 30], [255, 130, 130]],
  'steve-rogers': [[30, 60, 170], [130, 170, 255]],
  'natasha-romanoff': [[120, 20, 20], [235, 90, 90]],
  'thor-odinson': [[50, 70, 160], [160, 190, 255]],
  'bruce-banner': [[30, 110, 60], [110, 230, 160]],
  'clint-barton': [[90, 70, 30], [220, 190, 110]],
  'loki': [[30, 80, 90], [110, 210, 220]],
  'nick-fury': [[50, 50, 55], [150, 150, 160]],
  'pepper-potts': [[170, 90, 90], [250, 190, 190]],
  'james-rhodes': [[70, 60, 90], [170, 160, 210]],
  'peter-parker': [[170, 25, 25], [240, 90, 90]],
  'stephen-strange': [[80, 30, 120], [180, 120, 240]],
  'wanda-maximoff': [[130, 20, 60], [240, 100, 160]],
  'vision': [[120, 60, 20], [240, 160, 90]],
  'sam-wilson': [[60, 70, 120], [150, 170, 230]],
  'bucky-barnes': [[50, 55, 65], [160, 170, 185]],
  'tchalla': [[70, 45, 110], [170, 130, 240]],
  'shuri': [[80, 50, 120], [200, 160, 250]],
  'carol-danvers': [[40, 70, 140], [150, 200, 250]],
  'peter-quill': [[90, 45, 100], [220, 150, 210]],
  'gamora': [[25, 100, 70], [90, 220, 160]],
  'drax': [[100, 40, 40], [210, 140, 130]],
  'rocket': [[110, 70, 40], [230, 180, 120]],
  'groot': [[70, 55, 30], [180, 160, 100]],
  'scott-lang': [[130, 30, 40], [240, 120, 120]],
  'hope-van-dyne': [[140, 90, 30], [250, 200, 110]],
  'thanos': [[60, 80, 80], [170, 200, 195]],
}
const PEOPLE_COLORS = {
  'robert-downey-jr': [[170, 40, 40], [240, 140, 140]],
  'chris-evans': [[40, 70, 150], [140, 180, 250]],
  'scarlett-johansson': [[150, 30, 50], [240, 130, 150]],
  'chris-hemsworth': [[50, 80, 140], [150, 190, 250]],
  'mark-ruffalo': [[40, 100, 70], [130, 220, 170]],
  'tom-hiddleston': [[40, 40, 100], [140, 140, 230]],
  'samuel-l-jackson': [[45, 45, 60], [150, 150, 170]],
  'tom-holland': [[160, 30, 30], [245, 110, 110]],
  'benedict-cumberbatch': [[90, 30, 120], [200, 140, 250]],
  'chadwick-boseman': [[60, 40, 110], [170, 140, 240]],
  'brie-larson': [[50, 80, 150], [160, 200, 250]],
  'chris-pratt': [[80, 50, 110], [210, 160, 230]],
  'josh-brolin': [[70, 90, 85], [180, 210, 200]],
}

let uploaded = 0, skipped = 0

// ---------- постеры фильмов ----------
for (const m of movies) {
  const primary = await fetch(`${API}/movies/${m.id}/images/primary?role=POSTER`, { headers: auth })
    .then(r => r.ok ? r.json() : null)
  if (primary) { skipped++; continue }
  const colors = MOVIE_COLORS[m.slug] || [[60, 60, 70], [200, 90, 90]]
  const pngBytes = png(300, 450, colors[0], colors[1])
  const status = await multipart('POST', '/movie-images',
    { movieId: m.id, role: 'POSTER', altText: m.title, sortOrder: 1, primary: true },
    pngBytes, 'image/png')
  uploaded++
  console.log(`poster ${m.slug} -> ${status}`)
}

// ---------- портреты персонажей ----------
for (const c of characters) {
  const primary = await fetch(`${API}/characters/${c.id}/images/primary`, { headers: auth })
    .then(r => r.ok ? r.json() : null)
  if (primary) { skipped++; continue }
  const colors = CHARACTER_COLORS[c.slug] || [[70, 70, 80], [210, 120, 120]]
  const pngBytes = png(300, 300, colors[0], colors[1])
  await multipart('POST', '/character-images',
    { characterId: c.id, role: 'PORTRAIT', altText: c.name, sortOrder: 1, primary: true },
    pngBytes, 'image/png')
  uploaded++
}

// ---------- портреты ключевых актёров ----------
for (const p of people) {
  const colors = PEOPLE_COLORS[p.slug]
  if (!colors) continue // не у всех актёров есть портрет
  const primary = await fetch(`${API}/people/${p.id}/images/primary`, { headers: auth })
    .then(r => r.ok ? r.json() : null)
  if (primary) { skipped++; continue }
  const pngBytes = png(300, 300, colors[0], colors[1])
  await multipart('POST', '/person-images',
    { personId: p.id, role: 'PORTRAIT', altText: p.fullName, sortOrder: 1, primary: true },
    pngBytes, 'image/png')
  uploaded++
}

// ---------- обложки саундтреков и аудио треков ----------
for (const st of soundtracks) {
  const movie = movies.find(m => m.id === st.movieId)
  if (!st.coverMediaId) {
    const colors = MOVIE_COLORS[movie?.slug] || [[40, 40, 50], [226, 54, 54]]
    await multipart('PUT', `/soundtracks/${st.id}`,
      { movieId: st.movieId, title: st.title, composerId: st.composerId, releaseDate: st.releaseDate },
      png(400, 400, colors[0], colors[1]), 'image/png')
    uploaded++
  }
  const tracks = await fetch(`${API}/soundtracks/${st.id}/tracks`).then(r => r.json())
  let n = 1
  for (const t of tracks) {
    if (t.audioMediaId) { skipped++; n++; continue }
    await multipart('PUT', `/tracks/${t.id}`,
      { soundtrackId: st.id, title: t.title, trackNumber: t.trackNumber, durationSeconds: t.durationSeconds, artistName: t.artistName },
      wav(3 + (n % 3)), 'audio/wav')
    uploaded++
    n++
  }
}

console.log(`DONE: uploaded=${uploaded}, skipped(already attached)=${skipped}`)
fs.rmSync(tmp, { recursive: true, force: true })
