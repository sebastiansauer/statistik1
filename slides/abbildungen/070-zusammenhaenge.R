# Schemata für das Foliendeck 070-zusammenhaenge (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/070-zusammenhaenge.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
library(patchwork)
options(plot_medium = "folien")
theme_set(theme_med("folien"))
options(tufte_streu = FALSE)  # Schemata ohne Rug und Range-Frame

speichern <- function(plot, name, hoehe) {
  ggsave(file.path("slides/abbildungen", paste0("070-zusammenhaenge-", name, ".png")),
         plot, width = 7.5, height = hoehe, dpi = 200, bg = "white")
}

# Was sagt r aus? Vorzeichen = Richtung, Absolutwert = Stärke
pfeil <- arrow(length = unit(0.12, "inches"), type = "closed")
p_r <- ggplot() +
  annotate("segment", x = -0.08, xend = -1, y = 1.7, linewidth = 1.6,
           color = okabe_linie[1], arrow = pfeil) +
  annotate("segment", x = 0.08, xend = 1, y = 1.7, linewidth = 1.6,
           color = blue, arrow = pfeil) +
  annotate("text", x = c(-0.54, 0.54), y = 2.15, size = 6.5, fontface = "bold",
           color = c(textfarbe(okabe_linie[1]), textfarbe(blue)),
           label = c("negativ: gegensinnig", "positiv: gleichsinnig")) +
  annotate("text", x = c(-0.54, 0.54), y = 1.3, size = 6, color = dunkelgrau,
           label = "immer stärker") +
  scale_x_continuous(
    breaks = c(-1, 0, 1), limits = c(-1.25, 1.25),
    labels = c("-1\nperfekt\nnegativ", "0\nkein linearer\nZusammenhang", "+1\nperfekt\npositiv")) +
  coord_cartesian(ylim = c(1, 2.4)) +
  labs(x = NULL, y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus() +
  theme(axis.line.x = element_line(color = dunkelgrau),
        axis.ticks.x = element_line(color = dunkelgrau),
        axis.text.x = element_text(color = fast_schwarz))
speichern(p_r, "r-skala", 3)

# Vertiefung: mit und ohne die zwei Extremauktionen
mariokart <- read.csv("data/mariokart.csv")
mariokart$extrem <- mariokart$total_pr >= 100
print(c(n = nrow(mariokart), extrem = sum(mariokart$extrem),
        r = cor(mariokart$total_pr, mariokart$ship_pr),
        r_ohne = with(subset(mariokart, !extrem), cor(total_pr, ship_pr)),
        rho = cor(mariokart$total_pr, mariokart$ship_pr, method = "spearman")))
streu <- function(d, zusatz) {
  ggplot(d, aes(ship_pr, total_pr)) +
    geom_point(aes(color = I(ifelse(extrem, okabe_linie[5], dunkelgrau)),
                   size = I(ifelse(extrem, 4, 2)), alpha = I(ifelse(extrem, 1, 0.5)))) +
    labs(title = sprintf("%s: r = %.2f", zusatz, cor(d$total_pr, d$ship_pr)),
         subtitle = "Gesamtpreis (Dollar)", x = "Versandkosten (Dollar)", y = NULL) +
    theme_streu("folien", base_size = 16)
}
# Achsen bewusst verschieden: rechts auf die übrigen Auktionen vergrößert
p_ex <- streu(mariokart, "Alle") + streu(subset(mariokart, !extrem), "Ohne die zwei")
speichern(p_ex, "zwei-auktionen", 3.7)
