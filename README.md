# CleanHud – Projektübersicht

## Zweck

CleanHud ist ein World of Warcraft: Forever-Addon für kompakte, konfigurierbare Lebens- und Ressourcenbögen. Es kann ausgewählte Standard-Unitframes ausblenden und eigene Anzeigen für Spieler, Begleiter, Ziel und Ziel des Ziels darstellen.

## Funktionen

- Vertikale Lebens- und Ressourcenbalken sowie Kugel- und Bogenformen; in der Kugel liegen Leben links und Ressource rechts.
- Spieler-, Ziel- und Ziel-des-Ziels-Portraits mit Levelanzeige. Rare- und Elite-Gegner erhalten einen eingefärbten Lorbeerrahmen.
- Aura-Container des Clients: Buffs und Debuffs am Zielportrait, Debuffs am Spielerportrait.
- Halbtransparente Vorschau für eingehende direkte Heilungen hinter dem tatsächlichen Lebensbalken.
- Werte als Prozent, Zahl oder beides; Leben und Ressource werden vertikal gestapelt und je Einheit seitlich am Bogen ausgerichtet.
- Positionierung der Spieler-, Begleiter-, Ziel- und Ziel-des-Ziels-Gruppen per Drag-and-drop im Bearbeitungsmodus.
- Secure-Klickbereiche an den Portraits; Rechtsklick auf das Spielerportrait öffnet das native Einheitenmenü.
- Minimap-Schaltfläche zum Öffnen der Einstellungen.
- Deutsche und englische Oberfläche, abhängig von der WoW-UI-Sprache.

Die Heilungsvorschau verwendet die Vorhersage des Clients. Im Forever-Client sind dabei direkte Heilzauber erfasst; Heilung über Zeit und kanalisierte Heilung können fehlen.

## Aufbau

- `CleanHud.toc` enthält Metadaten, gespeicherte Variablen und die Ladefolge.
- `Core.lua` erstellt den Addon-Namespace, initialisiert gespeicherte Einstellungen und registriert Slash-Befehle.
- `Modules/Localization.lua` enthält die deutschen und englischen UI-Texte.
- `Modules/ArcHud.lua` verwaltet Bögen, Werte, Portraits, Auren, Heilungsvorschau, Positionen und Klickbereiche.
- `Modules/Visibility.lua` steuert das Ausblenden der Blizzard-Spieler- und Zielfenster.
- `Modules/Options.lua` erstellt das Einstellungsfenster.
- `Modules/MinimapButton.lua` verwaltet die Minimap-Schaltfläche.
- `media/` enthält Arc-Texturen, den normalen Portrait-Ring und den Lorbeerrahmen.

## Bedienung

Das Einstellungsfenster ist über `/chud options`, `/cleanhud options` oder die Minimap-Schaltfläche erreichbar. Im Bearbeitungsmodus lassen sich die HUD-Gruppen mit den eingeblendeten Kacheln verschieben.

Weitere Befehle:

- `/chud toggle` – HUD ein- oder ausschalten
- `/chud preview` – Vorschauwerte anzeigen
- `/chud size <n>` – HUD-Größe ändern
- `/chud reset` – Arc-Einstellungen zurücksetzen
- `/chudarc calib left|right start|finish|reverse <wert>` – Arc-Kalibrierung ändern
- `/chudarc calib reset` – Kalibrierung zurücksetzen

## Laufzeit

Die TOC-Datei verwendet Interface-Kennung `16001`. Geschützte Aktionen und Secure-Frames werden im Combat-Lockdown zurückgestellt. Auren werden über die WoW-Aura-Container angezeigt, ohne Aura-Daten im Lua-Code auszulesen. Die tatsächliche Darstellung sollte im WoW-Forever-Client geprüft werden.
