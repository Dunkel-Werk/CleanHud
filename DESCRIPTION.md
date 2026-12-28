# CleanHud

CleanHud puts the health and resource displays for your player, pet, target, and target of target close to the center of the action. Choose a visual style to suit your setup: slim vertical bars, split spheres, or curved radial arcs. Each style can share the same unit layout, so you can change the look without having to reposition every unit from scratch.

The examples show the same HUD arrangement in all three styles. Portraits and levels identify each unit, while health and resource values sit beside their matching displays. Choose the compact bar layout, the rounded split sphere, or the arc layout to frame the center of your screen without relying on the default unit frames.

## Features

- Three display styles: slim vertical bars, split spheres, and radial arcs.
- Adjustable size, scale, and opacity.
- Move unit groups, portraits, health values, and resource values independently for each unit, with a live preview while you arrange them.
- Optional health and resource values shown as numbers, percentages, or both.
- Optional portraits and levels, plus unit menu buttons, native aura displays, and a target threat percentage.
- Incoming direct heals shown behind the current health value.
- Vector graphics for clean edges at different scales.
- Custom health and resource colors. Using a custom health color disables the automatic red low-health coloring.
- One-click reset to the default positions.
- Options to hide the Blizzard player and target frames and the player debuff display.
- Optional chat and quest tracker fading.
- English and German settings, plus a minimap button for quick access.
- Designed for the client's protected health and resource values; the addon passes them to supported display APIs without arithmetic in Lua.

## The three display styles

- **Bars:** A compact vertical layout with separate health and resource bars. Percentage marks help show progress at a glance.
- **Split spheres:** Health and resource share one round display, with each value filling one half. A soft highlight follows the sun and moon based on the server time.
- **Radial arcs:** Curved health and resource tracks sit next to each unit's portrait and value labels.

Portraits, levels, and value labels can be moved independently of the main unit displays, so the layout can be tuned to the available space around your character.

## Commands

- `/cleanhud options` — open settings
- `/cleanhud toggle` — show or hide the HUD
- `/cleanhud preview` — show preview values
- `/cleanhud size <n>` — set the base size (100 to 500)
- `/cleanhud reset` — restore all HUD settings to their defaults, including positions, size, colors, visibility, and calibration
- `/cleanhud calib left|right start|finish|reverse <value>` — adjust arc calibration
- `/cleanhud calib reset` — restore arc calibration defaults

---

# CleanHud (Deutsch)

CleanHud bringt die Lebens- und Ressourcenanzeigen für Spieler, Begleiter, Ziel und Ziel des Ziels nah an das Kampfgeschehen. Wähle die passende Darstellung: schmale senkrechte Balken, geteilte Kugeln oder geschwungene Bögen. Alle Formen können dieselbe Anordnung der Einheiten verwenden; beim Wechsel der Form musst du die Einheiten also nicht von Grund auf neu positionieren.

Die Beispiele zeigen dieselbe HUD-Anordnung in allen drei Formen. Portraits und Stufen machen die Einheiten erkennbar, Lebens- und Ressourcenwerte stehen jeweils neben ihrer Anzeige. Wähle die kompakte Balkenansicht, die runde geteilte Kugel oder die Bogenansicht, die die Bildschirmmitte einrahmt, ganz ohne die Standard-Einheitenfenster.

## Funktionen

- Drei Darstellungsformen: schmale senkrechte Balken, geteilte Kugeln und Bögen.
- Einstellbare Größe, Skalierung und Deckkraft.
- Gruppen, Portraits, Lebenswerte und Ressourcenwerte je Einheit getrennt verschieben, mit Live-Vorschau beim Anordnen.
- Werte optional als Zahlen, Prozent oder beides anzeigen.
- Optionale Portraits und Stufen, dazu Menüknöpfe, native Aura-Anzeigen und der Bedrohungswert des Ziels in Prozent.
- Eingehende direkte Heilung wird hinter dem aktuellen Lebenswert angezeigt.
- Vektorgrafiken für saubere Kanten bei unterschiedlicher Skalierung.
- Eigene Lebens- und Ressourcenfarben. Eine eigene Lebensfarbe deaktiviert die automatische Rotfärbung bei niedrigem Lebensstand.
- Standardpositionen mit einem Klick wiederherstellen.
- Optionen zum Ausblenden der Blizzard-Spieler- und Zielfenster sowie der Debuffanzeige des Spielers.
- Chat und Questtracker lassen sich bei Nichtbenutzung automatisch ausblenden.
- Deutsche und englische Einstellungen sowie eine Minimap-Schaltfläche für den schnellen Zugriff.
- Für geschützte Lebens- und Ressourcenwerte des Clients ausgelegt; das Addon reicht sie ohne Lua-Berechnungen an unterstützte Anzeige-APIs weiter.

## Die drei Darstellungsformen

- **Balken:** Eine kompakte senkrechte Ansicht mit getrennten Lebens- und Ressourcenbalken. Prozentmarkierungen zeigen den Fortschritt auf einen Blick.
- **Geteilte Kugeln:** Leben und Ressource teilen sich eine runde Anzeige; jeder Wert füllt eine Hälfte. Ein weicher Glanz folgt nach Serverzeit dem Lauf von Sonne und Mond.
- **Bögen:** Geschwungene Lebens- und Ressourcenanzeigen liegen neben Portrait und Werteanzeigen der jeweiligen Einheit.

Portraits, Stufen und Werte lassen sich unabhängig von den Einheitenanzeigen verschieben. So kannst du die Anordnung an den freien Platz um deinen Charakter anpassen.

## Befehle

- `/cleanhud options` – Einstellungen öffnen
- `/cleanhud toggle` – HUD ein- oder ausschalten
- `/cleanhud preview` – Vorschauwerte anzeigen
- `/cleanhud size <n>` – Grundgröße einstellen (100 bis 500)
- `/cleanhud reset` – alle HUD-Einstellungen zurücksetzen, einschließlich Positionen, Größe, Farben, Sichtbarkeit und Kalibrierung
- `/cleanhud calib left|right start|finish|reverse <wert>` – Bogenkalibrierung ändern
- `/cleanhud calib reset` – Standardkalibrierung wiederherstellen
