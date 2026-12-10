# MinePuzzle

Ein Minesweeper-artiges Puzzlespiel für Smartphones und Tablets, gebaut mit Godot 4.7.

## Steuerung

- **Kurzer Tipp / Linksklick:** Feld aufdecken
- **Langer Druck (0,3 s) / Rechtsklick:** Flagge setzen oder entfernen
- **Flaggen-Modus** (Flaggen-Button oben): Tipp setzt Flaggen, langer Druck deckt auf

## Projektstruktur

- `scenes/` – Hauptmenü (`menu.tscn`), Spiel (`main.tscn`), Einstellungen (`settings.tscn`), Spielfeld-Zelle (`cell.tscn`)
- `scripts/` – Spiellogik (`Board.gd`, `Cell.gd`), Menüs, `SafeAreaContainer.gd` für Notch/Safe Area
- `shaders/` – Hintergrundverlauf
- `assets/` – Icons (Tabler Icons) und Sounds (Kenney, CC0)

## Starten

Projekt im Godot Project Manager über **Import** → `project.godot` öffnen und mit F5 starten.
