# GreenBottle
[![FOSSA Status](https://app.fossa.com/api/projects/git%2Bgithub.com%2FGiuseppePastena23%2FGreenBottle.svg?type=shield)](https://app.fossa.com/projects/git%2Bgithub.com%2FGiuseppePastena23%2FGreenBottle?ref=badge_shield)

<p align = "center">
  <img src = "https://github.com/losor2002/GreenBottle/blob/master/src/main/resources/static/img/Logo.png" width="256" height="256">
</p>

<p align = "center">
  Spring Boot Web App to sell drinks in glass bottles and recycling glass bottles.
  <br>
  A project for
  Software Engineering and Software Project Management 
  <br>
  courses of Computer Science at University of Salerno.
</p>

# Project description and introduction

In this section we introduce context information for the project.

## Introduction

Spring Boot Web App to sell drinks in glass bottles and recycling glass bottles. Produced for the Software Engineering and Software Project Management
courses of Computer Science at University of Salerno.

## Authors

* **Lorenzo Sorrentino**             - *Project Manager*   - [losor2002](https://github.com/losor2002)
* **Francesco Maria Puca**           - *Project Manager*   - [FraPCA](https://github.com/FraPCA)
* **Michael Marino**                 - *Developer*         - [Miky1071](https://github.com/Miky1071)
* **Giovanni Ruocco**                - *Developer*         - [GiRuni](https://github.com/GiRuni)
* **Pasquale Muraca**                - *Developer*         - [PasqualeMuraca](https://github.com/PasqualeMuraca)
* **Pietro D'Antuono**               - *Developer*         - [PDant17](https://github.com/PDant17)
* **Stefano Cozzolino**              - *Developer*         - [Ser1zard](https://github.com/Ser1zard)
* **Fabio Catello Ponticelli**       - *Developer*         - [Boh0263](https://github.com/Boh0263)
* **Giuseppe Pastena**               - *Developer*         - [GiuseppePastena23](https://github.com/GiuseppePastena23)
* **Salvatore Conte**                - *Developer*         - [DeusTuberosa](https://github.com/DeusTuberosa)

## Documentation

* Project's javadoc can be found in *docs* directory and at the following
  link: [Javadoc Link](https://losor2002.github.io/GreenBottle/).
* Process documentation can be found in *projectDocs*  directory.
* How to reproduce the measurements is described in [TESTING.md](TESTING.md); the raw results of
  both campaigns are in the [sse-reports](sse-reports) directory, summarised in
  *Measurement results* below.

# Technical information

In this section we introduce technical information and installing guides!

## Installing and running the project

Follow these steps:

1. Download and start MariaDB;
2. Download Java SE 21;
3. Clone this repo;
4. Go into GreenBottle directory;
5. Copy `.env.example` to `.env` and fill in `GREENBOTTLE_SECURITY_ENCRYPTION_KEY`
   (16, 24 or 32 characters, e.g. `openssl rand -hex 16`). `.env` is gitignored and is
   loaded automatically both by Spring Boot and by Docker Compose; an exported
   `GREENBOTTLE_SECURITY_ENCRYPTION_KEY` variable takes precedence over it.
   Without the key the application refuses to start;
6. Run `./mwnw (or .\mvnw.cmd if you're on windows) clean package` and wait for maven to build;
7. Open and run configurationFiles/databaseInit.sql in MariaDB;
8. Run `java -jar target/GreenBottle-1.0.jar –spring.datasource.password="<password_database>"
   –spring.datasource.username="<username_database>"`;
9. Optionally, you can run configurationFiles/databasePopulator.sql to populate the Database with default entities;
10. Open your browser at `localhost:8080`.

With Docker Compose, copy `.env.example` to `.env`, fill in the values and run
`docker compose up -d --build`.

## Running Benchmarks

The full measurement procedure (JMeter load/soak/spike/stress, EnergiBridge energy runs, JMH
microbenchmarks and where the results go) is documented in [TESTING.md](TESTING.md).

> ./mvnw.cmd clean package -Pbenchmarks -DskipTests
>
> java "-Djmh.ignoreLock=true" -jar target/greenbottle-0.0.1-SNAPSHOT-benchmarks.jar

## Measurement results

Two campaigns were measured on the same machine (AMD Ryzen 7 7800X3D, JDK 21, database in Docker):
`baseline` at commit `3b7cce4` and `sse-improvements` at commit `4a4b442`. Raw data, dashboards and
screenshots are in [sse-reports](sse-reports); every JMeter run reported zero errors.

### Load tests (JMeter)

| Scenario | Throughput | Mean response time | p99 |
| --- | --- | --- | --- |
| Load (50 threads, 2 min) | 2,085 → 10,119 req/s (+385%) | 23.4 → 4.8 ms (−79.6%) | 44 → 16 ms |
| Soak (20 threads, 10 min) | 2,091 → 10,051 req/s (+381%) | 9.4 → 1.9 ms (−79.6%) | 20 → 7 ms |
| Spike (150 threads, 30 s) | 2,062 → 9,807 req/s (+376%) | 72.3 → 15.0 ms (−79.3%) | 175 → 66 ms |
| Stress (200 threads, 1 min) | 1,769 → 8,596 req/s (+386%) | 103.8 → 21.3 ms (−79.5%) | 230 → 94 ms |

Per endpoint in the load scenario (mean): `/productImg` 24.8 → 0.3 ms, `/catalogo` 33.6 → 11.2 ms,
`/catalogo` filtered 33.5 → 7.2 ms, `/prodotto` 25.0 → 4.9 ms.

### Energy (EnergiBridge)

| | baseline | sse-improvements |
| --- | --- | --- |
| Energy per run (mean of 5) | 4,623.6 J | 4,998.6 J (+8.1%) |
| Idle | 1,569.1 J (26.4 W) | 1,550.5 J (26.0 W) |

The energy runs are 60 s of the same load plan. At the throughput measured in the load scenario
(about 4.9x), the energy per request would fall by roughly 80%. That figure is an estimate: the
`.jtl` files are not versioned, so the requests served during the energy runs are not stored in the
repository.

### Microbenchmarks (JMH, 43 cases per campaign)

| Benchmark | baseline | sse-improvements |
| --- | --- | --- |
| Insert transient compositions (N=1000) | 1,602 µs | 25.9 µs (−98.4%) |
| `Prodotto.hashCode` | 24.8 ns | 0.8 ns (−96.9%) |
| `Prodotto.equals` | 46.6 ns | 1.1 ns (−97.7%) |
| `HashMap` lookup by `Prodotto` key | 55.0 ns | 3.2 ns (−94.1%) |
| Order wrapper (N=1000) | 32.6 µs | 18.3 µs (−43.7%) |
| Session cart resolution (N=1000) | 39.6 µs | 32.7 µs (−17.4%) |
| AES-GCM encrypt (8 bytes) | 0.76 µs | 2.96 µs (+290%, random IV) |

Benchmarks the optimizations did not target move by less than about 10%; the AES-GCM cost is a
deliberate security change (random IV per encryption), not a regression of the hashing work.

### Analysis tools

| Tool | baseline | sse-improvements |
| --- | --- | --- |
| Creedengo (SonarQube) | 331 / 4 / 1 issues on the three rules shown in the screenshots | 0 issues, 0 accepted |
| EcoIndex | 1.646 MB page, 57 DOM elements, 16 requests | 0.123 MB (−92.5%), 62 elements, 16 requests |
| GreenIT | `/catalogo` EcoIndex B, page 455.8 kB | `/catalogo` EcoIndex A, page 121 kB |
| Website Carbon | rating B, 0.14 g CO₂ per view, cleaner than 66% of pages | rating A+, < 0.01 g, cleaner than 99% |
| Fossa | 4 issues (3 flagged licenses, 1 denied), license scan failing | 0 issues, all checks passed |

Guido analyses the team's dynamics rather than the code, so it has no before/after metric: its
screenshots are in `sse-reports/*/guido/`.

Creedengo's quality gate still reports *Failed* for a new-code condition (coverage on new code is
2.8%), not because of open issues.

## Built With

* [Java](https://jdk.java.net/21/) - The programming language used for the back-end development.
* [Spring Framework](https://spring.io/) - The java framework used to develop (Spring Web and Spring Data JPA).
* [Maven](https://maven.apache.org/) - Dependency Management.
* [HTML5](https://www.w3schools.com/html/default.asp) - The programming language used for the front-end development.
* [Bootstrap](https://getboostrap.com/) - Front-end framework.
* [Thymeleaf](https://www.thymeleaf.org/) - Java template to render static pages into dynamic.

# Contributors

<a href="https://github.com/losor2002/GreenBottle/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=losor2002/GreenBottle" />
</a>

Made with [contrib.rocks](https://contrib.rocks).


## License
[![FOSSA Status](https://app.fossa.com/api/projects/git%2Bgithub.com%2FGiuseppePastena23%2FGreenBottle.svg?type=large)](https://app.fossa.com/projects/git%2Bgithub.com%2FGiuseppePastena23%2FGreenBottle?ref=badge_large)
