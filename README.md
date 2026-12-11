# interstellar-charter

A learning project: an interstellar charter system built as a **modular monolith** with Spring Boot. It practices
the problems of charter transportation software (quoting, conflict-free booking, secure payments) and the path
from a monolith to services. Starship, pilot and planet data comes from the public [SWAPI](https://swapi.info) API.

> This is a learning project, not a production system.

## Current status (stage 1, in progress)

- [x] Spring Boot skeleton, PostgreSQL via Docker Compose, Flyway migrations
- [x] `catalog` module: idempotent SWAPI import, normalization of messy data, ship and pilot queries
- [x] Architecture test (Spring Modulith) that fails the build if a module uses another module's internal classes
- [ ] `fleet` module
- [ ] `quoting` module
- [ ] `booking` module (reservations, exclusion constraints, concurrency test)

## Running locally

Prerequisites: Java 21, Maven 3.9+ and Docker.

```powershell
# 1. Database
docker compose up -d

# 2. Application
mvn spring-boot:run

# 3. Import the SWAPI data
curl -X POST http://localhost:8080/api/admin/catalog/import
```

Then open Swagger UI at http://localhost:8080/swagger-ui.html and try:

- `GET /api/ships?minCapacity=100`
- `GET /api/ships/{id}`
- `GET /api/pilots?shipId={id}`

If port 5432 is already in use, pick another one: `$env:DB_PORT="5433"; docker compose up -d`, and start the
application with the same variable set.

### Running offline (local seed)

```powershell
./scripts/fetch-seed.ps1                       # Windows
# or: ./scripts/fetch-seed.sh                  # Linux and macOS
mvn spring-boot:run "-Dspring-boot.run.arguments=--swapi.source=seed"
```

### Tests

```powershell
mvn test
```

The integration tests use Testcontainers, so Docker must be running. They import synthetic data with the same
kind of mess as the SWAPI (`unknown`, `n/a`, numbers with commas) and check normalization and idempotency.

## Structure

```
src/main/java/dev/interstellar/
  InterstellarApplication.java
  catalog/                 Module public API (CatalogApi and the types it returns)
    internal/              Implementation: SWAPI client, importer, repository, controller
src/main/resources/db/migration/   Flyway migrations, one PostgreSQL schema per module
```

Modular monolith rule: a module can only use another module through its public API (the module's own package)
or through events. The `internal` package is private to the module, and `ModularityTests` verifies this on
every build.

## Design decisions

- **Anti-corruption layer:** only `catalog.internal` knows the SWAPI format. Values such as `unknown`, `n/a`
  and `1,000,000` are normalized on the way in. Ships without a valid passenger capacity get the status
  `REVISAR` (needs review) and cannot be booked.
- **Idempotent import:** an upsert by the source id lets the import run any number of times without
  duplicates, and the original JSON is kept in a `jsonb` column.
- **One schema per module, no foreign keys across schemas:** this makes it cheaper to extract a module later.
- **JDBC instead of JPA in the catalog:** it is read-mostly data plus a batch import, so there is no need for
  entity mapping. The booking module should use JPA because of optimistic locking.

## Roadmap

1. `fleet` and `quoting` modules, with business rules covered by unit tests.
2. `booking` module with exclusion constraints that prevent overlapping reservations for the same ship or
   pilot, plus a concurrency test.
3. Payments: provider interface, idempotency keys, signed webhooks, outbox pattern.
4. Extract the `notifications` module as the first separate service, consuming events from Kafka.
