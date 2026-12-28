# CleanHud 1.2.1

CleanHud bündelt Lebens- und Ressourcenanzeigen für Spieler, Begleiter und Ziele in einer frei anpassbaren HUD-Anordnung. Die Anzeigen lassen sich als Balken, geteilte Kugeln oder Bögen darstellen. Gruppen, Portraits sowie Lebens- und Ressourcenwerte können getrennt positioniert werden; Größe, Skalierung, Farben und Sichtbarkeit sind je Einheit einstellbar. CleanHud kann außerdem zugehörige Blizzard-Unitframes ausblenden.

## Funktionen

- Drei Darstellungsformen: **Balken**, **Kugel** und **Bogen**; Balken ist die Standardform. Bei Kugeln teilen sich Leben und Ressource eine Kugel.
- Balken und Kugeln zeigen wie die Bögen kleine Skalenmarkierungen bei 25, 50 und 75 Prozent.
- Die Grundgröße lässt sich von 100 bis 500 Pixel einstellen (Standard: 250); die Skalierung reicht von 1 bis 5 (Standard: 1). Bestehende Werte werden beim Update an diese Bereiche angepasst.
- Einstellbare Größe, Skalierung, Position und Deckkraft. Eigene Lebens- und Ressourcenfarben lassen sich nach Aktivierung der jeweiligen Option bearbeiten. Eine eigene Lebensfarbe deaktiviert die automatische Rotfärbung bei niedrigem Lebensstand.
- HUD-Gruppen, Werte und Portrait-Gruppen lassen sich im Bearbeitungsmodus getrennt verschieben; X- und Y-Positionen sind je Einheit einstellbar. Die Positionseinstellungen sind nach Spieler, Begleiter, Ziel und Ziel des Ziels gruppiert. Portrait, Stufe, der jeweilige Menüknopf und Aura-Reihen bewegen sich gemeinsam.
- Werte als Zahl, Prozentwert oder beides; Anzeigeoptionen sind je Einheit und Wert konfigurierbar.
- Lebens- und Ressourcenwerte können je Einheit separat verschoben werden; im Bearbeitungsmodus gibt es dafür eigene Ziehgriffe und in den Positionseinstellungen getrennte X-/Y-Versätze.
- Die Standard-X-Positionen sind Spieler −75, Begleiter −175, Ziel 75 und Ziel des Ziels 175; alle anderen Positionsversätze sind 0. **Zurücksetzen** stellt genau diese Positionen wieder her.
- Balken, Kugeln und Bögen verwenden für jede Einheit denselben Gruppenmittelpunkt; die Form verändert nicht mehr den horizontalen Anker.
- Portraits und Stufen lassen sich für Spieler, Begleiter, Ziel und Ziel des Ziels einzeln steuern. Seltene und Elite-Gegner erhalten passend eingefärbte Portraitrahmen.
- Ein Klick auf das Begleiter- oder Ziel-des-Ziels-Portrait visiert die jeweilige Einheit an.
- Der Bedrohungswert des Ziels wird als ganzzahliger Prozentwert am Ziel-Portrait angezeigt, sobald ein angreifbares Ziel gewaehlt ist; ohne Bedrohung betraegt der Wert 0 %. Die Anzeige kann im Bearbeitungsmodus separat verschoben und ueber X-/Y-Positionen angepasst werden.
- Ein **+** unter dem Spieler-, Begleiter- oder Ziel-Portrait öffnet das Einheiten-Kontextmenü. Ist eines dieser Portraits ausgeblendet, bleibt der Knopf an dessen Position verfügbar. Beim Ziel des Ziels gibt es keinen Menüknopf.
- Buffs und Debuffs am Ziel sowie Debuffs am Spieler werden mit den nativen Aura-Containern des Clients angezeigt. Bei Debuffs über dem Zielportrait zeigt der Client die verbleibende Restzeit zentriert mit Einheit an: Sekunden werden bis 99 aufgerundet und mit `s` dargestellt; ab 100 Sekunden erscheinen aufgerundete Minuten mit `m`. Diese Anzeige setzt voraus, dass die Client-Version `AuraButton:SetDurationText` unterstützt.
- Die Blizzard-Debuffanzeige des Spielers wird standardmäßig ausgeblendet. In den Optionen lässt sie sich unabhängig von den Standard-Spieler- und Zielfenstern wieder einschalten.
- Eine Vorschau für eingehende direkte Heilungen wird hinter dem aktuellen Lebenswert dargestellt. Je nach Client-Version können Heilung über Zeit und kanalisierte Heilung fehlen.
- Chat und Questtracker haben getrennte Optionen zum automatischen Ausblenden nach fünf Sekunden ohne Mauszeigerkontakt. Der Chat wird beim Öffnen des Eingabefelds sowie bei eingehenden Flüster- und Gruppen-Nachrichten wieder eingeblendet. Das Ausblenden des Questtrackers ist im Forever-Client derzeit noch nicht zuverlässig und kann je nach Client-Verhalten ausbleiben.
- Das Einstellungsfenster bietet deutsch- und englischsprachige Texte und Hilfetexte. Die Einstellungen sind in Tabs angeordnet; Positionen haben zusätzliche Tabs für die vier Einheiten.
- Im Tab „Position“ setzt **Zurücksetzen** alle Versätze zurück: Spieler X −75, Begleiter X −175, Ziel X 75 und Ziel des Ziels X 175; alle übrigen Positionswerte werden auf 0 gesetzt.
- Die Minimap-Schaltfläche mit dem CleanHud-Logo öffnet die Einstellungen.

## Bedienung

Öffne die Einstellungen über `/cleanhud options` oder die Minimap-Schaltfläche. Im Bearbeitungsmodus kannst du HUD-Gruppen, Werte und Portraitgruppen mit den eingeblendeten Griffen verschieben.

Weitere Befehle:

- `/cleanhud toggle` – HUD ein- oder ausschalten
- `/cleanhud preview` – Vorschauwerte anzeigen
- `/cleanhud size <n>` – HUD-Größe ändern
- `/cleanhud reset` – HUD-Positionen auf die Standardwerte zurücksetzen
- `/cleanhud calib left|right start|finish|reverse <wert>` – Bogenkalibrierung ändern
- `/cleanhud calib reset` – Bogenkalibrierung zurücksetzen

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
