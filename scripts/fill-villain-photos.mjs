// Фото для злодеев V22 и их актёров. Для злодея: EN-статья MCU; если её нет
// (редиректы на списки) — фото актёра из EN-статьи. Для актёров — EN-статья.
// Генерирует миграцию V23__villain_photos.sql.
//   node scripts/fill-villain-photos.mjs
import fs from 'node:fs'
import path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V23__villain_photos.sql')

const BROWSER_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// slug злодея -> [EN статья персонажа, slug актёра]
const VILLAINS = {
  'taskmaster': ['Taskmaster (Marvel Cinematic Universe)', 'olga-kurylenko'],
  'dreykov': ['Dreykov (Marvel Cinematic Universe)', 'ray-winstone'],
  'leader': ['Leader (Marvel Cinematic Universe)', 'tim-blake-nelson'],
  'zemo': ['Helmut Zemo (Marvel Cinematic Universe)', 'daniel-bruhl'],
  'yon-rogg': ['Yon-Rogg (Marvel Cinematic Universe)', 'jude-law'],
  'dormammu': ['Dormammu (Marvel Cinematic Universe)', 'benedict-cumberbatch'],
  'kro': ['Kro (Marvel Cinematic Universe)', 'bill-skarsgard'],
  'arishem': ['Arishem the Judge (Marvel Cinematic Universe)', 'david-kaye'],
  'ego': ['Ego (Marvel Cinematic Universe)', 'kurt-russell'],
  'high-evolutionary': ['High Evolutionary (Marvel Cinematic Universe)', 'chukwudi-iwuji'],
  'green-goblin': ['Green Goblin (Marvel Cinematic Universe)', 'willem-dafoe'],
  'doc-ock': ['Otto Octavius (Marvel Cinematic Universe)', 'alfred-molina'],
  'gorr': ['Gorr the God Butcher (Marvel Cinematic Universe)', 'christian-bale'],
}

// slug актёра -> EN имя статьи (для person_images)
const PERSONS = {
  'ray-winstone': 'Ray Winstone',
  'olga-kurylenko': 'Olga Kurylenko',
  'tim-blake-nelson': 'Tim Blake Nelson',
  'daniel-bruhl': 'Daniel Brühl',
  'jude-law': 'Jude Law',
  'kurt-russell': 'Kurt Russell',
  'chukwudi-iwuji': 'Chukwudi Iwuji',
  'willem-dafoe': 'Willem Dafoe',
  'alfred-molina': 'Alfred Molina',
  'christian-bale': 'Christian Bale',
  'bill-skarsgard': 'Bill Skarsgård',
  'david-kaye': 'David Kaye',
}

// ---------- сеть ----------
async function curlJson(url, attempt = 1) {
  try {
    const raw = execSync(`curl -s --max-time 20 -A "${BROWSER_UA}" "${url}"`,
      { encoding: 'utf8', maxBuffer: 30 * 1024 * 1024 })
    return JSON.parse(raw)
  } catch {
    if (attempt < 3) { await sleep(1500 * attempt); return curlJson(url, attempt + 1) }
    return null
  }
}

async function batchImages(titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 20) {
    const chunk = titles.slice(i, i + 20)
    const url = 'https://en.wikipedia.org/w/api.php?action=query&format=json'
      + '&prop=pageimages&piprop=original|thumbnail&pithumbsize=800&redirects=1&pilicense=any'
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    const j = await curlJson(url)
    for (const r of j?.query?.redirects || []) {
      const target = out.get(r.to)
      if (target) out.set(r.from, target)
    }
    for (const p of Object.values(j?.query?.pages || {})) {
      const pick = (img) => (img?.source && !/\.(svg|tif|tiff|gif)(\?|$)/i.test(img.source)) ? img.source : null
      const src = pick(p.thumbnail) || pick(p.original)
      if (src) out.set(p.title, src)
    }
    await sleep(800)
  }
  return out
}

async function restImage(title) {
  const url = 'https://en.wikipedia.org/api/rest_v1/page/summary/' + encodeURIComponent(title)
  const j = await curlJson(url)
  if (!j || j.type === 'disambiguation') return null
  const pick = (img) => (img?.source && !/\.(svg|tif|tiff|gif)(\?|$)/i.test(img.source)) ? img.source : null
  return pick(j.thumbnail) || pick(j.originalimage)
}

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

function personPhotoFromDb(slug) {
  try {
    const out = execSync(
      `docker exec -i marvel-db-1 psql -U marvel -d marvel -t -A`,
      { input: `select mo.object_key from person_images pi join media_objects mo on mo.id = pi.media_object_id join people p on p.id = pi.person_id where p.slug = '${slug}' limit 1;`,
        encoding: 'utf8' })
    return out.trim() || null
  } catch {
    return null
  }
}

function mimeOf(url) {
  const u = url.toLowerCase().split('?')[0]
  if (u.endsWith('.png')) return 'image/png'
  if (u.endsWith('.webp')) return 'image/webp'
  return 'image/jpeg'
}

// ---------- сборка ----------
async function main() {
  const byTitle = await batchImages([
    ...Object.values(VILLAINS).map(([t]) => t),
    ...Object.values(PERSONS),
  ])
  console.log(`батч-ответ: фото для ${byTitle.size} статей`)

  // фото актёров (REST-fallback для непопавших)
  const personPhotos = new Map()
  for (const [slug, title] of Object.entries(PERSONS)) {
    let url = byTitle.get(title)
    if (!url) url = await restImage(title)
    if (url && url.length <= 500) personPhotos.set(slug, url)
    else console.log('  [-] актёр ' + slug + ': фото не найдено')
    await sleep(1200)
  }
  console.log(`актёров с фото: ${personPhotos.size}/${Object.keys(PERSONS).length}`)

  // фото злодеев: статья MCU -> фото актёра (из этой выборки или из БД)
  const charPhotos = new Map()
  const misses = []
  for (const [slug, [title, actorSlug]] of Object.entries(VILLAINS)) {
    let url = byTitle.get(title)
    if (!url) url = await restImage(title)
    if (!url) url = personPhotos.get(actorSlug) || personPhotoFromDb(actorSlug) || null
    if (url && url.length <= 500 && !/nocookie/i.test(url)) charPhotos.set(slug, url)
    else misses.push(slug)
    await sleep(1200)
  }
  // Арисхем: MCU-статья — редирект на список; берём арт из комикс-статьи
  if (!charPhotos.has('arishem')) {
    const comic = await restImage('Arishem the Judge')
    if (comic && comic.length <= 500 && !/nocookie/i.test(comic)) {
      charPhotos.set('arishem', comic)
      misses.splice(misses.indexOf('arishem'), 1)
    }
  }
  console.log(`\nзлодеев с фото: ${charPhotos.size}/${Object.keys(VILLAINS).length}`)
  if (misses.length) console.log('  БЕЗ ФОТО ОСТАЛИСЬ: ' + misses.join(', ') + '  <- сообщить пользователю')

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- V23: фото злодеев V22 (13 персонажей) и их актёров (12 человек).`)
  lines.push(`-- Источники: EN-статьи Wikipedia; для злодеев без собственной статьи —`)
  lines.push(`-- портрет актёра. Сгенерировано scripts/fill-villain-photos.mjs.`)
  lines.push(`-- ============================================================================`)
  lines.push(``)
  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const seen = new Set()
  const rows = []
  for (const url of [...charPhotos.values(), ...personPhotos.values()]) {
    if (!seen.has(url)) { seen.add(url); rows.push(`    ('external', ${q(url)}, ${q(mimeOf(url))}, 0)`) }
  }
  lines.push(rows.join(',\n') + '\non conflict (bucket, object_key) do nothing;')
  lines.push(``)
  lines.push(`insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select c.id, mo.id, 'portrait', c.name, 1, true`)
  lines.push(`from (values`)
  lines.push([...charPhotos.keys()].map(s => `    (${q(s)}, ${q(charPhotos.get(s))})`).join(',\n'))
  lines.push(`) as v(char_slug, url)`)
  lines.push(`join characters c on c.slug = v.char_slug`)
  lines.push(`join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'`)
  lines.push(`where not exists (select 1 from character_images ci where ci.character_id = c.id);`)
  lines.push(``)
  lines.push(`insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select p.id, mo.id, 'portrait', p.full_name, 1, true`)
  lines.push(`from (values`)
  lines.push([...personPhotos.keys()].map(s => `    (${q(s)}, ${q(personPhotos.get(s))})`).join(',\n'))
  lines.push(`) as v(person_slug, url)`)
  lines.push(`join people p on p.slug = v.person_slug`)
  lines.push(`join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'`)
  lines.push(`where not exists (select 1 from person_images pi where pi.person_id = p.id);`)

  fs.writeFileSync(outFile, lines.join('\n') + '\n', 'utf8')
  console.log('\nмиграция записана: ' + outFile)
}

main().catch(e => { console.error(e); process.exit(1) })
