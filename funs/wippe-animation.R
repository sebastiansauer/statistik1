# Animation "Mittelwert als ausbalancierte Wippe" für Abb. "fig-wippe" in
# 050-zusammenfassen.qmd (Zahlenreihe 1, 2, 6; Mittelwert 3).
# Idee: Der Drehpunkt startet an der "falschen" Stelle (5.5). Die Wippe kippt
# zur Seite mit den weiter entfernten Kugeln, der Drehpunkt pendelt hin und her
# und kommt allmählich im Schwerpunkt an, dem Mittelwert (3). Dort ist die
# Wippe im Gleichgewicht.
#
# Manuell ausführen (aus dem Projektordner, .Rprofile lädt _common.R):
#   Rscript funs/wippe-animation.R
#
# Ergebnis:
#   img/wippe-anim.gif          (HTML: Drehpunkt pendelt sich auf 3 ein)
#   img/wippe-statisch.pdf/.png (PDF: vorher (schief) und nachher (Gleichgewicht))

library(tidyverse)
library(magick)

if (!exists("grau_dunkel")) source("_common.R")


# Daten -------------------------------------------------------------------

werte <- c(1, 2, 6)
mw    <- mean(werte)            # 3
start <- 5.5                    # Startposition des Drehpunkts

balken_l <- c(0, 7)             # Wippe reicht von 0 bis 7 (wie die Zahlenachse)
balken_d <- 0.16                # Balkendicke
radius   <- 0.27                # Kugelradius
neigung  <- 12 / (start - mw)   # Grad Neigung je Einheit Abstand zum Mittelwert

# Drehpunkt über die Zeit t in [0, 1]: gedämpftes Pendeln um den Mittelwert
drehpunkt <- function(t) mw + (start - mw) * exp(-3.4 * t) * cos(2 * pi * 1.5 * t)

drehe <- function(x, y, winkel, px) {
  a <- winkel * pi / 180
  tibble(x = px + (x - px) * cos(a) - y * sin(a),
         y = (x - px) * sin(a) + y * cos(a))
}


# Ein Bild für Drehpunkt p -------------------------------------------------

wippe_bild <- function(p, titel, linie = 0, medium = "html", groesse = 5) {
  w <- neigung * (p - mw)       # Winkel; positiv = linke Seite sinkt

  balken <- tibble(x = c(balken_l, rev(balken_l)),
                   y = c(-1, -1, 1, 1) * balken_d / 2) |>
    (\(d) drehe(d$x, d$y, w, p))()

  kugeln <- map_dfr(seq_along(werte), \(i) {
    a <- seq(0, 2 * pi, length.out = 50)
    drehe(werte[i] + radius * cos(a), balken_d / 2 + radius + radius * sin(a),
          w, p) |> mutate(kugel = i)
  })

  dreieck <- tibble(x = c(p, p - 0.45, p + 0.45), y = c(-balken_d / 2, -1.5, -1.5))

  achse_y <- -1.95
  achse <- tibble(x = 0:7)

  g <- ggplot() +
    geom_polygon(data = dreieck, aes(x, y), fill = grau_mittel) +
    geom_polygon(data = balken, aes(x, y), fill = grau_dunkel) +
    geom_polygon(data = kugeln, aes(x, y, group = kugel), fill = okabe_linie[2]) +
    annotate("segment", x = 0, xend = 7, y = achse_y, yend = achse_y,
             color = grau_dunkel, linewidth = 0.5) +
    geom_segment(data = achse, aes(x = x, xend = x, y = achse_y, yend = achse_y - 0.12),
                 color = grau_dunkel, linewidth = 0.5) +
    geom_text(data = achse, aes(x, achse_y - 0.4, label = x),
              size = groesse, color = grau_dunkel)

  if (linie > 0) {
    g <- g +
      annotate("segment", x = mw, xend = mw, y = -1.5, yend = 1.9,
               linetype = "dashed", color = grau_dunkel, linewidth = 0.6,
               alpha = linie) +
      annotate("text", x = mw + 0.15, y = 1.9, hjust = 0, vjust = 1,
               label = "Mittelwert = 3", size = groesse, color = grau_dunkel,
               alpha = linie)
  }

  g +
    coord_fixed(xlim = c(-0.3, 7.3), ylim = c(-2.75, 2.05), expand = FALSE) +
    labs(title = titel) +
    theme_leer(medium) +
    theme(plot.title = element_text(face = "bold", size = 14, color = grau_dunkel,
                                    hjust = 0.5, margin = margin(b = 4)),
          plot.margin = margin(6, 6, 6, 6))
}


# GIF ---------------------------------------------------------------------

n_pendel <- 70
n_linie  <- 8
ts <- seq(0, 1, length.out = n_pendel)
ps <- drehpunkt(ts)
ps[n_pendel] <- mw              # exakt im Gleichgewicht enden

titel_pendel <- "Wo ist die Wippe im Gleichgewicht?"
titel_ende   <- "Im Mittelwert (3) ist die Wippe im Gleichgewicht"

bilder_folge <- c(
  map(ps, \(p) list(p = p, titel = titel_pendel, linie = 0)),
  map(seq(0, 1, length.out = n_linie)[-1],
      \(a) list(p = mw, titel = titel_ende, linie = a))
)
verzoegerung <- c(150, rep(5, n_pendel - 1), rep(5, n_linie - 2), 400)

tmp <- tempfile()
dir.create(tmp)
dateien <- imap_chr(bilder_folge, function(b, i) {
  f <- file.path(tmp, sprintf("bild_%03d.png", i))
  ggsave(f, wippe_bild(b$p, b$titel, b$linie),
         width = 6.4, height = 3.4, dpi = 100, bg = "white")
  f
})
anim <- image_animate(image_read(dateien), delay = verzoegerung, optimize = TRUE)
image_write(anim, "img/wippe-anim.gif")
unlink(tmp, recursive = TRUE)


# Standbild für das PDF: Drehpunkt falsch (links), im Mittelwert (rechts) --

statisch <- function() {
  vorher <- wippe_bild(start, "Drehpunkt bei 5.5: Wippe kippt", medium = "pdf",
                       groesse = 2.8) +
    theme(plot.title = element_text(size = 10))
  nachher <- wippe_bild(mw, "Drehpunkt im Mittelwert: Gleichgewicht", linie = 1,
                        medium = "pdf", groesse = 2.8) +
    theme(plot.title = element_text(size = 10))
  patchwork::wrap_plots(vorher, nachher, nrow = 1)
}

ggsave("img/wippe-statisch.pdf", statisch(), width = 6.5, height = 2.2,
       device = cairo_pdf)
ggsave("img/wippe-statisch.png", statisch(), width = 6.5, height = 2.2,
       dpi = 200, bg = "white")
