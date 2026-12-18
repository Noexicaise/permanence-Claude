-- Migration 1.9 : motifs d'absence masqués aux non-administrateurs (appliqué par la base, pas seulement par l'écran)
-- Relançable sans risque. À exécuter AVANT de mettre en ligne l'application 1.9.0.

-- Réglage modifiable depuis Administration (désactivé par défaut)
insert into settings values ('show_absence_reasons', 'false') on conflict (key) do nothing;

create or replace function public.reasons_visible() returns boolean language sql stable security definer set search_path = public as
$$ select coalesce((select (value #>> '{}')::boolean from settings where key = 'show_absence_reasons'), false) $$;

-- Un non-administrateur ne reçoit plus les lignes H (congé), M (maladie), S (syndicat) des AUTRES personnes
drop policy if exists read_all on entries;
drop policy if exists read_entries on entries;
create policy read_entries on entries for select to authenticated using (
  is_member() and (is_manager() or tech_id = (current_tech()).id or code not in ('H','M','S') or reasons_visible())
);

-- Les jours d'absence sans le motif : l'application affiche « Abs. »
create or replace function public.absences_masked() returns table (tech_id uuid, date date)
language sql stable security definer set search_path = public as
$$ select e.tech_id, e.date from entries e where is_member() and e.code in ('H','M','S') $$;
revoke all on function public.absences_masked() from public, anon;
grant execute on function public.absences_masked() to authenticated;
