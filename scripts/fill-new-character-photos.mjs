// Фото для 24 новых персонажей V18 (Джарвис, Киллиан, Мордо, Хела, Вечные,
// Канг и др.) и 2 новых людей (Пенья, Уивинг). Порядок попыток для персонажа:
//   1) EN-статья MCU (pageimages/REST);
//   2) портрет актёра из person_images;
//   3) EN-статья актёра.
// Генерирует миграцию V19__new_character_photos.sql.
//   node scripts/fill-new-character-photos.mjs
import fs from 'node:fs'
import path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V19__new_character_photos.sql')

const BROWSER_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// slug -> [EN статья персонажа, slug актёра]
const TARGETS = {
  'jarvis': ['J.A.R.V.I.S. (Marvel Cinematic Universe)', 'paul-bettany'],
  'trevor-slattery': ['Trevor Slattery (Marvel Cinematic Universe)', 'ben-kingsley'],
  'aldrich-killian': ['Aldrich Killian (Marvel Cinematic Universe)', 'guy-pearce'],
  'mordo': ['Karl Mordo (Marvel Cinematic Universe)', 'chiwetel-ejiofor'],
  'christine-palmer': ['Christine Palmer (Marvel Cinematic Universe)', 'rachel-mcadams'],
  'ned-leeds': ['Ned Leeds (Marvel Cinematic Universe)', 'jacob-batalon'],
  'may-parker': ['May Parker (Marvel Cinematic Universe)', 'marisa-tomei'],
  'adrian-toomes': ['Adrian Toomes (Marvel Cinematic Universe)', 'michael-keaton'],
  'mj': ['Michelle Jones (Marvel Cinematic Universe)', 'zendaya'],
  'hela': ['Hela (Marvel Cinematic Universe)', 'cate-blanchett'],
  'talos': ['Talos (Marvel Cinematic Universe)', 'ben-mendelsohn'],
  'maria-rambeau': ['Maria Rambeau (Marvel Cinematic Universe)', 'lashana-lynch'],
  'mysterio': ['Quentin Beck (Marvel Cinematic Universe)', 'jake-gyllenhaal'],
  'katy': ['Katy (Marvel Cinematic Universe)', 'awkwafina'],
  'wenwu': ['Xu Wenwu (Marvel Cinematic Universe)', 'tony-leung'],
  'sersi': ['Sersi (Marvel Cinematic Universe)', 'gemma-chan'],
  'ikaris': ['Ikaris (Marvel Cinematic Universe)', 'richard-madden'],
  'thena': ['Thena (Marvel Cinematic Universe)', 'angelina-jolie'],
  'phastos': ['Phastos (Marvel Cinematic Universe)', 'brian-tyree-henry'],
  'dane-whitman': ['Dane Whitman (Marvel Cinematic Universe)', 'kit-harington'],
  'kang': ['Kang the Conqueror (Marvel Cinematic Universe)', 'jonathan-majors'],
  'joaquin-torres': ['Joaquin Torres (Marvel Cinematic Universe)', 'danny-ramirez'],
  'thaddeus-ross': ['Thaddeus Ross (Marvel Cinematic Universe)', 'harrison-ford'],
  'ajak': ['Ajak (Marvel Cinematic Universe)', 'salma-hayek'],
}

// фото новых людей — прямые EN-статьи
const PERSON_DIRECT = {
  'michael-pena': ['Michael Peña', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Michael_Pe%C3%B1a-4389.jpg/960px-Michael_Pe%C3%B1a-4389.jpg'],
  'hugo-weaving': ['Hugo Weaving', null],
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
  const cacheFile = path.join(root, 'scripts/.photo-cache.json')
  const cache = fs.existsSync(cacheFile) ? JSON.parse(fs.readFileSync(cacheFile, 'utf8')) : {}

  // 1. батч по всем статьям персонажей и актёров
  const titles = [
    ...Object.values(TARGETS).map(([t]) => t),
    ...Object.values(PERSON_DIRECT).map(([t]) => t),
    ...Object.keys(PERSON_DIRECT).filter(k => !PERSON_DIRECT[k][1]).map(k => PERSON_DIRECT[k][0]),
  ]
  const byTitle = await batchImages(titles)
  console.log(`батч-ответ: фото для ${byTitle.size}/${titles.length} статей`)

  // 2. REST-fallback для непопавших статей персонажей
  for (const [slug, [title]] of Object.entries(TARGETS)) {
    if (byTitle.has(title) || cache[slug]) continue
    const img = await restImage(title)
    if (img) byTitle.set(title, img)
    await sleep(1500)
  }

  // 3. выбор источника для каждого персонажа
  const found = new Map()
  const usedActors = []
  for (const [slug, [title, actorSlug]] of Object.entries(TARGETS)) {
    let src = byTitle.get(title) || cache[slug] || null
    let kind = 'wiki'
    if (!src || /nocookie/i.test(src)) {
      const actorPhoto = personPhotoFromDb(actorSlug)
      if (actorPhoto) { src = actorPhoto; kind = 'actor-db' }
      else {
        const actorWiki = byTitle.get(PERSON_DIRECT[slug]?.[0]) || null
        if (actorWiki) { src = actorWiki; kind = 'actor-wiki' }
      }
    }
    if (src && src.length <= 500 && !/nocookie/i.test(src)) {
      found.set(slug, src)
      if (kind !== 'wiki') usedActors.push(slug + ' ← ' + actorSlug + ' (' + kind + ')')
    } else {
      console.log('  [-] ' + slug + ': фото не найдено')
    }
    await sleep(120)
  }
  console.log(`персонажей с фото: ${found.size}/${Object.keys(TARGETS).length}`)
  for (const u of usedActors) console.log('  [актёр] ' + u)

  // 4. фото новых людей (person_images)
  const personPhotos = new Map()
  for (const [slug, [title, direct]] of Object.entries(PERSON_DIRECT)) {
    const url = direct || byTitle.get(title) || await restImage(title)
    if (url) personPhotos.set(slug, url)
    else console.log('  [-] человек ' + slug + ': фото не найдено')
    await sleep(800)
  }

  fs.writeFileSync(cacheFile, JSON.stringify(
    Object.fromEntries([...Object.entries(cache), ...found]), null, 2), 'utf8')

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- V19: фото для новых персонажей V18 (23 + Аяк) и новых людей (Пенья,`)
  lines.push(`-- Уивинг). Источники: EN-статьи Wikipedia; если у персонажа статьи-фото`)
  lines.push(`-- нет (редиректы на списки) — портрет актёра из person_images или его`)
  lines.push(`-- EN-статья. Сгенерировано scripts/fill-new-character-photos.mjs.`)
  lines.push(`-- ============================================================================`)
  lines.push(``)
  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const seen = new Set()
  const rows = []
  for (const url of [...found.values(), ...personPhotos.values()]) {
    if (!seen.has(url)) { seen.add(url); rows.push(`    ('external', ${q(url)}, ${q(mimeOf(url))}, 0)`) }
  }
  lines.push(rows.join(',\n') + '\non conflict (bucket, object_key) do nothing;')
  lines.push(``)
  lines.push(`insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select c.id, mo.id, 'portrait', c.name, 1, true`)
  lines.push(`from (values`)
  lines.push([...found.keys()].map(s => `    (${q(s)}, ${q(found.get(s))})`).join(',\n'))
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
