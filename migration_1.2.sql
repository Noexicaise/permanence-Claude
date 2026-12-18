-- Migration 1.2 : échange de permanences (à exécuter après migration_1.1.sql)
create table swaps (
  id bigserial primary key,
  from_tech uuid not null references technicians(id) on delete cascade,
  to_tech   uuid not null references technicians(id) on delete cascade,
  date_from date not null,          -- permanence cédée par from_tech
  date_to   date,                   -- permanence rendue par to_tech (vide = simple cession)
  status text not null default 'pending' check (status in ('pending','accepted','declined','cancelled')),
  created_at timestamptz not null default now());
alter table swaps enable row level security;
create policy swaps_read on swaps for select to authenticated
  using (is_manager() or from_tech = (current_tech()).id or to_tech = (current_tech()).id);
create policy swaps_propose on swaps for insert to authenticated
  with check (from_tech = (current_tech()).id and status = 'pending');

create function public.answer_swap(sid bigint, accept boolean) returns void
language plpgsql security definer set search_path = public as $$
declare s swaps; a text; b text; me uuid := (current_tech()).id;
begin
  select * into s from swaps where id = sid and status = 'pending';
  if not found then raise exception 'Demande introuvable'; end if;
  if me is distinct from s.to_tech and me is distinct from s.from_tech and not is_manager() then raise exception 'Non autorisé'; end if;
  if not accept then
    update swaps set status = case when me = s.from_tech then 'cancelled' else 'declined' end where id = sid; return;
  end if;
  if me is distinct from s.to_tech and not is_manager() then raise exception 'Seul le destinataire peut accepter'; end if;
  select code into a from entries where tech_id = s.from_tech and date = s.date_from;
  if a is null or a not in ('AM','PM','ALL') then raise exception 'La permanence proposée a changé'; end if;
  if exists (select 1 from entries where tech_id = s.to_tech and date = s.date_from) then raise exception 'Le destinataire a déjà une saisie ce jour-là'; end if;
  if s.date_to is not null then
    select code into b from entries where tech_id = s.to_tech and date = s.date_to;
    if b is null or b not in ('AM','PM','ALL') then raise exception 'La permanence en retour a changé'; end if;
    if exists (select 1 from entries where tech_id = s.from_tech and date = s.date_to) then raise exception 'Le demandeur a déjà une saisie à cette date'; end if;
    delete from entries where tech_id = s.to_tech and date = s.date_to;
    insert into entries (tech_id, date, code) values (s.from_tech, s.date_to, b);
  end if;
  delete from entries where tech_id = s.from_tech and date = s.date_from;
  insert into entries (tech_id, date, code) values (s.to_tech, s.date_from, a);
  update swaps set status = 'accepted' where id = sid;
end $$;
alter publication supabase_realtime add table swaps;
