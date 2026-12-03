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


# Sustainable Software Engineer

## Overview

This repository contains the **GreenBottle** web application, developed by students of the *Software
Engineering* and *Software Project Management* courses.

For the **Sustainable Software Engineering (SSE)** course, the application was evaluated and improved
along three dimensions: **environmental**, **technical** and **performance** sustainability. The
study follows the protocol of the course laboratories: static analysis with Creedengo, energy
measurement with EnergiBridge, workload generation with JMeter, microbenchmarks with JMH, license
compliance with FOSSA and community-smell detection with GUIDO.

Two versions of the same application were measured, on two dedicated branches:

| Branch | Role |
| --- | --- |
| `sse-baseline` | version before the sustainability evaluations |
| `sse-improvements` | version where the sustainability enhancements were applied |
| `main` | main development branch |

Raw results of both campaigns are versioned under [sse-reports](sse-reports):

```
sse-reports/
   ├─ baseline/            # campaign before the improvements
   └─ sse-improvements/    # campaign after the improvements
```

Both [sse-reports/baseline](sse-reports/baseline) and
[sse-reports/sse-improvements](sse-reports/sse-improvements) contain the JMeter dashboards, the
EnergiBridge CSVs, the JMH output and the screenshots of the analysis tools. The exact procedure
to reproduce every measurement is documented in [TESTING.md](TESTING.md).

## Sustainability tools

As part of the SSE course activities, the application was evaluated using the tools presented during the
laboratory sessions. Each tool addresses a different dimension of software sustainability.

### Creedengo (SonarQube plugin)

Creedengo is a static analysis tool that detects **energy-inefficient Java code patterns**: variable
mutability, inefficient loops, unnecessary object allocations and suboptimal data structures. It runs
inside a local SonarQube instance through the `sonar-maven-plugin` already configured in `pom.xml`.

The baseline scan reported 331 *Variable can be made const*, 4 *Avoid Spring repository call* and
1 *Use `orElseGet` instead of `orElse`*; after the refactoring the project reports **No Issues**.
The quality gate still fails on *new code coverage* (2.8% on 759 new lines), not on open issues.

### EnergiBridge

EnergiBridge is a cross-platform **energy measurement tool** that samples the power consumption of
the whole machine and writes it to CSV. It evaluates:

* CPU energy usage
* power consumption fluctuations
* resource utilization under controlled workloads
* memory usage patterns

Each measurement consists of **one minute of idle** followed by **five runs of 60 s** of the JMeter
load profile, with application, database and load generator on the same machine (AMD Ryzen 7 7800X3D,
Windows 11). Energy is the difference of `CPU_ENERGY` between the first and the last row of each CSV;
idle power is 26.38 W → 25.98 W and total energy 23,118 J → 24,993 J (+8.1% at fixed duration).
Since the optimized version serves 4.85× more requests, the meaningful comparison is per request:
21.8 mJ → 5.1 mJ (≈ −76%).

### JMeter

JMeter performs **performance and workload evaluation** of the application:

* response times
* throughput
* stability under load
* resource usage under stress

The four plans in [jmeter](jmeter) cover the categories introduced in the course:

| Profile | Plan | Threads | Ramp-up | Duration |
| --- | --- | --- | --- | --- |
| Load | `load_testing_2.jmx` | 50 | 5 s | 2 min |
| Soak | `soak_testing_2.jmx` | 20 | 20 s | 10 min |
| Spike | `spike_testing_2.jmx` | 150 | 1 s | 30 s |
| Stress | `stress_testing_2.jmx` | 200 | 10 s | 1 min |

Each iteration issues five requests (home, catalogue, filtered catalogue, product page, product
image), and every sampler asserts HTTP 200; the stress profile also asserts a maximum catalogue
response time. The load campaign measured 23.44 ms mean, 44 ms p99 and 2,085 req/s in the baseline,
against 4.78 ms, 16 ms and 10,119 req/s after the improvements, with zero errors in every run.
The `.jtl` files are not versioned (they weigh from 10 to 700 MB): only the HTML dashboards,
`statistics.json` and `metadata.txt` are committed.

### JMH

JMH (Java Microbenchmark Harness) analyzes **micro-level performance** of isolated
components: utility functions, business logic routines and computation-heavy operations. The
benchmarks live in [src/benchmarks/java](src/benchmarks/java) and are compiled and shaded only
under the `benchmarks` Maven profile, so the default build and CI never see them.

### FOSSA (license compliance and open-source governance)

FOSSA scans the repository to ensure **license compliance**, detect dependency
conflicts and verify compatibility with the project license (MIT). It statically analyzes all
direct and transitive dependencies and produces:

* a complete **dependency inventory**
* license compatibility checks
* identification of potentially **legally risky libraries**

In this project FOSSA was used to validate that all dependencies comply with MIT, to detect flagged
or ambiguous licenses early and to avoid compliance debt. The baseline scan reported 3 flagged and
1 denied license; after the update all checks pass. Configuration lives in `.fossa.yml`; the
report screenshots are in [sse-reports/baseline/fossa](sse-reports/baseline/fossa) and
[sse-reports/sse-improvements/fossa](sse-reports/sse-improvements/fossa).

### GUIDO (community smell detection)

GUIDO is an academic tool developed at the University of Salerno to identify **community smells**:
undesirable collaboration or communication patterns that lead to social and organizational debt.
It works as an interactive chatbot that:

1. collects information on team structure and collaboration habits;
2. computes metrics such as **Dispersion Value**, communication redundancy and cross-team connectivity;
3. detects communication patterns;
4. suggests refactoring strategies for healthier, more sustainable teamwork.

### Website Carbon, EcoIndex and GreenIT

Three tools analyze the **pages** of the application, served through a Cloudflare tunnel at
`https://greenbottle.online`: Website Carbon reports the rating and the grams of CO₂ per visit,
EcoIndex the score out of 100 with page weight and DOM size, GreenIT the score and the action
priorities per page. Results: Website Carbon B (0.14 g CO₂) → A+ (<0.01 g), EcoIndex 84 → 91 and
GreenIT 63 → 72.

## Sustainability results

| Dimension | Baseline | Improvements |
| --- | --- | --- |
| Energy for the five runs | 23,118 J | 24,993 J |
| Energy per request | 21.8 mJ | 5.1 mJ (≈ −76%) |
| Mean / p99 response time | 23.44 / 44 ms | 4.78 / 16 ms |
| Throughput | 2,085 req/s | 10,119 req/s |
| Creedengo issues | 336 | 0 |
| Website Carbon | B, 0.14 g CO₂ | A+, <0.01 g CO₂ |
| EcoIndex | 84 | 91 |
| GreenIT | 63 | 72 |
| FOSSA | 3 flagged, 1 denied | all checks passed |


# Software Engineer (old)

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

* Project's javadoc can be found in [docs](docs) directory and at the following
  link: [Javadoc Link](https://losor2002.github.io/GreenBottle/).
* Process documentation can be found in [projectDocs](projectDocs) directory.
* How to reproduce the measurements is described in [TESTING.md](TESTING.md); the JMeter,
  EnergiBridge and JMH runs are scripted in [scripts](scripts) (PowerShell, Windows). The raw results
  of both campaigns are in the [sse-reports](sse-reports) directory.

# Technical information

In this section we introduce technical information and installing guides!

## Installing and running the project

Follow these steps:

1. Install Java SE 21 and Docker with Compose;
2. Clone this repo and go into the GreenBottle directory;
3. Copy `.env.example` to `.env` and fill in `MYSQL_ROOT_PASSWORD` and
   `SPRING_DATASOURCE_PASSWORD` (same value: the application connects with it) and
   `GREENBOTTLE_SECURITY_ENCRYPTION_KEY` (16, 24 or 32 characters, e.g. `openssl rand -hex 16`).
   `.env` is gitignored and is loaded automatically both by Spring Boot and by Docker Compose;
   an exported `GREENBOTTLE_SECURITY_ENCRYPTION_KEY` variable takes precedence over it. Without
   the encryption key the application refuses to start;
4. Start the database (MariaDB 11.4). On the first start the container runs
   `configurationFiles/databaseInit.sql` and `configurationFiles/databasePopulator.sql` in
   [configurationFiles](configurationFiles), so the `greenbottledb` schema is created and populated
   automatically:

   ```bash
   docker compose up -d mariadb
   docker compose ps   # wait for "healthy"
   ```

5. Build the application (`./mvnw` on Linux/macOS, `.\\mvnw.cmd` on Windows):

   ```bash
   ./mvnw clean package -DskipTests
   ```

   The build must end with `BUILD SUCCESS` and produce
   `target/greenbottle-0.0.1-SNAPSHOT.jar`.

6. Run it; the datasource is read from `.env` and can be overridden on the command line:

   ```bash
   java -jar target/greenbottle-0.0.1-SNAPSHOT.jar
   ```

7. Open your browser at `localhost:8080`.

With Docker Compose, copy `.env.example` to `.env`, fill in the values and run
`docker compose up -d --build app` (the `cloudflared` tunnel service needs
`CLOUDFLARE_TUNNEL_TOKEN` and is not required to run the application locally).

## Running Benchmarks

The full measurement procedure (JMeter load/soak/spike/stress, EnergiBridge energy runs, JMH
microbenchmarks and where the results go) is documented in [TESTING.md](TESTING.md).

> ./mvnw.cmd clean package -Pbenchmarks -DskipTests
>
> java "-Djmh.ignoreLock=true" -jar target/greenbottle-0.0.1-SNAPSHOT-benchmarks.jar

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
