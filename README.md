# CleanHud 1.3.0

Anpassbares HUD für WoW: Forever (Interface `16001`): Lebens- und Ressourcenanzeigen für Spieler, Begleiter, Ziel und Ziel des Ziels als Balken, geteilte Kugeln oder Bögen.

## Funktionen

### Anzeige

- Drei Formen: **Balken** (Standard), **Kugel** (Leben links, Ressource rechts) und **Bogen**. Alle nutzen denselben Gruppenmittelpunkt je Einheit.
- Skalenmarkierungen bei 25, 50 und 75 %. Bei Bögen passen sie nur zur Standardkalibrierung.
- Werte je Einheit als Zahl, Prozent, beides oder ausgeblendet.
- Eingehende direkte Heilung erscheint blass hinter dem Lebenswert. Je nach Client-Version fehlen Heilung über Zeit und kanalisierte Heilung.
- Der Kugelglanz folgt der Serverzeit: 6 bis 18 Uhr als Sonne, nachts schwächer und bläulich als Mond. Der Himmel der Spielwelt ist für Addons nicht auslesbar; Abweichungen sind möglich.

### Portraits, Auren und Bedrohung

- Portrait und Stufe sind je Einheit abschaltbar. Seltene und Elite-Gegner erhalten einen eingefärbten Rahmen mit Lorbeerkranz.
- Ein Klick auf das Portrait von Begleiter oder Ziel des Ziels visiert die Einheit an.
- **+** unter dem Portrait von Spieler, Begleiter und Ziel öffnet das Kontextmenü, auch bei ausgeblendetem Portrait.
- Auren: Buffs und Debuffs am Ziel, Debuffs am Spieler. Ziel-Debuffs zeigen die Restzeit in Sekunden (`s`), ab 100 Sekunden in Minuten (`m`), sofern der Client `AuraButton:SetDurationText` unterstützt.
- Bedrohung in Prozent am Ziel-Portrait, sobald ein angreifbares Ziel gewählt ist.

### Einstellungen

- Global: Größe 100 bis 500 (Standard 250), Skalierung 1 bis 5 (Standard 1), Farben und Deckkraft (im Kampf, mit Ziel, in Ruhe).
- Eine eigene Lebensfarbe schaltet die Rotfärbung bei niedrigem Leben ab.
- Positionen je Einheit: Gruppe, Lebenswert, Ressourcenwert, Portrait und die Bedrohung des Ziels, per X/Y-Wert oder mit Ziehgriffen bei geöffnetem Einstellungsfenster. Stufe, Menüknopf und Auren folgen dem Portrait.
- **Zurücksetzen** im Tab „Position“: X-Werte Spieler −75, Begleiter −175, Ziel 75, Ziel des Ziels 175; alle übrigen Versätze 0.
- Im Tab „Position“ zeigt das HUD durchgehend feste Vorschauwerte, **auch im Kampf**. Ohne passende Einheit dient das Spielerportrait als Platzhalter; ausgeblendete Elemente bleiben ausgeblendet.
- Oberfläche auf Deutsch und Englisch.

### Blizzard-Oberfläche

- Spieler- und Zielfenster (Standard: sichtbar) sowie die Debuffanzeige des Spielers (Standard: ausgeblendet) sind getrennt ausblendbar, solange das HUD eingeschaltet ist.
- Chat und Questtracker blenden nach fünf Sekunden ohne Mauskontakt aus (Standard: an, getrennt abschaltbar). Der Chat erscheint beim Schreiben sowie bei Flüster- und Gruppennachrichten wieder.

## Befehle

Die Einstellungen öffnen sich auch über die Minimap-Schaltfläche.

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
- Das Zielfenster wird nur über die Deckkraft ausgeblendet, damit die Option auch im Kampf wirkt.

## Fehlersuche

- Debug-Modus im Tab „Erweitert“: meldet unter anderem geladene SVG- und PNG-Dateien im Chat. **Debug-Ausgabe kopieren** öffnet bis zu 500 Meldungen zum Kopieren mit **Strg+C**.
- Schlägt eine SVG-Datei fehl, folgen bis zu drei weitere Versuche; danach bleibt das Element leer.
- Neue Dateien in `media/` erkennt der Client eventuell erst nach einem Neustart.

## Grafiken bearbeiten

- HUD-Elemente sind SVG-Dateien, Logos und Minimap-Hintergrund PNG-Dateien. PNG braucht Zweierpotenz-Maße und im Pfad die Endung `.png`.
- Rahmen und Markierungen der Kugeln und Bögen, Glanz und Lorbeerkranz nutzen `VectorGraphics` (Bildschirmauflösung), ersatzweise normale SVG-Texturen. `VectorGraphics` kann nicht radial füllen; der Rahmen verdeckt deshalb die gröberen Kanten der Füllung.
- Der SVG-Parser des Clients unterstützt nur einen Teil von SVG 1.1:
  - Kein Pfadbefehl `A`; Rundungen als Bézierkurven (`C`) anlegen.
  - Kein `<use>`, `<defs>` und `<style>`.
  - `width` und `height` müssen der `viewBox` entsprechen, sonst erscheint nur ein Ausschnitt.
  - Schwache `fill-opacity`-Werte wirken deutlich kräftiger als im Browser.
- Eine Erfolgsmeldung im Debug-Modus bestätigt nur den Ladeaufruf, nicht die Darstellung.

## Lizenzhinweise

`THIRD_PARTY_LICENSES.txt` gehört zum Addon und muss mit ausgeliefert werden.
