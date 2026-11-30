-- Le profil d'entraîneur est réservé aux membres authentifiés du pool.
-- Les permissions SQL sont limitées au CRUD nécessaire; RLS restreint ensuite les lignes.
revoke all on table public.dg_coaches from anon, authenticated, service_role;
grant select, insert, update, delete on table public.dg_coaches to authenticated;
grant select, insert, update, delete on table public.dg_coaches to service_role;
