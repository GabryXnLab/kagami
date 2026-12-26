<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/readme/banner-dark.svg">
    <img src="docs/readme/banner-light.svg" width="100%" alt="Kagami — I tuoi manga e webtoon, sempre con te">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/GabryXnLab/kagami/releases/latest"><img alt="Scarica l'ultima versione" src="https://img.shields.io/github/v/release/GabryXnLab/kagami?style=for-the-badge&label=Scarica&color=FF2B47&labelColor=0D0C11"></a>
  <a href="LICENSE"><img alt="Gratis e Open Source" src="https://img.shields.io/badge/Licenza-GPL--3.0-0D0C11?style=for-the-badge&color=252432&labelColor=0D0C11"></a>
  <img alt="Android" src="https://img.shields.io/badge/Android-APK-3DDC84?style=for-the-badge&logo=android&logoColor=white&labelColor=0D0C11">
  <img alt="Zero pubblicità" src="https://img.shields.io/badge/Pubblicità-Zero-FF2B47?style=for-the-badge&labelColor=0D0C11">
</p>

<h3 align="center">
  Installa Kagami, scegli cosa leggere e goditi i tuoi manga e webtoon.<br>
  Sul telefono o su Google Drive. Gratis, veloce e senza pubblicità.
</h3>

<p align="center">
  <a href="#scarica-in-30-secondi"><b>Scarica</b></a> ·
  <a href="#comè-fatta"><b>Anteprima</b></a> ·
  <a href="#cosa-puoi-fare"><b>Cosa puoi fare</b></a> ·
  <a href="#domande-frequenti"><b>Domande frequenti</b></a> ·
  <a href="#per-chi-sviluppa"><b>Sviluppatori</b></a>
</p>

---

## Com'è fatta

<table align="center">
  <tr>
    <td align="center" width="25%">
      <img src="docs/readme/screenshots/search.png" width="210" alt="Cerca una serie tra i siti supportati">
      <br><sub><b>Cerca o incolla un link</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/readme/screenshots/download.png" width="210" alt="Scegli cosa scaricare sul telefono o su Drive">
      <br><sub><b>Scarica solo ciò che vuoi</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/readme/screenshots/series.png" width="210" alt="Scheda della serie con stato, voto e capitoli">
      <br><sub><b>Organizza la tua libreria</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/readme/screenshots/reader.png" width="210" alt="Lettore webtoon fluido a schermo intero">
      <br><sub><b>Leggi senza scatti</b></sub>
    </td>
  </tr>
</table>

---

## Scarica in 30 secondi

Non serve configurare nulla di complicato:

1. **Scarica l'app** dalla pagina delle **[Ultime Release](https://github.com/GabryXnLab/kagami/releases/latest)**.
   - Su quasi tutti i telefoni Android (dal 2017 in poi) scegli il file che finisce con **`arm64-v8a.apk`**.
   - Se hai un telefono molto vecchio a 32 bit scegli `armeabi-v7a.apk`.
   - *Consiglio:* resta sempre sullo stesso tipo di file quando aggiorni.
2. **Apri il file e installalo** (se Android ti chiede il permesso per installare app da quel browser o file manager, confermalo).
3. **Scegli dove tenere i tuoi manga**: una cartella sul telefono, il tuo Google Drive, o entrambi. Sei pronto a leggere.

> **Hai un iPhone o iPad?** Nelle release trovi anche il file `ios-unsigned.ipa`. È ancora sperimentale e va installato con [AltStore](https://altstore.io) o [Sideloadly](https://sideloadly.io); per ora account Google, Drive e download in background funzionano solo su Android.

---

## Cosa puoi fare

- **📖 Leggi comodo, come piace a te** — Scorrimento continuo per i webtoon o pagina per pagina per i manga classici. Doppio tocco per lo zoom, tema scuro di base per leggere la sera, luminosità regolabile e schermo sempre acceso.
- **📍 Riprendi esattamente da dove eri rimasto** — Kagami ricorda non solo il capitolo, ma il punto preciso della pagina che stavi leggendo.
- **✈️ Offline senza pensieri** — Scarica i capitoli sul telefono prima di un viaggio o leggili in streaming da Google Drive quando sei connesso. Se manca internet continui a sfogliare la libreria e leggere ciò che è già sul telefono.
- **🔎 Riempi la libreria direttamente dall'app** — Cerca un titolo per nome o incolla il link del manga: Kagami scarica copertina, trama e capitoli anche a schermo spento, e ti avvisa quando escono nuovi capitoli.
- **🗂️ Tutto in ordine, come una playlist** — Raccolte personalizzate, preferiti, voti da 0 a 10, filtri per genere e stato, cronologia giornaliera e statistiche di lettura.
- **☁️ Non perdi niente se cambi telefono** — Puoi fare il backup in un file oppure accedere con il tuo account per portare con te voti, raccolte e capitoli letti.
- **🧹 Libera spazio in un tap** — Kagami ti mostra quanto occupano i capitoli che hai già letto e ti lascia eliminarli solo quando vuoi tu.
- **🚫 Zero pubblicità, zero tracciamento** — Nessun banner, nessun abbonamento nascosto, nessun popup fastidioso.

---

## Kagami Server *(facoltativo)*

Se vuoi scaricare intere serie lunghe senza tenere il telefono acceso e in carica, puoi lasciare **Kagami Server** acceso su un computer di casa (un mini PC, un NAS o un Raspberry Pi). Dall'app scegli cosa scaricare, il server fa il lavoro pesante su Google Drive e il tuo telefono può stare in tasca.

Nell'app vai in **Impostazioni → Scarica un manga → Server → Crea il tuo server**: ti prepara un comando pronto da copiare. Se vuoi i dettagli: [guida a Kagami Server](docs/server.md).

---

## Domande frequenti

<details>
<summary><b>Kagami è davvero gratis?</b></summary>
<br>
Sì, al 100%, e senza pubblicità né funzioni a pagamento. È software libero open source sotto licenza <a href="LICENSE">GPL-3.0</a>.
</details>

<details>
<summary><b>Dove stanno i miei manga?</b></summary>
<br>
Restano sempre file tuoi, in una normale cartella sul telefono o sul tuo Google Drive. Anche se un giorno disinstalli Kagami, le tue immagini e i tuoi capitoli rimangono intatti e leggibili ovunque.
</details>

<details>
<summary><b>Perché al primo avvio mi chiede l'accesso ai file?</b></summary>
<br>
Per aprire velocemente la cartella con le tue serie e le copertine senza farti selezionare un file alla volta. Kagami tocca solo la cartella della libreria e solo quando glielo chiedi tu (scaricare un capitolo, fare un backup o liberare spazio).
</details>

<details>
<summary><b>I miei dati personali sono al sicuro?</b></summary>
<br>
Non c'è pubblicità né analisi d'uso. L'account è facoltativo: se accedi, stato di lettura, voti e raccolte viaggiano come un semplice backup privato leggibile solo dal tuo account. Le release ufficiali inviano solo eventuali report di crash a Sentry per permettere di correggere i bug.
</details>

<details>
<summary><b>Come verifico che il file scaricato sia originale?</b></summary>
<br>
In ogni release trovi un file <code>kagami-&lt;versione&gt;.sha256</code> con le impronte dei file ufficiali. Tutte le release sono firmate sempre con la stessa chiave: Android rifiuta automaticamente un aggiornamento con firma diversa.
</details>

---

## Per chi sviluppa

<details>
<summary><b>Formato della libreria (MALF)</b></summary>
<br>

La libreria è una cartella in formato aperto **MALF**, specificato in [docs/malf.md](docs/malf.md). Tre indici JSON rispondono in una sola lettura alle tre schermate principali: `library.json` (libreria), `<serie>/index.json` (capitoli) e `<serie>/pages.json` (pagine con dimensioni e tessere).

```text
Libreria/
  library.json
  reading/                        # backup automatici
  Titolo della serie [provider-id]/
    series.json
    index.json
    pages.json
    cover.webp
    cover.thumb.webp
    chapters/
      0001 - Chapter 1 [id]/
        chapter.json
        0001.webp
```

</details>

<details>
<summary><b>Compilare da sé</b></summary>
<br>

Nel repo non c'è nessun servizio personale del manutentore: account, Drive, Sentry, chiave di firma e server sono di chi compila e sono tutti facoltativi.

Serve **Flutter 3.47**, l'SDK Android e Java 17 (oppure il devcontainer in `.devcontainer/`):

```bash
flutter pub get
flutter build apk --release
flutter build apk --release --split-per-abi
```

Parametri facoltativi con `--dart-define`: `BACKEND_URL`, `BACKEND_ANON_KEY`, `GOOGLE_SERVER_CLIENT_ID`, `GOOGLE_SERVER_CLIENT_SECRET`, `SENTRY_DSN`, `CATALOG_URLS`, `CATALOG_KEYS` (e `android/app/google-services.json` per Google Sign-In/Drive). Dettagli in [backend/README.md](backend/README.md), [docs/server.md](docs/server.md) e [.github/workflows/CLAUDE.md](.github/workflows/CLAUDE.md).

Analisi e test:

```bash
flutter pub get
dart run build_runner build
flutter analyze && flutter test
(cd packages/kagami_archive && dart analyze && dart test)
(cd server && dart pub get && dart analyze && dart test)
```

</details>

<details>
<summary><b>Architettura e documentazione tecnica</b></summary>
<br>

- `lib/` — App Flutter (Riverpod 3, SQLite/drift, Material 3, Figtree, icone Lucide)
- `packages/kagami_archive/` — Motore di archiviazione in Dart puro (condiviso tra app e server)
- `server/` — Kagami Server in Dart puro (Docker o eseguibile singolo)
- `android/` — Integrazione nativa Kotlin (decodifica a fasce, lavori in background)
- `docs/` — [design.md](docs/design.md), [malf.md](docs/malf.md), [server.md](docs/server.md), [server-api.md](docs/server-api.md), [struttura.md](docs/struttura.md)

</details>

---

## Contribuire e licenza

Issue e pull request sono benvenute. Lo sviluppo avviene in un repo privato e questo repo riceve le modifiche tramite PR di sincronizzazione.

Kagami è software libero sotto licenza **[GPL-3.0](LICENSE)**.

- Carattere [Figtree](https://github.com/erikdkennedy/figtree) ([SIL OFL 1.1](fonts/OFL.txt)) · Icone [Lucide](https://lucide.dev) (ISC).
- Accesso SMB tramite [`dart_smb2`](https://pub.dev/packages/dart_smb2) (BSD-3-Clause), [libsmb2](https://github.com/sahlberg/libsmb2) (LGPL-2.1+) e OpenSSL (Apache-2.0); i testi sono nella pagina delle licenze dell'app.
- Le icone dei siti in `assets/providers/` appartengono ai rispettivi proprietari.
- Kagami non ospita né indica contenuti: rispettare i diritti su ciò che si scarica è responsabilità di chi lo usa.
