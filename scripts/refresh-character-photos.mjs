// Заменяет фото персонажей с мёртвых Fandom-CDN ссылок (static.wikia.nocookie.net —
// не открываются из этой сети, карточки чёрные) на портреты из EN-статей Wikipedia.
// Генерирует миграцию V15__refresh_character_photos.sql (update links + orphan cleanup).
//   node scripts/refresh-character-photos.mjs
import fs from 'node:fs'
import path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V15__refresh_character_photos.sql')

const BROWSER_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// ---------- персонажи с мёртвыми Fandom-ссылками: slug -> статья EN Wikipedia.
// НЕ включены те, чьи EN-статьи — редиректы на списки/чужие статьи (Корг,
// Даррен Кросс, Валькирия, Хеймдалль, Луис, Один, Рамонда): для них ниже —
// портреты актёров из person_images.
const TARGETS = {
  'alexander-pierce': 'Alexander Pierce (Marvel Cinematic Universe)',
  'america-chavez': 'America Chavez (Marvel Cinematic Universe)',
  'ancient-one': 'Ancient One (Marvel Cinematic Universe)',
  'betty-ross': 'Betty Ross (Marvel Cinematic Universe)',
  'cassandra-nova': 'Cassandra Nova (Marvel Cinematic Universe)',
  'cassie-lang': 'Cassie Lang (Marvel Cinematic Universe)',
  'dar-benn': 'Dar-Benn (Marvel Cinematic Universe)',
  'deadpool': 'Wade Wilson (Marvel Cinematic Universe)',
  'emil-blonsky': 'Emil Blonsky (Marvel Cinematic Universe)',
  'erik-killmonger': 'Erik Killmonger (Marvel Cinematic Universe)',
  'galactus': 'Galactus (Marvel Cinematic Universe)',
  'hank-pym': 'Hank Pym (Marvel Cinematic Universe)',
  'ivan-vanko': 'Ivan Vanko (Marvel Cinematic Universe)',
  'jane-foster': 'Jane Foster (Marvel Cinematic Universe)',
  'janet-van-dyne': 'Janet van Dyne (Marvel Cinematic Universe)',
  'kamala-khan': 'Kamala Khan (Marvel Cinematic Universe)',
  'maria-hill': 'Maria Hill (Marvel Cinematic Universe)',
  'monica-rambo': 'Monica Rambeau (Marvel Cinematic Universe)',
  'nakia': 'Nakia (Marvel Cinematic Universe)',
  'nebula': 'Nebula (Marvel Cinematic Universe)',
  'okoye': 'Okoye (Marvel Cinematic Universe)',
  'peggy-carter': 'Peggy Carter (Marvel Cinematic Universe)',
  'red-guardian': 'Red Guardian (Marvel Cinematic Universe)',
  'red-skull': 'Red Skull (Marvel Cinematic Universe)',
  'ronan': 'Ronan the Accuser (Marvel Cinematic Universe)',
  'shalla-bal': 'Shalla-Bal (Marvel Cinematic Universe)',
  'ultron': 'Ultron (Marvel Cinematic Universe)',
  'wolverine': 'Wolverine (Marvel Cinematic Universe)',
  'yondu': 'Yondu Udonta (Marvel Cinematic Universe)',
}

// ---------- вместо Wikipedia: портрет актёра из person_images ----------
// (иначе поиск по имени в статье даёт чужие картинки: логотип Korg, осу вместо
// Даррена Кросса, рунический камень вместо Валькирии, картины мифологических
// богов вместо Хеймдалля и Одина, цветок Ramonda вместо Рамонды)
const ACTOR_FALLBACK = [
  ['cassandra-nova', 'emma-corrin'],
  ['dar-benn', 'zawe-ashton'],
  ['ivan-vanko', 'mickey-rourke'],
  ['justin-hammer', 'sam-rockwell'],
  ['namor', 'tenoch-huerta'],
  ['korg', 'taika-waititi'],
  ['darren-cross', 'corey-stoll'],
  ['valkyrie', 'tessa-thompson'],
  ['heimdall', 'idris-elba'],
  ['odin', 'anthony-hopkins'],
  ['ramonda', 'angela-bassett'],
]

// Луис: Майкла Пеньи нет в people — фото достаём из EN Wikipedia напрямую
const DIRECT_URLS = [
  ['luis', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Michael_Pe%C3%B1a-4389.jpg/960px-Michael_Pe%C3%B1a-4389.jpg'],
]

// ---------- сеть (curl с браузерным UA: без него Wikimedia отдаёт 429) ----------
async function curlJson(url, attempt = 1) {
  try {
    const raw = execSync(`curl -s --max-time 20 -A "${BROWSER_UA}" "${url}"`,
      { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 })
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

async function searchTitle(query) {
  const j = await curlJson('https://en.wikipedia.org/w/api.php?action=query&format=json'
    + '&list=search&srsearch=' + encodeURIComponent(query) + '&srlimit=1&srnamespace=0')
  return j?.query?.search?.[0]?.title || null
}

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

// ---------- сборка ----------
async function main() {
  const jobs = Object.entries(TARGETS).map(([slug, t]) => ({ slug, title: t }))

  const byTitle = await batchImages(jobs.map(j => j.title))
  console.log(`батч-ответ: фото для ${byTitle.size}/${jobs.length} статей`)

  for (const job of jobs) {
    if (byTitle.has(job.title)) continue
    let img = await restImage(job.title)
    if (!img) {
      // точная MCU-статья может не существовать — ищем комикс-статью персонажа
      const alt = await searchTitle(job.title.replace(/ \(Marvel Cinematic Universe\)$/, ''))
      if (alt && alt !== job.title) img = await restImage(alt)
    }
    if (img) byTitle.set(job.title, img)
    await sleep(1500)
  }

  const cacheFile = path.join(root, 'scripts/.photo-cache.json')
  const cache = fs.existsSync(cacheFile) ? JSON.parse(fs.readFileSync(cacheFile, 'utf8')) : {}

  const found = new Map()
  const misses = []
  for (const job of jobs) {
    const url = byTitle.get(job.title)
    if (url && url.length <= 500 && !/nocookie\.net/i.test(url)) found.set(job.slug, url)
    else if (cache[job.slug] && !/nocookie\.net/i.test(cache[job.slug])) found.set(job.slug, cache[job.slug])
    else misses.push(job.slug)
  }
  fs.writeFileSync(cacheFile, JSON.stringify(Object.fromEntries([...Object.entries(cache), ...found]), null, 2), 'utf8')

  console.log(`\nнайдено фото: ${found.size}/${jobs.length}`)
  if (misses.length) console.log('  без замены (остаётся мёртвый URL): ' + misses.join(', '))

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- V15: заменяет фото персонажей с мёртвых Fandom-CDN ссылок (static.wikia.`)
  lines.push(`-- nocookie.net недоступен из этой сети — карточки чёрные) на портреты из`)
  lines.push(`-- EN-статей Wikipedia. Сгенерировано scripts/refresh-character-photos.mjs.`)
  lines.push(`-- ============================================================================`)
  lines.push(``)
  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const seen = new Set()
  const mediaRows = []
  const mimeOf = (url) => {
    const u = url.toLowerCase().split('?')[0]
    if (u.endsWith('.png')) return 'image/png'
    if (u.endsWith('.webp')) return 'image/webp'
    return 'image/jpeg'
  }
  for (const url of found.values()) {
    if (!seen.has(url)) { seen.add(url); mediaRows.push(`    ('external', ${q(url)}, ${q(mimeOf(url))}, 0)`) }
  }
  lines.push(mediaRows.join(',\n') + '\non conflict (bucket, object_key) do nothing;')
  lines.push(``)
  lines.push(`update character_images ci`)
  lines.push(`set media_object_id = mo.id`)
  lines.push(`from (values`)
  lines.push(Object.keys(TARGETS).filter(s => found.has(s))
    .map(s => `    (${q(s)}, ${q(found.get(s))})`).join(',\n'))
  lines.push(`) as v(char_slug, url), characters c, media_objects mo`)
  lines.push(`where ci.character_id = c.id`)
  lines.push(`  and c.slug = v.char_slug`)
  lines.push(`  and mo.object_key = v.url`)
  lines.push(`  and mo.bucket = 'external';`)
  lines.push(``)
  // у этих персонажей EN-статья — редирект на «Characters of the MCU»/чужую
  // статью без нужного фото; показываем портрет актёра из person_images (V12/V14)
  lines.push(`update character_images ci`)
  lines.push(`set media_object_id = pi.media_object_id`)
  lines.push(`from (values`)
  lines.push(ACTOR_FALLBACK.map(([c, p]) => `    (${q(c)}, ${q(p)})`).join(',\n'))
  lines.push(`) as v(char_slug, person_slug), characters c, people p, person_images pi`)
  lines.push(`where ci.character_id = c.id`)
  lines.push(`  and c.slug = v.char_slug`)
  lines.push(`  and p.slug = v.person_slug`)
  lines.push(`  and pi.person_id = p.id;`)
  lines.push(``)
  // персонажи без actors в people: прямые URL
  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  lines.push(DIRECT_URLS.map(([c, url]) => `    ('external', ${q(url)}, 'image/jpeg', 0)`).join(',\n'))
  lines.push(`on conflict (bucket, object_key) do nothing;`)
  lines.push(``)
  lines.push(`update character_images ci`)
  lines.push(`set media_object_id = mo.id`)
  lines.push(`from (values`)
  lines.push(DIRECT_URLS.map(([c, url]) => `    (${q(c)}, ${q(url)})`).join(',\n'))
  lines.push(`) as v(char_slug, url), characters c, media_objects mo`)
  lines.push(`where ci.character_id = c.id`)
  lines.push(`  and c.slug = v.char_slug`)
  lines.push(`  and mo.object_key = v.url`)
  lines.push(`  and mo.bucket = 'external';`)
  lines.push(``)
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
