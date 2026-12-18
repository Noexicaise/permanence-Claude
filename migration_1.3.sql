-- Migration 1.3 : changement de mot de passe obligatoire à la première connexion
-- (relançable sans risque)
alter table technicians add column if not exists must_change boolean not null default false;

-- Appelée par l'app après le changement : ne modifie que la fiche de la personne connectée
create or replace function public.password_changed() returns void language sql security definer set search_path = public as
$$ update technicians set must_change = false where lower(email) = lower(auth.jwt() ->> 'email') $$;
