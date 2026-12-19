---
progetto: hestia
urgenza: quando-possibile
stato: aperta
---
# Scaricare `readers.data` solo quando è cambiato (egress dell'e2-micro)

Misura di Hestia (2026-12-19, log nginx della VM 2026-12-05 → 2026-12-19, f18-24): `lib/src/data/reader_store.dart`
legge a ogni apertura o ripresa
`GET /rest/v1/readers?select=id,data&owner=eq.<utente>&order=updated_at.desc.nullslast&limit=1`, cioè tutto il blob
del lettore (oggi **175 KB**, una sola riga), e subito dopo lo riscrive.

- 384 letture in 15 giorni (~26 al giorno), **61 MB**: il 25 % dei byte serviti a tutte le app, seconda voce dopo Riftgate.
- gzip lo riduce del 23 % (Dart manda già `Accept-Encoding: gzip`: lo guadagno arriva quando Hestia comprime, f18-29).

Richiesta: prima `select=updated_at` (≈100 byte) e il blob solo se `updated_at` è più nuovo della copia locale; oppure
realtime di Hestia sui cambi di `readers`. Atteso: da ~4 MB/giorno a pochi KB quando legge solo questo dispositivo.

Prova: nei log nginx della VM i `GET /rest/v1/readers?select=id,data` scendono sotto 2 al giorno per dispositivo.
