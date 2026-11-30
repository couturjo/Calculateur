-- Le profil d'entraîneur est réservé aux membres authentifiés du pool.
-- RLS limite ensuite la lecture aux membres actifs et les écritures au DG propriétaire/admin.
revoke all on table public.dg_coaches from anon;
grant select, insert, update, delete on table public.dg_coaches to authenticated;
grant select, insert, update, delete on table public.dg_coaches to service_role;
