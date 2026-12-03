# GreenBottle — Confronto baseline vs improvements

**Data:** 16 novembre 2026
**Ambito:** 5 transazioni del percorso di navigazione anonima (`/home`, `/catalogo`, `/catalogo (filtri)`,
`/prodotto`, `/productImg`), scenari *load*, *soak*, *spike*, *stress*, più misura energetica con
EnergyBridge su 5 run da 60 s e 60 s di idle.

---

## 1. Sintesi

| | baseline | improvements | Δ |
|---|---|---|---|
| Latenza media totale — load | 23.44 ms | **4.78 ms** | **−79.6%** |
| Latenza media totale — soak | 9.37 ms | **1.91 ms** | **−79.6%** |
| Latenza media totale — spike | 72.32 ms | **15.00 ms** | **−79.3%** |
| Latenza media totale — stress | 103.84 ms | **21.32 ms** | **−79.5%** |
| Throughput — load | 2.085 tx/s | **10.119 tx/s** | **+385%** |
| Throughput — stress | 1.769 tx/s | **8.596 tx/s** | **+386%** |
| Errori (tutti gli scenari) | 0 | 0 | — |
| Energia per richiesta | 36.5 mJ | **8.4 mJ** | **−77.0%** |

Il profilo di carico è identico nelle due campagne (`load` 50 thread/120 s, `soak` 20/600 s,
`spike` 150/30 s, `stress` 200/60 s): il throughput cresce perché cala la latenza, non perché
cresca il carico offerto.

---

## 2. Cosa è cambiato nel codice

| # | Intervento | Effetto strutturale |
|---|---|---|
| 1 | Catalogo con proiezione (`ProdottoCard`: id, nome, prezzo) invece dell'entità completa | da 5 query a 1; **0 letture del BLOB immagine** invece di 3; eliminato il fetch eager della categoria (N+1) |
| 2 | `/prodotto` con DTO di proiezione (`ProdottoDettaglio`) | risposta da **51.919 B a 202 B** (era il base64 dell'immagine); 1 query, senza LOB |
| 3 | `RenderImg` cache-first, con cache LRU sia delle miniature sia degli **originali** | da 2 query + 34 KB per richiesta a **0 query** dopo il primo hit |
| 4 | Pool Hikari `maximum-pool-size=24`, `minimum-idle=4` | fine della coda sulle connessioni con 50+ thread |
| 5 | Cache della lista categorie + unico percorso di query nel controller | **da 7 statement a 1** per `/catalogo` (erano 5 `SET autocommit`/`READ ONLY`/`COMMIT` di overhead transazionale) |

Verifica strutturale con `performance_schema` (10 richieste a `/catalogo`): baseline 7 statement
per richiesta (2 `SELECT` + 5 di protocollo), improvements **1** (la sola `SELECT` dei prodotti);
con i filtri da 13 a 1.

---

## 3. Risultati JMeter

### 3.1 Load — 50 thread, 120 s (ramp 5 s)

| Endpoint | media base | media impr. | Δ media | p90 base | p90 impr. | p99 base | p99 impr. |
|---|---|---|---|---|---|---|---|
| `GET /home` | 0.24 ms | 0.33 ms | +35.4% | 1 | 1 | 1 | 1 |
| `GET /catalogo` | 33.63 ms | 11.24 ms | −66.6% | 40 | 16 | 55 | 19 |
| `GET /catalogo (filtri)` | 33.51 ms | 7.15 ms | −78.7% | 40 | 11 | 55 | 14 |
| `GET /prodotto` | 25.02 ms | 4.90 ms | −80.4% | 31 | 9 | 45 | 12 |
| `GET /productImg` | 24.81 ms | 0.28 ms | **−98.9%** | 31 | 1 | 46 | 1 |
| **Totale** | **23.44 ms** | **4.78 ms** | **−79.6%** | 38 | 13 | 44 | 16 |
| Throughput | 2.085 tx/s | 10.119 tx/s | +385.2% | | | | |
| Errori | 0 | 0 | | | | | |

### 3.2 Soak — 20 thread, 600 s (ramp 20 s)

| Endpoint | media base | media impr. | Δ | p99 base | p99 impr. |
|---|---|---|---|---|---|
| `GET /home` | 0.24 | 0.32 | +31.2% | 1 | 1 |
| `GET /catalogo` | 16.03 | 5.29 | −67.0% | 21 | 8 |
| `GET /catalogo (filtri)` | 15.79 | 2.62 | −83.4% | 21 | 4 |
| `GET /prodotto` | 7.48 | 1.06 | −85.8% | 13 | 2 |
| `GET /productImg` | 7.32 | 0.27 | −96.2% | 12 | 1 |
| **Totale** | **9.37** | **1.91** | **−79.6%** | 20 | 7 |
| Throughput | 2.090 tx/s | 10.050 tx/s | +380.8% | | |

### 3.3 Spike — 150 thread, 30 s (ramp 1 s)

| Endpoint | media base | media impr. | Δ | p99 base | p99 impr. |
|---|---|---|---|---|---|
| `GET /home` | 0.42 | 0.48 | +13.7% | 1 | 1 |
| `GET /catalogo` | 93.87 | 27.96 | −70.2% | 175 | 70 |
| `GET /catalogo (filtri)` | 94.40 | 23.91 | −74.7% | 176 | 65 |
| `GET /prodotto` | 85.73 | 22.14 | −74.2% | 168 | 63 |
| `GET /productImg` | 85.43 | 0.40 | −99.5% | 167 | 1 |
| **Totale** | **72.32** | **15.00** | **−79.3%** | 175 | 66 |
| Transaction Controller | 358.34 | 74.82 | −79.1% | 459 | 143 |
| Throughput | 2.062 tx/s | 9.807 tx/s | +375.6% | | |

### 3.4 Stress — 200 thread, 60 s (ramp 10 s)

| Endpoint | media base | media impr. | Δ | p99 base | p99 impr. |
|---|---|---|---|---|---|
| `GET /home` | 0.23 | 0.32 | +36.4% | 1 | 1 |
| `GET /catalogo` | 114.27 | 33.49 | −70.7% | 235 | 96 |
| `GET /catalogo (filtri)` | 114.69 | 29.34 | −74.4% | 234 | 92 |
| `GET /prodotto` | 106.47 | 27.40 | −74.3% | 228 | 89 |
| `GET /productImg` | 105.86 | 0.28 | −99.7% | 225 | 1 |
| **Totale** | **103.84** | **21.32** | **−79.5%** | 230 | 94 |
| Throughput | 1.769 tx/s | 8.596 tx/s | +385.9% | | |

---

## 4. Energia (EnergyBridge, 5 run da 60 s)

Contatore usato: `CPU_ENERGY` (package, monotono). `CORE0_ENERGY` è scartato: nelle run va in
reset (valori negativi e salti da ~22.900 J), quindi non è affidabile.

| | baseline | improvements | Δ |
|---|---|---|---|
| Idle (60 s) | 1.569 J / 26.38 W | 1.551 J / 25.98 W | — |
| Energia media per run (run 2-5) | 4.621 J | 4.975 J | +7.7% |
| Richieste servite per run | 126.729 | 592.153 | **+367%** |
| **Energia per richiesta** | **36.46 mJ** | **8.40 mJ** | **−77.0%** |
| Energia per richiesta (al netto dell'idle) | 21.50 mJ | 5.25 mJ | −75.6% |

Lettura corretta: **l'energia assoluta di una run cresce** (+7.7%) perché nella stessa finestra di
60 s il sistema serve 4,67 volte le richieste. L'indicatore da riportare è l'energia per richiesta
(−77%), oppure l'energia per 1.000 richieste: **36,5 J → 8,4 J**.

La misura include il generatore di carico (JMeter gira sulla stessa macchina), che ora lavora
4,67× tanto: il miglioramento lato server è quindi **sottostimato**, non sovrastimato.

Dettaglio run (baseline / improvements), energia in joule:

| run | baseline | richieste | improvements | richieste |
|---|---|---|---|---|
| 1 | 4.634 | 127.026 | 5.092* | 597.866 |
| 2 | 4.621 | 126.832 | 4.973 | 591.899 |
| 3 | 4.623 | 126.569 | 4.973 | 591.719 |
| 4 | 4.621 | 126.776 | 4.981 | 591.940 |
| 5 | 4.619 | 126.739 | 4.974 | 593.053 |

\* la run 1 degli improvements dura 74,5 s invece di 71,9 s (startup del generatore): esclusa dalle medie.

---

## 5. Lettura dei numeri

- **`/productImg`** è il caso più netto: prima ogni richiesta interrogava il database (2 query:
  prodotto + categoria eager) e restituiva il BLOB; ora è servita dalla cache in memoria e costa
  0,28 ms (−98,9%), con p99 a 1 ms anche sotto stress.
- **`/catalogo`** scende da 33,63 a 11,24 ms (−66,6%): resta il costo più alto perché la pagina
  renderizza tre card. Con i filtri, che ne renderizzano una, scende a 7,15 ms. Non c'è più né la
  lettura di 3 immagini (~100 KB) né il fetch eager delle categorie.
- **`/prodotto`** passa da 25,02 a 4,90 ms e da 51.919 B a 202 B di risposta: la latenza era
  dominata dalla serializzazione base64 dell'immagine.
- **`/home`** è l'unico endpoint che peggiora in percentuale (+0,09 ms assoluti): è una pagina
  senza accesso al database, quindi con il throughput quasi quintuplicato paga solo la maggiore
  contesa di CPU. In valore assoluto resta il più veloce.
- **p99**: nei picchi la coda peggiore scende da 175 a 66 ms (spike) e da 230 a 94 ms (stress):
  il sistema assorbe la stessa rampa di 150-200 thread senza degrado.

---

## 6. Limiti e minacce alla validità

1. **Scelta degli endpoint.** Il piano misura solo la navigazione anonima. `/prodotto` non ha un
   consumer reale (il bottone "Informazioni Prodotto" punta a `/catalogo/prodotto`, che risponde
   404) e `/productImg` è chiamato senza `w`/`h`, quindi misura l'originale (38,6 KB) invece dei
   5,6 KB che la pagina richiede. Nessun endpoint autenticato e nessuna scrittura sono coperti:
   una sonda sequenziale a thread singolo sullo stesso `/catalogo` misura 7,52 ms con sessione
   contro 1,94 ms senza, perché l'header interroga il cliente quattro volte per pagina; `/carrello`
   carica ancora le entità complete con immagine.
2. **Pesi uniformi.** Le cinque transazioni hanno lo stesso peso (una per iterazione); il traffico
   reale è più simile a *1 home : 1 catalogo : 0,3 filtri : 3 immagini*.
3. **Misure co-locate.** App, MySQL (Docker) e JMeter condividono la stessa macchina a 16 thread:
   i valori assoluti non sono trasferibili a un'altra infrastruttura, i rapporti sì.
4. **Energia.** Il contatore è di package CPU: include client e database. Va confrontata per
   richiesta, non per run (vedi §4). `CORE0_ENERGY` non è utilizzabile.
5. **Baseline.** Rilevata con lo stesso JMX e lo stesso protocollo sul codice originale; le due
   campagne sono quindi confrontabili, ma solo per questi cinque endpoint.

---

## 7. Riproduzione

- Avvio: `docker compose up -d mysql`, poi `java -jar target/greenbottle-0.0.1-SNAPSHOT.jar`
  (JDK 21).
- JMeter in modalità non-GUI, un piano per scenario, risultati in `sse-reports/<campagna>/jmeter/<scenario>/`.
- EnergyBridge: 60 s di idle e 5 run da 60 s con lo stesso piano, CSV in `sse-reports/<campagna>/energibridge/`.
- Verifica dei test automatici: `mvn test` → 53 test, 0 failure, 0 error.
