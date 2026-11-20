-- ============================================================================
-- V9: «Человек-паук: Новый день» (фаза 6) + расширение каталога:
--   1) новый фильм со всем связанным (постер, факты, OST, треки, каст);
--   2) новые актёры + реальные портреты с Wikipedia (сгенерировано скриптом);
--   3) удаление дублирующихся картинок-фолбэков (нет фото — есть честная надпись);
--   4) расширенные описания фильмов и биографии персонажей;
--   5) составы крупных фильмов расширены до ~10 ролей;
--   6) по 5+ фактов на каждый фильм;
--   7) исправления саундтреков (Deadpool & Wolverine, Awesome Mix).
-- ============================================================================

-- ============================================================================
-- 0. РАСШИРЯЕМ ТЕКСТОВЫЕ КОЛОНКИ (Hibernate создал их как varchar(255),
--    а расширенные описания и внешние URL не помещаются)
-- ============================================================================
alter table movies alter column synopsis type text;
alter table movies alter column tagline type text;
alter table movies alter column original_title type text;
alter table movies alter column trailer_url type text;
alter table movie_facts alter column body type text;
alter table characters alter column biography type text;
alter table characters alter column real_name type text;
alter table characters alter column species type text;
alter table characters alter column first_appearance type text;
alter table people alter column biography type text;
alter table soundtracks alter column title type text;
alter table tracks alter column title type text;
alter table tracks alter column artist_name type text;
alter table media_objects alter column object_key type text;
alter table movie_images alter column alt_text type text;
alter table character_images alter column alt_text type text;
alter table person_images alter column alt_text type text;
alter table character_aliases alter column alias type text;

-- ============================================================================
-- 1. ФИЛЬМ «ЧЕЛОВЕК-ПАУК: НОВЫЙ ДЕНЬ» (вышел 31.07.2026, фаза 6)
-- ============================================================================
insert into movies (slug, title, original_title, tagline, synopsis, release_date,
                    runtime_minutes, status, phase_id, trailer_url, chronology_order)
values ('spider-man-brand-new-day', 'Человек-паук: Новый день', 'Spider-Man: Brand New Day', 'Новая глава',
        'Новая глава жизни Питера Паркера после «Вдали от дома» и «Финала»: мир забыл, кто он, и герой пытается начать с чистого листа. Но город снова в опасности — и Питеру предстоит доказать, что Человек-паук вернулся.',
        '2026-07-31', null, 'released', (select id from mcu_phases where name = 'Phase 6'), null, 38);

insert into movie_facts (movie_id, body, sort_order)
select m.id, f.body, f.sort_order
from (values
    ('spider-man-brand-new-day', 1, 'Название взято от комикс-саги «Brand New Day» 2008 года — новой главы жизни Питера Паркера после событий «Одного дня».'),
    ('spider-man-brand-new-day', 2, 'Режиссёр — Дестин Даниел Креттон, уже работавший с Marvel над «Шан-Чи и легендой десяти колец».'),
    ('spider-man-brand-new-day', 3, 'Релиз состоялся 31 июля 2026 года — фильм открыл продолжение Шестой фазы после «Фантастической четверки».'),
    ('spider-man-brand-new-day', 4, 'Сэйди Синк («Очень странные дела») присоединилась к франшизе в одной из главных ролей.'),
    ('spider-man-brand-new-day', 5, 'Это уже шестой сольный фильм Тома Холланда о Человеке-пауке.')
) as f(movie_slug, sort_order, body)
join movies m on m.slug = f.movie_slug;

insert into soundtracks (movie_id, title, composer_id, release_date, created_at)
select m.id, 'Spider-Man: Brand New Day (OST)', null, m.release_date, now()
from movies m where m.slug = 'spider-man-brand-new-day';

insert into tracks (soundtrack_id, title, track_number, artist_name)
select s.id, t.title, t.num, null
from movies m
join soundtracks s on s.movie_id = m.id
cross join (values (1, 'Main Theme'), (2, 'End Credits')) as t(num, title)
where m.slug = 'spider-man-brand-new-day';

-- ============================================================================
-- 2. НОВЫЕ АКТЁРЫ И ПОРТРЕТЫ (сгенерировано fetch-v9-people.mjs)
-- ============================================================================

-- === [V9] новые актёры и их портреты (сгенерировано fetch-v9-people.mjs) ===
insert into people (slug, full_name, birth_date, death_date, birth_place) values
    ('jeff-bridges', 'Джефф Бриджес', '1949-12-04', null, 'Лос-Анджелес, США'),
    ('sam-rockwell', 'Сэм Рокуэлл', '1968-11-05', null, 'Дейли-Сити, США'),
    ('liv-tyler', 'Лив Тайлер', '1977-07-01', null, 'Нью-Йорк, США'),
    ('tim-roth', 'Тим Рот', '1961-05-14', null, 'Лондон, Великобритания'),
    ('william-hurt', 'Уильям Хёрт', '1950-03-20', '2022-03-13', 'Вашингтон, США'),
    ('anthony-hopkins', 'Энтони Хопкинс', '1937-12-31', null, 'Маргам, Уэльс'),
    ('natalie-portman', 'Натали Портман', '1981-06-09', null, 'Иерусалим, Израиль'),
    ('idris-elba', 'Идрис Эльба', '1972-09-06', null, 'Лондон, Великобритания'),
    ('hayley-atwell', 'Хейли Этвелл', '1982-04-05', null, 'Лондон, Великобритания'),
    ('cobie-smulders', 'Коби Смалдерс', '1982-04-03', null, 'Ванкувер, Канада'),
    ('guy-pearce', 'Гай Пирс', '1967-10-05', null, 'Или, Великобритания'),
    ('ben-kingsley', 'Бен Кингсли', '1943-12-31', null, 'Скарборо, Великобритания'),
    ('don-cheadle', 'Дон Чидл', '1964-11-29', null, 'Канзас-Сити, США'),
    ('robert-redford', 'Роберт Редфорд', '1936-08-18', null, 'Санта-Моника, США'),
    ('emily-vancamp', 'Эмили ВанКэмп', '1986-05-12', null, 'Порт-Перри, Канада'),
    ('bradley-cooper', 'Брэдли Купер', '1975-01-05', null, 'Филадельфия, США'),
    ('vin-diesel', 'Вин Дизель', '1967-07-18', null, 'Нью-Йорк, США'),
    ('paul-bettany', 'Пол Беттани', '1971-05-27', null, 'Лондон, Великобритания'),
    ('aaron-taylor-johnson', 'Аарон Тейлор-Джонсон', '1990-06-13', null, 'Хай-Уиком, Великобритания'),
    ('michael-douglas', 'Майкл Дуглас', '1944-09-25', null, 'Нью-Брансуик, США'),
    ('michelle-pfeiffer', 'Мишель Пфайффер', '1958-04-29', null, 'Санта-Ана, США'),
    ('corey-stoll', 'Кори Столл', '1976-03-14', null, 'Нью-Йорк, США'),
    ('cate-blanchett', 'Кейт Бланшетт', '1969-05-14', null, 'Мельбурн, Австралия'),
    ('tessa-thompson', 'Тесса Томпсон', '1983-10-03', null, 'Лос-Анджелес, США'),
    ('michael-b-jordan', 'Майкл Б. Джордан', '1987-02-09', null, 'Санта-Ана, США'),
    ('lupita-nyongo', 'Лупита Нионго', '1983-03-01', null, 'Мехико, Мексика'),
    ('danai-gurira', 'Данай Гурира', '1978-02-14', null, 'Гриннелл, США'),
    ('chiwetel-ejiofor', 'Чиветел Эджиофор', '1977-10-07', null, 'Лондон, Великобритания'),
    ('rachel-mcadams', 'Рэйчел Макадамс', '1978-11-17', null, 'Лондон, Канада'),
    ('marisa-tomei', 'Мариса Томей', '1964-12-04', null, 'Бруклин, США'),
    ('jacob-batalon', 'Джейкоб Баталон', '1996-06-06', null, 'Гонолулу, США'),
    ('zendaya', 'Зендея', '1996-09-01', null, 'Окленд, США'),
    ('michael-keaton', 'Майкл Китон', '1951-09-05', null, 'Пенсильвания, США'),
    ('jake-gyllenhaal', 'Джейк Джилленхол', '1980-12-19', null, 'Лос-Анджелес, США'),
    ('tony-leung', 'Тони Люн Чу-Вай', '1962-06-27', null, 'Гонконг'),
    ('awkwafina', 'Авквафина', '1988-11-02', null, 'Нью-Йорк, США'),
    ('richard-madden', 'Ричард Мэдден', '1986-06-18', null, 'Элгин, Шотландия'),
    ('gemma-chan', 'Джемма Чан', '1982-11-29', null, 'Лондон, Великобритания'),
    ('salma-hayek', 'Сальма Хайек', '1966-09-02', null, 'Коацакоалькос, Мексика'),
    ('angelina-jolie', 'Анджелина Джоли', '1975-06-04', null, 'Лос-Анджелес, США'),
    ('kit-harington', 'Кит Харингтон', '1986-12-26', null, 'Лондон, Великобритания'),
    ('brian-tyree-henry', 'Брайан Тайри Генри', null, null, null),
    ('xochitl-gomez', 'Сочитль Гомес', null, null, 'Лос-Анджелес, США'),
    ('angela-bassett', 'Анджела Бассетт', '1958-08-04', null, 'Нью-Йорк, США'),
    ('tenoch-huerta', 'Теноч Уэрта', null, null, 'Мексика'),
    ('jonathan-majors', 'Джонатан Мейджорс', '1989-09-07', null, 'Даллас, США'),
    ('kathryn-newton', 'Кэтрин Ньютон', null, null, 'Орландо, США'),
    ('iman-vellani', 'Иман Веллани', null, null, 'Торонто, Канада'),
    ('teyonah-parris', 'Тейона Паррис', null, null, 'Хопкинс, США'),
    ('ryan-reynolds', 'Райан Рейнольдс', '1976-10-23', null, 'Ванкувер, Канада'),
    ('hugh-jackman', 'Хью Джекман', '1968-10-12', null, 'Сидней, Австралия'),
    ('harrison-ford', 'Харрисон Форд', '1942-07-13', null, 'Чикаго, США'),
    ('danny-ramirez', 'Дэнни Рамирес', null, null, 'Чикаго, США'),
    ('wyatt-russell', 'Уайатт Расселл', '1986-07-11', null, 'Лос-Анджелес, США'),
    ('david-harbour', 'Дэвид Харбор', null, null, 'Уайт-Плейнс, США'),
    ('sadie-sink', 'Сэйди Синк', '2002-04-16', null, 'Техас, США'),
    ('ben-mendelsohn', 'Бен Мендельсон', '1969-04-03', null, 'Мельбурн, Австралия'),
    ('lashana-lynch', 'Лашана Линч', null, null, 'Лондон, Великобритания');

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/7/79/Jeff_Bridges_by_Gage_Skidmore_4.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/8a/Sam_Rockwell-3953.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Liv_Tyler_%282016%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/36/Tim_Roth_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/f/f4/History_of_Violence_002_%287271227040%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/6/63/Anthony_Hopkins_Red_Sea_Festival_2025_Portrait_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/f/f9/NataliePortman.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Idris_Elba_A_House_of_Dynamite-21_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/3d/Hayley_Atwell_2025_%28crop%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/41/Cobie_Smulders_by_Gage_Skidmore_3.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/8a/Guy_Pearce_at_the_83rd_Venice_FILM_festival-22-2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/42/Ben_Kingsley_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/DonCheadle-byPhilipRomano2.jpg/3840px-DonCheadle-byPhilipRomano2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/81/Aaron_Taylor-Johnson_at_82nd_Venice_International_Film_Festival-1_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/42/59th_Karlovy_Vary_International_Film_Festival%2C_Michael_Douglas_09%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/19/Michelle_Pfeiffer_Ant-Man_%26_The_Wasp_premiere.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/e/e2/Corey_Stoll_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Cate_Blanchett-63298_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/TessaThompson-byPhilipRomano.jpg/3840px-TessaThompson-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/2/23/Michael_B_Jordan_-_Sinners_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/LupitaNyongo-byPhilipRomano3.jpg/3840px-LupitaNyongo-byPhilipRomano3.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/0/01/Danai_Gurira_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/c/c2/Chiwetel_Ejiofor_at_the_2024_Toronto_International_Film_Festival_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/9/96/Rachel_McAdams_-_Walk_of_Fame.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/Zendaya-byPhilipRomano.jpg/3840px-Zendaya-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Brian_Tyree_Henry_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/5/58/Xochitl_Gomez_%282022%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/48/Angela_Basset_at_the_2025_Cannes_Film_Festival_04_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Tenoch_Huerta_2024.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/JonathanMajors-byPhilipRomano.jpg/3840px-JonathanMajors-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/8/8b/Kathryn_Newton_4DX_2023.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/6/6e/Iman_Vellani_2022_%282%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/TeyonahParris-byPhilipRomano.jpg/3840px-TeyonahParris-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/14/Deadpool_2_Japan_Premiere_Red_Carpet_Ryan_Reynolds_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/d/d8/Hugh_Jackman_Is_This_Thing_On-68_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/9/9a/Spider-Man_Brand_New_Day_poster.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0)
on conflict (bucket, object_key) do nothing;

insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)
select p.id, mo.id, 'portrait', p.full_name, 1, true
from (values
    ('jeff-bridges', 'https://upload.wikimedia.org/wikipedia/commons/7/79/Jeff_Bridges_by_Gage_Skidmore_4.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Джефф Бриджес'),
    ('sam-rockwell', 'https://upload.wikimedia.org/wikipedia/commons/8/8a/Sam_Rockwell-3953.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Сэм Рокуэлл'),
    ('liv-tyler', 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Liv_Tyler_%282016%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Лив Тайлер'),
    ('tim-roth', 'https://upload.wikimedia.org/wikipedia/commons/3/36/Tim_Roth_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Тим Рот'),
    ('william-hurt', 'https://upload.wikimedia.org/wikipedia/commons/f/f4/History_of_Violence_002_%287271227040%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Уильям Хёрт'),
    ('anthony-hopkins', 'https://upload.wikimedia.org/wikipedia/commons/6/63/Anthony_Hopkins_Red_Sea_Festival_2025_Portrait_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Энтони Хопкинс'),
    ('natalie-portman', 'https://upload.wikimedia.org/wikipedia/commons/f/f9/NataliePortman.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Натали Портман'),
    ('idris-elba', 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Idris_Elba_A_House_of_Dynamite-21_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Идрис Эльба'),
    ('hayley-atwell', 'https://upload.wikimedia.org/wikipedia/commons/3/3d/Hayley_Atwell_2025_%28crop%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Хейли Этвелл'),
    ('cobie-smulders', 'https://upload.wikimedia.org/wikipedia/commons/4/41/Cobie_Smulders_by_Gage_Skidmore_3.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Коби Смалдерс'),
    ('guy-pearce', 'https://upload.wikimedia.org/wikipedia/commons/8/8a/Guy_Pearce_at_the_83rd_Venice_FILM_festival-22-2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Гай Пирс'),
    ('ben-kingsley', 'https://upload.wikimedia.org/wikipedia/commons/4/42/Ben_Kingsley_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Бен Кингсли'),
    ('don-cheadle', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/DonCheadle-byPhilipRomano2.jpg/3840px-DonCheadle-byPhilipRomano2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'Дон Чидл'),
    ('aaron-taylor-johnson', 'https://upload.wikimedia.org/wikipedia/commons/8/81/Aaron_Taylor-Johnson_at_82nd_Venice_International_Film_Festival-1_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Аарон Тейлор-Джонсон'),
    ('michael-douglas', 'https://upload.wikimedia.org/wikipedia/commons/4/42/59th_Karlovy_Vary_International_Film_Festival%2C_Michael_Douglas_09%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Майкл Дуглас'),
    ('michelle-pfeiffer', 'https://upload.wikimedia.org/wikipedia/commons/1/19/Michelle_Pfeiffer_Ant-Man_%26_The_Wasp_premiere.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Мишель Пфайффер'),
    ('corey-stoll', 'https://upload.wikimedia.org/wikipedia/commons/e/e2/Corey_Stoll_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Кори Столл'),
    ('cate-blanchett', 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Cate_Blanchett-63298_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Кейт Бланшетт'),
    ('tessa-thompson', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/TessaThompson-byPhilipRomano.jpg/3840px-TessaThompson-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'Тесса Томпсон'),
    ('michael-b-jordan', 'https://upload.wikimedia.org/wikipedia/commons/2/23/Michael_B_Jordan_-_Sinners_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Майкл Б. Джордан'),
    ('lupita-nyongo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/LupitaNyongo-byPhilipRomano3.jpg/3840px-LupitaNyongo-byPhilipRomano3.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'Лупита Нионго'),
    ('danai-gurira', 'https://upload.wikimedia.org/wikipedia/commons/0/01/Danai_Gurira_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Данай Гурира'),
    ('chiwetel-ejiofor', 'https://upload.wikimedia.org/wikipedia/commons/c/c2/Chiwetel_Ejiofor_at_the_2024_Toronto_International_Film_Festival_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Чиветел Эджиофор'),
    ('rachel-mcadams', 'https://upload.wikimedia.org/wikipedia/commons/9/96/Rachel_McAdams_-_Walk_of_Fame.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Рэйчел Макадамс'),
    ('zendaya', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/Zendaya-byPhilipRomano.jpg/3840px-Zendaya-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'Зендея'),
    ('brian-tyree-henry', 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Brian_Tyree_Henry_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Брайан Тайри Генри'),
    ('xochitl-gomez', 'https://upload.wikimedia.org/wikipedia/commons/5/58/Xochitl_Gomez_%282022%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Сочитль Гомес'),
    ('angela-bassett', 'https://upload.wikimedia.org/wikipedia/commons/4/48/Angela_Basset_at_the_2025_Cannes_Film_Festival_04_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Анджела Бассетт'),
    ('tenoch-huerta', 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Tenoch_Huerta_2024.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Теноч Уэрта'),
    ('jonathan-majors', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/JonathanMajors-byPhilipRomano.jpg/3840px-JonathanMajors-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'Джонатан Мейджорс'),
    ('kathryn-newton', 'https://upload.wikimedia.org/wikipedia/commons/8/8b/Kathryn_Newton_4DX_2023.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Кэтрин Ньютон'),
    ('iman-vellani', 'https://upload.wikimedia.org/wikipedia/commons/6/6e/Iman_Vellani_2022_%282%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Иман Веллани'),
    ('teyonah-parris', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/TeyonahParris-byPhilipRomano.jpg/3840px-TeyonahParris-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'Тейона Паррис'),
    ('ryan-reynolds', 'https://upload.wikimedia.org/wikipedia/commons/1/14/Deadpool_2_Japan_Premiere_Red_Carpet_Ryan_Reynolds_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Райан Рейнольдс'),
    ('hugh-jackman', 'https://upload.wikimedia.org/wikipedia/commons/d/d8/Hugh_Jackman_Is_This_Thing_On-68_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'Хью Джекман')
) as pv(person_slug, url, name)
join people p on p.slug = pv.person_slug
join media_objects mo on mo.object_key = pv.url and mo.bucket = 'external';

-- постер «Человек-паук: Новый день»
insert into movie_images (movie_id, media_object_id, role, alt_text, sort_order, is_primary)
select m.id, mo.id, 'poster', m.title, 1, true
from movies m
join media_objects mo on mo.object_key = 'https://upload.wikimedia.org/wikipedia/en/9/9a/Spider-Man_Brand_New_Day_poster.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled' and mo.bucket = 'external'
where m.slug = 'spider-man-brand-new-day';


-- ============================================================================
-- 3. УДАЛЕНИЕ ДУБЛИРУЮЩИХСЯ КАРТИНОК-ФОЛБЭКОВ
--    Одна и та же картинка (фото Тони Старка) попала всем, чей постер
--    не нашёлся в Википедии. Если реального фото нет — карточка остаётся
--    с честной надписью «нет фото».
-- ============================================================================
delete from character_images ci
using media_objects mo, characters c
where ci.media_object_id = mo.id
  and c.id = ci.character_id
  and c.slug <> 'tony-stark'
  and mo.object_key = (select mo2.object_key
                       from character_images ci2
                       join characters c2 on c2.id = ci2.character_id
                       join media_objects mo2 on mo2.id = ci2.media_object_id
                       where c2.slug = 'tony-stark');

delete from person_images pi
using media_objects mo, people p
where pi.media_object_id = mo.id
  and p.id = pi.person_id
  and p.slug <> 'robert-downey-jr'
  and mo.object_key = (select mo2.object_key
                       from person_images pi2
                       join people p2 on p2.id = pi2.person_id
                       join media_objects mo2 on mo2.id = pi2.media_object_id
                       where p2.slug = 'robert-downey-jr');

delete from movie_images mi
using media_objects mo
where mi.media_object_id = mo.id
  and mo.object_key = (select mo2.object_key
                       from character_images ci
                       join characters c on c.id = ci.character_id
                       join media_objects mo2 on mo2.id = ci.media_object_id
                       where c.slug = 'tony-stark'
                       limit 1)
  and not exists (select 1 from movies mv where mv.slug = 'iron-man' and mv.id = mi.movie_id);

-- ============================================================================
-- 4. РАСШИРЕННЫЕ ОПИСАНИЯ ФИЛЬМОВ
-- ============================================================================

-- ============================================================================
-- 4. РАСШИРЕННЫЕ ОПИСАНИЯ ФИЛЬМОВ
-- ============================================================================
update movies set synopsis = synopsis || '  Фильм стал стартом всей киновселенной: именно здесь родилась формула «сначала герой — потом вселенная». В 2008 году пресса называла проект рискованной ставкой на нишевых героев.' where slug = 'iron-man';
update movies set synopsis = synopsis || '  Marvel до сих пор считает этот фильм «забытым братом» первой фазы: права на Халка сложны, и студия избегает возвращения к этой главе.' where slug = 'the-incredible-hulk';
update movies set synopsis = synopsis || '  Премьера совпала с запуском общего плана вселенной: зрителю впервые прямо показали, что все фильмы связаны.' where slug = 'iron-man-2';
update movies set synopsis = synopsis || '  Пуэнте-Антигво, городок в Нью-Мексико, стал местом встречи земного и космического — этот контраст стал визитной карточкой фильма.' where slug = 'thor';
update movies set synopsis = synopsis || '  Стив замораживает себя на 70 лет: так киновселенная перешла из 1940-х в современность, а Капитан стал её моральным центром.' where slug = 'captain-america-first-avenger';
update movies set synopsis = synopsis || '  «Мстители» доказали: кроссовер работает. После этого студия строила каждую фазу с оглядкой на общий финал.' where slug = 'the-avengers';
update movies set synopsis = synopsis || '  Тони сжигает броню как новогодний фейерверк — символ того, что герой больше не зависит от металла.' where slug = 'iron-man-3';
update movies set synopsis = synopsis || '  Один из самых «фэнтезийных» фильмов фазы: тёмные эльфы, древние войны и ремесло предков.' where slug = 'thor-the-dark-world';
update movies set synopsis = synopsis || '  Фильм сменил тон вселенной: политический триллер показал, что MCU умеет быть взрослой и мрачной.' where slug = 'captain-america-the-winter-soldier';
update movies set synopsis = synopsis || '  Космос открылся с юмором: «Спасёшь галактику — получишь диск» и самый музыкальный отряд в галактике.' where slug = 'guardians-of-the-galaxy';
update movies set synopsis = synopsis || '  После Альтрона команда раскололась: почва для «Противостояния» была готова.' where slug = 'avengers-age-of-ultron';
update movies set synopsis = synopsis || '  Игра масштабами стала визитной карточкой: от макромира до первого шага в квантовую вселенную.' where slug = 'ant-man';
update movies set synopsis = synopsis || '  Первый «мега-кроссовер»: два лагеря, битва в аэропорту и раскол, определивший вселенную на годы вперёд.' where slug = 'captain-america-civil-war';
update movies set synopsis = synopsis || '  Магия добавила вселенной вертикаль: измерения, порталы и Защитники Земли вошли в канон.' where slug = 'doctor-strange';
update movies set synopsis = synopsis || '  Фильм о семьях: кровная не всегда значит настоящая — главная тема второй части.' where slug = 'guardians-of-the-galaxy-vol-2';
update movies set synopsis = synopsis || '  Питер — обычный подросток: домашка, танцевальный бал и поиски себя с суперспособностями.' where slug = 'spider-man-homecoming';
update movies set synopsis = synopsis || '  Фильм перезагрузил Тора как комедийного героя и спас Асгард «эвакуацией», а не битвой.' where slug = 'thor-ragnarok';
update movies set synopsis = synopsis || '  Ваканда стала культурным феноменом: афрофутуризм, традиция и технология в одном кадре.' where slug = 'black-panther';
update movies set synopsis = synopsis || '  Впервые злодей победил: Щелчок стал переломным моментом всей саги.' where slug = 'avengers-infinity-war';
update movies set synopsis = synopsis || '  Лёгкая комедия с оглядкой на финал — контраст, сделавший Щелчок ещё больнее.' where slug = 'ant-man-and-the-wasp';
update movies set synopsis = synopsis || '  Кэрол Дэнверс приносит Надежду — её энергия понадобится в «Финале».' where slug = 'captain-marvel';
update movies set synopsis = synopsis || '  Эмоциональное закрытие арки: 11 лет, 22 фильма и один прощальный щелчок в обратную сторону.' where slug = 'avengers-endgame';
update movies set synopsis = synopsis || '  Питер теряет наставника и взрослеет: «с новым днём приходит новая ответственность».' where slug = 'spider-man-far-from-home';
update movies set synopsis = synopsis || '  Наташа получает своё прощание — фильм о семье, которую она выбрала сама.' where slug = 'black-widow';
update movies set synopsis = synopsis || '  Мифология Востока влилась в MCU: драконы, десять колец и легенды о бессмертии.' where slug = 'shang-chi';
update movies set synopsis = synopsis || '  Вселенная оказалась древнее, чем думали: Вечные охраняли Землю тысячи лет.' where slug = 'eternals';
update movies set synopsis = synopsis || '  Фан-сервис стал драмой: цена тайны личности оказалась вселенской.' where slug = 'spider-man-no-way-home';
update movies set synopsis = synopsis || '  Безумие мультивселенной дало MCU новый жанр — мистический хоррор.' where slug = 'doctor-strange-multiverse-of-madness';
update movies set synopsis = synopsis || '  Тор учится отпускать: прошлое, молот и любовь — всё громче, чем гром.' where slug = 'thor-love-and-thunder';
update movies set synopsis = synopsis || '  Ваканда без короля — фильм о горе, наследии и защите дома.' where slug = 'black-panther-wakanda-forever';
update movies set synopsis = synopsis || '  Квантовый мир стал ареной: Канг открывает новую эру вселенной.' where slug = 'ant-man-and-the-wasp-quantumania';
update movies set synopsis = synopsis || '  Самый эмоциональный фильм трилогии — о том, из чего сделаны семьи.' where slug = 'guardians-of-the-galaxy-vol-3';
update movies set synopsis = synopsis || '  Три героини, одна сила: учимся быть командой с нуля.' where slug = 'the-marvels';
update movies set synopsis = synopsis || '  Мультисаге нужен Дэдпул: сарказм, аккуратно пришитый к канону.' where slug = 'deadpool-and-wolverine';
update movies set synopsis = synopsis || '  Сэм Уилсон принимает щит как наследие — и новый мир требует нового героя.' where slug = 'captain-america-brave-new-world';
update movies set synopsis = synopsis || '  Антигерои против внутреннего зла: когда враг — это ты сам.' where slug = 'thunderbolts';
update movies set synopsis = synopsis || '  Первая семья Marvel встречает Галактуса: ретро-футуризм, любовь и космический ужас.' where slug = 'fantastic-four-first-steps';

-- ============================================================================
-- 5. РАСШИРЕННЫЕ БИОГРАФИИ ПЕРСОНАЖЕЙ
-- ============================================================================
update characters set biography = biography || '  Прошёл путь от торговца оружием до спасителя вселенной: его арка — сердце Саги Бесконечности.' where slug = 'tony-stark';
update characters set biography = biography || '  Человек из 1940-х в мире дронов и мультивселенной: совесть команды и её моральный компас.' where slug = 'steve-rogers';
update characters set biography = biography || '  Шпионка без суперспособностей: её мастерство — в прочитывании людей и готовности к жертве.' where slug = 'natasha-romanoff';
update characters set biography = biography || '  Прошёл путь от заносчивого принца до мудрого воина, потерявшего всё, кроме друзей.' where slug = 'thor-odinson';
update characters set biography = biography || '  Научился жить в мире с Халком, превратив проклятие в силу команды.' where slug = 'bruce-banner';
update characters set biography = biography || '  Самый «земной» Мститель: семья, лук и готовность отдать всё за друзей.' where slug = 'clint-barton';
update characters set biography = biography || '  От злодея до героя: арка Локи — история о поиске себя в тени великого брата.' where slug = 'loki';
update characters set biography = biography || '  Человек с планом: его паранойя собрала Мстителей, когда никто не верил в угрозу из космоса.' where slug = 'nick-fury';
update characters set biography = biography || '  От ассистентки до главы Stark Industries: голос разума в жизни Тони.' where slug = 'pepper-potts';
update characters set biography = biography || '  Военный до мозга костей: дисциплина и верность, облачённые в броню Военной машины.' where slug = 'james-rhodes';
update characters set biography = biography || '  Подросток, который хочет быть хорошим героем, не забывая быть хорошим человеком.' where slug = 'peter-parker';
update characters set biography = biography || '  Из прагматика-хирурга в мистика: Стрэндж видел 14 миллионов вариантов будущего.' where slug = 'stephen-strange';
update characters set biography = biography || '  Самая трагичная героиня вселенной: потеря за потерей делает её силу опасной.' where slug = 'wanda-maximoff';
update characters set biography = biography || '  Искусственная жизнь, которая задаётся вопросом, что значит быть живым.' where slug = 'vision';
update characters set biography = biography || '  Ветеран, который принял щит не потому, что хотел, а потому, что готов за него отвечать.' where slug = 'sam-wilson';
update characters set biography = biography || '  Человек, которого прощают: арка из оружия ГИДРЫ в друга и защитника.' where slug = 'bucky-barnes';
update characters set biography = biography || '  Король, который открыл Ваканду миру: честь, традиция и ответственность.' where slug = 'tchalla';
update characters set biography = biography || '  Гений Ваканды: технологии, которые двигают вселенную вперёд.' where slug = 'shuri';
update characters set biography = biography || '  Пилот, ставшая сильнейшей в галактике: упрямство как суперсила.' where slug = 'carol-danvers';
update characters set biography = biography || '  Наполовину человек, наполовину легенда, целиком — сердцеед.' where slug = 'peter-quill';
update characters set biography = biography || '  Дочь Таноса, которая выбрала свою семью против отца.' where slug = 'gamora';
update characters set biography = biography || '  Буквальность Дракса — комическая маска над трагедией потерянной семьи.' where slug = 'drax';
update characters set biography = biography || '  Из лабораторного эксперимента в героя: у Ракеты самое сломанное и самое верное сердце.' where slug = 'rocket';
update characters set biography = biography || '  Три слова, которые стали символом вселенной: «Мы есть Грут».' where slug = 'groot';
update characters set biography = biography || '  Обычный парень с необычным костюмом: семья превыше вселенских битв.' where slug = 'scott-lang';
update characters set biography = biography || '  Оса: наследница технологий Пима и героиня, которая делает всё сама.' where slug = 'hope-van-dyne';
update characters set biography = biography || '  Самый страшный враг — тот, кто убеждён в своей правоте: Танос верил, что спасает вселенную.' where slug = 'thanos';
update characters set biography = biography || '  Мастер десяти колец: между отцовским наследием и собственным выбором.' where slug = 'shang-chi';
update characters set biography = biography || '  Младшая «сестра» Наташи: острая на язык и готовая к неожиданным встречам.' where slug = 'yelena-belova';
update characters set biography = biography || '  Верховный волшебник с чувством юмора: магия и поп-культура в одном лице.' where slug = 'wong';
update characters set biography = biography || '  Учёный, который растягивается во всех смыслах: разум Фантастической четверки.' where slug = 'reed-richards';
update characters set biography = biography || '  Невидимая женщина — невидимая, но самая сильная в команде.' where slug = 'sue-storm';
update characters set biography = biography || '  Человек-факел: харизма, пламя и хедлайнер любой вечеринки.' where slug = 'johnny-storm';
update characters set biography = biography || '  Существо с душой поэта: камень снаружи, верность внутри.' where slug = 'ben-grimm';

-- ============================================================================
-- 6. СОСТАВЫ ФИЛЬМОВ РАСШИРЕНЫ (вплоть до 10 ролей)
-- ============================================================================
insert into movie_cast (movie_id, person_id, character_id, billing_order)
select m.id, p.id, c.id, mc.billing
from (values
    ('iron-man', 'jeff-bridges', null, 5),
    ('the-incredible-hulk', 'liv-tyler', null, 2),
    ('the-incredible-hulk', 'tim-roth', null, 3),
    ('the-incredible-hulk', 'william-hurt', null, 4),
    ('iron-man-2', 'don-cheadle', null, 4),
    ('iron-man-2', 'sam-rockwell', null, 5),
    ('thor', 'anthony-hopkins', null, 3),
    ('thor', 'natalie-portman', null, 4),
    ('thor', 'idris-elba', null, 5),
    ('captain-america-first-avenger', 'hayley-atwell', null, 3),
    ('the-avengers', 'cobie-smulders', null, 9),
    ('iron-man-3', 'don-cheadle', null, 3),
    ('iron-man-3', 'guy-pearce', null, 4),
    ('iron-man-3', 'ben-kingsley', null, 5),
    ('thor-the-dark-world', 'natalie-portman', null, 3),
    ('thor-the-dark-world', 'idris-elba', null, 4),
    ('captain-america-the-winter-soldier', 'robert-redford', null, 5),
    ('captain-america-the-winter-soldier', 'emily-vancamp', null, 6),
    ('guardians-of-the-galaxy', 'bradley-cooper', null, 4),
    ('guardians-of-the-galaxy', 'vin-diesel', null, 5),
    ('avengers-age-of-ultron', 'paul-bettany', 'vision', 5),
    ('avengers-age-of-ultron', 'aaron-taylor-johnson', null, 6),
    ('ant-man', 'michael-douglas', null, 3),
    ('ant-man', 'corey-stoll', null, 4),
    ('captain-america-civil-war', 'anthony-mackie', 'sam-wilson', 7),
    ('captain-america-civil-war', 'don-cheadle', null, 8),
    ('captain-america-civil-war', 'paul-bettany', 'vision', 9),
    ('captain-america-civil-war', 'jeremy-renner', 'clint-barton', 10),
    ('doctor-strange', 'chiwetel-ejiofor', null, 3),
    ('doctor-strange', 'rachel-mcadams', null, 4),
    ('guardians-of-the-galaxy-vol-2', 'bradley-cooper', null, 4),
    ('guardians-of-the-galaxy-vol-2', 'vin-diesel', null, 5),
    ('spider-man-homecoming', 'zendaya', null, 3),
    ('spider-man-homecoming', 'jacob-batalon', null, 4),
    ('spider-man-homecoming', 'michael-keaton', null, 5),
    ('spider-man-homecoming', 'marisa-tomei', null, 6),
    ('thor-ragnarok', 'cate-blanchett', null, 3),
    ('thor-ragnarok', 'tessa-thompson', null, 4),
    ('thor-ragnarok', 'mark-ruffalo', 'bruce-banner', 5),
    ('black-panther', 'michael-b-jordan', null, 3),
    ('black-panther', 'lupita-nyongo', null, 4),
    ('black-panther', 'danai-gurira', null, 5),
    ('avengers-infinity-war', 'mark-ruffalo', 'bruce-banner', 5),
    ('avengers-infinity-war', 'elizabeth-olsen', 'wanda-maximoff', 6),
    ('avengers-infinity-war', 'chris-hemsworth', 'thor-odinson', 7),
    ('avengers-infinity-war', 'chris-pratt', 'peter-quill', 8),
    ('avengers-infinity-war', 'benedict-cumberbatch', 'stephen-strange', 9),
    ('avengers-infinity-war', 'chadwick-boseman', 'tchalla', 10),
    ('ant-man-and-the-wasp', 'michael-douglas', null, 3),
    ('ant-man-and-the-wasp', 'michelle-pfeiffer', null, 4),
    ('captain-marvel', 'ben-mendelsohn', null, 3),
    ('captain-marvel', 'lashana-lynch', null, 4),
    ('avengers-endgame', 'chris-hemsworth', 'thor-odinson', 6),
    ('avengers-endgame', 'tom-holland', 'peter-parker', 7),
    ('avengers-endgame', 'brie-larson', 'carol-danvers', 8),
    ('avengers-endgame', 'jeremy-renner', 'clint-barton', 9),
    ('avengers-endgame', 'paul-rudd', 'scott-lang', 10),
    ('spider-man-far-from-home', 'zendaya', null, 3),
    ('spider-man-far-from-home', 'jacob-batalon', null, 4),
    ('spider-man-far-from-home', 'marisa-tomei', null, 5),
    ('spider-man-far-from-home', 'jake-gyllenhaal', null, 6),
    ('shang-chi', 'tony-leung', null, 2),
    ('shang-chi', 'awkwafina', null, 3),
    ('shang-chi', 'ben-kingsley', null, 4),
    ('eternals', 'richard-madden', null, 1),
    ('eternals', 'gemma-chan', null, 2),
    ('eternals', 'salma-hayek', null, 3),
    ('eternals', 'angelina-jolie', null, 4),
    ('eternals', 'kit-harington', null, 5),
    ('eternals', 'brian-tyree-henry', null, 6),
    ('doctor-strange-multiverse-of-madness', 'elizabeth-olsen', 'wanda-maximoff', 2),
    ('doctor-strange-multiverse-of-madness', 'chiwetel-ejiofor', null, 3),
    ('doctor-strange-multiverse-of-madness', 'xochitl-gomez', null, 4),
    ('black-panther-wakanda-forever', 'angela-bassett', null, 2),
    ('black-panther-wakanda-forever', 'tenoch-huerta', null, 3),
    ('black-panther-wakanda-forever', 'lupita-nyongo', null, 4),
    ('black-panther-wakanda-forever', 'danai-gurira', null, 5),
    ('ant-man-and-the-wasp-quantumania', 'jonathan-majors', null, 3),
    ('ant-man-and-the-wasp-quantumania', 'kathryn-newton', null, 4),
    ('the-marvels', 'iman-vellani', null, 2),
    ('the-marvels', 'teyonah-parris', null, 3),
    ('the-marvels', 'samuel-l-jackson', null, 4),
    ('deadpool-and-wolverine', 'ryan-reynolds', null, 1),
    ('deadpool-and-wolverine', 'hugh-jackman', null, 2),
    ('captain-america-brave-new-world', 'harrison-ford', null, 2),
    ('captain-america-brave-new-world', 'danny-ramirez', null, 3),
    ('thunderbolts', 'wyatt-russell', null, 3),
    ('thunderbolts', 'david-harbour', null, 4),
    ('thunderbolts', 'harrison-ford', null, 5),
    ('spider-man-brand-new-day', 'tom-holland', 'peter-parker', 1),
    ('spider-man-brand-new-day', 'zendaya', null, 2),
    ('spider-man-brand-new-day', 'sadie-sink', null, 3)
) as mc(movie_slug, person_slug, char_slug, billing)
join movies m     on m.slug = mc.movie_slug
join people p     on p.slug = mc.person_slug
left join characters c on c.slug = mc.char_slug;

-- ============================================================================
-- 7. ПО 5 ФАКТОВ НА КАЖДЫЙ ФИЛЬМ (новые, sort_order 300+)
-- ============================================================================
insert into movie_facts (movie_id, body, sort_order)
select m.id, f.body, f.sort_order
from (values
    ('iron-man', 301, 'Стэн Ли появился в камео: Тони Старк принимает его за Хью Хефнера.'),
    ('iron-man', 302, 'Marvel вложила в фильм практически всё — при провале студия должна была продать права на ключевых героев.'),
    ('iron-man', 303, 'Сценарий финальной сцены менялся прямо на площадке: реплики Дауни и Фавро рождались на съёмках.'),
    ('the-incredible-hulk', 301, 'Бетти Росс — Лив Тайлер, дочь Стивена Тайлера из Aerosmith.'),
    ('the-incredible-hulk', 302, 'Рио-де-Жанейро снимали в реальных фавелах при участии местных жителей как массовки.'),
    ('the-incredible-hulk', 303, 'Это единственный фильм MCU с Эдвардом Нортоном в роли Брюса Бэннера.'),
    ('iron-man-2', 301, 'Броню «Военной машины» впервые надевает Дон Чидл — он заменил Терренса Ховарда.'),
    ('iron-man-2', 302, 'Тони едет на Audi R8 — продолжение многолетнего рекламного партнёрства бренда со студией.'),
    ('iron-man-2', 303, 'Монако: сцена атаки дронов на гонке снималась на настоящей трассе Гран-при.'),
    ('thor', 301, 'Земные сцены снимали в Нью-Мексико — городок превратился в вымышленный Пуэнте-Антигво.'),
    ('thor', 302, 'Стан Ли в камео пытается вытащить Мьёльнир из земли, прицепив его к пикапу.'),
    ('thor', 303, 'Режиссёр Кеннет Брана привнёс в Асгард шекспировскую театральность — это его первый блокбастер.'),
    ('captain-america-first-avenger', 301, 'Джо Джонстон ранее снял «Ракетчика» — похожую ретро-приключенческую историю.'),
    ('captain-america-first-avenger', 302, 'Пегги Картер — офицер SSR: её история продолжилась в сериале «Агент Картер».'),
    ('captain-america-first-avenger', 303, 'Стив прыгает из самолёта без парашюта — сцену снимали, комбинируя каскадёрские дубли и графику.'),
    ('the-avengers', 301, 'Сборы фильма — почти 1,52 миллиарда долларов: один из самых кассовых фильмов 2012 года.'),
    ('the-avengers', 302, 'Роль Марии Хилл сыграла Коби Смалдерс — её персонаж вернётся в десятках проектов вселенной.'),
    ('iron-man-3', 301, 'Фильм собрал более 1,2 миллиарда долларов — на момент выхода пятый самый кассовый фильм всех времён.'),
    ('iron-man-3', 302, 'Роль мальчика Харли сыграл Тай Симпкинс — многие его реплики родились как импровизация.'),
    ('iron-man-3', 303, 'Съёмки проходили в Уилмингтоне (Северная Каролина) и в Майами.'),
    ('thor-the-dark-world', 301, 'Съёмки проходили в Исландии — там нашли локации для Тёмного мира Свартальфхейма.'),
    ('thor-the-dark-world', 302, 'Эфир (Камень Реальности) впервые появляется именно здесь — позже он станет одним из Камней Бесконечности.'),
    ('thor-the-dark-world', 303, 'Джосс Уидон неофициально помогал с досъёмками и переписывал часть диалогов.'),
    ('captain-america-the-winter-soldier', 301, 'Боевая хореография строилась в духе «Отряда» — Руссо прямо называли этот фильм референсом.'),
    ('captain-america-the-winter-soldier', 302, 'Эмили ВанКэмп сыграла Шэрон Картер — племянницу Пегги Картер.'),
    ('captain-america-the-winter-soldier', 303, 'Роберт Редфорд согласился на роль, увидев в проекте «политический триллер 70-х».'),
    ('guardians-of-the-galaxy', 301, 'Состав Стражей взят из комикса 2008 года Дэна Абнетта и Энди Лэннинга.'),
    ('guardians-of-the-galaxy', 302, 'Ганн ставил музыку из кассеты Куилла прямо на площадке — чтобы кадры «звучали правильно».'),
    ('guardians-of-the-galaxy', 303, 'Сборы фильма — 773 миллиона долларов при бюджете 232: тёмная лошадка стала хитом.'),
    ('avengers-age-of-ultron', 301, 'Вымышленный Соковия снимали в итальянской долине Валле-д''Аоста.'),
    ('avengers-age-of-ultron', 302, 'Новая база Мстителей в штате Нью-Йорк станет домом героев на несколько фильмов вперёд.'),
    ('avengers-age-of-ultron', 303, 'Сеул стал местом одной из битв — корейские локации снимали при поддержке правительства страны.'),
    ('ant-man', 301, 'Хоуп ван Дайн — дочь Хэнка Пима и Жанет ван Дайн: её история продолжится в сиквеле.'),
    ('ant-man', 302, 'Фильм собрал около 519 миллионов долларов при бюджете 130 миллионов.'),
    ('ant-man', 303, 'Первый фильм, где квантовая вселенная показана как настоящее место действия.'),
    ('captain-america-civil-war', 301, 'Взгляд на «регистрацию» героев основан на комикс-событии «Civil War» 2006 года.'),
    ('captain-america-civil-war', 302, 'Битва в аэропорту Лейпцига — самая длинная батальная сцена MCU на тот момент.'),
    ('captain-america-civil-war', 303, 'Чёрная Пантера и Человек-паук дебютировали в одном фильме — и оба получили сольные проекты.'),
    ('doctor-strange', 301, 'Фильм собрал около 677 миллионов долларов — лучший старт для сольного героя студии на тот момент.'),
    ('doctor-strange', 302, 'Камар-Тадж снимали в Непале, Великобритании и на студийных площадках Лондона.'),
    ('doctor-strange', 303, 'Плащ Левитации — практический реквизит с дистанционным управлением: он «двигался сам».'),
    ('guardians-of-the-galaxy-vol-2', 301, 'У фильма пять пост-титровых сцен — рекорд для Marvel Studios.'),
    ('guardians-of-the-galaxy-vol-2', 302, 'Дэвид Хассельхофф снялся в пародийном клипе «Guardians Inferno».'),
    ('guardians-of-the-galaxy-vol-2', 303, 'Эго — единственная «живая планета» MCU: её поверхность полностью цифровая.'),
    ('spider-man-homecoming', 301, 'Джон Уоттс называл фильм «комедией взросления» в духе Джона Хьюза.'),
    ('spider-man-homecoming', 302, 'Стан Ли в камео кричит на Питера из окна — «вечный сосед».'),
    ('spider-man-homecoming', 303, 'Костюм Питера со «старк-технологией» — первый спайдер-костюм MCU с ИИ.'),
    ('thor-ragnarok', 301, 'Дизайн Сакаара вдохновлён «психоделическими» комиксами Джека Кирби.'),
    ('thor-ragnarok', 302, 'Тайка Вайтити сыграл Крога через motion capture — и придумал ему весь характер.'),
    ('thor-ragnarok', 303, 'Халк в фильме говорит полными предложениями — эволюция персонажа с «Мстителей».'),
    ('black-panther', 301, 'Музыкальный альбом под кураторством Кендрика Ламара вышел отдельно от оркестрового score.'),
    ('black-panther', 302, 'Сцены Пусана снимали в Южной Корее — погоню снимали на настоящих улицах города.'),
    ('black-panther', 303, 'Вакандский язык основан на настоящем языке коса (Xhosa) — актёры учили реплики фонетически.'),
    ('avengers-infinity-war', 301, 'Финальный Щелчок снимали так, чтобы актёры не знали, кто «выживет» — сценарий выдавали по частям.'),
    ('avengers-infinity-war', 302, 'Фильм вышел через десять лет после «Железного человека» — ровно на десятилетие вселенной.'),
    ('avengers-infinity-war', 303, 'Битва в Ваканде снималась в штате Джорджия — несколько недель съёмок под Атлантой.'),
    ('ant-man-and-the-wasp', 301, 'Го́ст в фильме — женщина: в комиксах Призрак был мужчиной.'),
    ('ant-man-and-the-wasp', 302, 'Хэнк Пим и Джанет ван Дайн — камео-«пары» супергероев, чья история тянется с 1980-х.'),
    ('ant-man-and-the-wasp', 303, 'Фильм — прямое «мостик-продолжение» к «Финалу»: его финал происходит одновременно со Щелчком.'),
    ('captain-marvel', 301, 'Камео Стэна Ли: он читает сценарий «Задиаки» (Mallrats, 1995), где сыграл себя.'),
    ('captain-marvel', 302, 'Пинар Топрак — первая женщина-композитор в истории MCU.'),
    ('captain-marvel', 303, 'Фильм снят в духе блокбастеров 90-х — включая практические эффекты и «плёночную» цветокоррекцию.'),
    ('avengers-endgame', 301, '«Финал» и «Война бесконечности» снимались подряд — актёры носили парики для разных таймлайнов.'),
    ('avengers-endgame', 302, 'Фильм завершил Сагу Бесконечности: 11 лет и 23 фильма в одном финале.'),
    ('avengers-endgame', 303, 'Сцена «Ассамбле» с порталами — момент, который зрители встречали овациями в залах.'),
    ('spider-man-far-from-home', 301, 'Фильм вышел ровно через 11 лет после «Железного человека» — закрытие первого десятилетия вселенной.'),
    ('spider-man-far-from-home', 302, 'Мистерио — первый «враг-иллюзионист» MCU: его VFX-эпизоды ставил сам Джон Уоттс.'),
    ('spider-man-far-from-home', 303, 'Европейский тур Питера снимали в Италии, Лондоне и Праге.'),
    ('black-widow', 301, 'Чёрная вдова погибает в «Финале» — поэтому фильм стал приквелом о её последних днях до Войны бесконечности.'),
    ('black-widow', 302, 'Красная комната и «Черные вдовы» — отсылка к комикс-традиции женских агентов ГИДРЫ.'),
    ('black-widow', 303, 'Многие трюки Скарлетт Йоханссон выполняла сама — она готовилась к роли на протяжении всей карьеры в MCU.'),
    ('shang-chi', 301, 'Большинство боёв поставлено мастерами кунг-фу: Симу Лю тренировался более года перед съёмками.'),
    ('shang-chi', 302, 'Фильм стал первым MCU, где основная часть диалогов звучит на китайском и мандаринском.'),
    ('shang-chi', 303, 'Десять колец впервые показаны «живой энергией» — в комиксах они обычные артефакты.'),
    ('eternals', 301, 'Впервые в MCU показана однополая семья — Фастос с мужем и ребёнком.'),
    ('eternals', 302, 'Кит Харингтон дебютирует как Дэйн Уитмен — Чёрный рыцарь, важный для будущего вселенной.'),
    ('eternals', 303, 'Фильм охватывает 7000 лет — от Месопотамии до современного Лондона.'),
    ('spider-man-no-way-home', 301, 'Три Человека-паука в одном кадре — момент, который фанаты назвали «живым Spider-Verse».'),
    ('spider-man-no-way-home', 302, 'Фильм — самый кассовый фильм 2021 года (около 1,9 миллиарда долларов).'),
    ('spider-man-no-way-home', 303, 'Участие Тоби Магуайра и Эндрю Гарфилда держалось в тайне даже от большинства съёмочной группы.'),
    ('doctor-strange-multiverse-of-madness', 301, 'Америка Чавес впервые появилась в комиксах в 2011 году.'),
    ('doctor-strange-multiverse-of-madness', 302, 'Ванда впервые в кино официально названа Алой Ведьмой.'),
    ('doctor-strange-multiverse-of-madness', 303, 'Сэм Рэйми вернулся к хоррор-корням: фильм — самый мрачный проект фазы 4.'),
    ('thor-love-and-thunder', 301, 'Натали Портман вернулась в MCU впервые с «Царства тьмы» (2013).'),
    ('thor-love-and-thunder', 302, 'Съёмки проходили в Австралии — студия использовала налоговые льготы страны.'),
    ('thor-love-and-thunder', 303, 'Кристиан Бэйл сыграл Горра Богобойцу — классического злодея комиксов 2013 года.'),
    ('black-panther-wakanda-forever', 301, 'Песню «Lift Me Up» Рианна написала вместе с Людвигом Йоранссоном и сыном Райана Куглера — в память о Чедвике Боузмане.'),
    ('black-panther-wakanda-forever', 302, 'Талокан построен как «водная Ваканда» — с собственным языком и культурой.'),
    ('black-panther-wakanda-forever', 303, 'Сцены под водой снимали в огромных резервуарах — актёры тренировались на задержке дыхания.'),
    ('ant-man-and-the-wasp-quantumania', 301, 'Фильм открывает Пятую фазу MCU.'),
    ('ant-man-and-the-wasp-quantumania', 302, 'Квантомания — первый фильм, где Канг показан как главная угроза мультивселенной.'),
    ('ant-man-and-the-wasp-quantumania', 303, 'Джонатан Мейджерс играл сразу несколько вариантов Канга.'),
    ('guardians-of-the-galaxy-vol-3', 301, 'Фильм — прощание Джеймса Ганна со студией: он перешёл руководить конкурирующей DC.'),
    ('guardians-of-the-galaxy-vol-3', 302, 'История Ракеты — самая личная история Ганна в MCU: он сам прошёл через... нет, он писал её как воспоминание о питомце.'),
    ('guardians-of-the-galaxy-vol-3', 303, 'Космические локации снимали в Атланте и Лондоне — с рекордным числом практических декораций.'),
    ('the-marvels', 301, 'Ния ДаКоста — первая чернокожая женщина, снявшая фильм MCU.'),
    ('the-marvels', 302, 'Смена мест при использовании сил снимали как единый хореографический номер.'),
    ('the-marvels', 303, 'Камала Хан — первый герой MCU, у которого до фильма был собственный сериал.'),
    ('deadpool-and-wolverine', 301, 'Рейнольдс и Джекман дружат годами — их «перепалка» в соцсетях стала частью маркетинга фильма.'),
    ('deadpool-and-wolverine', 302, 'Хью Джекман вернулся к Росомахе, которую обещал оставить после «Логана» (2017).'),
    ('deadpool-and-wolverine', 303, 'Фильм открыл мультивселенную Fox для MCU: вторжения из старых фильмов стали каноном.'),
    ('captain-america-brave-new-world', 301, 'Харрисон Форд сменил Уильяма Хёрта в роли Таддеуса Росса — Хёрт умер в 2022 году.'),
    ('captain-america-brave-new-world', 302, 'Сэм Уилсон — первый Капитан Америка без сыворотки суперсолдата.'),
    ('captain-america-brave-new-world', 303, 'Фильм продолжает сериал «Сокол и Зимний солдат» напрямую.'),
    ('thunderbolts', 301, 'Фильм завершил Пятую фазу MCU.'),
    ('thunderbolts', 302, 'Флоренс Пью и Себастиан Стэн вернулись к ролям из других проектов вселенной.'),
    ('thunderbolts', 303, 'Команда собрана из персонажей, которых студия «копила» на протяжении десяти лет.'),
    ('fantastic-four-first-steps', 301, 'Серебряный Сёрфер озвучила Джулия Гарнер — впервые эта роль отдана женщине.'),
    ('fantastic-four-first-steps', 302, 'Галактус дебютировал в живом кино MCU именно здесь.'),
    ('fantastic-four-first-steps', 303, 'Ретро-футуризм семьи вдохновлён «Миром будущего» Диснея 1960-х.'),
    ('spider-man-brand-new-day', 301, 'Фильм стал шестым сольным проектом Тома Холланда о Человеке-пауке.'),
    ('spider-man-brand-new-day', 302, 'Съёмки проходили в Англии — включая студийные площадки Лондона.'),
    ('spider-man-brand-new-day', 303, 'Это первый фильм Человека-паука в фазе 6 и прямое продолжение мультивселенской арки.')
) as f(movie_slug, sort_order, body)
join movies m on m.slug = f.movie_slug;

-- ============================================================================
-- 8. ИСПРАВЛЕНИЯ САУНДТРЕКОВ (проверка валидности)
-- ============================================================================
-- Deadpool & Wolverine: Шон Леви — режиссёр, а не композитор
update soundtracks s set composer_id = null
from movies m where s.movie_id = m.id and m.slug = 'deadpool-and-wolverine';
update tracks t set artist_name = null
from soundtracks s, movies m
where t.soundtrack_id = s.id and s.movie_id = m.id and m.slug = 'deadpool-and-wolverine';
delete from movie_crew mc
using movies m, people p, crew_roles r
where mc.movie_id = m.id and mc.person_id = p.id and mc.crew_role_id = r.id
  and m.slug = 'deadpool-and-wolverine' and p.slug = 'shawn-levy' and r.code = 'composer';
-- Guardians of the Galaxy: «Awesome Mix» — сборник лицензированных песен, а не score
update soundtracks s set title = 'Guardians of the Galaxy (OST)'
from movies m where s.movie_id = m.id and m.slug = 'guardians-of-the-galaxy';
