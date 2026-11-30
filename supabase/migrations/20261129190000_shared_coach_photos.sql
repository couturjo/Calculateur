-- Partage des photos d'entraîneurs par DG.
-- À appliquer uniquement lors du passage en production du prototype.
-- La table est exposée au client par le Data API : vérifier aussi
-- que public.dg_coaches est activée dans Supabase > API Settings > Exposed schemas/tables.

create table if not exists public.dg_coaches (
  dg_name text primary key,
  coach_name text not null default '',
  photo_path text,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

alter table public.dg_coaches enable row level security;
grant select, insert, update, delete on public.dg_coaches to authenticated;

drop policy if exists "Pool members can view coach profiles" on public.dg_coaches;
create policy "Pool members can view coach profiles"
on public.dg_coaches for select to authenticated
using (
  exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid()) and pm.active = true
  )
);

drop policy if exists "DG owners and admins can insert coach profiles" on public.dg_coaches;
create policy "DG owners and admins can insert coach profiles"
on public.dg_coaches for insert to authenticated
with check (
  exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = dg_coaches.dg_name)
  )
);

drop policy if exists "DG owners and admins can update coach profiles" on public.dg_coaches;
create policy "DG owners and admins can update coach profiles"
on public.dg_coaches for update to authenticated
using (
  exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = dg_coaches.dg_name)
  )
)
with check (
  exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = dg_coaches.dg_name)
  )
);

drop policy if exists "DG owners and admins can delete coach profiles" on public.dg_coaches;
create policy "DG owners and admins can delete coach profiles"
on public.dg_coaches for delete to authenticated
using (
  exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = dg_coaches.dg_name)
  )
);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('coach-photos', 'coach-photos', true, 5242880, array['image/jpeg'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

-- Autorise uniquement le DG propriétaire ou un administrateur à créer/remplacer
-- un fichier dans le dossier correspondant au nom exact du DG.
drop policy if exists "DG owners and admins can upload coach photos" on storage.objects;
create policy "DG owners and admins can upload coach photos"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'coach-photos'
  and exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = (storage.foldername(name))[1])
  )
);

drop policy if exists "DG owners and admins can read coach objects for updates" on storage.objects;
create policy "DG owners and admins can read coach objects for updates"
on storage.objects for select to authenticated
using (
  bucket_id = 'coach-photos'
  and exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = (storage.foldername(name))[1])
  )
);

drop policy if exists "DG owners and admins can update coach photos" on storage.objects;
create policy "DG owners and admins can update coach photos"
on storage.objects for update to authenticated
using (
  bucket_id = 'coach-photos'
  and exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = (storage.foldername(name))[1])
  )
)
with check (
  bucket_id = 'coach-photos'
  and exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = (storage.foldername(name))[1])
  )
);

drop policy if exists "DG owners and admins can delete coach photos" on storage.objects;
create policy "DG owners and admins can delete coach photos"
on storage.objects for delete to authenticated
using (
  bucket_id = 'coach-photos'
  and exists (
    select 1 from public.pool_members pm
    where pm.user_id = (select auth.uid())
      and pm.active = true
      and (pm.role = 'admin' or pm.dg_name = (storage.foldername(name))[1])
  )
);
