# Schemata für das Foliendeck 050-zusammenfassen (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/050-zusammenfassen.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
options(plot_medium = "folien")
theme_set(theme_med("folien"))
options(tufte_streu = FALSE)  # keine Rahmenlinie an der ausgeblendeten y-Achse

# Quantile: Median halbiert, die Mediane der Hälften vierteln
# (gerundete Quartile aus dem Kapitel)
viertel <- data.frame(x = 1:4 - 0.5, farbe = c("#D9D9D9", "#BFBFBF", "#D9D9D9", "#BFBFBF"),
                      text = c("billigstes\nViertel", "", "", "teuerstes\nViertel"))
marken <- data.frame(x = c(1, 2, 3), text = c("41 Dollar", "46 Dollar", "54 Dollar"),
                     farbe = c(dunkelgrau, okabe_text[1], dunkelgrau),
                     strich = c(dunkelgrau, okabe_linie[1], dunkelgrau))
q <- ggplot() +
  geom_tile(data = viertel, aes(x, 0, fill = I(farbe)), width = 1, height = 1) +
  geom_text(data = viertel, aes(x, 0, label = text), size = 6, lineheight = 0.9,
            color = fast_schwarz) +
  geom_segment(data = marken, aes(x = x, y = -0.5, yend = 0.75, color = I(strich)),
               linewidth = 1.2) +
  geom_text(data = marken, aes(x, 1, label = text, color = I(farbe)), size = 6,
            fontface = "bold") +
  annotate("text", x = 2, y = 1.35, size = 6, fontface = "bold", color = okabe_text[1],
           label = "Median") +
  annotate("text", x = c(1, 3), y = 1.55, size = 5.2, color = dunkelgrau, lineheight = 0.9,
           label = c("Median der\nbilligeren Hälfte", "Median der\nteureren Hälfte")) +
  scale_x_continuous(breaks = NULL) +
  coord_cartesian(xlim = c(0, 4), ylim = c(-0.5, 1.95)) +
  labs(x = "Mariokart-Spiele unter 100 Dollar, nach Preis sortiert", y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus()
ggsave("slides/abbildungen/050-zusammenfassen-quartile-halbieren.png", q,
       width = 7.5, height = 2.7, dpi = 200, bg = "white")

# Gehälter im Start-up: Mittelwert vs. Median (Daten aus dem Kapitel)
# Median orange, Mittelwert blau (wie in den Diagrammen des Kapitels)
gehaelter <- c(28, 29, 30, 30, 31, 32, 33, 34, 35, 300)
d <- data.frame(x = gehaelter, y = 0)
d$y[4] <- 0.22  # die zweite 30 über die erste stapeln
p <- ggplot(d, aes(x, y)) +
  geom_vline(xintercept = median(gehaelter), color = okabe_linie[1], linewidth = 1.2) +
  geom_vline(xintercept = mean(gehaelter), color = okabe_linie[2], linewidth = 1.2) +
  geom_point(size = 3.5, alpha = 0.7, color = dunkelgrau) +
  annotate("text", x = median(gehaelter) - 4, y = 1.3, hjust = 1, size = 6,
           fontface = "bold", color = okabe_text[1], lineheight = 0.9,
           label = sprintf("Median\n%.1f", median(gehaelter))) +
  annotate("text", x = mean(gehaelter) + 4, y = 1.3, hjust = 0, size = 6,
           fontface = "bold", color = okabe_text[2], lineheight = 0.9,
           label = sprintf("Mittelwert\n%.1f", mean(gehaelter))) +
  annotate("text", x = 21, y = 0.1, hjust = 1, size = 6, color = dunkelgrau,
           lineheight = 0.9, label = "neun\nBeschäftigte") +
  annotate("text", x = 300, y = 0.4, size = 6, color = dunkelgrau, label = "Gründerin") +
  scale_x_continuous(breaks = c(0, 100, 200, 300), limits = c(-65, 325)) +
  coord_cartesian(ylim = c(-0.2, 1.7)) +
  labs(x = "Gehalt (1000 Euro im Jahr)", y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus()
ggsave("slides/abbildungen/050-zusammenfassen-gehaelter.png", p,
       width = 7.5, height = 2.5, dpi = 200, bg = "white")
