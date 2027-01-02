# CleanHud 1.5.0

Anpassbares HUD für WoW: Forever (Interface `16001`): Lebens- und Ressourcenanzeigen für Spieler, Begleiter, Ziel, Ziel des Ziels und Fokus als Balken, geteilte Kugeln oder Bögen.

## Funktionen

### Anzeige

- Drei Formen: **Balken** (Standard), **Kugel** (Leben links, Ressource rechts) und **Bogen**. Alle nutzen denselben Gruppenmittelpunkt je Einheit.
- Skalenmarkierungen bei 25, 50 und 75 %. Bei Bögen passen sie nur zur Standardkalibrierung.
- Werte je Einheit als Zahl, Prozent, beides oder ausgeblendet.
- Eingehende direkte Heilung erscheint blass hinter dem Lebenswert. Je nach Client-Version fehlen Heilung über Zeit und kanalisierte Heilung.
- Der Kugelglanz folgt der Serverzeit: 6 bis 18 Uhr als Sonne, nachts schwächer und bläulich als Mond. Der Himmel der Spielwelt ist für Addons nicht auslesbar; Abweichungen sind möglich.

### Portraits, Auren und Bedrohung

- Portrait und Stufe sind je Einheit abschaltbar. Seltene und Elite-Gegner erhalten einen eingefärbten Rahmen mit Lorbeerkranz.
- Ein Klick auf das Portrait von Begleiter, Ziel des Ziels oder Fokus visiert die Einheit an.
- Der Fokus (`/focus`, löschen mit `/clearfocus`) erscheint nur, solange er gesetzt ist; mit Debuffs, aber ohne Buffs, Menüknopf und Bedrohung.
- **+** unter dem Portrait von Spieler, Begleiter und Ziel öffnet das Kontextmenü, auch bei ausgeblendetem Portrait.
- Auren: Buffs und Debuffs am Ziel, Debuffs an Spieler und Fokus. Die Debuffs sind je Einheit abschaltbar (Tab „Elemente“, Standard: an); die Debuffanzeige von Blizzard bleibt davon unberührt. Ab dem 7. Debuff wird nach oben in eine neue Reihe umgebrochen, die Buffs am Ziel (höchstens 6) weichen nach oben aus. Debuffs zeigen die Restzeit in Sekunden (`s`), ab 100 Sekunden in Minuten (`m`), sofern der Client `AuraButton:SetDurationText` unterstützt. Ist das Portrait von Spieler oder Ziel ausgeblendet, erscheinen dessen Debuffs über dem **+**; die Buffs am Ziel entfallen dann. Beim Fokus stehen sie dann an der Stelle des Portraits.
- Bedrohung in Prozent am Ziel-Portrait, sobald ein angreifbares Ziel gewählt ist. Bei 100 % greift das Ziel den Spieler an; die Entfernung zum Ziel ist berücksichtigt. Gibt der Client den Wert nicht frei, bleibt die Anzeige ausgeblendet.

### Einstellungen

- Größe, Positionen und Textausrichtung gelten je Form. Beim ersten Wechsel gilt der Standard der Form, danach das zuletzt genutzte Layout.
- Global: Größe 100 bis 500 (Standard 150), Skalierung 1 bis 5 (Standard 1,5), beide per Schieberegler oder Eingabe, Farben und Deckkraft (im Kampf, mit Ziel, in Ruhe).
- Eine eigene Lebensfarbe schaltet die Rotfärbung bei niedrigem Leben ab.
- Farbe von Rahmen und Skalenmarkierungen der Lebens- und Ressourcenanzeigen wählbar (Tab „Farben“, Standard: graue Rahmen, helle durchscheinende Markierungen), gemeinsam für alle Einheiten und Formen. Portraitrahmen bleiben unverändert.
- Positionen je Einheit: Gruppe, Lebenswert, Ressourcenwert, Portrait und die Bedrohung des Ziels, per X/Y-Wert oder mit Ziehgriffen bei geöffnetem Einstellungsfenster. Stufe, Menüknopf und Auren folgen dem Portrait.
- Unter-Tab „Alle“: vier Knöpfe verschieben alle Einheiten gemeinsam um 1 je Klick, gedrückt gehalten fortlaufend um 1 je 10 ms. Eine Einheit entspricht 1 in den Positionsfeldern, auf dem Bildschirm also mal Skalierung.
- Textausrichtung von Lebens- und Ressourcenwert je Einheit getrennt wählbar (Tab „Position“): automatisch (Standard, nach Form und freiem Platz), links- oder rechtsbündig. Beim Umschalten kann der Text um einige Pixel springen.
- Goldene Rahmen zeigen beim Positionieren die Ausdehnung: um jede Gruppe (ohne Auren) dauerhaft, um Portrait, Werte und Bedrohung bei Mauskontakt und beim Ziehen. Die Rahmenbreite der Werte ist ein Richtwert, da geschützte Texte nicht messbar sind.
- Schattierte Flächen zeigen zusammen mit den Ziehgriffen die Lage der eingeschalteten Buff- (grün) und Debuff-Leisten (rot), je eine volle Reihe mit 6 Symbolen. Sie folgen dem Portrait und sind nicht einzeln verschiebbar. Echte Auren bleiben darüber sichtbar; ohne Debuffs am Ziel stehen dessen Buffs auf der Debuff-Fläche.
- **Zurücksetzen** im Tab „Position“ setzt Positionen und Textausrichtung der Elemente des gewählten Unter-Tabs zurück, **Alle Elemente zurücksetzen** im Unter-Tab „Alle“ die aller Einheiten und die Größe. Beides gilt nur für die aktive Form.
- **Farben zurücksetzen** im Tab „Farben“ schaltet alle eigenen Farben ab (Leben, Ressourcen, HUD-Rahmen, schmale Rahmen) und stellt die Standardfarben wieder her.
- Standardwerte: Größe 150, X-Werte Spieler −75, Begleiter −175, Ziel 75, Ziel des Ziels 175 (Bögen: 50), Fokus 215 (Bögen: 90) bei Y 120; alle übrigen Versätze 0, Textausrichtung automatisch.
- Im Tab „Position“ zeigt das HUD durchgehend feste Vorschauwerte im eingestellten Format (Zahl, Prozent, beides oder aus), **auch im Kampf**. Ohne passende Einheit dient das Spielerportrait als Platzhalter; ausgeblendete Elemente bleiben ausgeblendet.
- Oberfläche auf Deutsch und Englisch.

### Blizzard-Oberfläche

- Spieler-, Ziel- und Fokusfenster (Standard: sichtbar) sowie die Debuffanzeige des Spielers (Standard: ausgeblendet) sind getrennt ausblendbar, solange das HUD eingeschaltet ist. Wieder eingeblendet wird nur, was CleanHud selbst ausgeblendet hat.
- Chat und Questtracker blenden nach fünf Sekunden ohne Mauskontakt aus (Standard: an, getrennt abschaltbar). Der Chat erscheint beim Schreiben sowie bei Flüster-, Gruppen- (auch Schlachtzug und Instanz) und Gildennachrichten (auch Offizierschat) wieder. Im Bearbeitungsmodus von Blizzard bleiben beide sichtbar.
- Schmale Rahmen für Minimap und Minimap-Knöpfe (Standard: an, unabhängig vom HUD). Die Nordmarkierung bleibt nur bei mitdrehender Minimap. Addon-Knöpfe werden am üblichen Rahmen (`MiniMap-TrackingBorder`) erkannt, anders gestaltete bleiben unverändert. Lädt eine SVG nicht, bleibt der Originalrahmen.
- Rahmen von Lupe, Zonenname, Kalender und Addon-Zähler über der Minimap ausblendbar (Standard: ausgeblendet, unabhängig vom HUD).
- Schmale Rahmen für Taschenleiste und Menüband (Standard: an, unabhängig vom HUD). Außenrahmen und Trennstriche der Leisten entfallen; offene Taschen und Fenster sind golden umrandet.
- Schmale Rahmen für Aktions-, Begleiter- und Haltungsleisten sowie, getrennt schaltbar, für Erfahrungs- und Rufleiste (Standard: an, unabhängig vom HUD). Außenrahmen und Trennstriche der Hauptleiste entfallen. Markierungen beim Drücken, Überfahren und für aktive Fähigkeiten bleiben von Blizzard. Nicht erfasst: Greifen, Zauberbalken, ausklappende Zauberauswahl und Leisten anderer Addons.
- Schmaler Rahmen für das Chat-Eingabefeld (Standard: an, unabhängig vom HUD). Die Ecken sind gerade, weil das Feld kein festes Seitenverhältnis hat. Der Kanal ist nur noch an Text und Textfarbe erkennbar, nicht mehr an der Rahmenfarbe. Das Chatfenster behält den Originalrahmen.
- Chatfenster bis Bildschirmgröße vergrößerbar (Standard: an; Blizzard: höchstens 800 × 800): Griff bei Mauskontakt an der Ecke gegenüber dem Anker, Rechtsklick stellt die Größe des Bearbeitungsmodus wieder her. Eine Größenänderung im Bearbeitungsmodus ersetzt die eigene Größe. Abgedockte Fenster nutzen Blizzards Griff und müssen dafür entsperrt sein.
- Farbe aller schmalen Rahmen gemeinsam wählbar (Tab „Farben“, Standard: Grau wie bei den HUD-Rahmen), getrennt von der Farbe der HUD-Rahmen. Die goldene Markierung bleibt unverändert.

## Befehle

Die Einstellungen öffnen sich auch über die Minimap-Schaltfläche und schließen sich mit Escape.

- `/cleanhud options` – Einstellungen öffnen oder schließen
- `/cleanhud toggle` – HUD ein- oder ausschalten; beim Ausschalten erscheinen ausgeblendete Blizzard-Fenster wieder, das Spielerfenster im Kampf erst nach Kampfende
- `/cleanhud preview` – Vorschauwerte anzeigen, bis das HUD die nächsten echten Werte erhält
- `/cleanhud size <n>` – Größe ändern (100 bis 500)
- `/cleanhud reset` – alle HUD-Einstellungen einschließlich Kalibrierung zurücksetzen; die Optionen zur Blizzard-Oberfläche bleiben erhalten
- `/cleanhud calib left|right start|finish|reverse <wert>` – Bogenkalibrierung ändern; `start` und `finish` von 0 bis 1, `reverse` mit `true` oder `false`
- `/cleanhud calib reset` – Bogenkalibrierung zurücksetzen

## Bekannte Einschränkungen

- Das Ausblenden des Questtrackers ist im Forever-Client nicht zuverlässig.
- Klickflächen und Menüknöpfe lassen sich im Kampf nicht ändern; Änderungen greifen nach Kampfende.
- Ziel- und Fokusfenster werden nur über die Deckkraft ausgeblendet, damit die Option auch im Kampf wirkt. Die unsichtbaren Fenster können weiterhin Mausklicks annehmen.

## Fehlersuche

- Startfehler: Scheitert ein Modul, starten die übrigen trotzdem. Ein Fenster nach dem Login und eine rote Chatzeile nennen die betroffenen Bereiche; der Fehlertext ist kopierbar und geht auch an WoWs Fehlerbehandlung (z. B. BugSack). **Startfehler anzeigen** im Einstellungsfenster öffnet den Bericht erneut.
- Startet das HUD selbst nicht, blendet CleanHud keine Blizzard-Fenster aus.
- Nicht erfasst sind Fehler nach dem Start; sie laufen nur über WoWs Fehlerbehandlung.
- Debug-Modus im Tab „Erweitert“: meldet unter anderem geladene SVG- und PNG-Dateien im Chat. **Debug-Ausgabe kopieren** öffnet bis zu 500 Meldungen zum Kopieren mit **Strg+C**.
- Schlägt eine SVG-Datei fehl, folgen bis zu drei weitere Versuche; danach bleibt das Element leer.
- Neue Dateien in `media/` erkennt der Client eventuell erst nach einem Neustart.

## Grafiken bearbeiten

- HUD-Elemente sind SVG-Dateien, Logos und Minimap-Hintergrund PNG-Dateien. PNG braucht Zweierpotenz-Maße und im Pfad die Endung `.png`.
- Vom Addon nicht genutzte Bilder (z. B. Projektbild, Screenshots) liegen mit den Beschreibungen für CurseForge und Nexus Mods in `Publishing/` statt in `media/`.
- `Create-Zip.bat` startet `Create-Zip.ps1` und packt nur die dort in `$includePatterns` aufgeführten Dateien. Neue Ordner oder Dateitypen dort und in `Copy-Addon.bat` ergänzen, sonst fehlen sie.
- `Copy-Addon.bat` kopiert dieselben Dateien in den AddOns-Ordner (Ziel: `TARGET` im Skript oder erster Parameter) und überschreibt sie dort; gelöscht wird nichts.
- Rahmen (`*_rim*.svg`) und Skalenmarkierungen (`*_marks*.svg`) sind weiß und werden per Lua eingefärbt; sie liegen getrennt, weil ihre Standardfarben verschieden sind.
- Rahmen, Markierungen, Glanz und Lorbeerkranz nutzen `VectorGraphics` (Bildschirmauflösung), ersatzweise normale SVG-Texturen. `VectorGraphics` kann nicht radial füllen; der Rahmen verdeckt deshalb die gröberen Kanten der Füllung.
- Der SVG-Parser des Clients unterstützt nur einen Teil von SVG 1.1:
  - Kein Pfadbefehl `A`; Rundungen als Bézierkurven (`C`) anlegen.
  - Kein `<use>`, `<defs>` und `<style>`.
  - `width` und `height` müssen der `viewBox` entsprechen, sonst erscheint nur ein Ausschnitt.
  - Schwache `fill-opacity`-Werte wirken deutlich kräftiger als im Browser.
- Eine Erfolgsmeldung im Debug-Modus bestätigt nur den Ladeaufruf, nicht die Darstellung.

## Lizenzhinweise

`THIRD_PARTY_LICENSES.txt` gehört zum Addon und muss mit ausgeliefert werden.
