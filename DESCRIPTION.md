# CleanHud

CleanHud puts the health and resource displays for your player, pet, target, and target of target close to the center of the action. Choose a visual style to suit your setup: slim vertical bars, split spheres, or curved radial arcs. Each style can share the same unit layout, so you can change the look without having to reposition every unit from scratch.

The examples show the same HUD arrangement in all three styles. Portraits and levels identify each unit, while health and resource values sit beside their matching displays. Choose the compact bar layout, the rounded split sphere, or the arc layout to frame the center of your screen without relying on the default unit frames.

## Features

- Three display styles: slim vertical bars, split spheres, and radial arcs.
- Adjustable base size, scale, opacity, and per-unit positioning.
- Move unit groups, portraits, health values, and resource values independently.
- Optional health and resource values shown as numbers, percentages, or both.
- Optional portraits, levels, context menu buttons, and native aura displays.
- Custom health and resource colors. Using a custom health color disables the automatic red low-health coloring.
- Position reset restores the default layout: player X −75, pet X −175, target X 75, and target-of-target X 175; other offsets return to 0.
- Options to hide the Blizzard player and target frames and the player debuff display.
- Optional chat and quest tracker fading.
- English and German settings, plus a minimap button for quick access.
- Designed for the client's protected health and resource values; the addon passes them to supported display APIs without arithmetic in Lua.

## The three display styles

- **Bars:** A compact vertical layout with separate health and resource bars. Percentage marks help show progress at a glance.
- **Split spheres:** Health and resource share one round display, with each value filling one half.
- **Radial arcs:** Curved health and resource tracks sit around each unit's portrait and value labels.

Portraits, levels, and value labels can be moved independently of the main unit displays, so the layout can be tuned to the available space around your character.

## Commands

- `/cleanhud options` — open settings
- `/cleanhud toggle` — show or hide the HUD
- `/cleanhud preview` — show preview values
- `/cleanhud size <n>` — set the base size
- `/cleanhud reset` — restore HUD position defaults
- `/cleanhud calib left|right start|finish|reverse <value>` — adjust arc calibration
- `/cleanhud calib reset` — restore arc calibration defaults

---

# CleanHud (Deutsch)

CleanHud bringt die Lebens- und Ressourcenanzeigen für Spieler, Begleiter, Ziel und Ziel des Ziels nah an das Kampfgeschehen. Wähle die passende Darstellung: schmale senkrechte Balken, geteilte Kugeln oder geschwungene Bögen. Alle Formen können dieselbe Anordnung der Einheiten verwenden; beim Wechsel der Form musst du die Einheiten also nicht von Grund auf neu positionieren.

Die Beispiele zeigen dieselbe HUD-Anordnung in allen drei Formen. Portraits und Stufen machen die Einheiten erkennbar, Lebens- und Ressourcenwerte stehen jeweils neben ihrer Anzeige. Wähle die kompakte Balkenansicht, die runde geteilte Kugel oder die Bogenansicht, die den Bildschirmmittelpunkt einrahmt und unabhängig von den Standard-Einheitenfenstern funktioniert.

## Funktionen

- Drei Darstellungsformen: schmale senkrechte Balken, geteilte Kugeln und Bögen.
- Einstellbare Grundgröße, Skalierung, Deckkraft und Position je Einheit.
- Einheiten-Gruppen, Portraits, Lebenswerte und Ressourcenwerte getrennt verschieben.
- Werte optional als Zahlen, Prozent oder beides anzeigen.
- Optionale Portraits, Stufen, Kontextmenüknöpfe und native Aura-Anzeigen.
- Eigene Lebens- und Ressourcenfarben. Eine eigene Lebensfarbe deaktiviert die automatische Rotfärbung bei niedrigem Lebensstand.
- Zurücksetzen stellt die Standardpositionen wieder her: Spieler X −75, Begleiter X −175, Ziel X 75 und Ziel des Ziels X 175; alle übrigen Versätze werden auf 0 gesetzt.
- Optionen zum Ausblenden der Blizzard-Spieler- und Zielfenster sowie der Debuffanzeige des Spielers.
- Chat und Questtracker lassen sich optional ausblenden.
- Deutsche und englische Einstellungen sowie eine Minimap-Schaltfläche für den schnellen Zugriff.
- Für geschützte Lebens- und Ressourcenwerte des Clients ausgelegt; das Addon reicht sie ohne Lua-Berechnungen an unterstützte Anzeige-APIs weiter.

## Die drei Darstellungsformen

- **Balken:** Eine kompakte senkrechte Ansicht mit getrennten Lebens- und Ressourcenbalken. Prozentmarkierungen zeigen den Fortschritt auf einen Blick.
- **Geteilte Kugeln:** Leben und Ressource teilen sich eine runde Anzeige; jeder Wert füllt eine Hälfte.
- **Bögen:** Geschwungene Lebens- und Ressourcenkonturen liegen neben Portrait und Werteanzeigen der jeweiligen Einheit.

Portraits, Stufen und Werte lassen sich unabhängig von den Einheitenanzeigen verschieben. So kannst du die Anordnung an den freien Platz um deinen Charakter anpassen.

## Befehle

- `/cleanhud options` – Einstellungen öffnen
- `/cleanhud toggle` – HUD ein- oder ausblenden
- `/cleanhud preview` – Vorschauwerte anzeigen
- `/cleanhud size <n>` – Grundgröße einstellen
- `/cleanhud reset` – HUD-Positionen zurücksetzen
- `/cleanhud calib left|right start|finish|reverse <wert>` – Bogenkalibrierung ändern
- `/cleanhud calib reset` – Standardkalibrierung wiederherstellen
