// Находит фото на EN Wikipedia для людей/персонажей без изображений и
// генерирует миграцию V12__fill_missing_photos.sql (external URL, как V8).
//   node scripts/fill-missing-photos.mjs
//
// Источники URL:
//   1) action=query&prop=pageimages батчами (быстро; НЕ отдаёт non-free en-wiki файлы);
//   2) REST summary по одной статье (отдаёт и non-free, как в V8) — для остальных.
// Проверку скачиванием не делаем: Wikimedia троттлит ботоподобные запросы,
// файлы всё равно качает браузер пользователя через 302.
import fs from 'node:fs'
import path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V12__fill_missing_photos.sql')

const BROWSER_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// ---------- кто без фото: slug -> точная статья EN Wikipedia ----------
const PEOPLE = {
  'alan-taylor': 'Alan Taylor (director)',
  'angelina-jolie': 'Angelina Jolie',
  'anna-boden': 'Anna Boden',
  'awkwafina': 'Awkwafina',
  'ben-mendelsohn': 'Ben Mendelsohn',
  'bradley-cooper': 'Bradley Cooper',
  'craig-armstrong': 'Craig Armstrong (composer)',
  'chloe-zhao': 'Chloé Zhao',
  'danny-ramirez': 'Danny Ramirez',
  'david-harbour': 'David Harbour',
  'destin-daniel-cretton': 'Destin Daniel Cretton',
  'ebon-moss-bachrach': 'Ebon Moss-Bachrach',
  'emily-vancamp': 'Emily VanCamp',
  'gemma-chan': 'Gemma Chan',
  'harrison-ford': 'Harrison Ford',
  'henry-jackman': 'Henry Jackman',
  'jacob-batalon': 'Jacob Batalon',
  'jake-gyllenhaal': 'Jake Gyllenhaal',
  'jake-schreier': 'Jake Schreier',
  'john-debney': 'John Debney',
  'john-murphy': 'John Murphy (composer)',
  'joseph-quinn': 'Joseph Quinn',
  'julius-onah': 'Julius Onah',
  'kit-harington': 'Kit Harington',
  'lashana-lynch': 'Lashana Lynch',
  'lorne-balfe': 'Lorne Balfe',
  'marisa-tomei': 'Marisa Tomei',
  'mark-mothersbaugh': 'Mark Mothersbaugh',
  'matt-shakman': 'Matt Shakman',
  'michael-keaton': 'Michael Keaton',
  'nia-dacosta': 'Nia DaCosta',
  'paul-bettany': 'Paul Bettany',
  'richard-madden': 'Richard Madden',
  'robert-redford': 'Robert Redford',
  'ryan-fleck': 'Ryan Fleck',
  'sadie-sink': 'Sadie Sink',
  'salma-hayek': 'Salma Hayek',
  'sam-raimi': 'Sam Raimi',
  'shawn-levy': 'Shawn Levy',
  'tilda-swinton': 'Tilda Swinton',
  'tony-leung': 'Tony Leung Chiu-wai',
  'vin-diesel': 'Vin Diesel',
  'wyatt-russell': 'Wyatt Russell',
}

const CHARACTERS = {
  'natasha-romanoff': 'Natasha Romanoff (Marvel Cinematic Universe)',
  // у MCU-статей FF нет фото — берём портреты из комикс-статей (en-wiki non-free PNG)
  'sue-storm': 'Invisible Woman',
  'johnny-storm': 'Human Torch',
  'ben-grimm': 'Thing (comics)',
}

// Commons-поиск по этим именам даёт чужие фото («грузовое судно Captain Henry
// Jackman», «гости Met Gala») — лучше совсем без фото, чем не тот человек
const NO_COMMONS_FALLBACK = new Set(['henry-jackman', 'danny-ramirez'])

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

/** Батч: canonical title -> URL фото. pilicense=any — нужны и non-free en-wiki файлы. */
async function batchImages(titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 20) {
    const chunk = titles.slice(i, i + 20)
    const url = 'https://en.wikipedia.org/w/api.php?action=query&format=json'
      + '&prop=pageimages&piprop=original|thumbnail&pithumbsize=800&redirects=1&pilicense=any'
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    const j = await curlJson(url)
    // редиректы: итоговое фото лежит под конечным названием — маппим обратно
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

/** REST summary отдаёт и non-free en-wiki изображения (как в генераторе V8). */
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

/** Фотографии с Wikimedia Commons (свободные фото событий) — последний шанс. */
async function commonsPhoto(name) {
  const url = 'https://commons.wikimedia.org/w/api.php?action=query&format=json'
    + '&generator=search&gsrsearch=' + encodeURIComponent(name + ' filetype:bitmap')
    + '&gsrlimit=8&gsrnamespace=6&prop=imageinfo&iiprop=url|mime'
  const j = await curlJson(url)
  const pages = Object.values(j?.query?.pages || {})
  for (const p of pages) {
    const info = p.imageinfo?.[0]
    if (info && info.mime === 'image/jpeg' && typeof info.url === 'string'
        && info.url.length <= 240 && !/logo|coat|flag|autograph|signature/i.test(p.title)) {
      return info.url
    }
  }
  return null
}

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

// ---------- сборка ----------
async function main() {
  const jobs = [
    ...Object.entries(PEOPLE).map(([slug, t]) => ({ kind: 'person', slug, title: t })),
    ...Object.entries(CHARACTERS).map(([slug, t]) => ({ kind: 'character', slug, title: t })),
  ]

  // 1. батч-запрос по всем статьям разом
  const byTitle = await batchImages(jobs.map(j => j.title))
  console.log(`батч-ответ: фото для ${byTitle.size}/${jobs.length} статей`)

  // 2. для остальных — REST summary, поиск статьи, затем Commons
  for (const job of jobs) {
    if (byTitle.has(job.title)) continue
    let img = await restImage(job.title)
    if (!img) {
      const alt = await searchTitle(job.title)
      if (alt && alt !== job.title) img = await restImage(alt)
    }
    if (!img && !NO_COMMONS_FALLBACK.has(job.slug)) img = await commonsPhoto(job.title.replace(/ \(.+\)$/, ''))
    if (img) byTitle.set(job.title, img)
    await sleep(1500)
  }

  // кеш между прогонами: троттлинг Wikimedia колбасит результаты,
  // поэтому каждый прогон только дополняет предыдущий
  const cacheFile = path.join(root, 'scripts/.photo-cache.json')
  const cache = fs.existsSync(cacheFile) ? JSON.parse(fs.readFileSync(cacheFile, 'utf8')) : {}

  // 3. собираем результат (URL из API уже авторитетные; проверка скачиванием
  //    только провоцирует 429 — браузер проверит их сам при показе)
  const found = new Map(Object.entries(cache))
  const misses = []
  for (const job of jobs) {
    const url = byTitle.get(job.title)
    // объекты длиннее 500 символов не бывают даже у длинных thumb-URL — мусор
    if (url && url.length <= 500) found.set(job.slug, url)
    else if (!found.has(job.slug)) misses.push(job.slug)
  }
  fs.writeFileSync(cacheFile, JSON.stringify(Object.fromEntries(found), null, 2), 'utf8')

  console.log(`\nнайдено фото: ${found.size}/${jobs.length}`)
  if (misses.length) console.log('  без фото остались: ' + misses.join(', '))

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- V12: фото для людей и персонажей, оставшихся без изображений`)
  lines.push(`-- (после V8/V9/V10 и чистки дубликатов-заглушек). EN Wikipedia, external URL —`)
  lines.push(`-- GET /api/media/{id}/content отдаёт 302, файлы качаются браузером из интернета.`)
  lines.push(`-- Сгенерировано скриптом scripts/fill-missing-photos.mjs (данные Wikipedia).`)
  lines.push(`-- ============================================================================`)
  lines.push(``)
  // thumb-URL Wikimedia длиннее varchar(255) — та же ловушка, что в V9–V11
  lines.push(`alter table media_objects alter column object_key type text;`)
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

  lines.push(`-- ---------- портреты людей ----------`)
  lines.push(`insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select p.id, mo.id, 'portrait', p.full_name, 1, true`)
  lines.push(`from (values`)
  lines.push(Object.keys(PEOPLE).filter(s => found.has(s))
    .map(s => `    (${q(s)}, ${q(found.get(s))})`).join(',\n'))
  lines.push(`) as v(person_slug, url)`)
  lines.push(`join people p on p.slug = v.person_slug`)
  lines.push(`join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'`)
  lines.push(`where not exists (select 1 from person_images pi where pi.person_id = p.id);`)
  lines.push(``)

  lines.push(`-- ---------- портреты персонажей ----------`)
  lines.push(`insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select c.id, mo.id, 'portrait', c.name, 1, true`)
  lines.push(`from (values`)
  lines.push(Object.keys(CHARACTERS).filter(s => found.has(s))
    .map(s => `    (${q(s)}, ${q(found.get(s))})`).join(',\n'))
  lines.push(`) as v(char_slug, url)`)
  lines.push(`join characters c on c.slug = v.char_slug`)
  lines.push(`join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'`)
  lines.push(`where not exists (select 1 from character_images ci where ci.character_id = c.id);`)

  fs.writeFileSync(outFile, lines.join('\n') + '\n', 'utf8')
  console.log('\nмиграция записана: ' + outFile)
}

main().catch(e => { console.error(e); process.exit(1) })
