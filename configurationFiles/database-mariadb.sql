-- MariaDB: su MySQL Hibernate emulava le sequenze con tabelle `<tabella>_seq`.
-- Su MariaDB usa sequenze reali con lo stesso nome, quindi le tabelle vanno rimosse.
-- Lo START WITH riprende dopo l'ID massimo già presente nei dati del dump.
USE `greenbottledb`;

DROP TABLE IF EXISTS `abbonamento_seq`;
CREATE SEQUENCE IF NOT EXISTS `abbonamento_seq` START WITH 7 INCREMENT BY 50;

DROP TABLE IF EXISTS `categoria_seq`;
CREATE SEQUENCE IF NOT EXISTS `categoria_seq` START WITH 4 INCREMENT BY 50;

DROP TABLE IF EXISTS `composizione_seq`;
CREATE SEQUENCE IF NOT EXISTS `composizione_seq` START WITH 1 INCREMENT BY 50;

DROP TABLE IF EXISTS `corriere_seq`;
CREATE SEQUENCE IF NOT EXISTS `corriere_seq` START WITH 1 INCREMENT BY 50;

DROP TABLE IF EXISTS `disposizione_seq`;
CREATE SEQUENCE IF NOT EXISTS `disposizione_seq` START WITH 7 INCREMENT BY 50;

DROP TABLE IF EXISTS `indirizzo_seq`;
CREATE SEQUENCE IF NOT EXISTS `indirizzo_seq` START WITH 2 INCREMENT BY 50;

DROP TABLE IF EXISTS `ordine_seq`;
CREATE SEQUENCE IF NOT EXISTS `ordine_seq` START WITH 1 INCREMENT BY 50;

DROP TABLE IF EXISTS `recensione_seq`;
CREATE SEQUENCE IF NOT EXISTS `recensione_seq` START WITH 1 INCREMENT BY 50;
