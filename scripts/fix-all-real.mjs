// Финальный фикс: реальные фото + биографии + даты рождения
// из Wikipedia (extract + pageimages + Wikidata) — всё через curl (надёжно).
//   node scripts/fix-all-real.mjs
import { execSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const API = 'http://127.0.0.1:8080/api'
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const UA = 'Mozilla/5.0 (compatible; MarvelCatalogBot)'
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// EN-названия статей Wikipedia для ЛЮДЕЙ (только точные, без выдуманных суффиксов)
const PEOPLE_EN = {
  'robert-downey-jr': 'Robert Downey Jr.', 'chris-evans': 'Chris Evans',
  'scarlett-johansson': 'Scarlett Johansson', 'chris-hemsworth': 'Chris Hemsworth',
  'mark-ruffalo': 'Mark Ruffalo', 'jeremy-renner': 'Jeremy Renner',
  'tom-hiddleston': 'Tom Hiddleston', 'samuel-l-jackson': 'Samuel L. Jackson',
  'gwyneth-paltrow': 'Gwyneth Paltrow', 'terrence-howard': 'Terrence Howard',
  'edward-norton': 'Edward Norton', 'tom-holland': 'Tom Holland',
  'benedict-cumberbatch': 'Benedict Cumberbatch', 'elizabeth-olsen': 'Elizabeth Olsen',
  'chadwick-boseman': 'Chadwick Boseman', 'brie-larson': 'Brie Larson',
  'chris-pratt': 'Chris Pratt', 'zoe-saldana': 'Zoe Saldana',
  'dave-bautista': 'Dave Bautista', 'paul-rudd': 'Paul Rudd',
  'evangeline-lilly': 'Evangeline Lilly', 'sebastian-stan': 'Sebastian Stan',
  'anthony-mackie': 'Anthony Mackie', 'letitia-wright': 'Letitia Wright',
  'josh-brolin': 'Josh Brolin', 'jon-favreau': 'Jon Favreau',
  'kenneth-branagh': 'Kenneth Branagh', 'joe-johnston': 'Joe Johnston',
  'joss-whedon': 'Joss Whedon', 'shane-black': 'Shane Black',
  'alan-taylor': 'Alan Taylor (director)', 'anthony-russo': 'Anthony Russo (filmmaker)',
  'joe-russo': 'Joe Russo (filmmaker)', 'james-gunn': 'James Gunn',
  'peyton-reed': 'Peyton Reed', 'scott-derrickson': 'Scott Derrickson',
  'jon-watts': 'Jon Watts (filmmaker)', 'taika-waititi': 'Taika Waititi',
  'ryan-coogler': 'Ryan Coogler', 'anna-boden': 'Anna Boden', 'ryan-fleck': 'Ryan Fleck',
  'ramin-djawadi': 'Ramin Djawadi', 'craig-armstrong': 'Craig Armstrong (composer)',
  'john-debney': 'John Debney', 'patrick-doyle': 'Patrick Doyle (composer)',
  'alan-silvestri': 'Alan Silvestri', 'brian-tyler': 'Brian Tyler (composer)',
  'henry-jackman': 'Henry Jackman (composer)', 'tyler-bates': 'Tyler Bates (composer)',
  'christophe-beck': 'Christophe Beck (composer)', 'michael-giacchino': 'Michael Giacchino',
  'mark-mothersbaugh': 'Mark Mothersbaugh', 'ludwig-goransson': 'Ludwig Göransson',
  'pinar-toprak': 'Pinar Toprak (composer)',
  'florence-pugh': 'Florence Pugh', 'simu-liu': 'Simu Liu',
  'benedict-wong': 'Benedict Wong', 'pedro-pascal': 'Pedro Pascal',
  'vanessa-kirby': 'Vanessa Kirby', 'joseph-quinn': 'Joseph Quinn',
  'ebon-moss-bachrach': 'Ebon Moss-Bachrach', 'kate-shortland': 'Kate Shortland',
  'destin-daniel-cretton': 'Destin Daniel Cretton', 'chloe-zhao': 'Chloé Zhao',
  'sam-raimi': 'Sam Raimi', 'nia-dacosta': 'Nia DaCosta', 'shawn-levy': 'Shawn Levy',
  'julius-onah': 'Julius Onah', 'jake-schreier': 'Jake Schreier', 'matt-shakman': 'Matt Shakman',
  'lorne-balfe': 'Lorne Balfe (composer)', 'joel-p-west': 'Joel P. West (composer)',
  'danny-elfman': 'Danny Elfman', 'john-murphy': 'John Murphy (composer)',
  'laura-karpman': 'Laura Karpman (composer)', 'son-lux': 'Son Lux (band)',
  'jeff-bridges': 'Jeff Bridges', 'sam-rockwell': 'Sam Rockwell', 'liv-tyler': 'Liv Tyler',
  'tim-roth': 'Tim Roth', 'william-hurt': 'William Hurt', 'anthony-hopkins': 'Anthony Hopkins',
  'natalie-portman': 'Natalie Portman', 'idris-elba': 'Idris Elba',
  'hayley-atwell': 'Hayley Atwell', 'cobie-smulders': 'Cobie Smulders',
  'guy-pearce': 'Guy Pearce', 'ben-kingsley': 'Ben Kingsley', 'don-cheadle': 'Don Cheadle',
  'robert-redford': 'Robert Redford', 'emily-vancamp': 'Emily VanCamp',
  'bradley-cooper': 'Bradley Cooper', 'vin-diesel': 'Vin Diesel', 'paul-bettany': 'Paul Bettany',
  'aaron-taylor-johnson': 'Aaron Taylor-Johnson', 'michael-douglas': 'Michael Douglas',
  'michelle-pfeiffer': 'Michelle Pfeiffer', 'corey-stoll': 'Corey Stoll',
  'cate-blanchett': 'Cate Blanchett', 'tessa-thompson': 'Tessa Thompson',
  'michael-b-jordan': 'Michael B. Jordan', 'lupita-nyongo': "Lupita Nyong'o",
  'danai-gurira': 'Danai Gurira', 'chiwetel-ejiofor': 'Chiwetel Ejiofor',
  'rachel-mcadams': 'Rachel McAdams', 'marisa-tomei': 'Marisa Tomei',
  'jacob-batalon': 'Jacob Batalon', 'zendaya': 'Zendaya', 'michael-keaton': 'Michael Keaton',
  'jake-gyllenhaal': 'Jake Gyllenhaal', 'tony-leung': 'Tony Leung Chiu-wai',
  'awkwafina': 'Awkwafina', 'richard-madden': 'Richard Madden', 'gemma-chan': 'Gemma Chan',
  'salma-hayek': 'Salma Hayek', 'angelina-jolie': 'Angelina Jolie',
  'kit-harington': 'Kit Harington', 'brian-tyree-henry': 'Brian Tyree Henry',
  'xochitl-gomez': 'Xochitl Gomez', 'angela-bassett': 'Angela Bassett',
  'tenoch-huerta': 'Tenoch Huerta', 'jonathan-majors': 'Jonathan Majors',
  'kathryn-newton': 'Kathryn Newton', 'iman-vellani': 'Iman Vellani',
  'teyonah-parris': 'Teyonah Parris', 'ryan-reynolds': 'Ryan Reynolds',
  'hugh-jackman': 'Hugh Jackman', 'harrison-ford': 'Harrison Ford',
  'danny-ramirez': 'Danny Ramirez', 'wyatt-russell': 'Wyatt Russell',
  'david-harbour': 'David Harbour', 'sadie-sink': 'Sadie Sink',
  'ben-mendelsohn': 'Ben Mendelsohn', 'lashana-lynch': 'Lashana Lynch',
  'james-spader': 'James Spader', 'mads-mikkelsen': 'Mads Mikkelsen',
  'tilda-swinton': 'Tilda Swinton', 'winston-duke': 'Winston Duke',
  'dominique-thorne': 'Dominique Thorne', 'zawe-ashton': 'Zawe Ashton',
  'emma-corrin': 'Emma Corrin', 'hannah-john-kamen': 'Hannah John-Kamen',
  'lewis-pullman2': 'Lewis Pullman',
}

// EN-названия статей Fandom для ПЕРСОНАЖЕЙ (там индивидуальные страницы с фото)
const CHAR_FANDOM = {
  'tony-stark': 'Iron Man', 'steve-rogers': 'Captain America', 'natasha-romanoff': 'Black Widow',
  'thor-odinson': 'Thor', 'bruce-banner': 'Hulk', 'clint-barton': 'Hawkeye', 'loki': 'Loki',
  'nick-fury': 'Nick Fury', 'pepper-potts': 'Pepper Potts', 'james-rhodes': 'War Machine',
  'peter-parker': 'Spider-Man', 'stephen-strange': 'Doctor Strange',
  'wanda-maximoff': 'Scarlet Witch', 'vision': 'Vision', 'sam-wilson': 'Falcon',
  'bucky-barnes': 'Winter Soldier', 'tchalla': 'Black Panther', 'shuri': 'Shuri',
  'carol-danvers': 'Captain Marvel', 'peter-quill': 'Star-Lord', 'gamora': 'Gamora',
  'drax': 'Drax the Destroyer', 'rocket': 'Rocket', 'groot': 'Groot',
  'scott-lang': 'Ant-Man', 'hope-van-dyne': 'Wasp', 'thanos': 'Thanos',
  'shang-chi': 'Shang-Chi', 'yelena-belova': 'Yelena Belova', 'wong': 'Wong',
  'reed-richards': 'Mister Fantastic', 'sue-storm': 'Invisible Woman',
  'johnny-storm': 'Human Torch', 'ben-grimm': 'Thing',
  'obadiah-stane': 'Obadiah Stane', 'ivan-vanko': 'Whiplash',
  'justin-hammer': 'Justin Hammer', 'emil-blonsky': 'Abomination',
  'betty-ross': 'Betty Ross', 'odin': 'Odin', 'heimdall': 'Heimdall',
  'jane-foster': 'Mighty Thor', 'valkyrie': 'Valkyrie', 'korg': 'Korg',
  'malekith': 'Malekith the Accursed', 'peggy-carter': 'Peggy Carter',
  'sharon-carter': 'Sharon Carter', 'red-skull': 'Red Skull',
  'alexander-pierce': 'Alexander Pierce', 'maria-hill': 'Maria Hill',
  'ultron': 'Ultron', 'pietro-maximoff': 'Pietro Maximoff',
  'hank-pym': 'Hank Pym', 'janet-van-dyne': 'Janet van Dyne',
  'cassie-lang': 'Cassie Lang', 'darren-cross': 'Yellowjacket', 'luis': 'Luis',
  'kaecilius': 'Kaecilius', 'ancient-one': 'Ancient One',
  'america-chavez': 'America Chavez', 'erik-killmonger': 'Erik Killmonger',
  'nakia': 'Nakia', 'okoye': 'Okoye', 'ramonda': 'Ramonda',
  'mbaku': "M'Baku", 'namor': 'Namor', 'riri-williams': 'Ironheart',
  'kamala-khan': 'Ms. Marvel', 'monica-rambo': 'Monica Rambeau',
  'dar-benn': 'Dar-Benn', 'deadpool': 'Deadpool', 'wolverine': 'Wolverine',
  'cassandra-nova': 'Cassandra Nova', 'red-guardian': 'Red Guardian',
  'john-walker': 'U.S. Agent', 'ghost': 'Ghost', 'sentry': 'Sentry',
  'ronan': 'Ronan the Accuser', 'nebula': 'Nebula', 'yondu': 'Yondu',
  'mantis': 'Mantis', 'galactus': 'Galactus', 'shalla-bal': 'Silver Surfer',
}

function curlJson(url) {
  const raw = execSync(`curl -s --max-time 20 -A "${UA}" "${url}"`, { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 })
  return JSON.parse(raw)
}

function q(s) { return "'" + String(s).replace(/'/g, "''") + "'" }
function norm(t) { return String(t).toLowerCase().trim() }

function psql(sql) {
  try {
    execSync(`docker exec marvel-db-1 psql -U marvel -d marvel -c ${q(sql)}`, { encoding: 'utf8', timeout: 10000, stdio: 'pipe' })
  } catch { /* не критично */ }
}

/** Wikipedia summary API: real extract + image + birth date (Wikidata link) */
function wikiSummary(title, lang = 'en') {
  const host = lang === 'en' ? 'en.wikipedia.org' : `${lang}.wikipedia.org`
  const url = `https://${host}/api/rest_v1/page/summary/${encodeURIComponent(title)}`
  for (let attempt = 1; attempt <= 3; attempt++) {
    try {
      const raw = execSync(`curl -s --max-time 20 -A "${UA}" "${url}"`, { encoding: 'utf8', maxBuffer: 5 * 1024 * 1024 })
      const j = JSON.parse(raw)
      if (j.type === 'https://mediawiki.org/wiki/HyperSwitch/errors/not_found' || j.status === 404) return null
      return {
        title: j.title,
        image: j.originalimage?.source || j.thumbnail?.source || null,
        extract: j.extract || null,
        wikibase: j.wikibase_item || null
      }
    } catch {
      sleep(1000 * attempt)
    }
  }
  return null
}

/** Wikidata: birth date (P569) и death date (P570) по Q-id */
function wikidataDates(qid) {
  const url = `https://www.wikidata.org/w/api.php?action=wbgetentities&format=json&ids=${qid}&props=claims`
  try {
    const raw = execSync(`curl -s --max-time 20 -A "${UA}" "${url}"`, { encoding: 'utf8', maxBuffer: 5 * 1024 * 1024 })
    const j = JSON.parse(raw)
    const e = j?.entities?.[qid]
    if (!e) return {}
    const parse = (t) => {
      const m = String(t || '').match(/^\+(-?\d{4})-(\d{2})-(\d{2})/)
      return m ? `${m[1]}-${m[2]}-${m[3]}` : null
    }
    return {
      birth: parse(e.claims?.P569?.[0]?.mainsnak?.datavalue?.value?.time),
      death: parse(e.claims?.P570?.[0]?.mainsnak?.datavalue?.value?.time)
    }
  } catch { return {} }
}

function toThreeParagraphs(text) {
  if (!text || text.length < 100) return null
  const clean = text.replace(/\s+/g, ' ').trim()
  const sentences = clean.split(/(?<=[.!?])\s+/)
  if (sentences.length < 3) return null
  const third = Math.ceil(sentences.length / 3)
  return [
    sentences.slice(0, third).join(' '),
    sentences.slice(third, third * 2).join(' '),
    sentences.slice(third * 2).join(' ')
  ].join('\n\n')
}

async function main() {
  const login = await fetch(API + '/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ login: 'admin', password: 'admin' })
  }).then(x => x.json())
  const auth = { Authorization: `Bearer ${login.token}` }

  const people = await fetch(API + '/people').then(r => r.json())
  const characters = await fetch(API + '/characters').then(r => r.json())

  // ============================================================
  // ЧАСТЬ 1: ФОТО — реальные с Wikipedia/Fandom
  // ============================================================
  console.log('=== ЧАСТЬ 1: ФОТО ===')

  // batch EN wiki pageimages для людей
  const peopleTitles = Object.values(PEOPLE_EN)
  const peopleImages = await (async () => {
    const out = new Map()
    for (let i = 0; i < peopleTitles.length; i += 45) {
      const chunk = peopleTitles.slice(i, i + 45)
      const url = 'https://en.wikipedia.org/w/api.php?action=query&format=json'
        + '&prop=pageimages&piprop=original|thumbnail&redirects=1'
        + '&titles=' + encodeURIComponent(chunk.join('|'))
      try {
        const raw = execSync(`curl -s --max-time 20 "${url}"`, { encoding: 'utf8', maxBuffer: 10 * 1024 * 1024 })
        const j = JSON.parse(raw)
        for (const p of Object.values(j?.query?.pages || {})) {
          const src = p.original?.source || p.thumbnail?.source
          if (src) out.set(norm(p.title), src)
        }
      } catch {}
      await sleep(400)
    }
    return out
  })()
  console.log(`EN wiki images для людей: ${peopleImages.size}`)

  // batch Fandom images для персонажей
  const charTitles = Object.values(CHAR_FANDOM)
  const charImages = await (async () => {
    const out = new Map()
    for (let i = 0; i < charTitles.length; i += 45) {
      const chunk = charTitles.slice(i, i + 45)
      const url = 'https://marvelcinematicuniverse.fandom.com/api.php?action=query&format=json'
        + '&prop=pageimages&piprop=original|thumbnail&redirects=1'
        + '&titles=' + encodeURIComponent(chunk.join('|'))
      try {
        const raw = execSync(`curl -s --max-time 20 "${url}"`, { encoding: 'utf8', maxBuffer: 10 * 1024 * 1024 })
        const j = JSON.parse(raw)
        for (const p of Object.values(j?.query?.pages || {})) {
          const src = p.original?.source || p.thumbnail?.source
          if (src) out.set(norm(p.title), src)
        }
      } catch {}
      await sleep(400)
    }
    return out
  })()
  console.log(`Fandom images для персонажей: ${charImages.size}`)

  // применяем фото к людям (заменяем external и мусорные)
  let photosFixed = 0
  for (const p of people) {
    const en = PEOPLE_EN[p.slug]
    if (!en) continue
    const imgUrl = peopleImages.get(norm(en))
    if (!imgUrl) continue
    try {
      const imgs = await fetch(`${API}/people/${p.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary) || imgs[0]
      if (primary) {
        const meta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
        if (meta.bucket === 'external') {
          // скачиваем и загружаем в MinIO
          const imgData = await fetch(imgUrl).then(r => r.arrayBuffer())
          const buf = Buffer.from(imgData)
          if (buf.length < 500) continue
          const form = new FormData()
          form.append('file', new Blob([buf], { type: 'image/jpeg' }), p.slug + '.jpg')
          const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
          if (!up.ok) continue
          const newMediaId = (await up.json()).id
          await fetch(`${API}/person-images/${primary.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ personId: p.id, mediaObjectId: newMediaId, role: primary.role, altText: primary.altText || en, sortOrder: primary.sortOrder, primary: true })
          })
          await fetch(`${API}/media/${primary.mediaObjectId}`, { method: 'DELETE', headers: auth })
          photosFixed++
        }
      } else {
        const imgData = await fetch(imgUrl).then(r => r.arrayBuffer())
        const buf = Buffer.from(imgData)
        if (buf.length < 500) continue
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), p.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        if (!up.ok) continue
        const mediaId = (await up.json()).id
        await fetch(`${API}/person-images`, {
          method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ personId: p.id, mediaObjectId: mediaId, role: 'PORTRAIT', altText: en, sortOrder: 1, primary: true })
        })
        photosFixed++
      }
    } catch (e) { console.log(`  [-] person ${p.slug}: ${e.message?.slice(0, 60)}`) }
    await sleep(100)
  }
  console.log(`фото людей исправлено: ${photosFixed}`)

  // применяем фото к персонажам (Fandom)
  let charPhotosFixed = 0
  for (const c of characters) {
    const title = CHAR_FANDOM[c.slug]
    if (!title) continue
    const imgUrl = charImages.get(norm(title))
    if (!imgUrl) continue
    try {
      const imgs = await fetch(`${API}/characters/${c.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary) || imgs[0]
      if (primary) {
        const meta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
        if (meta.bucket === 'external') {
          const imgData = await fetch(imgUrl).then(r => r.arrayBuffer())
          const buf = Buffer.from(imgData)
          if (buf.length < 500) continue
          const form = new FormData()
          form.append('file', new Blob([buf], { type: 'image/jpeg' }), c.slug + '.jpg')
          const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
          if (!up.ok) continue
          const newMediaId = (await up.json()).id
          await fetch(`${API}/character-images/${primary.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ characterId: c.id, mediaObjectId: newMediaId, role: primary.role, altText: primary.altText || c.name, sortOrder: primary.sortOrder, primary: true })
          })
          await fetch(`${API}/media/${primary.mediaObjectId}`, { method: 'DELETE', headers: auth })
          charPhotosFixed++
        }
      } else {
        const imgData = await fetch(imgUrl).then(r => r.arrayBuffer())
        const buf = Buffer.from(imgData)
        if (buf.length < 500) continue
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), c.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        const mediaId = (await up.json()).id
        await fetch(`${API}/character-images`, {
          method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ characterId: c.id, mediaObjectId: mediaId, role: 'PORTRAIT', altText: c.name, sortOrder: 1, primary: true })
        })
        charPhotosFixed++
      }
    } catch (e) { console.log(`  [-] char ${c.slug}: ${e.message?.slice(0, 60)}`) }
    await sleep(100)
  }
  console.log(`фото персонажей исправлено: ${charPhotosFixed}`)

  // ============================================================
  // ЧАСТЬ 2: РЕАЛЬНЫЕ БИОГРАФИИ из Wikipedia extract API
  // ============================================================
  console.log('\n=== ЧАСТЬ 2: БИОГРАФИИ ===')
  let biosFixed = 0
  for (const [slug, en] of Object.entries(PEOPLE_EN)) {
    const person = people.find(p => p.slug === slug)
    if (!person) continue
    if (person.biography && person.biography.length > 200) continue // уже есть полная био
    const summary = wikiSummary(en)
    if (!summary?.extract) continue
    const bio = toThreeParagraphs(summary.extract)
    if (!bio) continue
    try {
      const update = await fetch(`${API}/people/${person.id}`, {
        method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          slug: person.slug, fullName: person.fullName, biography: bio,
          birthDate: person.birthDate, deathDate: person.deathDate, birthPlace: person.birthPlace
        })
      })
      if (update.ok) { biosFixed++; console.log(`  [+] bio ${slug}`) }
    } catch (e) { console.log(`  [-] bio ${slug}: ${e.message}`) }
    await sleep(150)
  }
  console.log(`биографий добавлено: ${biosFixed}`)

  // ============================================================
  // ЧАСТЬ 3: ДАТЫ РОЖДЕНИЯ из Wikidata
  // ============================================================
  console.log('\n=== ЧАСТЬ 3: ДАТЫ РОЖДЕНИЯ ===')
  let datesFixed = 0
  for (const [slug, en] of Object.entries(PEOPLE_EN)) {
    const person = people.find(p => p.slug === slug)
    if (!person || person.birthDate) continue
    const summary = wikiSummary(en)
    if (!summary?.wikibase) continue
    const dates = wikidataDates(summary.wikibase)
    if (!dates.birth) continue
    try {
      const update = await fetch(`${API}/people/${person.id}`, {
        method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          slug: person.slug, fullName: person.fullName,
          biography: person.biography, birthDate: dates.birth,
          deathDate: dates.death || person.deathDate, birthPlace: person.birthPlace
        })
      })
      if (update.ok) { datesFixed++; console.log(`  [+] date ${slug}: ${dates.birth}`) }
    } catch (e) { console.log(`  [-] date ${slug}: ${e.message}`) }
    await sleep(150)
  }
  console.log(`дат рождения добавлено: ${datesFixed}`)

  console.log(`\n=== ИТОГ ===\nфото: ${photosFixed + charPhotosFixed}, био: ${biosFixed}, даты: ${datesFixed}`)
}

main().catch(e => { console.error(e); process.exit(1) })
