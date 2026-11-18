# Marvel Catalog: фронтенд + роли + MinIO + реструктуризация

## Context
Бекенд (Spring Boot 4.1.2, Java 17, Postgres+Flyway) уже имеет полный CRUD REST API для каталога: фильмы (с хронологией), персонажи (со связями и `/diagram`), саундтреки/треки, факты съёмок, люди, фазы, жанры, media-объекты, пользователи. Не хватает: реальной авторизации (`permitAll`), реальной загрузки файлов в MinIO (сейчас `/api/media` — только метаданные), CORS, сид-админа. Нужно: вынести бек в `backend/`, создать `frontend/` (Vue 3) с публичной частью (4 раздела как на скринах: хронология фильмов, персонажи + схема связей, саундтреки, факты) и админкой (CRUD + загрузка/удаление файлов в MinIO). Дизайн — тёмная тема (чёрный фон, белый текст, красный акцент), без излишеств.

## 1. Реструктуризация: весь текущий бек → `backend/`
- `git mv src pom.xml mvnw mvnw.cmd .mvn compose.yaml db_schema.png HELP.md backend/`
- Корневой `.gitignore`: дополнить паттернами node (`node_modules/`, `dist/`); HELP.md удалить из игнора не нужно — просто перенести
- `compose.yaml` монтирует `./src/main/resources/...` — путь остаётся валидным, т.к. файл переезжает вместе с `src`
- Новый корневой `README.md`: как поднять всё (compose → mvnw → npm)

## 2. Бекенд: авторизация JWT + роли
- **pom.xml**: + `jjwt-api/impl/jackson 0.12.6`
- **`security/JwtService.java`** (новый): HS256, проперти `jwt.secret`, `jwt.ttl-hours`
- **`security/JwtAuthFilter.java`** (новый): Bearer-токен → загрузка юзера из `UserRepository` → Authentication с ROLE_USER/ROLE_ADMIN
- **`service/AuthService.java` + `handler/AuthHandler.java`** (новые):
  - `POST /api/auth/register` — публично, создаёт USER (BCrypt уже есть в `PasswordConfig`)
  - `POST /api/auth/login` → `{token, id, login, role}`
  - `GET /api/auth/me` — текущий пользователь
- **`config/SecurityConfig.java`** (переписать): CORS-бин (`http://localhost:5173`); правила: `GET /api/**` и auth-эндпоинты — публично; `/api/users/**` — целиком ADMIN; `POST/PUT/PATCH/DELETE /api/**` — ADMIN; Swagger публичен; `authenticationEntryPoint`/`accessDeniedHandler` → JSON `ApiError` (401/403); `UserDetailsService` на `UserRepository` вместо заглушки
- **application.properties**: `jwt.secret`, `jwt.ttl-hours`, лимиты multipart (50MB)
- Тест `AuthHandlerTest` по образцу `MovieHandlerTest` (@WebMvcTest + MockMvc)

## 3. Бекенд: MinIO — реальное хранение файлов
- **pom.xml**: + `io.minio:minio:8.5.x`
- **`config/MinioProperties.java` + `MinioConfig.java`** (новые): `@ConfigurationProperties("minio")` (url/access-key/secret-key/bucket-name уже в properties), бин `MinioClient`
- **`service/MediaStorageService.java`** (новый): `upload(MultipartFile)` → ключ-uuid, putObject в бакет, метаданные (mime, размер; width/height через ImageIO для картинок best-effort); `content(id)` → поток байтов; `delete` → removeObject
- **`handler/MediaObjectHandler.java`** (дополнить):
  - `POST /api/media/upload` (multipart `file`, ADMIN) → `MediaObjectResponse` — реальная загрузка в MinIO + запись метаданных
  - `GET /api/media/{id}/content` — публичная раздача байтов с корректным Content-Type (картинки для карточек, аудио для плеера)
  - `DELETE /api/media/{id}` — удаляет и объект из MinIO, и запись
- **compose.yaml**: + сервис `minio` (9000 API / 9001 консоль, minioadmin/minioadmin) + one-shot `minio/mc` создание бакета `marvel-photos`
- **`V4__seed_admin.sql`**: пользователь `admin` / пароль `admin` (BCrypt-хеш сгенерирую при реализации)
- Удобные эндпоинты для страниц-разделов: `GET /api/soundtracks` (все) и `GET /api/movie-facts` (все) — сейчас есть только get по movieId

## 4. Фронтенд: `frontend/` (Vue 3 + Vite + Pinia + Vue Router + axios)
- Скелет Vite; `vite.config.js`: прокси `/api` → `http://localhost:8080` в dev
- **API-слой** `src/api/`: `client.js` (axios: подстановка Bearer из стора, на 401 → logout+редирект) + модули по ресурсам (movies, characters, relations, soundtracks, tracks, facts, media(+upload), people, phases, genres, crewRoles, cast, crew, aliases, images, users, auth)
- **`stores/auth.js`** (Pinia): token + user в localStorage, login/register/logout
- **Router** с guard: `/admin/**` → роль ADMIN; `/login`,`/register` — редирект если уже вошёл
- Тёмная тема одним глобальным CSS (чёрный фон, белый текст, красный акцент #e23636)
- **Публичные страницы**:
  - `/` Home — 4 карточки-раздела (как на скринах): Хронология, Персонажи, Саундтреки, Факты
  - `/movies` — переключатель «по дате выхода / по хронологии» (`/api/movies` vs `/api/movies/chronology`), постер из primary-картинки, бейдж фазы, год, номер в хронологии
  - `/movies/:slug` — карточка: метаданные, синопсис, трейлер (ссылка/embed), факты, каст/крю, саундтреки с треками (`<audio>` c `/api/media/{id}/content`), галерея
  - `/characters` — поиск + сетка карточек с портретом
  - `/characters/:slug` — био, алиасы, появления в фильмах, **SVG-схема связей** (радиальный граф по `/api/characters/{id}/diagram`, цвет линии по типу ALLY/ENEMY/FAMILY/ROMANTIC/MENTOR, без внешних либ)
  - `/soundtracks` — сгруппировано по фильмам, обложка + треклист с плеером
  - `/facts` — по фильмам
  - `/login`, `/register`
- **Админка `/admin`** (сайдбар, только для ADMIN):
  - Фильмы: таблица CRUD + под-разделы: картинки (upload→attach с ролью POSTER/BACKDROP/STILL/LOGO), факты, саундтреки (upload обложки) + треки (upload аудио), каст/крю
  - Персонажи: CRUD + картинки, алиасы, связи
  - Люди (+портреты), Фазы, Жанры, Роли крю — простые справочные таблицы
  - Пользователи: CRUD + смена роли/пароля
  - Медиа: список, удаление
  - Переиспользуемые компоненты: `DataTable` (конфиг колонок), `FormDialog` (конфиг полей: text/number/date/select/checkbox/textarea), `FileUpload` (загружает файл → возвращает mediaId)
- `frontend/README.md`: npm i / npm run dev

## 5. Верификация
1. `cd backend && docker compose up -d` (db + minio) → `./mvnw spring-boot:run`
2. `cd frontend && npm install && npm run dev`
3. Браузерная проверка (skill web-gui-tester): публичные разделы; вход `admin/admin`; в админке — создание фильма, загрузка постера и аудиотрека, факт, саундтрек; проверка отображения на публичных страницах (постер, плеер, схема связей); регистрация обычного юзера и проверка что мутации ему недоступны (403, кнопки скрыты)
4. `./mvnw test` — существующие + новые тесты

## Ключевые файлы
- Бек: `../../pom.xml`, `../../src`, `.../security/*` (новые), `.../handler/AuthHandler.java`, `.../handler/MediaObjectHandler.java`, `.../service/MediaStorageService.java`, `.../config/MinioConfig.java`, `../../src`, `../../src`, `../../compose.yaml`
- Фронт: `frontend/vite.config.js`, `frontend/src/api/client.js`, `frontend/src/stores/auth.js`, `frontend/src/router/index.js`, `frontend/src/views/*` (Home, Movies, MovieDetail, Characters, CharacterDetail, Soundtracks, Facts, Login, Register, admin/*), `frontend/src/components/{DataTable,FormDialog,FileUpload,RelationsDiagram}.vue`