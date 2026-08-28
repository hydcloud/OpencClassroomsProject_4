dockerfile.buider --------------------------------------------------

FROM eclipse-temurin:21-jdk AS builder

WORKDIR /app

COPY gradle/ gradle/
COPY gradlew .
COPY build.gradle .
COPY settings.gradle .
COPY src/ src/

RUN chmod +x gradlew \
&& ./gradlew clean bootWar

Commandes :
docker build -f dockerfile.builder -t workshop-organizer-builder-backend:latest .

dockerfile.runtime --------------------------------------------------

FROM eclipse-temurin:21-jre AS runtime

WORKDIR /app

COPY --from=workshop-organizer-builder-backend:latest \
/app/build/libs/workshop-organizer-*.war \
workshop-organizer-backend.war

CMD ["java", "-jar", "workshop-organizer-backend.war"]

Commandes :
docker build -f dockerfile.runtime -t workshop-organizer-runtime-backend:latest .

docker-compose.yml --------------------------------------------------

services:

app:
image: workshop-organizer-runtime-backend:latest
ports:
- "8080:8080"
environment:
SPRING_DATASOURCE_URL: "jdbc:postgresql://db:5432/workshopsdb"
SPRING_DATASOURCE_USERNAME: workshops_user
SPRING_DATASOURCE_PASSWORD: oc2024

    depends_on:
      db:
        condition: service_healthy

db:
image: postgres:13

    environment:
      POSTGRES_USER: workshops_user
      POSTGRES_PASSWORD: oc2024
      POSTGRES_DB: workshopsdb

    volumes:
      - postgres-data:/var/lib/postgresql/data

    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U workshops_user -d workshopsdb"]
      interval: 5s
      timeout: 5s
      retries: 5

volumes:
postgres-data:

Commandes :
docker compose up -d

