# Daily Prompter
Teleprompter fürs Handy: Texte zum Einsprechen als Liste, Mikrofontest mit Wellenform, ablesen, aufnehmen, an den Mac senden. Daneben bleibt das eigene Skript mit Teilen über die Dateien-App.

- **Einrichten (einmal):** `supabase-prompter.sql` im Supabase-SQL-Editor des Projekts „Privat“ ausführen. Kein Geheimnis in der Datei. Bis dahin zeigt die App „Datenbank noch nicht eingerichtet“.
- **Anmeldung:** dieselbe wie in Jarvis (gleicher Speicherplatz `jarvis.sitzung.v1`).
- **Status:** nicht eingesprochen → eingesprochen → erledigt. Senden setzt „eingesprochen“, das fertige Video „erledigt“, von Hand geht jeder Wechsel.
- **Mac-Seite:** `Videos/news-channel/scripts/prompter_sync.py`, beschrieben im README dort.
- Dateien: `daten.js` (Anmeldung, Datenbank), `app.js` (Liste, Teleprompter, Aufnahme), `config.js` (Adresse, öffentlicher Schlüssel).
- Aufnahmen: höchstens 10 MB, der Mac leert den Ton in der Datenbank nach dem Abholen. Nie ins Repo.
