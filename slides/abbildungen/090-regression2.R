# Schemata für das Foliendeck 090-regression2 (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/090-regression2.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
options(plot_medium = "folien", tufte_streu = FALSE)
theme_set(theme_med("folien"))

# Punkt- vs. Bereichsschätzung; schmales vs. breites Intervall (Schema ohne Daten)
ki <- data.frame(y = c(2, 1), von = c(-0.5, -1.7), bis = c(0.5, 1.7))
p <- ggplot() +
  geom_segment(data = ki, aes(x = von, xend = bis, y = y, yend = y),
               linewidth = 4, color = okabe_linie[2]) +
  annotate("point", x = 0, y = 3, size = 5, color = dunkelgrau) +
  annotate("text", x = 2.1, y = 3, hjust = 0, size = 6, fontface = "bold",
           color = dunkelgrau, label = "Punktschätzung") +
  annotate("text", x = 2.1, y = 1:2, hjust = 0, size = 6, fontface = "bold",
           color = okabe_text[2],
           label = c("breites CI: ungenauer", "schmales CI: genauer")) +
  scale_x_continuous(breaks = NULL, limits = c(-2, 5.4)) +
  coord_cartesian(ylim = c(0.6, 3.4)) +
  labs(x = "Koeffizient", y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus() +
  theme(axis.title.x = element_text(hjust = 0.27))
ggsave("slides/abbildungen/090-regression2-punkt-bereich.png", p,
       width = 7.5, height = 2.6, dpi = 200, bg = "white")
