-- Permanences : schéma Supabase (à exécuter dans SQL Editor)
create table technicians (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  language text not null default 'FR' check (language in ('FR','NL')),
  role text not null default 'HELPDESK' check (role in ('HELPDESK','AMG','OTHER')),
  email text,
  is_manager boolean not null default false,
  active boolean not null default true,
  sort int not null default 0
);
create unique index technicians_email_uq on technicians (lower(email)) where email is not null;

create table entries (
  tech_id uuid not null references technicians(id) on delete cascade,
  date date not null,
  code text not null check (code in ('AM','PM','ALL','TW','N','PT','H','B','M','S','TR','R')),
  updated_at timestamptz not null default now(),
  primary key (tech_id, date)
);
create table holidays (date date primary key, label text not null);
create table settings (key text primary key, value jsonb not null);
insert into settings values ('min_am','2'),('min_pm','1');

-- Qui est qui (d'après l'e-mail de connexion)
create function public.current_tech() returns technicians language sql stable security definer set search_path = public as
$$ select * from technicians where active and lower(email) = lower(auth.jwt() ->> 'email') limit 1 $$;
create function public.is_member()  returns boolean language sql stable security definer set search_path = public as $$ select (current_tech()).id is not null $$;
create function public.is_manager() returns boolean language sql stable security definer set search_path = public as $$ select coalesce((current_tech()).is_manager, false) $$;

alter table technicians enable row level security;
alter table entries     enable row level security;
alter table holidays    enable row level security;
alter table settings    enable row level security;

create policy read_all  on technicians for select to authenticated using (is_member());
create policy read_all  on entries     for select to authenticated using (is_member());
create policy read_all  on holidays    for select to authenticated using (is_member());
create policy read_all  on settings    for select to authenticated using (is_member());
create policy mgr_write on technicians for all to authenticated using (is_manager()) with check (is_manager());
create policy mgr_write on holidays    for all to authenticated using (is_manager()) with check (is_manager());
create policy mgr_write on settings    for all to authenticated using (is_manager()) with check (is_manager());
-- Chacun saisit ses propres jours ; un responsable saisit pour tout le monde
create policy own_write on entries for all to authenticated
  using (is_manager() or tech_id = (current_tech()).id)
  with check (is_manager() or tech_id = (current_tech()).id);

-- Temps réel
alter publication supabase_realtime add table entries, technicians, holidays, settings;
