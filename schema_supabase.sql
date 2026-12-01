-- MINISTÉRIO ADONAI | Controle de entrada da Confraternização do Sítio
-- Execute no SQL Editor do projeto Supabase.
create extension if not exists pgcrypto;

create table if not exists public.ad_guests (
  id uuid primary key default gen_random_uuid(),
  event_id text not null,
  number integer not null,
  name text not null,
  group_name text not null,
  is_child boolean not null default false,
  unique(event_id, number),
  unique(event_id, name, group_name)
);

create table if not exists public.ad_attendance (
  id uuid primary key default gen_random_uuid(),
  event_id text not null,
  guest_id uuid not null references public.ad_guests(id) on delete cascade,
  checked_in_by uuid not null references auth.users(id),
  checked_in_at timestamptz not null default now(),
  unique(event_id, guest_id)
);

alter table public.ad_guests enable row level security;
alter table public.ad_attendance enable row level security;

-- Garante que o papel autenticado possa consultar e registrar presença.
grant usage on schema public to authenticated;
grant select on public.ad_guests to authenticated;
grant select, insert, delete on public.ad_attendance to authenticated;

drop policy if exists "authenticated read guests" on public.ad_guests;
create policy "authenticated read guests" on public.ad_guests
for select to authenticated using (true);

drop policy if exists "authenticated read attendance" on public.ad_attendance;
create policy "authenticated read attendance" on public.ad_attendance
for select to authenticated using (true);

drop policy if exists "authenticated insert attendance" on public.ad_attendance;
create policy "authenticated insert attendance" on public.ad_attendance
for insert to authenticated with check (checked_in_by = auth.uid());

drop policy if exists "authenticated delete attendance" on public.ad_attendance;
create policy "authenticated delete attendance" on public.ad_attendance
for delete to authenticated using (true);

-- Inclui a tabela na publicação usada pelo canal de atualizações em tempo real.
do $$
begin
  alter publication supabase_realtime add table public.ad_attendance;
exception when duplicate_object then null;
end $$;

-- Ative Realtime para a tabela ad_attendance no painel Database > Publications.
-- Inserção dos convidados será feita pelo arquivo seed_guests.sql.
