-- ============================================================================
-- V10: расширяем список персонажей (основные + второстепенные всех фильмов),
-- новые актёры второстепенных ролей, реальные фото с Wikipedia и Fandom MCU-вики
-- для всех, у кого их не было, алиасы, связи и каст второстепенных персонажей.
-- Сгенерировано scripts/fill-missing-images.mjs.
-- ============================================================================

-- ---------- 1. НОВЫЕ ПЕРСОНАЖИ ----------
insert into characters (slug, name, real_name, biography, species, first_appearance) values
    ('obadiah-stane', 'Обадия Стейн', 'Обадия Стейн', 'Бизнес-партнёр и наставник Говарда Старка, сооснователь Stark Industries. После смерти Говарда мечтал вернуть компанию и продал технологии теневому рынку.', 'Человек', 'Iron Man #120 (1979)'),
    ('ivan-vanko', 'Иван Ванко', 'Иван Антонович Ванко', 'Сын Антона Ванко, старого партнёра Говарда Старка. Воссоздал дуговой реактор и построил собственные хлысты-молнии ради мести Старкам.', 'Человек', 'Tales of Suspense #97 (1968)'),
    ('justin-hammer', 'Джастин Хаммер', 'Джастин Хаммер', 'Магнат оборонной промышленности и конкурент Старка, готовый работать со злодеями ради военных контрактов.', 'Человек', 'Iron Man #120 (1979)'),
    ('emil-blonsky', 'Эмиль Блонски', 'Эмиль Блонски', 'Британский коммандос, добровольно принявший дозу сыворотки. Превратился в Абоминацию — существо, равное Халку по силе.', 'Человек (мутант)', 'Tales to Astonish #90 (1967)'),
    ('betty-ross', 'Бетти Росс', 'Элизабет Росс', 'Учёная-биофизик и дочь генерала Росса, возлюбленная Брюса Бэннера.', 'Человек', 'The Incredible Hulk #1 (1962)'),
    ('odin', 'Один', 'Один Бортсон', 'Всеотец, король Асгарда, отец Тора и приёмный отец Локи. Тысячами лет держал мир между девятью мирами.', 'Асгардец', 'Journey into Mystery #85 (1962)'),
    ('heimdall', 'Хеймдалль', 'Хеймдалль', 'Всевидящий страж радужного моста Биврёст — видит и слышит всё, что происходит в девяти мирах.', 'Асгардец', 'Journey into Mystery #85 (1962)'),
    ('jane-foster', 'Джейн Фостер', 'Джейн Фостер', 'Астрофизик, возлюбленная Тора. Подняла Мьёльнир и стала Могучим Тором.', 'Человек (Могучий Тор)', 'Journey into Mystery #84 (1962)'),
    ('valkyrie', 'Валькирия', 'Брунхильда', 'Последняя из легендарных Валькирий — элитного отряда воительниц Асгарда. Стала королём Нового Асгарда.', 'Асгардец', 'The Avengers #83 (1971)'),
    ('korg', 'Корг', 'Корг', 'Каменный воин с Сакаара, добродушный революционер и друг Тора.', 'Крононец', 'Thor #251 (1976)'),
    ('malekith', 'Малекит', 'Малекит Проклятый', 'Король тёмных эльфов Свартальфхейма, жаждущий вернуть вселенную во тьму с помощью Эфира.', 'Тёмный эльф', 'Thor #344 (1984)'),
    ('peggy-carter', 'Пегги Картер', 'Маргарет Элизабет Картер', 'Офицер SSR, возлюбленная Стива Роджерса и одна из основательниц Щ.И.Т.', 'Человек', 'Tales of Suspense #77 (1966)'),
    ('sharon-carter', 'Шэрон Картер', 'Шэрон Виктория Картер', 'Племянница Пегги Картер, агент Щ.И.Т. и С.Т.Р.А.Й.К.Е.', 'Человек', 'Tales of Suspense #75 (1966)'),
    ('red-skull', 'Красный Череп', 'Иоганн Шмидт', 'Первый ученик ГИДРЫ, идеологический соперник Капитана Америки. Стал хранителем Камня Души на Вотрёмире.', 'Человек (улучшенный)', 'Captain America Comics #1 (1941)'),
    ('alexander-pierce', 'Александр Пирс', 'Александр Гудвин Пирс', 'Тайный член ГИДРЫ внутри Щ.И.Т., глава совета мировой безопасности.', 'Человек', 'Nick Fury vs. S.H.I.E.L.D. #3 (1988)'),
    ('maria-hill', 'Мария Хилл', 'Мария Хилл', 'Заместитель директора Щ.И.Т., правая рука Ника Фьюри.', 'Человек', 'The New Avengers #4 (2005)'),
    ('ultron', 'Альтрон', 'Альтрон', 'ИИ мира, созданный Тони Старком и Брюсом Бэннером. Решил, что человечество — главная угроза Земле.', 'ИИ (механоид)', 'The Avengers #54 (1968)'),
    ('pietro-maximoff', 'Пьетро Максимофф', 'Пьетро Джанго Максимофф', 'Близнец Ванды, обладающий сверхскоростью. Погиб в битве с Альтроном, прикрыв Сокольничего.', 'Человек (улучшенный)', 'The X-Men #4 (1964)'),
    ('hank-pym', 'Хэнк Пим', 'Хэнк Джонатан Пим', 'Легендарный учёный, создатель частиц Пима и первого Человека-муравья. Наставник Скотта Лэнга.', 'Человек', 'Tales to Astonish #27 (1962)'),
    ('janet-van-dyne', 'Жанет ван Дайн', 'Жанет ван Дайн', 'Оригинальная Оса, тридцать лет проведшая в квантовом мире. Мать Хоуп ван Дайн.', 'Человек (улучшенная)', 'Tales to Astonish #44 (1963)'),
    ('cassie-lang', 'Кэсси Лэнг', 'Кассандра Элеонора Лэнг', 'Дочь Скотта Лэнга, выросшая за время его заключения — и повзрослевшая в другой вселенной.', 'Человек', 'Young Avengers #6 (2006)'),
    ('darren-cross', 'Даррен Кросс', 'Даррен Агостин Кросс', 'Бывший протеже Пима, глава Pym Technologies. Построил костюм Жёлтого жакета.', 'Человек (улучшенный)', 'Marvel Premiere #47 (1979)'),
    ('luis', 'Луис', 'Луис', 'Лучший друг и бывший сокамерник Скотта — «человек-летопись» с уникальным даром рассказа.', 'Человек', 'Ant-Man (2015)'),
    ('kaecilius', 'Кaecilius', 'Kaecilius', 'Бывший ученик Древней, вставший на путь Дормамму после трагической гибели семьи.', 'Человек (колдун)', 'Strange Tales #130 (1965)'),
    ('ancient-one', 'Древняя', 'Древняя', 'Верховная волшебница Земли на протяжении столетий, наставница Стрэнджа и всех магов Камар-Таджа.', 'Человек (колдунья)', 'Strange Tales #110 (1963)'),
    ('america-chavez', 'Америка Чавес', 'Америка Чавес', 'Героиня, способная открывать порталы между вселенными — ключ к путешествиям по мультивселенной.', 'Человек (улучшенная)', 'Avenging Spider-Man #5 (2012)'),
    ('erik-killmonger', 'Эрик Киллмонгер', 'Эрик Стивенс', 'Вакандец, выросший в Окленде. Претендент на трон, желающий вооружить угнетённых по всему миру.', 'Человек (улучшенный)', 'Jungle Action #6 (1973)'),
    ('nakia', 'Накия', 'Накия', 'Вакандский шпион «Ветер в ночи», возлюбленная Т’Чаллы и воин Доры Милаже.', 'Человек (улучшенная)', 'Black Panther vol. 3 #1 (1998)'),
    ('okoye', 'Окойе', 'Окойе', 'Генерал Доры Милаже — личной гвардии короля Ваканды.', 'Человек (улучшенная)', 'Black Panther vol. 3 #1 (1998)'),
    ('ramonda', 'Рамонда', 'Рамонда', 'Королева-мать Ваканды, опора народа после гибели Т’Чаллы.', 'Человек (улучшенная)', 'Marvel Comics Presents #14 (1989)'),
    ('mbaku', 'М’Баку', 'М’Баку', 'Лидер племени Джабари, сильнейший воин Ваканды и претендент на трон.', 'Человек (улучшенный)', 'The Avengers #62 (1969)'),
    ('namor', 'Намор', 'Намор Маккензи', 'Король подводного Талокана, полукровка и первый «мститель» Marvel — задолго до Капитана Америки.', 'Мутант (гибрид атланта)', 'Motion Picture Funnies Weekly #1 (1939)'),
    ('riri-williams', 'Рири Уильямс', 'Рири Уильямс', 'Тинейджер-гений из MIT, построивший собственную броню «Железное сердце».', 'Человек', 'Invincible Iron Man #1 (2016)'),
    ('kamala-khan', 'Камала Хан', 'Камала Хан', 'Фанатка Мстителей из Джерси-Сити, получившая силу «жёсткого света» от загадочного браслета.', 'Человек (гибрид Иновселенной)', 'Captain Marvel #14 (2013)'),
    ('monica-rambo', 'Моника Рамбо', 'Моника Рамбо', 'Дочь Марии Рамбо, астронавт С.В.О.Д., получившая способность управлять спектрами энергии.', 'Человек (улучшенная)', 'Amazing Spider-Man Annual #16 (1982)'),
    ('dar-benn', 'Дар-Бенн', 'Дар-Бенн', 'Кри-реваншистка, желающая вернуть своему миру украденные ресурсы — любой ценой для Земли.', 'Кри', 'The Marvels (2023)'),
    ('deadpool', 'Дэдпул', 'Уэйд Уинстон Уилсон', 'Наёмник с регенерацией, чёрным юмором и привычкой ломать четвёртую стену.', 'Человек (улучшенный)', 'The New Mutants #98 (1991)'),
    ('wolverine', 'Логан', 'Джеймс Хоулетт', 'Росомаха с адамантиевыми когтями и регенерацией. Лучший в своём деле — что бы он сам ни говорил.', 'Мутант', 'The Incredible Hulk #181 (1974)'),
    ('cassandra-nova', 'Кассандра Нова', 'Кассандра Нова', 'Тайная сестра-паразит Чарльза Ксавье, правительница Пустоты на границе мультивселенной.', 'Мутант (омега)', 'New X-Men #128 (2002)'),
    ('red-guardian', 'Красный Страж', 'Алексей Шостаков', '«Русский ответ Капитану Америке» — муж Мелины Востоковой, приёмный отец Елены Беловой.', 'Человек (улучшенный)', 'The Avengers #43 (1967)'),
    ('john-walker', 'Джон Уокер', 'Джон Ф. Уокер', 'У.С. АГЕНТ — замена Капитана Америки после отставки Стива, обладатель сыворотки суперсолдата.', 'Человек (улучшенный)', 'Captain America #327 (1987)'),
    ('ghost', 'Призрак', 'Ева', 'Хакер с фазовыми перчатками — бывшая наёмница АИМ, ставшая частью команды.', 'Человек (улучшенная)', 'Iron Man Annual #12 (1991)'),
    ('sentry', 'Сентри', 'Роберт Рейнольдс', 'Сила «миллиона взрывающихся солнц» — и расщеплённая личность, из которой родилась Пустота.', 'Человек (улучшенный)', 'Sentry #1 (2000)'),
    ('ronan', 'Ронан Обвинитель', 'Ронан', 'Аккузер Кри, фанатичный воин, втянувший Стражей в войну за Камень Силы.', 'Кри', 'Fantastic Four #65 (1967)'),
    ('nebula', 'Небула', 'Небула', 'Дочь Таноса (как и Гамора), киборг-ассасин. От дочери-убийцы — к сестре по команде.', 'Лупхомоид', 'Avengers #257 (1985)'),
    ('yondu', 'Йонду Удонта', 'Йонду Удонта', 'Кентавриец-изгой, приёмный отец Питера Куилла и лидер Раваджеров.', 'Кентавриец', 'Marvel Super-Heroes #13 (1967)'),
    ('mantis', 'Мантис', 'Мантис', 'Эмпат, выросшая у Эго: чувствует и успокаивает эмоции — даже Халка.', 'Человек (гибрид)', 'Avengers #112 (1973)'),
    ('galactus', 'Галактус', 'Галан', 'Пожиратель миров — древнее существо, питающееся энергией целых планет.', 'Космическое существо', 'Fantastic Four #48 (1966)'),
    ('shalla-bal', 'Шалла-Бал', 'Шалла-Бал', 'Серебряный Сёрфер — геральд Галактуса, летящая сквозь вселенные в поисках миров для господина.', 'Жительница Зен-Ла', 'Silver Surfer #1 (1968)');

-- ---------- 2. АЛИАСЫ ----------
insert into character_aliases (character_id, alias)
select c.id, a.alias
from (values
    ('ivan-vanko', 'Хлыст'),
    ('emil-blonsky', 'Абоминация'),
    ('odin', 'Всеотец'),
    ('jane-foster', 'Могучий Тор'),
    ('hank-pym', 'Ант-Мэн (оригинал)'),
    ('janet-van-dyne', 'Оса'),
    ('darren-cross', 'Жёлтый жакет'),
    ('namor', 'Подводный владыка'),
    ('riri-williams', 'Железное сердце'),
    ('kamala-khan', 'Мс. Марвел'),
    ('monica-rambo', 'Спектр'),
    ('deadpool', 'Болтливый наёмник'),
    ('wolverine', 'Росомаха'),
    ('john-walker', 'У.С. АГЕНТ'),
    ('sentry', 'Пустота'),
    ('galactus', 'Пожиратель миров'),
    ('shalla-bal', 'Серебряный Сёрфер')
) as a(char_slug, alias)
join characters c on c.slug = a.char_slug;

-- ---------- 3. НОВЫЕ СВЯЗИ ----------
insert into character_relations (character_id, related_character_id, relation)
select ca.id, cb.id, r.relation
from (values
    ('hela', 'thor-odinson', 'family'),
    ('hela', 'loki', 'family'),
    ('odin', 'thor-odinson', 'family'),
    ('odin', 'loki', 'family'),
    ('jane-foster', 'thor-odinson', 'romantic'),
    ('valkyrie', 'thor-odinson', 'ally'),
    ('heimdall', 'thor-odinson', 'ally'),
    ('korg', 'thor-odinson', 'ally'),
    ('hank-pym', 'hope-van-dyne', 'family'),
    ('janet-van-dyne', 'hope-van-dyne', 'family'),
    ('hank-pym', 'janet-van-dyne', 'romantic'),
    ('luis', 'scott-lang', 'ally'),
    ('betty-ross', 'bruce-banner', 'romantic'),
    ('emil-blonsky', 'bruce-banner', 'enemy'),
    ('thaddeus-ross', 'bruce-banner', 'enemy'),
    ('obadiah-stane', 'tony-stark', 'enemy'),
    ('ivan-vanko', 'tony-stark', 'enemy'),
    ('justin-hammer', 'tony-stark', 'enemy'),
    ('pietro-maximoff', 'wanda-maximoff', 'family'),
    ('kaecilius', 'stephen-strange', 'enemy'),
    ('ancient-one', 'stephen-strange', 'mentor'),
    ('erik-killmonger', 'tchalla', 'enemy'),
    ('nakia', 'tchalla', 'romantic'),
    ('okoye', 'tchalla', 'ally'),
    ('ramonda', 'tchalla', 'family'),
    ('shuri', 'ramonda', 'family'),
    ('galactus', 'reed-richards', 'enemy'),
    ('shalla-bal', 'reed-richards', 'enemy'),
    ('dar-benn', 'carol-danvers', 'enemy'),
    ('kamala-khan', 'carol-danvers', 'ally'),
    ('monica-rambo', 'carol-danvers', 'ally'),
    ('deadpool', 'wolverine', 'ally'),
    ('cassandra-nova', 'deadpool', 'enemy'),
    ('red-guardian', 'yelena-belova', 'family'),
    ('john-walker', 'sam-wilson', 'enemy'),
    ('ghost', 'scott-lang', 'enemy'),
    ('ronan', 'peter-quill', 'enemy'),
    ('nebula', 'gamora', 'family'),
    ('nebula', 'thanos', 'family'),
    ('yondu', 'peter-quill', 'family'),
    ('mantis', 'peter-quill', 'family'),
    ('thaddeus-ross', 'tony-stark', 'enemy')
) as r(char_a, char_b, relation)
join characters ca on ca.slug = r.char_a
join characters cb on cb.slug = r.char_b;

-- ---------- 4. НОВЫЕ ЛЮДИ ----------
insert into people (slug, full_name, birth_date, death_date, birth_place) values
    ('christopher-eccleston', 'Кристофер Экклстон', '1964-02-16', null, 'Солфорд, Великобритания'),
    ('james-spader', 'Джеймс Спейдер', '1960-02-16', null, 'Бостон, США'),
    ('mads-mikkelsen', 'Мадс Миккельсен', '1965-11-22', null, 'Копенгаген, Дания'),
    ('tilda-swinton', 'Тилда Суинтон', '1960-11-05', null, 'Лондон, Великобритания'),
    ('winston-duke', 'Уинстон Дьюк', '1986-11-18', null, 'Тобаго'),
    ('dominique-thorne', 'Доминик Торн', null, null, 'Нью-Йорк, США'),
    ('zawe-ashton', 'Зави Эштон', null, null, 'Великобритания'),
    ('emma-corrin', 'Эмма Коррин', null, null, 'Великобритания'),
    ('hannah-john-kamen', 'Ханна Джон-Кеймен', null, null, 'Великобритания'),
    ('lewis-pullman', 'Льюис Пуллман', null, null, 'США'),
    ('lee-pace', 'Ли Пейс', '1979-03-25', null, 'Чикаго, США'),
    ('karen-gillan', 'Карен Гилан', '1987-11-28', null, 'Инвернесс, Шотландия'),
    ('michael-rooker', 'Майкл Рукер', '1955-04-06', null, 'Джеспер, США'),
    ('pom-klementieff', 'Пом Клементьефф', '1986-05-03', null, 'Квебек, Канада'),
    ('ralph-ineson', 'Ральф Айнесон', null, null, 'Великобритания'),
    ('julia-garner', 'Джулия Гарнер', '1994-02-01', null, 'Бронкс, США'),
    ('mickey-rourke', 'Микки Рурк', '1952-09-16', null, 'Майами, США');

-- ---------- 5. ВНЕШНИЕ ИЗОБРАЖЕНИЯ ----------
insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('external', 'https://upload.wikimedia.org/wikipedia/en/a/a8/Iron_Monger_%28Obadiah_Stane%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/png', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/c/cb/Whiplash_Profile.png/revision/latest?cb=20240227160708', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/b1/Iron_man_2_50.jpg/revision/latest?cb=20141204045154', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a4/Abomination_Infobox.jpg/revision/latest?cb=20231020212349', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/8/86/Betty_Ross.jpg/revision/latest?cb=20160101141249', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/0/02/Odin_Infobox.png/revision/latest?cb=20250203212940', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/e/ea/Heimdall_Infobox.jpg/revision/latest?cb=20250203022212', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/db/Mighty_Thor_Infobox.jpg/revision/latest?cb=20240802141811', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/d8/Valkyrie_in_LoveAndThunder_Poster.png/revision/latest?cb=20231021012751', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/8/80/Korg_-_Infobox.jpg/revision/latest?cb=20231021012818', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/8/84/Malekith_the_Accursed_Profile.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/6b/Peggy_Carter_Infobox.png/revision/latest?cb=20250209154948', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/8/82/Sharon_Carter_%28Marvel_Comics_character%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/png', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/6d/Red_Skull_Infobox.png/revision/latest?cb=20190808103105', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/3/3e/Alexander_Pierce_profile.png/revision/latest?cb=20231022031139', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/f/f4/Maria_Hill_Infobox.jpg/revision/latest?cb=20250203210426', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/6a/Ultron_Infobox.jpg/revision/latest?cb=20261116120014', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/2/28/Quicksilver_%28Marvel_Comics%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/png', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/0/0e/Hank_Pym_Quantumania.jpg/revision/latest?cb=20231124223815', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/22/Wasp_Quantumania.jpg/revision/latest?cb=20231124223547', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/4/4b/Cassie_Lang_Infobox.jpg/revision/latest?cb=20231124223701', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/9/93/European_wasp_white_bg.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/5/50/Luis_Infobox.jpg/revision/latest?cb=20150811230030', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/f/f2/Kaecilius.png/revision/latest?cb=20250211065758', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/dc/Ancient_One.png/revision/latest?cb=20231020202432', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a8/America_Chavez.png/revision/latest?cb=20231021153752', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/9/9d/Black_Panther_Textless_Character_Poster_03.jpg/revision/latest?cb=20231024003905', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/2f/Black_Panther_Wakanda_Forever_poster_025_Textless.jpg/revision/latest?cb=20240802143959', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/25/Black_Panther_Wakanda_Forever_poster_024_Textless.jpg/revision/latest?cb=20240802144734', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/1/1a/Ramonda_Infobox.png/revision/latest?cb=20231021151049', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/e/e4/M%27Baku_Infobox.png/revision/latest?cb=20261118183032', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/bf/Namor_Infobox.png/revision/latest?cb=20261118181530', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/a/a8/2020_Ironheart_1.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/22/Ms._Marvel_Infobox.png/revision/latest?cb=20240120054811', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/dc/Monica_Rambeau_Profile.png/revision/latest?cb=20240120054741', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/bb/Dar-Benn_Promo.jpg/revision/latest?cb=20231201092608', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/ad/Deadpool_Infobox.png/revision/latest?cb=20240522015012', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/7/7c/Wolverine_Infobox.png/revision/latest?cb=20260809165635', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/ac/Cassandra_Nova.png/revision/latest?cb=20240628203222', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a0/Red_Guardian_Infobox.jpg/revision/latest?cb=20261118181834', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/9/91/Ghost_%28Marvel_character%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/0/0f/Ronan_the_Accuser_Infobox.jpg/revision/latest?cb=20241127020215', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/3/37/Nebula_Vol._3.jpg/revision/latest?cb=20240802144159', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/9/9b/Yondu_Infobox.png/revision/latest?cb=20250204003244', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/27/Mantis_Infobox.jpg/revision/latest?cb=20241126000747', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a7/Galactus.png/revision/latest?cb=20250518161359', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/65/Shalla-Bal_%28Silver_Surfer%29_Infobox.png/revision/latest?cb=20250716023128', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/6/6c/Christopher_Eccleston_%2849133041448%29.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/e/e1/James_Spader_by_Gage_Skidmore.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Mads_Mikkelsen_at_82nd_Venice_International_Film_Festival_%28cropped2%29.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/0/03/Winston_Duke_by_Gage_Skidmore.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/f/fb/DominiqueThorn-byPhilipRomano.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Zawe_Ashton_2013.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/9/9a/Emma_Corrin_at_the_83rd_Venice_International_Film_Festival.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/c/ce/Hannah_John-Kamen_MTV_International_2018_%28cropped%29.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/c/c0/Lewis_Pullman_at_San_Diego_Comic_Con_2026-2.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/0/0b/Lee_Pace_at_Foundations_Season_3_press_day.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/8e/Michael_Rooker_Photo_Op_GalaxyCon_Raleigh_2025.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/6/67/Pom_Klementieff_at_the_2025_Cannes_Film_Festival_02.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/86/Ralph_Ineson.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/0/0b/Julia_Garner_in_2020%2C_cropped.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/5/5e/Mickey_Rourke_in_Moscow.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/2a/Thing_Infobox.png/revision/latest?cb=20250716011850', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/b8/Human_Torch_Infobox.png/revision/latest?cb=20250716012601', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/8/8e/Yelena_Belova_Infobox.jpg/revision/latest?cb=20261105174445', 'image/jpeg', 0),
    ('external', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/69/Invisible_Woman_Infobox.png/revision/latest?cb=20261118181407', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Awkwafina_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/5/54/Alan_Taylor_2013_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/12/Angelina_Jolie-643531_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/16/Ryan-fleck-anne-boden.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/36/Ben_Mendelsohn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/41/Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/83/Vin_Diesel_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/bd/Destin_Daniel_Cretton_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/0/0e/Jake_Gyllenhaal_2019_by_Glenn_Francis.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/5/5d/Jacob_Batalon_%2828035642754%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/a/a3/Jake_Schreier_Deauville_2012.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/bc/Gemma_Chan_at_the_2026_Berlin_International_Film_Festival-69949_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/bf/Joseph_Quinn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/a/a7/John_Debney.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/a/a2/John_Murphy_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/32/David_Harbour_2025.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Guests_at_the_2026_Met_Gala_416_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/32/Kit_harrington_by_sachyn_mital_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/2/28/Craig_Armstrong_%28Composer%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/webp', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/2/2f/Lashana_Lynch_interview_2019.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/ba/Lorne_Balfe.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Michael_Keaton-63916_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/1b/Marisa_Tomei_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/2/23/Sundance_Film_Festival_2024_-_DEVO_-_Mark_Mothersbaugh-104A2603.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Matt_Shakman.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/d/dd/Nia_DaCosta_on_the_Green_Carpet_at_the_2025_Zurich_Film_Festival_11.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/2/2b/PaulBettany-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/3b/Richard_Madden_%2848462874707%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/0/03/Tell_Them_Willie_Boy_Is_Here_%E2%80%93_Robert_Redford_photo.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/80/MKr383631_Salma_Hayek_%28Women_In_Motion%2C_Cannes_2025%29_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/9/94/Sadie_Sink_%2843914734441%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/f/f3/Sam_Raimi_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/40/Tony_Leung_as_the_President_of_the_International_Competition_Jury_at_Opening_Ceremony_of_the_Tokyo_International_Film_Festival_2024_%2854578353950%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Wyatt_Russell_at_Comic_Con_Connections_26_19_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/81/Harrison_Ford_-_Televerse_2025-03.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/a/ac/Chlo%C3%A9_Zhao_at_the_2026_Berlin_International_Film_Festival-68507.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/43/Shawn_Levy_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/e/e0/Ebon_Moss-Bachrach_at_the_2026_New_York_Film_Festival_%282%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/9/9c/Emily_VanCamp_at_Televerse_2026.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original', 'image/jpeg', 0)
on conflict (bucket, object_key) do nothing;

-- ---------- 6. ПРИВЯЗКА КАРТИНОК ----------
insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)
select c.id, mo.id, 'portrait', c.name, 1, true
from (values
    ('obadiah-stane', 'https://upload.wikimedia.org/wikipedia/en/a/a8/Iron_Monger_%28Obadiah_Stane%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('ivan-vanko', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/c/cb/Whiplash_Profile.png/revision/latest?cb=20240227160708'),
    ('justin-hammer', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/b1/Iron_man_2_50.jpg/revision/latest?cb=20141204045154'),
    ('emil-blonsky', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a4/Abomination_Infobox.jpg/revision/latest?cb=20231020212349'),
    ('betty-ross', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/8/86/Betty_Ross.jpg/revision/latest?cb=20160101141249'),
    ('odin', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/0/02/Odin_Infobox.png/revision/latest?cb=20250203212940'),
    ('heimdall', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/e/ea/Heimdall_Infobox.jpg/revision/latest?cb=20250203022212'),
    ('jane-foster', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/db/Mighty_Thor_Infobox.jpg/revision/latest?cb=20240802141811'),
    ('valkyrie', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/d8/Valkyrie_in_LoveAndThunder_Poster.png/revision/latest?cb=20231021012751'),
    ('korg', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/8/80/Korg_-_Infobox.jpg/revision/latest?cb=20231021012818'),
    ('malekith', 'https://upload.wikimedia.org/wikipedia/en/8/84/Malekith_the_Accursed_Profile.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('peggy-carter', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/6b/Peggy_Carter_Infobox.png/revision/latest?cb=20250209154948'),
    ('sharon-carter', 'https://upload.wikimedia.org/wikipedia/en/8/82/Sharon_Carter_%28Marvel_Comics_character%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('red-skull', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/6d/Red_Skull_Infobox.png/revision/latest?cb=20190808103105'),
    ('alexander-pierce', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/3/3e/Alexander_Pierce_profile.png/revision/latest?cb=20231022031139'),
    ('maria-hill', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/f/f4/Maria_Hill_Infobox.jpg/revision/latest?cb=20250203210426'),
    ('ultron', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/6a/Ultron_Infobox.jpg/revision/latest?cb=20261116120014'),
    ('pietro-maximoff', 'https://upload.wikimedia.org/wikipedia/en/2/28/Quicksilver_%28Marvel_Comics%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('hank-pym', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/0/0e/Hank_Pym_Quantumania.jpg/revision/latest?cb=20231124223815'),
    ('janet-van-dyne', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/22/Wasp_Quantumania.jpg/revision/latest?cb=20231124223547'),
    ('cassie-lang', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/4/4b/Cassie_Lang_Infobox.jpg/revision/latest?cb=20231124223701'),
    ('darren-cross', 'https://upload.wikimedia.org/wikipedia/commons/9/93/European_wasp_white_bg.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('luis', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/5/50/Luis_Infobox.jpg/revision/latest?cb=20150811230030'),
    ('kaecilius', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/f/f2/Kaecilius.png/revision/latest?cb=20250211065758'),
    ('ancient-one', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/dc/Ancient_One.png/revision/latest?cb=20231020202432'),
    ('america-chavez', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a8/America_Chavez.png/revision/latest?cb=20231021153752'),
    ('erik-killmonger', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/9/9d/Black_Panther_Textless_Character_Poster_03.jpg/revision/latest?cb=20231024003905'),
    ('nakia', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/2f/Black_Panther_Wakanda_Forever_poster_025_Textless.jpg/revision/latest?cb=20240802143959'),
    ('okoye', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/25/Black_Panther_Wakanda_Forever_poster_024_Textless.jpg/revision/latest?cb=20240802144734'),
    ('ramonda', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/1/1a/Ramonda_Infobox.png/revision/latest?cb=20231021151049'),
    ('mbaku', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/e/e4/M%27Baku_Infobox.png/revision/latest?cb=20261118183032'),
    ('namor', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/bf/Namor_Infobox.png/revision/latest?cb=20261118181530'),
    ('riri-williams', 'https://upload.wikimedia.org/wikipedia/en/a/a8/2020_Ironheart_1.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('kamala-khan', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/22/Ms._Marvel_Infobox.png/revision/latest?cb=20240120054811'),
    ('monica-rambo', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/d/dc/Monica_Rambeau_Profile.png/revision/latest?cb=20240120054741'),
    ('dar-benn', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/bb/Dar-Benn_Promo.jpg/revision/latest?cb=20231201092608'),
    ('deadpool', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/ad/Deadpool_Infobox.png/revision/latest?cb=20240522015012'),
    ('wolverine', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/7/7c/Wolverine_Infobox.png/revision/latest?cb=20260809165635'),
    ('cassandra-nova', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/ac/Cassandra_Nova.png/revision/latest?cb=20240628203222'),
    ('red-guardian', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a0/Red_Guardian_Infobox.jpg/revision/latest?cb=20261118181834'),
    ('ghost', 'https://upload.wikimedia.org/wikipedia/en/9/91/Ghost_%28Marvel_character%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('ronan', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/0/0f/Ronan_the_Accuser_Infobox.jpg/revision/latest?cb=20241127020215'),
    ('nebula', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/3/37/Nebula_Vol._3.jpg/revision/latest?cb=20240802144159'),
    ('yondu', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/9/9b/Yondu_Infobox.png/revision/latest?cb=20250204003244'),
    ('mantis', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/27/Mantis_Infobox.jpg/revision/latest?cb=20241126000747'),
    ('galactus', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/a/a7/Galactus.png/revision/latest?cb=20250518161359'),
    ('shalla-bal', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/65/Shalla-Bal_%28Silver_Surfer%29_Infobox.png/revision/latest?cb=20250716023128'),
    ('ben-grimm', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/2/2a/Thing_Infobox.png/revision/latest?cb=20250716011850'),
    ('johnny-storm', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/b/b8/Human_Torch_Infobox.png/revision/latest?cb=20250716012601'),
    ('natasha-romanoff', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/8/8e/Yelena_Belova_Infobox.jpg/revision/latest?cb=20261105174445'),
    ('sue-storm', 'https://static.wikia.nocookie.net/marvelcinematicuniverse/images/6/69/Invisible_Woman_Infobox.png/revision/latest?cb=20261118181407')
) as pv(char_slug, url)
join characters c on c.slug = pv.char_slug
join media_objects mo on mo.object_key = pv.url and mo.bucket = 'external';

insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)
select p.id, mo.id, 'portrait', p.full_name, 1, true
from (values
    ('christopher-eccleston', 'https://upload.wikimedia.org/wikipedia/commons/6/6c/Christopher_Eccleston_%2849133041448%29.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('james-spader', 'https://upload.wikimedia.org/wikipedia/commons/e/e1/James_Spader_by_Gage_Skidmore.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('mads-mikkelsen', 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Mads_Mikkelsen_at_82nd_Venice_International_Film_Festival_%28cropped2%29.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('winston-duke', 'https://upload.wikimedia.org/wikipedia/commons/0/03/Winston_Duke_by_Gage_Skidmore.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('dominique-thorne', 'https://upload.wikimedia.org/wikipedia/commons/f/fb/DominiqueThorn-byPhilipRomano.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('zawe-ashton', 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Zawe_Ashton_2013.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('emma-corrin', 'https://upload.wikimedia.org/wikipedia/commons/9/9a/Emma_Corrin_at_the_83rd_Venice_International_Film_Festival.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('hannah-john-kamen', 'https://upload.wikimedia.org/wikipedia/commons/c/ce/Hannah_John-Kamen_MTV_International_2018_%28cropped%29.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('lewis-pullman', 'https://upload.wikimedia.org/wikipedia/commons/c/c0/Lewis_Pullman_at_San_Diego_Comic_Con_2026-2.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('lee-pace', 'https://upload.wikimedia.org/wikipedia/commons/0/0b/Lee_Pace_at_Foundations_Season_3_press_day.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('michael-rooker', 'https://upload.wikimedia.org/wikipedia/commons/8/8e/Michael_Rooker_Photo_Op_GalaxyCon_Raleigh_2025.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('pom-klementieff', 'https://upload.wikimedia.org/wikipedia/commons/6/67/Pom_Klementieff_at_the_2025_Cannes_Film_Festival_02.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('ralph-ineson', 'https://upload.wikimedia.org/wikipedia/commons/8/86/Ralph_Ineson.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('julia-garner', 'https://upload.wikimedia.org/wikipedia/commons/0/0b/Julia_Garner_in_2020%2C_cropped.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('mickey-rourke', 'https://upload.wikimedia.org/wikipedia/commons/5/5e/Mickey_Rourke_in_Moscow.jpg?utm_source=ru.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('awkwafina', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Awkwafina_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('alan-taylor', 'https://upload.wikimedia.org/wikipedia/commons/5/54/Alan_Taylor_2013_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('angelina-jolie', 'https://upload.wikimedia.org/wikipedia/commons/1/12/Angelina_Jolie-643531_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('anna-boden', 'https://upload.wikimedia.org/wikipedia/commons/1/16/Ryan-fleck-anne-boden.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('ben-mendelsohn', 'https://upload.wikimedia.org/wikipedia/commons/3/36/Ben_Mendelsohn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('bradley-cooper', 'https://upload.wikimedia.org/wikipedia/commons/4/41/Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('vin-diesel', 'https://upload.wikimedia.org/wikipedia/commons/8/83/Vin_Diesel_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('destin-daniel-cretton', 'https://upload.wikimedia.org/wikipedia/commons/b/bd/Destin_Daniel_Cretton_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('jake-gyllenhaal', 'https://upload.wikimedia.org/wikipedia/commons/0/0e/Jake_Gyllenhaal_2019_by_Glenn_Francis.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('jacob-batalon', 'https://upload.wikimedia.org/wikipedia/commons/5/5d/Jacob_Batalon_%2828035642754%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('jake-schreier', 'https://upload.wikimedia.org/wikipedia/commons/a/a3/Jake_Schreier_Deauville_2012.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('gemma-chan', 'https://upload.wikimedia.org/wikipedia/commons/b/bc/Gemma_Chan_at_the_2026_Berlin_International_Film_Festival-69949_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('joseph-quinn', 'https://upload.wikimedia.org/wikipedia/commons/b/bf/Joseph_Quinn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('john-debney', 'https://upload.wikimedia.org/wikipedia/commons/a/a7/John_Debney.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('john-murphy', 'https://upload.wikimedia.org/wikipedia/commons/a/a2/John_Murphy_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('david-harbour', 'https://upload.wikimedia.org/wikipedia/commons/3/32/David_Harbour_2025.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('danny-ramirez', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Guests_at_the_2026_Met_Gala_416_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('kit-harington', 'https://upload.wikimedia.org/wikipedia/commons/3/32/Kit_harrington_by_sachyn_mital_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('craig-armstrong', 'https://upload.wikimedia.org/wikipedia/en/2/28/Craig_Armstrong_%28Composer%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('lashana-lynch', 'https://upload.wikimedia.org/wikipedia/commons/2/2f/Lashana_Lynch_interview_2019.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('lorne-balfe', 'https://upload.wikimedia.org/wikipedia/commons/b/ba/Lorne_Balfe.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('michael-keaton', 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Michael_Keaton-63916_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('marisa-tomei', 'https://upload.wikimedia.org/wikipedia/commons/1/1b/Marisa_Tomei_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('mark-mothersbaugh', 'https://upload.wikimedia.org/wikipedia/commons/2/23/Sundance_Film_Festival_2024_-_DEVO_-_Mark_Mothersbaugh-104A2603.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('matt-shakman', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Matt_Shakman.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('nia-dacosta', 'https://upload.wikimedia.org/wikipedia/commons/d/dd/Nia_DaCosta_on_the_Green_Carpet_at_the_2025_Zurich_Film_Festival_11.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('paul-bettany', 'https://upload.wikimedia.org/wikipedia/commons/2/2b/PaulBettany-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('ryan-fleck', 'https://upload.wikimedia.org/wikipedia/commons/1/16/Ryan-fleck-anne-boden.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('richard-madden', 'https://upload.wikimedia.org/wikipedia/commons/3/3b/Richard_Madden_%2848462874707%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('robert-redford', 'https://upload.wikimedia.org/wikipedia/commons/0/03/Tell_Them_Willie_Boy_Is_Here_%E2%80%93_Robert_Redford_photo.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('salma-hayek', 'https://upload.wikimedia.org/wikipedia/commons/8/80/MKr383631_Salma_Hayek_%28Women_In_Motion%2C_Cannes_2025%29_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('sadie-sink', 'https://upload.wikimedia.org/wikipedia/commons/9/94/Sadie_Sink_%2843914734441%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('sam-raimi', 'https://upload.wikimedia.org/wikipedia/commons/f/f3/Sam_Raimi_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('tony-leung', 'https://upload.wikimedia.org/wikipedia/commons/4/40/Tony_Leung_as_the_President_of_the_International_Competition_Jury_at_Opening_Ceremony_of_the_Tokyo_International_Film_Festival_2024_%2854578353950%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('wyatt-russell', 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Wyatt_Russell_at_Comic_Con_Connections_26_19_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('harrison-ford', 'https://upload.wikimedia.org/wikipedia/commons/8/81/Harrison_Ford_-_Televerse_2025-03.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('chloe-zhao', 'https://upload.wikimedia.org/wikipedia/commons/a/ac/Chlo%C3%A9_Zhao_at_the_2026_Berlin_International_Film_Festival-68507.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('shawn-levy', 'https://upload.wikimedia.org/wikipedia/commons/4/43/Shawn_Levy_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('ebon-moss-bachrach', 'https://upload.wikimedia.org/wikipedia/commons/e/e0/Ebon_Moss-Bachrach_at_the_2026_New_York_Film_Festival_%282%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original'),
    ('emily-vancamp', 'https://upload.wikimedia.org/wikipedia/commons/9/9c/Emily_VanCamp_at_Televerse_2026.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=original')
) as pv(person_slug, url)
join people p on p.slug = pv.person_slug
join media_objects mo on mo.object_key = pv.url and mo.bucket = 'external';

-- ---------- 7. КАСТ: заполняем «пустые» роли ----------
update movie_cast set character_id = (select id from characters where slug = 'obadiah-stane')
where movie_id = (select id from movies where slug = 'iron-man')
  and person_id = (select id from people where slug = 'jeff-bridges');
update movie_cast set character_id = (select id from characters where slug = 'betty-ross')
where movie_id = (select id from movies where slug = 'the-incredible-hulk')
  and person_id = (select id from people where slug = 'liv-tyler');
update movie_cast set character_id = (select id from characters where slug = 'emil-blonsky')
where movie_id = (select id from movies where slug = 'the-incredible-hulk')
  and person_id = (select id from people where slug = 'tim-roth');
update movie_cast set character_id = (select id from characters where slug = 'thaddeus-ross')
where movie_id = (select id from movies where slug = 'the-incredible-hulk')
  and person_id = (select id from people where slug = 'william-hurt');
update movie_cast set character_id = (select id from characters where slug = 'james-rhodes')
where movie_id = (select id from movies where slug = 'iron-man-2')
  and person_id = (select id from people where slug = 'don-cheadle');
update movie_cast set character_id = (select id from characters where slug = 'odin')
where movie_id = (select id from movies where slug = 'thor')
  and person_id = (select id from people where slug = 'anthony-hopkins');
update movie_cast set character_id = (select id from characters where slug = 'jane-foster')
where movie_id = (select id from movies where slug = 'thor')
  and person_id = (select id from people where slug = 'natalie-portman');
update movie_cast set character_id = (select id from characters where slug = 'heimdall')
where movie_id = (select id from movies where slug = 'thor')
  and person_id = (select id from people where slug = 'idris-elba');
update movie_cast set character_id = (select id from characters where slug = 'peggy-carter')
where movie_id = (select id from movies where slug = 'captain-america-first-avenger')
  and person_id = (select id from people where slug = 'hayley-atwell');
update movie_cast set character_id = (select id from characters where slug = 'maria-hill')
where movie_id = (select id from movies where slug = 'the-avengers')
  and person_id = (select id from people where slug = 'cobie-smulders');
update movie_cast set character_id = (select id from characters where slug = 'pietro-maximoff')
where movie_id = (select id from movies where slug = 'avengers-age-of-ultron')
  and person_id = (select id from people where slug = 'aaron-taylor-johnson');
update movie_cast set character_id = (select id from characters where slug = 'hank-pym')
where movie_id = (select id from movies where slug = 'ant-man')
  and person_id = (select id from people where slug = 'michael-douglas');
update movie_cast set character_id = (select id from characters where slug = 'darren-cross')
where movie_id = (select id from movies where slug = 'ant-man')
  and person_id = (select id from people where slug = 'corey-stoll');
update movie_cast set character_id = (select id from characters where slug = 'hela')
where movie_id = (select id from movies where slug = 'thor-ragnarok')
  and person_id = (select id from people where slug = 'cate-blanchett');
update movie_cast set character_id = (select id from characters where slug = 'valkyrie')
where movie_id = (select id from movies where slug = 'thor-ragnarok')
  and person_id = (select id from people where slug = 'tessa-thompson');
update movie_cast set character_id = (select id from characters where slug = 'erik-killmonger')
where movie_id = (select id from movies where slug = 'black-panther')
  and person_id = (select id from people where slug = 'michael-b-jordan');
update movie_cast set character_id = (select id from characters where slug = 'nakia')
where movie_id = (select id from movies where slug = 'black-panther')
  and person_id = (select id from people where slug = 'lupita-nyongo');
update movie_cast set character_id = (select id from characters where slug = 'okoye')
where movie_id = (select id from movies where slug = 'black-panther')
  and person_id = (select id from people where slug = 'danai-gurira');
update movie_cast set character_id = (select id from characters where slug = 'ramonda')
where movie_id = (select id from movies where slug = 'black-panther-wakanda-forever')
  and person_id = (select id from people where slug = 'angela-bassett');
update movie_cast set character_id = null
where movie_id = (select id from movies where slug = 'ant-man-and-the-wasp-quantumania')
  and person_id = (select id from people where slug = 'jonathan-majors');
update movie_cast set character_id = (select id from characters where slug = 'cassie-lang')
where movie_id = (select id from movies where slug = 'ant-man-and-the-wasp-quantumania')
  and person_id = (select id from people where slug = 'kathryn-newton');
update movie_cast set character_id = (select id from characters where slug = 'janet-van-dyne')
where movie_id = (select id from movies where slug = 'ant-man-and-the-wasp')
  and person_id = (select id from people where slug = 'michelle-pfeiffer');
update movie_cast set character_id = (select id from characters where slug = 'kamala-khan')
where movie_id = (select id from movies where slug = 'the-marvels')
  and person_id = (select id from people where slug = 'iman-vellani');
update movie_cast set character_id = (select id from characters where slug = 'monica-rambo')
where movie_id = (select id from movies where slug = 'the-marvels')
  and person_id = (select id from people where slug = 'teyonah-parris');
update movie_cast set character_id = (select id from characters where slug = 'deadpool')
where movie_id = (select id from movies where slug = 'deadpool-and-wolverine')
  and person_id = (select id from people where slug = 'ryan-reynolds');
update movie_cast set character_id = (select id from characters where slug = 'wolverine')
where movie_id = (select id from movies where slug = 'deadpool-and-wolverine')
  and person_id = (select id from people where slug = 'hugh-jackman');
update movie_cast set character_id = (select id from characters where slug = 'john-walker')
where movie_id = (select id from movies where slug = 'thunderbolts')
  and person_id = (select id from people where slug = 'wyatt-russell');
update movie_cast set character_id = (select id from characters where slug = 'red-guardian')
where movie_id = (select id from movies where slug = 'thunderbolts')
  and person_id = (select id from people where slug = 'david-harbour');
update movie_cast set character_id = (select id from characters where slug = 'thaddeus-ross')
where movie_id = (select id from movies where slug = 'captain-america-brave-new-world')
  and person_id = (select id from people where slug = 'harrison-ford');

-- ---------- 8. КАСТ: новые роли ----------
insert into movie_cast (movie_id, person_id, character_id, billing_order)
select m.id, p.id, c.id, mc.billing
from (values
    ('the-avengers', 'paul-bettany', null, 10),
    ('thor-ragnarok', 'taika-waititi', 'korg', 6),
    ('doctor-strange', 'tilda-swinton', 'ancient-one', 5),
    ('doctor-strange', 'mads-mikkelsen', 'kaecilius', 6),
    ('black-panther', 'winston-duke', 'mbaku', 7),
    ('black-panther-wakanda-forever', 'dominique-thorne', 'riri-williams', 6),
    ('the-marvels', 'zawe-ashton', 'dar-benn', 5),
    ('deadpool-and-wolverine', 'emma-corrin', 'cassandra-nova', 3),
    ('thunderbolts', 'lewis-pullman', 'sentry', 6),
    ('guardians-of-the-galaxy', 'lee-pace', 'ronan', 6),
    ('guardians-of-the-galaxy', 'karen-gillan', 'nebula', 7),
    ('guardians-of-the-galaxy', 'michael-rooker', 'yondu', 8),
    ('guardians-of-the-galaxy-vol-2', 'pom-klementieff', 'mantis', 3),
    ('guardians-of-the-galaxy-vol-2', 'michael-rooker', 'yondu', 6),
    ('iron-man-2', 'mickey-rourke', null, 6),
    ('thor-the-dark-world', 'christopher-eccleston', 'malekith', 5),
    ('ant-man', 'michael-pena', 'luis', 5)
) as mc(movie_slug, person_slug, char_slug, billing)
join movies m  on m.slug = mc.movie_slug
join people p  on p.slug = mc.person_slug
left join characters c on c.slug = mc.char_slug;
