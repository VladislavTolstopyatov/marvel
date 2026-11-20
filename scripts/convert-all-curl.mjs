// Конвертация всех external изображений в MinIO:
// curl для скачивания из Wikipedia, curl для загрузки в MinIO через API,
// psql для обновления ссылок в БД. Node только для JSON-логики.
//   node scripts/convert-all-curl.mjs
import { execSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'
import os from 'node:os'

const API = 'http://127.0.0.1:8080/api'
const UA = 'Mozilla/5.0 (compatible; MarvelCatalogBot)'
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'marvel-conv-'))
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

function curlJson(url) {
  const raw = execSync(`curl -s --max-time 20 -A "${UA}" "${url}"`, { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 })
  return JSON.parse(raw)
}

function curlDownload(url, filepath) {
  execSync(`curl -sL --max-time 30 -A "${UA}" -o "${filepath}" "${url}"`, { encoding: 'utf8', timeout: 35000 })
  const stat = fs.statSync(filepath)
  if (stat.size < 500) throw new Error(`too small: ${stat.size}`)
  return stat.size
}

function q(s) { return "'" + String(s).replace(/'/g, "''") + "'" }

function norm(t) { return String(t).toLowerCase().trim() }

/** batч pageimages (до 45 за запрос) — возвращает { title_norm -> url } */
function pageImagesBatch(host, titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 45) {
    const chunk = titles.slice(i, i + 45)
    const url = `https://${host}/w/api.php?action=query&format=json&prop=pageimages`
      + `&piprop=thumbnail|original&pilicense=any&redirects=1`
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    try {
      const raw = execSync(`curl -s --max-time 20 -A "${UA}" "${url}"`, { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 })
      const j = JSON.parse(raw)
      const pages = new Map()
      for (const p of Object.values(j?.query?.pages || {})) {
        const src = p.original?.source || p.thumbnail?.source
        if (src) pages.set(norm(p.title), src)
      }
      for (const rd of j?.query?.redirects || []) {
        const src = pages.get(norm(rd.to))
        if (src) pages.set(norm(rd.from), src)
      }
      for (const [t, src] of pages) out.set(t, src)
    } catch (e) {
      console.log(`  [batch error] ${e.message?.slice(0, 80)}`)
    }
    sleep(500)
  }
  return out
}

// EN-названия статей Wikipedia: фильмы
const MOVIE_WIKI = {
  'iron-man': 'Iron Man (2008 film)', 'the-incredible-hulk': 'The Incredible Hulk (film)',
  'iron-man-2': 'Iron Man 2', 'thor': 'Thor (film)',
  'captain-america-first-avenger': 'Captain America: The First Avenger',
  'the-avengers': 'The Avengers (2012 film)', 'iron-man-3': 'Iron Man 3',
  'thor-the-dark-world': 'Thor: The Dark World',
  'captain-america-the-winter-soldier': 'Captain America: The Winter Soldier',
  'guardians-of-the-galaxy': 'Guardians of the Galaxy (film)',
  'avengers-age-of-ultron': 'Avengers: Age of Ultron', 'ant-man': 'Ant-Man (film)',
  'captain-america-civil-war': 'Captain America: Civil War',
  'doctor-strange': 'Doctor Strange (2016 film)',
  'guardians-of-the-galaxy-vol-2': 'Guardians of the Galaxy Vol. 2',
  'spider-man-homecoming': 'Spider-Man: Homecoming', 'thor-ragnarok': 'Thor: Ragnarok',
  'black-panther': 'Black Panther (film)', 'avengers-infinity-war': 'Avengers: Infinity War',
  'ant-man-and-the-wasp': 'Ant-Man and the Wasp', 'captain-marvel': 'Captain Marvel (film)',
  'avengers-endgame': 'Avengers: Endgame', 'spider-man-far-from-home': 'Spider-Man: Far From Home',
  'black-widow': 'Black Widow (2021 film)',
  'shang-chi': 'Shang-Chi and the Legend of the Ten Rings', 'eternals': 'Eternals (film)',
  'spider-man-no-way-home': 'Spider-Man: No Way Home',
  'doctor-strange-multiverse-of-madness': 'Doctor Strange in the Multiverse of Madness',
  'thor-love-and-thunder': 'Thor: Love and Thunder',
  'black-panther-wakanda-forever': 'Black Panther: Wakanda Forever',
  'ant-man-and-the-wasp-quantumania': 'Ant-Man and the Wasp: Quantumania',
  'guardians-of-the-galaxy-vol-3': 'Guardians of the Galaxy Vol. 3', 'the-marvels': 'The Marvels',
  'deadpool-and-wolverine': 'Deadpool & Wolverine',
  'captain-america-brave-new-world': 'Captain America: Brave New World',
  'thunderbolts': 'Thunderbolts*', 'fantastic-four-first-steps': 'The Fantastic Four: First Steps',
  'spider-man-brand-new-day': 'Spider-Man: Brand New Day',
}

// EN-названия статей Wikipedia: персонажи (комикс-статьи с картинками на upload.wikimedia)
const CHAR_WIKI = {
  'tony-stark': 'Iron Man', 'steve-rogers': 'Captain America', 'natasha-romanoff': 'Black Widow',
  'thor-odinson': 'Thor', 'bruce-banner': 'Hulk', 'clint-barton': 'Hawkeye', 'loki': 'Loki',
  'nick-fury': 'Nick Fury', 'pepper-potts': 'Pepper Potts', 'james-rhodes': 'War Machine',
  'peter-parker': 'Spider-Man', 'stephen-strange': 'Doctor Strange', 'wanda-maximoff': 'Scarlet Witch',
  'vision': 'Vision', 'sam-wilson': 'Falcon', 'bucky-barnes': 'Winter Soldier',
  'tchalla': 'Black Panther', 'shuri': 'Shuri (character)', 'carol-danvers': 'Captain Marvel',
  'peter-quill': 'Star-Lord', 'gamora': 'Gamora', 'drax': 'Drax the Destroyer',
  'rocket': 'Rocket Raccoon', 'groot': 'Groot', 'scott-lang': 'Ant-Man',
  'hope-van-dyne': 'Wasp (comics)', 'thanos': 'Thanos', 'shang-chi': 'Shang-Chi',
  'yelena-belova': 'Yelena Belova', 'wong': 'Wong (comics)',
  'reed-richards': 'Mister Fantastic', 'sue-storm': 'Invisible Woman',
  'johnny-storm': 'Human Torch', 'ben-grimm': 'Thing (comics)',
  'obadiah-stane': 'Obadiah Stane', 'ivan-vanko': 'Whiplash (comics)',
  'justin-hammer': 'Justin Hammer', 'emil-blonsky': 'Abomination (comics)',
  'betty-ross': 'Betty Ross', 'odin': 'Odin (comics)', 'heimdall': 'Heimdall (comics)',
  'jane-foster': 'Jane Foster', 'valkyrie': 'Valkyrie (comics)', 'korg': 'Korg (comics)',
  'malekith': 'Malekith the Accursed', 'peggy-carter': 'Peggy Carter (comics)',
  'sharon-carter': 'Sharon Carter (comics)', 'red-skull': 'Red Skull',
  'alexander-pierce': 'Alexander Pierce (comics)', 'maria-hill': 'Maria Hill',
  'ultron': 'Ultron', 'pietro-maximoff': 'Quicksilver', 'hank-pym': 'Hank Pym',
  'janet-van-dyne': 'Wasp (comics)', 'cassie-lang': 'Cassie Lang',
  'darren-cross': 'Darren Cross', 'luis': 'Luis (Marvel Cinematic Universe)',
  'kaecilius': 'Kaecilius', 'ancient-one': 'Ancient One',
  'america-chavez': 'America Chavez', 'erik-killmonger': 'Erik Killmonger',
  'nakia': 'Nakia', 'okoye': 'Okoye', 'ramonda': 'Ramonda',
  'mbaku': "M'Baku", 'namor': 'Namor', 'riri-williams': 'Riri Williams',
  'kamala-khan': 'Kamala Khan', 'monica-rambo': 'Monica Rambeau',
  'dar-benn': 'Dar-Benn', 'deadpool': 'Deadpool', 'wolverine': 'Wolverine',
  'cassandra-nova': 'Cassandra Nova', 'red-guardian': 'Red Guardian',
  'john-walker': 'U.S. Agent', 'ghost': 'Ghost (Marvel Comics)',
  'sentry': 'Sentry (Robert Reynolds)', 'ronan': 'Ronan the Accuser',
  'nebula': 'Nebula', 'yondu': 'Yondu', 'mantis': 'Mantis',
  'galactus': 'Galactus', 'shalla-bal': 'Silver Surfer',
}

// EN-названия статей Wikipedia: люди
const PEOPLE_WIKI = {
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
  'lorne-balfe': 'Lorne Balfe', 'joel-p-west': 'Joel P. West', 'danny-elfman': 'Danny Elfman',
  'john-murphy': 'John Murphy (composer)', 'laura-karpman': 'Laura Karpman (composer)',
  'son-lux': 'Son Lux (band)',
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
  'lewis-pullman': 'Lewis Pullman', 'lee-pace': 'Lee Pace',
  'karen-gillan': 'Karen Gillan', 'michael-rooker': 'Michael Rooker',
  'pom-klementieff': 'Pom Klementieff', 'ralph-ineson': 'Ralph Ineson',
  'julia-garner': 'Julia Garner', 'mickey-rourke': 'Mickey Rourke',
}

async function main() {
  // логин
  const TOKEN = execSync(`curl -s -X POST "${API}/auth/login" -H "Content-Type: application/json" -d '{"login":"admin","password":"admin"}' | grep -o '"token":"[^"]*"' | cut -d'"' -f4`, { encoding: 'utf8' }).trim()
  console.log(`token: ${TOKEN.slice(0, 20)}…`)
  const AUTH = `Authorization: Bearer ${TOKEN}`

  // списки сущностей
  const movies = JSON.parse(execSync(`curl -s "${API}/movies"`, { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 }))
  const characters = JSON.parse(execSync(`curl -s "${API}/characters"`, { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 }))
  const people = JSON.parse(execSync(`curl -s "${API}/people"`, { encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 }))

  // ---------- batч pageimages ----------
  console.log('Собираю карты картинок из Wikipedia (curl)…')
  const movieTitles = Object.values(MOVIE_WIKI)
  const charTitles = Object.values(CHAR_WIKI)
  const peopleTitles = Object.values(PEOPLE_WIKI)
  const [enMovie, enChar, enPeople] = [
    pageImagesBatch('en.wikipedia.org', movieTitles),
    pageImagesBatch('en.wikipedia.org', charTitles),
    pageImagesBatch('en.wikipedia.org', peopleTitles)
  ]
  console.log(`карт: ${enMovie.size}, персонажи: ${enChar.size}, люди: ${enPeople.size}`)

  // ---------- хелпер конверсии одного external media ----------
  function psql(sql) {
    try {
      execSync(`docker exec marvel-db-1 psql -U marvel -d marvel -c ${q(sql)}`, { encoding: 'utf8', timeout: 10000, stdio: 'pipe' })
    } catch { /* не критично */ }
  }

  function convertOne(mediaId, externalUrl, label) {
    const tmpFile = path.join(tmp, `img-${mediaId}`)
    try {
      curlDownload(externalUrl, tmpFile)
      const buf = fs.readFileSync(tmpFile)
      if (buf.length < 500) throw new Error('too small')

      // загрузить в MinIO через API (multipart)
      const boundary = 'marvelboundary' + Math.random().toString(36).slice(2)
      const mime = 'image/jpeg'
      const header = Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="file"; filename="img.jpg"\r\nContent-Type: ${mime}\r\n\r\n`)
      const footer = Buffer.from(`\r\n--${boundary}--\r\n`)
      const body = Buffer.concat([header, buf, footer])

      const result = execSync(
        `curl -s -X POST "${API}/media/upload" -H "Authorization: Bearer ${TOKEN}" -H "Content-Type: multipart/form-data; boundary=${boundary}" --data-binary @- <<'BEOF'\n`,
        { encoding: 'utf8', timeout: 15000, input: Buffer.concat([body]) }
      )
      const newMedia = JSON.parse(result)
      const newId = newMedia.id

      // обновить ссылки
      psql(`update movie_images set media_object_id = ${newId} where media_object_id = ${mediaId}`)
      psql(`update character_images set media_object_id = ${newId} where media_object_id = ${mediaId}`)
      psql(`update person_images set media_object_id = ${newId} where media_object_id = ${mediaId}`)
      psql(`update soundtracks set cover_media_id = ${newId} where cover_media_id = ${mediaId}`)
      psql(`update tracks set audio_media_id = ${newId} where audio_media_id = ${mediaId}`)
      psql(`delete from media_objects where id = ${mediaId}`)

      console.log(`  [+] ${label}`)
      return true
    } catch (e) {
      console.log(`  [-] ${label}: ${e.message?.slice(0, 80)}`)
      return false
    }
  }

  // ---------- фильмы ----------
  console.log('\n--- ФИЛЬМЫ: постеры ---')
  for (const m of movies) {
    const title = MOVIE_WIKI[m.slug]
    const url = enMovie.get(norm(title))
    if (!url) { console.log(`  [-] ${m.slug} — нет URL`); continue }
    try {
      const imgs = JSON.parse(execSync(`curl -s "${API}/movies/${m.id}/images"`, { encoding: 'utf8' }))
      const poster = imgs.find(i => i.primary) || imgs[0]
      if (!poster) continue
      const meta = JSON.parse(execSync(`curl -s "${API}/media/${poster.mediaObjectId}"`, { encoding: 'utf8' }))
      if (meta.bucket !== 'external') { continue }
      convertOne(meta.id, url, `movie ${m.slug}`)
    } catch (e) { console.log(`  movie ${m.slug}: ${e.message?.slice(0, 60)}`) }
    sleep(200)
  }

  // ---------- персонажи ----------
  console.log('\n--- ПЕРСОНАЖИ: портреты (комикс-арт) ---')
  for (const c of characters) {
    const title = CHAR_WIKI[c.slug]
    const url = title ? enChar.get(norm(title)) : null
    if (!url) continue
    try {
      const imgs = JSON.parse(execSync(`curl -s "${API}/characters/${c.id}/images"`, { encoding: 'utf8' }))
      const portrait = imgs.find(i => i.primary) || imgs[0]
      if (!portrait) continue
      const meta = JSON.parse(execSync(`curl -s "${API}/media/${portrait.mediaObjectId}"`, { encoding: 'utf8' }))
      if (meta.bucket !== 'external') continue
      convertOne(meta.id, url, `character ${c.slug}`)
    } catch (e) { console.log(`  char ${c.slug}: ${e.message?.slice(0, 60)}`) }
    sleep(200)
  }

  // ---------- люди ----------
  console.log('\n--- ЛЮДИ: портреты (реальные фото) ---')
  for (const p of people) {
    const title = PEOPLE_WIKI[p.slug]
    const url = title ? enPeople.get(norm(title)) : null
    if (!url) continue
    try {
      const imgs = JSON.parse(execSync(`curl -s "${API}/people/${p.id}/images"`, { encoding: 'utf8' }))
      const portrait = imgs.find(i => i.primary) || imgs[0]
      if (!portrait) continue
      const meta = JSON.parse(execSync(`curl -s "${API}/media/${portrait.mediaObjectId}"`, { encoding: 'utf8' }))
      if (meta.bucket !== 'external') continue
      convertOne(meta.id, url, `person ${p.slug}`)
    } catch (e) { console.log(`  person ${p.slug}: ${e.message?.slice(0, 60)}`) }
    sleep(200)
  }

  console.log('\n=== ЗАВЕРШЕНО ===')
}

main().catch(e => { console.error(e); process.exit(1) })
