-- ============================================================================
-- V13: удаляет людей, для которых не нашлось фото ни в одной статье
-- (Wikipedia/Commons) — решение пользователя: лучше убрать, чем показывать
-- заглушку «нет фото» или мусорное фото. Вместе с людьми удаляются их кредиты
-- (режиссёр/композитор) — имя композитора на карточках саундтреков выводилось
-- из связи и без неё карточка просто остаётся без строки «композитор».
--   henry-jackman  — композитор «Первого мстителя: Другая война» и «Civil War»;
--   julius-onah    — режиссёр «Captain America: Brave New World»;
--   joel-p-west    — композитор «Шан-Чи» (фото в статье отсутствует, Commons
--                    даёт только чужие фото — как у фолбэка с братьями Коэн).
-- Идемпотентно: удаляет по slug, если человек существует.
-- ============================================================================

delete from movie_crew
where person_id in (select id from people where slug in ('henry-jackman', 'julius-onah', 'joel-p-west'));

delete from person_images
where person_id in (select id from people where slug in ('henry-jackman', 'julius-onah', 'joel-p-west'));

-- композитор саундтреков — FK на человека
update soundtracks
set composer_id = null
where composer_id in (select id from people where slug in ('henry-jackman', 'julius-onah', 'joel-p-west'));

delete from people
where slug in ('henry-jackman', 'julius-onah', 'joel-p-west');
