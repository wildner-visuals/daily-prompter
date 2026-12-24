-- Daily Prompter: Texte (Mac -> Handy) und Aufnahmen (Handy -> Mac).
-- Einmal im Supabase-SQL-Editor des Projekts „Privat“ ausführen. Darf wiederholt werden, löscht nichts.
-- Voraussetzung: supabase-auftraege.sql von Jarvis ist eingerichtet. Von dort kommt die Prüfung des
-- Mac-Schlüssels (jarvis_auftrag_pruefen). Hier steht deshalb kein Geheimnis und auch kein Hash.

create table if not exists public.prompter_texte (
  id text primary key,                       -- wie die Folge, z. B. episode_038
  titel text not null,
  kanal text not null default '',
  hinweis text not null default '',          -- z. B. „geplant 24.12., 19:30 Uhr“
  szenen jsonb not null default '[]'::jsonb, -- [{"id":"s1","text":"..."}]
  status text not null default 'offen' check (status in ('offen', 'eingesprochen', 'erledigt')),
  verarbeitung text not null default '' check (verarbeitung in ('', 'gesendet', 'laeuft', 'fertig', 'fehler')),
  meldung text not null default '',
  erstellt timestamptz not null default now(),
  aktualisiert timestamptz not null default now()
);

create table if not exists public.prompter_aufnahmen (
  id bigint generated always as identity primary key,
  text_id text not null references public.prompter_texte (id) on delete cascade,
  typ text not null default 'audio/mp4' check (typ ~ '^audio/[a-z0-9.+-]{1,30}$'),
  mikrofon text not null default '' check (length(mikrofon) <= 200),
  daten text check (length(daten) between 1 and 14000000),   -- Base64, also höchstens rund 10 MB Ton; leer, sobald der Mac sie hat
  geholt boolean not null default false,
  erstellt timestamptz not null default now()
);

alter table public.prompter_texte enable row level security;
alter table public.prompter_aufnahmen enable row level security;

-- Die App darf nur: Texte lesen, den Status abhaken, eine Aufnahme anlegen.
revoke all on public.prompter_texte, public.prompter_aufnahmen from anon, authenticated;
grant select on public.prompter_texte to authenticated;
grant update (status) on public.prompter_texte to authenticated;
grant insert (text_id, typ, mikrofon, daten) on public.prompter_aufnahmen to authenticated;

drop policy if exists "pan liest Texte" on public.prompter_texte;
create policy "pan liest Texte" on public.prompter_texte for select to authenticated
  using ((auth.jwt() ->> 'email') = 'pan@haushalt.local');

drop policy if exists "pan hakt Texte ab" on public.prompter_texte;
create policy "pan hakt Texte ab" on public.prompter_texte for update to authenticated
  using ((auth.jwt() ->> 'email') = 'pan@haushalt.local')
  with check ((auth.jwt() ->> 'email') = 'pan@haushalt.local');

drop policy if exists "pan sendet Aufnahme" on public.prompter_aufnahmen;
create policy "pan sendet Aufnahme" on public.prompter_aufnahmen for insert to authenticated
  with check ((auth.jwt() ->> 'email') = 'pan@haushalt.local');

-- Aufnahme angekommen: der Text gilt als eingesprochen
create or replace function public.prompter_aufnahme_neu() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update public.prompter_texte
     set status = 'eingesprochen', verarbeitung = 'gesendet', meldung = '', aktualisiert = now()
   where id = new.text_id;
  return new;
end $$;
drop trigger if exists prompter_aufnahme_neu on public.prompter_aufnahmen;
create trigger prompter_aufnahme_neu after insert on public.prompter_aufnahmen
  for each row execute function public.prompter_aufnahme_neu();

-- ---------- Funktionen für den Mac (nur mit seinem Schlüssel) ----------

-- Text einstellen oder ändern. Der abgehakte Status bleibt dabei erhalten.
create or replace function public.prompter_text_setzen(geheimnis text, eintrag jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform public.jarvis_auftrag_pruefen(geheimnis);
  insert into public.prompter_texte (id, titel, kanal, hinweis, szenen)
  values (eintrag ->> 'id', eintrag ->> 'titel', coalesce(eintrag ->> 'kanal', ''),
          coalesce(eintrag ->> 'hinweis', ''), coalesce(eintrag -> 'szenen', '[]'::jsonb))
  on conflict (id) do update
     set titel = excluded.titel, kanal = excluded.kanal, hinweis = excluded.hinweis,
         szenen = excluded.szenen, aktualisiert = now();
end $$;

create or replace function public.prompter_liste(geheimnis text) returns setof public.prompter_texte
language plpgsql security definer set search_path = public as $$
begin
  perform public.jarvis_auftrag_pruefen(geheimnis);
  return query select * from public.prompter_texte order by erstellt;
end $$;

-- Älteste noch nicht geholte Aufnahme
create or replace function public.prompter_aufnahme_holen(geheimnis text) returns setof public.prompter_aufnahmen
language plpgsql security definer set search_path = public as $$
begin
  perform public.jarvis_auftrag_pruefen(geheimnis);
  return query select * from public.prompter_aufnahmen where not geholt order by id limit 1;
end $$;

-- Erst rufen, wenn die Datei auf dem Mac liegt: danach ist der Ton nicht mehr in der Datenbank
create or replace function public.prompter_aufnahme_geholt(geheimnis text, aufnahme_id bigint) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform public.jarvis_auftrag_pruefen(geheimnis);
  update public.prompter_aufnahmen set geholt = true, daten = null where id = aufnahme_id;
end $$;

-- Stand der Verarbeitung. „fertig“ hakt den Text ab.
create or replace function public.prompter_stand(geheimnis text, folge text, neuer_stand text, neue_meldung text) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform public.jarvis_auftrag_pruefen(geheimnis);
  update public.prompter_texte
     set verarbeitung = neuer_stand, meldung = left(coalesce(neue_meldung, ''), 500), aktualisiert = now(),
         status = case when neuer_stand = 'fertig' then 'erledigt' else status end
   where id = folge;
end $$;

revoke all on function public.prompter_aufnahme_neu() from public, anon, authenticated;
revoke all on function public.prompter_text_setzen(text, jsonb) from public;
revoke all on function public.prompter_liste(text) from public;
revoke all on function public.prompter_aufnahme_holen(text) from public;
revoke all on function public.prompter_aufnahme_geholt(text, bigint) from public;
revoke all on function public.prompter_stand(text, text, text, text) from public;
grant execute on function public.prompter_text_setzen(text, jsonb) to anon, authenticated;
grant execute on function public.prompter_liste(text) to anon, authenticated;
grant execute on function public.prompter_aufnahme_holen(text) to anon, authenticated;
grant execute on function public.prompter_aufnahme_geholt(text, bigint) to anon, authenticated;
grant execute on function public.prompter_stand(text, text, text, text) to anon, authenticated;

notify pgrst, 'reload schema';
