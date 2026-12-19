# Il backend di Kagami

Account, dati personali che seguono il lettore e inviti fra account vivono su un backend
**compatibile con Supabase, di chi compila**: un progetto Supabase, o un servizio che ne parla le
API (PostgREST, GoTrue, realtime). L'app lo trova con `--dart-define=BACKEND_URL=…` e
`--dart-define=BACKEND_ANON_KEY=…`; senza, nasce senza account.

Qui sta lo schema che quel backend deve avere, ed è l'originale: una tabella o una regola nuova
nasce qui, poi nel codice.

| File | Cosa |
|---|---|
| `migrations/NNNN_*.sql` | i passi, in ordine; uno applicato non si riscrive, se ne aggiunge un altro |
| `schema.sql` | le stesse migrazioni una dopo l'altra, per un backend nuovo |
| `rls-test.sql` | le regole, provate: una transazione che alla fine si annulla |
| `local-shim.sql`, `test.sh` | il minimo di Supabase su un Postgres usa e getta, per provarle senza un backend |
| `0016_quota_grants.sql` | toglie le concessioni di `kagami_quota` dove nasce con la 0008; dove la 0007 le ha già tolte non cambia niente |

## Applicarlo

- Backend nuovo: `psql "$DATABASE_URL" -f backend/schema.sql`.
- Backend che ha già una parte dello schema: solo le migrazioni che mancano, in ordine.
- Poi `psql "$DATABASE_URL" -f backend/rls-test.sql`: deve finire con `rls-test: ok`.

Sul backend serve anche l'accesso con Google abilitato, con il client OAuth «Web» di chi compila
come destinatario del token (lo stesso che usa `google_sign_in` nell'app).

Un'app più nuova del backend non si rompe: una tabella che manca vale «funzione non disponibile».

## La comunità

La «Comunità» (docs/social.md) non sta in questo schema: è una sola, quella del manutentore, e vive solo
nel suo backend. Per questo la numerazione delle migrazioni ha dei salti (0005, 0006, 0009) e due migrazioni
(0007, 0012) qui sono la sola metà pubblica: la metà della comunità ha lo stesso numero e si applica insieme.

## Cambiarlo

Una migrazione nuova con il numero successivo, accodata a `schema.sql`, e il suo caso in
`rls-test.sql`; poi `backend/test.sh` e `flutter test test/backend_config_test.dart`, che controlla
che `schema.sql` e le migrazioni dicano la stessa cosa.
