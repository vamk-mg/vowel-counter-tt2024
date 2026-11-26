# Use Java 27 runtime
FROM eclipse-temurin:27-jre

# Set working directory
WORKDIR /app

# Copy the Spring Boot executable JAR
COPY target/*.jar app.jar

# Expose application port
EXPOSE 8080

# Start Spring Boot application
ENTRYPOINT ["java", "-jar", "app.jar"]
