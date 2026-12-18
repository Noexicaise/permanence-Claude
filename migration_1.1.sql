-- Migration 1.1 : à exécuter APRÈS schema.sql et seed.sql
alter table entries add column if not exists updated_by uuid;
insert into settings values ('lock_until', '""') on conflict do nothing;

create table entries_log (id bigserial primary key, at timestamptz not null default now(), by_name text, action text, tech_id uuid, date date, old_code text, new_code text);
alter table entries_log enable row level security;
create policy mgr_read on entries_log for select to authenticated using (is_manager());

create function public.entries_guard() returns trigger language plpgsql security definer set search_path = public as $$
declare d date := coalesce(new.date, old.date); lk date;
begin
  select nullif(value #>> '{}', '')::date into lk from settings where key = 'lock_until';
  if lk is not null and d <= lk and not is_manager() then raise exception 'Période verrouillée jusqu''au %', lk; end if;
  if tg_op = 'DELETE' then return old; end if;
  if extract(isodow from new.date) > 5 then raise exception 'Week-end : saisie impossible'; end if;
  if exists (select 1 from holidays h where h.date = new.date) then raise exception 'Jour férié : saisie impossible'; end if;
  new.updated_at := now(); new.updated_by := (current_tech()).id;
  return new;
end $$;
create trigger entries_guard before insert or update or delete on entries for each row execute function entries_guard();

create function public.entries_audit() returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into entries_log (by_name, action, tech_id, date, old_code, new_code)
  values ((current_tech()).name, tg_op, coalesce(new.tech_id, old.tech_id), coalesce(new.date, old.date), old.code, new.code);
  return null;
end $$;
create trigger entries_audit after insert or update or delete on entries for each row execute function entries_audit();
