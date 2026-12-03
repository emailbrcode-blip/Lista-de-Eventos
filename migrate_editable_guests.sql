-- Execute UMA VEZ no Supabase SQL Editor para atualizar a lista já publicada.
-- Permite nomes repetidos e habilita inclusão, edição e exclusão pela equipe autenticada.
alter table public.ad_guests
  drop constraint if exists ad_guests_event_id_name_group_name_key;

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.ad_guests to authenticated;

drop policy if exists "authenticated read guests" on public.ad_guests;
create policy "authenticated read guests" on public.ad_guests
  for select to authenticated using (true);
drop policy if exists "authenticated insert guests" on public.ad_guests;
create policy "authenticated insert guests" on public.ad_guests
  for insert to authenticated with check (true);
drop policy if exists "authenticated update guests" on public.ad_guests;
create policy "authenticated update guests" on public.ad_guests
  for update to authenticated using (true) with check (true);
drop policy if exists "authenticated delete guests" on public.ad_guests;
create policy "authenticated delete guests" on public.ad_guests
  for delete to authenticated using (true);

do $$
begin
  begin
    alter publication supabase_realtime add table public.ad_guests;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.ad_attendance;
  exception when duplicate_object then null;
  end;
end $$;

-- Correções solicitadas: substituição em Família 17, remoção da Verônica e novos convidados.
update public.ad_guests
  set name = 'AGATHA'
  where event_id = 'adonai-sitio-2026-12-05'
    and name = 'LÚCIA MARIA' and group_name = 'FAMÍLIA 17';

delete from public.ad_guests
  where event_id = 'adonai-sitio-2026-12-05'
    and name = 'VERÔNICA' and group_name = 'INDIVIDUAIS';

insert into public.ad_guests (event_id, number, name, group_name, is_child) values
  ('adonai-sitio-2026-12-05', 154, 'Josué Franco dos Santos', 'FAMÍLIA 22', false),
  ('adonai-sitio-2026-12-05', 155, 'Edna J. Da Silva Franco', 'FAMÍLIA 22', false),
  ('adonai-sitio-2026-12-05', 156, 'Davi kalebe Franco dos Santos', 'FAMÍLIA 22', false)
on conflict (event_id, number) do update
  set name = excluded.name, group_name = excluded.group_name, is_child = excluded.is_child;
