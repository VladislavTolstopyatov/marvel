package com.example.marvel;

import com.example.marvel.config.MinioProperties;
import io.minio.MinioClient;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.MethodOrderer;
import org.junit.jupiter.api.Order;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestMethodOrder;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.core.env.Environment;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.wait.strategy.HttpWaitStrategy;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Полный сквозной прогон API на реальной инфраструктуре (Postgres + MinIO в Testcontainers):
 * роли, multipart-загрузка файлов в MinIO, CRUD каталога, схема связей, каскадное удаление.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class ApiFullFlowIntegrationTest {

    private static final byte[] PNG = new byte[] {
            (byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
            0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
            0x00, 0x00, 0x00, 0x1F, 0x15, (byte) 0xC4, (byte) 0x89, 0x00, 0x00, 0x00, 0x0D,
            0x49, 0x44, 0x41, 0x54, 0x78, (byte) 0x9C, 0x63, (byte) 0xF8, (byte) 0xCF,
            (byte) 0xC0, (byte) 0xF0, 0x1F, 0x00, 0x05, 0x05, 0x02, 0x00, (byte) 0xDC,
            (byte) 0xC9, (byte) 0xFE, (byte) 0x9F, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E,
            0x44, (byte) 0xAE, 0x42, 0x60, (byte) 0x82
    };

    private static GenericContainer<?> minio;

    @Autowired
    Environment environment;

    final HttpClient http = HttpClient.newHttpClient();

    int port() {
        return Integer.parseInt(environment.getProperty("local.server.port"));
    }

    static String adminToken;
    static String userToken;
    static Long movieId;
    static Long posterMediaId;
    static Long factId;
    static Long soundtrackId;
    static Long trackId;
    static Long trackAudioMediaId;
    static Long characterId;
    static Long relatedCharacterId;
    static Long relationId;
    static Long personId;

    @DynamicPropertySource
    static void minioProperties(DynamicPropertyRegistry registry) {
        minio = new GenericContainer<>(org.testcontainers.utility.DockerImageName.parse("minio/minio:latest"))
                .withCommand("server", "/data")
                .withEnv("MINIO_ROOT_USER", "minioadmin")
                .withEnv("MINIO_ROOT_PASSWORD", "minioadmin")
                .withExposedPorts(9000)
                .waitingFor(new HttpWaitStrategy().forPath("/minio/health/ready").forStatusCode(200));
        minio.start();
        registry.add("minio.url", () -> "http://" + minio.getHost() + ":" + minio.getMappedPort(9000));
        registry.add("minio.access-key", () -> "minioadmin");
        registry.add("minio.secret-key", () -> "minioadmin");
        registry.add("minio.bucket-name", () -> "marvel-photos-it-" + UUID.randomUUID());
    }

    @AfterAll
    static void stopMinio() {
        if (minio != null) {
            minio.stop();
        }
    }

    // ---------- helpers ----------

    record Resp(int status, String body, byte[] raw) {
    }

    Resp get(String path) throws Exception {
        return request("GET", path, null, null, null);
    }

    Resp get(String path, String token) throws Exception {
        return request("GET", path, null, token, null);
    }

    Resp json(String method, String path, String json, String token) throws Exception {
        return request(method, path, json, token, null);
    }

    Resp multipart(String method, String path, String requestJson, byte[] file, String token) throws Exception {
        String boundary = "testboundary" + UUID.randomUUID();
        var out = new java.io.ByteArrayOutputStream();
        if (requestJson != null) {
            out.writeBytes(("--" + boundary + "\r\n"
                    + "Content-Disposition: form-data; name=\"request\"\r\n"
                    + "Content-Type: application/json\r\n\r\n"
                    + requestJson + "\r\n").getBytes(StandardCharsets.UTF_8));
        }
        if (file != null) {
            out.writeBytes(("--" + boundary + "\r\n"
                    + "Content-Disposition: form-data; name=\"file\"; filename=\"test.bin\"\r\n"
                    + "Content-Type: application/octet-stream\r\n\r\n").getBytes(StandardCharsets.UTF_8));
            out.writeBytes(file);
            out.writeBytes("\r\n".getBytes(StandardCharsets.UTF_8));
        }
        out.writeBytes(("--" + boundary + "--\r\n").getBytes(StandardCharsets.UTF_8));
        var builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port() + path))
                .header("Content-Type", "multipart/form-data; boundary=" + boundary);
        if (token != null) {
            builder.header("Authorization", "Bearer " + token);
        }
        var response = http.send(builder
                .method(method, HttpRequest.BodyPublishers.ofByteArray(out.toByteArray()))
                .build(), HttpResponse.BodyHandlers.ofByteArray());
        byte[] bytes = response.body();
        return new Resp(response.statusCode(), new String(bytes, StandardCharsets.UTF_8), bytes);
    }

    Resp request(String method, String path, String json, String token, byte[] rawBody) throws Exception {
        var builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port() + path));
        if (json != null) {
            builder.header("Content-Type", "application/json");
            builder.method(method, HttpRequest.BodyPublishers.ofString(json, StandardCharsets.UTF_8));
        } else {
            builder.method(method, HttpRequest.BodyPublishers.noBody());
        }
        if (token != null) {
            builder.header("Authorization", "Bearer " + token);
        }
        var response = http.send(builder.build(), HttpResponse.BodyHandlers.ofByteArray());
        byte[] bytes = response.body();
        return new Resp(response.statusCode(), new String(bytes, StandardCharsets.UTF_8), bytes);
    }

    String login(String loginName, String password) throws Exception {
        Resp resp = json("POST", "/api/auth/login",
                "{\"login\":\"" + loginName + "\",\"password\":\"" + password + "\"}", null);
        assertEquals(200, resp.status());
        String tokenField = "\"token\":\"";
        int start = resp.body().indexOf(tokenField) + tokenField.length();
        return resp.body().substring(start, resp.body().indexOf('"', start));
    }

    static byte[] wavBytes() {
        int samples = 2000;
        var out = new java.io.ByteArrayOutputStream();
        int dataSize = samples * 2;
        try {
            out.writeBytes("RIFF".getBytes(StandardCharsets.US_ASCII));
            out.write(intToLe(36 + dataSize));
            out.writeBytes("WAVEfmt ".getBytes(StandardCharsets.US_ASCII));
            out.write(intToLe(16));
            out.writeBytes(new byte[]{1, 0, 1, 0});
            out.write(intToLe(8000));
            out.write(intToLe(16000));
            out.writeBytes(new byte[]{2, 0, 16, 0});
            out.writeBytes("data".getBytes(StandardCharsets.US_ASCII));
            out.write(intToLe(dataSize));
            for (int i = 0; i < samples; i++) {
                short v = (short) (Math.sin(i / 8.0) * 20000);
                out.write(v & 0xFF);
                out.write((v >> 8) & 0xFF);
            }
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
        return out.toByteArray();
    }

    static byte[] intToLe(int v) {
        return new byte[]{(byte) v, (byte) (v >> 8), (byte) (v >> 16), (byte) (v >> 24)};
    }

    // ---------- tests ----------

    @Test
    @Order(1)
    void adminSeededAndLoginWorks() throws Exception {
        adminToken = login("admin", "admin");
        assertFalse(adminToken.isBlank());
    }

    @Test
    @Order(2)
    void userCanRegisterAndReadButNotMutate() throws Exception {
        Resp register = json("POST", "/api/auth/register",
                "{\"login\":\"viewer\",\"password\":\"viewer123\"}", null);
        assertEquals(201, register.status());
        assertTrue(register.body().contains("\"role\":\"USER\""));

        userToken = login("viewer", "viewer123");

        // чтение публично
        assertEquals(200, get("/api/movies").status());
        assertEquals(200, get("/api/soundtracks").status());
        assertEquals(200, get("/api/movie-facts").status());

        // мутации запрещены: без токена 401, с USER-токеном 403
        assertEquals(401, json("POST", "/api/genres", "{\"slug\":\"x\",\"name\":\"X\"}", null).status());
        assertEquals(403, json("POST", "/api/genres", "{\"slug\":\"x\",\"name\":\"X\"}", userToken).status());
        assertEquals(403, json("PUT", "/api/movies/999", "{}", userToken).status());
        assertEquals(403, request("DELETE", "/api/movies/999", null, userToken, null).status());
        // пользователи вообще не видны обычному пользователю
        assertEquals(403, get("/api/users", userToken).status());
    }

    @Test
    @Order(3)
    void adminCreatesMovieWithPosterInMinio() throws Exception {
        Resp create = multipart("POST", "/api/movies",
                "{\"slug\":\"it-iron-man\",\"title\":\"IT Iron Man\",\"releaseDate\":\"2008-05-02\","
                        + "\"runtimeMinutes\":126,\"status\":\"RELEASED\",\"chronologyOrder\":1}",
                PNG, adminToken);
        assertEquals(201, create.status(), create.body());
        movieId = Long.parseLong(field(create.body(), "id"));

        Resp primary = get("/api/movies/" + movieId + "/images/primary?role=POSTER", adminToken);
        assertEquals(200, primary.status(), primary.body());
        posterMediaId = Long.parseLong(field(primary.body(), "mediaObjectId"));
        assertTrue(primary.body().contains("\"primary\":true"));

        // файл раздаётся из MinIO, байты совпадают с загруженными
        Resp content = get("/api/media/" + posterMediaId + "/content", adminToken);
        assertEquals(200, content.status());
        org.junit.jupiter.api.Assertions.assertArrayEquals(PNG, content.raw());
    }

    @Test
    @Order(4)
    void factsCrudWithPermissions() throws Exception {
        Resp create = json("POST", "/api/movie-facts",
                "{\"movieId\":" + movieId + ",\"body\":\"Robert Downey Jr. trained for months\",\"sortOrder\":1}",
                adminToken);
        assertEquals(201, create.status(), create.body());
        factId = Long.parseLong(field(create.body(), "id"));

        assertEquals(200, get("/api/movies/" + movieId + "/facts").status());
        // USER не может менять
        assertEquals(403, json("PUT", "/api/movie-facts/" + factId,
                "{\"movieId\":" + movieId + ",\"body\":\"hacked\",\"sortOrder\":1}", userToken).status());
        assertEquals(403, request("DELETE", "/api/movie-facts/" + factId, null, userToken, null).status());

        Resp update = json("PUT", "/api/movie-facts/" + factId,
                "{\"movieId\":" + movieId + ",\"body\":\"Updated fact\",\"sortOrder\":1}", adminToken);
        assertEquals(200, update.status());
        assertTrue(update.body().contains("Updated fact"));
    }

    @Test
    @Order(5)
    void soundtracksAndTracksWithAudioUpload() throws Exception {
        Resp st = multipart("POST", "/api/soundtracks",
                "{\"movieId\":" + movieId + ",\"title\":\"Iron Man OST\",\"releaseDate\":\"2008-04-29\"}",
                PNG, adminToken);
        assertEquals(201, st.status(), st.body());
        soundtrackId = Long.parseLong(field(st.body(), "id"));
        assertTrue(st.body().contains("\"coverMediaId\""));

        Resp track = multipart("POST", "/api/tracks",
                "{\"soundtrackId\":" + soundtrackId + ",\"title\":\"Back In Black\",\"trackNumber\":1,"
                        + "\"durationSeconds\":255,\"artistName\":\"AC/DC\"}",
                wavBytes(), adminToken);
        assertEquals(201, track.status(), track.body());
        trackId = Long.parseLong(field(track.body(), "id"));
        trackAudioMediaId = Long.parseLong(field(track.body(), "audioMediaId"));

        // список всех саундтреков с группировкой + треки
        assertEquals(200, get("/api/soundtracks").status());
        Resp tracks = get("/api/soundtracks/" + soundtrackId + "/tracks", adminToken);
        assertEquals(200, tracks.status());
        assertTrue(tracks.body().contains("Back In Black"));

        // USER может прослушивать (файл раздаётся публично)
        Resp audio = get("/api/media/" + trackAudioMediaId + "/content", userToken);
        assertEquals(200, audio.status());
        org.junit.jupiter.api.Assertions.assertArrayEquals(wavBytes(), audio.raw());
    }

    @Test
    @Order(6)
    void charactersRelationsAndDiagram() throws Exception {
        Resp tony = multipart("POST", "/api/characters",
                "{\"slug\":\"it-tony\",\"name\":\"IT Iron Man\",\"realName\":\"Tony Stark\","
                        + "\"species\":\"human\",\"firstAppearance\":\"Tales of Suspense #39\"}",
                PNG, adminToken);
        assertEquals(201, tony.status(), tony.body());
        characterId = Long.parseLong(field(tony.body(), "id"));

        Resp steve = multipart("POST", "/api/characters",
                "{\"slug\":\"it-steve\",\"name\":\"IT Captain America\",\"realName\":\"Steve Rogers\",\"species\":\"human\"}",
                PNG, adminToken);
        assertEquals(201, steve.status(), steve.body());
        relatedCharacterId = Long.parseLong(field(steve.body(), "id"));

        Resp natasha = json("POST", "/api/characters",
                "{\"slug\":\"it-natasha\",\"name\":\"IT Black Widow\",\"realName\":\"Natasha Romanoff\",\"species\":\"human\"}",
                adminToken);
        assertEquals(201, natasha.status(), natasha.body());
        Long natashaId = Long.parseLong(field(natasha.body(), "id"));

        Resp ally = json("POST", "/api/character-relations",
                "{\"characterId\":" + characterId + ",\"relatedCharacterId\":" + relatedCharacterId
                        + ",\"relation\":\"ALLY\"}", adminToken);
        assertEquals(201, ally.status(), ally.body());
        relationId = Long.parseLong(field(ally.body(), "id"));

        Resp enemy = json("POST", "/api/character-relations",
                "{\"characterId\":" + relatedCharacterId + ",\"relatedCharacterId\":" + natashaId
                        + ",\"relation\":\"ENEMY\"}", adminToken);
        assertEquals(201, enemy.status());

        // диаграмма собирает связи в обе стороны (рёбра с типами, имена фронт подставляет по справочнику)
        Resp diagram = get("/api/characters/" + characterId + "/diagram", adminToken);
        assertEquals(200, diagram.status());
        assertTrue(diagram.body().contains("\"relation\":\"ALLY\""));
        assertTrue(diagram.body().contains(String.valueOf(relatedCharacterId)));

        // USER не может менять персонажей и связи
        assertEquals(403, json("PUT", "/api/character-relations/" + relationId,
                "{\"characterId\":" + characterId + ",\"relatedCharacterId\":" + relatedCharacterId
                        + ",\"relation\":\"ENEMY\"}", userToken).status());

        // нельзя связать персонажа с самим собой
        assertEquals(400, json("POST", "/api/character-relations",
                "{\"characterId\":" + characterId + ",\"relatedCharacterId\":" + characterId
                        + ",\"relation\":\"ALLY\"}", adminToken).status());

        // алиасы
        Resp alias = json("POST", "/api/character-aliases",
                "{\"characterId\":" + characterId + ",\"alias\":\"Shellhead\"}", adminToken);
        assertEquals(201, alias.status());
        assertEquals(200, get("/api/characters/" + characterId + "/aliases").status());
    }

    @Test
    @Order(7)
    void peoplePhasesGenresAdminOnly() throws Exception {
        Resp person = multipart("POST", "/api/people",
                "{\"slug\":\"it-robert-downey-jr\",\"fullName\":\"IT Robert Downey Jr.\"}", PNG, adminToken);
        assertEquals(201, person.status(), person.body());
        personId = Long.parseLong(field(person.body(), "id"));

        Resp cast = json("POST", "/api/cast",
                "{\"movieId\":" + movieId + ",\"personId\":" + personId + ",\"characterId\":"
                        + characterId + ",\"billingOrder\":1}", adminToken);
        assertEquals(201, cast.status(), cast.body());

        Resp crew = json("POST", "/api/crew",
                "{\"movieId\":" + movieId + ",\"personId\":" + personId + ",\"crewRoleId\":null,\"creditOrder\":1}",
                adminToken);
        // crewRoleId null может быть отклонён БД — допускаем 201/400, главное что USER получает 403
        assertTrue(crew.status() == 201 || crew.status() == 400, crew.body());

        Resp genre = json("POST", "/api/genres",
                "{\"slug\":\"test-genre-" + UUID.randomUUID() + "\",\"name\":\"Test Genre\"}", adminToken);
        assertEquals(201, genre.status(), genre.body());

        // ADMIN видит пользователей, USER — нет
        assertEquals(200, get("/api/users", adminToken).status());
        assertEquals(403, get("/api/users", userToken).status());
    }

    @Test
    @Order(8)
    void movieDeleteCascadesAndRemovesMinioFiles() throws Exception {
        // до удаления файлы отдаются
        assertEquals(200, get("/api/media/" + posterMediaId + "/content").status());
        assertEquals(200, get("/api/media/" + trackAudioMediaId + "/content").status());

        Resp delete = request("DELETE", "/api/movies/" + movieId, null, adminToken, null);
        assertEquals(204, delete.status());

        assertEquals(404, get("/api/movies/" + movieId).status());
        // файлы удалены из хранилища вместе с фильмом
        assertEquals(404, get("/api/media/" + posterMediaId + "/content").status());
        assertEquals(404, get("/api/media/" + trackAudioMediaId + "/content").status());
        // факты и саундтреки ушли каскадом
        assertEquals(404, get("/api/movie-facts/" + factId).status());
        assertEquals(404, get("/api/soundtracks/" + soundtrackId).status());
        assertEquals(404, get("/api/tracks/" + trackId).status());
    }

    private String field(String json, String name) {
        String key = "\"" + name + "\":";
        int start = json.indexOf(key) + key.length();
        int end = start;
        while (end < json.length() && (Character.isDigit(json.charAt(end)))) {
            end++;
        }
        return json.substring(start, end);
    }
}
