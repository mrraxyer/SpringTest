# syntax=docker/dockerfile:1

FROM maven:3.9.11-eclipse-temurin-21 AS build
WORKDIR /workspace

COPY pom.xml mvnw mvnw.cmd ./
COPY .mvn .mvn
RUN chmod +x mvnw && ./mvnw -q -DskipTests dependency:go-offline

COPY src src
RUN ./mvnw -q -DskipTests package

FROM eclipse-temurin:21-jre
WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends wget ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN addgroup --system spring && adduser --system --ingroup spring spring

COPY --from=build /workspace/target/*.jar /app/app.jar

ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"
ENV PORT=8080
ENV SPRING_DATASOURCE_URL="jdbc:postgresql://postgres:5432/hackbackend"
ENV SPRING_DATASOURCE_USERNAME="postgres"
ENV SPRING_DATASOURCE_PASSWORD="CHANGE_ME_DB_PASSWORD"
ENV SPRING_JPA_HIBERNATE_DDL_AUTO="update"
ENV SPRING_JPA_SHOW_SQL="false"
ENV APP_JWT_SECRET="CHANGE_ME_TO_A_LONG_RANDOM_SECRET_KEY_AT_LEAST_32_CHARS"
ENV APP_JWT_EXPIRATION_MS="86400000"

EXPOSE 8080
USER spring

ENTRYPOINT ["sh", "-c", "generated_any=0; if [ -z \"${APP_JWT_SECRET:-}\" ] || [ \"$APP_JWT_SECRET\" = \"CHANGE_ME_TO_A_LONG_RANDOM_SECRET_KEY_AT_LEAST_32_CHARS\" ]; then export APP_JWT_SECRET=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 64); generated_any=1; fi; if [ -z \"${SPRING_DATASOURCE_PASSWORD:-}\" ] || [ \"$SPRING_DATASOURCE_PASSWORD\" = \"CHANGE_ME_DB_PASSWORD\" ]; then export SPRING_DATASOURCE_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32); generated_any=1; fi; if [ \"$generated_any\" -eq 1 ]; then echo '=== GENERATED SECRETS (COPY TO DOKPLOY ENV VARS) ==='; echo \"APP_JWT_SECRET=$APP_JWT_SECRET\"; echo \"SPRING_DATASOURCE_PASSWORD=$SPRING_DATASOURCE_PASSWORD\"; echo 'Set these in Dokploy to keep values across redeploys.'; echo '===================================================='; fi; exec java $JAVA_OPTS -jar /app/app.jar"]
