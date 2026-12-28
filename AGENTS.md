# Hinweise für die Arbeit an CleanHud

- CleanHud ist ein Lua-Addon für WoW: Forever, Interface-Kennung `16001`.
- Alle Projektdateien bleiben im Addon-Verzeichnis. Andere Verzeichnisse nur lesen oder ändern, wenn der Benutzer sie ausdrücklich freigibt.
- Projektdateien dürfen direkt bearbeitet werden; vollständige Datei-Inhalte müssen nicht im Chat ausgegeben werden.
- Sichtbare UI-Texte gehören nach `Modules/Localization.lua` und müssen Deutsch sowie Englisch unterstützen.
- Aura-Anzeigen verwenden die nativen `AuraContainer`; geschützte Aura-Daten nicht in Lua auslesen oder auswerten.
- Gesundheits- und Vorhersagewerte können geschützt sein. Sie unverändert an geeignete WoW-Anzeige-APIs weiterreichen und nicht in Lua verrechnen.
- HUD-Grafiken nur als SVG anlegen, keine TGA-Dateien. Vorgaben des Client-Parsers: `README.md`, Abschnitt „Grafiken bearbeiten“.
- Neue Dateien und Funktionen in die bestehende TOC-Ladefolge und das Modul-System einordnen.
- Bei Änderungen an Funktionen, Einstellungen oder Befehlen `README.md` auf Aktualität prüfen und Verhalten sowie bekannte Einschränkungen korrekt beschreiben.
