# Test Management Tool — Dependencies & runtime

This note summarizes what you need on your machine (or in Docker) to **build**, **run**, and **operate** the project. The Maven module lives under `test-management/`.

---

## Build-time (compile & package)

| Requirement | Version | Notes |
|---------------|---------|--------|
| **JDK** | 17+ | Matches `java.version` in `pom.xml`. |
| **Maven** | 3.9+ | Resolves all Java libraries from `pom.xml`; no separate Node frontend in this repo. |

Build:

```bash
cd test-management
mvn clean package -DskipTests
```

---

## Runtime (application process)

These services must be **reachable** from the app when using the default `application.properties`:

| Dependency | Role |
|------------|------|
| **PostgreSQL** | Primary database; Flyway runs migrations on startup (`spring.flyway.*`). |
| **Redis** | Used by Spring Data Redis (sessions/cache/rate-limit integration per configuration). Health can show **DOWN** if Redis is unavailable. |

Configure in `test-management/src/main/resources/application.properties`:

- `spring.datasource.url`, `username`, `password`
- `spring.data.redis.host`, `spring.data.redis.port`

---

## Major Java libraries (via Spring Boot / Maven)

Declared in `test-management/pom.xml` (high level):

- **Spring Boot 3.2** — Web, Data JPA, Security, Validation, Redis, Actuator  
- **PostgreSQL JDBC** driver  
- **Flyway** — database migrations  
- **JJWT** — JWT signing/validation  
- **SpringDoc OpenAPI** — Swagger UI (`/swagger-ui.html`)  
- **Apache POI** — Excel export  
- **iText 5** — PDF export  
- **Bucket4j** — rate limiting filter  
- **Lombok**, **MapStruct** — compile-time helpers  

Tests use **H2**, **spring-boot-starter-test**, **spring-security-test** (test scope).

---

## Optional / feature-specific

| Item | When needed |
|------|----------------|
| **Jira** (`app.jira.*` in `application.properties`) | Defect Jira sync and related APIs; placeholder values cause remote errors until configured. |
| **S3** (`app.storage.type=s3`) | Only if you switch file storage from local to S3. |

---

## Zip archive note

The bundled **`test-management-tool-full.zip`** is a **source + config** snapshot. It **excludes**:

- `test-management/target/` — rebuild with `mvn package`  
- `.git/` — Git history (clone the repo if you need branches/tags)

If you need a **fat JAR inside the zip**, run `mvn package` after unzip, then use `test-management/target/test-management-tool-1.0.0.jar` (or run `mvn spring-boot:run`).
