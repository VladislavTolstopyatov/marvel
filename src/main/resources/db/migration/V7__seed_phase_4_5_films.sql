-- ============================================================================
-- V7: Фазы 4–6 — фильмы, уже вышедшие к 2026 году.
--
-- 14 новых фильмов: от «Чёрной вдовы» (2021) до
-- «Фантастической четверки: Первые шаги» (2025), плюс новые персонажи,
-- актёры, режиссёры, композиторы, каст, крю, OST-альбомы с треками и факты.
--
-- Хронология перенумерована целиком по официальному таймлайну студии:
-- «Чёрная вдова» встаёт между «Противостоянием» и «Войной бесконечности»,
-- пост-Эндгейм фильмы продолжаются с №24.
-- ============================================================================

-- ============================================================================
-- 1. ПЕРЕНОУМЕРАЦИЯ ХРОНОЛОГИИ (чтобы «Чёрная вдова» легла на своё место)
-- ============================================================================
update movies set chronology_order = 16 where slug = 'black-widow';
update movies set chronology_order = 17 where slug = 'black-panther';
update movies set chronology_order = 18 where slug = 'spider-man-homecoming';
update movies set chronology_order = 19 where slug = 'doctor-strange';
update movies set chronology_order = 20 where slug = 'thor-ragnarok';
update movies set chronology_order = 21 where slug = 'ant-man-and-the-wasp';
update movies set chronology_order = 22 where slug = 'avengers-infinity-war';
update movies set chronology_order = 23 where slug = 'avengers-endgame';
update movies set chronology_order = 24 where slug = 'spider-man-far-from-home';

-- ============================================================================
-- 2. НОВЫЕ ФИЛЬМЫ
-- ============================================================================
insert into movies (slug, title, original_title, tagline, synopsis, release_date,
                    runtime_minutes, status, phase_id, trailer_url, chronology_order)
values
    -- ---------- Phase 4 ----------
    ('black-widow', 'Чёрная вдова', 'Black Widow', null,
     'Наташа Романофф лицом к лицу встречается с собственным прошлым: Красная комната снова в строю, а между «Противостоянием» и «Войной бесконечности» у неё есть время всё исправить.',
     '2021-07-09', 134, 'released', (select id from mcu_phases where name = 'Phase 4'), null, 16),
    ('shang-chi', 'Шан-Чи и легенда десяти колец', 'Shang-Chi and the Legend of the Ten Rings', null,
     'Шан-Чи, мастер кунг-фу, скрывается от отца-бессмертного Венву, главы организации «Десять колец». Прошлое настигает его — и предстоит выбор, кем стать.',
     '2021-09-03', 132, 'released', (select id from mcu_phases where name = 'Phase 4'), null, 25),
    ('eternals', 'Вечные', 'Eternals', null,
     'Древняя раса бессмертных, тайно живущая на Земле тысячи лет, воссоединяется после событий «Финала», чтобы остановить Девиантов — и столкнуться с судьбой планеты.',
     '2021-11-05', 156, 'released', (select id from mcu_phases where name = 'Phase 4'), null, 26),
    ('spider-man-no-way-home', 'Человек-паук: Нет пути домой', 'Spider-Man: No Way Home', null,
     'Пытаясь скрыть личность Человека-паука, Питер просит Доктора Стрэнджа о заклинании — и открывает мультивселенную. В его мир приходят злодеи и другие Человеки-пауки.',
     '2021-12-17', 148, 'released', (select id from mcu_phases where name = 'Phase 4'),
     'https://www.youtube.com/watch?v=JfVOs4VSpmA', 27),
    ('doctor-strange-multiverse-of-madness', 'Доктор Стрэндж: В мультивселенной безумия', 'Doctor Strange in the Multiverse of Madness', null,
     'Стрэндж путешествует по безумным вселенным, спасая подростка Америку Чавес от Ванды Максимофф, одержимой воссоединением с потерянными детьми.',
     '2022-05-06', 126, 'released', (select id from mcu_phases where name = 'Phase 4'), null, 28),
    ('thor-love-and-thunder', 'Тор: Любовь и гром', 'Thor: Love and Thunder', null,
     'Тор ищет себя, а Горр Богобойца охотится на богов по всей галактике. Джейн Фостер берёт Мьёльнир и становится Могучим Тором.',
     '2022-07-08', 119, 'released', (select id from mcu_phases where name = 'Phase 4'), null, 29),
    ('black-panther-wakanda-forever', 'Чёрная пантера: Ваканда навеки', 'Black Panther: Wakanda Forever', null,
     'Ваканда оплакивает Т’Чаллу и защищает вибраниум от подводного народа Намора. Королевой и Чёрной Пантерой должны стать те, кто остался.',
     '2022-11-11', 161, 'released', (select id from mcu_phases where name = 'Phase 4'), null, 30),
    -- ---------- Phase 5 ----------
    ('ant-man-and-the-wasp-quantumania', 'Человек-муравей и Оса: Квантомания', 'Ant-Man and the Wasp: Quantumania', null,
     'Семья Лэнгов затянута в квантовый мир и сталкивается с Кангом Завоевателем — угрозой, стоящей за всей Мультисагой.',
     '2023-02-17', 124, 'released', (select id from mcu_phases where name = 'Phase 5'), null, 31),
    ('guardians-of-the-galaxy-vol-3', 'Стражи Галактики. Часть 3', 'Guardians of the Galaxy Vol. 3', null,
     'История происхождения Ракеты — и последний великий поход Стражей Галактики, ради спасения одного друга.',
     '2023-05-05', 150, 'released', (select id from mcu_phases where name = 'Phase 5'), null, 32),
    ('the-marvels', 'Марвелы', 'The Marvels', null,
     'Силы Кэрол Дэнверс, Моники Рамбо и Камалы Хан переплетаются при каждом использовании — трём героиням предстоит стать командой.',
     '2023-11-10', 105, 'released', (select id from mcu_phases where name = 'Phase 5'), null, 33),
    ('deadpool-and-wolverine', 'Дэдпул и Росомаха', 'Deadpool & Wolverine', null,
     'Дэдпул нанимает упрямого Росомаху из другой вселенной, чтобы спасти свой мир от планов Управления времени — и выяснить, кто из них «мутант-избранный».',
     '2024-07-26', 128, 'released', (select id from mcu_phases where name = 'Phase 5'), null, 34),
    ('captain-america-brave-new-world', 'Капитан Америка: Новый мир', 'Captain America: Brave New World', null,
     'Сэм Уилсон уже официально Капитан Америка — и распутывает заговор в Белом доме, способный ввергнуть мир в новую войну.',
     '2025-02-14', 118, 'released', (select id from mcu_phases where name = 'Phase 5'), null, 35),
    ('thunderbolts', 'Громовержцы*', 'Thunderbolts*', null,
     'Валентина Аллегра де Фонтейн собирает команду антигероев для грязной работы — и сталкивает их с существом по имени Боб, которое сильнее всех вместе взятых.',
     '2025-05-02', 127, 'released', (select id from mcu_phases where name = 'Phase 5'), null, 36),
    -- ---------- Phase 6 ----------
    ('fantastic-four-first-steps', 'Фантастическая четверка: Первые шаги', 'The Fantastic Four: First Steps', null,
     'Ретро-футуристическая альтернативная вселенная 1960-х: первая семья Marvel — Мистер Фантастик, Невидимая женщина, Человек-факел и Существо — против пожирающего миров Галактуса.',
     '2025-07-25', 115, 'released', (select id from mcu_phases where name = 'Phase 6'), null, 37);

-- ============================================================================
-- 3. ФАКТЫ О СЪЁМКАХ
-- ============================================================================
insert into movie_facts (movie_id, body, sort_order)
select m.id, f.body, f.sort_order
from (values
    ('black-widow', 1, 'Первый фильм фазы 4 — вышел одновременно в кинотеатрах и на Disney+ с подпиской Premier Access.'),
    ('black-widow', 2, 'События разворачиваются между «Противостоянием» и «Войной бесконечности» — редкое для MCU «вставное» время.'),
    ('shang-chi', 1, 'Первый фильм Marvel Studios с азиатским супергероем в главной роли.'),
    ('shang-chi', 2, 'Бен Кингсли вернулся к роли Тревора Слэттери — «Мандарина» из «Железного человека 3».'),
    ('eternals', 1, 'Хронология фильма охватывает семь тысяч лет истории Земли — от Месопотамии до наших дней.'),
    ('eternals', 2, 'Хлоя Чжао стала первым режиссёром MCU, уже обладавшим «Оскаром» на момент съёмок.'),
    ('spider-man-no-way-home', 1, 'В фильме вернулись прежние Человеки-пауки — Тоби Магуайр и Эндрю Гарфилд; их участие скрывали вплоть до премьеры.'),
    ('spider-man-no-way-home', 2, 'Фильм собрал больше миллиарда долларов в разгар пандемии — третий результат 2021 года.'),
    ('doctor-strange-multiverse-of-madness', 1, 'Режиссёр Сэм Рэйми — легенда хоррор-жанра, поэтому «мультивселенная безумия» получилась самым мрачным фильмом фазы 4.'),
    ('doctor-strange-multiverse-of-madness', 2, 'Америка Чавес впервые появилась в живом кино: её порталы между вселенными — ключ к сюжету.'),
    ('thor-love-and-thunder', 1, 'Кристиан Бэйл сыграл Горра Богобойцу — классического злодея Тора, впервые перенесённого в кино.'),
    ('thor-love-and-thunder', 2, 'Фильм основан на сюжетной линии «Могучий Тор» комиксов Джейсона Аарона, где Мьёльниром владеет Джейн Фостер.'),
    ('black-panther-wakanda-forever', 1, 'Фильм посвящён памяти Чедвика Боузмана: сценарий переписали так, чтобы почтить актёра, а не заменить его.'),
    ('black-panther-wakanda-forever', 2, 'Намор — один из старейших героев Marvel (1939 год) — дебютировал в живом кино именно здесь.'),
    ('ant-man-and-the-wasp-quantumania', 1, 'Первое полноценное появление Канга Завоевателя — нового центрального злодея Мультисаги.'),
    ('ant-man-and-the-wasp-quantumania', 2, 'Джонатан Мейджерс играл сразу несколько вариантов Канга из разных вселенных.'),
    ('guardians-of-the-galaxy-vol-3', 1, 'История происхождения Ракеты построена вокруг реальной темы испытаний на животных — режиссёр Джеймс Ганн называл её главной в фильме.'),
    ('guardians-of-the-galaxy-vol-3', 2, 'Фильм завершает трилогию Ганна — оригинальный состав Стражей прощается со зрителем.'),
    ('the-marvels', 1, 'Самый короткий фильм MCU — 105 минут.'),
    ('the-marvels', 2, 'Три героини меняются местами при каждом использовании сил — режиссёр снимал «перекрёстные» сцены как единый хореографический номер.'),
    ('deadpool-and-wolverine', 1, 'Первый фильм MCU с рейтингом R — и самый кассовый R-rated фильм в истории кинотеатров.'),
    ('deadpool-and-wolverine', 2, 'Хью Джекман вернулся к роли Росомахи, которую обещал оставить после «Логана» 2017 года.'),
    ('captain-america-brave-new-world', 1, 'Первый сольный фильм, где Капитаном Америкой является Сэм Уилсон — продолжение сериала «Сокол и Зимний солдат».'),
    ('captain-america-brave-new-world', 2, 'В фильме возвращается Самуэль Стернс — Лидер, впервые показанный в «Невероятном Халке» 2008 года.'),
    ('thunderbolts', 1, 'Звёздочка в названии — намеренная загадка: команда в финале фильма становится «Новыми Мстителями».'),
    ('thunderbolts', 2, 'Льюис Пуллман сыграл Боба — Сентри, чья сила в комиксах сравнима с «миллионом взрывающихся солнц».'),
    ('fantastic-four-first-steps', 1, 'Действие происходит в ретро-футуристической альтернативной вселенной 1960-х — вне основной хронологии MCU.'),
    ('fantastic-four-first-steps', 2, 'Галактус и Серебряный Сёрфер дебютировали в киновселенной Marvel Studios.')
) as f(movie_slug, sort_order, body)
join movies m on m.slug = f.movie_slug;

-- ============================================================================
-- 4. НОВЫЕ ЛЮДИ
-- ============================================================================
insert into people (slug, full_name, birth_date, death_date, birth_place, biography) values
    ('florence-pugh',     'Флоренс Пью',        '1996-01-03', null, 'Оксфорд, Великобритания', 'Исполнительница роли Елены Беловы — Белой вдовы.'),
    ('simu-liu',          'Симу Лю',            '1989-04-19', null, 'Харбин, Китай',           'Исполнитель роли Шан-Чи, мастера боевых искусств.'),
    ('benedict-wong',     'Бенедикт Вонг',      null,         null, null,                      'Исполнитель роли Вонга — Верховного волшебника.'),
    ('pedro-pascal',      'Педро Паскаль',      '1975-04-02', null, 'Сантьяго, Чили',          'Исполнитель роли Рида Ричардса — Мистера Фантастика.'),
    ('vanessa-kirby',     'Ванесса Кирби',      '1988-04-18', null, 'Лондон, Великобритания',  'Исполнительница роли Сьюзан Шторм — Невидимой женщины.'),
    ('joseph-quinn',      'Джозеф Куинн',       null,         null, null,                      'Исполнитель роли Джонни Шторма — Человека-факела.'),
    ('ebon-moss-bachrach','Эбон Мосс-Бакрак',   null,         null, null,                      'Исполнитель роли Бена Гримма — Существа.'),
    ('kate-shortland',    'Кейт Шортланд',      null,         null, null,                      'Режиссёр «Чёрной вдовы».'),
    ('destin-daniel-cretton','Дестин Даниел Креттон', null,  null, null,                      'Режиссёр «Шан-Чи».'),
    ('chloe-zhao',        'Хлоя Чжао',          '1982-03-31', null, 'Пекин, Китай',            'Режиссёр «Вечных», обладательница «Оскара» за «Землю кочевников».'),
    ('sam-raimi',         'Сэм Рэйми',          '1959-10-23', null, 'Ройал-Оук, США',          'Режиссёр «В мультивселенной безумия» и трилогии о Человеке-пауке 2000-х.'),
    ('nia-dacosta',       'Ния ДаКоста',        null,         null, null,                      'Режиссёр «Марвелов».'),
    ('shawn-levy',        'Шон Леви',           null,         null, null,                      'Режиссёр «Дэдпула и Росомахи».'),
    ('julius-onah',       'Джулиус Она',        null,         null, null,                      'Режиссёр «Капитана Америка: Новый мир».'),
    ('jake-schreier',     'Джейк Шрайер',       null,         null, null,                      'Режиссёр «Громовержцев».'),
    ('matt-shakman',      'Мэтт Шэкман',        null,         null, null,                      'Режиссёр «Фантастической четверки: Первые шаги».'),
    ('lorne-balfe',       'Лорн Балф',          null,         null, null,                      'Композитор «Чёрной вдовы».'),
    ('joel-p-west',       'Джоэл П. Уэст',      null,         null, null,                      'Композитор «Шан-Чи», постоянный соавтор Креттона.'),
    ('danny-elfman',      'Дэнни Эльфман',      '1953-05-29', null, 'Лос-Анджелес, США',       'Композитор Тима Бёртона и «В мультивселенной безумия».'),
    ('john-murphy',       'Джон Мёрфи',         null,         null, null,                      'Композитор «Стражей Галактики. Часть 3».'),
    ('laura-karpman',     'Лора Карпман',       null,         null, null,                      'Композитор «Марвелов» и «Нового мира».'),
    ('son-lux',           'Son Lux',            null,         null, null,                      'Американское трио-композитор «Громовержцев».');

-- ============================================================================
-- 5. НОВЫЕ ПЕРСОНАЖИ + АЛИАСЫ
-- ============================================================================
insert into characters (slug, name, real_name, biography, species, first_appearance) values
    ('shang-chi',      'Шан-Чи',           'Сюй Шан-Чи',        'Мастер боевых искусств, воспитанный отцом-владыкой «Десяти колец». Умеет управлять энергией колец.', 'Человек', 'Special Marvel Edition #15 (1973)'),
    ('yelena-belova',  'Елена Белова',     'Елена Белова',      'Приёмная сестра Наташи Романофф, выпускница Красной комнаты и её «преемница» как Чёрная вдова.', 'Человек', 'Inhumans #14 (1999)'),
    ('wong',           'Вонг',             'Вонг',              'Магистр мистических искусств, хранитель библиотеки Камар-Таджа, а затем Верховный волшебник Земли.', 'Человек', 'Strange Tales #110 (1963)'),
    ('reed-richards',  'Рид Ричардс',      'Рид Ричардс',       'Мистер Фантастик — гений-учёный, способный растягивать тело. Глава Фантастической четверки.', 'Человек (улучшенный)', 'Fantastic Four #1 (1961)'),
    ('sue-storm',      'Сьюзан Шторм',     'Сьюзан Сторм Ричардс', 'Невидимая женщина — сильнейшее поле невидимости и телекинеза в семье.', 'Человек (улучшенный)', 'Fantastic Four #1 (1961)'),
    ('johnny-storm',   'Джонни Шторм',     'Джонатан Лоуэлл Спенсер Шторм', 'Человек-факел — младший брат Сью, зажигает пламя и летает.', 'Человек (улучшенный)', 'Fantastic Four #1 (1961)'),
    ('ben-grimm',      'Бен Гримм',        'Бенджамин Джейкоб Гримм', 'Существо — пилот-испытатель, превращённый в каменного силача с золотым сердцем.', 'Человек (улучшенный)', 'Fantastic Four #1 (1961)');

insert into character_aliases (character_id, alias)
select c.id, a.alias
from (values
    ('yelena-belova',  'Белая вдова'),
    ('wong',           'Верховный волшебник'),
    ('reed-richards',  'Мистер Фантастик'),
    ('sue-storm',      'Невидимая женщина'),
    ('johnny-storm',   'Человек-факел'),
    ('ben-grimm',      'Существо')
) as a(char_slug, alias)
join characters c on c.slug = a.char_slug;

-- ============================================================================
-- 6. НОВЫЕ СВЯЗИ ПЕРСОНАЖЕЙ
-- ============================================================================
insert into character_relations (character_id, related_character_id, relation)
select ca.id, cb.id, r.relation
from (values
    ('yelena-belova', 'natasha-romanoff', 'family'),
    ('wong',          'stephen-strange',  'ally'),
    ('reed-richards', 'sue-storm',        'romantic'),
    ('johnny-storm',  'sue-storm',        'family'),
    ('ben-grimm',     'reed-richards',    'ally')
) as r(char_a, char_b, relation)
join characters ca on ca.slug = r.char_a
join characters cb on cb.slug = r.char_b;

-- ============================================================================
-- 7. КАСТ НОВЫХ ФИЛЬМОВ
-- ============================================================================
insert into movie_cast (movie_id, person_id, character_id, billing_order)
select m.id, p.id, c.id, mc.billing
from (values
    ('black-widow',                    'scarlett-johansson', 'natasha-romanoff', 1),
    ('black-widow',                    'florence-pugh',      'yelena-belova',    2),
    ('shang-chi',                      'simu-liu',           'shang-chi',        1),
    ('spider-man-no-way-home',         'tom-holland',        'peter-parker',     1),
    ('doctor-strange-multiverse-of-madness', 'benedict-cumberbatch', 'stephen-strange', 1),
    ('doctor-strange-multiverse-of-madness', 'benedict-wong', 'wong',            2),
    ('thor-love-and-thunder',          'chris-hemsworth',    'thor-odinson',     1),
    ('black-panther-wakanda-forever',  'letitia-wright',     'shuri',            1),
    ('ant-man-and-the-wasp-quantumania', 'paul-rudd',        'scott-lang',       1),
    ('ant-man-and-the-wasp-quantumania', 'evangeline-lilly', 'hope-van-dyne',    2),
    ('guardians-of-the-galaxy-vol-3',  'chris-pratt',        'peter-quill',      1),
    ('guardians-of-the-galaxy-vol-3',  'zoe-saldana',        'gamora',           2),
    ('guardians-of-the-galaxy-vol-3',  'dave-bautista',      'drax',             3),
    ('the-marvels',                    'brie-larson',        'carol-danvers',    1),
    ('captain-america-brave-new-world','anthony-mackie',     'sam-wilson',       1),
    ('thunderbolts',                   'florence-pugh',      'yelena-belova',    1),
    ('thunderbolts',                   'sebastian-stan',     'bucky-barnes',     2),
    ('fantastic-four-first-steps',     'pedro-pascal',       'reed-richards',    1),
    ('fantastic-four-first-steps',     'vanessa-kirby',      'sue-storm',        2),
    ('fantastic-four-first-steps',     'joseph-quinn',       'johnny-storm',     3),
    ('fantastic-four-first-steps',     'ebon-moss-bachrach', 'ben-grimm',        4)
) as mc(movie_slug, person_slug, char_slug, billing)
join movies m     on m.slug = mc.movie_slug
join people p     on p.slug = mc.person_slug
join characters c on c.slug = mc.char_slug;

-- ============================================================================
-- 8. СЪЁМОЧНАЯ ГРУППА НОВЫХ ФИЛЬМОВ
-- ============================================================================
insert into movie_crew (movie_id, person_id, crew_role_id, credit_order)
select m.id, p.id, r.id, cr.credit
from (values
    ('black-widow',                    'kate-shortland',          'director', 1),
    ('black-widow',                    'lorne-balfe',             'composer', 2),
    ('shang-chi',                      'destin-daniel-cretton',   'director', 1),
    ('shang-chi',                      'joel-p-west',             'composer', 2),
    ('eternals',                       'chloe-zhao',              'director', 1),
    ('eternals',                       'ramin-djawadi',           'composer', 2),
    ('spider-man-no-way-home',         'jon-watts',               'director', 1),
    ('spider-man-no-way-home',         'michael-giacchino',       'composer', 2),
    ('doctor-strange-multiverse-of-madness', 'sam-raimi',         'director', 1),
    ('doctor-strange-multiverse-of-madness', 'danny-elfman',      'composer', 2),
    ('thor-love-and-thunder',          'taika-waititi',           'director', 1),
    ('thor-love-and-thunder',          'michael-giacchino',       'composer', 2),
    ('black-panther-wakanda-forever',  'ryan-coogler',            'director', 1),
    ('black-panther-wakanda-forever',  'ludwig-goransson',        'composer', 2),
    ('ant-man-and-the-wasp-quantumania', 'peyton-reed',           'director', 1),
    ('ant-man-and-the-wasp-quantumania', 'christophe-beck',       'composer', 2),
    ('guardians-of-the-galaxy-vol-3',  'james-gunn',              'director', 1),
    ('guardians-of-the-galaxy-vol-3',  'john-murphy',             'composer', 2),
    ('the-marvels',                    'nia-dacosta',             'director', 1),
    ('the-marvels',                    'laura-karpman',           'composer', 2),
    ('deadpool-and-wolverine',         'shawn-levy',              'director', 1),
    ('captain-america-brave-new-world','julius-onah',             'director', 1),
    ('captain-america-brave-new-world','laura-karpman',           'composer', 2),
    ('thunderbolts',                   'jake-schreier',           'director', 1),
    ('thunderbolts',                   'son-lux',                 'composer', 2),
    ('fantastic-four-first-steps',     'matt-shakman',            'director', 1),
    ('fantastic-four-first-steps',     'michael-giacchino',       'composer', 2)
) as cr(movie_slug, person_slug, role_code, credit)
join movies m     on m.slug = cr.movie_slug
join people p     on p.slug = cr.person_slug
join crew_roles r on r.code = cr.role_code;

-- ============================================================================
-- 9. САУНДТРЕКИ И ТРЕКЛИСТЫ
-- ============================================================================
insert into soundtracks (movie_id, title, composer_id, release_date, created_at)
select m.id, st.title, p.id, m.release_date, now()
from (values
    ('black-widow',                          'Black Widow (OST)',                              'lorne-balfe'),
    ('shang-chi',                            'Shang-Chi and the Legend of the Ten Rings (OST)','joel-p-west'),
    ('eternals',                             'Eternals (OST)',                                 'ramin-djawadi'),
    ('spider-man-no-way-home',               'Spider-Man: No Way Home (OST)',                  'michael-giacchino'),
    ('doctor-strange-multiverse-of-madness', 'Doctor Strange in the Multiverse of Madness (OST)', 'danny-elfman'),
    ('thor-love-and-thunder',                'Thor: Love and Thunder (OST)',                   'michael-giacchino'),
    ('black-panther-wakanda-forever',        'Black Panther: Wakanda Forever (OST)',           'ludwig-goransson'),
    ('ant-man-and-the-wasp-quantumania',     'Ant-Man and the Wasp: Quantumania (OST)',        'christophe-beck'),
    ('guardians-of-the-galaxy-vol-3',        'Guardians of the Galaxy Vol. 3 (OST)',           'john-murphy'),
    ('the-marvels',                          'The Marvels (OST)',                              'laura-karpman'),
    ('deadpool-and-wolverine',               'Deadpool & Wolverine (OST)',                     'shawn-levy'),
    ('captain-america-brave-new-world',      'Captain America: Brave New World (OST)',         'laura-karpman'),
    ('thunderbolts',                         'Thunderbolts* (OST)',                            'son-lux'),
    ('fantastic-four-first-steps',           'The Fantastic Four: First Steps (OST)',          'michael-giacchino')
) as st(movie_slug, title, composer_slug)
join movies m on m.slug = st.movie_slug
join people p on p.slug = st.composer_slug;

insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name)
select s.id, t.title, t.num, t.duration, p.full_name
from (values
    ('black-widow', 1, 'Main Theme', 214),
    ('black-widow', 2, 'End Credits', 191),
    ('shang-chi', 1, 'Main Theme', 232),
    ('shang-chi', 2, 'End Credits', 189),
    ('eternals', 1, 'Main Theme', 246),
    ('eternals', 2, 'End Credits', 194),
    ('spider-man-no-way-home', 1, 'Main Theme', 217),
    ('spider-man-no-way-home', 2, 'End Credits', 193),
    ('doctor-strange-multiverse-of-madness', 1, 'Main Theme', 228),
    ('doctor-strange-multiverse-of-madness', 2, 'End Credits', 185),
    ('thor-love-and-thunder', 1, 'Main Theme', 221),
    ('thor-love-and-thunder', 2, 'End Credits', 178),
    ('black-panther-wakanda-forever', 1, 'Wakanda Forever', 257),
    ('black-panther-wakanda-forever', 2, 'Main Theme', 224),
    ('black-panther-wakanda-forever', 3, 'End Credits', 186),
    ('ant-man-and-the-wasp-quantumania', 1, 'Main Theme', 229),
    ('ant-man-and-the-wasp-quantumania', 2, 'End Credits', 183),
    ('guardians-of-the-galaxy-vol-3', 1, 'Main Theme', 254),
    ('guardians-of-the-galaxy-vol-3', 2, 'End Credits', 207),
    ('the-marvels', 1, 'Main Theme', 190),
    ('the-marvels', 2, 'End Credits', 171),
    ('deadpool-and-wolverine', 1, 'Main Theme', 208),
    ('deadpool-and-wolverine', 2, 'End Credits', 176),
    ('captain-america-brave-new-world', 1, 'Main Theme', 236),
    ('captain-america-brave-new-world', 2, 'End Credits', 180),
    ('thunderbolts', 1, 'Main Theme', 241),
    ('thunderbolts', 2, 'End Credits', 179),
    ('fantastic-four-first-steps', 1, 'Main Theme', 245),
    ('fantastic-four-first-steps', 2, 'End Credits', 197)
) as t(movie_slug, num, title, duration)
join movies m on m.slug = t.movie_slug
join soundtracks s on s.movie_id = m.id
join people p on p.id = s.composer_id;

-- ============================================================================
-- 10. СВЯЗИ ФИЛЬМОВ
-- ============================================================================
insert into movie_relations (movie_id, related_movie_id, relation)
select ma.id, mb.id, mr.relation
from (values
    ('black-widow',                          'captain-america-civil-war', 'spin_off'),
    ('spider-man-no-way-home',               'spider-man-far-from-home',  'sequel'),
    ('doctor-strange-multiverse-of-madness', 'doctor-strange',            'sequel'),
    ('thor-love-and-thunder',                'thor-ragnarok',             'sequel'),
    ('black-panther-wakanda-forever',        'black-panther',             'sequel'),
    ('ant-man-and-the-wasp-quantumania',     'ant-man-and-the-wasp',      'sequel'),
    ('guardians-of-the-galaxy-vol-3',        'guardians-of-the-galaxy-vol-2', 'sequel'),
    ('the-marvels',                          'captain-marvel',            'sequel'),
    ('captain-america-brave-new-world',      'avengers-endgame',          'sequel')
) as mr(movie_slug, related_slug, relation)
join movies ma on ma.slug = mr.movie_slug
join movies mb on mb.slug = mr.related_slug;
