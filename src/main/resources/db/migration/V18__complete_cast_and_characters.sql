-- ============================================================================
-- V18: завершает карту «актёр — персонаж — фильм»:
--   1) новые люди (Майкл Пенья, Хьюго Уивинг) — их не было в people;
--   2) 23 новых персонажа (Джарвис, Тревор Слэттери, Киллиан, Мордо, Палмер,
--      Нед, Мэй, Стервятник, MJ, Хела, Талос, Мария Рамбо, Мистерио, Кэти,
--      Вэньу, четверо Вечных, Дэйн Уитмен, Канг, Торрес, Росс) — их роли
--      показывали прочерк в касте;
--   3) привязка существующих персонажей к ролям без character_id (Ванко,
--      Хаммер, Роудс, Хеймдалль, Фостер, Картер, Пирс, Ракета, Грут, Пим,
--      Окойе, Накия, Намор, Чавес, Фьюри);
--   4) добавлены отсутствующие появления главных героев (Спейдер-Альтрон в
--      «Эре Альтрона», Вижен/Наташа/Фьюри/Ракета/Грут в «Войне бесконечности»
--      и «Финале», Наташа в «Противостоянии» и «Эре Альтрона», Пеппер в
--      «Финале», Фьюри в 4 фильмах, Шэрон в «Противостоянии» и «Новом мире»,
--      Призрак в «Осе», Галактус и Шалла-Бал в «Первых шагах», Луис в
--      «Человеке-муравье» и «Осе», Красный Череп в «Первом мстителе»);
--   5) связи новых персонажей (защита от дублей в обе стороны).
-- Фото новых персонажей добавит V19 (scripts/fill-new-character-photos.mjs).
-- ============================================================================

-- ---------- 1. новые люди ----------
insert into people (slug, full_name)
values
    ('michael-pena', 'Майкл Пенья'),
    ('hugo-weaving', 'Хьюго Уивинг')
on conflict (slug) do nothing;

-- ---------- 2. новые персонажи ----------
insert into characters (slug, name, real_name, biography, species, first_appearance)
values
    ('jarvis', 'Джарвис', null,
     'Искусственный интеллект-дворецкий Тони Старка. Управлял особняком, лабораторией и костюмами; в «Эре Альтрона» его матрица стала основой Вижена.',
     'ИИ (механоид)', 'Мстители'),
    ('trevor-slattery', 'Тревор Слэттери', null,
     'Актёр, которого террористы приняли за Мандарина — он лишь играл его в «пропагандистских роликах». Позже оказался узником Десяти колец и рассказчиком легенды о Вэньу.',
     'Человек', 'Железный человек 3'),
    ('aldrich-killian', 'Олдрич Киллиан', null,
     'Основатель A.I.M., учёный, когда-то отвергнутый Старком. Создал вирус «Экстремис» и выдал себя за Мандарина, чтобы скрыть сбои своих экспериментов.',
     'Человек (улучшенный)', 'Железный человек 3'),
    ('mordo', 'Мордо', 'Карл Мордо',
     'Мастер мистических искусств, соратник Древней и наставник Стрэнджа. Узнав, что Древняя тайно нарушала законы природы, покинул орден и начал «исправлять» мир.',
     'Человек (колдун)', 'Доктор Стрэндж'),
    ('christine-palmer', 'Кристин Палмер', null,
     'Хирург из больницы Метро-Дженерал, бывшая возлюбленная и коллега Стивена Стрэнджа. Поддержала его после аварии и спустя годы вернулась в его жизнь.',
     'Человек', 'Доктор Стрэндж'),
    ('ned-leeds', 'Нед Лидс', null,
     'Лучший друг Питера Паркера, «парень в кресле». Единственный, кто первым узнал его секрет, — и с энтузиазмом помогал в миссиях.',
     'Человек', 'Человек-паук: Возвращение домой'),
    ('may-parker', 'Мэй Паркер', null,
     'Тётя Питера Паркера, воспитавшая его после гибели родителей. Знает о двойной жизни племянника и принимает её с тревогой и юмором.',
     'Человек', 'Человек-паук: Возвращение домой'),
    ('adrian-toomes', 'Стервятник', 'Эдриан Тумс',
     'Владелец спасательного бизнеса, разорённый сделкой со Старком. Собрал костюм из инопланетных технологий и начал торговать оружием — враг Человека-паука из Куинса.',
     'Человек (улучшенный)', 'Человек-паук: Возвращение домой'),
    ('mj', 'Мишель «MJ» Джонс', 'Мишель Джонс-Уотсон',
     'Одноклассница Питера Паркера с убийственно сухим юмором. Стала его девушкой и узнала его секрет раньше, чем он решился рассказать.',
     'Человек', 'Человек-паук: Возвращение домой'),
    ('hela', 'Хела', null,
     'Первенец Одина, богиня смерти. Древняя воительница Асгарда, которую отец заточил в изгнание; вернулась на похоронах отца, чтобы забрать трон.',
     'Асгардец', 'Тор: Рагнарёк'),
    ('talos', 'Талос', null,
     'Скрулл, командующий беженцами расы. Притворялся Ником Фьюри в «Капитане Марвел»; позже — союзник семьи Дэнверс и скитальцев-скруллов.',
     'Скрулл', 'Капитан Марвел'),
    ('maria-rambeau', 'Мария Рамбо', null,
     'Пилот и лучший друг Кэрол Дэнверс, основательница S.W.O.R.D., мать Моники Рамбо. Умерла от рака; её вариант живёт в другой мультивселенной.',
     'Человек', 'Капитан Марвел'),
    ('mysterio', 'Мистерио', 'Квентин Бек',
     'Бывший инженер иллюзий Stark Industries, выдавший себя за героя из параллельной вселенной. Сфабриковал «Элементалей», чтобы украсть систему СТИКС и подставить Питера.',
     'Человек', 'Человек-паук: Вдали от дома'),
    ('katy', 'Кэти', null,
     'Лучший друг Шан-Чи, парикмахер, который и не собирался становиться героем. Но села за руль и поехала в Тайфэн спасать мир.',
     'Человек', 'Шан-Чи и легенда десяти колец'),
    ('wenwu', 'Вэньу', 'Сю Вэньу',
     'Бессмертный глава организации «Десять колец», тысячу лет завоевывающий миры. Отец Шан-Чи и Силинь; ради семьи пытался вернуть жену из Цзянь-цзы.',
     'Человек', 'Шан-Чи и легенда десяти колец'),
    ('sersi', 'Серси', null,
     'Вечная, влюблённая в человечество больше всех. Умеет преобразовывать материю; тысячи лет жила на Земле и полюбила её по-настоящему.',
     'Вечный', 'Вечные'),
    ('ikaris', 'Икарис', null,
     'Вечный, летающий и стреляющий из глаз — неутомимый защитник команды. Верный плану Арисхема до самого конца — и до трагического выбора.',
     'Вечный', 'Вечные'),
    ('thena', 'Тена', null,
     'Вечная-воительница с геометрическим оружием из космической энергии. Страдает «мнезификцией» — распадом памяти, — но её бойцовский дух не исчезает.',
     'Вечный', 'Вечные'),
    ('phastos', 'Фастос', null,
     'Вечный-изобретатель, способный собрать любую технологию из подручного материала. После Хиросимы разочаровался в человечестве — но вернулся ради семьи.',
     'Вечный', 'Вечные'),
    ('dane-whitman', 'Дэйн Уитмен', null,
     'Британский коллекционер и историк, возлюбленный Серси. В его семье — тёмное наследие и Эбеновый клинок, услышавший зов в финале «Вечных».',
     'Человек', 'Вечные'),
    ('kang', 'Канг Завоеватель', 'Натаниэль Ричардс',
     'Повелитель времени из XXXI века, чьи «остатки» преследуют Квантоманию. Угроза всей мультивселенной — на уровне следующего Таноса.',
     'Человек', 'Человек-муравей и Оса: Квантомания'),
    ('joaquin-torres', 'Хоакин Торрес', null,
     'Капитан ВВС и связной Сэма Уилсона, ставший новым Ястребом. Получил звание и крылья, чтобы продолжить наследие Капитана Америка.',
     'Человек (улучшенный)', 'Капитан Америка: Новый мир'),
    ('thaddeus-ross', 'Таддеус «Гром» Росс', 'Таддеус Э. Росс',
     'Генерал, а затем президент США — многолетний охотник на Халка. В старости принял сыворотку и сам стал Красным Халком.',
     'Человек', 'Невероятный Халк'),
    ('ajak', 'Аяк', null,
     'Вечная-целительница и лидер команды, единственная способна общаться с Арисхемом. Передаёт свой дар Икарису перед гибелью.',
     'Вечный', 'Вечные')
on conflict (slug) do nothing;

-- ---------- 3. привязываем существующие персонажей к ролям без character_id ----------
update movie_cast mc
set character_id = c.id
from (values
    ('iron-man-2', 'mickey-rourke', 'ivan-vanko'),
    ('iron-man-2', 'sam-rockwell', 'justin-hammer'),
    ('iron-man-3', 'don-cheadle', 'james-rhodes'),
    ('thor-the-dark-world', 'idris-elba', 'heimdall'),
    ('thor-the-dark-world', 'natalie-portman', 'jane-foster'),
    ('captain-america-the-winter-soldier', 'emily-vancamp', 'sharon-carter'),
    ('captain-america-the-winter-soldier', 'robert-redford', 'alexander-pierce'),
    ('guardians-of-the-galaxy', 'bradley-cooper', 'rocket'),
    ('guardians-of-the-galaxy', 'vin-diesel', 'groot'),
    ('captain-america-civil-war', 'don-cheadle', 'james-rhodes'),
    ('guardians-of-the-galaxy-vol-2', 'bradley-cooper', 'rocket'),
    ('guardians-of-the-galaxy-vol-2', 'vin-diesel', 'groot'),
    ('ant-man-and-the-wasp', 'michael-douglas', 'hank-pym'),
    ('black-panther-wakanda-forever', 'danai-gurira', 'okoye'),
    ('black-panther-wakanda-forever', 'lupita-nyongo', 'nakia'),
    ('black-panther-wakanda-forever', 'tenoch-huerta', 'namor'),
    ('doctor-strange-multiverse-of-madness', 'xochitl-gomez', 'america-chavez'),
    ('the-marvels', 'samuel-l-jackson', 'nick-fury'),
    ('the-incredible-hulk', 'william-hurt', 'thaddeus-ross')
) as v(movie, person, char_slug)
join movies m on m.slug = v.movie
join people p on p.slug = v.person
join characters c on c.slug = v.char_slug
where mc.movie_id = m.id and mc.person_id = p.id and mc.character_id is null;

-- ---------- 4. привязываем роли новых персонажей ----------
update movie_cast mc
set character_id = c.id
from (values
    ('the-avengers', 'paul-bettany', 'jarvis'),
    ('iron-man-3', 'ben-kingsley', 'trevor-slattery'),
    ('iron-man-3', 'guy-pearce', 'aldrich-killian'),
    ('doctor-strange', 'chiwetel-ejiofor', 'mordo'),
    ('doctor-strange', 'rachel-mcadams', 'christine-palmer'),
    ('spider-man-homecoming', 'jacob-batalon', 'ned-leeds'),
    ('spider-man-homecoming', 'marisa-tomei', 'may-parker'),
    ('spider-man-homecoming', 'michael-keaton', 'adrian-toomes'),
    ('spider-man-homecoming', 'zendaya', 'mj'),
    ('thor-ragnarok', 'cate-blanchett', 'hela'),
    ('captain-marvel', 'ben-mendelsohn', 'talos'),
    ('captain-marvel', 'lashana-lynch', 'maria-rambeau'),
    ('spider-man-far-from-home', 'jacob-batalon', 'ned-leeds'),
    ('spider-man-far-from-home', 'jake-gyllenhaal', 'mysterio'),
    ('spider-man-far-from-home', 'marisa-tomei', 'may-parker'),
    ('spider-man-far-from-home', 'zendaya', 'mj'),
    ('shang-chi', 'awkwafina', 'katy'),
    ('shang-chi', 'ben-kingsley', 'trevor-slattery'),
    ('shang-chi', 'tony-leung', 'wenwu'),
    ('eternals', 'gemma-chan', 'sersi'),
    ('eternals', 'richard-madden', 'ikaris'),
    ('eternals', 'angelina-jolie', 'thena'),
    ('eternals', 'brian-tyree-henry', 'phastos'),
    ('eternals', 'kit-harington', 'dane-whitman'),
    ('doctor-strange-multiverse-of-madness', 'chiwetel-ejiofor', 'mordo'),
    ('ant-man-and-the-wasp-quantumania', 'jonathan-majors', 'kang'),
    ('captain-america-brave-new-world', 'danny-ramirez', 'joaquin-torres'),
    ('captain-america-brave-new-world', 'harrison-ford', 'thaddeus-ross'),
    ('thunderbolts', 'harrison-ford', 'thaddeus-ross'),
    ('spider-man-brand-new-day', 'zendaya', 'mj'),
    ('eternals', 'salma-hayek', 'ajak')
) as v(movie, person, char_slug)
join movies m on m.slug = v.movie
join people p on p.slug = v.person
join characters c on c.slug = v.char_slug
where mc.movie_id = m.id and mc.person_id = p.id and mc.character_id is null;

-- ---------- 5. отсутствующие появления: новые строки каста ----------
insert into movie_cast (movie_id, person_id, character_id, billing_order)
select m.id, p.id, c.id, v.billing
from (values
    ('avengers-age-of-ultron', 'james-spader', 'ultron', 10),
    ('avengers-infinity-war', 'paul-bettany', 'vision', 10),
    ('avengers-age-of-ultron', 'scarlett-johansson', 'natasha-romanoff', 3),
    ('captain-america-civil-war', 'scarlett-johansson', 'natasha-romanoff', 3),
    ('avengers-infinity-war', 'scarlett-johansson', 'natasha-romanoff', 3),
    ('iron-man-2', 'samuel-l-jackson', 'nick-fury', 6),
    ('avengers-age-of-ultron', 'samuel-l-jackson', 'nick-fury', 7),
    ('captain-america-the-winter-soldier', 'samuel-l-jackson', 'nick-fury', 5),
    ('avengers-endgame', 'samuel-l-jackson', 'nick-fury', 6),
    ('avengers-endgame', 'gwyneth-paltrow', 'pepper-potts', 6),
    ('avengers-infinity-war', 'bradley-cooper', 'rocket', 7),
    ('avengers-endgame', 'bradley-cooper', 'rocket', 7),
    ('avengers-infinity-war', 'vin-diesel', 'groot', 7),
    ('avengers-endgame', 'vin-diesel', 'groot', 7),
    ('captain-america-civil-war', 'emily-vancamp', 'sharon-carter', 10),
    ('captain-america-brave-new-world', 'emily-vancamp', 'sharon-carter', 9),
    ('ant-man-and-the-wasp', 'hannah-john-kamen', 'ghost', 8),
    ('fantastic-four-first-steps', 'julia-garner', 'shalla-bal', 9),
    ('fantastic-four-first-steps', 'ralph-ineson', 'galactus', 10),
    ('ant-man', 'michael-pena', 'luis', 6),
    ('ant-man-and-the-wasp', 'michael-pena', 'luis', 8),
    ('captain-america-first-avenger', 'hugo-weaving', 'red-skull', 7)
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

-- ---------- 6. связи новых персонажей ----------
insert into character_relations (character_id, related_character_id, relation)
select ca.id, cb.id, v.relation
from (values
    ('wenwu', 'shang-chi', 'family'),
    ('may-parker', 'peter-parker', 'family'),
    ('maria-rambeau', 'monica-rambo', 'family'),
    ('jarvis', 'vision', 'family'),
    ('jarvis', 'tony-stark', 'ally'),
    ('ned-leeds', 'peter-parker', 'ally'),
    ('katy', 'shang-chi', 'ally'),
    ('talos', 'carol-danvers', 'ally'),
    ('maria-rambeau', 'carol-danvers', 'ally'),
    ('joaquin-torres', 'sam-wilson', 'ally'),
    ('sersi', 'ikaris', 'ally'),
    ('phastos', 'ikaris', 'ally'),
    ('sersi', 'thena', 'ally'),
    ('ajak', 'sersi', 'ally'),
    ('ajak', 'ikaris', 'ally'),
    ('christine-palmer', 'stephen-strange', 'romantic'),
    ('dane-whitman', 'sersi', 'romantic'),
    ('thena', 'ikaris', 'romantic'),
    ('hela', 'thor-odinson', 'enemy'),
    ('adrian-toomes', 'peter-parker', 'enemy'),
    ('mysterio', 'peter-parker', 'enemy'),
    ('aldrich-killian', 'tony-stark', 'enemy'),
    ('kang', 'scott-lang', 'enemy'),
    ('mordo', 'stephen-strange', 'enemy'),
    ('thaddeus-ross', 'bruce-banner', 'enemy'),
    ('thaddeus-ross', 'sam-wilson', 'enemy')
) as v(a, b, relation)
join characters ca on ca.slug = v.a
join characters cb on cb.slug = v.b
where not exists (
    select 1 from character_relations r
    where r.relation = v.relation
      and ((r.character_id = ca.id and r.related_character_id = cb.id)
        or (r.character_id = cb.id and r.related_character_id = ca.id))
);
