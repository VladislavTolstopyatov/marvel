-- ============================================================================
-- V22: главный злодей для каждого фильма (задача пользователя: в каждом
-- фильме есть герой И злодей). Новые персонажи, новые актёры, строки каста,
-- связи «враг» с главными героями. Фото добавит V23.
-- ============================================================================

-- ---------- 1. новые актёры ----------
insert into people (slug, full_name)
values
    ('ray-winstone', 'Рэй Уинстон'),
    ('olga-kurylenko', 'Ольга Куриленко'),
    ('tim-blake-nelson', 'Тим Блейк Нельсон'),
    ('daniel-bruhl', 'Даниэль Брюль'),
    ('jude-law', 'Джуд Лоу'),
    ('kurt-russell', 'Курт Рассел'),
    ('chukwudi-iwuji', 'Чуквуди Ивуджи'),
    ('willem-dafoe', 'Уиллем Дефо'),
    ('alfred-molina', 'Альфред Молина'),
    ('christian-bale', 'Кристиан Бейл'),
    ('bill-skarsgard', 'Билл Скарсгард'),
    ('david-kaye', 'Дэвид Кейн')
on conflict (slug) do nothing;

-- ---------- 2. новые персонажи-злодеи ----------
insert into characters (slug, name, real_name, biography, species, first_appearance)
values
    ('taskmaster', 'Таскмастер', 'Антония Дрейкова',
     'Дочь генерала Дрейкова, подвергнута экспериментам с «зеркальной камерой»: идеально копирует боевые приёмы любого противника. Оружие «Красной комнаты» против Наташи и Елены.',
     'Человек (улучшенный)', 'Чёрная вдова'),
    ('dreykov', 'Дрейков', 'Генерал Дрейков',
     'Глава «Красной комнаты», создатель программы «Чёрные вдовы» и Таскмастера. Манипулировал Наташей с самого начала её пути.',
     'Человек', 'Чёрная вдова'),
    ('leader', 'Лидер', 'Сэмюэл Стернс',
     'Гений, чей мозг после облучения гаммой стал сверхчеловеческим. Многолетний теневой манипулятор, доведший Россы до превращения в Красного Халка.',
     'Человек (улучшенный)', 'Капитан Америка: Новый мир'),
    ('zemo', 'Зимо', 'Гельмут Зимо',
     'Барон, чья семья погибла в битве за Софию. Мстит Мстителям: разобщил команду изнутри, подставив Баки и раскрыв секрет «Зимнего солдата».',
     'Человек', 'Первый мститель: Противостояние'),
    ('yon-rogg', 'Йон-Рогг', null,
     'Кри-командир Звёздных Сил, наставник и руководитель Кэрол в команде Верс. Использовал её силу ради войны со скруллами и скрыл правду о её прошлом.',
     'Кри', 'Капитан Марвел'),
    ('dormammu', 'Дормамму', null,
     'Владыка Тёмного измерения, пожирающий миры. Бесконечная власть против бесконечного терпения: Стрэндж выиграл, заперев их обоих в вечном мгновении.',
     'Космическое существо', 'Доктор Стрэндж'),
    ('kro', 'Кро', null,
     'Вожак девиантов — мутировавших хищников, созданных целестиалами. Убил Аяк и веками охотился на Вечных; получил способность поглощать их силы.',
     'Девиант', 'Вечные'),
    ('arishem', 'Арисхем', null,
     'Целестиал, создатель Вечных и девиантов. Судит планеты: появление Разумителя решает судьбу Земли — и он забирает Серси для приговора.',
     'Целестиал', 'Вечные'),
    ('ego', 'Эго', null,
     'Живая планета с собственным сознанием, отец Питера Квилла. Мечтал распространить себя по всей вселенной — для этого ему нужны были дети-наследники.',
     'Космическое существо', 'Стражи Галактики. Часть 2'),
    ('high-evolutionary', 'Высший Эволюционер', 'Герберт Уиндхем',
     'Одержимый генетик, создающий «совершенные» виды и уничтожающий неидеальные. Создал Ракету — и не простил ему побега.',
     'Человек (улучшенный)', 'Стражи Галактики. Часть 3'),
    ('green-goblin', 'Зелёный Гоблин', 'Норман Озборн',
     'Промышленник, чья экспериментальная сыворотка разделила разум со злодеем-Гоблином. Из вселенной №96283 охотился на Человека-паука в MCU.',
     'Человек (улучшенный)', 'Человек-паук: Нет пути домой'),
    ('doc-ock', 'Док Окс', 'Отто Октавиус',
     'Учёный с четырьмя разумными манипуляторами, чей ИИ подавил волю создателя. Из вселенной Тоби Магуайра оказался в MCU из-за разрыва заклинания.',
     'Человек (улучшенный)', 'Человек-паук: Нет пути домой'),
    ('gorr', 'Горр Богоубийца', null,
     'Смертный с планеты, где боги не отвечают на молитвы. Получил силу Некромечта и поклялся истребить всех божеств.',
     'Космическое существо', 'Тор: Любовь и гром')
on conflict (slug) do nothing;

-- ---------- 3. строки каста: злодей в своём фильме ----------
insert into movie_cast (movie_id, person_id, character_id, billing_order)
select m.id, p.id, c.id, v.billing
from (values
    ('black-widow', 'olga-kurylenko', 'taskmaster', 4),
    ('black-widow', 'ray-winstone', 'dreykov', 5),
    ('captain-america-brave-new-world', 'tim-blake-nelson', 'leader', 7),
    ('captain-america-civil-war', 'daniel-bruhl', 'zemo', 10),
    ('captain-marvel', 'jude-law', 'yon-rogg', 5),
    ('doctor-strange', 'benedict-cumberbatch', 'dormammu', 10),
    ('eternals', 'bill-skarsgard', 'kro', 10),
    ('eternals', 'david-kaye', 'arishem', 11),
    ('guardians-of-the-galaxy-vol-2', 'kurt-russell', 'ego', 6),
    ('guardians-of-the-galaxy-vol-3', 'chukwudi-iwuji', 'high-evolutionary', 7),
    ('spider-man-no-way-home', 'willem-dafoe', 'green-goblin', 4),
    ('spider-man-no-way-home', 'alfred-molina', 'doc-ock', 5),
    ('thor-love-and-thunder', 'christian-bale', 'gorr', 6)
) as v(movie, person, char_slug, billing)
join movies m on m.slug = v.movie
join people p on p.slug = v.person
join characters c on c.slug = v.char_slug
where not exists (
    select 1 from movie_cast mc
    where mc.movie_id = m.id
      and mc.person_id = p.id
      and mc.character_id = c.id
);

-- ---------- 4. связи: злодей против главных героев ----------
insert into character_relations (character_id, related_character_id, relation)
select ca.id, cb.id, v.relation
from (values
    ('taskmaster', 'natasha-romanoff', 'enemy'),
    ('taskmaster', 'yelena-belova', 'enemy'),
    ('dreykov', 'natasha-romanoff', 'enemy'),
    ('leader', 'sam-wilson', 'enemy'),
    ('leader', 'bruce-banner', 'enemy'),
    ('zemo', 'steve-rogers', 'enemy'),
    ('zemo', 'tony-stark', 'enemy'),
    ('yon-rogg', 'carol-danvers', 'enemy'),
    ('dormammu', 'stephen-strange', 'enemy'),
    ('kro', 'ajak', 'enemy'),
    ('kro', 'thena', 'enemy'),
    ('kro', 'sersi', 'enemy'),
    ('arishem', 'sersi', 'enemy'),
    ('ego', 'peter-quill', 'enemy'),
    ('ego', 'peter-quill', 'family'),
    ('high-evolutionary', 'rocket', 'enemy'),
    ('high-evolutionary', 'peter-quill', 'enemy'),
    ('green-goblin', 'peter-parker', 'enemy'),
    ('doc-ock', 'peter-parker', 'enemy'),
    ('gorr', 'thor-odinson', 'enemy'),
    ('gorr', 'loki', 'enemy')
) as v(a, b, relation)
join characters ca on ca.slug = v.a
join characters cb on cb.slug = v.b
where not exists (
    select 1 from character_relations r
    where r.relation = v.relation
      and ((r.character_id = ca.id and r.related_character_id = cb.id)
        or (r.character_id = cb.id and r.related_character_id = ca.id))
);
