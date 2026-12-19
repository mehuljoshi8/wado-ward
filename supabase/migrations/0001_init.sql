-- Wado Ward: closets in Supabase.
-- Run once in the Supabase dashboard (SQL Editor -> New query -> paste -> Run),
-- or with the Supabase CLI: `supabase db push`.

-- Garments ---------------------------------------------------------------

create table if not exists public.garments (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name        text not null check (char_length(name) between 1 and 60),
  kind        text not null check (kind in ('tShirt', 'dressShirt', 'hoodie', 'pants', 'jacket', 'shoes')),
  color_hex   text not null check (color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  image_path  text not null,
  created_at  timestamptz not null default now()
);

create index if not exists garments_user_created_idx
  on public.garments (user_id, created_at desc);

-- Each signed-in user sees and changes only their own rows.
alter table public.garments enable row level security;

create policy "garments: read own"   on public.garments
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "garments: insert own" on public.garments
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "garments: update own" on public.garments
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "garments: delete own" on public.garments
  for delete to authenticated using ((select auth.uid()) = user_id);

-- Cut-out images ---------------------------------------------------------
-- Private bucket. Files live at "<user id>/<garment id>.png".

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('garments', 'garments', false, 5242880, array['image/png'])
on conflict (id) do nothing;

create policy "garment images: read own" on storage.objects
  for select to authenticated
  using (bucket_id = 'garments' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "garment images: upload own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'garments' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "garment images: delete own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'garments' and (storage.foldername(name))[1] = (select auth.uid())::text);
