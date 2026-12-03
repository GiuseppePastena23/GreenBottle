# Come riprodurre le misure

Questa guida spiega come rilanciare le misure registrate in `sse-reports/`: test automatici, JMH,
JMeter ed EnergiBridge. Non ripete il racconto della campagna (metodo, discussione e limiti): serve a
chi deve rifare le prove e confrontarle con i risultati versionati.

Le due campagne corrispondono a due versioni del codice: la baseline è la versione precedente agli
interventi di sostenibilità, la versione ottimizzata quella che li contiene. Per rimisurare una
campagna va ricostruita l'applicazione in quello stato: piani di test e dati sono gli stessi.

> La campagna registrata è stata eseguita **a mano**, run per run, e i `metadata.txt` sono stati
> compilati leggendo i JTL e le proprietà dei piani. Gli script in `scripts/` raccolgono gli stessi
> comandi per ripetere la campagna: i comandi qui sotto sono quelli realmente usati, gli script li
> automatizzano.

## 1. Prerequisiti

| Strumento | Versione | Note |
| --- | --- | --- |
| JDK | 21 | l'applicazione gira su JDK 21; il wrapper Maven è nel repository |
| Docker + Compose | — | solo per il container del database (`mariadb:11.4`) |
| JMeter | 5.6.3 | non è nel repository, va installato a parte |
| EnergiBridge | 0.0.7 | eseguibile esterno per Windows, non versionato |

> La campagna registrata è stata misurata con **MySQL 8.4** in Docker, come riportano i
> `metadata.txt`; il repository è passato a `mariadb:11.4` dopo le misure, quindi chi rimisura oggi
> usa un database diverso da quello dei risultati versionati.

Su Windows i comandi Maven usano `./mvnw.cmd`; su Linux/macOS `./mvnw`.

### Script

I comandi delle sezioni 5, 6 e 7 sono raccolti in tre script PowerShell per Windows, in `scripts/`:

| Script | Cosa automatizza | Esempio |
| --- | --- | --- |
| `run_jmeter.ps1` | uno scenario JMeter con dashboard HTML e JTL fuori dal versionamento | `.\scripts\run_jmeter.ps1 -Scenario load_test -Campaign baseline` |
| `measure_energy.ps1` | misura di riposo + 5 run: EnergiBridge con margine, poi JMeter per 60 s | `.\scripts\measure_energy.ps1 -Campaign baseline` |
| `run_jmh.ps1` | build con `-Pbenchmarks` e sessione JMH completa in `raw_output.txt` | `.\scripts\run_jmh.ps1` |

Gli script non contengono percorsi assoluti: leggono `JMETER_HOME` (che deve contenere `bin\jmeter.bat`)
e `ENERGIBRIDGE` (percorso di `energibridge.exe`), oppure accettano `-Jmeter` e `-EnergiBridge`. Ogni
script ha `-DryRun`, che stampa i comandi senza eseguirli. La campagna registrata è stata eseguita a
mano con i comandi delle sezioni 5–7; gli script li riproducono, non li sostituiscono nella storia
delle misure.

## 2. Preparare l'ambiente

1. Copiare `.env.example` in `.env` e impostare `GREENBOTTLE_SECURITY_ENCRYPTION_KEY` con una stringa
   di 16, 24 o 32 caratteri: senza la chiave l'applicazione non parte.
2. Avviare solo il database:

   ```bash
   docker compose up -d mariadb
   docker compose ps
   ```

   Al primo avvio il container esegue `configurationFiles/databaseInit.sql` e
   `configurationFiles/databasePopulator.sql`, quindi il database `greenbottledb` contiene tre
   prodotti (id 2, 3 e 4) e tre categorie. `docker compose ps` deve riportare `healthy`.
   Non lanciare `docker compose up` senza argomenti: il servizio `cloudflared` richiede un token
   che non serve alle misure.
3. Costruire l'applicazione:

   ```bash
   ./mvnw.cmd clean package -DskipTests
   ```

   Il comando deve finire con `BUILD SUCCESS` e produrre `target/greenbottle-0.0.1-SNAPSHOT.jar`.
4. Avviare l'applicazione e verificare che risponda:

   ```bash
   java -jar target/greenbottle-0.0.1-SNAPSHOT.jar
   ```

   Devono restituire 200 la home, il catalogo con tre card, la scheda di un prodotto e l'immagine.
   Prima di misurare conviene scaldare la JVM con qualche centinaio di richieste, altrimenti il
   primo scenario paga compilazione JIT e caricamento delle classi.

## 3. Test automatici

```bash
./mvnw.cmd test
```

Serve il database attivo: la configurazione di test usa `greenbottledbtest`, creato al volo e
ricostruito a ogni esecuzione. I risultati finiscono in `target/surefire-reports/`. La prova è
superata se il riepilogo riporta zero fallimenti e zero errori.

## 4. Microbenchmark (JMH)

I benchmark non fanno parte del build normale: stanno in `src/benchmarks/java` e si compilano solo
con il profilo `benchmarks`.

```bash
./mvnw.cmd clean package -Pbenchmarks -DskipTests
java "-Djmh.ignoreLock=true" -jar target/greenbottle-0.0.1-SNAPSHOT-benchmarks.jar -l
java "-Djmh.ignoreLock=true" -jar target/greenbottle-0.0.1-SNAPSHOT-benchmarks.jar \
     > sse-reports/sse-improvements/jmh/raw_output.txt
```

L'opzione `-l` elenca i benchmark disponibili. L'esecuzione completa richiede alcuni minuti e non
usa né il database né la rete: misura solo la JVM. Da `raw_output.txt` derivano `results.csv` e
`results.xlsx`; le dashboard del confronto stanno in `sse-reports/sse-improvements/jmh/report/`.

## 5. Carico (JMeter)

I quattro piani stanno in `jmeter/`, insieme a `ids.csv` (gli id 2, 3 e 4 che alimentano la
richiesta alla scheda prodotto). Ogni iterazione fa cinque richieste, una per endpoint: home,
catalogo, catalogo filtrato, scheda prodotto e immagine. L'id dell'immagine viene estratto dalla
risposta del catalogo con un'espressione regolare, quindi ogni iterazione chiede un'immagine che
compare davvero nella pagina. Ogni campionatore ha un'asserzione sul codice 200; il profilo di
stress aggiunge un'asserzione sulla durata massima della risposta del catalogo (tre secondi).

| Profilo | Piano | Thread | Rampa | Durata | A cosa serve |
| --- | --- | --- | --- | --- | --- |
| Load | `load_testing_2.jmx` | 50 | 5 s | 2 min | situazione nominale |
| Soak | `soak_testing_2.jmx` | 20 | 20 s | 10 min | memoria, cache, pool di connessioni |
| Spike | `spike_testing_2.jmx` | 150 | 1 s | 30 s | picco improvviso di traffico |
| Stress | `stress_testing_2.jmx` | 200 | 10 s | 1 min | oltre la capacità nominale |

L'esecuzione è sempre non grafica, e va lanciata **dalla cartella `jmeter/`** perché il CSV Data Set
usa un percorso relativo:

```bash
cd jmeter
jmeter -n -t load_testing_2.jmx \
       -l ../sse-reports/baseline/jmeter/load_test/results.jtl \
       -e -o ../sse-reports/baseline/jmeter/load_test/report
```

`-e -o` genera anche la dashboard HTML e `statistics.json`, da cui si leggono media, percentili,
throughput ed errori. Se `report/` esiste già JMeter si rifiuta di sovrascriverla: va rimossa prima.
La prova è valida se il riepilogo riporta zero errori e se la durata del JTL corrisponde a quella
dello scenario.

I file `.jtl` **non sono versionati** (da 10 a 700 MB): si rigenerano con lo stesso comando. Restano
nel repository `metadata.txt` e la cartella `report/`. I dati della macchina, gli orari letti dal
JTL, il piano e gli endpoint usati stanno in `metadata.txt`, che è compilato a mano e non viene letto
da nessuno strumento.

## 6. Energia (EnergiBridge)

La misura energetica riprende il profilo di carico e lo ripete cinque volte, preceduto da un minuto
di riposo a sistema acceso. Si avvia EnergiBridge e subito dopo JMeter, in due terminali:

```bash
# riposo: un minuto senza carico
energibridge.exe -o sse-reports/<campagna>/energibridge/energy-idle-<data>_<ora>.csv -m 60

# ogni run: EnergiBridge in un terminale, JMeter in un altro
energibridge.exe -o sse-reports/<campagna>/energibridge/energy-backend-<data>_<ora>.csv -m 72
cd jmeter
jmeter -n -t load_testing_2.jmx -Jduration=60 \
       -l ../sse-reports/<campagna>/energibridge/run_<N>.jtl
```

Note sulla sintassi della 0.0.7:

- `-o` / `--output` è il CSV di destinazione; il comando da misurare è un argomento posizionale.
- `-m` / `--max-execution` è la durata massima in secondi (`0` = nessun limite): con 72 si coprono i
  sessanta di carico più avvio e chiusura del generatore (valore ricostruito, la riga di comando
  originale non è stata conservata).
- `-i` / `--interval` cambia il campionamento: il default è 200 ms. L'help lo dichiara in
  microsecondi, ma nei CSV la distanza fra due valori consecutivi di `Time` è di 200 ms.
- `-Jduration=60` è necessario perché il piano di carico, da solo, durerebbe due minuti.

Nei CSV la finestra registrata è di 71,9 s: contiene i 60 s di carico più il margine di avvio e
chiusura del generatore, che sta quasi tutto prima. Il CSV parte circa dieci secondi prima dello
`Start time` del `metadata.txt` e si chiude uno o due secondi dopo la fine del carico, quindi 72 s è
la durata della registrazione, non del test.

L'energia consumata si calcola dalla differenza di `CPU_ENERGY` fra l'ultima e la prima riga del CSV.
Da lì si ricava l'energia per richiesta (dividendo per le richieste del JTL corrispondente) e
l'energia al netto del riposo (sottraendo la potenza a sistema fermo per la durata). Due colonne
vanno ignorate: `Delta` è l'intervallo di campionamento, e `CORE0_ENERGY` va in reset (valori
negativi e salti di decine di migliaia di joule). Il contatore è di package e comprende anche
generatore di carico e database: il confronto va fatto **per richiesta**, mai per singola run.

## 7. Gli altri strumenti

Le schermate degli strumenti di analisi non hanno un comando da rilanciare: si aprono nel browser e si
salvano a mano. Tre di loro analizzano **pagine** e richiedono l'applicazione raggiungibile da
Internet, ed è per questo che il `docker-compose.yml` include il servizio `cloudflared`: un tunnel
Cloudflare espone l'applicazione su `https://greenbottle.online`. Gli altri tre analizzano il
repository o le dinamiche del team e non hanno bisogno del sito acceso.

**Website Carbon** (websitecarbon.com): si incolla l'URL `https://greenbottle.online` e si salva la
schermata del risultato, che riporta il rating (da A+ a F), i grammi di CO₂ per visita, la percentuale
di siti più pesanti e la data dell'analisi. Le schermate salvate sono due nella baseline e tre negli
improvements.

**EcoIndex** (ecoindex.fr): stessa pagina e stesso URL, con punteggio su 100, peso trasferito, numero
di richieste e numero di elementi DOM, ognuno confrontato con mediana e target. Tre schermate per
campagna, perché punteggio e dettagli stanno in sezioni diverse della pagina.

**GreenIT** (greenit-analysis.com): analizza più pagine in una sola scansione, quindi per ogni
campagna sono state date in pasto home, catalogo, login e abbonamento. Le schermate riportano per
pagina i punteggi e le priorità d'azione; nella baseline la scansione è stata ripetuta due volte per
pagina (otto immagini), negli improvements una sola (quattro).

**Creedengo** (SonarQube con il plugin Creedengo): analisi statica dell'intero progetto dal server
SonarQube. Nella baseline le schermate mostrano le regole con i conteggi (331 `Variable can be made
const`, 4 `Avoid Spring repository call`, 1 `orElseGet instead of orElse`); negli improvements la
pagina del progetto riporta `No Issues, Hooray!`, zero problemi aperti e zero accettati. La quality
gate resta `Failed` per una condizione sul *new code* (coverage 2,8% su 759 righe), non per problemi
rimasti aperti.

**Fossa**: scansione delle dipendenze e delle licenze sul repository, con le schermate del report.

**Guido**: non analizza il codice ma le dinamiche del team (dispersione culturale e community smell):
tre schermate nella baseline e due negli improvements, con i valori di dispersione e la lista degli
smell rilevati.

Tutte le catture sono state fatte a mano, sulla build di ciascuna campagna, senza modificare il codice
fra una schermata e l'altra.

## 8. Dove finiscono i risultati

```
sse-reports/
  baseline/            # versione precedente
  sse-improvements/    # versione ottimizzata
    <strumento>/       # creedengo, ecoindex, energibridge, fossa, greenit, guido, jmeter, jmh, websitecarbon
```

- `jmeter/<scenario>/`: `metadata.txt` e `report/` (dashboard HTML + `statistics.json`), senza JTL.
- `energibridge/`: i CSV delle run, la misura di riposo e `metadata.txt`.
- `jmh/`: `raw_output.txt`, `results.csv`, `results.xlsx` e `report/` con la dashboard, in entrambe le
  campagne (`sse-reports/baseline/jmh/` è la run del 12 novembre 2026). Gli improvements hanno anche
  `report/summary_before_after.html`, che confronta le due run.
- Gli altri strumenti contengono le schermate, con nomi `<strumento>-<before|after>_<n>`.

## 9. Cosa non è riproducibile

- La riga di comando EnergiBridge della campagna non è stata conservata: quella della sezione 6 è la
  forma equivalente con i flag della 0.0.7.
- Lo script Python che aggregava `statistics.json` e i CSV in tabelle è andato perso con `clean`
  (stava in `target/`): i numeri aggregati restano nei documenti della campagna e nei `metadata.txt`.
- Le misure dipendono dalla macchina (CPU, JDK, MariaDB in container, client e server sullo stesso
  host): i valori assoluti non sono trasferibili, mentre i rapporti fra le due campagne restano
  validi perché misurati nelle stesse condizioni.
