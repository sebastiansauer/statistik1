# Schemata für das Foliendeck 010-rahmen (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/010-rahmen.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
options(plot_medium = "folien")
theme_set(theme_med("folien"))

speichern <- function(plot, name, hoehe) {
  ggsave(file.path("slides/abbildungen", paste0("010-rahmen-", name, ".png")),
         plot, width = 7.5, height = hoehe, dpi = 200, bg = "white")
}

# Residuum: Schachspieler aus Abbildung fig-groesse des Kapitels
schach <- data.frame(id = 1:5, groesse = c(161, 198, 151, 171, 192))
mw <- mean(schach$groesse)
p_res <- ggplot(schach, aes(id, groesse)) +
  referenzlinie(yintercept = mw) +
  annotate("segment", x = 2, xend = 2, y = mw, yend = 198, color = blue, linewidth = 2) +
  geom_point(size = 4, color = dunkelgrau) +
  annotate("text", x = 2.12, y = 187, hjust = 0, size = 6.5, fontface = "bold",
           color = textfarbe(blue), label = "Residuum") +
  annotate("text", x = 5.35, y = mw - 5, hjust = 0, size = 6.5, color = dunkelgrau,
           label = "Mittelwert") +
  scale_x_continuous(breaks = 1:5, limits = c(0.7, 6.4)) +
  labs(x = "Spielernummer (Schach)", y = "Körpergröße (cm)") +
  tufte_aus() + ohne_gitter()
speichern(p_res, "residuum", 3.3)

# Stetig vs. diskret: zwei Zahlenstrahlen (Schema)
stetig <- data.frame(x = c(0.5, 2, 3.5), label = c("1.60 m", "1.605 m", "1.61 m"))
diskret <- data.frame(x = 0:4)
p_sd <- ggplot() +
  annotate("text", x = 0, y = 4.4, hjust = 0, size = 7, fontface = "bold", color = textfarbe(blue),
           label = "stetig: Körpergröße") +
  annotate("segment", x = 0, xend = 4, y = 3.4, yend = 3.4, linewidth = 2.5, color = blue) +
  geom_point(data = stetig, aes(x, 3.4), size = 5, color = dunkelgrau) +
  geom_text(data = stetig, aes(x, 2.8, label = label), size = 6.5, color = dunkelgrau) +
  annotate("text", x = 0, y = 1.5, hjust = 0, size = 7, fontface = "bold", color = textfarbe(blue),
           label = "diskret: Anzahl der Kinder") +
  geom_point(data = diskret, aes(x, 0.6), size = 5, color = blue) +
  geom_text(data = diskret, aes(x, 0, label = x), size = 6.5, color = dunkelgrau) +
  coord_cartesian(xlim = c(-0.1, 4.1), ylim = c(-0.2, 4.7)) +
  theme_leer() + tufte_aus()
speichern(p_sd, "stetig-diskret", 3.8)
