# SubScrivo 1.1.0

Novità principale: il modello facoltativo **"Alta qualità"** per l'audio più
difficile, e un motore di trascrizione più veloce.

## Novità

- **Modello "Alta qualità" (facoltativo): Cohere Transcribe 2.0.** Si sceglie
  dal nuovo menu **Modello** nella finestra principale.
  - Più preciso con dizione imperfetta e parlato veloce. In una prova su
    6,4 minuti di parlato italiano non scandito ha commesso circa 5 errori
    reali contro i circa 13 del modello standard. Anche le battute SRT sono
    più vicine all'inizio reale della voce.
  - Circa 2,5 volte più lento del modello standard (≈ 0,4× la durata
    dell'audio su una CPU del 2014).
  - 14 lingue, tra cui l'italiano.
  - **Non è nello ZIP** (2,35 GB): si scarica una volta con
    `Scarica-Alta-Qualita.cmd`, oppure dal menu *Strumenti → Scarica modello
    Alta qualità...*. Il download riprende se si interrompe e verifica lo
    SHA-256. È l'unica operazione che usa Internet e parte solo su richiesta.
    L'app resta 100% offline.
- **Runtime transcribe.cpp 0.6.0** (prima era 0.4.0): sul campione da 19,6 s
  il modello standard è passato da 8,4 s a 4,2 s su CPU.
- Cambiando modello si libera la memoria di quello precedente.
- La scelta del modello viene ricordata tra un avvio e l'altro.

## Modello standard invariato

**Parakeet Ultra** resta il modello predefinito incluso nel pacchetto
(veloce, 25 lingue europee, rilevamento automatico della lingua).

## Requisiti

- Windows 10/11 a 64 bit.
- Circa 2,5 GB liberi su disco dopo l'estrazione, più 2,35 GB per il modello
  Alta qualità.
- Nessuna connessione Internet, tranne per il download facoltativo.

## Installazione

1. Scarica `SubScrivo-1.1.0-win64.zip` dagli asset di questa Release.
2. Estrai **tutto** lo ZIP in una cartella locale (es. `C:\SubScrivo`).
   Evita `Program Files`, OneDrive e cartelle di rete.
3. Avvia `SubScrivo.cmd` (oppure `Avvia SubScrivo.lnk`, creato al primo avvio).
4. Facoltativo: avvia `Scarica-Alta-Qualita.cmd` per il modello Alta qualità.

Se aggiorni dalla 1.0.x puoi copiare il contenuto della cartella `work\` per
mantenere le impostazioni.

## Integrità

Il file `.sha256` allegato contiene l'impronta del pacchetto:

```powershell
Get-FileHash .\SubScrivo-1.1.0-win64.zip -Algorithm SHA256
```

## Licenza

GNU Affero General Public License v3 (AGPLv3). Il codice sorgente è in questo
repository, nella cartella `app/`.

## Attribuzioni

Parakeet Ultra: NVIDIA Corporation e Moondream (pesi CC-BY-4.0), conversione
GGUF di handy-computer/transcribe.cpp (MIT). Cohere Transcribe 2.0: Cohere
Labs (Apache-2.0), conversione GGUF di handy-computer. WeSpeaker (Apache-2.0),
Silero VAD (MIT), FFmpeg (LGPLv3). Dettagli in `docs/LICENSES.md`.
