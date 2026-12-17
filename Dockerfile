FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

# Install security-library into the local Maven repo first
COPY security-library/pom.xml ./security-library/pom.xml
COPY security-library/src    ./security-library/src
RUN mvn -f security-library/pom.xml install -DskipTests -B -q

# Build the main application
COPY pom.xml .
RUN mvn dependency:go-offline -B -q
COPY src ./src
RUN mvn package -DskipTests -B -q

FROM eclipse-temurin:17-jre-alpine
# Pick up Alpine security fixes published since the base image was built
RUN apk upgrade --no-cache
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8130
ENTRYPOINT ["java", "-jar", "app.jar"]
