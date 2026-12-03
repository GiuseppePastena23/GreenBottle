# Risultati delle misure

Due campagne di misura sulla stessa applicazione: `baseline/` è il codice del commit `3b7cce4`,
`sse-improvements/` quello del commit `4a4b442`. Come rilanciarle — JMeter, EnergiBridge, JMH e gli
altri strumenti — è descritto in [`../TESTING.md`](../TESTING.md).

Le due campagne vanno confrontate a parità di thread, rampa e durata (JMeter) e per richiesta
(energia e microbenchmark), mai run per run.

## Mappa

| Cartella | baseline | sse-improvements | Contenuto |
| --- | --- | --- | --- |
| `creedengo/` | 4 schermate | 2 schermate | analisi statica SonarQube con plugin Creedengo |
| `ecoindex/` | 3 schermate | 3 schermate | EcoIndex sulla home di `greenbottle.online` |
| `energibridge/` | 6 CSV + `metadata.txt` | 6 CSV + `metadata.txt` | 5 run di carico + 1 misura di riposo |
| `fossa/` | 3 schermate | 1 schermata | licenze e dipendenze |
| `greenit/` | 8 schermate | 4 schermate | 4 pagine, 2 run per pagina nella baseline |
| `guido/` | 2 schermate | 2 schermate | analisi statica del codice Java |
| `jmeter/` | 4 scenari | 4 scenari | `metadata.txt` e `report/` per scenario |
| `jmh/` | 5 file | 8 file | microbenchmark JMH (baseline: 12 novembre 2026) |
| `websitecarbon/` | 2 schermate | 3 schermate | Website Carbon sulla home di `greenbottle.online` |

## Convenzioni

- Gli screenshot si chiamano `<strumento>-<before|after>_<n>`. GreenIT aggiunge la pagina analizzata:
  `greenit-before_home_1.png`, `greenit-after_catalogo_1.png`.
- I `.jtl` di JMeter **non** sono versionati (da 10 a 700 MB): ogni `jmeter/<scenario>/` conserva il
  `metadata.txt` e la cartella `report/` con `statistics.json` e la dashboard HTML. I JTL si
  rigenerano con i comandi di `TESTING.md`.
- EnergiBridge: un CSV per run (`energy-backend-<data>_<ora>.csv`) più la misura di riposo
  (`energy-idle-<data>_<ora>.csv`). L'energia è il delta della colonna `CPU_ENERGY`; `CORE0_ENERGY`
  non è affidabile.
- JMH: `raw_output.txt` è l'output grezzo, `results.csv` e `results.xlsx` la tabella. Negli
  improvements `report/summary_before_after.html` confronta le due run.
- Il `metadata.txt` di ogni scenario e di ogni campagna energetica è compilato a mano: contiene
  macchina, orari letti dal JTL, piano usato ed endpoint. Non lo legge nessuno strumento.
