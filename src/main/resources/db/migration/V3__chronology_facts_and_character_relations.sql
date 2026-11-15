-- Хронология фильмов отдельно от даты выхода.
alter table movies
    add column chronology_order integer;

create index movies_chronology_order_idx on movies (chronology_order);

-- Интересные факты о съёмках конкретного фильма.
create table movie_facts (
    id         bigint generated always as identity primary key,
    movie_id   bigint not null references movies (id) on delete cascade,
    body       text not null,
    sort_order integer not null default 0,
    check (length(btrim(body)) > 0)
);

create index movie_facts_movie_id_idx on movie_facts (movie_id, sort_order);

-- Рёбра схемы связей персонажей. Направление важно: mentor указывает на того, кого учат.
create table character_relations (
    id                   bigint generated always as identity primary key,
    character_id         bigint not null references characters (id) on delete cascade,
    related_character_id bigint not null references characters (id) on delete cascade,
    relation             text not null
                         check (relation in ('ally', 'enemy', 'family', 'romantic', 'mentor')),
    unique (character_id, related_character_id, relation),
    check (character_id <> related_character_id)
);

create index character_relations_character_id_idx on character_relations (character_id);
create index character_relations_related_character_id_idx on character_relations (related_character_id);
