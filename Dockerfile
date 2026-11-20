# ---------- Сборка backend ----------
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

# сначала только pom.xml — слой с зависимостями кешируется
COPY pom.xml .
RUN mvn -q -DskipTests dependency:go-offline

COPY src ./src
RUN mvn -q -DskipTests package -Dmaven.repo.local=/root/.m2/repository

# ---------- Рантайм ----------
FROM eclipse-temurin:17-jre
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /app/target/marvel-0.0.1-SNAPSHOT.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
