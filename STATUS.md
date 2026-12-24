## 24.12.2026: Fehlerbehebung (prompter-v13)
- „Neu“ stoppt die Wiedergabe, Abbrechen im Countdown behält die alte Aufnahme. Nach dem Senden stimmt der Stand auch nach einem Neuladen der Liste, ein abgelehnter Teil kommt wieder dran. Warum: Aufnahme ging verloren, Teile wurden übersprungen.
- Geprüft am Mac mit erfundenen Daten, nicht am iPhone.

## 24.12.2026: Offline-Speicher (prompter-v12)
- Ohne Netz antwortet nur noch der aktuelle Speicher, Fehlerseiten werden nicht mehr abgelegt, beim Installieren kommen die Dateien frisch aus dem Netz. Warum: Der älteste Speicher antwortete zuerst.
- Geprüft: nachgebauter Service Worker. Nicht geprüft: iPhone.

## 24.12.2026: Lange Folgen in Teilen
- „Wie war es wirklich?“ (rund 10 Minuten) steht als ein Eintrag mit 8 Teilen in der Liste. Jeder Teil wird einzeln aufgenommen und gesendet, danach öffnet sich der nächste. Warum: Ein Versprecher oder Abbruch soll nicht zehn Minuten kosten.
- Aufnahme mit 96 statt 128 kbit/s. Warum: Auch 10 Minuten am Stück (eigenes Skript) bleiben unter 10 MB, für eine Stimme reicht es.
- Tempo steht am Anfang auf 44 statt 35. Warum: 35 war langsamer als normales Sprechen. Ein selbst eingestelltes Tempo bleibt.
- Geprüft am Mac (Chrome ohne Fenster, künstliches Mikrofon): 31 Punkte. Nicht geprüft: iPhone, echtes Funkmikrofon.

## 24.12.2026: Liste, Mikrofontest, Senden an den Mac
- Start mit einer Liste der Texte statt im Teleprompter, Status zum Abhaken. Warum: Julius will sehen, was noch einzusprechen ist.
- 🎙 testet das Mikrofon mit Name und Wellenform, ohne Aufnahme. Warum: vor dem Sprechen sicher sein, dass das richtige Mikrofon hört.
- Der Text läuft im eingestellten Tempo und wartet bei Sprechpausen (abschaltbar; hört die App 5 Sekunden nichts, läuft er trotzdem). Warum: echte Worterkennung im Browser ist am iPhone nicht verlässlich.
- „Aufnahme senden“ legt den Ton in Supabase ab, der Mac baut daraus das Video. Klappt es nicht, bleibt die Aufnahme da und lässt sich teilen.
- Offline-Speicher merkt sich nur noch eigene Dateien und räumt alte Stände weg. Warum: sonst lägen Datenbank-Antworten darin und offline käme eine alte Fassung.
- Geprüft am Mac (Chrome ohne Fenster, erfundene Daten, künstliches Mikrofon): 21 Punkte. Nicht geprüft: iPhone, echtes Funkmikrofon, echte Datenbank (SQL noch nicht ausgeführt).

## 24.12.2026: Externes Mikrofon
- Angeschlossenes Mikrofon (Holyland Funk, USB) wird vor dem eingebauten gewählt, Name steht unten. Warum: bessere Tonqualität.
- Echo- und Rauschfilter aus. Warum: sie schalten am iPhone gern auf das eingebaute Mikrofon zurück.
- Offen: am iPhone mit dem Holyland prüfen (Claude hat das Gerät nicht).

## 22.12.2026 abends: Lebender Hintergrund
- Neu: `szene.js` (gemeinsamer Baustein aus `_gemeinsam`), Motiv: Stimme als Wellenform (nur beim Schreiben, beim Ablesen ruhig). Warum: Julius wollte alle Apps und Websites schöner, mit Animation im Hintergrund; jede soll ein eigenes, passendes Motiv haben.
- 30 Bilder pro Sekunde, Pause beim Scrollen und im Hintergrund, Standbild bei „Bewegung reduzieren“. Warum: Akku und Lesbarkeit.
- Geprüft am Mac (headless, hell und dunkel, erfundene Daten). Nicht geprüft: iPhone, Akkuverbrauch, angemeldete Ansicht mit echten Daten.

# Daily-Prompter
Stand 22.12.2026: Teleprompter mit Tonaufnahme, veröffentlicht. Kein Web-Push.
