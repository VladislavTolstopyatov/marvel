-- ============================================================================
-- V17: расширяет карту связей между персонажами (существующие 74 связи V3/V10
-- дополняются ~80 новыми по канону MCU: семья, романтика, союзники, наставники,
-- враги). Составлено по EN-статьям Wikipedia персонажей (MCU).
--
-- Кратко, кто есть кто в списке ниже:
--   семья: Локи — приёмный брат Тора и сын Одина; Гамора/Небула — приёмные
--     сёстры Таноса; Кэсси — дочь Скотта; Йонду — приёмный отец Квилла;
--     Мантис — единокровная сестра Квилла (дочь Эго); Рамонда — мачеха Т’Чаллы;
--     Шури — сестра Т’Чаллы; Ванда и Пьетро — близнецы; Рид и Сью — супруги;
--     Шэрон — внучатая племянница Пегги; Красный Страж — приёмный отец
--     Наташи и Елены; Елена и Наташа — приёмные сёстры.
--   романтика: Тони и Пеппер; Стив и Пегги; Стив и Шэрон; Скотт и Хоуп;
--     Ванда и Вижен; Квилл и Гамора; Т’Чалла и Накия.
--   наставники: Тони — Питеру; Древняя — Вонгу; Один — Тору; Пим — Скотту;
--     Йонду — Квиллу; Красный Страж — Елене и Наташе; Стив — Сэму;
--     Кэрол — Камале; Ник Фьюри — Питеру (Far From Home).
--   враги: против Таноса — Тони, Тор, Ванда, Небула; Красный Череп и Пирс —
--     против Стива/Фьюри; Малекит — против Тора; Кецилиус — против Стрэнджа и
--     Древней; Кросс — против Пима и Скотта; Ронан — против Квилла и Дракса;
--     Намор — против Т’Чаллы и Окойе; Дар-Бенн — против Моники; Кассандра
--     Нова — против Логана; Ванда — против Америки Чавес; Сентри (Пустота) —
--     против Елены; Галактус — против Сью.
-- Защита от дублей: не вставляем, если связь уже есть в любую сторону.
-- ============================================================================

insert into character_relations (character_id, related_character_id, relation)
select ca.id, cb.id, v.relation
from (values
    ('loki', 'thor-odinson', 'family'),
    ('loki', 'odin', 'family'),
    ('thor-odinson', 'odin', 'family'),
    ('gamora', 'nebula', 'family'),
    ('thanos', 'nebula', 'family'),
    ('scott-lang', 'cassie-lang', 'family'),
    ('yondu', 'peter-quill', 'family'),
    ('mantis', 'peter-quill', 'family'),
    ('ramonda', 'tchalla', 'family'),
    ('shuri', 'tchalla', 'family'),
    ('ramonda', 'shuri', 'family'),
    ('wanda-maximoff', 'pietro-maximoff', 'family'),
    ('reed-richards', 'sue-storm', 'family'),
    ('sharon-carter', 'peggy-carter', 'family'),
    ('red-guardian', 'yelena-belova', 'family'),
    ('red-guardian', 'natasha-romanoff', 'family'),
    ('yelena-belova', 'natasha-romanoff', 'family'),
    ('tony-stark', 'pepper-potts', 'romantic'),
    ('steve-rogers', 'peggy-carter', 'romantic'),
    ('steve-rogers', 'sharon-carter', 'romantic'),
    ('scott-lang', 'hope-van-dyne', 'romantic'),
    ('wanda-maximoff', 'vision', 'romantic'),
    ('peter-quill', 'gamora', 'romantic'),
    ('tchalla', 'nakia', 'romantic'),
    ('tony-stark', 'peter-parker', 'mentor'),
    ('ancient-one', 'wong', 'mentor'),
    ('odin', 'thor-odinson', 'mentor'),
    ('hank-pym', 'scott-lang', 'mentor'),
    ('yondu', 'peter-quill', 'mentor'),
    ('red-guardian', 'yelena-belova', 'mentor'),
    ('red-guardian', 'natasha-romanoff', 'mentor'),
    ('steve-rogers', 'sam-wilson', 'mentor'),
    ('carol-danvers', 'kamala-khan', 'mentor'),
    ('nick-fury', 'peter-parker', 'mentor'),
    ('tony-stark', 'steve-rogers', 'ally'),
    ('tony-stark', 'james-rhodes', 'ally'),
    ('tony-stark', 'peter-parker', 'ally'),
    ('tony-stark', 'nick-fury', 'ally'),
    ('tony-stark', 'bruce-banner', 'ally'),
    ('steve-rogers', 'sam-wilson', 'ally'),
    ('steve-rogers', 'natasha-romanoff', 'ally'),
    ('steve-rogers', 'nick-fury', 'ally'),
    ('natasha-romanoff', 'clint-barton', 'ally'),
    ('natasha-romanoff', 'nick-fury', 'ally'),
    ('thor-odinson', 'loki', 'ally'),
    ('thor-odinson', 'valkyrie', 'ally'),
    ('thor-odinson', 'korg', 'ally'),
    ('thor-odinson', 'heimdall', 'ally'),
    ('nick-fury', 'maria-hill', 'ally'),
    ('stephen-strange', 'wong', 'ally'),
    ('stephen-strange', 'thor-odinson', 'ally'),
    ('stephen-strange', 'tony-stark', 'ally'),
    ('stephen-strange', 'wanda-maximoff', 'ally'),
    ('sam-wilson', 'bucky-barnes', 'ally'),
    ('scott-lang', 'luis', 'ally'),
    ('scott-lang', 'hank-pym', 'ally'),
    ('scott-lang', 'hope-van-dyne', 'ally'),
    ('peter-quill', 'gamora', 'ally'),
    ('peter-quill', 'rocket', 'ally'),
    ('peter-quill', 'groot', 'ally'),
    ('peter-quill', 'drax', 'ally'),
    ('peter-quill', 'mantis', 'ally'),
    ('rocket', 'groot', 'ally'),
    ('tchalla', 'okoye', 'ally'),
    ('tchalla', 'nakia', 'ally'),
    ('tchalla', 'mbaku', 'ally'),
    ('okoye', 'ramonda', 'ally'),
    ('shuri', 'okoye', 'ally'),
    ('carol-danvers', 'monica-rambo', 'ally'),
    ('kamala-khan', 'carol-danvers', 'ally'),
    ('kamala-khan', 'monica-rambo', 'ally'),
    ('shang-chi', 'wong', 'ally'),
    ('reed-richards', 'johnny-storm', 'ally'),
    ('america-chavez', 'stephen-strange', 'ally'),
    ('sharon-carter', 'steve-rogers', 'ally'),
    ('maria-hill', 'tony-stark', 'ally'),
    ('tony-stark', 'obadiah-stane', 'enemy'),
    ('tony-stark', 'ultron', 'enemy'),
    ('tony-stark', 'thanos', 'enemy'),
    ('steve-rogers', 'red-skull', 'enemy'),
    ('steve-rogers', 'alexander-pierce', 'enemy'),
    ('nick-fury', 'alexander-pierce', 'enemy'),
    ('thor-odinson', 'malekith', 'enemy'),
    ('thor-odinson', 'thanos', 'enemy'),
    ('wanda-maximoff', 'thanos', 'enemy'),
    ('stephen-strange', 'kaecilius', 'enemy'),
    ('kaecilius', 'ancient-one', 'enemy'),
    ('hank-pym', 'darren-cross', 'enemy'),
    ('darren-cross', 'scott-lang', 'enemy'),
    ('peter-quill', 'ronan', 'enemy'),
    ('drax', 'ronan', 'enemy'),
    ('nebula', 'thanos', 'enemy'),
    ('tchalla', 'namor', 'enemy'),
    ('namor', 'okoye', 'enemy'),
    ('dar-benn', 'monica-rambo', 'enemy'),
    ('wolverine', 'cassandra-nova', 'enemy'),
    ('wanda-maximoff', 'america-chavez', 'enemy'),
    ('sentry', 'yelena-belova', 'enemy'),
    ('galactus', 'sue-storm', 'enemy'),
    ('shalla-bal', 'galactus', 'ally')
) as v(a, b, relation)
join characters ca on ca.slug = v.a
join characters cb on cb.slug = v.b
where not exists (
    select 1 from character_relations r
    where r.relation = v.relation
      and ((r.character_id = ca.id and r.related_character_id = cb.id)
        or (r.character_id = cb.id and r.related_character_id = ca.id))
);
