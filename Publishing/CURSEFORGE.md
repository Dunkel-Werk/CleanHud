# CleanHud

*Deutsche Beschreibung: weiter unten, nach dem Changelog.*

CleanHud puts the health and resource displays for your player, pet, target, target of target, and focus target close to the center of the action. Choose a visual style to suit your setup: slim vertical bars, split spheres, or curved radial arcs. Each style comes with its own default layout and remembers your size and positions, so you can switch the look without having to reposition every unit from scratch.

The examples show the same HUD arrangement in all three styles. Portraits and levels identify each unit, while health and resource values sit beside their matching displays. Choose the compact bar layout, the rounded split sphere, or the arc layout to frame the center of your screen without relying on the default unit frames.

## Features

*   Three display styles: slim vertical bars, split spheres, and radial arcs.
*   Base size and HUD scale adjustable with sliders, plus opacity in combat, with a target, and at rest.
*   Move unit groups, portraits, health values, and resource values independently, by entering values or with drag handles. Gold outlines and a continuous preview help while the Position tab is open.
*   Size, positions, and text alignment are stored separately for each style. A one-click reset restores the defaults of the active style, for a single unit or for all elements.
*   Optional health and resource values shown as numbers, percentages, or both, with adjustable text alignment.
*   Incoming direct heals shown behind the current health value.
*   Optional portraits, levels, context menu buttons, and native aura displays. Rare and elite units get a colored ring with a laurel wreath.
*   Focus target display with debuffs and its own position; left-click the portrait to target your focus.
*   Target threat percentage that can be positioned independently.
*   Custom colors for health, resources, and the borders and scale marks of the displays. Using a custom health color disables the automatic red low-health coloring.
*   Vector graphics for clean edges at different scales.
*   Options to hide the Blizzard player, target, and focus frames and the player debuff display.
*   Optional chat and quest tracker fading. The chat reappears for whisper, group, and guild messages.
*   Chat windows can be resized up to the size of the screen.
*   English and German settings, plus a minimap button for quick access.
*   Designed for the client's protected health and resource values; the addon passes them to supported display APIs without arithmetic in Lua.

## Thin borders for the default interface

CleanHud can replace the borders of the default interface with thin ones that match the HUD. These options are enabled by default, can be turned off in the settings, and also work while the HUD itself is turned off.

*   Minimap and minimap buttons
*   Bag bar and menu bar, with open bags and windows marked in gold
*   Action, pet, and stance bars
*   Experience and reputation bars
*   Chat input box
*   Borders of the tracking button, zone name, calendar, and addon counter above the minimap can be hidden

All thin borders share one color. The default is gray, and you can pick your own in the settings.

## The three display styles

*   **Bars:** A compact vertical layout with separate health and resource bars.
*   **Split spheres:** Health and resource share one round display, with each value filling one half and a divider line between them. The highlight follows the sun and moon based on the server time.
*   **Radial arcs:** Curved health and resource tracks sit around each unit's portrait and value labels.

All three styles have marks at 25, 50, and 75 percent to show progress at a glance.

![](https://media.forgecdn.net/attachments/description/1889794/description_0959e459-a07d-4cb8-89e6-5083d9f0a397.png)

Portraits, levels, and value labels can be moved independently of the main unit displays, so the layout can be tuned to the available space around your character.

## Commands

*   `/cleanhud options` — open or close the settings
*   `/cleanhud toggle` — turn the HUD on or off
*   `/cleanhud preview` — show preview values
*   `/cleanhud size <n>` — set the base size (100 to 500)
*   `/cleanhud reset` — restore all HUD settings to their defaults, including positions, size, colors, and calibration
*   `/cleanhud calib left|right start|finish|reverse <value>` — adjust arc calibration
*   `/cleanhud calib reset` — restore arc calibration defaults

***

# Changelog

## 1.5.0

### Added

*   If part of the addon fails to start, the remaining parts keep working. A window and a chat message name the affected features and offer the error text for copying. If the HUD itself does not start, the Blizzard frames stay visible.
*   "Reset" button in the Position tab that only resets the elements of the selected sub-tab.
*   "Reset colors" button in the Colors tab that restores the default colors.
*   "All" sub-tab in the Position tab with four buttons that move all elements together by a single step, or continuously while held down.
*   Shaded areas show where the buff and debuff rows appear while you position the HUD elements.

### Changed

*   Debuffs are no longer limited to 6: additional debuffs wrap into new rows of 6, and the target buffs move up to make room.
*   The previous reset button in the Position tab is now labeled "Reset all elements" and located in the new "All" sub-tab.
*   The options in the Elements and Values tabs are now grouped by player, pet, target, target of target, and focus.
*   The options in the Position tab are now grouped by element, such as health values, resource values, and portrait, with the X and Y fields side by side.
*   The options in the General tab are now grouped into HUD, default frames, chat and quest tracker, and thin borders.
*   The settings window is now wider and slightly lower.
*   Internal code cleanup: removed two unused settings and started splitting the HUD code into smaller files.

### Fixed

*   The menu buttons (+) stayed fully visible when the HUD was faded by its opacity settings or hidden because the player is dead.
*   The menu buttons (+) now follow immediately while a whole group is dragged, instead of jumping into place when it is dropped.
*   With thin borders, hidden minimap header borders, or resizable chat windows turned off, CleanHud could still undo changes made by other addons to these elements. It now only restores what it has changed itself.

## 1.4.1

### Added

*   Debuffs on the focus target, shown above its portrait with their remaining time.
*   Options to turn the debuff displays of the player, target, and focus on or off separately, enabled by default.

### Changed

*   The settings window now closes with Escape.
*   Reordered the tabs of the settings window.
*   Internal code cleanup: resolved editor warnings.

### Fixed

*   Player and target debuffs were hidden together with their portrait. They now appear above the menu button (+) when the portrait is turned off.
*   The Blizzard player, target, and focus frames and the player debuff display reappeared after combat or a loading screen, even if another addon had hidden them. CleanHud now only restores what it has hidden itself.

## 1.4.0

### Added

*   Focus target display with health, resource, portrait, and level, enabled by default. It appears above and slightly to the right of the target of target while a focus is set, and can be moved or turned off in the settings. Left-click the portrait to target your focus.
*   Option to hide the Blizzard focus frame, disabled by default.
*   Thin gold outlines show the extent of each unit group while positioning. Portraits, values, and the threat display are outlined on mouse hover and while dragging.
*   Left or right text alignment for health and resource values, set separately for each unit in the Position tab and saved per display style. The default stays automatic.

### Changed

*   The target-of-target level now sits directly below the portrait.
*   Health and resource values of all units now sit closer together.
*   The drag handle labels of the unit groups are now bold, so they stand out from the other handles.
*   The preview now shows health and resource values in the selected format (number, percentage, both, or off).
*   The settings window is taller, so less scrolling is needed.

### Fixed

*   The target-of-target portrait did not follow the mouse while being dragged.

## 1.3.3

### Changed

*   Internal code cleanup: resolved editor warnings and removed unused code.

### Fixed

*   The target threat percentage showed 100% before the target actually switched to you and stayed at 0% below that. It now rises gradually, takes your distance into account, and reaches 100% when you pull aggro.
*   Debuffs on the player now show their remaining time, like debuffs on the target.

## 1.3.2

### Fixed

*   Chat and quest tracker no longer fade while Blizzard's Edit Mode is open, and CleanHud no longer attaches mouse scripts to the quest tracker, which made it flicker and hard to move there.

## 1.3.1

### Added

*   Optional thin border for the chat input box, enabled by default. It uses the shared color of the thin borders.
*   Chat windows can be resized up to the size of the screen with a grip that appears on mouse hover. Right-click the grip to restore the Edit Mode size.

### Changed

*   The faded chat now also reappears when guild or officer messages arrive.
*   Choosing a health or resource color now only recolors the displays instead of rebuilding the entire HUD on every step.
*   Settings that apply to all display styles are no longer labeled as arcs.
*   Unified the wording of the German settings texts.
*   Removed unused images from the download.

### Fixed

*   An open settings window did not reflect changes made with slash commands.
*   Pressing Enter in a number field rebuilt the HUD twice, and leaving an unchanged field rebuilt it as well.
*   The target-of-target portrait tooltips mentioned a menu button that does not exist.

## 1.3.0

### Added

*   Divider line between the two halves of the spheres, matching the border color.
*   Optional thin borders for the minimap and its buttons, enabled by default.
*   Option to hide the borders of the tracking button, zone name, calendar, and addon counter above the minimap, enabled by default.
*   Optional thin borders for the bag bar and the menu bar, enabled by default. Open bags and windows are marked in gold.
*   Optional thin borders for the action, pet, and stance bars, and for the experience and reputation bars, enabled by default.
*   Custom color shared by all thin borders; the default is the gray of the sphere border.
*   Custom color for the borders and scale marks of the health and resource displays, separate from the thin borders.
*   Sliders for the HUD scale, with a live preview while dragging, and the base size.
*   Continuous preview with fixed values while the Position tab of the settings window is open.
*   Sphere highlight that follows the sun and moon based on the server time.
*   Scale marks at 25, 50, and 75 percent on the arcs.
*   Opt-in debug mode with a window for copying up to 500 messages.
*   `THIRD_PARTY_LICENSES.txt` with the license notices for third-party code.

### Changed

*   Size and positions are now stored separately for each display style, and each style has its own defaults.
*   The default base size is now 150 and the default HUD scale 1.5. Saved settings are kept.
*   The position reset now restores the default size and positions of the active style only.
*   Converted bars, spheres, arcs, portrait rings, and the laurel wreath to SVG for clean edges at different scales. Failed SVG files are retried up to three times.
*   Replaced the logo and minimap textures with PNG files and removed all TGA textures.
*   Matched the arc border, background, and scale mark colors to the bars, and aligned the sphere scale marks with the fill level.
*   Portrait rings now surround the portrait, and the laurel wreath of rare and elite units sits directly on the ring.
*   `/cleanhud preview` now shows incoming healing and placeholder portraits, and respects hidden displays.
*   `/cleanhud size` is limited to the 100–500 range used in the settings.

### Fixed

*   Tabs of docked chat windows stayed hidden after the chat faded back in, and chat tabs did not brighten on mouse hover.
*   Unit menu buttons could block showing or hiding displays in combat.
*   Portrait click area changes made in combat were not applied when combat ended.
*   Portrait click areas were misplaced at scales other than 1 and for the target of target in the arc style.
*   The target of target was placed too far from the target by default in the arc style. Saved positions still at the old default are updated.
*   Combat opacity and the pet's idle fade did not update when combat started or ended.
*   The pet display stayed translucent after opening the settings without a pet.
*   Hidden Blizzard frames stayed hidden while the HUD was turned off.
*   Custom health colors turned red below 25 percent health.
*   Player and pet units without a resource showed an empty resource display.
*   Arcs did not update when the fallback for protected target values was used.
*   `/cleanhud calib` stored invalid values and rejected `reverse false`; invalid saved values are now reset.

## 1.2.1

*   Made left-clicking the pet and target-of-target portraits target the corresponding unit.
*   Updated target debuff duration labels to show seconds with `s` through 99 seconds and rounded-up whole minutes with `m` from 100 seconds.
*   Added a target threat percentage display that can be positioned independently.
*   Added remaining-duration text to player and target debuff icons when supported by the client.
*   Added separate options to fade the chat and quest tracker after five seconds without mouse hover; chat reappears when opened or when whisper and group messages arrive.
*   Added incoming direct-heal previews behind the current health value.

## 1.2.0

*   Added three display styles: bars, split spheres, and radial arcs.
*   Added independent positioning for health values, resource values, portraits, and unit groups.
*   Added editable size and scale ranges, custom health and resource colors, and position reset defaults.
*   Added health and resource scale marks to bars and spheres, matching the arc display.
*   Added unit portraits, levels, context menu buttons, and native aura containers.
*   Added options for hiding Blizzard unit frames, the player debuff display, chat, and the quest tracker.
*   Standardized slash commands under `/cleanhud`; removed the `/chud` and `/chudarc` aliases.
*   Placed drag handle labels below the settings window in the frame hierarchy.

## 1.1.0

*   Added configurable HUD positioning and controls for size, scale, and opacity.
*   Added a settings window with German and English text and a minimap button.
*   Added position reset controls and separate positioning for health and resource values.
*   Added bars and split spheres alongside the radial display, with scale marks and matching outlines.
*   Added configurable colors and per-unit display options.

## 1.0.0

*   Initial release of CleanHud for World of Warcraft: Forever (Interface 16001).
*   Added radial health and resource displays for the player, pet, target, and target of target.
*   Added numeric displays, portraits, and options to hide selected Blizzard unit frames.
*   Added support for the client's protected health and resource values.

***

# CleanHud (Deutsch)

CleanHud bringt die Lebens- und Ressourcenanzeigen für Spieler, Begleiter, Ziel, Ziel des Ziels und Fokus nah an das Kampfgeschehen. Wähle die passende Darstellung: schmale senkrechte Balken, geteilte Kugeln oder geschwungene Bögen. Jede Form bringt ein eigenes Standardlayout mit und merkt sich Größe und Positionen; beim Wechsel der Form musst du die Einheiten also nicht von Grund auf neu positionieren.

Die Beispiele zeigen dieselbe HUD-Anordnung in allen drei Formen. Portraits und Stufen machen die Einheiten erkennbar, Lebens- und Ressourcenwerte stehen jeweils neben ihrer Anzeige. Wähle die kompakte Balkenansicht, die runde geteilte Kugel oder die Bogenansicht, die den Bildschirmmittelpunkt einrahmt und unabhängig von den Standard-Einheitenfenstern funktioniert.

## Funktionen

*   Drei Darstellungsformen: schmale senkrechte Balken, geteilte Kugeln und Bögen.
*   Grundgröße und HUD-Skalierung per Schieberegler, dazu die Deckkraft im Kampf, mit Ziel und in Ruhe.
*   Einheiten-Gruppen, Portraits, Lebenswerte und Ressourcenwerte getrennt verschieben, per Zahleneingabe oder mit Ziehgriffen. Goldene Rahmen und eine durchgehende Vorschau helfen, solange der Tab „Position“ offen ist.
*   Größe, Positionen und Textausrichtung werden je Form gespeichert. Ein Klick stellt die Standardwerte der aktiven Form wieder her, für eine einzelne Einheit oder für alle Elemente.
*   Werte optional als Zahlen, Prozent oder beides anzeigen, mit wählbarer Textausrichtung.
*   Eingehende direkte Heilung erscheint hinter dem aktuellen Lebenswert.
*   Optionale Portraits, Stufen, Kontextmenüknöpfe und native Aura-Anzeigen. Seltene und Elite-Gegner erhalten einen farbigen Ring mit Lorbeerkranz.
*   Anzeige für das Fokus-Ziel mit Debuffs, eigenständig positionierbar; ein Linksklick auf das Portrait wählt den Fokus als Ziel.
*   Bedrohung des Ziels in Prozent, unabhängig positionierbar.
*   Eigene Farben für Leben, Ressourcen sowie Rahmen und Markierungen der Anzeigen. Eine eigene Lebensfarbe deaktiviert die automatische Rotfärbung bei niedrigem Lebensstand.
*   Vektorgrafiken für saubere Kanten bei unterschiedlicher Skalierung.
*   Optionen zum Ausblenden der Blizzard-Spieler-, Ziel- und Fokusfenster sowie der Debuffanzeige des Spielers.
*   Chat und Questtracker lassen sich bei Nichtbenutzung automatisch ausblenden. Bei Flüster-, Gruppen- und Gildennachrichten erscheint der Chat wieder.
*   Chatfenster lassen sich bis auf Bildschirmgröße vergrößern.
*   Deutsche und englische Einstellungen sowie eine Minimap-Schaltfläche für den schnellen Zugriff.
*   Für geschützte Lebens- und Ressourcenwerte des Clients ausgelegt; das Addon reicht sie ohne Lua-Berechnungen an unterstützte Anzeige-APIs weiter.

## Schmale Rahmen für die Standardoberfläche

CleanHud kann die Rahmen der Standardoberfläche durch schmale Rahmen passend zum HUD ersetzen. Diese Optionen sind standardmäßig aktiv, lassen sich in den Einstellungen abschalten und wirken auch bei ausgeschaltetem HUD.

*   Minimap und Minimap-Knöpfe
*   Taschenleiste und Menüband; offene Taschen und Fenster werden golden markiert
*   Aktions-, Begleiter- und Haltungsleisten
*   Erfahrungs- und Rufleiste
*   Chat-Eingabefeld
*   Die Rahmen von Lupe, Zonenname, Kalender und Addon-Zähler über der Minimap lassen sich ausblenden

Alle schmalen Rahmen haben eine gemeinsame Farbe. Standard ist Grau; in den Einstellungen kannst du eine eigene wählen.

## Die drei Darstellungsformen

*   **Balken:** Eine kompakte senkrechte Ansicht mit getrennten Lebens- und Ressourcenbalken.
*   **Geteilte Kugeln:** Leben und Ressource teilen sich eine runde Anzeige; jeder Wert füllt eine Hälfte, dazwischen liegt eine Trennlinie. Der Glanz folgt nach Serverzeit dem Stand von Sonne und Mond.
*   **Bögen:** Geschwungene Lebens- und Ressourcenkonturen liegen neben Portrait und Werteanzeigen der jeweiligen Einheit.

Alle drei Formen haben Markierungen bei 25, 50 und 75 Prozent, die den Fortschritt auf einen Blick zeigen.

Portraits, Stufen und Werte lassen sich unabhängig von den Einheitenanzeigen verschieben. So kannst du die Anordnung an den freien Platz um deinen Charakter anpassen.

## Befehle

*   `/cleanhud options` – Einstellungen öffnen oder schließen
*   `/cleanhud toggle` – HUD ein- oder ausschalten
*   `/cleanhud preview` – Vorschauwerte anzeigen
*   `/cleanhud size <n>` – Grundgröße einstellen (100 bis 500)
*   `/cleanhud reset` – alle HUD-Einstellungen zurücksetzen, einschließlich Positionen, Größe, Farben und Kalibrierung
*   `/cleanhud calib left|right start|finish|reverse <wert>` – Bogenkalibrierung ändern
*   `/cleanhud calib reset` – Standardkalibrierung wiederherstellen