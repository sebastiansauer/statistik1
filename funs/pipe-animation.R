# Animation "Pipe als Fließband" für Abb. "fig-pipe-fliessband" in
# 030-aufbereiten.qmd (Abschnitt "Mach's einfach", Lego-Prinzip).
# Eine kleine Tabelle (mariokart) läuft durch drei Stationen; jede Station
# erledigt genau einen einfachen Schritt:
#   filter(cond == "new")  ->  select(total_pr)  ->  summarise(...)
# Idee nach tidyexplain (Garrick Aden-Buie) und nach dem Unix-Prinzip
# "Do one thing well" (Doug McIlroy).
#
# Manuell ausführen (aus dem Projektordner, .Rprofile lädt _common.R):
#   Rscript funs/pipe-animation.R
#
# Ergebnis:
#   img/pipe-fliessband.gif          (HTML: Animation als Schleife)
#   img/pipe-fliessband-statisch.pdf/.png (PDF: alle Stufen nebeneinander)
#
# Farbe = Zustand: blau = "new", orange = "used".

library(tidyverse)
library(magick)

if (!exists("grau_dunkel")) source("_common.R")


# Daten -------------------------------------------------------------------

d <- read_csv("data/mariokart.csv", show_col_types = FALSE) |>
  slice(1:6) |>
  transmute(cond, wheels, total_pr)
stopifnot(all(c("new", "used") %in% d$cond))
mittel <- mean(d$total_pr[d$cond == "new"])

mische_weiss <- function(farbe, anteil = 0.55) {
  m <- grDevices::col2rgb(farbe) / 255
  m <- m + (1 - m) * anteil
  grDevices::rgb(m[1, ], m[2, ], m[3, ])
}
fuell_zeile <- c(new = mische_weiss(okabe_linie[2]), used = mische_weiss(okabe_linie[1]))
kopf_grau   <- grau_mittel

spalten   <- c("cond", "wheels", "total_pr")
breite    <- 1.25            # Kachelbreite
hoehe     <- 0.8
x_tisch   <- c(start = 2.2, filter = 7.4, select = 12.6, summ = 17.8)
n_zeilen  <- nrow(d)
behalten  <- d$cond == "new"
rang_neu  <- cumsum(behalten)          # neue Zeilennummer nach filter()


# Kacheln eines Zustands ---------------------------------------------------
# zustand: "start", "gefiltert", "gewaehlt", "zusammengefasst"
# Jede Kachel hat feste id; Position und Deckkraft hängen vom Zustand ab.

kacheln <- function(zustand) {
  kopf <- tibble(id = paste0("kopf_", spalten), j = 0:2, i = 0,
                 text = spalten, fuellung = kopf_grau, kopf = TRUE, a = 1)
  zellen <- expand_grid(z = seq_len(n_zeilen), j = 0:2) |>
    mutate(id = paste0("zelle_", z, "_", j),
           text = map2_chr(z, j, \(z, j) as.character(d[[spalten[j + 1]]][z])),
           fuellung = unname(fuell_zeile[d$cond[z]]),
           kopf = FALSE, i = z, a = 1) |>
    select(id, j, i, text, fuellung, kopf, a)

  if (zustand %in% c("gefiltert", "gewaehlt", "zusammengefasst")) {
    zellen <- zellen |>
      mutate(z = as.integer(str_match(id, "zelle_(\\d+)_")[, 2]),
             a = ifelse(behalten[z], 1, 0),
             i = ifelse(behalten[z], rang_neu[z], z)) |>
      select(-z)
  }
  alle <- bind_rows(kopf, zellen)
  if (zustand %in% c("gewaehlt", "zusammengefasst")) {
    alle <- alle |>
      mutate(a = ifelse(j < 2, 0, a),
             j = ifelse(j == 2, 1, j))
  }
  if (zustand == "zusammengefasst") {
    alle <- alle |>
      mutate(a = ifelse(kopf, a, 0),
             i = ifelse(kopf, i, 1),
             text = ifelse(kopf, "preis", text))
  }
  ergebnis <- tibble(id = "ergebnis", j = 1, i = 1,
                     text = formatC(mittel, format = "f", digits = 2),
                     fuellung = mische_weiss(okabe_linie[3]), kopf = FALSE,
                     a = ifelse(zustand == "zusammengefasst", 1, 0))
  bind_rows(alle, ergebnis)
}

schluessel <- c("start", "gefiltert", "gewaehlt", "zusammengefasst")
zustaende  <- map(set_names(schluessel), kacheln)


# Ein Zwischenbild ---------------------------------------------------------
# Haltepunkte: Ruhe am Start, Fahrt zu Station k, Verwandlung an Station k.
# Ein Zwischenzustand = (Zustand A, Zustand B, Anteil s, x von A, x von B).

glatt <- function(t) t * t * (3 - 2 * t)

belt_y <- -(n_zeilen + 1.1) * hoehe
stationen <- tibble(
  x = x_tisch[-1],
  label = c('filter(cond == "new")', "select(total_pr)",
            "summarise(preis = mean(total_pr))")
)

grundbild <- function() {
  list(
    # Fließband
    annotate("segment", x = 0.2, xend = 20.8, y = belt_y, yend = belt_y,
             color = grau_hell, linewidth = 3, lineend = "round"),
    # Stationen: Tor mit Code
    geom_segment(data = stationen, aes(x = x - 2.5, xend = x - 2.5),
                 y = belt_y, yend = hoehe * 0.9, color = grau_hell,
                 linewidth = 0.8, inherit.aes = FALSE),
    geom_segment(data = stationen, aes(x = x + 2.5, xend = x + 2.5),
                 y = belt_y, yend = hoehe * 0.9, color = grau_hell,
                 linewidth = 0.8, inherit.aes = FALSE),
    geom_text(data = stationen, aes(x = x, label = label),
              y = hoehe * 1.55, family = "mono", size = 3,
              color = grau_dunkel, inherit.aes = FALSE),
    annotate("text", x = x_tisch["start"], y = hoehe * 1.55, label = "mariokart",
             family = "mono", size = 3.3, color = grau_dunkel),
    # Pipe-Symbole zwischen den Stationen
    annotate("text", x = c(4.8, 10, 15.2), y = belt_y, label = "|>",
             family = "mono", fontface = "bold", size = 4.5,
             color = okabe_linie[5])
  )
}

tabellen_bild <- function(tabellen, titel = NULL) {
  # tabellen: Liste aus (daten = Kachelzeilen mit x, y, a)
  d_alle <- bind_rows(tabellen) |>
    arrange(kopf) |>
    mutate(textfarbe = fast_schwarz)
  ggplot(d_alle, aes(x, y)) +
    grundbild() +
    geom_tile(aes(fill = I(fuellung), alpha = I(a)),
              width = breite - 0.08, height = hoehe - 0.08,
              color = "white", linewidth = 0.6) +
    geom_text(aes(label = text, alpha = I(a),
                  fontface = ifelse(kopf, "bold", "plain")),
              color = fast_schwarz, size = 3.5) +
    coord_fixed(xlim = c(-0.3, 21.0), ylim = c(belt_y - 0.5, hoehe * 2.2),
                expand = FALSE) +
    theme_leer("html") +
    theme(plot.margin = margin(6, 6, 6, 6))
}

setze_pos <- function(k, x) {
  k |> mutate(x = x + (j - 1) * breite, y = -i * hoehe)
}

zwischen <- function(a, b, s, xa, xb) {
  ka <- setze_pos(zustaende[[a]], xa)
  kb <- setze_pos(zustaende[[b]], xb)
  ka |>
    mutate(x = x + (kb$x - x) * s, y = y + (kb$y - y) * s,
           a = a + (kb$a - a) * s,
           text = if (s < 0.5) text else kb$text)
}


# GIF ----------------------------------------------------------------------

n_fahrt <- 14
n_wandel <- 10
folge <- list()
schritt <- function(a, b, s, xa, xb, v) {
  folge[[length(folge) + 1]] <<- list(a = a, b = b, s = s, xa = xa, xb = xb, v = v)
}
schritt("start", "start", 0, x_tisch[1], x_tisch[1], 150)
for (k in 1:3) {
  vor <- schluessel[k]; nach <- schluessel[k + 1]
  x_von <- x_tisch[k]; x_zu <- x_tisch[k + 1]
  for (s in seq(0, 1, length.out = n_fahrt)[-1]) {
    schritt(vor, vor, 0, x_von + (x_zu - x_von) * glatt(s), x_von + (x_zu - x_von) * glatt(s), 6)
  }
  schritt(vor, vor, 0, x_zu, x_zu, 60)
  for (s in seq(0, 1, length.out = n_wandel)[-1]) {
    schritt(vor, nach, glatt(s), x_zu, x_zu, 7)
  }
  schritt(nach, nach, 0, x_zu, x_zu, ifelse(k == 3, 300, 90))
}

tmp <- tempfile()
dir.create(tmp)
dateien <- imap_chr(folge, function(f, i) {
  datei <- file.path(tmp, sprintf("bild_%03d.png", i))
  ggsave(datei, tabellen_bild(list(zwischen(f$a, f$b, f$s, f$xa, f$xb))),
         width = 10, height = 3.6, dpi = 100, bg = "white")
  datei
})
anim <- image_animate(image_read(dateien),
                      delay = map_dbl(folge, "v"), optimize = TRUE)
image_write(anim, "img/pipe-fliessband.gif")
unlink(tmp, recursive = TRUE)


# Standbild für das PDF: alle vier Zustände nebeneinander -------------------

statisch <- tabellen_bild(
  map2(schluessel, x_tisch, \(z, x) zwischen(z, z, 0, x, x))
)
ggsave("img/pipe-fliessband-statisch.pdf", statisch,
       width = 10, height = 3.6, device = cairo_pdf)
ggsave("img/pipe-fliessband-statisch.png", statisch,
       width = 10, height = 3.6, dpi = 200, bg = "white")
