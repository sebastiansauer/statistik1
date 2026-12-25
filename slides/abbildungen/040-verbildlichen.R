# Schemata für das Foliendeck 040-verbildlichen (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/040-verbildlichen.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
options(plot_medium = "folien")
theme_set(theme_med("folien"))

speichern <- function(plot, name, breite = 7.5, hoehe) {
  ggsave(file.path("slides/abbildungen", paste0("040-verbildlichen-", name, ".png")),
         plot, width = breite, height = hoehe, dpi = 200, bg = "white")
}

# Normalverteilung: Mittelwert = Median = Modus, Streuung sigma
nv <- data.frame(x = seq(-3.2, 3.2, 0.01))
nv$dichte <- dnorm(nv$x)
p_nv <- ggplot(nv, aes(x, dichte)) +
  annotate("segment", x = 0, xend = 0, y = 0, yend = dnorm(0), color = mittelgrau,
           linetype = "dashed", linewidth = 0.8) +
  geom_line(linewidth = 1.2, color = dunkelgrau) +
  annotate("segment", x = 0, xend = 1, y = dnorm(1), yend = dnorm(1),
           color = blue, linewidth = 1.2,
           arrow = arrow(ends = "both", length = unit(0.12, "inches"))) +
  annotate("text", x = 0.5, y = dnorm(1) - 0.03, label = "σ", size = 8,
           fontface = "bold", color = textfarbe(blue)) +
  annotate("text", x = 0, y = 0.43, size = 6, color = dunkelgrau,
           label = "Mittelwert = Median = Modus") +
  scale_x_continuous(breaks = 0, labels = "μ", limits = c(-3.2, 3.2)) +
  labs(x = NULL, y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus() +
  theme(axis.text.x = element_text(size = 24, face = "bold"))
speichern(p_nv, "normalverteilung", breite = 5, hoehe = 3.9)

# Faustregeln nach Cohen: Betrag von r und Stärke des Zusammenhangs
stufen <- c("kein", "schwach", "mittel", "stark", "perfekt")
r_tab <- data.frame(r = c(0, 0.1, 0.3, 0.5, 1),
                    staerke = factor(stufen, levels = rev(stufen)))
p_r <- ggplot(r_tab, aes(r, staerke)) +
  geom_col(width = 0.7, fill = mittelgrau) +
  geom_text(aes(label = c("0", "0.1", "0.3", "0.5", "1")), hjust = -0.4, size = 6.5,
            fontface = "bold", color = fast_schwarz) +
  scale_x_continuous(limits = c(0, 1.1), expand = c(0, 0)) +
  labs(x = "Betrag des Korrelationskoeffizienten r", y = NULL, subtitle = "Zusammenhang") +
  ohne_gitter() +
  theme(axis.text.x = element_blank(), axis.text.y = element_text(size = 19))
speichern(p_r, "korrelation-faustregeln", hoehe = 3.7)

# Anatomie des Boxplots: total_pr ohne Extremwerte (wie im Kapitel)
preis <- subset(read.csv("data/mariokart.csv"), total_pr < 100)$total_pr
b <- boxplot.stats(preis)
q <- unname(quantile(preis, c(0.25, 0.5, 0.75)))
txt <- function(x, y, label, ...) {
  annotate("text", x = x, y = y, label = label, size = 5.6, lineheight = 0.9,
           color = dunkelgrau, ...)
}
strich <- function(x, von, bis) {
  annotate("segment", x = x, xend = x, y = von, yend = bis, color = mittelgrau, linewidth = 0.6)
}
p_box <- ggplot() +
  annotate("segment", x = b$stats[1], xend = q[1], y = 0, yend = 0, linewidth = 1) +
  annotate("segment", x = q[3], xend = b$stats[5], y = 0, yend = 0, linewidth = 1) +
  annotate("rect", xmin = q[1], xmax = q[3], ymin = -0.4, ymax = 0.4,
           fill = hellgrau, color = "black", linewidth = 0.8) +
  annotate("segment", x = q[2], xend = q[2], y = -0.4, yend = 0.4, linewidth = 2.6, color = blue) +
  annotate("point", x = b$out, y = 0, size = 4) +
  strich(q, 0.45, 0.68) +
  txt(q[1], 0.95, sprintf("1. Quartil\n%.0f", q[1]), hjust = 0.95) +
  annotate("text", x = q[2], y = 0.95, label = sprintf("Median\n%.0f", q[2]), size = 5.6,
           lineheight = 0.9, fontface = "bold", color = textfarbe(blue)) +
  txt(q[3], 0.95, sprintf("3. Quartil\n%.0f", q[3]), hjust = 0.05) +
  annotate("segment", x = q[1], xend = q[3], y = -0.6, yend = -0.6, color = mittelgrau,
           linewidth = 0.8, arrow = arrow(ends = "both", length = unit(0.1, "inches"))) +
  txt(mean(q[c(1, 3)]), -0.92, "Box (IQR):\ninnere 50 %") +
  txt(mean(c(b$stats[1], q[1])), -0.32, "Antenne") +
  txt(mean(c(q[3], b$stats[5])), -0.32, "Antenne") +
  txt(b$out, 0.38, "Extremwert", hjust = 0.7) +
  scale_x_continuous(breaks = seq(30, 70, 10), limits = c(28, 78)) +
  coord_cartesian(ylim = c(-1.15, 1.2)) +
  labs(x = "total_pr (Dollar)", y = NULL) +
  ohne_y_achse() + ohne_gitter()
speichern(p_box, "boxplot-anatomie", hoehe = 3.7)
