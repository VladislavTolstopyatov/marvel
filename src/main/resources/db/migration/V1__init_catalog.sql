-- Каталог в духе marvel.com/movies и Марвелпедии.
-- Postgres хранит сущности и ссылки на файлы.
-- Сами фото и треки лежат в object storage (MinIO / S3):
--   media_objects.bucket + media_objects.object_key
--
-- Ключи объектов, например:
--   movies/{movie_id}/poster/{uuid}.webp
--   movies/{movie_id}/stills/{uuid}.webp
--   people/{person_id}/{uuid}.webp
--   characters/{character_id}/{uuid}.webp
--   soundtracks/{soundtrack_id}/{track_number}-{uuid}.mp3

create table mcu_phases (
    id         bigint generated always as identity primary key,
    name       text not null unique,
    sort_order integer not null unique
);

create table movies (
    id               bigint generated always as identity primary key,
    slug             text not null unique,
    title            text not null,
    original_title   text,
    tagline          text,
    synopsis         text,
    release_date     date,
    runtime_minutes  integer check (runtime_minutes is null or runtime_minutes > 0),
    status           text not null default 'announced'
                     check (status in ('announced', 'in_production', 'post_production', 'released')),
    phase_id         bigint references mcu_phases (id),
    trailer_url      text,
    created_at       timestamptz not null default now(),
    updated_at       timestamptz not null default now()
);

create index movies_release_date_idx on movies (release_date);
create index movies_phase_id_idx on movies (phase_id);

create table genres (
    id   bigint generated always as identity primary key,
    slug text not null unique,
    name text not null unique
);

create table movie_genres (
    movie_id bigint not null references movies (id) on delete cascade,
    genre_id bigint not null references genres (id) on delete restrict,
    primary key (movie_id, genre_id)
);

-- Актёры, режиссёры, композиторы — одна таблица людей.
create table people (
    id          bigint generated always as identity primary key,
    slug        text not null unique,
    full_name   text not null,
    biography   text,
    birth_date  date,
    death_date  date,
    birth_place text,
    created_at  timestamptz not null default now(),
    updated_at  timestamptz not null default now(),
    check (death_date is null or birth_date is null or death_date >= birth_date)
);

create index people_full_name_idx on people (full_name);

create table characters (
    id                bigint generated always as identity primary key,
    slug              text not null unique,
    name              text not null,
    real_name         text,
    biography         text,
    species           text,
    first_appearance  text,
    created_at        timestamptz not null default now(),
    updated_at        timestamptz not null default now()
);

create index characters_name_idx on characters (name);

create table character_aliases (
    id           bigint generated always as identity primary key,
    character_id bigint not null references characters (id) on delete cascade,
    alias        text not null,
    unique (character_id, alias)
);

-- Кто кого играет в каком фильме.
-- person_id пустой, если роль объявлена, а актёр ещё нет.
-- character_id пустой, если в титрах человек без персонажа (камео, «в роли себя»).
create table movie_cast (
    id            bigint generated always as identity primary key,
    movie_id      bigint not null references movies (id) on delete cascade,
    person_id     bigint references people (id) on delete restrict,
    character_id  bigint references characters (id) on delete restrict,
    billing_order integer,
    unique nulls not distinct (movie_id, person_id, character_id),
    check (person_id is not null or character_id is not null)
);

create index movie_cast_movie_id_idx on movie_cast (movie_id, billing_order);
create index movie_cast_person_id_idx on movie_cast (person_id);
create index movie_cast_character_id_idx on movie_cast (character_id);

create table crew_roles (
    id    bigint generated always as identity primary key,
    code  text not null unique,
    title text not null unique
);

create table movie_crew (
    id            bigint generated always as identity primary key,
    movie_id      bigint not null references movies (id) on delete cascade,
    person_id     bigint not null references people (id) on delete restrict,
    crew_role_id  bigint not null references crew_roles (id) on delete restrict,
    credit_order  integer,
    unique (movie_id, person_id, crew_role_id)
);

create index movie_crew_movie_id_idx on movie_crew (movie_id, credit_order);
create index movie_crew_person_id_idx on movie_crew (person_id);

-- Файл в object storage. Байтов здесь нет.
create table media_objects (
    id               bigint generated always as identity primary key,
    bucket           text not null,
    object_key       text not null,
    mime_type        text not null,
    size_bytes       bigint not null check (size_bytes >= 0),
    checksum_sha256  text check (checksum_sha256 is null or checksum_sha256 ~ '^[0-9a-f]{64}$'),
    width_px         integer check (width_px is null or width_px > 0),
    height_px        integer check (height_px is null or height_px > 0),
    duration_seconds numeric(10, 3) check (duration_seconds is null or duration_seconds >= 0),
    created_at       timestamptz not null default now(),
    unique (bucket, object_key)
);

create table movie_images (
    id              bigint generated always as identity primary key,
    movie_id        bigint not null references movies (id) on delete cascade,
    media_object_id bigint not null references media_objects (id) on delete restrict,
    role            text not null check (role in ('poster', 'backdrop', 'still', 'logo')),
    alt_text        text,
    sort_order      integer not null default 0,
    is_primary      boolean not null default false,
    unique (movie_id, media_object_id)
);

create unique index movie_images_one_primary_idx
    on movie_images (movie_id, role)
    where is_primary;

create index movie_images_movie_id_idx on movie_images (movie_id, role, sort_order);

create table person_images (
    id              bigint generated always as identity primary key,
    person_id       bigint not null references people (id) on delete cascade,
    media_object_id bigint not null references media_objects (id) on delete restrict,
    role            text not null check (role in ('portrait', 'gallery')),
    alt_text        text,
    sort_order      integer not null default 0,
    is_primary      boolean not null default false,
    unique (person_id, media_object_id)
);

create unique index person_images_one_primary_idx
    on person_images (person_id)
    where is_primary and role = 'portrait';

create index person_images_person_id_idx on person_images (person_id, sort_order);

create table character_images (
    id              bigint generated always as identity primary key,
    character_id    bigint not null references characters (id) on delete cascade,
    media_object_id bigint not null references media_objects (id) on delete restrict,
    role            text not null check (role in ('portrait', 'gallery')),
    alt_text        text,
    sort_order      integer not null default 0,
    is_primary      boolean not null default false,
    unique (character_id, media_object_id)
);

create unique index character_images_one_primary_idx
    on character_images (character_id)
    where is_primary and role = 'portrait';

create index character_images_character_id_idx on character_images (character_id, sort_order);

-- У фильма может быть и score, и сборник песен — поэтому movie_id не уникален.
create table soundtracks (
    id             bigint generated always as identity primary key,
    movie_id       bigint not null references movies (id) on delete cascade,
    title          text not null,
    composer_id    bigint references people (id) on delete restrict,
    release_date   date,
    cover_media_id bigint references media_objects (id) on delete restrict,
    created_at     timestamptz not null default now()
);

create index soundtracks_movie_id_idx on soundtracks (movie_id);

create table tracks (
    id               bigint generated always as identity primary key,
    soundtrack_id    bigint not null references soundtracks (id) on delete cascade,
    title            text not null,
    track_number     integer not null check (track_number > 0),
    duration_seconds numeric(10, 3) check (duration_seconds is null or duration_seconds >= 0),
    artist_name      text,
    audio_media_id   bigint references media_objects (id) on delete restrict,
    unique (soundtrack_id, track_number)
);

create index tracks_soundtrack_id_idx on tracks (soundtrack_id, track_number);

create table movie_relations (
    movie_id         bigint not null references movies (id) on delete cascade,
    related_movie_id bigint not null references movies (id) on delete cascade,
    relation         text not null check (relation in ('sequel', 'prequel', 'spin_off')),
    primary key (movie_id, related_movie_id),
    check (movie_id <> related_movie_id)
);

insert into crew_roles (code, title) values
    ('director', 'Режиссёр'),
    ('writer', 'Сценарист'),
    ('composer', 'Композитор'),
    ('producer', 'Продюсер');

insert into mcu_phases (name, sort_order) values
    ('Phase 1', 1),
    ('Phase 2', 2),
    ('Phase 3', 3),
    ('Phase 4', 4),
    ('Phase 5', 5),
    ('Phase 6', 6);

insert into genres (slug, name) values
    ('action', 'Боевик'),
    ('adventure', 'Приключения'),
    ('sci-fi', 'Фантастика'),
    ('fantasy', 'Фэнтези'),
    ('comedy', 'Комедия'),
    ('drama', 'Драма');
