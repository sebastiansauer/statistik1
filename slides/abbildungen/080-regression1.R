# Schemata für das Foliendeck 080-regression1 (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/080-regression1.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
options(plot_medium = "folien")
theme_set(theme_med("folien"))

speichern <- function(plot, name, breite, hoehe) {
  ggsave(file.path("slides/abbildungen", paste0("080-regression1-", name, ".png")),
         plot, width = breite, height = hoehe, dpi = 200, bg = "white")
}

noten2 <- read.csv("data/noten2.csv")
lm0 <- lm(y ~ 1, data = noten2)
lm_toni <- lm(y ~ x, data = noten2)

# Residuum: Abstand einer Beobachtung zur Geraden (Farben wie in der Formel)
options(tufte_streu = FALSE)  # ohne Rug: Platz für die Beschriftung
i <- which.min(resid(lm_toni))
beob <- data.frame(x = noten2$x[i], y = noten2$y[i], yhat = fitted(lm_toni)[i])
p_res <- ggplot(noten2, aes(x, y)) +
  geom_point(color = mittelgrau, alpha = 0.35, size = 2) +
  geom_abline(intercept = coef(lm_toni)[1], slope = coef(lm_toni)[2],
              color = modelcol, linewidth = 1.2) +
  geom_segment(data = beob, aes(xend = x, yend = yhat), color = errorcol, linewidth = 1.6) +
  geom_point(data = beob, color = ycol, size = 5) +
  geom_point(data = beob, aes(y = yhat), color = modelcol, size = 4) +
  annotate("text", x = beob$x + 1.5, y = beob$y + 1, label = "y[i]", parse = TRUE, size = 8,
           hjust = 0, color = textfarbe(ycol)) +
  annotate("label", x = beob$x - 1, y = beob$yhat + 12, fill = "white", border.colour = NA, label = "hat(y)[i]", parse = TRUE, size = 8,
           hjust = 1, color = textfarbe(modelcol)) +
  annotate("text", x = beob$x + 2, y = mean(c(beob$y, beob$yhat)) - 3, label = "e[i]", parse = TRUE,
           size = 8, hjust = 0, color = textfarbe(errorcol)) +
  labs(x = "Lernzeit (Stunden)", y = NULL, subtitle = "Klausurpunkte") +
  ohne_gitter() + tufte_aus()
speichern(p_res, "residuum", 5, 4.4)
options(tufte_streu = TRUE)

# R-Quadrat: Anteil, um den die Fehlerstreuung (MSE) sinkt
mse_w <- c(mean(resid(lm0)^2), mean(resid(lm_toni)^2))
d_mse <- data.frame(modell = factor(c("Nullmodell", "lm_toni"), levels = c("Nullmodell", "lm_toni")),
                    mse = mse_w)
p_r2 <- ggplot(d_mse, aes(modell, mse)) +
  geom_col(width = 0.6, fill = mittelgrau) +
  annotate("rect", xmin = 1.7, xmax = 2.3, ymin = mse_w[2], ymax = mse_w[1],
           fill = NA, color = blue, linetype = "dashed", linewidth = 0.9) +
  annotate("text", x = 2, y = mean(mse_w), size = 6.5, fontface = "bold", color = textfarbe(blue),
           lineheight = 0.9, label = sprintf("R² = %.2f", 1 - mse_w[2] / mse_w[1])) +
  geom_text(aes(y = mse / 2, label = sprintf("%.0f\n(%.0f %%)", mse, 100 * mse / mse_w[1])),
            size = 6.5, fontface = "bold", color = fast_schwarz, lineheight = 0.9) +
  scale_y_continuous(NULL, breaks = NULL, expand = c(0, 0), limits = c(0, 200)) +
  labs(x = NULL, y = NULL, subtitle = "Fehlerstreuung (MSE)") +
  ohne_gitter() +
  theme(axis.text.x = element_text(size = 19))
speichern(p_r2, "r2-anteil", 5, 4.2)

# r und R-Quadrat: gleiche Schritte in r, ungleiche Schritte in R-Quadrat
kurve <- data.frame(r = seq(0, 1, 0.01))
kurve$r2 <- kurve$r^2
schritt <- function(von, bis, farbe, x_text, y_text) {
  list(
    annotate("segment", x = von, xend = bis, y = von^2, yend = von^2, color = farbe, linewidth = 1),
    annotate("segment", x = bis, xend = bis, y = von^2, yend = bis^2, color = farbe, linewidth = 2.5),
    annotate("text", x = x_text, y = y_text, size = 6.5, fontface = "bold", color = textfarbe(farbe),
             label = sprintf("+%.2f", bis^2 - von^2)))
}
p_rr2 <- ggplot(kurve, aes(r, r2)) +
  geom_line(linewidth = 1.2, color = mittelgrau) +
  schritt(0.1, 0.2, dunkelgrau, 0.13, 0.12) + schritt(0.7, 0.8, blue, 0.92, 0.56) +
  scale_x_continuous(breaks = c(0.1, 0.2, 0.7, 0.8), limits = c(0, 1.02)) +
  scale_y_continuous(breaks = c(0, 0.5, 1)) +
  labs(x = "Korrelation r", y = NULL, subtitle = "R-Quadrat") +
  ohne_gitter() + tufte_aus()
speichern(p_rr2, "r-r2", 5, 4.4)

# Einflussreiche Beobachtungen: Gerade mit und ohne die zwei Extremauktionen
options(tufte_streu = FALSE)  # sonst entfallen die Achsenwerte über 100 Dollar
mario <- read.csv("data/mariokart.csv")
mario$extrem <- mario$total_pr > 100
lm_alle <- lm(total_pr ~ ship_pr, data = mario)
lm_ohne <- lm(total_pr ~ ship_pr, data = subset(mario, !extrem))
gerade <- data.frame(ship_pr = c(0, max(mario$ship_pr)))
p_einfluss <- ggplot(mario, aes(ship_pr, total_pr)) +
  geom_point(data = subset(mario, !extrem), color = dunkelgrau, alpha = 0.5, size = 2) +
  geom_point(data = subset(mario, extrem), color = orange, size = 5) +
  geom_line(data = transform(gerade, total_pr = predict(lm_alle, gerade)),
            color = blue, linewidth = 1.2) +
  geom_line(data = transform(gerade, total_pr = predict(lm_ohne, gerade)),
            color = dunkelgrau, linewidth = 1.2, linetype = "dashed") +
  annotate("text", x = 18, y = 145, hjust = 1, size = 6, fontface = "bold", color = textfarbe(blue),
           label = sprintf("alle: Steigung %.1f", coef(lm_alle)[2])) +
  annotate("text", x = 26, y = 70, hjust = 1, size = 5.6, fontface = "bold", color = dunkelgrau,
           label = sprintf("ohne die zwei: %.2f", coef(lm_ohne)[2])) +
  labs(x = "Versandkosten ship_pr (Dollar)", y = NULL, subtitle = "Gesamtpreis total_pr (Dollar)") +
  ohne_gitter() + tufte_aus()
speichern(p_einfluss, "einfluss", 6, 4.6)
