# Daily Prompter
Teleprompter fürs Handy: Texte zum Einsprechen als Liste, Mikrofontest mit Wellenform, ablesen, aufnehmen, an den Mac senden. Daneben bleibt das eigene Skript mit Teilen über die Dateien-App.

- **Einrichten (einmal):** `supabase-prompter.sql` im Supabase-SQL-Editor des Projekts „Privat“ ausführen. Kein Geheimnis in der Datei. Bis dahin zeigt die App „Datenbank noch nicht eingerichtet“.
- **Anmeldung:** dieselbe wie in Jarvis (gleicher Speicherplatz `jarvis.sitzung.v1`).
- **Status:** nicht eingesprochen → eingesprochen → erledigt. Senden setzt „eingesprochen“, das fertige Video „erledigt“, von Hand geht jeder Wechsel.
- **Mac-Seite:** `Videos/news-channel/scripts/prompter_sync.py`, beschrieben im README dort.
- Dateien: `daten.js` (Anmeldung, Datenbank), `app.js` (Liste, Teleprompter, Aufnahme), `config.js` (Adresse, öffentlicher Schlüssel).
- **Lange Folgen:** je Kapitel ein eigener Text mit Kennung `wwew_001_t3` und Titel „Folge · Teil 3 von 8: Kapitel“. Die App bündelt sie zu einem Eintrag, keine Änderung an der Datenbank nötig.
- Aufnahmen: 96 kbit/s, höchstens 10 MB (10 Minuten sind rund 7 MB), der Mac leert den Ton in der Datenbank nach dem Abholen. Nie ins Repo.
