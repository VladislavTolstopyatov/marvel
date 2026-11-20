// Генерирует миграцию V8__seed_external_images_and_facts.sql:
//   - реальные постеры фильмов и фото актёров/персонажей с Wikipedia (external URL);
//   - свободные аудиотреки с Wikimedia Commons для плеера;
//   - дополнительные факты о съёмках.
// Скрипт-генератор: запускается один раз, результат — SQL-файл в db/migration.
//   node scripts/fetch-external-media.mjs
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V8__seed_external_images_and_facts.sql')

// ---------- карты slug -> статья в Википедии ----------
const MOVIE_PAGES = {
  'iron-man': 'Iron Man (2008 film)',
  'the-incredible-hulk': 'The Incredible Hulk (film)',
  'iron-man-2': 'Iron Man 2',
  'thor': 'Thor (film)',
  'captain-america-first-avenger': 'Captain America: The First Avenger',
  'the-avengers': 'The Avengers (2012 film)',
  'iron-man-3': 'Iron Man 3',
  'thor-the-dark-world': 'Thor: The Dark World',
  'captain-america-the-winter-soldier': 'Captain America: The Winter Soldier',
  'guardians-of-the-galaxy': 'Guardians of the Galaxy (film)',
  'avengers-age-of-ultron': 'Avengers: Age of Ultron',
  'ant-man': 'Ant-Man (film)',
  'captain-america-civil-war': 'Captain America: Civil War',
  'doctor-strange': 'Doctor Strange (2016 film)',
  'guardians-of-the-galaxy-vol-2': 'Guardians of the Galaxy Vol. 2',
  'spider-man-homecoming': 'Spider-Man: Homecoming',
  'thor-ragnarok': 'Thor: Ragnarok',
  'black-panther': 'Black Panther (film)',
  'avengers-infinity-war': 'Avengers: Infinity War',
  'ant-man-and-the-wasp': 'Ant-Man and the Wasp',
  'captain-marvel': 'Captain Marvel (film)',
  'avengers-endgame': 'Avengers: Endgame',
  'spider-man-far-from-home': 'Spider-Man: Far From Home',
  'black-widow': 'Black Widow (2021 film)',
  'shang-chi': 'Shang-Chi and the Legend of the Ten Rings',
  'eternals': 'Eternals (film)',
  'spider-man-no-way-home': 'Spider-Man: No Way Home',
  'doctor-strange-multiverse-of-madness': 'Doctor Strange in the Multiverse of Madness',
  'thor-love-and-thunder': 'Thor: Love and Thunder',
  'black-panther-wakanda-forever': 'Black Panther: Wakanda Forever',
  'ant-man-and-the-wasp-quantumania': 'Ant-Man and the Wasp: Quantumania',
  'guardians-of-the-galaxy-vol-3': 'Guardians of the Galaxy Vol. 3',
  'the-marvels': 'The Marvels',
  'deadpool-and-wolverine': 'Deadpool & Wolverine',
  'captain-america-brave-new-world': 'Captain America: Brave New World',
  'thunderbolts': 'Thunderbolts*',
  'fantastic-four-first-steps': 'The Fantastic Four: First Steps',
}

const CHARACTER_PAGES = {
  'tony-stark': 'Tony Stark (Marvel Cinematic Universe)',
  'steve-rogers': 'Steve Rogers (Marvel Cinematic Universe)',
  'natasha-romanoff': 'Black Widow (Marvel Cinematic Universe)',
  'thor-odinson': 'Thor (Marvel Cinematic Universe)',
  'bruce-banner': 'Bruce Banner (Marvel Cinematic Universe)',
  'clint-barton': 'Clint Barton (Marvel Cinematic Universe)',
  'loki': 'Loki (Marvel Cinematic Universe)',
  'nick-fury': 'Nick Fury (Marvel Cinematic Universe)',
  'pepper-potts': 'Pepper Potts (Marvel Cinematic Universe)',
  'james-rhodes': 'War Machine (Marvel Cinematic Universe)',
  'peter-parker': 'Peter Parker (Marvel Cinematic Universe)',
  'stephen-strange': 'Doctor Strange (Marvel Cinematic Universe)',
  'wanda-maximoff': 'Wanda Maximoff (Marvel Cinematic Universe)',
  'vision': 'Vision (Marvel Cinematic Universe)',
  'sam-wilson': 'Sam Wilson (Marvel Cinematic Universe)',
  'bucky-barnes': 'Bucky Barnes (Marvel Cinematic Universe)',
  'tchalla': "T'Challa (Marvel Cinematic Universe)",
  'shuri': 'Shuri (Marvel Cinematic Universe)',
  'carol-danvers': 'Carol Danvers (Marvel Cinematic Universe)',
  'peter-quill': 'Star-Lord (Marvel Cinematic Universe)',
  'gamora': 'Gamora (Marvel Cinematic Universe)',
  'drax': 'Drax the Destroyer (Marvel Cinematic Universe)',
  'rocket': 'Rocket (Marvel Cinematic Universe)',
  'groot': 'Groot (Marvel Cinematic Universe)',
  'scott-lang': 'Scott Lang (Marvel Cinematic Universe)',
  'hope-van-dyne': 'Wasp (Marvel Cinematic Universe)',
  'thanos': 'Thanos (Marvel Cinematic Universe)',
  'shang-chi': 'Shang-Chi (Marvel Cinematic Universe)',
  'yelena-belova': 'Yelena Belova (Marvel Cinematic Universe)',
  'wong': 'Wong (Marvel Cinematic Universe)',
  'reed-richards': 'Mister Fantastic (Marvel Cinematic Universe)',
  'sue-storm': 'Invisible Woman (Marvel Cinematic Universe)',
  'johnny-storm': 'Human Torch (Marvel Cinematic Universe)',
  'ben-grimm': 'Thing (Marvel Cinematic Universe)',
}

const PEOPLE_PAGES = {
  'robert-downey-jr': 'Robert Downey Jr.',
  'chris-evans': 'Chris Evans',
  'scarlett-johansson': 'Scarlett Johansson',
  'chris-hemsworth': 'Chris Hemsworth',
  'mark-ruffalo': 'Mark Ruffalo',
  'jeremy-renner': 'Jeremy Renner',
  'tom-hiddleston': 'Tom Hiddleston',
  'samuel-l-jackson': 'Samuel L. Jackson',
  'gwyneth-paltrow': 'Gwyneth Paltrow',
  'terrence-howard': 'Terrence Howard',
  'edward-norton': 'Edward Norton',
  'tom-holland': 'Tom Holland',
  'benedict-cumberbatch': 'Benedict Cumberbatch',
  'elizabeth-olsen': 'Elizabeth Olsen',
  'chadwick-boseman': 'Chadwick Boseman',
  'brie-larson': 'Brie Larson',
  'chris-pratt': 'Chris Pratt',
  'zoe-saldana': 'Zoe Saldana',
  'dave-bautista': 'Dave Bautista',
  'paul-rudd': 'Paul Rudd',
  'evangeline-lilly': 'Evangeline Lilly',
  'sebastian-stan': 'Sebastian Stan',
  'anthony-mackie': 'Anthony Mackie',
  'letitia-wright': 'Letitia Wright',
  'josh-brolin': 'Josh Brolin',
  'jon-favreau': 'Jon Favreau',
  'kenneth-branagh': 'Kenneth Branagh',
  'joe-johnston': 'Joe Johnston',
  'joss-whedon': 'Joss Whedon',
  'shane-black': 'Shane Black',
  'anthony-russo': 'Anthony Russo (filmmaker)',
  'joe-russo': 'Joe Russo (filmmaker)',
  'james-gunn': 'James Gunn',
  'peyton-reed': 'Peyton Reed',
  'scott-derrickson': 'Scott Derrickson',
  'jon-watts': 'Jon Watts (filmmaker)',
  'taika-waititi': 'Taika Waititi',
  'ryan-coogler': 'Ryan Coogler',
  'ramin-djawadi': 'Ramin Djawadi',
  'alan-silvestri': 'Alan Silvestri',
  'brian-tyler': 'Brian Tyler (composer)',
  'michael-giacchino': 'Michael Giacchino',
  'ludwig-goransson': 'Ludwig Göransson',
  'danny-elfman': 'Danny Elfman',
  'florence-pugh': 'Florence Pugh',
  'simu-liu': 'Simu Liu',
  'benedict-wong': 'Benedict Wong',
  'pedro-pascal': 'Pedro Pascal',
  'vanessa-kirby': 'Vanessa Kirby',
}

// ---------- дополнительные факты (sort_order 100+, встают после существующих) ----------
const EXTRA_FACTS = [
  ['iron-man', 'Стэн Ли появился в камео: Тони Старк принимает его за Хью Хефнера.'],
  ['iron-man', 'Marvel вложила в фильм практически всё — при провале студия должна была продать права на ключевых героев.'],
  ['the-incredible-hulk', 'В финале появляется Тони Старк — первая сквозная связка между фильмами молодой вселенной.'],
  ['iron-man-2', 'Сэм Рокуэлл пробовался на роль Тони Старка ещё в первом фильме — здесь он сыграл конкурента Джастина Хаммера.'],
  ['thor', 'Дизайн Асгарда вдохновлён работами Джека Кирби — художника, придумавшего Тора в комиксах.'],
  ['captain-america-first-avenger', 'Действие начинается в 1942-м: фильм — «предыстория» всей киновселенной, поэтому в хронологии идёт первым.'],
  ['the-avengers', 'Ник Фьюри впервые появился в пост-титровой сцене «Железного человека» (2008) — с этого разговора и начался проект «Мстители».'],
  ['iron-man-3', 'Фильм основан на комикс-арке «Extremis» Уоррена Эллиса — источник наноброни и регенерации.'],
  ['thor-the-dark-world', 'Малекита играл Кристофер Экклстон (Девятый Доктор «Доктора Кто») — грим занимал несколько часов ежедневно.'],
  ['captain-america-the-winter-soldier', 'Роберт Редфорд согласился на роль Пирса именно потому, что фильм был политическим триллером, а не «просто блокбастером».'],
  ['guardians-of-the-galaxy', 'Камео Стэна Ли, которого несёт Грут, — любимое камео режиссёра Джеймса Ганна.'],
  ['avengers-age-of-ultron', 'Пол Беттани озвучивал Джарвиса с первого «Железного человека» — и в этом фильме сам стал Вуженом.'],
  ['ant-man', 'Сценарий построен как классический фильм-ограбление (heist): команда, план, «последний рейд».'],
  ['captain-america-civil-war', 'Противостояние героев основано на комикс-событии «Civil War» 2006 года о регистрации людей со сверхспособностями.'],
  ['doctor-strange', 'Зеркальное измерение в Нью-Йорке стало одним из самых сложных VFX-эпизодов студии на тот момент.'],
  ['guardians-of-the-galaxy-vol-2', 'Сильвестр Сталлоне сыграл Стакара Огорда — камео, вернувшееся в третьей части трилогии.'],
  ['spider-man-homecoming', 'Питер живёт в Квинсе, а не на Манхэттене — дань уважения оригинальным комиксам Стэна Ли и Стива Дитко.'],
  ['thor-ragnarok', 'Джефф Голдблюм импровизировал большинство реплик Грандмастера прямо на площадке.'],
  ['avengers-infinity-war', '«Война бесконечности» и «Финал» снимались подряд, с небольшим перерывом, единым съёмочным периодом.'],
  ['captain-marvel', 'Действие происходит в 1995-м — фильм закрывает «пропущенное звено» между Капитаном Америка и Мстителями.'],
  ['avengers-endgame', 'Для сцен из разных таймлайнов актёры носили парики и накладки: «Финал» пересекается с событиями почти всех предыдущих фильмов.'],
  ['spider-man-far-from-home', 'Дж. К. Симмонс вернулся к роли Джея Джоны Джеймсона — впервые со времён трилогии Сэма Рэйми.'],
  ['black-widow', 'Сёстры-«семья» Беловой — Рэй, Мелина, Алексей Шостаков — объединяют сюжет с серией комиксов о Чёрной вдове.'],
  ['shang-chi', 'Десять колец в фильме светятся иначе, чем в комиксах: дизайн придумали заново под живую актёрскую игру.'],
  ['eternals', 'Сцены древних цивилизаций снимались в реальных локациях — от Канарских островов до Лондона.'],
  ['spider-man-no-way-home', 'Секрет возвращения предыдущих Человеков-пауков держали даже от большинства съёмочной группы.'],
  ['doctor-strange-multiverse-of-madness', 'В фильме впервые в MCU показана «освещённая» версия организации Иллюминатов.'],
  ['thor-love-and-thunder', 'Козы Таннгризнир и Таннгност тянут колесницу Тора — их сделали комбинацией живых коз и графики.'],
  ['black-panther-wakanda-forever', 'Подводные декорации Талокана строили в огромных резервуарах с водой — актёры тренировались на задержке дыхания.'],
  ['ant-man-and-the-wasp-quantumania', 'Квантомания — самый «зелёный» фильм фазы: почти всё действие снято на хромакее.'],
  ['guardians-of-the-galaxy-vol-3', 'Дрейфующие «живые» планеты и животные Стражей — отсылки к классике космической оперы 80-х.'],
  ['the-marvels', 'Камала Хан рисует своих врагов как супергероев — эти «комиксные» вставки снимали как анимацию в стиле её скетчбука.'],
  ['deadpool-and-wolverine', 'В фильме масса камео из прошлых фильмов Fox — включая variations Дэдпула, сыгранных каскадёрами самого Рейнольдса.'],
  ['captain-america-brave-new-world', 'Сэм Уилсон — первый Капитан Америка без сыворотки суперсолдата: только навыки, щит и костюм.'],
  ['thunderbolts', 'Сценаристы называют фильм «анти-Мстителями»: команда собрана из второстепенных и переосмысленных персонажей.'],
  ['fantastic-four-first-steps', 'Роботы-помощники и ретро-техника семьи сделаны в духе «Мира будущего» Диснея 1960-х.'],
]

// ---------- сеть ----------
async function wikiSummary(title) {
  const url = 'https://en.wikipedia.org/api/rest_v1/page/summary/' + encodeURIComponent(title)
  for (let attempt = 1; attempt <= 3; attempt++) {
    try {
      const r = await fetch(url, { headers: { 'User-Agent': 'marvel-catalog-seed/1.0 (contact: local script)' } })
      if (r.status === 429 || r.status >= 500) {
        await new Promise(res => setTimeout(res, 800 * attempt))
        continue
      }
      if (!r.ok) {
        console.log('  [wiki] ' + r.status + ' for ' + title)
        return null
      }
      const j = await r.json()
      return j.originalimage?.source || j.thumbnail?.source || null
    } catch (e) {
      await new Promise(res => setTimeout(res, 500 * attempt))
    }
  }
  return null
}

/** 404 -> подбираем лучшую статью через поиск и пробуем её. */
async function wikiImage(title) {
  let img = await wikiSummary(title)
  if (img) return img
  try {
    const s = await fetch('https://en.wikipedia.org/w/api.php?action=query&format=json'
      + '&list=search&srsearch=' + encodeURIComponent(title) + '&srlimit=1&srnamespace=0',
      { headers: { 'User-Agent': 'marvel-catalog-seed/1.0 (contact: local script)' } })
    const j = await s.json()
    const foundTitle = j?.query?.search?.[0]?.title
    if (foundTitle && foundTitle !== title) {
      img = await wikiSummary(foundTitle)
    }
  } catch { /* оставляем null */ }
  return img
}

async function commonsAudio() {
  const searches = ['filetype:audio piano', 'filetype:audio guitar classical', 'filetype:audio orchestra']
  const out = []
  for (const query of searches) {
    if (out.length >= 12) break
    const url = 'https://commons.wikimedia.org/w/api.php?action=query&format=json'
      + '&generator=search&gsrsearch=' + encodeURIComponent(query)
      + '&gsrlimit=15&gsrnamespace=6&prop=imageinfo&iiprop=url|mime'
    try {
      const r = await fetch(url, { headers: { 'User-Agent': 'marvel-catalog-seed/1.0 (contact: local script)' } })
      const j = await r.json()
      const pages = Object.values(j?.query?.pages || {})
      for (const p of pages) {
        const info = p.imageinfo?.[0]
        const playable = info && (info.mime === 'application/ogg' || info.mime?.startsWith('audio/'))
        if (info && playable && typeof info.url === 'string' && !out.includes(info.url)) {
          out.push(info.url)
        }
      }
    } catch {
      // пропускаем — треки останутся без аудио
    }
  }
  return out
}

function mimeOf(url) {
  const u = url.toLowerCase().split('?')[0]
  if (u.endsWith('.png')) return 'image/png'
  if (u.endsWith('.webp')) return 'image/webp'
  if (u.endsWith('.gif')) return 'image/gif'
  if (u.endsWith('.svg')) return 'image/svg+xml'
  if (u.endsWith('.ogg') || u.endsWith('.oga')) return 'audio/ogg'
  if (u.endsWith('.wav')) return 'audio/wav'
  if (u.endsWith('.mp3')) return 'audio/mpeg'
  if (u.endsWith('.mid') || u.endsWith('.midi')) return 'audio/midi'
  return 'image/jpeg'
}

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

// ---------- сборка ----------
async function main() {
  console.log('Получаю изображения с Wikipedia…')

  const movies = Object.entries(MOVIE_PAGES)
  const characters = Object.entries(CHARACTER_PAGES)
  const people = Object.entries(PEOPLE_PAGES)

  const queue = []
  for (const [slug, title] of movies) queue.push({ kind: 'movie', slug, title })
  for (const [slug, title] of characters) queue.push({ kind: 'character', slug, title })
  for (const [slug, title] of people) queue.push({ kind: 'person', slug, title })

  const found = new Map() // slug -> url
  let done = 0

  // строго последовательно: параллельные HTTPS-запросы к Wikipedia
  // на этой машине часто обрываются (см. preferIPv4Stack в README)
  for (const job of queue) {
    const url = await wikiImage(job.title)
    if (url) found.set(job.slug, url)
    done++
    if (done % 20 === 0) console.log(`  ${done}/${queue.length}…`)
  }

  const logo = found.get('tony-stark') // запасное фото, если статья не нашлась
  let misses = 0
  for (const job of [...movies.map(m => m[0]), ...characters.map(c => c[0]), ...people.map(p => p[0])]) {
    if (!found.has(job)) { found.set(job, logo); misses++ }
  }
  console.log(`изображений получено: ${found.size}, замен на запасной логотип: ${misses}`)

  const audio = await commonsAudio()
  console.log(`свободных аудиофайлов с Commons: ${audio.length}`)

  // ---------- генерация SQL ----------
  const lines = []
  lines.push(`-- ============================================================================`)
  lines.push(`-- V8: реальные изображения (Wikipedia, external URL) + дополнительные факты +`)
  lines.push(`-- свободные аудиотреки (Wikimedia Commons) для плеера.`)
  lines.push(`--`)
  lines.push(`-- Внешние записи: bucket = 'external', object_key = полный URL источника.`)
  lines.push(`-- GET /api/media/{id}/content отдаёт на такие записи 302-редирект, поэтому`)
  lines.push(`-- <img> и <audio> фронтенда работают без изменений.`)
  lines.push(`-- Сгенерировано скриптом scripts/fetch-external-media.mjs (данные Wikipedia).`)
  lines.push(`-- ============================================================================`)
  lines.push(``)
  lines.push(`-- ---------- 1. снимаем цветные заглушки (обложки и аудио отцепляем от FK) ----------`)
  lines.push(`update soundtracks set cover_media_id = null;`)
  lines.push(`update tracks set audio_media_id = null;`)
  lines.push(`delete from movie_images;`)
  lines.push(`delete from character_images;`)
  lines.push(`delete from person_images;`)
  lines.push(`delete from media_objects;`)
  lines.push(``)

  // 2. внешние media_objects
  lines.push(`-- ---------- 2. внешние изображения (Wikipedia) ----------`)
  lines.push(`-- одна картинка может обслуживать несколько сущностей (фолбэк-логотип) — дубликаты пропускаем`)
  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const mediaValues = []
  const seenUrls = new Set()
  const addMedia = (url) => {
    if (url && !seenUrls.has(url)) {
      seenUrls.add(url)
      mediaValues.push(["external", url])
    }
  }
  for (const [slug] of movies) addMedia(found.get(slug))
  for (const [slug] of characters) addMedia(found.get(slug))
  for (const [slug] of people) addMedia(found.get(slug))
  for (const url of audio) addMedia(url)
  lines.push(mediaValues.map(([b, u]) => `    (${q(b)}, ${q(u)}, ${q(mimeOf(u))}, 0)`).join(',\n')
    + '\non conflict (bucket, object_key) do nothing;')
  lines.push(``)

  // 3. постеры фильмов
  lines.push(`-- ---------- 3. постеры фильмов ----------`)
  lines.push(`insert into movie_images (movie_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select m.id, mo.id, 'poster', m.title, 1, true`)
  lines.push(`from (values`)
  lines.push(movies.map(([slug]) => {
    const url = found.get(slug)
    return `    (${q(slug)}, ${q(url)})`
  }).join(',\n'))
  lines.push(`) as p(movie_slug, url)`)
  lines.push(`join movies m on m.slug = p.movie_slug`)
  lines.push(`join media_objects mo on mo.object_key = p.url and mo.bucket = 'external';`)
  lines.push(``)

  // 4. портреты персонажей
  lines.push(`-- ---------- 4. портреты персонажей ----------`)
  lines.push(`insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select c.id, mo.id, 'portrait', c.name, 1, true`)
  lines.push(`from (values`)
  lines.push(characters.map(([slug]) => {
    const url = found.get(slug)
    return `    (${q(slug)}, ${q(url)})`
  }).join(',\n'))
  lines.push(`) as p(char_slug, url)`)
  lines.push(`join characters c on c.slug = p.char_slug`)
  lines.push(`join media_objects mo on mo.object_key = p.url and mo.bucket = 'external';`)
  lines.push(``)

  // 5. портреты людей
  lines.push(`-- ---------- 5. портреты людей ----------`)
  lines.push(`insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select p.id, mo.id, 'portrait', p.full_name, 1, true`)
  lines.push(`from (values`)
  lines.push(people.map(([slug]) => {
    const url = found.get(slug)
    return `    (${q(slug)}, ${q(url)})`
  }).join(',\n'))
  lines.push(`) as pv(person_slug, url)`)
  lines.push(`join people p on p.slug = pv.person_slug`)
  lines.push(`join media_objects mo on mo.object_key = pv.url and mo.bucket = 'external';`)
  lines.push(``)

  // 6. обложки саундтреков = постер фильма
  lines.push(`-- ---------- 6. обложки саундтреков ----------`)
  lines.push(`update soundtracks s`)
  lines.push(`set cover_media_id = mo.id`)
  lines.push(`from (values`)
  lines.push(movies.map(([slug]) => `    (${q(slug)}, ${q(found.get(slug))})`).join(',\n'))
  lines.push(`) as c(movie_slug, url)`)
  lines.push(`join movies m on m.slug = c.movie_slug`)
  lines.push(`join media_objects mo on mo.object_key = c.url and mo.bucket = 'external'`)
  lines.push(`where s.movie_id = m.id;`)
  lines.push(``)

  // 7. аудио треков (свободные записи с Commons, циклично по всем трекам)
  if (audio.length) {
    lines.push(`-- ---------- 7. аудио треков (свободные записи Wikimedia Commons) ----------`)
    lines.push(`update tracks t`)
    lines.push(`set audio_media_id = (select mo.id from media_objects mo where mo.object_key = ta.url)`)
    lines.push(`from (values`)
    const trackRows = []
    let n = 0
    for (const [slug] of movies) {
      // порядок треков не важен для привязки — нумеруем по 1..3 как в V5/V7
      for (const num of [1, 2, 3]) {
        trackRows.push([slug, num, audio[n % audio.length]])
        n++
      }
    }
    lines.push(trackRows.map(([slug, num, url]) => `    (${q(slug)}, ${num}, ${q(url)})`).join(',\n'))
    lines.push(`) as ta(movie_slug, num, url)`)
    lines.push(`join movies m on m.slug = ta.movie_slug`)
    lines.push(`join soundtracks s on s.movie_id = m.id`)
    lines.push(`where t.soundtrack_id = s.id and t.track_number = ta.num;`)
    lines.push(``)
  }

  // 8. дополнительные факты
  lines.push(`-- ---------- 8. дополнительные факты о съёмках ----------`)
  lines.push(`insert into movie_facts (movie_id, body, sort_order)`)
  lines.push(`select m.id, f.body, f.sort_order`)
  lines.push(`from (values`)
  lines.push(EXTRA_FACTS.map(([slug, body], i) => `    (${q(slug)}, ${101 + i}, ${q(body)})`).join(',\n'))
  lines.push(`) as f(movie_slug, sort_order, body)`)
  lines.push(`join movies m on m.slug = f.movie_slug;`)

  fs.writeFileSync(outFile, lines.join('\n') + '\n', 'utf8')
  console.log('миграция записана: ' + outFile)
}

main().catch(e => { console.error(e); process.exit(1) })
