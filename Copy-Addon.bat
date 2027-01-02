@echo off
setlocal

rem Kopiert die Addon-Dateien in den AddOns-Ordner und ueberschreibt sie dort.
rem Im Ziel wird nichts geloescht. Dateiauswahl wie in Create-Zip.ps1.

rem === Zielverzeichnis hier anpassen ===
set "TARGET=C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\CleanHud"

rem Optional: anderes Ziel als erster Parameter, z. B. Copy-Addon.bat "D:\Test\CleanHud"
if not "%~1"=="" set "TARGET=%~1"

rem Quelle ist der Ordner dieses Skripts. Der Punkt verhindert, dass der
rem abschliessende Backslash das Anfuehrungszeichen maskiert.
set "SOURCE=%~dp0."

rem Der uebergeordnete Ordner muss existieren, sonst ist der Pfad vermutlich falsch.
if not exist "%TARGET%\..\" goto :missing

rem /IS /IT: auch gleiche und nur in Attributen abweichende Dateien ueberschreiben.
set "OPTIONS=/IS /IT /R:2 /W:1 /NJH /NJS /NDL /NP"

rem Robocopy meldet erst ab Code 8 einen Fehler, darunter war das Kopieren erfolgreich.
robocopy "%SOURCE%" "%TARGET%" CleanHud.toc Core.lua THIRD_PARTY_LICENSES.txt %OPTIONS%
if errorlevel 8 goto :failed
robocopy "%SOURCE%\Modules" "%TARGET%\Modules" *.lua %OPTIONS%
if errorlevel 8 goto :failed
robocopy "%SOURCE%\media" "%TARGET%\media" *.svg *.png %OPTIONS%
if errorlevel 8 goto :failed

echo.
echo Fertig. Kopiert nach: "%TARGET%"
pause
exit /b 0

:missing
echo FEHLER: Der uebergeordnete Ordner des Ziels existiert nicht: "%TARGET%"
echo Bitte TARGET in diesem Skript anpassen.
pause
exit /b 1

:failed
echo.
echo FEHLER: Nicht alle Dateien wurden kopiert nach: "%TARGET%"
pause
exit /b 1
