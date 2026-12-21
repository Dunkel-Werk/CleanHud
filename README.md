# CleanHud 1.1.0

CleanHud ist ein konfigurierbares HUD-Addon für World of Warcraft: Forever. Es zeigt Lebens- und Ressourcenwerte für Spieler, Begleiter, Ziel und Ziel des Ziels an und kann die zugehörigen Blizzard-Unitframes ausblenden.

## Funktionen

- Drei Darstellungsformen: **Balken**, **Kugel** und **Bogen**; Balken ist die Standardform. Bei Kugeln teilen sich Leben und Ressource eine Kugel.
- Balken und Kugeln zeigen wie die Bögen kleine Skalenmarkierungen bei 25, 50 und 75 Prozent.
- Die Grundgröße lässt sich von 100 bis 500 Pixel einstellen (Standard: 250); die Skalierung reicht von 1 bis 5 (Standard: 1). Bestehende Werte werden beim Update an diese Bereiche angepasst.
- Einstellbare Größe, Skalierung, Position, Deckkraft und Farben.
- HUD-Gruppen, Werte und Portrait-Gruppen lassen sich im Bearbeitungsmodus getrennt verschieben; X- und Y-Positionen sind je Einheit einstellbar. Die Positionseinstellungen sind nach Spieler, Begleiter, Ziel und Ziel des Ziels gruppiert. Portrait, Stufe, der jeweilige Menüknopf und Aura-Reihen bewegen sich gemeinsam.
- Werte als Zahl, Prozentwert oder beides; Anzeigeoptionen sind je Einheit und Wert konfigurierbar.
- Lebens- und Ressourcenwerte können je Einheit separat verschoben werden; im Bearbeitungsmodus gibt es dafür eigene Ziehgriffe und in den Positionseinstellungen getrennte X-/Y-Versätze.
- Die Standard-X-Positionen sind Spieler −75, Begleiter −175, Ziel 75 und Ziel des Ziels 175; die übrigen Positionsversätze starten bei 0.
- Balken, Kugeln und Bögen verwenden für jede Einheit denselben Gruppenmittelpunkt; die Form verändert nicht mehr den horizontalen Anker.
- Portraits und Stufen lassen sich für Spieler, Begleiter, Ziel und Ziel des Ziels einzeln steuern. Seltene und Elite-Gegner erhalten passend eingefärbte Portraitrahmen.
- Ein **+** unter dem Spieler-, Begleiter- oder Ziel-Portrait öffnet das Einheiten-Kontextmenü. Ist eines dieser Portraits ausgeblendet, bleibt der Knopf an dessen Position verfügbar. Beim Ziel des Ziels gibt es keinen Menüknopf.
- Buffs und Debuffs am Ziel sowie Debuffs am Spieler werden mit den nativen Aura-Containern des Clients angezeigt. Bei Debuffs über Spieler- und Zielportrait zeigt der Client die verbleibende Restzeit als zentrierte Zahl ohne Einheit an. Ganze Sekunden werden aufgerundet; ab 100 Sekunden erscheint `99+`. Diese Anzeige setzt voraus, dass die Client-Version `AuraButton:SetDurationText` unterstützt.
- Die Blizzard-Debuffanzeige des Spielers wird standardmäßig ausgeblendet. In den Optionen lässt sie sich unabhängig von den Standard-Spieler- und Zielfenstern wieder einschalten.
- Eine Vorschau für eingehende direkte Heilungen wird hinter dem aktuellen Lebenswert dargestellt. Je nach Client-Version können Heilung über Zeit und kanalisierte Heilung fehlen.
- Chat und Questtracker haben getrennte Optionen zum automatischen Ausblenden nach fünf Sekunden ohne Mauszeigerkontakt. Der Chat wird beim Öffnen des Eingabefelds sowie bei eingehenden Flüster- und Gruppen-Nachrichten wieder eingeblendet. Das Ausblenden des Questtrackers ist im Forever-Client derzeit noch nicht zuverlässig und kann je nach Client-Verhalten ausbleiben.
- Das Einstellungsfenster bietet deutsch- und englischsprachige Texte und Hilfetexte. Die Einstellungen sind in Tabs angeordnet; Positionen haben zusätzliche Tabs für die vier Einheiten.
- Im Tab „Position“ setzt **Zurücksetzen** alle vertikalen Versätze von Gruppen, Werten und Portraits auf 0; horizontale Positionen bleiben erhalten.
- Die Minimap-Schaltfläche mit dem CleanHud-Logo öffnet die Einstellungen.

## Bedienung

Öffne die Einstellungen über `/chud options`, `/cleanhud options` oder die Minimap-Schaltfläche. Im Bearbeitungsmodus kannst du die HUD-Gruppen mit den eingeblendeten Griffen verschieben.

Weitere Befehle:

- `/chud toggle` – HUD ein- oder ausschalten
- `/chud preview` – Vorschauwerte anzeigen
- `/chud size <n>` – HUD-Größe ändern
- `/chud reset` – Bogenkalibrierung zurücksetzen
- `/chudarc calib left|right start|finish|reverse <wert>` – Bogenkalibrierung ändern
- `/chudarc calib reset` – Kalibrierung zurücksetzen

## Projektstruktur

- `CleanHud.toc` enthält Metadaten, gespeicherte Variablen und die Ladefolge.
- `Core.lua` richtet den Addon-Namespace ein, initialisiert gespeicherte Einstellungen und registriert Befehle.
- `Modules/Localization.lua` enthält die deutschen und englischen UI-Texte.
- `Modules/ArcHud.lua` verwaltet HUD-Formen, Werte, Portraits, Auren, Positionen und Klickaktionen.
- `Modules/Visibility.lua` verwaltet das Ausblenden der Standard-Unitframes sowie Chat- und Questtracker-Optionen.
- `Modules/Options.lua` erstellt das Einstellungsfenster.
- `Modules/MinimapButton.lua` erstellt die Minimap-Schaltfläche.
- `media/` enthält Logos und HUD-Texturen.

## Hinweise zur Laufzeit

CleanHud verwendet die Interface-Kennung `16001`. Geschützte Aktionen werden entsprechend den Einschränkungen des Clients behandelt. Das Standard-Zielfenster wird bei aktivierter Option über seine Deckkraft ausgeblendet, damit die Einstellung auch im Kampf greift. Aura-Anzeigen verwenden die nativen `AuraContainer`; geschützte Aura-Daten werden nicht in Lua ausgelesen. Gesundheits- und Vorhersagewerte werden an geeignete Anzeige-APIs weitergereicht. Die Darstellung und das Verhalten sollten im WoW-Forever-Client geprüft werden.
