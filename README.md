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
* How to reproduce the measurements is described in [TESTING.md](TESTING.md); the JMeter,
  EnergiBridge and JMH runs are scripted in [scripts](scripts) (PowerShell, Windows). The raw results
  of both campaigns are in the [sse-reports](sse-reports) directory.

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
6. Run `./mvnw (or .\mvnw.cmd if you're on windows) clean package` and wait for maven to build;
7. Open and run configurationFiles/databaseInit.sql in MariaDB;
8. Run `java -jar target/greenbottle-0.0.1-SNAPSHOT.jar
   --spring.datasource.password="<password_database>"
   --spring.datasource.username="<username_database>"`;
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
