-- Учётные записи для входа.
-- password_hash хранит хеш пароля (BCrypt или Argon2), не сам пароль.
-- USER — обычный пользователь, ADMIN — расширенный функционал.

create table users (
    id            bigint generated always as identity primary key,
    login         text not null unique,
    password_hash text not null,
    role          text not null default 'USER'
                  check (role in ('USER', 'ADMIN')),
    check (length(btrim(login)) > 0),
    check (length(password_hash) > 0)
);
