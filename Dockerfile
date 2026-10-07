# Build stage
FROM maven:3.9.6-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# Deployment stage on Apache Tomcat 10.1 (Jakarta EE compatible)
FROM tomcat:10.1-jdk21-temurin
LABEL maintainer="FoodCart Team"

# Remove default Tomcat webapps
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy packaged WAR as ROOT.war so it serves directly from http://<host>:8080/
COPY --from=build /app/target/foodcart.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
