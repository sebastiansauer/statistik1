# Schemata für das Foliendeck 060-modellguete (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/060-modellguete.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
options(plot_medium = "folien")
theme_set(theme_med("folien"))

speichern <- function(plot, name, hoehe) {
  ggsave(file.path("slides/abbildungen", paste0("060-modellguete-", name, ".png")),
         plot, width = 7.5, height = hoehe, dpi = 200, bg = "white")
}

# Konstante abziehen verschiebt den Berg, ohne die Form zu ändern (Schema)
x <- seq(-4, 12, 0.02)
berge <- rbind(data.frame(x = x, y = dnorm(x, 8), g = "roh"),
               data.frame(x = x, y = dnorm(x, 0), g = "abw"))
p_berg <- ggplot(berge, aes(x, y, group = g)) +
  geom_line(aes(color = I(ifelse(g == "abw", blue, mittelgrau))), linewidth = 1.5) +
  annotate("segment", x = 6.4, xend = 1.6, y = 0.2, yend = 0.2, linewidth = 1,
           color = dunkelgrau, arrow = arrow(length = unit(0.12, "inches"), type = "closed")) +
  annotate("text", x = 4, y = 0.27, size = 6, color = dunkelgrau, label = "Mittelwert\nabziehen", lineheight = 0.9) +
  annotate("text", x = 0, y = 0.45, size = 6.5, fontface = "bold", color = textfarbe(blue),
           label = "Abweichungen") +
  annotate("text", x = 8, y = 0.45, size = 6.5, fontface = "bold", color = dunkelgrau,
           label = "Daten") +
  scale_x_continuous(breaks = c(0, 8), labels = c("0", "Mittelwert")) +
  coord_cartesian(ylim = c(0, 0.48)) +
  labs(x = NULL, y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus()
speichern(p_berg, "berg-verschieben", 3.1)

# Zwei Lieferdienste: gleicher Mittelwert, verschiedene Streuung (Zahlen aus dem Kapitel)
lief <- data.frame(y = c(2, 1), von = c(25, 10), bis = c(35, 90),
                   farbe = c(blue, orange),
                   text = c("fast immer 25 bis 35 Minuten", "mal 10, mal 90 Minuten"))
p_lief <- ggplot(lief) +
  referenzlinie(xintercept = 30) +
  geom_segment(aes(x = von, xend = bis, y = y, yend = y, color = I(farbe)), linewidth = 5) +
  geom_text(aes(x = c(37, 90), y = c(2, 1.33), hjust = c(0, 1), label = text,
                color = I(textfarbe(farbe))), size = 6.5, fontface = "bold") +
  annotate("text", x = 31, y = 2.55, hjust = 0, size = 6, color = dunkelgrau,
           label = "Mittelwert beider Dienste: 30") +
  scale_x_continuous(breaks = c(10, 30, 50, 70, 90), limits = c(5, 95)) +
  coord_cartesian(ylim = c(0.7, 2.7)) +
  labs(x = "Lieferzeit (Minuten)", y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus()
speichern(p_lief, "lieferdienste", 3.2)
