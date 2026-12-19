-- Schema del backend di Kagami: le migrazioni di backend/migrations/ una dopo l'altra, per un
-- backend nuovo. Non si scrive a mano: si aggiunge una migrazione e la si accoda qui (lo controlla
-- test/backend_config_test.dart). La comunità non è qui: sta solo nel backend della comunità
-- ufficiale (docs/social.md), per questo la numerazione ha dei salti.

-- 0001 — I dati personali di ogni lettore e gli inviti a un Kagami Server.
--
-- readers: una riga per lettore, il file di backup dell'app dentro `data`
--   ({payload (base64), revision, device}); la vede e la scrive solo chi la possiede.
-- server_invites: chi ha aperto il proprio server a un altro account; legge e toglie chi manda o
--   chi riceve, scrive solo chi manda, e serve l'email verificata.

CREATE TABLE public.readers (
  id text PRIMARY KEY,
  owner uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users ON DELETE CASCADE,
  data jsonb NOT NULL DEFAULT '{}',
  updated_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.readers ENABLE ROW LEVEL SECURITY;
CREATE POLICY readers_owner ON public.readers TO authenticated
  USING (owner = auth.uid()) WITH CHECK (owner = auth.uid());

-- L'email verificata di chi chiama, minuscola, o NULL. SECURITY DEFINER perché `authenticated`
-- non legge auth.users; search_path vuoto perché una funzione così non deve fidarsi di chi la chiama.
CREATE FUNCTION public.kagami_me() RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT lower(u.email) FROM auth.users u WHERE u.id = auth.uid() AND u.email_confirmed_at IS NOT NULL
$$;
REVOKE ALL ON FUNCTION public.kagami_me() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.kagami_me() TO authenticated;

CREATE TABLE public.server_invites (
  id text PRIMARY KEY,
  to_email text NOT NULL CHECK (to_email = lower(to_email)),
  from_email text NOT NULL,
  from_name text,
  url text NOT NULL CHECK (length(url) < 512),
  server_name text NOT NULL CHECK (length(server_name) < 128),
  at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX server_invites_to_idx ON public.server_invites (to_email);
ALTER TABLE public.server_invites ENABLE ROW LEVEL SECURITY;
CREATE POLICY server_invites_read ON public.server_invites FOR SELECT TO authenticated
  USING (to_email = public.kagami_me() OR from_email = public.kagami_me());
CREATE POLICY server_invites_delete ON public.server_invites FOR DELETE TO authenticated
  USING (to_email = public.kagami_me() OR from_email = public.kagami_me());
CREATE POLICY server_invites_create ON public.server_invites FOR INSERT TO authenticated
  WITH CHECK (from_email = public.kagami_me());
CREATE POLICY server_invites_update ON public.server_invites FOR UPDATE TO authenticated
  USING (from_email = public.kagami_me()) WITH CHECK (from_email = public.kagami_me());

REVOKE ALL ON public.readers, public.server_invites FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.readers, public.server_invites TO authenticated;
GRANT ALL ON public.readers, public.server_invites TO service_role;

-- 0002 — La data di `readers` la mette il backend, a ogni scrittura: un telefono con l'orologio
-- sbagliato non deve poter dichiarare di essere il più recente.

CREATE FUNCTION public.kagami_touch() RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.kagami_touch() FROM PUBLIC;
CREATE TRIGGER readers_touch BEFORE INSERT OR UPDATE ON public.readers
  FOR EACH ROW EXECUTE FUNCTION public.kagami_touch();

-- 0003 — Gli inviti arrivano mentre l'app è aperta: `server_invites` entra nella pubblicazione che
-- il realtime di Supabase ascolta. Un backend che non ce l'ha resta com'è, e l'app rilegge gli
-- inviti all'avvio e tornando in primo piano.

DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.server_invites;
  END IF;
END $$;

-- 0004 — La libreria su Drive che un account lascia leggere a un altro (docs/drive.md, «La libreria
-- condivisa»). Il permesso vero sta su Drive; la riga è l'invito per chi riceve e, per chi condivide,
-- l'unico posto dove sta la scadenza quando Drive non la tiene.
--
-- Legge chi manda e chi riceve; scrive e toglie solo chi manda: se chi riceve potesse togliere la
-- riga, il permesso su Drive resterebbe senza più nessuno che ne ricordi il termine. `id` è l'impronta
-- di mittente, destinatario e cartella, e lo controlla la tabella: nessuno può occupare la riga di un
-- altro mittente scrivendone prima l'id. `from_uid` è l'utente che condivide: nel social, dove gli
-- indirizzi non esistono, è così che chi riceve trova a chi chiedere più tempo (docs/social.md).

CREATE TABLE public.drive_shares (
  id text PRIMARY KEY,
  to_email text NOT NULL CHECK (to_email = lower(to_email) AND length(to_email) < 320),
  from_email text NOT NULL,
  from_uid uuid NOT NULL DEFAULT auth.uid(),
  from_name text CHECK (length(from_name) < 128),
  folder_id text NOT NULL CHECK (length(folder_id) < 128),
  folder_name text NOT NULL CHECK (length(folder_name) < 128),
  permission_id text NOT NULL CHECK (length(permission_id) < 128),
  at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  CONSTRAINT drive_shares_id CHECK (
    id = substr(encode(sha256(convert_to(from_email || '|' || to_email || '|' || folder_id, 'UTF8')), 'hex'), 1, 32)
  )
);
CREATE INDEX drive_shares_to_idx ON public.drive_shares (to_email);
CREATE INDEX drive_shares_from_idx ON public.drive_shares (from_email);
ALTER TABLE public.drive_shares ENABLE ROW LEVEL SECURITY;
CREATE POLICY drive_shares_read ON public.drive_shares FOR SELECT TO authenticated
  USING (to_email = public.kagami_me() OR from_email = public.kagami_me());
CREATE POLICY drive_shares_delete ON public.drive_shares FOR DELETE TO authenticated
  USING (from_email = public.kagami_me());
CREATE POLICY drive_shares_create ON public.drive_shares FOR INSERT TO authenticated
  WITH CHECK (from_email = public.kagami_me() AND from_uid = auth.uid());
CREATE POLICY drive_shares_update ON public.drive_shares FOR UPDATE TO authenticated
  USING (from_email = public.kagami_me()) WITH CHECK (from_email = public.kagami_me() AND from_uid = auth.uid());

REVOKE ALL ON public.drive_shares FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.drive_shares TO authenticated;
GRANT ALL ON public.drive_shares TO service_role;

-- L'invito e il rinnovo arrivano mentre l'app è aperta, come per `server_invites` (0003). Il ritiro
-- no: di una riga tolta il realtime dice solo la chiave, e il filtro per destinatario non la vede;
-- chi riceve lo scopre rileggendo, all'avvio e tornando in primo piano.

DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.drive_shares;
  END IF;
END $$;

-- 0007 — Le funzioni di Kagami le esegue solo chi deve (F8.2, T6). Su Supabase e su Hestia ogni
-- funzione nuova di public nasce concessa ad anon e authenticated (privilegi predefiniti), e il
-- `REVOKE ... FROM PUBLIC` delle migrazioni di prima non toglie quelle concessioni: anon poteva
-- chiamare via RPC kagami_me. Qui si tolgono per nome, non con `ALL FUNCTIONS IN SCHEMA`, perché lo
-- schema può ospitare altro. Le funzioni della comunità hanno la loro metà di questa migrazione nel
-- backend della comunità ufficiale (docs/social.md), applicata con lo stesso numero.
--
-- authenticated tiene le funzioni che le regole e i CHECK chiamano (una regola gira coi permessi di chi
-- legge); perde quelle dei trigger, che un trigger esegue comunque. rls-test.sql lo controlla per ogni
-- funzione di public, anche le prossime.

REVOKE EXECUTE ON FUNCTION public.kagami_me(), public.kagami_touch() FROM anon;
REVOKE EXECUTE ON FUNCTION public.kagami_touch() FROM authenticated;

-- 0008 — Un client modificato non deve poter più di quanto l'app chieda (F8.2: T2, T3, T4).
--
-- T3: kagami_me() dava l'indirizzo a chiunque avesse un account con email confermata. Con email e
-- password un indirizzo si «conferma» anche se è di un altro (dipende dal backend), e chi lo registra
-- leggeva inviti e condivisioni della vittima. Ora l'indirizzo c'è solo per un account non anonimo
-- con email confermata e Google come unico provider. È più stretto del server (identity.dart accetta
-- «contiene google»): F8.3 lo allinea. Prima di applicarla a un backend vero va contato chi
-- resterebbe senza indirizzo (R2).
--
-- T2: inviti e condivisioni non avevano limiti. Ora 30 inviti e 30 condivisioni nuove ogni 24 ore per
-- mittente, nel trigger delle quote. Il rinnovo (upsert su un id che esiste) non conta. `at` lo mette
-- il backend sulle righe nuove (scritto dal client aggirerebbe il conteggio) e in update resta quello
-- di prima; `to_email` di un invito non cambia. Resta aperto: cancellare e reinserire.
--
-- T4: `readers.data` non aveva tetto. Il tetto è di 16 MiB sul testo del jsonb, `NOT VALID` perché un
-- backend vero può avere righe oltre (le scritture nuove sì, quelle vecchie no finché non si
-- riscrivono; `VALIDATE CONSTRAINT` dopo averle contate). Misura sintetica, non su un backup vero:
-- ~0,8 MiB con 10k letture e 10k sessioni, ~10 MiB con 100k e 100k. In più al più 2 righe per owner.

CREATE OR REPLACE FUNCTION public.kagami_me() RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT lower(u.email) FROM auth.users u
  WHERE u.id = auth.uid() AND u.email_confirmed_at IS NOT NULL AND u.is_anonymous IS NOT TRUE
    AND u.raw_app_meta_data -> 'providers' = '["google"]'::jsonb
$$;

ALTER TABLE public.readers ADD CONSTRAINT readers_data_size
  CHECK (octet_length(data::text) <= 16 * 1024 * 1024) NOT VALID;

CREATE OR REPLACE FUNCTION public.kagami_quota() RETURNS trigger
  LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  n bigint;
  most int;
BEGIN
  IF TG_OP = 'UPDATE' THEN
    NEW.at := OLD.at;
    IF TG_TABLE_NAME = 'server_invites' AND NEW.to_email IS DISTINCT FROM OLD.to_email THEN
      RAISE EXCEPTION 'il destinatario di un invito non cambia' USING ERRCODE = 'insufficient_privilege';
    END IF;
    RETURN NEW;
  END IF;
  CASE TG_TABLE_NAME
    WHEN 'posts' THEN
      SELECT count(*), 20 INTO n, most FROM public.posts WHERE author = NEW.author AND at > now() - interval '1 day';
    WHEN 'comments' THEN
      SELECT count(*), 60 INTO n, most FROM public.comments WHERE author = NEW.author AND at > now() - interval '1 hour';
    WHEN 'messages' THEN
      SELECT count(*), 60 INTO n, most FROM public.messages WHERE sender = NEW.sender AND at > now() - interval '1 hour';
      IF n < most AND NEW.kind = 'extension' THEN
        -- Una richiesta di proroga al giorno per condivisione.
        SELECT count(*), 1 INTO n, most FROM public.messages
          WHERE sender = NEW.sender AND kind = 'extension' AND share = NEW.share AND at > now() - interval '1 day';
      END IF;
    WHEN 'reports' THEN
      SELECT count(*), 20 INTO n, most FROM public.reports WHERE reporter = NEW.reporter AND at > now() - interval '1 day';
    WHEN 'follows' THEN
      SELECT count(*), 500 INTO n, most FROM public.follows WHERE follower = NEW.follower;
    WHEN 'server_invites' THEN
      NEW.at := now();
      SELECT count(*), 30 INTO n, most FROM public.server_invites
        WHERE from_email = NEW.from_email AND at > now() - interval '1 day'
          AND NOT EXISTS (SELECT 1 FROM public.server_invites o WHERE o.id = NEW.id);
    WHEN 'drive_shares' THEN
      NEW.at := now();
      SELECT count(*), 30 INTO n, most FROM public.drive_shares
        WHERE from_email = NEW.from_email AND at > now() - interval '1 day'
          AND NOT EXISTS (SELECT 1 FROM public.drive_shares o WHERE o.id = NEW.id);
    WHEN 'readers' THEN
      SELECT count(*), 2 INTO n, most FROM public.readers WHERE owner = NEW.owner
        AND NOT EXISTS (SELECT 1 FROM public.readers o WHERE o.id = NEW.id);
  END CASE;
  IF n >= most THEN
    RAISE EXCEPTION 'limite di frequenza' USING ERRCODE = 'insufficient_privilege';
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER server_invites_quota BEFORE INSERT ON public.server_invites
  FOR EACH ROW EXECUTE FUNCTION public.kagami_quota();
CREATE TRIGGER server_invites_keep BEFORE UPDATE ON public.server_invites
  FOR EACH ROW EXECUTE FUNCTION public.kagami_quota();
CREATE TRIGGER drive_shares_quota BEFORE INSERT ON public.drive_shares
  FOR EACH ROW EXECUTE FUNCTION public.kagami_quota();
CREATE TRIGGER drive_shares_keep BEFORE UPDATE ON public.drive_shares
  FOR EACH ROW EXECUTE FUNCTION public.kagami_quota();
CREATE TRIGGER readers_quota BEFORE INSERT ON public.readers
  FOR EACH ROW EXECUTE FUNCTION public.kagami_quota();

-- 0010 — Il permesso di scaricare nella condivisione (F5.17, FASE-5b §4; T21 di F8.2).
--
-- `download` dice se chi riceve può anche scaricare i capitoli sul telefono o solo leggerli in
-- streaming. È un patto fra app, non una protezione: il ruolo `reader` di Drive lascia scaricare a
-- chiunque abbia l'accesso. Lo scrive solo chi condivide (le policy di `drive_shares` non cambiano:
-- chi riceve non ha UPDATE sulla riga); le righe di prima restano «solo streaming».

ALTER TABLE public.drive_shares ADD COLUMN download boolean NOT NULL DEFAULT false;

-- 0011 — Il Kagami Server non riceve più il token della sessione (F8.6, T1).
--
-- Chi invitava una vittima al proprio server e la convinceva ad accettare riceveva il suo token di
-- sessione, e con quello agiva da lei sul backend finché valeva. Ora l'app chiede al backend un
-- biglietto per quel server (kagami_ticket) e manda solo quello; il server chiede al backend di chi è
-- (kagami_ticket_who) con la sola chiave anon. Il biglietto vale dieci minuti e solo per l'`audience`,
-- cioè l'id casuale del server (docs/server-api.md, «Biglietto»): su un altro server e sul backend non
-- apre niente. Del biglietto il backend tiene solo l'impronta.
--
-- Il casuale viene da gen_random_uuid() (nel nucleo da Postgres 13, 122 bit ciascuno): tre fanno 366
-- bit, senza pgcrypto, che su Supabase sta in un altro schema. kagami_ticket_who è la prima funzione
-- concessa ad anon: risponde solo a chi ha già il biglietto, e non elenca niente.

CREATE TABLE public.server_tickets (
  hash bytea PRIMARY KEY,
  uid uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  email text NOT NULL,
  audience text NOT NULL CHECK (audience ~ '^[0-9a-f]{32}$'),
  at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL
);
CREATE INDEX server_tickets_uid_idx ON public.server_tickets (uid, at);
-- RLS accesa e nessuna regola: la toccano solo le due funzioni.
ALTER TABLE public.server_tickets ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.server_tickets FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.kagami_ticket(audience text) RETURNS text
  LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me text := public.kagami_me();
  ticket text;
  n bigint;
BEGIN
  IF me IS NULL THEN
    RAISE EXCEPTION 'serve l''accesso con Google' USING ERRCODE = 'insufficient_privilege';
  END IF;
  IF audience IS NULL OR audience !~ '^[0-9a-f]{32}$' THEN
    RAISE EXCEPTION 'id del server non valido' USING ERRCODE = 'invalid_parameter_value';
  END IF;
  -- I biglietti di più di un'ora fa sono scaduti e non contano per la quota: si tolgono qui.
  DELETE FROM public.server_tickets t WHERE t.at < now() - interval '1 hour';
  SELECT count(*) INTO n FROM public.server_tickets t WHERE t.uid = auth.uid();
  IF n >= 60 THEN
    RAISE EXCEPTION 'limite di frequenza' USING ERRCODE = 'insufficient_privilege';
  END IF;
  ticket := replace(gen_random_uuid()::text || gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
  INSERT INTO public.server_tickets (hash, uid, email, audience, expires_at)
    VALUES (sha256(convert_to(ticket, 'UTF8')), auth.uid(), me, kagami_ticket.audience, now() + interval '10 minutes');
  RETURN ticket;
END $$;

CREATE FUNCTION public.kagami_ticket_who(ticket text, audience text)
  RETURNS TABLE (email text, expires_at timestamptz)
  LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT t.email, t.expires_at FROM public.server_tickets t
  WHERE t.hash = sha256(convert_to(kagami_ticket_who.ticket, 'UTF8'))
    AND t.audience = kagami_ticket_who.audience AND t.expires_at > now()
$$;

REVOKE EXECUTE ON FUNCTION public.kagami_ticket(text), public.kagami_ticket_who(text, text)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.kagami_ticket(text) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.kagami_ticket_who(text, text) TO anon, service_role;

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

-- 0013 — Un biglietto vale per il server a cui l'app parla, non per quello che il server dice di essere
-- (F8.5).
--
-- Con 0011 il biglietto era per l'`audience`, cioè l'id che il server dichiara in `GET /`, che è
-- pubblico. Un server M, a un primo collegamento, dichiarava l'id del server B della vittima, riceveva
-- un biglietto per B e lo ripeteva su B entro dieci minuti agendo come la vittima. Ora il biglietto
-- porta anche l'`origin`, l'indirizzo a cui l'app sta parlando (lo sceglie l'app, non il server), e
-- vale solo se il proprietario del server ha garantito quell'indirizzo per quell'id
-- (kagami_server_origin): il server chiede con l'email del suo proprietario, da KAGAMI_SETUP. Il
-- biglietto chiesto attraverso M porta l'indirizzo di M, che il proprietario di B non ha garantito.
-- Protocollo: docs/server-api.md, «Biglietto».
--
-- Le forme di prima restano per chi non è aggiornato: kagami_ticket(audience) rilascia biglietti senza
-- indirizzo, che il kagami_ticket_who nuovo non accetta; il kagami_ticket_who(ticket, audience) dei
-- server di prima non accetta più quelli con indirizzo, così un biglietto nuovo non si ripete su un
-- server vecchio (che si aggiorna da sé entro un'ora).

ALTER TABLE public.server_tickets ADD COLUMN origin text
  CHECK (origin IS NULL OR (length(origin) < 512 AND origin ~ '^https?://[^/?#@[:space:]]+(/[^?#[:space:]]*)?$'
    AND right(origin, 1) <> '/'));

-- Gli indirizzi garantiti: chi (uid ed email al momento della garanzia) dice che a `origin` risponde il
-- suo server con l'id `audience`. Chiunque può garantirne, ma conta solo la garanzia del proprietario
-- che il server nomina. RLS accesa e nessuna regola: la toccano solo le funzioni.
CREATE TABLE public.server_origins (
  audience text NOT NULL CHECK (audience ~ '^[0-9a-f]{32}$'),
  origin text NOT NULL CHECK (length(origin) < 512 AND origin ~ '^https?://[^/?#@[:space:]]+(/[^?#[:space:]]*)?$'
    AND right(origin, 1) <> '/'),
  uid uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  email text NOT NULL,
  at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (audience, origin, uid)
);
CREATE INDEX server_origins_uid_idx ON public.server_origins (uid);
ALTER TABLE public.server_origins ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.server_origins FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.kagami_server_origin(audience text, origin text) RETURNS void
  LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me text := public.kagami_me();
BEGIN
  IF me IS NULL THEN
    RAISE EXCEPTION 'serve l''accesso con Google' USING ERRCODE = 'insufficient_privilege';
  END IF;
  IF audience IS NULL OR audience !~ '^[0-9a-f]{32}$' OR origin IS NULL
    OR length(origin) >= 512 OR origin !~ '^https?://[^/?#@[:space:]]+(/[^?#[:space:]]*)?$' OR right(origin, 1) = '/' THEN
    RAISE EXCEPTION 'id o indirizzo del server non validi' USING ERRCODE = 'invalid_parameter_value';
  END IF;
  -- Ripetere una garanzia non conta; cento indirizzi per account bastano a chiunque.
  IF NOT EXISTS (SELECT 1 FROM public.server_origins o WHERE o.audience = kagami_server_origin.audience
      AND o.origin = kagami_server_origin.origin AND o.uid = auth.uid())
    AND (SELECT count(*) FROM public.server_origins o WHERE o.uid = auth.uid()) >= 100 THEN
    RAISE EXCEPTION 'troppi indirizzi garantiti' USING ERRCODE = 'insufficient_privilege';
  END IF;
  INSERT INTO public.server_origins (audience, origin, uid, email)
    VALUES (kagami_server_origin.audience, kagami_server_origin.origin, auth.uid(), me)
    ON CONFLICT ON CONSTRAINT server_origins_pkey DO UPDATE SET email = EXCLUDED.email, at = now();
END $$;

CREATE FUNCTION public.kagami_ticket(audience text, origin text) RETURNS text
  LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me text := public.kagami_me();
  ticket text;
  n bigint;
BEGIN
  IF me IS NULL THEN
    RAISE EXCEPTION 'serve l''accesso con Google' USING ERRCODE = 'insufficient_privilege';
  END IF;
  IF audience IS NULL OR audience !~ '^[0-9a-f]{32}$' OR origin IS NULL
    OR length(origin) >= 512 OR origin !~ '^https?://[^/?#@[:space:]]+(/[^?#[:space:]]*)?$' OR right(origin, 1) = '/' THEN
    RAISE EXCEPTION 'id o indirizzo del server non validi' USING ERRCODE = 'invalid_parameter_value';
  END IF;
  DELETE FROM public.server_tickets t WHERE t.at < now() - interval '1 hour';
  SELECT count(*) INTO n FROM public.server_tickets t WHERE t.uid = auth.uid();
  IF n >= 60 THEN
    RAISE EXCEPTION 'limite di frequenza' USING ERRCODE = 'insufficient_privilege';
  END IF;
  ticket := replace(gen_random_uuid()::text || gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
  INSERT INTO public.server_tickets (hash, uid, email, audience, origin, expires_at)
    VALUES (sha256(convert_to(ticket, 'UTF8')), auth.uid(), me, kagami_ticket.audience, kagami_ticket.origin,
      now() + interval '10 minutes');
  RETURN ticket;
END $$;

-- Il server chiede con l'email del suo proprietario: il biglietto vale se il suo indirizzo l'ha
-- garantito lui per questo id.
CREATE FUNCTION public.kagami_ticket_who(ticket text, audience text, owner text)
  RETURNS TABLE (email text, expires_at timestamptz)
  LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT t.email, t.expires_at FROM public.server_tickets t
  WHERE t.hash = sha256(convert_to(kagami_ticket_who.ticket, 'UTF8'))
    AND t.audience = kagami_ticket_who.audience AND t.expires_at > now() AND t.origin IS NOT NULL
    AND EXISTS (SELECT 1 FROM public.server_origins o
      WHERE o.audience = t.audience AND o.origin = t.origin AND o.email = lower(kagami_ticket_who.owner))
$$;

CREATE OR REPLACE FUNCTION public.kagami_ticket_who(ticket text, audience text)
  RETURNS TABLE (email text, expires_at timestamptz)
  LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT t.email, t.expires_at FROM public.server_tickets t
  WHERE t.hash = sha256(convert_to(kagami_ticket_who.ticket, 'UTF8'))
    AND t.audience = kagami_ticket_who.audience AND t.expires_at > now() AND t.origin IS NULL
$$;

REVOKE EXECUTE ON FUNCTION public.kagami_server_origin(text, text), public.kagami_ticket(text, text),
  public.kagami_ticket_who(text, text, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.kagami_server_origin(text, text), public.kagami_ticket(text, text)
  TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.kagami_ticket_who(text, text, text) TO anon, service_role;

-- 0014 — L'id dell'invito a un server contiene il mittente (F8.5).
--
-- L'app calcolava l'id di server_invites da destinatario e indirizzo (sha256("<to>|<url>")): chiunque
-- sapesse a chi e per quale indirizzo il proprietario avrebbe scritto un invito poteva inserire per
-- primo una riga con quell'id e il proprio from_email, e l'upsert del proprietario falliva per sempre
-- (la regola d'aggiornamento non gli lascia toccare la riga di un altro). Ora l'id è
-- sha256("<from_email>|<to_email>|<url>"), i primi 32 caratteri, come drive_shares (0004), e la tabella
-- lo controlla. `NOT VALID` perché un backend vero ha inviti con l'id di prima: restano leggibili e
-- chi manda o chi riceve li toglie ancora; prima di `VALIDATE CONSTRAINT` si contano:
-- SELECT count(*) FROM server_invites WHERE id <> substr(encode(sha256(convert_to(from_email || '|' ||
-- to_email || '|' || url, 'UTF8')), 'hex'), 1, 32).

ALTER TABLE public.server_invites ADD CONSTRAINT server_invites_id CHECK (
  id = substr(encode(sha256(convert_to(from_email || '|' || to_email || '|' || url, 'UTF8')), 'hex'), 1, 32)
) NOT VALID;

-- 0015 — Un indirizzo garantito scade (F8.10).
--
-- Con 0013 una garanzia (kagami_server_origin) valeva per sempre: se il proprietario perdeva un
-- dominio e qualcun altro lo prendeva, i biglietti verso quel dominio restavano validi sul suo server.
-- Ora kagami_ticket_who conta solo le garanzie degli ultimi 90 giorni (`at`). Si rinnova dichiarandola
-- di nuovo: kagami_server_origin aggiorna già `at` su una garanzia esistente, e l'app la ripete al più
-- ogni 7 giorni (ServerAccess, originRenewal) finché il proprietario apre il server. Nessuna colonna
-- nuova. Protocollo: docs/server-api.md, «Biglietto».

CREATE OR REPLACE FUNCTION public.kagami_ticket_who(ticket text, audience text, owner text)
  RETURNS TABLE (email text, expires_at timestamptz)
  LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT t.email, t.expires_at FROM public.server_tickets t
  WHERE t.hash = sha256(convert_to(kagami_ticket_who.ticket, 'UTF8'))
    AND t.audience = kagami_ticket_who.audience AND t.expires_at > now() AND t.origin IS NOT NULL
    AND EXISTS (SELECT 1 FROM public.server_origins o
      WHERE o.audience = t.audience AND o.origin = t.origin AND o.email = lower(kagami_ticket_who.owner)
        AND o.at > now() - interval '90 days')
$$;

-- 0016 — kagami_quota (0008) la esegue solo il trigger, anche dove nasce con la 0008. Su un backend
-- con la comunità nasce prima (0005) e i permessi li toglie la 0007; su uno senza nasce con
-- `CREATE OR REPLACE` nella 0008 e porta le concessioni predefinite: qui si tolgono. Dove sono già
-- tolte non cambia niente.

REVOKE EXECUTE ON FUNCTION public.kagami_quota() FROM PUBLIC, anon, authenticated;
