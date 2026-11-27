# Animation "Achsenabschnitt und Steigung" für Abb. "fig-regr-anim" in
# 080-regression1.qmd, angelehnt an die Skizze fig-regrtex (Menk, 2014).
# Idee: Eine Gerade y-Dach = beta0 + beta1 * x. Zuerst wird beta0 verändert:
# die Gerade wandert parallel nach oben/unten. Dann wird beta1 verändert:
# die Gerade dreht sich um den Achsenabschnitt, das Steigungsdreieck
# (1 nach rechts, beta1 nach oben) wächst und schrumpft mit.
#
# Manuell ausführen (aus dem Projektordner, .Rprofile lädt _common.R):
#   Rscript funs/regr-gerade-animation.R
#
# Ergebnis:
#   img/regr-gerade-anim.gif              (HTML)
#   img/regr-gerade-statisch.pdf/.png     (PDF: beta0 variiert | beta1 variiert)

library(tidyverse)
library(magick)

if (!exists("grau_dunkel")) source("_common.R")


# Grundeinstellungen --------------------------------------------------------

b0_start <- 1
b1_start <- 0.5
x0 <- 1.5                         # Fußpunkt des Steigungsdreiecks

x_lim <- c(-1.1, 4.6)
y_lim <- c(-0.9, 5.4)
x_linie <- c(-0.8, 4.1)           # sichtbarer Abschnitt der Geraden

zahl <- function(z) sprintf("%.1f", z)   # Dezimalpunkt, eine Nachkommastelle

glatt <- function(t) t * t * (3 - 2 * t)  # sanftes Anfahren und Bremsen

# Weg hin und zurück: start -> a -> b -> start (glatt in jedem Abschnitt)
pendel <- function(start, a, b, n) {
  stufe <- function(von, nach, n) von + (nach - von) * glatt(seq(0, 1, length.out = n))
  c(stufe(start, a, n), stufe(a, b, 2 * n)[-1], stufe(b, start, n)[-1])
}


# Ein Bild -----------------------------------------------------------------

gerade_bild <- function(b0, b1, titel, geist = TRUE, medium = "html",
                        groesse = 5, betont = c("keins", "b0", "b1")) {
  betont <- match.arg(betont)
  f <- function(x) b0 + b1 * x
  P <- c(x0, f(x0)); Q <- c(x0 + 1, f(x0 + 1)); R <- c(x0 + 1, f(x0))
  lw_b0 <- if (betont == "b0") 1.6 else 1
  lw_b1 <- if (betont == "b1") 1.6 else 1

  pfeil  <- arrow(length = unit(0.12, "inches"), type = "closed")
  pfeil2 <- arrow(length = unit(0.09, "inches"), type = "closed", ends = "both")

  p <- ggplot() +
    # Achsen
    annotate("segment", x = x_lim[1] + 0.1, xend = x_lim[2] - 0.05, y = 0, yend = 0,
             arrow = pfeil, color = grau_dunkel, linewidth = 0.6) +
    annotate("segment", x = 0, xend = 0, y = y_lim[1] + 0.1, yend = y_lim[2] - 0.05,
             arrow = pfeil, color = grau_dunkel, linewidth = 0.6) +
    annotate("text", x = x_lim[2] - 0.05, y = -0.35, label = "x", parse = TRUE,
             color = xcol, size = groesse * 1.15, fontface = "italic") +
    annotate("text", x = 0.25, y = y_lim[2] - 0.15, label = "y", parse = TRUE,
             color = ycol, size = groesse * 1.15, fontface = "italic")

  # Ausgangsgerade als blasser Geist
  if (geist) {
    p <- p + annotate("segment", x = x_linie[1], xend = x_linie[2],
                      y = b0_start + b1_start * x_linie[1],
                      yend = b0_start + b1_start * x_linie[2],
                      color = grau_mittel, linewidth = 0.7, alpha = 0.45)
  }

  p <- p +
    # Steigungsdreieck
    annotate("polygon", x = c(P[1], R[1], Q[1]), y = c(P[2], R[2], Q[2]),
             fill = "grey88", color = NA) +
    # Lote auf die x-Achse
    annotate("segment", x = c(x0, x0 + 1), xend = c(x0, x0 + 1),
             y = 0, yend = c(P[2], Q[2]),
             color = grau_dunkel, linewidth = 0.4, linetype = "dotted") +
    annotate("text", x = c(x0, x0 + 1), y = -0.4,
             label = c("x[0]", "x[0] + 1"), parse = TRUE,
             color = grau_dunkel, size = groesse * 0.85) +
    # Regressionsgerade
    annotate("segment", x = x_linie[1], xend = x_linie[2],
             y = f(x_linie[1]), yend = f(x_linie[2]),
             color = grau_dunkel, linewidth = 1.1) +
    annotate("text", x = x_linie[2] + 0.05, y = f(x_linie[2]), hjust = 0,
             label = "hat(y)", parse = TRUE, color = grau_dunkel,
             size = groesse * 1.05) +
    # Steigung: 1 nach rechts, beta1 nach oben
    annotate("segment", x = P[1], xend = R[1], y = P[2], yend = R[2],
             arrow = pfeil2, color = beta1col, linewidth = 0.7) +
    # "1" auf der Seite des Pfeils, auf der die Gerade nicht liegt
    annotate("text", x = x0 + 0.5, y = P[2] + if (b1 < 0) 0.3 else -0.3, label = "1",
             color = beta1col, size = groesse * 0.95)

  if (abs(b1) > 0.2) {
    p <- p + annotate("segment", x = R[1], xend = Q[1], y = R[2], yend = Q[2],
                      arrow = pfeil2, color = beta1col, linewidth = 0.7 * lw_b1)
  }
  p <- p +
    # beta1 rechts vom Pfeil, aber nicht auf der Geraden hinter Q
    annotate("text", x = R[1] + 0.12, hjust = 0,
             y = if (b1 >= 0) min((R[2] + Q[2]) / 2, Q[2] - 0.3)
                 else max((R[2] + Q[2]) / 2, Q[2] + 0.3),
             label = sprintf('beta[1] == "%s"', zahl(b1)), parse = TRUE,
             color = beta1col, size = groesse * 0.95 * (if (betont == "b1") 1.12 else 1)) +
    annotate("point", x = c(P[1], Q[1], R[1]), y = c(P[2], Q[2], R[2]),
             shape = 21, fill = "white", color = grau_dunkel, size = 2.2) +
    # Achsenabschnitt: Strecke von 0 bis beta0 auf der y-Achse
    annotate("segment", x = 0, xend = 0, y = 0, yend = b0,
             color = beta0col, linewidth = 1.3 * lw_b0) +
    annotate("point", x = 0, y = b0, color = beta0col, size = 3.6 * sqrt(lw_b0)) +
    # beta0 links der y-Achse, auf der Seite ohne Gerade
    annotate("text", x = -0.15, y = b0 + if (b1 >= 0) 0.3 else -0.3, hjust = 1,
             label = sprintf('beta[0] == "%s"', zahl(b0)), parse = TRUE,
             color = beta0col, size = groesse * 0.95 * (if (betont == "b0") 1.12 else 1))

  # Gleichung als Untertitel, Koeffizienten in ihren Farben
  gleichung <- sprintf(
    "*ŷ* = <span style='color:%s'>**%s**</span> %s <span style='color:%s'>**%s**</span> · *x*",
    beta0col, zahl(b0), if (b1 < 0) "−" else "+", beta1col, zahl(abs(b1)))

  p +
    coord_fixed(xlim = x_lim, ylim = y_lim, expand = FALSE) +
    labs(title = titel, subtitle = gleichung) +
    theme_leer(medium) +
    theme(plot.title = element_text(face = "bold", size = groesse * 3, color = grau_dunkel,
                                    hjust = 0.5, margin = margin(b = 4)),
          plot.subtitle = ggtext::element_markdown(size = groesse * 2.9, hjust = 0.5,
                                                   color = grau_dunkel,
                                                   margin = margin(b = 4)),
          plot.margin = margin(8, 10, 6, 10))
}


# GIF ---------------------------------------------------------------------
# Ausgangslage (Pause) -> beta0 pendelt -> Pause -> beta1 pendelt -> Pause

n <- 16
b0_weg <- pendel(b0_start, 2.6, -0.2, n)
b1_weg <- pendel(b1_start, 1.0, -0.4, n)

titel_start <- "Eine Gerade: Achsenabschnitt und Steigung"
titel_b0    <- "β₀ verschiebt die Gerade nach oben oder unten"
titel_b1    <- "β₁ dreht die Gerade um den Achsenabschnitt"

bilder_folge <- c(
  list(list(b0 = b0_start, b1 = b1_start, titel = titel_start, betont = "keins")),
  map(b0_weg, \(b) list(b0 = b, b1 = b1_start, titel = titel_b0, betont = "b0")),
  list(list(b0 = b0_start, b1 = b1_start, titel = titel_start, betont = "keins")),
  map(b1_weg, \(b) list(b0 = b0_start, b1 = b, titel = titel_b1, betont = "b1"))
)
verzoegerung <- c(300,
                  60, rep(7, length(b0_weg) - 2), 60,
                  200,
                  60, rep(7, length(b1_weg) - 2), 60)

tmp <- tempfile()
dir.create(tmp)
dateien <- imap_chr(bilder_folge, function(b, i) {
  datei <- file.path(tmp, sprintf("bild_%03d.png", i))
  ggsave(datei, gerade_bild(b$b0, b$b1, b$titel, betont = b$betont),
         width = 6, height = 5.6, dpi = 100, bg = "white")
  datei
})
anim <- image_animate(image_read(dateien), delay = verzoegerung, optimize = TRUE)
image_write(anim, "img/regr-gerade-anim.gif")
unlink(tmp, recursive = TRUE)


# Standbild für das PDF ----------------------------------------------------
# links: verschiedene beta0 (parallele Geraden), rechts: verschiedene beta1
# (Geraden drehen sich um den Achsenabschnitt)

schar_bild <- function(werte, variiert = c("b0", "b1"), titel, groesse = 3.2) {
  variiert <- match.arg(variiert)
  farbe <- if (variiert == "b0") beta0col else beta1col
  d <- tibble(wert = werte,
              b0 = if (variiert == "b0") werte else b0_start,
              b1 = if (variiert == "b1") werte else b1_start) |>
    mutate(x = x_linie[1], xend = x_linie[2],
           y = b0 + b1 * x, yend = b0 + b1 * xend,
           lab = sprintf('beta[%s] == "%s"', if (variiert == "b0") 0 else 1, zahl(wert)))
  pfeil <- arrow(length = unit(0.08, "inches"), type = "closed")

  ggplot(d) +
    annotate("segment", x = x_lim[1] + 0.1, xend = x_lim[2] - 0.05, y = 0, yend = 0,
             arrow = pfeil, color = grau_dunkel, linewidth = 0.4) +
    annotate("segment", x = 0, xend = 0, y = y_lim[1] + 0.1, yend = y_lim[2] - 0.05,
             arrow = pfeil, color = grau_dunkel, linewidth = 0.4) +
    annotate("text", x = x_lim[2] - 0.1, y = -0.4, label = "x", color = xcol,
             size = groesse * 1.1, fontface = "italic") +
    annotate("text", x = 0.25, y = y_lim[2] - 0.2, label = "y", color = ycol,
             size = groesse * 1.1, fontface = "italic") +
    geom_segment(aes(x = x, xend = xend, y = y, yend = yend),
                 color = grau_dunkel, linewidth = 0.7) +
    geom_point(aes(x = 0, y = b0), color = beta0col, size = 2) +
    geom_text(aes(x = xend + 0.08, y = yend, label = lab), parse = TRUE,
              hjust = 0, color = farbe, size = groesse) +
    coord_fixed(xlim = c(x_lim[1], x_lim[2] + 1.3), ylim = y_lim, expand = FALSE,
                clip = "off") +
    labs(title = titel) +
    theme_leer("pdf") +
    theme(plot.title = element_text(face = "bold", size = 10, color = grau_dunkel,
                                    hjust = 0.5))
}

statisch <- function() {
  links  <- schar_bild(c(-0.2, 1, 2.2), "b0",
                       "β₁ = 0.5 fest, β₀ variiert: Verschieben")
  rechts <- schar_bild(c(0, 0.5, 1), "b1",
                       "β₀ = 1.0 fest, β₁ variiert: Drehen")
  patchwork::wrap_plots(links, rechts, nrow = 1)
}

ggsave("img/regr-gerade-statisch.pdf", statisch(),
       width = 6.5, height = 3.2, device = cairo_pdf)
ggsave("img/regr-gerade-statisch.png", statisch(),
       width = 6.5, height = 3.2, dpi = 200, bg = "white")
