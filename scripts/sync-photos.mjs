// Синхронизация фото: скачивает свежие изображения (Wikipedia/Fandom), заливает их
// в MinIO через API и заменяет внешние 302-ссылки. Где картинку найти не удалось —
// удаляет ссылку, чтобы на сайте была честная надпись «нет фото», а не мусор.
//   node scripts/sync-photos.mjs
// Идемпотентен: пропускает сущности, у которых фото уже в MinIO (bucket != external).
import os from 'node:os'
import path from 'node:path'

import dns from 'node:dns'; dns.setDefaultResultOrder('ipv4first');
const API = (process.env.API || 'http://127.0.0.1:8080') + '/api'
const UA = { 'User-Agent': 'MarvelCatalogSeed/1.0 (contact: local script)' }
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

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
  'john-debney': 'John Debney', 'patrick-doyle': 'Patrick Doyle',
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

// персонажи: комикс-статьи EN Wikipedia (lead-картинки доступны для скачивания)
const CHAR_WIKI = {
  'tony-stark': 'Iron Man', 'steve-rogers': 'Captain America', 'natasha-romanoff': 'Black Widow',
  'thor-odinson': 'Thor', 'bruce-banner': 'Hulk', 'clint-barton': 'Hawkeye', 'loki': 'Loki',
  'nick-fury': 'Nick Fury', 'pepper-potts': 'Pepper Potts', 'james-rhodes': 'War Machine',
  'peter-parker': 'Spider-Man', 'stephen-strange': 'Doctor Strange',
  'wanda-maximoff': 'Scarlet Witch', 'vision': 'Vision', 'sam-wilson': 'Falcon',
  'bucky-barnes': 'Winter Soldier', 'tchalla': 'Black Panther', 'shuri': 'Shuri (character)',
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

/** batч lead-картинок статей (до 45 за запрос) */
async function pageImagesBatch(host, titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 45) {
    const chunk = titles.slice(i, i + 45)
    const url = `https://${host}/w/api.php?action=query&format=json&prop=pageimages`
      + `&piprop=thumbnail|original&pilicense=any&redirects=1`
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    for (let attempt = 1; attempt <= 5; attempt++) {
      try {
        const r = await fetch(url, { headers: UA })
        if (r.status === 429) { await sleep(6000 * attempt); continue }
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
    await sleep(600)
  }
  return out
}

async function main() {
  const login = await fetch(API + '/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ login: 'admin', password: 'admin' })
  }).then(x => x.json())
  const auth = { Authorization: 'Bearer ' + login.token }

  console.log('Собираю карты картинок…')
  const [enMovie, enChar, enPeople] = await Promise.all([
    pageImagesBatch('en.wikipedia.org', Object.values(MOVIE_WIKI)),
    pageImagesBatch('en.wikipedia.org', Object.values(CHAR_WIKI)),
    pageImagesBatch('en.wikipedia.org', Object.values(PEOPLE_WIKI))
  ])
  console.log(`карт: ${enMovie.size}, персонажи: ${enChar.size}, люди: ${enPeople.size}`)

  const people = await fetch(API + '/people').then(r => r.json())
  const characters = await fetch(API + '/characters').then(r => r.json())
  const movies = await fetch(API + '/movies').then(r => r.json())
  const soundtracks = await fetch(API + '/soundtracks').then(r => r.json())

  const stats = { converted: 0, kept: 0, deleted: 0, failed: 0, created: 0 }

  async function downloadBytes(url) {
    const r = await fetch(url, { headers: UA })
    if (!r.ok) throw new Error('HTTP ' + r.status)
    const buf = Buffer.from(await r.arrayBuffer())
    if (buf.length < 1500) throw new Error('file too small')
    return buf
  }

  async function uploadMinio(buf, name, mime) {
    const form = new FormData()
    form.append('file', new Blob([buf], { type: mime }), name)
    const r = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
    if (!r.ok) throw new Error('upload ' + r.status + ': ' + (await r.text()).slice(0, 100))
    return (await r.json()).id
  }

  /** заменить external media на локальную копию из freshUrl; если freshUrl нет — удалить */
  async function replaceExternal(mediaId, freshUrl, label) {
    const meta = await fetch(`${API}/media/${mediaId}`).then(r => r.json()).catch(() => null)
    if (!meta || meta.bucket !== 'external') { stats.kept++; return }
    if (!freshUrl) {
      // свежей картинки нет — удаляем мусорную
      await fetch(`${API}/media/${mediaId}`, { method: 'DELETE', headers: auth })
      stats.deleted++
      console.log(`  [-] ${label}: мусорное фото удалено`)
      return
    }
    try {
      const buf = await downloadBytes(freshUrl)
      const newId = await uploadMinio(buf, label.replace(/\s+/g, '-') + path.extname(freshUrl.split('?')[0]) || '.jpg', mimeOf(freshUrl))
      await fetch(`${API}/media/${mediaId}`, { method: 'DELETE', headers: auth })
      stats.converted++
      return newId
    } catch (e) {
      console.log(`  [-] ${label}: ${e.message}`)
      stats.failed++
      return null
    }
  }

  // ---------- люди ----------
  for (const p of people) {
    const freshUrl = enPeople.get(norm(PEOPLE_WIKI[p.slug] || ''))
    try {
      const imgs = await fetch(`${API}/people/${p.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary) || imgs[0]
      if (!primary) {
        if (freshUrl) {
          const buf = await downloadBytes(freshUrl)
          const mediaId = await uploadMinio(buf, p.slug + path.extname(freshUrl.split('?')[0]), mimeOf(freshUrl))
          await fetch(`${API}/person-images`, {
            method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ personId: p.id, mediaObjectId: mediaId, role: 'PORTRAIT', altText: p.fullName, sortOrder: 1, primary: true })
          })
          stats.created++
          console.log('  [+] person ' + p.slug)
        } else stats.deleted++
        continue
      }
      const meta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
      if (meta.bucket === 'external') {
        const newId = await replaceExternal(primary.mediaObjectId, freshUrl, 'person ' + p.slug)
        if (newId) {
          await fetch(`${API}/person-images/${primary.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ personId: p.id, mediaObjectId: newId, role: primary.role, altText: primary.altText || p.fullName, sortOrder: primary.sortOrder, primary: primary.primary })
          })
        }
      }
    } catch (e) { console.log('  person ' + p.slug + ': ' + e.message); stats.failed++ }
    await sleep(150)
  }

  // ---------- персонажи ----------
  for (const c of characters) {
    const freshUrl = enChar.get(norm(CHAR_WIKI[c.slug] || ''))
    try {
      const imgs = await fetch(`${API}/characters/${c.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary) || imgs[0]
      if (!primary) {
        if (freshUrl) {
          const buf = await downloadBytes(freshUrl)
          const mediaId = await uploadMinio(buf, c.slug + path.extname(freshUrl.split('?')[0]), mimeOf(freshUrl))
          await fetch(`${API}/character-images`, {
            method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ characterId: c.id, mediaObjectId: mediaId, role: 'PORTRAIT', altText: c.name, sortOrder: 1, primary: true })
          })
          stats.created++
          console.log('  [+] character ' + c.slug)
        } else stats.deleted++
        continue
      }
      const meta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
      if (meta.bucket === 'external') {
        const newId = await replaceExternal(primary.mediaObjectId, freshUrl, 'character ' + c.slug)
        if (newId) {
          await fetch(`${API}/character-images/${primary.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ characterId: c.id, mediaObjectId: newId, role: primary.role, altText: primary.altText || c.name, sortOrder: primary.sortOrder, primary: primary.primary })
          })
        }
      }
    } catch (e) { console.log('  character ' + c.slug + ': ' + e.message); stats.failed++ }
    await sleep(150)
  }

  // ---------- фильмы: постеры ----------
  for (const m of movies) {
    const freshUrl = enMovie.get(norm(MOVIE_WIKI[m.slug] || ''))
    try {
      const imgs = await fetch(`${API}/movies/${m.id}/images`).then(r => r.ok ? r.json() : [])
      const primary = imgs.find(i => i.primary && i.role === 'POSTER') || imgs.find(i => i.role === 'POSTER') || imgs[0]
      if (!primary) {
        if (freshUrl) {
          const buf = await downloadBytes(freshUrl)
          const mediaId = await uploadMinio(buf, m.slug + path.extname(freshUrl.split('?')[0]), mimeOf(freshUrl))
          await fetch(`${API}/movie-images`, {
            method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ movieId: m.id, mediaObjectId: mediaId, role: 'POSTER', altText: m.title, sortOrder: 1, primary: true })
          })
          stats.created++
          console.log('  [+] movie ' + m.slug)
        } else stats.deleted++
        continue
      }
      const meta = await fetch(`${API}/media/${primary.mediaObjectId}`).then(r => r.json())
      if (meta.bucket === 'external') {
        const newId = await replaceExternal(primary.mediaObjectId, freshUrl, 'movie ' + m.slug)
        if (newId) {
          await fetch(`${API}/movie-images/${primary.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ movieId: m.id, mediaObjectId: newId, role: primary.role, altText: primary.altText || m.title, sortOrder: primary.sortOrder, primary: primary.primary })
          })
        }
      }
    } catch (e) { console.log('  movie ' + m.slug + ': ' + e.message); stats.failed++ }
    await sleep(150)
  }

  // ---------- саундтреки: обложки ----------
  for (const st of soundtracks) {
    const movie = movies.find(m => m.id === st.movieId)
    const freshUrl = movie ? enMovie.get(norm(MOVIE_WIKI[movie.slug] || '')) : null
    try {
      if (!st.coverMediaId) {
        if (freshUrl) {
          const buf = await downloadBytes(freshUrl)
          const mediaId = await uploadMinio(buf, 'cover-' + st.id + path.extname(freshUrl.split('?')[0]), mimeOf(freshUrl))
          await fetch(`${API}/soundtracks/${st.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ movieId: st.movieId, title: st.title, composerId: st.composerId, releaseDate: st.releaseDate, coverMediaId: mediaId })
          })
          stats.created++
          console.log('  [+] cover ' + st.id)
        } else stats.deleted++
        continue
      }
      const meta = await fetch(`${API}/media/${st.coverMediaId}`).then(r => r.json())
      if (meta.bucket === 'external') {
        const newId = await replaceExternal(st.coverMediaId, freshUrl, 'cover ' + st.id)
        if (newId) {
          await fetch(`${API}/soundtracks/${st.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ movieId: st.movieId, title: st.title, composerId: st.composerId, releaseDate: st.releaseDate, coverMediaId: newId })
          })
        }
      }
    } catch (e) { console.log('  cover ' + st.id + ': ' + e.message); stats.failed++ }
    await sleep(150)
  }

  // ---------- треки: аудио ----------
  for (const st of soundtracks) {
    try {
      const tracks = await fetch(`${API}/soundtracks/${st.id}/tracks`).then(r => r.json())
      for (const t of tracks) {
        if (!t.audioMediaId) continue
        const meta = await fetch(`${API}/media/${t.audioMediaId}`).then(r => r.json()).catch(() => null)
        if (!meta || meta.bucket !== 'external') { stats.kept++; continue }
        try {
          const buf = await downloadBytes(meta.objectKey)
          const newId = await uploadMinio(buf, 'track-' + t.id + '.oga', meta.mimeType)
          await fetch(`${API}/tracks/${t.id}`, {
            method: 'PUT', headers: { ...auth, 'Content-Type': 'application/json' },
            body: JSON.stringify({ soundtrackId: st.id, title: t.title, trackNumber: t.trackNumber, durationSeconds: t.durationSeconds, artistName: t.artistName, audioMediaId: newId })
          })
          await fetch(`${API}/media/${t.audioMediaId}`, { method: 'DELETE', headers: auth })
          stats.converted++
        } catch (e) { console.log(`  [-] track ${t.id}: ${e.message}`); stats.failed++ }
        await sleep(250)
      }
    } catch (e) { console.log('  tracks ' + st.id + ': ' + e.message); stats.failed++ }
  }

  console.log(`\nИТОГ: заменено ${stats.converted}, оставлено как было ${stats.kept}, удалено мусорных ${stats.deleted}, создано новых ${stats.created}, ошибок ${stats.failed}`)
}

main().catch(e => { console.error(e); process.exit(1) })
