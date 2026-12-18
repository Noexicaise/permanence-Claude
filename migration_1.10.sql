-- Migration 1.10 : masquer des personnes de la vue Semaine (réglage par un administrateur)
alter table technicians add column if not exists hide_week boolean not null default false;
