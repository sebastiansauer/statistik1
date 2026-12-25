# Schemata für das Foliendeck 030-aufbereiten (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/030-aufbereiten.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(dplyr)
library(ggplot2)
options(plot_medium = "folien")
theme_set(theme_med("folien"))
options(tufte_streu = FALSE)  # Schemata ohne Rug und Range-Frame

speichern <- function(plot, name, hoehe, breite = 7.5) {
  ggsave(file.path("slides/abbildungen", paste0("030-aufbereiten-", name, ".png")),
         plot, width = breite, height = hoehe, dpi = 200, bg = "white")
}

# --- Sinnbilder der Verben: Tabelle -> Verb -> Tabelle ----------------------
# Gleiche Beispieldaten und Hervorhebungen wie die Abbildungen im Kapitel,
# aber ohne Leerraum und mit größerer Schrift. Einheit der Koordinaten: Zoll.
d <- data.frame(id = 1:3, name = c("Anni", "Berti", "Charli"),
                gruppe = c("A", "A", "B"), note = c("2.7", "2.7", "1.7"))
breiten <- c(id = 0.45, name = 0.95, gruppe = 1, note = 0.75, punkte = 1.05, note_mw = 1.25)
zh <- 0.4  # Zeilenhöhe

# Zellen einer Tabelle ab Position (x0, oben); farbe(zeile, spalte) gibt die Füllung
zellen <- function(d, x0, oben, farbe = \(z, s) NA) {
  rownames(d) <- NULL
  b <- breiten[names(d)]
  links <- x0 + c(0, cumsum(b)[-length(b)])
  do.call(rbind, lapply(seq_along(d), function(s) {
    fuell <- vapply(seq_len(nrow(d)), \(z) as.character(farbe(z, names(d)[s])), "")
    data.frame(x = links[s] + b[s] / 2, b = b[s],
               y = oben - zh * (seq_len(nrow(d) + 1) - 0.5),
               text = c(names(d)[s], as.character(d[[s]])),
               fuellung = c(mittelgrau, ifelse(is.na(fuell), "#F0F0F0", fuell)),
               kopf = c(TRUE, rep(FALSE, nrow(d))), row.names = NULL)
  }))
}
sinnbild <- function(teile, verb, name, hoehe, luecke = 1.5) {
  z <- do.call(rbind, teile)
  z$schrift <- ifelse(z$fuellung == okabe_linie[2], "white", fast_schwarz)
  xa <- sum(breiten[names(d)])
  p <- ggplot(z) +
    geom_tile(aes(x, y, width = b, height = zh, fill = I(fuellung)),
              color = "white", linewidth = 1) +
    geom_text(aes(x, y, label = text, color = I(schrift),
                  fontface = ifelse(kopf, "bold", "plain")), size = 5.8) +
    annotate("segment", x = xa + 0.2, xend = xa + luecke - 0.2, y = -hoehe / 2,
             linewidth = 1.6, color = dunkelgrau,
             arrow = arrow(length = unit(0.14, "inches"), type = "closed")) +
    annotate("text", x = xa + luecke / 2, y = -hoehe / 2 + 0.28, label = verb,
             size = 6, fontface = "bold", color = textfarbe(okabe_linie[2])) +
    coord_cartesian(xlim = c(0, 8.9), ylim = c(-hoehe, 0), expand = FALSE) +
    theme_leer() + tufte_aus() + theme(plot.margin = margin(0, 0, 0, 0))
  speichern(p, name, hoehe, 8.9)
}
or <- okabe_linie[1]
h <- 4 * zh
x2 <- sum(breiten[names(d)]) + 1.5
sinnbild(list(zellen(d, 0, 0), zellen(d[1:2, ], x2, -zh / 2, \(z, s) or)),
         "filter", "filter", h)
sinnbild(list(zellen(d, 0, 0, \(z, s) if (s == "name") or else NA),
              zellen(d[c("id", "note")], x2, 0)), "select", "select", h)
sinnbild(list(zellen(d, 0, 0), zellen(d[c(3, 1, 2), ], x2, 0, \(z, s) if (s == "note") or else NA)),
         "arrange", "arrange", h)
sinnbild(list(zellen(d, 0, 0), zellen(cbind(d, punkte = c(73, 72, 89)), x2, 0,
                                      \(z, s) if (s == "punkte") or else NA)),
         "mutate", "mutate", h)
sinnbild(list(zellen(d, 0, 0), zellen(data.frame(note_mw = "2.4"), x2, -zh)),
         "summarise", "summarise", h)
h2 <- 5.6 * zh
sinnbild(list(zellen(d, 0, -0.8 * zh),
              zellen(d[1:2, ], x2 + 0.8, 0, \(z, s) if (s == "gruppe") okabe_linie[2] else NA),
              zellen(d[3, ], x2 + 0.8, -3.6 * zh, \(z, s) if (s == "gruppe") or else NA)),
         "group_by(gruppe)", "group-by", h2, luecke = 2.3)

# --- Rohdaten ---------------------------------------------------------------
roh <- read.csv("data/mariokart_roh.csv", colClasses = c(id = "character"),
                na.strings = c("", "NA"))

# drop_na(): 9 Zeilen mit NA, aber nur bei 2 fehlt der Preis
stufe <- ifelse(is.na(roh$total_pr), 3, ifelse(!complete.cases(roh), 2, 1))
print(table(stufe))
stopifnot(sum(stufe == 3) == 2, sum(stufe == 2) == 7, length(stufe) == 146)
w <- data.frame(i = seq_along(stufe) - 1, s = sort(stufe, decreasing = TRUE))
w$x <- w$i %/% 6
w$y <- -(w$i %% 6)
farben <- c(hellgrau, okabe_linie[2], okabe_linie[1])
p_w <- ggplot(w, aes(x, y, fill = I(farben[s]))) +
  geom_tile(color = "white", linewidth = 1.2) +
  annotate("text", x = -0.5, y = c(3.1, 2.1, 1.1), hjust = 0, size = 6, fontface = "bold",
           color = c(textfarbe(okabe_linie[1]), textfarbe(okabe_linie[2]), dunkelgrau),
           label = c("2 Zeilen: Preis fehlt",
                     "7 Zeilen: Preis vorhanden, anderer Wert fehlt",
                     "137 Zeilen: vollständig")) +
  coord_equal(ylim = c(-5.5, 3.6), expand = FALSE) +
  theme_leer() + tufte_aus()
speichern(p_w, "drop-na", 2.8)

# Fehler 3: Faustregel (1.5 IQR) liefert drei Kandidaten
vorb <- roh |> distinct() |> filter(!is.na(total_pr))
grenze <- quantile(vorb$total_pr, .75) + 1.5 * IQR(vorb$total_pr)
kand <- vorb |> filter(total_pr > grenze) |> arrange(total_pr)
print(grenze); print(kand[c("total_pr", "cond", "wheels")])
stopifnot(nrow(kand) == 3)
set.seed(1)
vorb$y <- runif(nrow(vorb), -0.35, 0.35)
kand$y <- 0
p_iqr <- ggplot(filter(vorb, total_pr <= grenze), aes(total_pr, y)) +
  geom_point(color = mittelgrau, alpha = 0.6, size = 2) +
  referenzlinie(xintercept = grenze) +
  geom_point(data = kand, color = c(okabe_linie[2], okabe_linie[1], okabe_linie[1]), size = 5) +
  annotate("text", x = grenze + 3, y = 1.55, hjust = 0, size = 5.8, color = dunkelgrau,
           label = "ab hier „Ausreißer“ laut Faustregel") +
  annotate("text", x = kand$total_pr + c(2, 0, 0), y = c(-0.95, 0.65, 0.65),
           hjust = c(0, 0.2, 0.8), size = 5.8, fontface = "bold",
           color = c(textfarbe(okabe_linie[2]), rep(textfarbe(okabe_linie[1]), 2)),
           label = c("75 Dollar: neues Spiel, drei Lenkräder", "118: Bundle", "327: Bundle")) +
  coord_cartesian(ylim = c(-1.2, 1.8), xlim = c(25, 340)) +
  labs(x = "Verkaufspreis (Dollar)", y = NULL) +
  ohne_y_achse() + ohne_gitter() + tufte_aus()
speichern(p_iqr, "faustregel", 3)

# Ungewichteter Mittelwert: jede Gruppe zählt gleich viel
mk <- read.csv("data/mariokart.csv")
g <- mk |> group_by(wheels) |> summarise(m = mean(total_pr), n = n())
print(g); print(c(gewichtet = mean(mk$total_pr), ungewichtet = mean(g$m)))
print(count(mk, cond) |> mutate(anteil = n / sum(n)))
p_g <- ggplot(g, aes(factor(wheels), m)) +
  geom_col(fill = mittelgrau, width = 0.8) +
  geom_text(aes(label = paste0("n = ", n)), y = 5, size = 6, color = fast_schwarz) +
  geom_hline(yintercept = mean(g$m), color = okabe_linie[1], linewidth = 1.4) +
  geom_hline(yintercept = mean(mk$total_pr), color = okabe_linie[2], linewidth = 1.4) +
  annotate("text", x = 5.55, y = c(mean(g$m) + 5, mean(mk$total_pr) - 5), hjust = 0, size = 6,
           fontface = "bold", color = c(textfarbe(okabe_linie[1]), textfarbe(okabe_linie[2])),
           label = sprintf(c("ungewichtet: %.0f", "gewichtet: %.0f"),
                           c(mean(g$m), mean(mk$total_pr)))) +
  scale_x_discrete(expand = expansion(add = c(0.6, 2.6))) +
  labs(x = "Anzahl Lenkräder (wheels)", y = NULL, subtitle = "Mittlerer Preis (Dollar)") +
  ohne_gitter() + tufte_aus()
speichern(p_g, "ungewichtet", 3.6)
