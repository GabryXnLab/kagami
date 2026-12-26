# Checklist pre-push pubblico e release

Questo file è propagato da `GabryXnLab/metron` (`templates/agent/checklist-release.md`). Eseguirla prima di ogni
push su un repository pubblico o prima di lanciare il workflow `Release`.

## 1. Qualità statica e test

- [ ] `flutter pub get` eseguito senza conflitti di dipendenze.
- [ ] `dart run build_runner build --delete-conflicting-outputs` eseguito e `git diff --exit-code -- '*.g.dart'` verde.
- [ ] `flutter analyze` esce `0` senza nuovi warning.
- [ ] `flutter test` esce `0` su tutti i test.

## 2. Assenza di segreti e dati privati

- [ ] Nessun file `*.keystore`, `*.jks`, `android/key.properties`, `android/app/google-services.json`, `.env`
      tracciato in git.
- [ ] Nessun token, API key, `BACKEND_ANON_KEY`, client secret OAuth, password o IP/dominio privato hardcoded
      nel codice o nei test.
- [ ] Nessun percorso locale dell'utente (`/home/...`) nei file tracciati.

## 3. Configurazione `--dart-define`

- [ ] L'app compila anche **senza** `--dart-define` (fallback pulito o funzionalità backend disabilitata).
- [ ] In CI e in release i parametri arrivano solo da secret:
  - `BACKEND_URL`
  - `BACKEND_ANON_KEY`
  - `GOOGLE_SERVER_CLIENT_ID`

## 4. Firma APK e versione

- [ ] `version:` in `pubspec.yaml` aggiornata (il tag `v<version>` non deve già esistere).
- [ ] Secret di firma release configurati su GitHub:
  - `ANDROID_KEYSTORE` (base64)
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_ALIAS`
  - `ANDROID_KEY_PASSWORD`
- [ ] Il workflow `Release` rifiuta APK firmati con `CN=Android Debug`: verifica nella summary SHA-1/SHA-256.

## 5. Controllo finale

- [ ] `CHANGELOG.md` aggiornato con le novità della versione.
- [ ] Controllo visivo rapido di `git status` e `git diff --stat`.
