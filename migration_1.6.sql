-- Migration 1.6 : comptes créés côté base, mot de passe par défaut, réinitialisation par les responsables
-- Prérequis : migration_1.3.sql (colonne must_change). Relançable sans risque.

-- Le mot de passe par défaut vit dans une table inaccessible depuis le site (RLS sans aucune politique)
create table if not exists app_secrets (key text primary key, value text not null);
alter table app_secrets enable row level security;
revoke all on app_secrets from anon, authenticated;

-- Tant que le mot de passe n'est pas changé, le compte n'a accès à AUCUNE donnée
create or replace function public.current_tech() returns technicians language sql stable security definer set search_path = public as
$$ select * from technicians where active and not must_change and lower(email) = lower(auth.jwt() ->> 'email') limit 1 $$;

create or replace function public.my_status() returns boolean language sql stable security definer set search_path = public as
$$ select coalesce((select must_change from technicians where lower(email) = lower(auth.jwt() ->> 'email') limit 1), false) $$;

-- Nom Prénom → prenom.nom@sfpd.fgov.be (accents retirés ; dernier mot = prénom)
create or replace function public.suggest_email(n text) returns text language plpgsql immutable as $$
declare a text[]; p text; l text;
begin
  a := regexp_split_to_array(trim(regexp_replace(translate(lower(n), 'àâäáãåéèêëíìîïóòôöõúùûüçñ', 'aaaaaaeeeeiiiiooooouuuucn'), '\s+', ' ', 'g')), ' ');
  p := regexp_replace(a[array_length(a, 1)], '[^a-z0-9-]', '', 'g');
  l := regexp_replace(array_to_string(a[1:array_length(a, 1) - 1], ''), '[^a-z0-9-]', '', 'g');
  return case when l = '' then p else p || '.' || l end || '@sfpd.fgov.be';
end $$;

-- Interne : crée le compte (mot de passe par défaut, changement obligatoire). Non appelable depuis le site.
create or replace function public.provision_user(tid uuid) returns text language plpgsql security definer set search_path = public, auth, extensions as $$
declare t technicians; pw text; em text; uid uuid := gen_random_uuid();
begin
  select * into t from technicians where id = tid;
  if not found then raise exception 'Technicien introuvable'; end if;
  select value into pw from app_secrets where key = 'default_password';
  if pw is null then raise exception 'Mot de passe par défaut non défini (table app_secrets)'; end if;
  em := lower(coalesce(nullif(trim(t.email), ''), suggest_email(t.name)));
  if t.email is distinct from em then update technicians set email = em where id = tid; end if;
  if exists (select 1 from auth.users where lower(email) = em) then return 'existe déjà : ' || em; end if;
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
                          created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change)
  values ('00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', em, crypt(pw, gen_salt('bf')), now(),
          '{"provider":"email","providers":["email"]}', '{}', now(), now(), '', '', '', '');
  insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
  values (gen_random_uuid(), uid, uid::text, jsonb_build_object('sub', uid::text, 'email', em, 'email_verified', true), 'email', now(), now(), now());
  update technicians set must_change = true where id = tid;
  return 'créé : ' || em;
end $$;

create or replace function public.provision_all() returns text language plpgsql security definer set search_path = public as $$
declare r record; n int := 0;
begin
  for r in select id from technicians where active order by sort, name loop
    if provision_user(r.id) like 'créé%' then n := n + 1; end if;
  end loop;
  return n || ' compte(s) créé(s)';
end $$;

-- Appelables par les responsables depuis Administration
create or replace function public.admin_create_user(tid uuid) returns text language plpgsql security definer set search_path = public as $$
begin if not is_manager() then raise exception 'Réservé aux responsables'; end if; return provision_user(tid); end $$;

create or replace function public.admin_provision_missing() returns text language plpgsql security definer set search_path = public as $$
begin if not is_manager() then raise exception 'Réservé aux responsables'; end if; return provision_all(); end $$;

create or replace function public.admin_add_technician(n text, lang text, rl text) returns text language plpgsql security definer set search_path = public as $$
declare tid uuid;
begin
  if not is_manager() then raise exception 'Réservé aux responsables'; end if;
  insert into technicians (name, language, role, sort)
  values (trim(n), upper(lang), upper(rl), coalesce((select max(sort) + 1 from technicians), 0)) returning id into tid;
  return provision_user(tid);
end $$;

create or replace function public.admin_reset_password(tid uuid) returns text language plpgsql security definer set search_path = public, auth, extensions as $$
declare t technicians; pw text; uid uuid;
begin
  if not is_manager() then raise exception 'Réservé aux responsables'; end if;
  select * into t from technicians where id = tid;
  select id into uid from auth.users where lower(email) = lower(t.email);
  if uid is null then raise exception 'Aucun compte pour cette adresse'; end if;
  select value into pw from app_secrets where key = 'default_password';
  if pw is null then raise exception 'Mot de passe par défaut non défini (table app_secrets)'; end if;
  update auth.users set encrypted_password = crypt(pw, gen_salt('bf')), updated_at = now() where id = uid;
  delete from auth.sessions where user_id = uid;   -- déconnecte la personne
  update technicians set must_change = true where id = tid;
  return 'mot de passe réinitialisé : ' || t.email;
end $$;

create or replace function public.admin_accounts() returns text[] language plpgsql security definer set search_path = public, auth as $$
begin
  if not is_manager() then raise exception 'Réservé aux responsables'; end if;
  return coalesce((select array_agg(lower(email)::text) from auth.users), '{}');
end $$;

-- Droits : les fonctions internes ne sont pas appelables depuis le site
revoke all on function public.provision_user(uuid), public.provision_all() from public, anon, authenticated;
revoke all on function public.admin_create_user(uuid), public.admin_provision_missing(), public.admin_add_technician(text, text, text),
  public.admin_reset_password(uuid), public.admin_accounts() from public, anon;
grant execute on function public.admin_create_user(uuid), public.admin_provision_missing(), public.admin_add_technician(text, text, text),
  public.admin_reset_password(uuid), public.admin_accounts(), public.my_status(), public.suggest_email(text) to authenticated;

-- ===== À FAIRE UNE FOIS, À LA MAIN (ne pas enregistrer le mot de passe dans un fichier) =====
-- 1) insert into app_secrets (key, value) values ('default_password', '<mot de passe par défaut>')
--      on conflict (key) do update set value = excluded.value;
-- 2) update technicians set email = suggest_email(name) where email is null;
--    select name, email from technicians order by sort;      -- VÉRIFIER / corriger les adresses
-- 3) select provision_all();                                  -- crée les comptes manquants
