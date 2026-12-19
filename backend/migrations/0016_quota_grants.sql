-- 0016 — kagami_quota (0008) la esegue solo il trigger, anche dove nasce con la 0008. Su un backend
-- con la comunità nasce prima (0005) e i permessi li toglie la 0007; su uno senza nasce con
-- `CREATE OR REPLACE` nella 0008 e porta le concessioni predefinite: qui si tolgono. Dove sono già
-- tolte non cambia niente.

REVOKE EXECUTE ON FUNCTION public.kagami_quota() FROM PUBLIC, anon, authenticated;
