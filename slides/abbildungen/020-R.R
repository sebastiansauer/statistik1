# Schemata für das Foliendeck 020-R (nur Folien, nicht im Buch).
# Aufruf aus dem Projektordner: Rscript slides/abbildungen/020-R.R
# Farben, Theme und Bausteine kommen aus _common.R (über .Rprofile).
library(ggplot2)
options(plot_medium = "folien", tufte_streu = FALSE)
theme_set(theme_med("folien"))

speichern <- function(plot, name, hoehe, breite = 7.5) {
  ggsave(file.path("slides/abbildungen", paste0("020-R-", name, ".png")),
         plot, width = breite, height = hoehe, dpi = 200, bg = "white")
}

# Reproduzierbarkeit: Zahlen aus Obels et al. (2020), wie im Kapitel zitiert
obels <- data.frame(
  stufe = c("Artikel insgesamt", "Daten verfügbar", "Skripte verfügbar",
            "beides verfügbar", "reproduziert"),
  n = c(62, 41, 37, 36, 21))
obels$stufe <- factor(obels$stufe, levels = rev(obels$stufe))
obels$farbe <- ifelse(obels$stufe == "reproduziert", blue, mittelgrau)
p_obels <- ggplot(obels, aes(n, stufe)) +
  geom_col(aes(fill = I(farbe)), width = 0.75) +
  geom_text(aes(label = n), hjust = -0.3, size = 6.5, fontface = "bold", color = fast_schwarz) +
  scale_x_continuous(NULL, breaks = NULL, expand = expansion(mult = c(0, 0.1))) +
  labs(y = NULL) +
  ohne_gitter() +
  theme(axis.text.y = element_text(size = 19, color = fast_schwarz))
speichern(p_obels, "obels", 3.6)

# Suchanfragen bei Stack Overflow (Werte aus dem Kapitel, Stand 2022-02-24)
so <- data.frame(tag = factor(c("R", "SPSS"), levels = c("SPSS", "R")),
                 n = c(438255, 1923), text = c("438.255", "1.923"),
                 farbe = c(blue, mittelgrau))
p_so <- ggplot(so, aes(n, tag)) +
  geom_col(aes(fill = I(farbe)), width = 0.7) +
  geom_text(aes(label = text), hjust = -0.15, size = 6.5, fontface = "bold", color = fast_schwarz) +
  scale_x_continuous(NULL, breaks = NULL, expand = expansion(mult = c(0, 0.25))) +
  labs(y = NULL, subtitle = "Anzahl Suchanfragen bei Stack Overflow") +
  ohne_gitter() +
  theme(axis.text.y = element_text(size = 19, color = fast_schwarz))
speichern(p_so, "stackoverflow", 2.4)

# Zufriedenheit: 4 von 10 Antworten fehlen; Gedankenexperiment mit dem Wert 2
zuf <- data.frame(id = 1:10, wert = c(9, 8, 10, 9, NA, 8, NA, NA, 9, NA))
zuf$fehlt <- is.na(zuf$wert)
mw_da <- mean(zuf$wert, na.rm = TRUE)
zuf$wert[zuf$fehlt] <- 2
mw_alle <- mean(zuf$wert)
p_zuf <- ggplot(zuf, aes(id, wert)) +
  geom_hline(yintercept = mw_da, color = mittelgrau, linewidth = 1.2) +
  geom_hline(yintercept = mw_alle, color = blue, linewidth = 1.2) +
  geom_point(aes(shape = I(ifelse(fehlt, 1, 16))), size = 5, stroke = 1.5, color = dunkelgrau) +
  annotate("text", x = 11, y = mw_da, hjust = 0, size = 6, fontface = "bold", lineheight = 0.9,
           color = dunkelgrau, label = sprintf("nur Antworten:\nMittelwert %.1f", mw_da)) +
  annotate("text", x = 11, y = mw_alle, hjust = 0, size = 6, fontface = "bold", lineheight = 0.9,
           color = textfarbe(blue), label = sprintf("mit den Fehlenden:\nMittelwert %.1f", mw_alle)) +
  annotate("text", x = 11, y = 2, hjust = 0, size = 6, color = dunkelgrau, lineheight = 0.9,
           label = "4 Fehlende,\nangenommen: 2") +
  scale_x_continuous(breaks = 1:10) +
  scale_y_continuous(breaks = c(1, 5, 10), limits = c(1, 10.4)) +
  coord_cartesian(xlim = c(1, 10.3), clip = "off") +
  labs(x = "Kunde", y = NULL, subtitle = "Zufriedenheit (1 bis 10)") +
  ohne_gitter() +
  theme(plot.margin = margin(5, 185, 5, 5)) +
  tufte_aus()
speichern(p_zuf, "zufriedenheit", 3.9)
