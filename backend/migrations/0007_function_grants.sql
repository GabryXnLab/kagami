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
