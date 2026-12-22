# Animation "Zentrieren verschiebt nur den Berg" für Abb.
# "fig-mariokart_no_extreme" in 060-modellguete.qmd (Verkaufspreise unter
# 100 Dollar, Mittelwert 47.4).
# Idee: Jeder Punkt ist ein verkauftes Spiel. Zuerst wandert ein Beispielpunkt
# um den Mittelwert nach links, dann folgen alle anderen um genau dieselbe
# Strecke. Die Form des Punktebergs bleibt gleich, nur der Mittelwert ist
# danach 0.
#
# Manuell ausführen (aus dem Projektordner, .Rprofile lädt _common.R):
#   Rscript funs/zentrieren-animation.R
#
# Ergebnis:
#   img/zentrieren-anim.gif          (HTML: Punkte wandern nach links)
#   img/zentrieren-statisch.pdf/.png (PDF: vorher und nachher in einem Bild)

library(tidyverse)
library(magick)

if (!exists("grau_dunkel")) source("_common.R")

# Kein Range-Frame/Rug: Die Höhe der Punkte ist bedeutungslos, und die
# Randstriche würden die Bewegung stören
options(tufte_streu = FALSE)


# Daten -------------------------------------------------------------------

preise <- read_csv("data/mariokart.csv", show_col_types = FALSE) |>
  filter(total_pr < 100) |>     # wie mariokart_no_extreme im Kapitel
  arrange(total_pr)

x  <- preise$total_pr
n  <- length(x)
mw <- mean(x)

# Beispielpunkt: das Spiel, dessen Preis am nächsten an 60 Dollar liegt und
# bei dem die gerundete Rechnung im Titel aufgeht
geht_auf <- abs((round(x, 1) - round(mw, 1)) - round(x - mw, 1)) < 1e-6
i_bsp    <- which.min(ifelse(geht_auf, abs(x - 60), Inf))
beispiel <- x[i_bsp]
cat("Beispielpreis:", format(beispiel, digits = 6),
    " Mittelwert:", format(mw, digits = 6), "\n")

dichte <- density(x)
kurve  <- tibble(x = dichte$x, y = dichte$y)
hoehe  <- approxfun(dichte$x, dichte$y)
gipfel <- max(kurve$y)

# Höhe: gleichmäßig unter der Dichtekurve verteilt (goldener Schnitt statt
# Zufall, damit keine Klumpen entstehen); die Höhe hat keine eigene Bedeutung
anteil <- (seq_len(n) * (sqrt(5) - 1) / 2) %% 1
punkte <- tibble(x = x,
                 y = (0.06 + 0.86 * anteil) * hoehe(x),
                 bsp = seq_len(n) == i_bsp)
punkte$y[i_bsp] <- 0.5 * hoehe(beispiel)

# Gruppenlabels außen an der Kurve, auf halber Höhe
label_y <- gipfel * 0.55
rand    <- range(kurve$x[kurve$y > label_y]) + c(-2, 2)

glatt    <- function(t) t * t * (3 - 2 * t)   # sanftes Anfahren und Bremsen
mischung <- colorRamp(okabe_linie[1:2])       # Orange -> Blau
farbe    <- function(s) rgb(mischung(s), maxColorValue = 255)


# Ein Bild ----------------------------------------------------------------
# t_bsp, t_alle: Fortschritt (0 bis 1) des Beispielpunkts bzw. aller anderen
# ende: Deckkraft von blauer Kurve und neuem Mittelwert

zentrieren_bild <- function(t_bsp, t_alle, ende = 0, titel = NULL,
                            medium = "html", groesse = 4.6, punkt = 2.4) {
  d <- punkte |>
    mutate(s = glatt(ifelse(bsp, t_bsp, t_alle)),
           x_neu = x - mw * s,
           farbe = farbe(s))
  y_bsp <- punkte$y[i_bsp]
  x_bsp <- d$x_neu[i_bsp]

  g <- ggplot() +
    annotate("segment", x = mw, xend = mw, y = 0, yend = gipfel * 1.05,
             color = grau_mittel, linetype = "dashed") +
    geom_line(data = kurve, aes(x, y), color = okabe_linie[1],
              linewidth = 1) +
    # Ausgangslage bleibt blass stehen
    geom_point(data = d, aes(x, y), color = okabe_linie[1], alpha = 0.25,
               size = punkt)

  if (ende > 0) {
    g <- g +
      annotate("segment", x = 0, xend = 0, y = 0, yend = gipfel * 1.05,
               color = grau_mittel, linetype = "dashed", alpha = ende) +
      geom_line(data = kurve, aes(x - mw, y), color = okabe_linie[2],
                linewidth = 1, alpha = ende) +
      annotate("text", x = 0, y = -gipfel * 0.07, label = "MW: 0.0",
               color = okabe_text[2], fontface = "bold", size = groesse,
               alpha = ende) +
      annotate("text", x = rand[1] - mw, y = label_y,
               label = "zentriert", hjust = 1, color = okabe_text[2],
               fontface = "bold", size = groesse, alpha = ende)
  }

  g <- g +
    geom_point(data = filter(d, !bsp), aes(x_neu, y, color = I(farbe)),
               alpha = 0.8, size = punkt)

  # Beispielpunkt mit Pfeil und Rechnung
  if (t_bsp > 0.05) {
    g <- g +
      annotate("segment", x = beispiel, xend = x_bsp + 1.4,
               y = y_bsp, yend = y_bsp, color = grau_dunkel, linewidth = 0.6,
               arrow = arrow(type = "closed", length = unit(0.018, "npc")))
  }

  g +
    geom_point(data = filter(d, bsp), aes(x_neu, y, fill = I(farbe)),
               shape = 21, color = "black", stroke = 1, size = punkt * 1.7) +
    annotate("text", x = mw, y = -gipfel * 0.07, label = sprintf("MW: %.1f", mw),
             color = okabe_text[1], fontface = "bold", size = groesse) +
    annotate("text", x = rand[2], y = label_y,
             label = "unzentriert", hjust = 0, color = okabe_text[1],
             fontface = "bold", size = groesse) +
    scale_x_continuous(breaks = seq(-40, 80, 20)) +
    scale_y_continuous(labels = NULL) +
    coord_cartesian(xlim = c(-36, 84), ylim = c(-gipfel * 0.12, gipfel * 1.08),
                    expand = FALSE) +
    labs(x = "Verkaufspreis bzw. Abweichung vom MW (Dollar)", y = NULL, title = titel) +
    theme_med(medium, grid = "none", base_size = if (medium == "html") 14 else NULL) +
    theme(plot.title = element_text(face = "bold", color = grau_dunkel,
                                    hjust = 0.5, margin = margin(b = 6)),
          plot.margin = margin(8, 10, 6, 10))
}


# GIF ---------------------------------------------------------------------
# vorher (Pause) -> ein Punkt wandert (Pause) -> alle wandern -> Kurve (Pause)

n_bsp  <- 30
n_alle <- 45
n_ende <- 8

titel_vorher <- sprintf("Jeder Punkt ist ein Spiel, der mittlere Preis ist %.1f", mw)
titel_bsp    <- sprintf("Ein Preis minus Mittelwert: %.1f \u2212 %.1f = %.1f",
                        beispiel, mw, beispiel - mw)
titel_alle   <- sprintf("Von jedem Preis wird %.1f abgezogen", mw)
titel_ende   <- "Gleiche Form, neuer Mittelwert: 0"

bilder_folge <- c(
  list(list(0, 0, 0, titel_vorher)),
  map(seq(0, 1, length.out = n_bsp),  \(t) list(t, 0, 0, titel_bsp)),
  map(seq(0, 1, length.out = n_alle), \(t) list(1, t, 0, titel_alle)),
  map(seq(0, 1, length.out = n_ende + 1)[-1], \(a) list(1, 1, a, titel_ende))
)
verzoegerung <- c(250,
                  100, rep(5, n_bsp - 2), 200,
                  100, rep(5, n_alle - 2), 40,
                  rep(6, n_ende - 1), 450)
stopifnot(length(verzoegerung) == length(bilder_folge))

tmp <- tempfile()
dir.create(tmp)
dateien <- parallel::mclapply(seq_along(bilder_folge), function(i) {
  b <- bilder_folge[[i]]
  f <- file.path(tmp, sprintf("bild_%03d.png", i))
  ggsave(f, zentrieren_bild(b[[1]], b[[2]], b[[3]], b[[4]]),
         width = 7.4, height = 4, dpi = 100, bg = "white")
  f
}, mc.cores = min(4, parallel::detectCores())) |>
  unlist()
stopifnot(all(file.exists(dateien)), length(dateien) == length(bilder_folge))
anim <- image_animate(image_read(dateien), delay = verzoegerung, optimize = TRUE)
image_write(anim, "img/zentrieren-anim.gif")
unlink(tmp, recursive = TRUE)


# Standbild für das PDF: Endzustand mit blasser Ausgangslage ---------------

statisch <- zentrieren_bild(1, 1, 1, medium = "pdf", groesse = 3.2, punkt = 1.5)

ggsave("img/zentrieren-statisch.pdf", statisch, width = 6, height = 3,
       device = cairo_pdf)
ggsave("img/zentrieren-statisch.png", statisch, width = 6, height = 3,
       dpi = 200, bg = "white")
