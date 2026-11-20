// Разовый генератор SQL-фрагмента для миграции V9:
//   - новые актёры (57) + их портреты с Wikipedia (external);
//   - постер фильма «Человек-паук: Новый день» (external).
// Запуск: node scripts/fetch-v9-people.mjs
// Результат: scripts/v9-people.part.sql
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const out = path.join(path.dirname(fileURLToPath(import.meta.url)), 'v9-people.part.sql')

// [slug, RU имя, рождение, смерть, место, статья в Википедии]
const NEW_PEOPLE = [
  ['jeff-bridges', 'Джефф Бриджес', '1949-12-04', null, 'Лос-Анджелес, США', 'Jeff Bridges'],
  ['sam-rockwell', 'Сэм Рокуэлл', '1968-11-05', null, 'Дейли-Сити, США', 'Sam Rockwell'],
  ['liv-tyler', 'Лив Тайлер', '1977-07-01', null, 'Нью-Йорк, США', 'Liv Tyler'],
  ['tim-roth', 'Тим Рот', '1961-05-14', null, 'Лондон, Великобритания', 'Tim Roth'],
  ['william-hurt', 'Уильям Хёрт', '1950-03-20', '2022-03-13', 'Вашингтон, США', 'William Hurt'],
  ['anthony-hopkins', 'Энтони Хопкинс', '1937-12-31', null, 'Маргам, Уэльс', 'Anthony Hopkins'],
  ['natalie-portman', 'Натали Портман', '1981-06-09', null, 'Иерусалим, Израиль', 'Natalie Portman'],
  ['idris-elba', 'Идрис Эльба', '1972-09-06', null, 'Лондон, Великобритания', 'Idris Elba'],
  ['hayley-atwell', 'Хейли Этвелл', '1982-04-05', null, 'Лондон, Великобритания', 'Hayley Atwell'],
  ['cobie-smulders', 'Коби Смалдерс', '1982-04-03', null, 'Ванкувер, Канада', 'Cobie Smulders'],
  ['guy-pearce', 'Гай Пирс', '1967-10-05', null, 'Или, Великобритания', 'Guy Pearce'],
  ['ben-kingsley', 'Бен Кингсли', '1943-12-31', null, 'Скарборо, Великобритания', 'Ben Kingsley'],
  ['don-cheadle', 'Дон Чидл', '1964-11-29', null, 'Канзас-Сити, США', 'Don Cheadle'],
  ['robert-redford', 'Роберт Редфорд', '1936-08-18', null, 'Санта-Моника, США', 'Robert Redford'],
  ['emily-vancamp', 'Эмили ВанКэмп', '1986-05-12', null, 'Порт-Перри, Канада', 'Emily VanCamp'],
  ['bradley-cooper', 'Брэдли Купер', '1975-01-05', null, 'Филадельфия, США', 'Bradley Cooper'],
  ['vin-diesel', 'Вин Дизель', '1967-07-18', null, 'Нью-Йорк, США', 'Vin Diesel'],
  ['paul-bettany', 'Пол Беттани', '1971-05-27', null, 'Лондон, Великобритания', 'Paul Bettany'],
  ['aaron-taylor-johnson', 'Аарон Тейлор-Джонсон', '1990-06-13', null, 'Хай-Уиком, Великобритания', 'Aaron Taylor-Johnson'],
  ['michael-douglas', 'Майкл Дуглас', '1944-09-25', null, 'Нью-Брансуик, США', 'Michael Douglas'],
  ['michelle-pfeiffer', 'Мишель Пфайффер', '1958-04-29', null, 'Санта-Ана, США', 'Michelle Pfeiffer'],
  ['corey-stoll', 'Кори Столл', '1976-03-14', null, 'Нью-Йорк, США', 'Corey Stoll'],
  ['cate-blanchett', 'Кейт Бланшетт', '1969-05-14', null, 'Мельбурн, Австралия', 'Cate Blanchett'],
  ['tessa-thompson', 'Тесса Томпсон', '1983-10-03', null, 'Лос-Анджелес, США', 'Tessa Thompson'],
  ['michael-b-jordan', 'Майкл Б. Джордан', '1987-02-09', null, 'Санта-Ана, США', 'Michael B. Jordan'],
  ['lupita-nyongo', 'Лупита Нионго', '1983-03-01', null, 'Мехико, Мексика', "Lupita Nyong'o"],
  ['danai-gurira', 'Данай Гурира', '1978-02-14', null, 'Гриннелл, США', 'Danai Gurira'],
  ['chiwetel-ejiofor', 'Чиветел Эджиофор', '1977-10-07', null, 'Лондон, Великобритания', 'Chiwetel Ejiofor'],
  ['rachel-mcadams', 'Рэйчел Макадамс', '1978-11-17', null, 'Лондон, Канада', 'Rachel McAdams'],
  ['marisa-tomei', 'Мариса Томей', '1964-12-04', null, 'Бруклин, США', 'Marisa Tomei'],
  ['jacob-batalon', 'Джейкоб Баталон', '1996-06-06', null, 'Гонолулу, США', 'Jacob Batalon'],
  ['zendaya', 'Зендея', '1996-09-01', null, 'Окленд, США', 'Zendaya'],
  ['michael-keaton', 'Майкл Китон', '1951-09-05', null, 'Пенсильвания, США', 'Michael Keaton'],
  ['jake-gyllenhaal', 'Джейк Джилленхол', '1980-12-19', null, 'Лос-Анджелес, США', 'Jake Gyllenhaal'],
  ['tony-leung', 'Тони Люн Чу-Вай', '1962-06-27', null, 'Гонконг', 'Tony Leung Chiu-wai'],
  ['awkwafina', 'Авквафина', '1988-11-02', null, 'Нью-Йорк, США', 'Awkwafina'],
  ['richard-madden', 'Ричард Мэдден', '1986-06-18', null, 'Элгин, Шотландия', 'Richard Madden'],
  ['gemma-chan', 'Джемма Чан', '1982-11-29', null, 'Лондон, Великобритания', 'Gemma Chan'],
  ['salma-hayek', 'Сальма Хайек', '1966-09-02', null, 'Коацакоалькос, Мексика', 'Salma Hayek'],
  ['angelina-jolie', 'Анджелина Джоли', '1975-06-04', null, 'Лос-Анджелес, США', 'Angelina Jolie'],
  ['kit-harington', 'Кит Харингтон', '1986-12-26', null, 'Лондон, Великобритания', 'Kit Harington'],
  ['brian-tyree-henry', 'Брайан Тайри Генри', null, null, null, 'Brian Tyree Henry'],
  ['xochitl-gomez', 'Сочитль Гомес', null, null, 'Лос-Анджелес, США', 'Xochitl Gomez'],
  ['angela-bassett', 'Анджела Бассетт', '1958-08-04', null, 'Нью-Йорк, США', 'Angela Bassett'],
  ['tenoch-huerta', 'Теноч Уэрта', null, null, 'Мексика', 'Tenoch Huerta'],
  ['jonathan-majors', 'Джонатан Мейджорс', '1989-09-07', null, 'Даллас, США', 'Jonathan Majors'],
  ['kathryn-newton', 'Кэтрин Ньютон', null, null, 'Орландо, США', 'Kathryn Newton'],
  ['iman-vellani', 'Иман Веллани', null, null, 'Торонто, Канада', 'Iman Vellani'],
  ['teyonah-parris', 'Тейона Паррис', null, null, 'Хопкинс, США', 'Teyonah Parris'],
  ['ryan-reynolds', 'Райан Рейнольдс', '1976-10-23', null, 'Ванкувер, Канада', 'Ryan Reynolds'],
  ['hugh-jackman', 'Хью Джекман', '1968-10-12', null, 'Сидней, Австралия', 'Hugh Jackman'],
  ['harrison-ford', 'Харрисон Форд', '1942-07-13', null, 'Чикаго, США', 'Harrison Ford'],
  ['danny-ramirez', 'Дэнни Рамирес', null, null, 'Чикаго, США', 'Danny Ramirez'],
  ['wyatt-russell', 'Уайатт Расселл', '1986-07-11', null, 'Лос-Анджелес, США', 'Wyatt Russell'],
  ['david-harbour', 'Дэвид Харбор', null, null, 'Уайт-Плейнс, США', 'David Harbour'],
  ['sadie-sink', 'Сэйди Синк', '2002-04-16', null, 'Техас, США', 'Sadie Sink'],
  ['ben-mendelsohn', 'Бен Мендельсон', '1969-04-03', null, 'Мельбурн, Австралия', 'Ben Mendelsohn'],
  ['lashana-lynch', 'Лашана Линч', null, null, 'Лондон, Великобритания', 'Lashana Lynch'],
]

function q(s) {
  return "'" + String(s).replace(/'/g, "''") + "'"
}

function mimeOf(url) {
  const u = url.toLowerCase().split('?')[0]
  if (u.endsWith('.png')) return 'image/png'
  if (u.endsWith('.webp')) return 'image/webp'
  if (u.endsWith('.gif')) return 'image/gif'
  return 'image/jpeg'
}

async function wikiImage(title) {
  const url = 'https://en.wikipedia.org/api/rest_v1/page/summary/' + encodeURIComponent(title)
  for (let attempt = 1; attempt <= 3; attempt++) {
    try {
      const r = await fetch(url, { headers: { 'User-Agent': 'marvel-catalog-seed/1.0 (contact: local script)' } })
      if (r.status === 429 || r.status >= 500) {
        await new Promise(res => setTimeout(res, 800 * attempt))
        continue
      }
      if (!r.ok) return null
      const j = await r.json()
      return j.originalimage?.source || j.thumbnail?.source || null
    } catch {
      await new Promise(res => setTimeout(res, 500 * attempt))
    }
  }
  return null
}

async function main() {
  const images = new Map()
  // актёры
  for (const [slug, , , , , page] of NEW_PEOPLE) {
    const url = await wikiImage(page)
    if (url) images.set(slug, url)
  }
  // постер «Нового дня»
  const bnd = await wikiImage('Spider-Man: Brand New Day')
  if (bnd) images.set('__bnd__', bnd)

  const lines = []
  lines.push(`-- === [V9] новые актёры и их портреты (сгенерировано fetch-v9-people.mjs) ===`)
  lines.push(`insert into people (slug, full_name, birth_date, death_date, birth_place) values`)
  lines.push(NEW_PEOPLE.map(([slug, name, birth, death, place]) =>
    `    (${q(slug)}, ${q(name)}, ${birth ? q(birth) : 'null'}, ${death ? q(death) : 'null'}, ${place ? q(place) : 'null'})`
  ).join(',\n') + ';')
  lines.push(``)

  lines.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const mediaRows = []
  const seen = new Set()
  for (const url of images.values()) {
    if (!seen.has(url)) { seen.add(url); mediaRows.push(url) }
  }
  lines.push(mediaRows.map(u => `    ('external', ${q(u)}, ${q(mimeOf(u))}, 0)`).join(',\n'))
  lines.push(`on conflict (bucket, object_key) do nothing;`)
  lines.push(``)

  lines.push(`insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  lines.push(`select p.id, mo.id, 'portrait', p.full_name, 1, true`)
  lines.push(`from (values`)
  lines.push(NEW_PEOPLE.filter(([slug]) => images.has(slug)).map(([slug, name]) =>
    `    (${q(slug)}, ${q(images.get(slug))}, ${q(name)})`
  ).join(',\n'))
  lines.push(`) as pv(person_slug, url, name)`)
  lines.push(`join people p on p.slug = pv.person_slug`)
  lines.push(`join media_objects mo on mo.object_key = pv.url and mo.bucket = 'external';`)
  lines.push(``)

  if (images.has('__bnd__')) {
    lines.push(`-- постер «Человек-паук: Новый день»`)
    lines.push(`insert into movie_images (movie_id, media_object_id, role, alt_text, sort_order, is_primary)`)
    lines.push(`select m.id, mo.id, 'poster', m.title, 1, true`)
    lines.push(`from movies m`)
    lines.push(`join media_objects mo on mo.object_key = ${q(images.get('__bnd__'))} and mo.bucket = 'external'`)
    lines.push(`where m.slug = 'spider-man-brand-new-day';`)
  }

  fs.writeFileSync(out, lines.join('\n') + '\n', 'utf8')
  console.log(`готово: ${NEW_PEOPLE.length} актёров, фото получено ${images.size - (images.has('__bnd__') ? 1 : 0)}, файл: ${out}`)
}

main().catch(e => { console.error(e); process.exit(1) })
