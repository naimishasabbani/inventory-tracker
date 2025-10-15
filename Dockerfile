# Use OpenJDK 17 as the base image
FROM openjdk:17-jdk-slim

# Set the working directory
WORKDIR /app

# Copy the JAR file to the container
COPY target/inventory-tracker-0.0.1-SNAPSHOT.jar /app/inventory-tracker.jar

# Expose port 8081
EXPOSE 8081

# Set the entrypoint to run the Java application
ENTRYPOINT ["java", "-jar", "inventory-tracker.jar"]