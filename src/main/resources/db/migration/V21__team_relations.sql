-- ============================================================================
-- V21: связи по совместным появлениям в фильмах (movie_cast) + канон MCU:
--   - тиммейты Мстителей/Стражей/Людей Икс — ally;
--   - Брюс + Наташа и Питер + MJ — romantic (Эра Альтрона, трилогия MCU);
--   - злодеи против героев своих фильмов — enemy (Альтрон, Ронан, Хела,
--     Мистерио, Стервятник, Канг, Галактус, Malekith, Танос и др.);
--   - семья: Хела — дочь Одина.
-- Составлено по сюжетам фильмов и EN-статьям Wikipedia персонажей.
-- Защита от дублей: не вставляем, если связь уже есть в любую сторону.
-- ============================================================================

insert into character_relations (character_id, related_character_id, relation)
select ca.id, cb.id, v.relation
from (values
    -- ---------- Мстители: тиммейты ----------
    ('steve-rogers', 'bruce-banner', 'ally'),
    ('steve-rogers', 'thor-odinson', 'ally'),
    ('steve-rogers', 'clint-barton', 'ally'),
    ('steve-rogers', 'vision', 'ally'),
    ('steve-rogers', 'wanda-maximoff', 'ally'),
    ('steve-rogers', 'peter-parker', 'ally'),
    ('steve-rogers', 'tchalla', 'ally'),
    ('steve-rogers', 'groot', 'ally'),
    ('steve-rogers', 'rocket', 'ally'),
    ('tony-stark', 'clint-barton', 'ally'),
    ('tony-stark', 'thor-odinson', 'ally'),
    ('tony-stark', 'vision', 'ally'),
    ('tony-stark', 'wanda-maximoff', 'ally'),
    ('bruce-banner', 'clint-barton', 'ally'),
    ('bruce-banner', 'vision', 'ally'),
    ('bruce-banner', 'wanda-maximoff', 'ally'),
    ('bruce-banner', 'nick-fury', 'ally'),
    ('clint-barton', 'nick-fury', 'ally'),
    ('vision', 'natasha-romanoff', 'ally'),
    ('wanda-maximoff', 'natasha-romanoff', 'ally'),
    ('wanda-maximoff', 'peter-parker', 'ally'),
    ('vision', 'peter-parker', 'ally'),
    ('tchalla', 'vision', 'ally'),
    ('tchalla', 'natasha-romanoff', 'ally'),
    ('natasha-romanoff', 'sharon-carter', 'ally'),
    ('natasha-romanoff', 'pepper-potts', 'ally'),
    ('natasha-romanoff', 'thor-odinson', 'ally'),
    ('natasha-romanoff', 'tchalla', 'ally'),
    ('natasha-romanoff', 'groot', 'ally'),
    ('natasha-romanoff', 'rocket', 'ally'),
    ('pepper-potts', 'james-rhodes', 'ally'),
    ('pepper-potts', 'nick-fury', 'ally'),
    ('james-rhodes', 'sam-wilson', 'ally'),
    ('sam-wilson', 'sharon-carter', 'ally'),
    ('thor-odinson', 'rocket', 'ally'),
    ('thor-odinson', 'groot', 'ally'),

    -- ---------- Стражи Галактики ----------
    ('gamora', 'drax', 'ally'),
    ('gamora', 'groot', 'ally'),
    ('gamora', 'rocket', 'ally'),
    ('gamora', 'yondu', 'ally'),
    ('groot', 'yondu', 'ally'),
    ('rocket', 'yondu', 'ally'),

    -- ---------- Человек-паук: окружение ----------
    ('peter-parker', 'mj', 'romantic'),
    ('ned-leeds', 'mj', 'ally'),
    ('may-parker', 'mj', 'ally'),
    ('may-parker', 'ned-leeds', 'ally'),
    ('stephen-strange', 'peter-parker', 'mentor'),

    -- ---------- Асгард ----------
    ('loki', 'heimdall', 'ally'),
    ('loki', 'jane-foster', 'ally'),
    ('jane-foster', 'heimdall', 'ally'),
    ('hela', 'odin', 'family'),
    ('korg', 'valkyrie', 'ally'),

    -- ---------- Ваканда ----------
    ('nakia', 'okoye', 'ally'),
    ('shuri', 'nakia', 'ally'),

    -- ---------- Человек-муравей ----------
    ('hank-pym', 'luis', 'ally'),
    ('hope-van-dyne', 'luis', 'ally'),

    -- ---------- романтика Эры Альтрона ----------
    ('bruce-banner', 'natasha-romanoff', 'romantic'),

    -- ---------- злодеи против героев ----------
    ('ultron', 'wanda-maximoff', 'enemy'),
    ('ultron', 'vision', 'enemy'),
    ('ultron', 'thor-odinson', 'enemy'),
    ('ultron', 'natasha-romanoff', 'enemy'),
    ('ultron', 'clint-barton', 'enemy'),
    ('ronan', 'gamora', 'enemy'),
    ('ronan', 'rocket', 'enemy'),
    ('ronan', 'groot', 'enemy'),
    ('malekith', 'jane-foster', 'enemy'),
    ('hela', 'loki', 'enemy'),
    ('hela', 'valkyrie', 'enemy'),
    ('adrian-toomes', 'tony-stark', 'enemy'),
    ('mysterio', 'nick-fury', 'enemy'),
    ('wong', 'kaecilius', 'enemy'),
    ('kang', 'janet-van-dyne', 'enemy'),
    ('kang', 'hank-pym', 'enemy'),
    ('kang', 'hope-van-dyne', 'enemy'),
    ('namor', 'shuri', 'enemy'),
    ('galactus', 'johnny-storm', 'enemy'),
    ('galactus', 'ben-grimm', 'enemy'),
    ('ajak', 'ikaris', 'enemy'),
    ('thanos', 'vision', 'enemy'),
    ('thanos', 'tchalla', 'enemy'),
    ('thanos', 'groot', 'enemy'),
    ('thanos', 'rocket', 'enemy')
) as v(a, b, relation)
join characters ca on ca.slug = v.a
join characters cb on cb.slug = v.b
where not exists (
    select 1 from character_relations r
    where r.relation = v.relation
      and ((r.character_id = ca.id and r.related_character_id = cb.id)
        or (r.character_id = cb.id and r.related_character_id = ca.id))
);
