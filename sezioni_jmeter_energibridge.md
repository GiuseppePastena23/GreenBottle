# Sezioni per il technical report — JMeter ed EnergiBridge

Testo pronto da inserire, modellato sulle sezioni 3.2.2-3.2.3 e 4.2.2-4.2.3 del technical report
di esempio (metodo a p. 13-14, risultati a p. 24-27). La numerazione va adattata alla struttura del
vostro documento.

---

## 3.2.2 EnergiBridge

EnergiBridge è stato utilizzato per misurare il consumo energetico del backend durante l'esecuzione
dell'applicazione sotto un carico controllato e riproducibile, generato tramite Apache JMeter.

I file di misurazione sono collocati nella cartella `sse-reports/<campagna>/energibridge/`, nella
radice del repository. Per ogni campagna la cartella contiene i cinque file CSV prodotti da
EnergiBridge, i cinque file JTL di JMeter, la misura di riposo e un file di metadati.

La misurazione è stata orchestrata manualmente: per ogni run si avvia EnergiBridge con output CSV,
si lancia il piano di carico `load_testing_2.jmx` per sessanta secondi e si interrompe la
registrazione al termine. Il protocollo prevede un minuto di riposo a sistema fermo e cinque run
consecutive, con una pausa di circa dieci secondi tra una e l'altra. Il campionamento è fissato a
200 ms.

Il contesto di applicazione è costituito dal backend eseguito in locale e dal database avviato
tramite Docker. L'esecuzione locale è necessaria perché EnergiBridge richiede l'accesso privilegiato
ai contatori e ai registri della CPU. Il carico è generato sulla stessa macchina, quindi il
contatore di package comprende anche il generatore: è un limite da dichiarare, ma identico nelle due
campagne.

L'output prodotto dalla misurazione consiste in:

- un file CSV generato da EnergiBridge, contenente energia di package, utilizzo e frequenza dei
  singoli core e memoria usata, campionati ogni 200 ms;
- un file JTL per ogni run, con le richieste servite nella stessa finestra;
- un file di metadati (`metadata.txt`), con il contesto di esecuzione, gli orari, il piano JMeter e
  i parametri del carico.

Questi artefatti costituiscono la base per il confronto del consumo energetico tra la versione
baseline e la versione improvements.

## 3.2.3 JMeter

Apache JMeter è stato utilizzato per l'esecuzione di test prestazionali sul backend, con l'obiettivo
di valutarne il comportamento sotto profili di carico diversi.

I piani di test sono collocati nella cartella `jmeter/` della radice, insieme al dataset `ids.csv`,
mentre i risultati sono in
`sse-reports/<campagna>/jmeter/<scenario>/`, con il report HTML generato da JMeter e un file di
metadati; il JTL resta fuori dal repository perché troppo grande.

I test sono stati eseguiti in modalità non grafica, con l'applicazione avviata in locale e il
database in Docker. Ogni piano condivide la stessa struttura: un Thread Group con scheduler, un
Loop Controller che ripete il blocco delle richieste fino allo scadere della durata, cinque
campionatori HTTP con asserzione sul codice 200 e un Transaction Controller che racchiude
l'iterazione. Tutti i test fanno riferimento allo stesso insieme di endpoint — la home, il catalogo,
il catalogo filtrato, la scheda prodotto e l'immagine — e utilizzano il dataset `ids.csv` per
simulare richieste su prodotti reali. L'id dell'immagine viene estratto dalla risposta del catalogo,
così ogni iterazione chiede l'immagine di un prodotto presente nella pagina.

Sono state utilizzate quattro tipologie di test, ciascuna rappresentata da un file JMX distinto:

- **Load test** (`load_testing_2.jmx`), con cinquanta thread per due minuti e una rampa di cinque
  secondi, per valutare il comportamento sotto un carico sostenuto ma realistico;
- **Stress test** (`stress_testing_2.jmx`), con duecento thread per un minuto e una rampa di dieci
  secondi, per osservare il sistema in condizioni di carico elevato;
- **Spike test** (`spike_testing_2.jmx`), con centocinquanta thread in un secondo per trenta
  secondi, per analizzare la risposta a variazioni improvvise del numero di richieste;
- **Soak test** (`soak_testing_2.jmx`), con venti thread per dieci minuti, per valutare la stabilità
  sotto carico prolungato.

L'output prodotto da ciascun test consiste in:

- un file JTL con una riga per campione, da cui si ricavano latenze, throughput ed errori;
- un report HTML generato automaticamente da JMeter, con i grafici di tempi di risposta,
  throughput, latenza e thread attivi;
- un file `statistics.json` con i valori aggregati per endpoint;
- un file di metadati con sistema, orari, piano e profilo di carico.

---

## 4.2.2 EnergiBridge

Le misurazioni effettuate tramite EnergiBridge hanno consentito di confrontare il consumo energetico
del backend nelle versioni baseline e improvements sotto lo stesso carico offerto, generato con
JMeter e verificato tramite i metadati delle due campagne.

L'analisi dei file CSV evidenzia un aumento del consumo assoluto nella versione improvements: nella
finestra di misura la CPU consuma in media 4.975 J contro 4.621 J della baseline, con una potenza
media di 69,2 W contro 64,3 W. Letto da solo, questo dato sembrerebbe un peggioramento. In realtà
nella stessa finestra la versione ottimizzata serve 592.153 richieste contro 126.729, ossia 4,67
volte tanto: il consumo per richiesta scende da 36,5 mJ a 8,4 mJ, con una riduzione del 77%.

È quindi l'energia per richiesta, e non l'energia della singola run, la metrica corretta per
confrontare le due versioni. L'aumento della potenza media e dell'utilizzo della CPU è coerente con
il maggior lavoro svolto: la versione improvements tiene la CPU al 75,7% medio contro il 55,6%
della baseline, con picchi al 99,6%, mentre la frequenza resta stabile a 4201 MHz in entrambe le
campagne. La memoria usata cresce da 10,1 a 11,6 GiB, effetto del maggior numero di richieste in
volo e della scrittura dei JTL da parte del generatore.

| Metrica | Baseline | Improvements | Variazione |
|---|---:|---:|---:|
| Energia CPU package (J) | 4.621 | 4.975 | +7,7% |
| Potenza media CPU package (W) | 64,27 | 69,17 | +7,6% |
| Richieste servite per run | 126.729 | 592.153 | +367% |
| **Energia per richiesta (mJ)** | **36,46** | **8,40** | **−77,0%** |
| Energia per 1.000 richieste (J) | 36,5 | 8,4 | −77,0% |
| CPU usage media (%) | 55,6 | 75,7 | +36,2% |
| CPU usage picco (%) | 89,0 | 99,6 | +11,9% |
| Frequenza CPU media (MHz) | 4201 | 4201 | 0% |
| Memoria usata media (GiB) | 10,09 | 11,61 | +15,1% |
| Memoria usata picco (GiB) | 10,26 | 11,81 | +15,1% |

I valori sono la media delle run 2-5. La prima run degli improvements dura 74,5 s invece di 71,9 s
perché comprende lo startup del generatore; per simmetria si usano le run 2-5 in entrambe le
campagne.

La presenza dei metadati associati a ciascuna misurazione conferma che le condizioni di esecuzione —
hardware, durata, piano JMeter e profilo di carico — sono rimaste invariate tra le due versioni,
rendendo il confronto affidabile. Le differenze osservate sono coerenti con gli interventi sul
codice: l'eliminazione delle query ridondanti e delle letture delle immagini ha ridotto il lavoro
per richiesta, e il sistema impiega la capacità liberata per servire più richieste nello stesso
tempo.

## 4.2.3 JMeter

I test di performance sono stati condotti tramite Apache JMeter adottando un approccio before/after,
confrontando la versione baseline con la versione improvements e mantenendo invariati i profili di
carico e gli scenari di test. Sono stati eseguiti test di tipo load, soak, spike e stress, con
l'obiettivo di valutare prestazioni, stabilità e scalabilità del sistema. In tutti gli scenari il
numero di errori è rimasto zero in entrambe le campagne.

Nel **load test** la versione improvements ha mostrato tempi di risposta medi inferiori per tutti
gli endpoint: la media complessiva scende da 23,44 ms a 4,78 ms, con una riduzione del 79,6%. Il
miglioramento è più marcato sull'immagine, che passa da 24,81 ms a 0,28 ms perché viene servita
dalla cache, e sulla scheda prodotto, che scende da 25,02 ms a 4,90 ms dopo l'eliminazione della
serializzazione base64. Il catalogo passa da 33,63 ms a 11,24 ms e il catalogo filtrato da 33,51 ms
a 7,15 ms. A parità di thread, il throughput cresce da 2.085 a 10.119 richieste al secondo e il p99
complessivo scende da 44 ms a 16 ms, indicando una distribuzione dei tempi di risposta più compatta.

Il **soak test**, finalizzato a valutare il comportamento sotto carico costante e prolungato, ha
evidenziato differenze ancora più marcate. La media complessiva scende da 9,37 ms a 1,91 ms e il
throughput passa da 2.090 a 10.050 richieste al secondo, senza errori per tutta la durata. Il p99
scende da 20 ms a 7 ms. La versione ottimizzata mantiene quindi prestazioni stabili anche dopo dieci
minuti, segno di una migliore gestione delle risorse nel lungo periodo.

Lo **spike test** ha mostrato un comportamento coerente con i test precedenti. Con centocinquanta
thread concentrati in un secondo, la versione improvements reagisce con un incremento dei tempi di
risposta più contenuto: la media complessiva passa da 72,32 ms a 15,00 ms e il p99 da 175 ms a 66
ms. La transazione completa scende da 358,34 ms a 74,82 ms. Il throughput cresce da 2.062 a 9.807
richieste al secondo, e la fase di recupero dopo il picco è più rapida.

Infine, lo **stress test** ha messo in evidenza i benefici più significativi. Con duecento thread la
versione improvements sostiene 8.596 richieste al secondo contro 1.769 della baseline, spostando il
punto di degrado del sistema. La media complessiva scende da 103,84 ms a 21,32 ms e il p99 da 230 ms
a 94 ms, anche in condizioni di carico estremo. L'andamento è coerente su tutti e cinque gli
endpoint, compreso il catalogo, che resta il più costoso perché renderizza tre card.

Nel complesso, i risultati dei test JMeter dimostrano che la versione improvements offre
miglioramenti concreti in termini di prestazioni, stabilità e scalabilità, confermando l'efficacia
degli interventi di ottimizzazione applicati al backend.

### Grafici da inserire

Le dashboard HTML in `sse-reports/<campagna>/jmeter/<scenario>/report/` contengono i grafici pronti. Per
seguire l'impostazione del report di esempio, conviene estrarre:

- `Hits per Second` dello stress test, baseline e improvements, per mostrare lo spostamento del
  punto di saturazione;
- `Response Times Over Time` dello spike test, per evidenziare il picco e il recupero;
- `Response Time Percentiles` del load test, per la riduzione dei casi peggiori.

Sono immagini da affiancare, non da sostituire alle tabelle: i numeri delle run restano nei
`metadata.txt` e nei `statistics.json` di ciascuno scenario.
