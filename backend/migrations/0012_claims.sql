-- 0012 — Nessuno occupa ciò che è di un altro (F8.5: riga di backup). La metà della comunità
-- (nome sul legame, segnalazioni) sta nel backend della comunità ufficiale, con lo stesso numero.
--
-- readers: `id` è una chiave globale scelta dal client, e l'app usa l'uid come id. Chi inseriva
-- `readers(id = uid di un altro, owner = sé)` teneva la riga e l'upsert dell'altro falliva per
-- sempre (la regola d'aggiornamento non lo lascia toccare). Ora l'id è l'uid del proprietario: la
-- riga di un altro non si può nemmeno prenotare. Righe esistenti: se un proprietario non ha la riga
-- con id = uid, la più recente prende quell'id; le altre non si toccano né si cancellano (sono
-- backup) e restano fuori regola, `NOT VALID` perché un backend vero può averne. Prima di
-- `VALIDATE CONSTRAINT` si contano: `SELECT count(*) FROM readers WHERE id <> owner::text`. Il
-- tetto di 2 righe per owner (0008) resta, ma con id = uid ne esiste una sola: serve solo a chi ha
-- righe vecchie.

UPDATE public.readers r SET id = r.owner::text
  WHERE r.id <> r.owner::text
    AND r.updated_at = (SELECT max(o.updated_at) FROM public.readers o WHERE o.owner = r.owner)
    AND NOT EXISTS (SELECT 1 FROM public.readers o WHERE o.id = r.owner::text);

ALTER TABLE public.readers ADD CONSTRAINT readers_id_is_owner CHECK (id = owner::text) NOT VALID;
