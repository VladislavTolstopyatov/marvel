// Обновляет портреты людей, у которых фото — фолбэк-дубликат (кадр Тони Старка
// из V8) или мусор из ru.wikipedia (здания, чужие люди). Находит фото их EN
// статей и генерирует миграцию V14__refresh_person_photos.sql (update links).
//   node scripts/refresh-person-photos.mjs
import fs from 'node:fs'
import path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V14__refresh_person_photos.sql')

const BROWSER_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// ---------- кого обновляем: slug -> точная статья EN Wikipedia ----------
const TARGETS = {
  // фолбэк-дубликаты V8 (все делят один кадр Тони Старка)
  'anthony-russo': 'Anthony Russo (filmmaker)',
  'joe-russo': 'Joe Russo (filmmaker)',
  'jon-watts': 'Jon Watts (filmmaker)',
  'ryan-coogler': 'Ryan Coogler',
  'taika-waititi': 'Taika Waititi',
  // мусорные фото из ru.wikipedia (joel-p-west удалён в V13 — фото нет нигде)
  'karen-gillan': 'Karen Gillan',
  'christophe-beck': 'Christophe Beck',
  'son-lux': 'Son Lux',
  'kate-shortland': 'Cate Shortland',
  // остальные ru.wiki-фото заменяем на каноничные из EN-статей
  'christopher-eccleston': 'Christopher Eccleston',
  'james-spader': 'James Spader',
  'mads-mikkelsen': 'Mads Mikkelsen',
  'winston-duke': 'Winston Duke',
  'dominique-thorne': 'Dominique Thorne',
  'zawe-ashton': 'Zawe Ashton',
  'emma-corrin': 'Emma Corrin',
  'hannah-john-kamen': 'Hannah John-Kamen',
  'lewis-pullman': 'Lewis Pullman',
  'lee-pace': 'Lee Pace',
  'michael-rooker': 'Michael Rooker',
  'pom-klementieff': 'Pom Klementieff',
  'ralph-ineson': 'Ralph Ineson',
  'julia-garner': 'Julia Garner',
  'mickey-rourke': 'Mickey Rourke',
  'laura-karpman': 'Laura Karpman',
  'patrick-doyle': 'Patrick Doyle',
  'pinar-toprak': 'Pinar Toprak',
  'tyler-bates': 'Tyler Bates',
}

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

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

// ---------- сборка ----------
async function main() {
  const jobs = Object.entries(TARGETS).map(([slug, t]) => ({ slug, title: t }))

  const cacheFile = path.join(root, 'scripts/.photo-cache.json')
  const cache = fs.existsSync(cacheFile) ? JSON.parse(fs.readFileSync(cacheFile, 'utf8')) : {}

  const byTitle = await batchImages(jobs.map(j => j.title))
  console.log(`батч-ответ: фото для ${byTitle.size}/${jobs.length} статей`)

  for (const job of jobs) {
    if (byTitle.has(job.title)) continue
    let img = await restImage(job.title)
    if (!img) {
      const alt = await searchTitle(job.title)
      if (alt && alt !== job.title) img = await restImage(alt)
    }
    if (img) byTitle.set(job.title, img)
    await sleep(1500)
  }

  const found = new Map(Object.entries(cache))
  const misses = []
  for (const job of jobs) {
    const url = byTitle.get(job.title)
    if (url && url.length <= 500) found.set(job.slug, url)
    else if (!found.has(job.slug)) misses.push(job.slug)
  }
  fs.writeFileSync(cacheFile, JSON.stringify(Object.fromEntries(found), null, 2), 'utf8')

  console.log(`\nобновлено фото: ${found.size}/${jobs.length}`)
  if (misses.length) console.log('  не найдено (остаётся старое фото): ' + misses.join(', '))

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- V14: заменяет фолбэк-дубликаты (кадр Тони Старка у режиссёров из V8) и`)
  lines.push(`-- мусорные фото из ru.wikipedia на портреты из EN-статей Wikipedia.`)
  lines.push(`-- Сгенерировано скриптом scripts/refresh-person-photos.mjs (данные Wikipedia).`)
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
  lines.push(`-- перепривязываем портреты (у каждого человека одна строка role='portrait')`)
  lines.push(`update person_images pi`)
  lines.push(`set media_object_id = mo.id`)
  lines.push(`from (values`)
  lines.push(Object.keys(TARGETS).filter(s => found.has(s))
    .map(s => `    (${q(s)}, ${q(found.get(s))})`).join(',\n'))
  lines.push(`) as v(person_slug, url), people p, media_objects mo`)
  lines.push(`where pi.person_id = p.id`)
  lines.push(`  and p.slug = v.person_slug`)
  lines.push(`  and mo.object_key = v.url`)
  lines.push(`  and mo.bucket = 'external';`)
  lines.push(``)
  lines.push(`-- удаляем осиротевшие media (больше нигде не referenced)`)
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
