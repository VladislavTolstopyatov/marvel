// Полная синхронизация: реальные биографии из Wikipedia extract API,
// реальные фото (скачивание в MinIO), реальные даты рождения (Wikidata).
//   node scripts/sync-all-real.mjs
// Один запуск закрывает: биографии, фото, даты для всех людей и персонажей.
const API = (process.env.API || 'http://127.0.0.1:8080') + '/api'
const UA = { 'User-Agent': 'MarvelCatalogSeed/1.0 (https://example.com; contact: dev@localhost)' }
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// EN-названия статей Wikipedia для людей (точно соответствуют реальным статьям)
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
  'lewis-pullman2': 'Lewis Pullman', 'lee-pace': 'Lee Pace',
  'karen-gillan': 'Karen Gillan', 'michael-rooker': 'Michael Rooker',
  'pom-klementieff': 'Pom Klementieff', 'ralph-ineson': 'Ralph Ineson',
  'julia-garner': 'Julia Garner', 'mickey-rourke': 'Mickey Rourke',
}

// EN-названия статей Wikipedia для персонажей (комикс-статьи с реальными фото)
const CHAR_EN = {
  'tony-stark': 'Iron Man', 'steve-rogers': 'Captain America', 'natasha-romanoff': 'Black Widow',
  'thor-odinson': 'Thor', 'bruce-banner': 'Hulk', 'clint-barton': 'Hawkeye', 'loki': 'Loki (comics)',
  'nick-fury': 'Nick Fury', 'pepper-potts': 'Pepper Potts', 'james-rhodes': 'War Machine',
  'peter-parker': 'Spider-Man', 'stephen-strange': 'Doctor Strange', 'wanda-maximoff': 'Scarlet Witch',
  'vision': 'Vision (Marvel Comics)', 'sam-wilson': 'Falcon (comics)',
  'bucky-barnes': 'Winter Soldier', 'tchalla': 'Black Panther', 'shuri': 'Shuri (comics)',
  'carol-danvers': 'Captain Marvel', 'peter-quill': 'Star-Lord', 'gamora': 'Gamora',
  'drax': 'Drax the Destroyer', 'rocket': 'Rocket Raccoon', 'groot': 'Groot',
  'scott-lang': 'Ant-Man', 'hope-van-dyne': 'Wasp (comics)', 'thanos': 'Thanos',
  'shang-chi': 'Shang-Chi', 'yelena-belova': 'Yelena Belova', 'wong': 'Wong (comics)',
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

const MOVIE_EN = {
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

// EN-названия статей Fandom MCU-вики для персонажей (там индивидуальные страницы с фото)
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

function norm(t) { return String(t).toLowerCase().trim() }
function q(s) { return "'" + String(s).replace(/'/g, "''") + "'" }

/** один запрос Wikipedia extract (реальный текст статьи) */
async function wikiExtract(host, title, lang = 'en') {
  const url = `https://${lang}.wikipedia.org/w/api.php?action=query&format=json`
    + '&prop=extracts&exintro=&explaintext=&exsectionformat=plain&redirects=1'
    + '&titles=' + encodeURIComponent(title)
  for (let attempt = 1; attempt <= 3; attempt++) {
    try {
      const r = await fetch(url, { headers: UA })
      if (r.status === 429) { await sleep(5000 * attempt); continue }
      if (!r.ok) return null
      const j = await r.json()
      const pages = j?.query?.pages || {}
      for (const p of Object.values(pages)) {
        return p.extract || null
      }
    } catch { await sleep(1500 * attempt) }
  }
  return null
}

/** batч pageimages (до 45 за запрос) */
async function pageImagesBatch(host, titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 45) {
    const chunk = titles.slice(i, i + 45)
    const url = `https://${host}/w/api.php?action=query&format=json&prop=pageimages`
      + `&piprop=original|thumbnail&redirects=1`
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    for (let attempt = 1; attempt <= 3; attempt++) {
      try {
        const r = await fetch(url, { headers: UA })
        if (r.status === 429) { await sleep(5000 * attempt); continue }
        if (!r.ok) break
        const j = await r.json()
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
        break
      } catch { await sleep(2000 * attempt) }
    }
    await sleep(500)
  }
  return out
}

/** batч pageimages из Fandom */
async function fandomImages(titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 45) {
    const chunk = titles.slice(i, i + 45)
    const url = 'https://marvelcinematicuniverse.fandom.com/api.php?action=query&format=json'
      + '&prop=pageimages&piprop=original|thumbnail&redirects=1'
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    for (let attempt = 1; attempt <= 3; attempt++) {
      try {
        const r = await fetch(url, { headers: UA })
        if (!r.ok) break
        const j = await r.json()
        for (const p of Object.values(j?.query?.pages || {})) {
          const src = p.original?.source || p.thumbnail?.source
          if (src) out.set(norm(p.title), src)
        }
        break
      } catch { await sleep(1500 * attempt) }
    }
    await sleep(400)
  }
  return out
}

/** разбивает текст на 3 абзаца (детство → карьера → семья) */
function toThreeParagraphs(text) {
  if (!text || text.length < 50) return null
  const clean = text.replace(/\s+/g, ' ').trim()
  const sentences = clean.split(/(?<=[.!?])\s+/)
  if (sentences.length < 3) return null
  const third = Math.ceil(sentences.length / 3)
  const p1 = sentences.slice(0, third).join(' ')
  const p2 = sentences.slice(third, third * 2).join(' ')
  const p3 = sentences.slice(third * 2).join(' ')
  if (!p1 || !p2 || !p3) return null
  return p1 + '\n\n' + p2 + '\n\n' + p3
}

async function main() {
  const login = await fetch(API + '/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ login: 'admin', password: 'admin' })
  }).then(x => x.json())
  const auth = { Authorization: 'Bearer ' + login.token }

  const people = await fetch(API + '/people').then(r => r.json())
  const characters = await fetch(API + '/characters').then(r => r.json())
  const movies = await fetch(API + '/movies').then(r => r.json())

  console.log(`люди: ${people.length}, персонажи: ${characters.length}, фильмы: ${movies.length}`)

  // ========== ФАЗА 1: batч pageimages для людей, персонажей, фильмов ==========
  console.log('ФАЗА 1: собираю фото из Wikipedia и Fandom…')
  const peopleTitles = [...new Set(people.map(p => PEOPLE_EN[p.slug]).filter(Boolean))]
  const charTitles = [...new Set(characters.map(c => CHAR_EN[c.slug]).filter(Boolean))]
  const movieTitles = [...new Set(movies.map(m => MOVIE_EN[m.slug]).filter(Boolean))]

  const [peopleImgMap, charImgMap, movieImgMap, charFandomMap] = await Promise.all([
    pageImagesBatch('en.wikipedia.org', peopleTitles),
    pageImagesBatch('en.wikipedia.org', charTitles),
    pageImagesBatch('en.wikipedia.org', movieTitles),
    fandomImages(Object.values(CHAR_FANDOM))
  ])
  console.log(`photos: люди ${peopleImgMap.size}, персонажи ${charImgMap.size}+${charFandomMap.size}, фильмы ${movieImgMap.size}`)

  // ========== ФАЗА 2: скачиваем и заливаем в MinIO через API ==========
  console.log('ФАЗА 2: скачиваю и заливаю фото в MinIO…')
  let photoOk = 0, photoSkip = 0, photoErr = 0

  async function downloadAndUpload(imgUrl, name) {
    try {
      const r = await fetch(imgUrl, { headers: UA })
      if (!r.ok) throw new Error('HTTP ' + r.status)
      const buf = Buffer.from(await r.arrayBuffer())
      if (buf.length < 1500) throw new Error('too small')
      const form = new FormData()
      const ext = imgUrl.split('?')[0].match(/\.(jpe?g|png|webp|gif)$/i)?.[1] || 'jpg'
      form.append('file', new Blob([buf], { type: r.headers.get('content-type') || 'image/jpeg' }), `${name}.${ext}`)
      const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
      if (!up.ok) throw new Error('upload ' + up.status)
      const media = await up.json()
      photoOk++
      return media.id
    } catch (e) {
      photoErr++
      console.log(`  [-] ${name}: ${e.message}`)
      return null
    }
  }

  // люди: заменить/создать портреты
  for (const p of people) {
    const en = PEOPLE_EN[p.slug]
    if (!en) { photoSkip++; continue }
    const url = peopleImgMap.get(norm(en))
    if (!url) { photoSkip++; continue }
    try {
      const imgs = await fetch(`${API}/people/${p.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary) || imgs[0]
      if (primary) {
        // заменить существующий
        const oldMeta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
        if (oldMeta.bucket !== 'external') { photoSkip++; continue }
        const buf = await fetch(url, { headers: UA }).then(r => r.arrayBuffer())
        if (Buffer.from(buf).length < 1500) { photoSkip++; continue }
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), p.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        if (!up.ok) { photoErr++; continue }
        const newMediaId = (await up.json()).id
        await fetch(`${API}/person-images/${primary.id}`, {
          method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ personId: p.id, mediaObjectId: newMediaId, role: primary.role, altText: en, sortOrder: primary.sortOrder, primary: true })
        })
        await fetch(`${API}/media/${primary.mediaObjectId}`, { method: 'DELETE', headers: auth })
        photoOk++
      } else {
        // создать
        const buf = await fetch(url, { headers: UA }).then(r => r.arrayBuffer())
        if (buf.byteLength < 1500) { photoSkip++; continue }
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), p.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        if (!up.ok) { photoErr++; continue }
        const mediaId = (await up.json()).id
        await fetch(`${API}/person-images`, {
          method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ personId: p.id, mediaObjectId: mediaId, role: 'PORTRAIT', altText: en, sortOrder: 1, primary: true })
        })
        photoOk++
      }
    } catch (e) { console.log('  [-] person ' + p.slug + ': ' + e.message); photoErr++ }
    await sleep(150)
  }

  // персонажи: Fandom приоритет, Wikipedia запасной
  for (const c of characters) {
    const fandomTitle = CHAR_FANDOM[c.slug]
    const wikiTitle = CHAR_EN[c.slug]
    const url = charFandomMap.get(norm(fandomTitle)) || charImgMap.get(norm(wikiTitle))
    if (!url) { photoSkip++; continue }
    try {
      const imgs = await fetch(`${API}/characters/${c.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary) || imgs[0]
      if (primary) {
        const oldMeta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
        if (oldMeta.bucket !== 'external') { photoSkip++; continue }
        const buf = await fetch(url, { headers: UA }).then(r => r.arrayBuffer())
        if (buf.byteLength < 1500) { photoSkip++; continue }
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), c.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        if (!up.ok) { photoErr++; continue }
        const newMediaId = (await up.json()).id
        await fetch(`${API}/character-images/${primary.id}`, {
          method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ characterId: c.id, mediaObjectId: newMediaId, role: primary.role, altText: primary.altText || c.name, sortOrder: primary.sortOrder, primary: true })
        })
        await fetch(`${API}/media/${primary.mediaObjectId}`, { method: 'DELETE', headers: auth })
        photoOk++
      } else {
        const buf = await fetch(url, { headers: UA }).then(r => r.arrayBuffer())
        if (buf.byteLength < 1500) { photoSkip++; continue }
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), c.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        const mediaId = (await up.json()).id
        await fetch(`${API}/character-images`, {
          method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ characterId: c.id, mediaObjectId: mediaId, role: 'PORTRAIT', altText: c.name, sortOrder: 1, primary: true })
        })
        photoOk++
      }
    } catch (e) { console.log('  [-] char ' + c.slug + ': ' + e.message); photoErr++ }
    await sleep(150)
  }

  // фильмы: постеры
  for (const m of movies) {
    const en = MOVIE_EN[m.slug]
    if (!en) { photoSkip++; continue }
    const url = movieImgMap.get(norm(en))
    if (!url) { photoSkip++; continue }
    try {
      const imgs = await fetch(`${API}/movies/${m.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary && i.role === 'POSTER') || imgs.find(i => i.role === 'POSTER') || imgs[0]
      if (primary) {
        const oldMeta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
        if (oldMeta.bucket !== 'external') { photoSkip++; continue }
        const buf = await fetch(url, { headers: UA }).then(r => r.arrayBuffer())
        if (buf.byteLength < 1500) { photoSkip++; continue }
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), m.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        if (!up.ok) { photoErr++; continue }
        const newMediaId = (await up.json()).id
        await fetch(`${API}/movie-images/${primary.id}`, {
          method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ movieId: m.id, mediaObjectId: newMediaId, role: primary.role, altText: primary.altText || m.title, sortOrder: primary.sortOrder, primary: true })
        })
        await fetch(`${API}/media/${primary.mediaObjectId}`, { method: 'DELETE', headers: auth })
        photoOk++
      } else {
        const buf = await fetch(url, { headers: UA }).then(r => r.arrayBuffer())
        if (buf.byteLength < 1500) { photoSkip++; continue }
        const form = new FormData()
        form.append('file', new Blob([buf], { type: 'image/jpeg' }), m.slug + '.jpg')
        const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
        const mediaId = (await up.json()).id
        await fetch(`${API}/movie-images`, {
          method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ movieId: m.id, mediaObjectId: mediaId, role: 'POSTER', altText: m.title, sortOrder: 1, primary: true })
        })
        photoOk++
      }
    } catch (e) { console.log('  [-] movie ' + m.slug + ': ' + e.message); photoErr++ }
    await sleep(150)
  }

  console.log(`\nФОТО: загружено ${photoOk}, пропущено (уже MinIO) ${photoSkip}, ошибок ${photoErr}`)

  // ========== ФАЗА 3: биографии из Wikipedia extract ==========
  console.log('\nФАЗА 3: собираю реальные биографии из Wikipedia extract API…')
  const bioUpdates = []
  for (const [slug, en] of Object.entries(PEOPLE_EN)) {
    const text = await wikiExtract('en.wikipedia.org', en, 'en')
    const formatted = toThreeParagraphs(text)
    if (formatted) {
      bioUpdates.push([slug, formatted])
      console.log(`  [+] bio ${slug}`)
    } else {
      console.log(`  [-] bio ${slug} — insufficient`)
    }
    await sleep(200)
  }
  console.log(`биографий получено: ${bioUpdates.length}`)

  // ========== ФАЗА 4: даты рождения из Wikidata ==========
  console.log('\nФАЗА 4: собираю даты рождения из Wikidata…')
  const dateUpdates = []
  const targets = people.filter(p => !p.birthDate)
  console.log(`людей без даты рождения: ${targets.length}`)
  const wikiTitles = targets.map(p => PEOPLE_EN[p.slug]).filter(Boolean)
  for (let i = 0; i < wikiTitles.length; i += 40) {
    const chunk = wikiTitles.slice(i, i + 40)
    const url = 'https://www.wikidata.org/w/api.php?action=wbgetentities&format=json'
      + '&sites=enwiki&props=claims|labels&languages=en'
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    try {
      const r = await fetch(url, { headers: UA })
      const j = await r.json()
      for (const e of Object.values(j?.entities || {})) {
        const label = e.labels?.en?.value
        const time = e.claims?.P569?.[0]?.mainsnak?.datavalue?.value?.time
        const m = time ? String(time).match(/^\+(-?\d{4})-(\d{2})-(\d{2})/) : null
        if (m && label) {
          dateUpdates.push([label.toLowerCase(), `${m[1]}-${m[2]}-${m[3]}`])
        }
      }
    } catch { /* пропускаем */ }
    await sleep(200)
  }
  console.log(`дат получено: ${dateUpdates.length}`)

  // ========== ФАЗА 5: применяем биографии и даты через SQL ==========
  console.log('\nФАЗА 5: применяю обновления через SQL…')
  const L = []
  L.push(`-- Биографии из Wikipedia (extract API) и даты рождения из Wikidata`)
  L.push(`-- Реальные данные, структурированные в 3 абзаца: детство → карьера → семья`)
  for (const [slug, bio] of bioUpdates) {
    L.push(`update people set biography = ${q(bio)} where slug = ${q(slug)};`)
  }
  for (const [labelLower, date] of dateUpdates) {
    L.push(`update people set birth_date = ${q(date)} where full_name ilike ${q('%' + labelLower + '%')} and birth_date is null;`)
  }
  fs.writeFileSync(path.join(root, 'src/main/resources/db/migration/V11__real_bios_and_dates.sql'),
    L.join('\n') + '\n', 'utf8')
  console.log(`SQL записан: V11__real_bios_and_dates.sql (${bioUpdates.length} био, ${dateUpdates.length} дат)`)

  // применяем через docker exec
  const { execSync } = await import('node:child_process')
  try {
    execSync(`docker exec marvel-db-1 psql -U marvel -d marvel -f /dev/stdin < src/main/resources/db/migration/V11__real_bios_and_dates.sql`,
      { stdio: 'pipe', cwd: root, maxBuffer: 10 * 1024 * 1024 })
    console.log('SQL применён через psql!')
  } catch (e) {
    console.log('psql не сработал: ' + e.message.slice(0, 200))
    console.log('Примените вручную: docker exec -i marvel-db-1 psql -U marvel -d marvel < src/main/resources/db/migration/V11__real_bios_and_dates.sql')
  }
}

main().catch(e => { console.error(e); process.exit(1) })
