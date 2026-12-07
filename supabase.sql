-- Jalankan dalam Supabase > SQL Editor
create table if not exists public.papers (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  authors text,
  year text,
  category text,
  abstract text,
  file_path text not null,
  file_name text,
  created_at timestamptz default now()
);
create table if not exists public.admins (email text primary key);
alter table public.papers enable row level security;
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql security definer set search_path = public as $$
  select exists (select 1 from public.admins where email = auth.jwt() ->> 'email')
$$;

create policy "papers_read" on public.papers for select to anon, authenticated using (true);
create policy "papers_insert" on public.papers for insert to authenticated with check (public.is_admin());
create policy "papers_delete" on public.papers for delete to authenticated using (public.is_admin());

insert into storage.buckets (id, name, public) values ('papers', 'papers', true) on conflict (id) do nothing;
create policy "papers_files_insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'papers' and public.is_admin());
create policy "papers_files_delete" on storage.objects for delete to authenticated
  using (bucket_id = 'papers' and public.is_admin());

-- GANTI dengan e-mel admin sebenar:
insert into public.admins (email) values ('emel-admin@contoh.com');

-- ===== Tambahan CMS (sudah dijalankan pada projek indec-malaysia) =====
alter table public.papers add column if not exists ref_code text, add column if not exists published_on text, add column if not exists doc_type text;
alter table public.papers alter column file_path drop not null;
create policy "papers_update" on public.papers for update to authenticated using (public.is_admin()) with check (public.is_admin());

create table public.site_content (key text primary key, value text not null, updated_at timestamptz default now());
alter table public.site_content enable row level security;
create policy "content_read" on public.site_content for select to anon, authenticated using (true);
create policy "content_insert" on public.site_content for insert to authenticated with check (public.is_admin());
create policy "content_update" on public.site_content for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "content_delete" on public.site_content for delete to authenticated using (public.is_admin());

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  name text, email text, purpose text,
  body text not null check (char_length(body) between 1 and 5000),
  created_at timestamptz default now()
);
alter table public.messages enable row level security;
create policy "messages_send" on public.messages for insert to anon, authenticated with check (char_length(body) between 1 and 5000);
create policy "messages_read" on public.messages for select to authenticated using (public.is_admin());
create policy "messages_delete" on public.messages for delete to authenticated using (public.is_admin());
