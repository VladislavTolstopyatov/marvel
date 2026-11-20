// Генератор миграции V10__more_characters_and_images.sql:
//   - 49 новых персонажей (основные и второстепенные всех фильмов) + алиасы + связи;
//   - 18 новых актёров второстепенных ролей;
//   - реальные фото с Wikipedia (батчевые pageimages) и Fandom MCU-вики (портреты персонажей)
//     для всех, у кого картинок не было; у кого не нашлось — честное «нет фото»;
//   - каст второстепенных персонажей по фильмам.
// Запуск: node scripts/fill-missing-images.mjs   (бекенд должен работать на :8080)
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const API = 'http://127.0.0.1:8080/api'
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const outFile = path.join(root, 'src/main/resources/db/migration/V10__more_characters_and_images.sql')
const UA = { 'User-Agent': 'MarvelCatalogSeed/1.0 (https://github.com/local; contact: dev@localhost)' }
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

// ---------- новые персонажи: [slug, name, real_name, bio, species, first_app, aliases[], fandom|wiki titles[]] ----------
const NEW_CHARACTERS = [
  ['obadiah-stane', 'Обадия Стейн', 'Обадия Стейн', 'Бизнес-партнёр и наставник Говарда Старка, сооснователь Stark Industries. После смерти Говарда мечтал вернуть компанию и продал технологии теневому рынку.', 'Человек', 'Iron Man #120 (1979)', [], ['Obadiah Stane', 'Obadiah Stane (Marvel Cinematic Universe)']],
  ['ivan-vanko', 'Иван Ванко', 'Иван Антонович Ванко', 'Сын Антона Ванко, старого партнёра Говарда Старка. Воссоздал дуговой реактор и построил собственные хлысты-молнии ради мести Старкам.', 'Человек', 'Tales of Suspense #97 (1968)', ['Хлыст'], ['Whiplash', 'Whiplash (Marvel Cinematic Universe)']],
  ['justin-hammer', 'Джастин Хаммер', 'Джастин Хаммер', 'Магнат оборонной промышленности и конкурент Старка, готовый работать со злодеями ради военных контрактов.', 'Человек', 'Iron Man #120 (1979)', [], ['Justin Hammer', 'Justin Hammer (Marvel Cinematic Universe)']],
  ['emil-blonsky', 'Эмиль Блонски', 'Эмиль Блонски', 'Британский коммандос, добровольно принявший дозу сыворотки. Превратился в Абоминацию — существо, равное Халку по силе.', 'Человек (мутант)', 'Tales to Astonish #90 (1967)', ['Абоминация'], ['Abomination', 'Emil Blonsky']],
  ['betty-ross', 'Бетти Росс', 'Элизабет Росс', 'Учёная-биофизик и дочь генерала Росса, возлюбленная Брюса Бэннера.', 'Человек', 'The Incredible Hulk #1 (1962)', [], ['Betty Ross (Marvel Cinematic Universe)', 'Betty Ross']],
  ['odin', 'Один', 'Один Бортсон', 'Всеотец, король Асгарда, отец Тора и приёмный отец Локи. Тысячами лет держал мир между девятью мирами.', 'Асгардец', 'Journey into Mystery #85 (1962)', ['Всеотец'], ['Odin', 'Odin (Marvel Cinematic Universe)']],
  ['heimdall', 'Хеймдалль', 'Хеймдалль', 'Всевидящий страж радужного моста Биврёст — видит и слышит всё, что происходит в девяти мирах.', 'Асгардец', 'Journey into Mystery #85 (1962)', [], ['Heimdall', 'Heimdall (Marvel Cinematic Universe)']],
  ['jane-foster', 'Джейн Фостер', 'Джейн Фостер', 'Астрофизик, возлюбленная Тора. Подняла Мьёльнир и стала Могучим Тором.', 'Человек (Могучий Тор)', 'Journey into Mystery #84 (1962)', ['Могучий Тор'], ['Mighty Thor', 'Jane Foster']],
  ['valkyrie', 'Валькирия', 'Брунхильда', 'Последняя из легендарных Валькирий — элитного отряда воительниц Асгарда. Стала королём Нового Асгарда.', 'Асгардец', 'The Avengers #83 (1971)', [], ['Valkyrie', 'Valkyrie (Marvel Cinematic Universe)']],
  ['korg', 'Корг', 'Корг', 'Каменный воин с Сакаара, добродушный революционер и друг Тора.', 'Крононец', 'Thor #251 (1976)', [], ['Korg', 'Korg (Marvel Cinematic Universe)']],
  ['malekith', 'Малекит', 'Малекит Проклятый', 'Король тёмных эльфов Свартальфхейма, жаждущий вернуть вселенную во тьму с помощью Эфира.', 'Тёмный эльф', 'Thor #344 (1984)', [], ['Malekith the Accursed', 'Malekith']],
  ['peggy-carter', 'Пегги Картер', 'Маргарет Элизабет Картер', 'Офицер SSR, возлюбленная Стива Роджерса и одна из основательниц Щ.И.Т.', 'Человек', 'Tales of Suspense #77 (1966)', [], ['Peggy Carter', 'Peggy Carter (Marvel Cinematic Universe)']],
  ['sharon-carter', 'Шэрон Картер', 'Шэрон Виктория Картер', 'Племянница Пегги Картер, агент Щ.И.Т. и С.Т.Р.А.Й.К.Е.', 'Человек', 'Tales of Suspense #75 (1966)', [], ['Sharon Carter', 'Sharon Carter (Marvel Cinematic Universe)']],
  ['red-skull', 'Красный Череп', 'Иоганн Шмидт', 'Первый ученик ГИДРЫ, идеологический соперник Капитана Америки. Стал хранителем Камня Души на Вотрёмире.', 'Человек (улучшенный)', 'Captain America Comics #1 (1941)', [], ['Red Skull', 'Red Skull (Marvel Cinematic Universe)']],
  ['alexander-pierce', 'Александр Пирс', 'Александр Гудвин Пирс', 'Тайный член ГИДРЫ внутри Щ.И.Т., глава совета мировой безопасности.', 'Человек', 'Nick Fury vs. S.H.I.E.L.D. #3 (1988)', [], ['Alexander Pierce', 'Alexander Pierce (Marvel Cinematic Universe)']],
  ['maria-hill', 'Мария Хилл', 'Мария Хилл', 'Заместитель директора Щ.И.Т., правая рука Ника Фьюри.', 'Человек', 'The New Avengers #4 (2005)', [], ['Maria Hill', 'Maria Hill (Marvel Cinematic Universe)']],
  ['ultron', 'Альтрон', 'Альтрон', 'ИИ мира, созданный Тони Старком и Брюсом Бэннером. Решил, что человечество — главная угроза Земле.', 'ИИ (механоид)', 'The Avengers #54 (1968)', [], ['Ultron', 'Ultron (Marvel Cinematic Universe)']],
  ['pietro-maximoff', 'Пьетро Максимофф', 'Пьетро Джанго Максимофф', 'Близнец Ванды, обладающий сверхскоростью. Погиб в битве с Альтроном, прикрыв Сокольничего.', 'Человек (улучшенный)', 'The X-Men #4 (1964)', [], ['Pietro Maximoff', 'Pietro Maximoff (Marvel Cinematic Universe)']],
  ['hank-pym', 'Хэнк Пим', 'Хэнк Джонатан Пим', 'Легендарный учёный, создатель частиц Пима и первого Человека-муравья. Наставник Скотта Лэнга.', 'Человек', 'Tales to Astonish #27 (1962)', ['Ант-Мэн (оригинал)'], ['Hank Pym', 'Hank Pym (Marvel Cinematic Universe)']],
  ['janet-van-dyne', 'Жанет ван Дайн', 'Жанет ван Дайн', 'Оригинальная Оса, тридцать лет проведшая в квантовом мире. Мать Хоуп ван Дайн.', 'Человек (улучшенная)', 'Tales to Astonish #44 (1963)', ['Оса'], ['Wasp', 'Janet van Dyne']],
  ['cassie-lang', 'Кэсси Лэнг', 'Кассандра Элеонора Лэнг', 'Дочь Скотта Лэнга, выросшая за время его заключения — и повзрослевшая в другой вселенной.', 'Человек', 'Young Avengers #6 (2006)', [], ['Cassie Lang', 'Cassie Lang (Marvel Cinematic Universe)']],
  ['darren-cross', 'Даррен Кросс', 'Даррен Агостин Кросс', 'Бывший протеже Пима, глава Pym Technologies. Построил костюм Жёлтого жакета.', 'Человек (улучшенный)', 'Marvel Premiere #47 (1979)', ['Жёлтый жакет'], ['Yellowjacket', 'Darren Cross']],
  ['luis', 'Луис', 'Луис', 'Лучший друг и бывший сокамерник Скотта — «человек-летопись» с уникальным даром рассказа.', 'Человек', 'Ant-Man (2015)', [], ['Luis (Ant-Man)', 'Luis']],
  ['kaecilius', 'Кaecilius', 'Kaecilius', 'Бывший ученик Древней, вставший на путь Дормамму после трагической гибели семьи.', 'Человек (колдун)', 'Strange Tales #130 (1965)', [], ['Kaecilius', 'Kaecilius (Marvel Cinematic Universe)']],
  ['ancient-one', 'Древняя', 'Древняя', 'Верховная волшебница Земли на протяжении столетий, наставница Стрэнджа и всех магов Камар-Таджа.', 'Человек (колдунья)', 'Strange Tales #110 (1963)', [], ['Ancient One', 'Ancient One (Marvel Cinematic Universe)']],
  ['america-chavez', 'Америка Чавес', 'Америка Чавес', 'Героиня, способная открывать порталы между вселенными — ключ к путешествиям по мультивселенной.', 'Человек (улучшенная)', 'Avenging Spider-Man #5 (2012)', [], ['America Chavez', 'America Chavez (Marvel Cinematic Universe)']],
  ['erik-killmonger', 'Эрик Киллмонгер', 'Эрик Стивенс', 'Вакандец, выросший в Окленде. Претендент на трон, желающий вооружить угнетённых по всему миру.', 'Человек (улучшенный)', 'Jungle Action #6 (1973)', [], ['Erik Killmonger', 'Erik Killmonger (Marvel Cinematic Universe)']],
  ['nakia', 'Накия', 'Накия', 'Вакандский шпион «Ветер в ночи», возлюбленная Т’Чаллы и воин Доры Милаже.', 'Человек (улучшенная)', 'Black Panther vol. 3 #1 (1998)', [], ['Nakia', 'Nakia (Marvel Cinematic Universe)']],
  ['okoye', 'Окойе', 'Окойе', 'Генерал Доры Милаже — личной гвардии короля Ваканды.', 'Человек (улучшенная)', 'Black Panther vol. 3 #1 (1998)', [], ['Okoye', 'Okoye (Marvel Cinematic Universe)']],
  ['ramonda', 'Рамонда', 'Рамонда', 'Королева-мать Ваканды, опора народа после гибели Т’Чаллы.', 'Человек (улучшенная)', 'Marvel Comics Presents #14 (1989)', [], ['Ramonda', 'Ramonda (Marvel Cinematic Universe)']],
  ['mbaku', 'М’Баку', 'М’Баку', 'Лидер племени Джабари, сильнейший воин Ваканды и претендент на трон.', 'Человек (улучшенный)', 'The Avengers #62 (1969)', [], ["M'Baku", "M'Baku (Marvel Cinematic Universe)"]],
  ['namor', 'Намор', 'Намор Маккензи', 'Король подводного Талокана, полукровка и первый «мститель» Marvel — задолго до Капитана Америки.', 'Мутант (гибрид атланта)', 'Motion Picture Funnies Weekly #1 (1939)', ['Подводный владыка'], ['Namor', 'Namor (Marvel Cinematic Universe)']],
  ['riri-williams', 'Рири Уильямс', 'Рири Уильямс', 'Тинейджер-гений из MIT, построивший собственную броню «Железное сердце».', 'Человек', 'Invincible Iron Man #1 (2016)', ['Железное сердце'], ['Ironheart (character)', 'Riri Williams']],
  ['kamala-khan', 'Камала Хан', 'Камала Хан', 'Фанатка Мстителей из Джерси-Сити, получившая силу «жёсткого света» от загадочного браслета.', 'Человек (гибрид Иновселенной)', 'Captain Marvel #14 (2013)', ['Мс. Марвел'], ['Ms. Marvel', 'Kamala Khan']],
  ['monica-rambo', 'Моника Рамбо', 'Моника Рамбо', 'Дочь Марии Рамбо, астронавт С.В.О.Д., получившая способность управлять спектрами энергии.', 'Человек (улучшенная)', 'Amazing Spider-Man Annual #16 (1982)', ['Спектр'], ['Monica Rambeau', 'Monica Rambeau (Marvel Cinematic Universe)']],
  ['dar-benn', 'Дар-Бенн', 'Дар-Бенн', 'Кри-реваншистка, желающая вернуть своему миру украденные ресурсы — любой ценой для Земли.', 'Кри', 'The Marvels (2023)', [], ['Dar-Benn']],
  ['deadpool', 'Дэдпул', 'Уэйд Уинстон Уилсон', 'Наёмник с регенерацией, чёрным юмором и привычкой ломать четвёртую стену.', 'Человек (улучшенный)', 'The New Mutants #98 (1991)', ['Болтливый наёмник'], ['Deadpool', 'Deadpool (Marvel Cinematic Universe)']],
  ['wolverine', 'Логан', 'Джеймс Хоулетт', 'Росомаха с адамантиевыми когтями и регенерацией. Лучший в своём деле — что бы он сам ни говорил.', 'Мутант', 'The Incredible Hulk #181 (1974)', ['Росомаха'], ['Wolverine', 'Wolverine (Marvel Cinematic Universe)']],
  ['cassandra-nova', 'Кассандра Нова', 'Кассандра Нова', 'Тайная сестра-паразит Чарльза Ксавье, правительница Пустоты на границе мультивселенной.', 'Мутант (омега)', 'New X-Men #128 (2002)', [], ['Cassandra Nova']],
  ['red-guardian', 'Красный Страж', 'Алексей Шостаков', '«Русский ответ Капитану Америке» — муж Мелины Востоковой, приёмный отец Елены Беловой.', 'Человек (улучшенный)', 'The Avengers #43 (1967)', [], ['Red Guardian', 'Red Guardian (Marvel Cinematic Universe)']],
  ['john-walker', 'Джон Уокер', 'Джон Ф. Уокер', 'У.С. АГЕНТ — замена Капитана Америки после отставки Стива, обладатель сыворотки суперсолдата.', 'Человек (улучшенный)', 'Captain America #327 (1987)', ['У.С. АГЕНТ'], ['John Walker', 'U.S. Agent (Marvel Cinematic Universe)']],
  ['ghost', 'Призрак', 'Ева', 'Хакер с фазовыми перчатками — бывшая наёмница АИМ, ставшая частью команды.', 'Человек (улучшенная)', 'Iron Man Annual #12 (1991)', [], ['Ghost (Marvel Cinematic Universe)', 'Ghost (Marvel Comics)']],
  ['sentry', 'Сентри', 'Роберт Рейнольдс', 'Сила «миллиона взрывающихся солнц» — и расщеплённая личность, из которой родилась Пустота.', 'Человек (улучшенный)', 'Sentry #1 (2000)', ['Пустота'], ['Sentry (Marvel Cinematic Universe)', 'Sentry (comics)']],
  ['ronan', 'Ронан Обвинитель', 'Ронан', 'Аккузер Кри, фанатичный воин, втянувший Стражей в войну за Камень Силы.', 'Кри', 'Fantastic Four #65 (1967)', [], ['Ronan the Accuser', 'Ronan the Accuser (Marvel Cinematic Universe)']],
  ['nebula', 'Небула', 'Небула', 'Дочь Таноса (как и Гамора), киборг-ассасин. От дочери-убийцы — к сестре по команде.', 'Лупхомоид', 'Avengers #257 (1985)', [], ['Nebula', 'Nebula (Marvel Cinematic Universe)']],
  ['yondu', 'Йонду Удонта', 'Йонду Удонта', 'Кентавриец-изгой, приёмный отец Питера Куилла и лидер Раваджеров.', 'Кентавриец', 'Marvel Super-Heroes #13 (1967)', [], ['Yondu', 'Yondu Udonta']],
  ['mantis', 'Мантис', 'Мантис', 'Эмпат, выросшая у Эго: чувствует и успокаивает эмоции — даже Халка.', 'Человек (гибрид)', 'Avengers #112 (1973)', [], ['Mantis', 'Mantis (Marvel Comics)']],
  ['galactus', 'Галактус', 'Галан', 'Пожиратель миров — древнее существо, питающееся энергией целых планет.', 'Космическое существо', 'Fantastic Four #48 (1966)', ['Пожиратель миров'], ['Galactus', 'Galactus (Marvel Cinematic Universe)']],
  ['shalla-bal', 'Шалла-Бал', 'Шалла-Бал', 'Серебряный Сёрфер — геральд Галактуса, летящая сквозь вселенные в поисках миров для господина.', 'Жительница Зен-Ла', 'Silver Surfer #1 (1968)', ['Серебряный Сёрфер'], ['Silver Surfer', 'Silver Surfer (Marvel Cinematic Universe)']],
]

// ---------- новые люди: [slug, RU имя, рождение, смерть, место, EN статья] ----------
const NEW_PEOPLE = [
  ['christopher-eccleston', 'Кристофер Экклстон', '1964-02-16', null, 'Солфорд, Великобритания', 'Christopher Eccleston'],
  ['james-spader', 'Джеймс Спейдер', '1960-02-16', null, 'Бостон, США', 'James Spader'],
  ['mads-mikkelsen', 'Мадс Миккельсен', '1965-11-22', null, 'Копенгаген, Дания', 'Mads Mikkelsen'],
  ['tilda-swinton', 'Тилда Суинтон', '1960-11-05', null, 'Лондон, Великобритания', 'Tilda Swinton'],
  ['winston-duke', 'Уинстон Дьюк', '1986-11-18', null, 'Тобаго', 'Winston Duke'],
  ['dominique-thorne', 'Доминик Торн', null, null, 'Нью-Йорк, США', 'Dominique Thorne'],
  ['zawe-ashton', 'Зави Эштон', null, null, 'Великобритания', 'Zawe Ashton'],
  ['emma-corrin', 'Эмма Коррин', null, null, 'Великобритания', 'Emma Corrin'],
  ['hannah-john-kamen', 'Ханна Джон-Кеймен', null, null, 'Великобритания', 'Hannah John-Kamen'],
  ['lewis-pullman', 'Льюис Пуллман', null, null, 'США', 'Lewis Pullman'],
  ['lee-pace', 'Ли Пейс', '1979-03-25', null, 'Чикаго, США', 'Lee Pace'],
  ['karen-gillan', 'Карен Гилан', '1987-11-28', null, 'Инвернесс, Шотландия', 'Karen Gillan'],
  ['michael-rooker', 'Майкл Рукер', '1955-04-06', null, 'Джеспер, США', 'Michael Rooker'],
  ['pom-klementieff', 'Пом Клементьефф', '1986-05-03', null, 'Квебек, Канада', 'Pom Klementieff'],
  ['ralph-ineson', 'Ральф Айнесон', null, null, 'Великобритания', 'Ralph Ineson'],
  ['julia-garner', 'Джулия Гарнер', '1994-02-01', null, 'Бронкс, США', 'Julia Garner'],
  ['mickey-rourke', 'Микки Рурк', '1952-09-16', null, 'Майами, США', 'Mickey Rourke'],
]

const RELATIONS = [
  ['hela', 'thor-odinson', 'family'], ['hela', 'loki', 'family'],
  ['odin', 'thor-odinson', 'family'], ['odin', 'loki', 'family'],
  ['jane-foster', 'thor-odinson', 'romantic'], ['valkyrie', 'thor-odinson', 'ally'],
  ['heimdall', 'thor-odinson', 'ally'], ['korg', 'thor-odinson', 'ally'],
  ['hank-pym', 'hope-van-dyne', 'family'], ['janet-van-dyne', 'hope-van-dyne', 'family'],
  ['hank-pym', 'janet-van-dyne', 'romantic'], ['luis', 'scott-lang', 'ally'],
  ['betty-ross', 'bruce-banner', 'romantic'], ['emil-blonsky', 'bruce-banner', 'enemy'],
  ['thaddeus-ross', 'bruce-banner', 'enemy'], ['obadiah-stane', 'tony-stark', 'enemy'],
  ['ivan-vanko', 'tony-stark', 'enemy'], ['justin-hammer', 'tony-stark', 'enemy'],
  ['pietro-maximoff', 'wanda-maximoff', 'family'],
  ['kaecilius', 'stephen-strange', 'enemy'], ['ancient-one', 'stephen-strange', 'mentor'],
  ['erik-killmonger', 'tchalla', 'enemy'], ['nakia', 'tchalla', 'romantic'],
  ['okoye', 'tchalla', 'ally'], ['ramonda', 'tchalla', 'family'],
  ['shuri', 'ramonda', 'family'], ['galactus', 'reed-richards', 'enemy'],
  ['shalla-bal', 'reed-richards', 'enemy'], ['dar-benn', 'carol-danvers', 'enemy'],
  ['kamala-khan', 'carol-danvers', 'ally'], ['monica-rambo', 'carol-danvers', 'ally'],
  ['deadpool', 'wolverine', 'ally'], ['cassandra-nova', 'deadpool', 'enemy'],
  ['red-guardian', 'yelena-belova', 'family'], ['john-walker', 'sam-wilson', 'enemy'],
  ['ghost', 'scott-lang', 'enemy'], ['ronan', 'peter-quill', 'enemy'],
  ['nebula', 'gamora', 'family'], ['nebula', 'thanos', 'family'],
  ['yondu', 'peter-quill', 'family'], ['mantis', 'peter-quill', 'family'],
  ['thaddeus-ross', 'tony-stark', 'enemy'],
]

const CAST_UPDATES = [
  ['iron-man', 'jeff-bridges', 'obadiah-stane'],
  ['the-incredible-hulk', 'liv-tyler', 'betty-ross'],
  ['the-incredible-hulk', 'tim-roth', 'emil-blonsky'],
  ['the-incredible-hulk', 'william-hurt', 'thaddeus-ross'],
  ['iron-man-2', 'don-cheadle', 'james-rhodes'],
  ['thor', 'anthony-hopkins', 'odin'],
  ['thor', 'natalie-portman', 'jane-foster'],
  ['thor', 'idris-elba', 'heimdall'],
  ['captain-america-first-avenger', 'hayley-atwell', 'peggy-carter'],
  ['the-avengers', 'cobie-smulders', 'maria-hill'],
  ['avengers-age-of-ultron', 'aaron-taylor-johnson', 'pietro-maximoff'],
  ['ant-man', 'michael-douglas', 'hank-pym'],
  ['ant-man', 'corey-stoll', 'darren-cross'],
  ['thor-ragnarok', 'cate-blanchett', 'hela'],
  ['thor-ragnarok', 'tessa-thompson', 'valkyrie'],
  ['black-panther', 'michael-b-jordan', 'erik-killmonger'],
  ['black-panther', 'lupita-nyongo', 'nakia'],
  ['black-panther', 'danai-gurira', 'okoye'],
  ['black-panther-wakanda-forever', 'angela-bassett', 'ramonda'],
  ['ant-man-and-the-wasp-quantumania', 'jonathan-majors', null],
  ['ant-man-and-the-wasp-quantumania', 'kathryn-newton', 'cassie-lang'],
  ['ant-man-and-the-wasp', 'michelle-pfeiffer', 'janet-van-dyne'],
  ['the-marvels', 'iman-vellani', 'kamala-khan'],
  ['the-marvels', 'teyonah-parris', 'monica-rambo'],
  ['deadpool-and-wolverine', 'ryan-reynolds', 'deadpool'],
  ['deadpool-and-wolverine', 'hugh-jackman', 'wolverine'],
  ['thunderbolts', 'wyatt-russell', 'john-walker'],
  ['thunderbolts', 'david-harbour', 'red-guardian'],
  ['captain-america-brave-new-world', 'harrison-ford', 'thaddeus-ross'],
]
const CAST_INSERTS = [
  ['the-avengers', 'paul-bettany', null, 10],
  ['thor-ragnarok', 'taika-waititi', 'korg', 6],
  ['doctor-strange', 'tilda-swinton', 'ancient-one', 5],
  ['doctor-strange', 'mads-mikkelsen', 'kaecilius', 6],
  ['black-panther', 'winston-duke', 'mbaku', 7],
  ['black-panther-wakanda-forever', 'dominique-thorne', 'riri-williams', 6],
  ['the-marvels', 'zawe-ashton', 'dar-benn', 5],
  ['deadpool-and-wolverine', 'emma-corrin', 'cassandra-nova', 3],
  ['thunderbolts', 'lewis-pullman', 'sentry', 6],
  ['guardians-of-the-galaxy', 'lee-pace', 'ronan', 6],
  ['guardians-of-the-galaxy', 'karen-gillan', 'nebula', 7],
  ['guardians-of-the-galaxy', 'michael-rooker', 'yondu', 8],
  ['guardians-of-the-galaxy-vol-2', 'pom-klementieff', 'mantis', 3],
  ['guardians-of-the-galaxy-vol-2', 'michael-rooker', 'yondu', 6],
  ['iron-man-2', 'mickey-rourke', null, 6],
  ['thor-the-dark-world', 'christopher-eccleston', 'malekith', 5],
  ['ant-man', 'michael-pena', 'luis', 5],
]

// ---------- Вики-хелперы ----------
const norm = (t) => String(t).toLowerCase().replace(/_/g, ' ').trim()

const EN_CHAR_NAMES = {
  'tony-stark': 'Iron Man', 'steve-rogers': 'Captain America', 'natasha-romanoff': 'Black Widow',
  'thor-odinson': 'Thor', 'bruce-banner': 'Hulk', 'clint-barton': 'Hawkeye', 'loki': 'Loki',
  'nick-fury': 'Nick Fury', 'pepper-potts': 'Pepper Potts', 'james-rhodes': 'War Machine',
  'peter-parker': 'Spider-Man', 'stephen-strange': 'Doctor Strange', 'wanda-maximoff': 'Scarlet Witch',
  'vision': 'Vision', 'sam-wilson': 'Falcon', 'bucky-barnes': 'Winter Soldier',
  'tchalla': 'Black Panther', 'shuri': 'Shuri', 'carol-danvers': 'Captain Marvel',
  'peter-quill': 'Star-Lord', 'gamora': 'Gamora', 'drax': 'Drax the Destroyer',
  'rocket': 'Rocket', 'groot': 'Groot', 'scott-lang': 'Ant-Man', 'hope-van-dyne': 'Wasp',
  'thanos': 'Thanos', 'shang-chi': 'Shang-Chi', 'yelena-belova': 'Yelena Belova',
  'wong': 'Wong', 'reed-richards': 'Mister Fantastic', 'sue-storm': 'Invisible Woman',
  'johnny-storm': 'Human Torch', 'ben-grimm': 'Thing',
}
const EN_PEOPLE_NAMES = {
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
}

/** Одна пачка pageimages (до 50 статей): { title -> image } */
async function pageImagesBatch(host, titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 45) {
    const chunk = titles.slice(i, i + 45)
    const url = `https://${host}/w/api.php?action=query&format=json&prop=pageimages`
      + `&piprop=original|thumbnail&pilicense=any&redirects=1`
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    for (let attempt = 1; attempt <= 3; attempt++) {
      try {
        const r = await fetch(url, { headers: UA })
        if (r.status === 429) { await sleep(3000 * attempt); continue }
        if (!r.ok) break
        const j = await r.json()
        const pages = new Map()
        for (const p of Object.values(j?.query?.pages || {})) {
          const src = p.original?.source || p.thumbnail?.source
          if (src) pages.set(norm(p.title), src)
        }
        // redirect-мэппинг применяем ПОСЛЕ страниц
        for (const rd of j?.query?.redirects || []) {
          const src = pages.get(norm(rd.to))
          if (src) pages.set(norm(rd.from), src)
        }
        for (const [t, src] of pages) out.set(t, src)
        break
      } catch { await sleep(2000 * attempt) }
    }
    await sleep(400)
  }
  return out
}

/** Портреты персонажей из Fandom MCU-вики (у каждого персонажа своя страница) */
async function fandomImages(titles) {
  const out = new Map()
  for (let i = 0; i < titles.length; i += 45) {
    const chunk = titles.slice(i, i + 45)
    const url = `https://marvelcinematicuniverse.fandom.com/api.php?action=query&format=json`
      + '&prop=pageimages&piprop=original|thumbnail&redirects=1'
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    for (let attempt = 1; attempt <= 3; attempt++) {
      try {
        const r = await fetch(url, { headers: UA })
        if (r.status === 429) { await sleep(3000 * attempt); continue }
        if (!r.ok) break
        const j = await r.json()
        for (const p of Object.values(j?.query?.pages || {})) {
          const src = p.original?.source || p.thumbnail?.source
          if (src) out.set(norm(p.title), src)
        }
        break
      } catch { await sleep(2000 * attempt) }
    }
    await sleep(400)
  }
  return out
}

function pickImage(candidates, ruName, ...maps) {
  for (const t of candidates) {
    const key = norm(t)
    for (const m of maps) {
      const img = m.get(key)
      if (img) return img
    }
  }
  // русское имя ищем в русской Википедии (последняя карта — RU)
  if (ruName) {
    const ru = maps[maps.length - 1]
    const img = ru.get(norm(ruName))
    if (img) return img
  }
  return null
}

function q(s) { return "'" + String(s).replace(/'/g, "''") + "'" }
function mimeOf(url) {
  const u = url.toLowerCase().split('?')[0]
  if (u.endsWith('.png')) return 'image/png'
  if (u.endsWith('.webp')) return 'image/webp'
  if (u.endsWith('.gif')) return 'image/gif'
  return 'image/jpeg'
}

async function main() {
  console.log('Читаю персонажей и людей через API…')
  const characters = await fetch(API + '/characters').then(r => r.json())
  const people = await fetch(API + '/people').then(r => r.json())

  async function hasImage(kind, id) {
    const path = kind === 'character' ? `/characters/${id}/images/primary` : `/people/${id}/images/primary`
    const r = await fetch(API + path).then(x => x.ok ? x.json() : null).catch(() => null)
    return !!r
  }

  const oldCharsMissing = []
  for (const c of characters) if (!(await hasImage('character', c.id))) oldCharsMissing.push(c)
  const oldPeopleMissing = []
  for (const p of people) if (!(await hasImage('person', p.id))) oldPeopleMissing.push(p)
  console.log(`без картинок сейчас: персонажей ${oldCharsMissing.length}, людей ${oldPeopleMissing.length}`)

  // ---------- кандидаты ----------
  const wants = [] // [kind, slug, candidates[], ruName]
  for (const [slug, ruName, , , , , , titles] of NEW_CHARACTERS) {
    const fandom = titles[0]
    wants.push(['character', slug, [fandom, ...titles], ruName])
  }
  for (const [slug, ruName] of NEW_PEOPLE) {
    wants.push(['person', slug, [EN_PEOPLE_NAMES[slug] || ruName], ruName])
  }
  for (const c of oldCharsMissing) {
    const en = EN_CHAR_NAMES[c.slug] || c.name
    wants.push(['character', c.slug, [en, en + ' (Marvel Cinematic Universe)'], c.name])
  }
  for (const p of oldPeopleMissing) {
    const en = EN_PEOPLE_NAMES[p.slug] || p.fullName
    wants.push(['person', p.slug, [en], p.fullName])
  }

  // ---------- батчи ----------
  const charTitles = [...new Set(wants.filter(w => w[0] === 'character').flatMap(w => w[2]))]
  const peopleTitles = [...new Set(wants.filter(w => w[0] === 'person').flatMap(w => w[2]))]
  console.log(`кандидатов: персонажи ${charTitles.length}, люди ${peopleTitles.length} — запрашиваю батчами…`)

  const fandomMap = await fandomImages(charTitles)
  console.log(`Fandom: ${fandomMap.size} картинок`)
  const enMap = await pageImagesBatch('en.wikipedia.org', [...peopleTitles, ...charTitles])
  console.log(`EN Wikipedia: ${enMap.size} картинок`)
  const ruMap = await pageImagesBatch('ru.wikipedia.org',
    [...new Set(wants.filter(w => w[3]).map(w => w[3]))])
  console.log(`RU Wikipedia: ${ruMap.size} картинок`)

  // дожимаем одиночными summary-запросами тех, кто не нашёлся в батчах
  async function summaryFallback(candidates, ruName) {
    for (const t of candidates) {
      const img = await wikiSummaryImage(t)
      if (img) return img
    }
    if (ruName) {
      try {
        const s = await fetch('https://ru.wikipedia.org/w/api.php?action=query&format=json&list=search'
          + '&srsearch=' + encodeURIComponent(ruName) + '&srlimit=1&srnamespace=0', { headers: UA })
        const title = (await s.json())?.query?.search?.[0]?.title
        if (title) {
          const u = 'https://ru.wikipedia.org/api/rest_v1/page/summary/' + encodeURIComponent(title)
          const r = await fetch(u, { headers: UA })
          if (r.ok) {
            const j = await r.json()
            return j.originalimage?.source || j.thumbnail?.source || null
          }
        }
      } catch { /* нет — значит нет */ }
    }
    return null
  }
  async function wikiSummaryImage(title) {
    const url = 'https://en.wikipedia.org/api/rest_v1/page/summary/' + encodeURIComponent(title)
    for (let attempt = 1; attempt <= 3; attempt++) {
      try {
        const r = await fetch(url, { headers: UA })
        if (r.status === 429 || r.status >= 500) { await sleep(2000 * attempt); continue }
        if (!r.ok) return null
        const j = await r.json()
        return j.originalimage?.source || j.thumbnail?.source || null
      } catch { await sleep(600 * attempt) }
    }
    return null
  }

  const imageRows = []
  const pending = []
  for (const [kind, slug, candidates, ruName] of wants) {
    const img = pickImage(candidates, ruName, fandomMap, enMap, ruMap)
    if (img) imageRows.push([kind, slug, img])
    else pending.push([kind, slug, candidates, ruName])
  }
  console.log(`из батчей: ${imageRows.length}, дожимаю одиночными запросами: ${pending.length}…`)
  for (const [kind, slug, candidates, ruName] of pending) {
    const img = await summaryFallback(candidates, ruName)
    if (img) {
      imageRows.push([kind, slug, img])
      console.log(`  [+] ${slug} (fallback)`)
    } else console.log(`  [-] ${slug} — не найдено, оставляем «нет фото»`)
    await sleep(150)
  }
  console.log(`картинок подобрано: ${imageRows.length}`)

  // ---------- генерация SQL ----------
  const L = []
  L.push(`-- ============================================================================`)
  L.push(`-- V10: расширяем список персонажей (основные + второстепенные всех фильмов),`)
  L.push(`-- новые актёры второстепенных ролей, реальные фото с Wikipedia и Fandom MCU-вики`)
  L.push(`-- для всех, у кого их не было, алиасы, связи и каст второстепенных персонажей.`)
  L.push(`-- Сгенерировано scripts/fill-missing-images.mjs.`)
  L.push(`-- ============================================================================`)
  L.push(``)
  L.push(`-- ---------- 1. НОВЫЕ ПЕРСОНАЖИ ----------`)
  L.push(`insert into characters (slug, name, real_name, biography, species, first_appearance) values`)
  L.push(NEW_CHARACTERS.map(([slug, name, real, bio, species, first]) =>
    `    (${q(slug)}, ${q(name)}, ${q(real)}, ${q(bio)}, ${q(species)}, ${q(first)})`).join(',\n') + ';')
  L.push(``)
  L.push(`-- ---------- 2. АЛИАСЫ ----------`)
  L.push(`insert into character_aliases (character_id, alias)`)
  L.push(`select c.id, a.alias`)
  L.push(`from (values`)
  L.push(NEW_CHARACTERS.flatMap(([slug, , , , , , aliases]) =>
    aliases.map(a => `    (${q(slug)}, ${q(a)})`)).join(',\n'))
  L.push(`) as a(char_slug, alias)`)
  L.push(`join characters c on c.slug = a.char_slug;`)
  L.push(``)
  L.push(`-- ---------- 3. НОВЫЕ СВЯЗИ ----------`)
  L.push(`insert into character_relations (character_id, related_character_id, relation)`)
  L.push(`select ca.id, cb.id, r.relation`)
  L.push(`from (values`)
  L.push(RELATIONS.map(([a, b, rel]) => `    (${q(a)}, ${q(b)}, ${q(rel)})`).join(',\n'))
  L.push(`) as r(char_a, char_b, relation)`)
  L.push(`join characters ca on ca.slug = r.char_a`)
  L.push(`join characters cb on cb.slug = r.char_b;`)
  L.push(``)
  L.push(`-- ---------- 4. НОВЫЕ ЛЮДИ ----------`)
  L.push(`insert into people (slug, full_name, birth_date, death_date, birth_place) values`)
  L.push(NEW_PEOPLE.map(([slug, name, birth, death, place]) =>
    `    (${q(slug)}, ${q(name)}, ${birth ? q(birth) : 'null'}, ${death ? q(death) : 'null'}, ${place ? q(place) : 'null'})`).join(',\n') + ';')
  L.push(``)
  L.push(`-- ---------- 5. ВНЕШНИЕ ИЗОБРАЖЕНИЯ ----------`)
  L.push(`insert into media_objects (bucket, object_key, mime_type, size_bytes) values`)
  const seen = new Set()
  const mediaRows = []
  for (const [, , url] of imageRows) {
    if (!seen.has(url)) { seen.add(url); mediaRows.push(url) }
  }
  L.push(mediaRows.map(u => `    ('external', ${q(u)}, ${q(mimeOf(u))}, 0)`).join(',\n'))
  L.push(`on conflict (bucket, object_key) do nothing;`)
  L.push(``)
  L.push(`-- ---------- 6. ПРИВЯЗКА КАРТИНОК ----------`)
  L.push(`insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  L.push(`select c.id, mo.id, 'portrait', c.name, 1, true`)
  L.push(`from (values`)
  L.push(imageRows.filter(([kind]) => kind === 'character')
    .map(([, slug, url]) => `    (${q(slug)}, ${q(url)})`).join(',\n'))
  L.push(`) as pv(char_slug, url)`)
  L.push(`join characters c on c.slug = pv.char_slug`)
  L.push(`join media_objects mo on mo.object_key = pv.url and mo.bucket = 'external';`)
  L.push(``)
  L.push(`insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)`)
  L.push(`select p.id, mo.id, 'portrait', p.full_name, 1, true`)
  L.push(`from (values`)
  L.push(imageRows.filter(([kind]) => kind === 'person')
    .map(([, slug, url]) => `    (${q(slug)}, ${q(url)})`).join(',\n'))
  L.push(`) as pv(person_slug, url)`)
  L.push(`join people p on p.slug = pv.person_slug`)
  L.push(`join media_objects mo on mo.object_key = pv.url and mo.bucket = 'external';`)
  L.push(``)
  L.push(`-- ---------- 7. КАСТ: заполняем «пустые» роли ----------`)
  for (const [movie, person, char] of CAST_UPDATES) {
    const charSql = char ? `(select id from characters where slug = ${q(char)})` : 'null'
    L.push(`update movie_cast set character_id = ${charSql}`)
    L.push(`where movie_id = (select id from movies where slug = ${q(movie)})`)
    L.push(`  and person_id = (select id from people where slug = ${q(person)});`)
  }
  L.push(``)
  L.push(`-- ---------- 8. КАСТ: новые роли ----------`)
  L.push(`insert into movie_cast (movie_id, person_id, character_id, billing_order)`)
  L.push(`select m.id, p.id, c.id, mc.billing`)
  L.push(`from (values`)
  L.push(CAST_INSERTS.map(([movie, person, char, billing]) =>
    `    (${q(movie)}, ${q(person)}, ${char ? q(char) : 'null'}, ${billing})`).join(',\n'))
  L.push(`) as mc(movie_slug, person_slug, char_slug, billing)`)
  L.push(`join movies m  on m.slug = mc.movie_slug`)
  L.push(`join people p  on p.slug = mc.person_slug`)
  L.push(`left join characters c on c.slug = mc.char_slug;`)

  fs.writeFileSync(outFile, L.join('\n') + '\n', 'utf8')
  console.log(`миграция записана: ${outFile}`)
}

main().catch(e => { console.error(e); process.exit(1) })
