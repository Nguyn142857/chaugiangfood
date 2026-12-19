# syntax=docker/dockerfile:1
# Backend Spring Boot (Java 25). Build: docker compose build backend

# ---------- Giai đoạn 1: build file JAR ----------
FROM eclipse-temurin:25-jdk AS build
WORKDIR /workspace

# Tải thư viện Maven trước (được cache, chỉ tải lại khi pom.xml đổi)
COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN chmod +x mvnw && ./mvnw -B -q dependency:go-offline

COPY src src
# Test chạy trong CI (GitHub Actions) vì cần MySQL; ở đây chỉ đóng gói
RUN ./mvnw -B -q package -DskipTests \
    && cp target/*.jar app.jar

# ---------- Giai đoạn 2: image chạy, chỉ có JRE ----------
FROM eclipse-temurin:25-jre
WORKDIR /app

# Chạy bằng user thường, không dùng root
RUN groupadd --system --gid 10001 app \
    && useradd --system --uid 10001 --gid app --no-create-home app \
    && mkdir -p /data/uploads /data/cvs \
    && chown -R app:app /data

COPY --from=build /workspace/app.jar app.jar
USER app

ENV TZ=Asia/Ho_Chi_Minh \
    JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75 -XX:+ExitOnOutOfMemoryError"

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
