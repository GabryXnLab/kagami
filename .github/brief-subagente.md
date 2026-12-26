# Brief comune per subagenti

Questo file è propagato da `GabryXnLab/metron` (`templates/agent/brief-subagente.md`). Vale per ogni subagente
che lavora in parallelo in un'app Flutter Metron.

## Regole di convivenza

1. **File disgiunti**: modifica solo i file esplicitamente assegnati nel tuo prompt. Se devi cambiare un file
   condiviso (es. `pubspec.yaml`, `lib/main.dart`, provider centrali), fermati e segnalalo all'orchestratore.
2. **Zero build concorrenti**: non lanciare `flutter build`, `flutter test`, `dart run build_runner` o `gradle`
   se il prompt non ti assegna il ruolo di verificatore. Più build parallele saturano CPU/RAM e si pestano
   `.dart_tool/` e `build/`.
3. **Un solo verificatore finale**: al termine di un'ondata di modifiche parallele, un unico agente esegue:
   - `dart run build_runner build --delete-conflicting-outputs` (se sono cambiati file Drift/annotazioni)
   - `flutter analyze`
   - `flutter test`
4. **Niente commit né push**: lascia il working tree pulito da file temporanei e lascia il commit all'orchestratore.
5. **Convenzioni**:
   - Codice e identificatori in inglese; commenti, doc e risposta in italiano.
   - Usa componenti e token di `metron_ui` invece di colori/raggi/durate hardcoded.
   - Gestisci gli errori esplicitamente (tre stati: presente / assente / ignoto).
   - Non introdurre segreti, token, URL privati o percorsi assoluti della macchina nei file tracciati.

## Formato della risposta

Restituisci all'orchestratore:
- Elenco sintetico dei file creati/modificati.
- Eventuali assunzioni o punti aperti.
- Comandi eseguiti e relativo esito (o la nota «non eseguito: affidato al verificatore»).
