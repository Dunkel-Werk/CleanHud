# CleanHud 1.1.0

CleanHud displays important game values beside character portraits in World of Warcraft: Forever. It lets you see at a glance how much health, mana, energy, or another resource remains.

## Installation

1. Place the `CleanHud` folder in the game's add-on directory: `Interface/AddOns`.
2. Restart the game. If you update files while the game is running, you can enter `/reload` instead.

## Opening the settings and moving displays

Open the settings with `/chud options`, `/cleanhud options`, or by clicking the CleanHud icon on the minimap.

While the settings window is open, handles appear on CleanHud displays. Drag a handle to move its display. In the **Position** section, you can also align values and character portraits precisely. It has separate subsections for the player, pet, target, and target of target.

You can change the size of CleanHud displays in the settings. The **+** button below a character portrait keeps its fixed size and opens the menu for that unit.

## What is displayed

- **Player and pet:** Health and resource, with optional character portrait and level.
- **Target:** Health and resource, along with the portrait and level of the selected enemy or character.
- **Target of target:** Health and resource for the unit currently being attacked by your target. For example, this may be your character when an enemy is attacking you.
- **Threat:** Beside the target portrait, you can see how much threat your character has generated against the current target. At 100%, the target may attack you. Green means 0–50%, yellow 51–90%, and red 91–100%. Hover over the number for a color legend. Only your own threat is shown; your pet's threat is not added. The display stays empty until the game provides threat data.
- **Auras:** Helpful effects (buffs) and harmful effects (debuffs) on the target, as well as harmful effects on your character. If your game version supports aura timers, the remaining time appears as a number on the icon. Whole seconds are rounded up; at 100 seconds or more, `99+` is shown.
- **Incoming healing:** A preview adds expected direct healing to current health. Depending on the game version, healing over time and channeled healing may not be shown.

Health and resource displays come in three shapes: **bar**, **orb**, or **arc**. In the orb layout, health and resource share one orb.

## Options

- Under **General** and **Elements**, you can show or hide individual displays, character portraits, and levels.
- Under **Values**, choose whether each unit shows a value, a percentage, both, or neither.
- Under **Colors**, choose custom colors for health and resources.
- Under **Opacity**, set how visible the displays are in combat, while you have a target, and out of combat.
- Under **Advanced**, you can hide the chat and quest tracker after five seconds without mouse activity. The chat reappears when you open the input box or receive whispers and group messages. Hiding the quest tracker may not work reliably, depending on the Forever client.
- Also under **Advanced**, you can hide the built-in player and target frames. The built-in display for harmful effects on your character is hidden by default and can be enabled there.

## Chat commands

Enter these commands in chat:

- `/chud options` — open the settings
- `/chud toggle` — turn CleanHud on or off
- `/chud preview` — show sample values to check the display
- `/chud size <number>` — change the base display size
- `/chud reset` — reset arc calibration to the defaults

You can configure the shape and fill direction of arcs under **Advanced**. You can also adjust the start and end of each arc there.

## Language

Settings and help text are available in English and German. CleanHud uses the language selected in the game.

---

# CleanHud 1.1.0

CleanHud zeigt wichtige Spielwerte neben den Charakterbildern in World of Warcraft: Forever. So siehst du auf einen Blick, wie viel Leben und Mana, Energie oder eine andere Ressource noch vorhanden sind.

## Installation

1. Lege den Ordner `CleanHud` in den Add-on-Ordner des Spiels: `Interface/AddOns`.
2. Starte das Spiel neu. Wenn du Dateien bei laufendem Spiel aktualisierst, kannst du stattdessen `/reload` eingeben.

## Einstellungen öffnen und Anzeigen verschieben

Öffne die Einstellungen mit `/chud options`, `/cleanhud options` oder einem Klick auf das CleanHud-Symbol an der Minikarte.

Solange das Einstellungsfenster geöffnet ist, erscheinen Ziehpunkte an den CleanHud-Anzeigen. Ziehe einen Punkt, um die zugehörige Anzeige zu verschieben. Im Bereich **Position** kannst du außerdem Werte und Charakterbilder genau ausrichten. Dort gibt es eigene Unterbereiche für Spieler, Begleiter, Ziel und Ziel des Ziels.

Die Größe der CleanHud-Anzeigen lässt sich in den Einstellungen ändern. Der **+**-Knopf unter einem Charakterbild behält dabei seine feste Größe und öffnet das Menü für die zugehörige Einheit.

## Was angezeigt wird

- **Spieler und Begleiter:** Leben und Ressource sowie auf Wunsch Charakterbild und Stufe.
- **Ziel:** Leben und Ressource sowie Charakterbild und Stufe des ausgewählten Gegners oder Charakters.
- **Ziel des Ziels:** Leben und Ressource der Einheit, die dein Ziel gerade angreift. Das kann zum Beispiel dein Charakter sein, wenn dich ein Gegner angreift.
- **Bedrohung:** Neben dem Zielbild steht, wie viel Bedrohung dein Charakter beim aktuellen Ziel aufgebaut hat. Bei 100 % kann das Ziel dich angreifen. Grün bedeutet 0–50 %, Gelb 51–90 % und Rot 91–100 %. Wenn du mit dem Mauszeiger über die Zahl fährst, erscheint ein Hinweis zu den Farben. Angezeigt wird nur deine eigene Bedrohung; die deines Begleiters wird nicht dazugerechnet. Solange das Spiel noch keine Bedrohungsdaten liefert, bleibt die Anzeige leer.
- **Effekte:** Positive Effekte (Buffs) und negative Effekte (Debuffs) am Ziel sowie negative Effekte auf deinem Charakter. Wenn deine Spielversion die Timeranzeige unterstützt, steht die verbleibende Zeit als Zahl auf dem Symbol. Ganze Sekunden werden aufgerundet; ab 100 Sekunden erscheint `99+`.
- **Eingehende Heilung:** Eine Vorschau zeigt erwartete direkte Heilung zusätzlich zum aktuellen Leben. Je nach Spielversion werden Heilung über Zeit und kanalisierte Heilung möglicherweise nicht angezeigt.

Die Lebens- und Ressourcenanzeigen gibt es in drei Formen: als **Balken**, als **Kugel** oder als **Bogen**. Bei der Kugelform teilen sich Leben und Ressource eine Kugel.

## Optionen

- Unter **Allgemein** und **Elemente** kannst du einzelne Anzeigen, Charakterbilder und Stufen ein- oder ausblenden.
- Unter **Werte** wählst du für jede Einheit, ob ein Wert, ein Prozentwert, beides oder nichts angezeigt wird.
- Unter **Farben** kannst du eigene Farben für Leben und Ressourcen wählen.
- Unter **Deckkraft** stellst du ein, wie deutlich die Anzeigen im Kampf, mit einem Ziel und außerhalb des Kampfes erscheinen.
- Unter **Erweitert** kannst du den Chat und den Questtracker nach fünf Sekunden ohne Mauszeigerkontakt ausblenden. Der Chat erscheint beim Öffnen des Eingabefelds sowie bei eingehenden Flüster- und Gruppennachrichten wieder. Das Ausblenden des Questtrackers funktioniert je nach Verhalten des Forever-Clients möglicherweise nicht zuverlässig.
- Ebenfalls unter **Erweitert** kannst du die eingebauten Spieler- und Zielfenster ausblenden. Die eingebaute Anzeige für negative Effekte auf deinem Charakter ist standardmäßig ausgeblendet und kann dort wieder eingeschaltet werden.

## Chatbefehle

Gib diese Befehle im Chat ein:

- `/chud options` — Einstellungen öffnen
- `/chud toggle` — CleanHud ein- oder ausschalten
- `/chud preview` — Beispielwerte zum Prüfen der Anzeige zeigen
- `/chud size <Zahl>` — Grundgröße der Anzeigen ändern
- `/chud reset` — Bogenkalibrierung auf die Standardwerte zurücksetzen

Die Form und Füllrichtung der Bögen kannst du im Bereich **Erweitert** einstellen. Dort kannst du auch Anfang und Ende jedes Bogens anpassen.

## Sprache

Die Einstellungen und Hilfetexte sind auf Deutsch und Englisch verfügbar. CleanHud verwendet die Spracheinstellung des Spiels.
