# Cover "Statistik1" in Druckauflösung nachbauen
#
# Baut das Cover (dunkle Variante, Dez. 2026) komplett in R:
# Hintergrund, Typografie und das Diagramm Lernzeit × Klausurerfolg
# aus den echten Daten (pradadata::stats_test, N = 1646).
#
# Ausgabe (A4, 210 × 297 mm) in img/statistik1-cover/:
#   - statistik1-cover-dunkel.pdf      Vektor, Schriften eingebettet (Druck)
#   - statistik1-cover-dunkel-600dpi.png  4961 × 7016 px (Druck/Archiv)
#   - statistik1-cover-dunkel.png      1400 × 1980 px (Website, cover-image)
#
# Voraussetzungen: Pakete pradadata (GitHub: sebastiansauer/pradadata),
# ggplot2, ragg; Schrift Lato (Google Fonts, OFL) systemweit installiert.
#
# Aufruf (ohne Projekt-.Rprofile, das _common.R lädt):
#   Rscript --no-init-file funs/cover-erstellen.R
#
# Bewusst nicht über _common.R: Das Cover hat ein eigenes, dunkles Design
# und soll nicht von den Buch-Hooks (Gitter, Rangeframe, Alpha) verändert werden.

library(ggplot2)
library(grid)

data(stats_test, package = "pradadata")

# Farben ------------------------------------------------------------------

hg_innen  <- "#1E2D45"  # Hintergrund, Mitte (etwas heller)
hg_aussen <- "#0D1524"  # Hintergrund, Rand
gitter    <- "#33435C"
achse     <- "#8A97AB"
text_hell <- "#F4F6FA"
text_grau <- "#B9C2D0"
linie     <- "#4FD3E8"  # Regressionsgerade

farben_gruppen <- c(
  "1" = "#F2C14E",
  "2" = "#F26B5B",
  "3" = "#3CC8CF",
  "4" = "#F2994A",
  "5" = "#F5C85F"
)

schrift <- "Lato"

# Lato setzt "ti" als Ligatur; ein Zero-Width-Non-Joiner verhindert das.
ohne_lig <- function(x) gsub("ti", "t\u200Ci", x, fixed = TRUE)

# Daten -------------------------------------------------------------------

d <- stats_test[!is.na(stats_test$study_time) & !is.na(stats_test$score), ]
d$gruppe <- factor(d$study_time)

# Jitter nur horizontal und minimal vertikal, aber auf [0, 1] begrenzt:
# Klausurerfolg ist ein Anteil, Punkte außerhalb wären unmöglich.
set.seed(42)
d$x_j <- d$study_time + runif(nrow(d), -0.3, 0.3)
d$y_j <- pmin(pmax(d$score + rnorm(nrow(d), 0, 0.008), 0), 1)

# Diagramm ----------------------------------------------------------------

# Glüh-Effekt: dieselben Farben, stark transparent, als eigene Skalenwerte
farben_glow <- setNames(grDevices::adjustcolor(farben_gruppen, alpha.f = 0.18),
                        paste0(names(farben_gruppen), "_glow"))
d$gruppe_glow <- paste0(d$gruppe, "_glow")

p <- ggplot(d, aes(x = study_time, y = score)) +
  # Glüh-Effekt der Violinen: breite, transparente Konturen darunter
  geom_violin(aes(group = gruppe, colour = gruppe_glow), fill = NA,
              linewidth = 3.2, trim = TRUE,
              scale = "width", width = 0.62) +
  geom_violin(aes(group = gruppe, fill = gruppe, colour = gruppe),
              alpha = 0.22, linewidth = 0.55, trim = TRUE,
              scale = "width", width = 0.62) +
  geom_point(aes(x = x_j, y = y_j, colour = gruppe),
             size = 0.65, alpha = 0.7, stroke = 0) +
  geom_boxplot(aes(group = gruppe, fill = gruppe),
               width = 0.07, outlier.shape = NA, coef = 0,
               colour = NA, alpha = 0.95) +
  # Gerade mit Unsicherheitsband und Glanz
  geom_smooth(method = "lm", formula = y ~ x, colour = NA,
              fill = linie, alpha = 0.18, fullrange = TRUE) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE,
              colour = grDevices::adjustcolor(linie, alpha.f = 0.22),
              linewidth = 2.6, fullrange = TRUE) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE,
              colour = linie, linewidth = 0.9, fullrange = TRUE) +
  scale_colour_manual(values = c(farben_gruppen, farben_glow), guide = "none") +
  scale_fill_manual(values = farben_gruppen, guide = "none") +
  scale_x_continuous(breaks = 1:5, expand = expansion(add = 0)) +
  scale_y_continuous(breaks = seq(0, 1, 0.25),
                     labels = function(x) formatC(x, format = "f", digits = 2)) +
  coord_cartesian(xlim = c(0.5, 5.5), ylim = c(-0.08, 1.08)) +
  labs(x = "Lernzeit", y = "Klausurerfolg") +
  theme_void(base_family = schrift) +
  theme(
    panel.grid.major = element_line(colour = gitter, linewidth = 0.25),
    panel.grid.minor.y = element_line(colour = gitter, linewidth = 0.15),
    axis.line.x = element_line(colour = achse, linewidth = 0.35),
    axis.line.y = element_line(colour = achse, linewidth = 0.35),
    axis.text = element_text(colour = achse, size = 7.5),
    axis.text.x = element_text(margin = margin(t = 5)),
    axis.text.y = element_text(margin = margin(r = 5), hjust = 1),
    axis.title.x = element_text(colour = text_grau, size = 9.5,
                                margin = margin(t = 6)),
    axis.title.y = element_text(colour = text_grau, size = 9.5, angle = 90,
                                margin = margin(r = 8)),
    plot.background = element_blank(),
    panel.background = element_blank()
  )

# Seite -------------------------------------------------------------------

zeichne_cover <- function() {
  grid.newpage()

  # Hintergrund: radialer Verlauf
  grid.rect(gp = gpar(col = NA, fill = radialGradient(
    colours = c(hg_innen, hg_aussen),
    cx1 = 0.5, cy1 = 0.48, r1 = 0,
    cx2 = 0.5, cy2 = 0.48, r2 = 0.75
  )))

  # Titel
  grid.text(ohne_lig("Statistik1"), x = 0.5, y = unit(1, "npc") - unit(36, "mm"),
            gp = gpar(fontfamily = schrift, fontface = "plain",
                      fontsize = 82, col = text_hell))

  # Untertitel
  grid.text(ohne_lig("Einführung in die Statistik mit einem\nSchwerpunkt auf Vorhersage-Modellierung"),
            x = 0.5, y = unit(1, "npc") - unit(80, "mm"),
            gp = gpar(fontfamily = schrift, fontsize = 27, col = text_hell,
                      lineheight = 1.05))

  # Diagramm
  pushViewport(viewport(x = unit(0.5, "npc") + unit(2, "mm"),
                        y = unit(1, "npc") - unit(167, "mm"),
                        width = unit(166, "mm"), height = unit(100, "mm")))
  print(p, newpage = FALSE)
  popViewport()

  # Autor
  grid.text(ohne_lig("Sebastian Sauer"), x = 0.5, y = unit(52, "mm"),
            gp = gpar(fontfamily = schrift, fontsize = 44, col = text_hell))

  # Trennlinie
  grid.lines(x = unit(c(0.2, 0.8), "npc"), y = unit(c(38, 38), "mm"),
             gp = gpar(col = "#4A5A72", lwd = 1))

  # Schlagwörter
  grid.text("Grundlagen  \u2022  Datenanalyse  \u2022  Regression & Prognose",
            x = 0.5, y = unit(28, "mm"),
            gp = gpar(fontfamily = schrift, fontsize = 17, col = text_grau))
}

# Ausgabe -----------------------------------------------------------------

ziel <- "img/statistik1-cover"
breite_in <- 210 / 25.4
hoehe_in  <- 297 / 25.4

cairo_pdf(file.path(ziel, "statistik1-cover-dunkel.pdf"),
          width = breite_in, height = hoehe_in)
zeichne_cover()
invisible(dev.off())

ragg::agg_png(file.path(ziel, "statistik1-cover-dunkel-600dpi.png"),
              width = breite_in, height = hoehe_in, units = "in", res = 600)
zeichne_cover()
invisible(dev.off())

ragg::agg_png(file.path(ziel, "statistik1-cover-dunkel.png"),
              width = 1400, height = 1980, units = "px", res = 1400 / breite_in)
zeichne_cover()
invisible(dev.off())

message("Cover geschrieben nach ", ziel)
