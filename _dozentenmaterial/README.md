# Dozentenmaterial: Musterlösungen zu den Fallstudien

Musterlösungen zu den Fallstudien "Retro Games GmbH", für die das Buch nur Kontrollwerte oder gar keine Lösung enthält.

| Datei | Kapitel | Fallstudie | Label im Buch |
|:--|:--|:--|:--|
| `fallstudie-030-sortiment.qmd` | Aufbereiten | Welche Konsole fliegt aus dem Sortiment? | `exr-retroplay-sortiment` |
| `fallstudie-040-folien.qmd` | Verbildlichen | Drei Folien im Faktencheck | `exr-retroplay-folien` |
| `fallstudie-050-dashboard.qmd` | Zusammenfassen | Ein Dashboard mit Hilfe von KI | `exr-dashboard-ki` |
| `fallstudie-050-dashboard-beispiel.qmd` | Zusammenfassen | Beispiel-Dashboard dazu | `exr-dashboard-ki` |
| `fallstudie-060-preisgarantie.qmd` | Modellgüte | Die Preisgarantie | `exr-retroplay` |
| `fallstudie-070-produktfotos.qmd` | Zusammenhänge | Bringen mehr Produktfotos höhere Preise? | `exr-retroplay-fotos` |
| `fallstudie-080-ankauf.qmd` | Regression 1 | Was ist ein Ankauf wert? | `exr-retroplay-ankauf` |

Rendern (aus dem Hauptordner des Buchs):

```bash
quarto render _dozentenmaterial
```

Die HTML-Dateien landen in `_dozentenmaterial/_output/` (nicht getrackt).
`pruefe()` vergleicht die berechneten Werte mit den Kontrollwerten im Buch; ändert sich eine Aufgabe, bricht das Rendern ab oder die Lösung muss angepasst werden.

**Achtung:** Das Repo ist öffentlich. Einmal gepusht, können auch Studierende die Lösungen lesen.
