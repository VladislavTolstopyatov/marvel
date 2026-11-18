# Marvel Catalog — frontend

Vue 3 + Vite + Pinia + Vue Router.

## Запуск

```bash
cd frontend
npm install
npm run dev        # http://localhost:5173
```

Бекенд должен работать на http://localhost:8080 (см. README в корне).
В dev-режиме все запросы `/api/...` проксируются на бекенд автоматически.

## Вход

- Обычный пользователь: зарегистрируйтесь на `/register`.
- Администратор: `admin` / `admin` (создаётся автоматически при старте бекенда). Пароль меняется в Админке → Пользователи.

## Структура

- `src/api/` — axios-клиент и функции для всех эндпоинтов `/api/...`
- `src/stores/` — Pinia: авторизация (token/role) и справочники (фильмы/люди/персонажи для подстановки имён)
- `src/views/` — публичные страницы: хронология фильмов, персонажи + схема связей, саундтреки, факты
- `src/views/admin/` — админка: CRUD всех сущностей, загрузка картинок и аудио в MinIO
- `src/components/` — переиспользуемые DataTable / FormDialog / FileUpload / ImageManager / RelationsDiagram
