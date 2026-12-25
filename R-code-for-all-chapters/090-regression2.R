library(tidyverse)
library(yardstick)  # für Modellgüte im Test-Sample
library(easystats)
library(ggpubr)  # Daten visualisieren, optional

library(ggpubr)
library(plotly)
library(ggrepel)
library(scatterplot3d)
library(exams2forms)
source("children/colors.R")

source("_common.R")

mariokart <- read_csv(paste0(
  "https://vincentarelbundock.github.io/Rdatasets/",
  "csv/openintro/mariokart.csv"))

wetter_path <- paste0(
  "https://raw.githubusercontent.com/sebastiansauer/data_se/refs/heads/master/content/post/",
  "2026-08-14-wetterdaten-des-dwd-aufbereiten/wetterdaten_monat.csv")
wetter <- read.csv(wetter_path)

wetter_temp_jahr <- 
  wetter |>
  filter(region == "Deutschland") |>
  summarise(temp = mean(temp), .by = year)

# Zeitreihe grau, Trend (loess) blau; Range-Frame, Rug nur an y
ggplot(wetter_temp_jahr, aes(x = year, y = temp)) +
  geom_line() +
  geom_smooth(se = FALSE) +
  rug_grau(sides = "l") +
  rangeframe() +
  labs(x = "Jahr", y = NULL, subtitle = "Temperatur (°C)") +
  theme_streu()

wetter_precip_jahr <- 
  wetter |>
  filter(region == "Deutschland") |>
  summarise(precip = mean(precip), .by = year)

# Zeitreihe grau, Trend (loess) blau; Range-Frame, Rug nur an y
ggplot(wetter_precip_jahr, aes(x = year, y = precip)) +
  geom_line() +
  geom_smooth(se = FALSE) +
  rug_grau(sides = "l") +
  rangeframe() +
  labs(x = "Jahr", y = NULL, subtitle = "Niederschlag pro Monat (mm)") +
  theme_streu()

monatsnamen <- c("Jan", "Feb", "Mär", "Apr", "Mai", "Jun",
                 "Jul", "Aug", "Sep", "Okt", "Nov", "Dez")

wetter_temp_monat <- wetter |>
  filter(region == "Deutschland") |>
  summarise(temp = mean(temp), .by = c(year, month)) |>
  mutate(Monat = factor(month, levels = 1:12, labels = monatsnamen))

# 12 Monate: Facetten statt 12 Farben; Zeitreihe grau, Trend je Monat blau.
# Eigene y-Achse je Monat, damit der Anstieg innerhalb jedes Monats sichtbar wird
p_wetter_temp_monat <- ggplot(wetter_temp_monat, aes(x = year, y = temp)) +
  geom_line(color = grau_mittel, linewidth = 0.3) +
  geom_smooth(se = FALSE, linewidth = 0.8) +
  facet_wrap(~ Monat, nrow = 3, scales = "free_y") +
  scale_x_continuous(breaks = c(1900, 1960, 2020)) +
  labs(x = "Jahr", y = NULL, subtitle = "Temperatur (°C)") +
  theme_med(grid = "h")

ggplotly(p_wetter_temp_monat)

# p_wetter_temp_monat

wetter_precip_monat <- wetter |>
  filter(region == "Deutschland") |>
  summarise(precip = mean(precip), .by = c(year, month)) |>
  mutate(Monat = factor(month, levels = 1:12, labels = monatsnamen))

# 12 Monate: Facetten statt 12 Farben; Zeitreihe grau, Trend je Monat blau
ggplot(wetter_precip_monat, aes(x = year, y = precip)) +
  geom_line(color = grau_mittel, linewidth = 0.3) +
  geom_smooth(se = FALSE, linewidth = 0.8) +
  facet_wrap(~ Monat, nrow = 3) +
  scale_x_continuous(breaks = c(1900, 1960, 2020)) +
  labs(x = "Jahr", y = NULL, subtitle = "Niederschlag (mm)") +
  theme_med(grid = "h")

lm_wetter1 <- lm(temp ~ year, data = wetter)
parameters(lm_wetter1)

parameters(lm_wetter1) |> 
  select(Parameter, Coefficient, CI_low, CI_high) |> 
  print_md(caption = "")

wetter_summ <-
  wetter |> 
  group_by(year) |> 
  summarise(temp = mean(temp),
            precip = mean(precip))  # precipitation: engl. für Niederschlag

# Summierte Daten (nach Jahr), aber gleiche Modellformel:
lm_wetter1_pro_jahr <- lm(temp ~ year, data = wetter_summ) 
parameters(lm_wetter1_pro_jahr) |> 
  select(Parameter, Coefficient)

parameters(lm_wetter1_pro_jahr) |>
  select(Parameter, Coefficient) |> print_md(caption = "")

# Links: sehr viele Punkte -> kraeftiges alpha, kein Rug
ggplot(wetter, aes(x = year, y = temp)) +
  geom_point(alpha = alpha_n(nrow(wetter))) +
  geom_abline(color = trendcol,
              linewidth = 1.2,
              intercept = coef(lm_wetter1)[1], 
              slope = coef(lm_wetter1)[2]) +
  rangeframe() +
  labs(x = "Jahr", y = NULL, subtitle = "Temperatur (°C)") +
  theme_streu()

# Rechts: ein Punkt pro Jahr; Rug nur an y (Jahre liegen gleichabstaendig)
ggplot(wetter_summ, aes(x = year, y = temp)) +
  geom_point(alpha = alpha_n(nrow(wetter_summ))) +
  geom_abline(color = trendcol,
              linewidth = 1.2,
              intercept = coef(lm_wetter1_pro_jahr)[1], 
              slope = coef(lm_wetter1_pro_jahr)[2]) +
  rug_grau(sides = "l") +
  rangeframe() +
  labs(x = "Jahr", y = NULL, subtitle = "Temperatur (°C)") +
  theme_streu()

wetter <-
  wetter |> 
  mutate(year_c = year - mean(year))  # "c" wie centered

lm_wetter1_zentriert <- lm(temp ~ year_c, data = wetter)
parameters(lm_wetter1_zentriert) |> 
  select(Coefficient, Parameter, CI_low, CI_high)

parameters(lm_wetter1_zentriert) |> 
  select(Coefficient, Parameter, CI_low, CI_high) |> 
  print_md(caption = "")

r2(lm_wetter1_zentriert)  # aus `{easystats}`

predict(lm_wetter1_zentriert, newdata = tibble(year_c = 100))

year <- c(1940, 1950, 1960)
after_1950 <- year > 1950  # prüfe, ob as Jahr größer als 1950 ist
after_1950

wetter <-
  wetter |> 
  mutate(after_1950 = year > 1950) |> 
  filter(region != "Deutschland")  # ohne Daten für Gesamt-Deutschland

lm_wetter_bin_uv <- lm(temp ~ after_1950, data = wetter)

parameters(lm_wetter_bin_uv) |>
  select(Parameter, Coefficient, CI_high, CI_low) |> 
  print_md(caption = "")


# (a) Punkt + Intervall des Koeffizienten, selbst geplottet statt plot(parameters())
lm_wetter_bin_uv |> 
  parameters() |> 
  as_tibble() |>
  filter(Parameter != "(Intercept)") |>
  ggplot(aes(x = Coefficient, y = Parameter)) +
  referenzlinie(xintercept = 0) +
  geom_errorbar(aes(xmin = CI_low, xmax = CI_high), width = 0,
                color = trendcol, linewidth = 1.2) +
  geom_point(color = trendcol, size = 4) +
  geom_text(aes(label = sprintf("%.2f", Coefficient)),
            vjust = -1.2, color = trendcol, fontface = "bold") +
  labs(x = "Koeffizient mit 95%-KI (°C)", y = NULL) +
  theme_med(grid = "v")

# (b) Abgestufte Boxplots; Mittelwerte als blaue Punkte, verbunden durch eine Linie
wetter |> 
  ggplot(aes(x = after_1950, y = temp)) +
  boxplot_abgestuft() +
  stat_summary(fun = mean,
               geom = "line",
               aes(group = 1), color = trendcol,
               linewidth = 1) +  # Mittelwerte verbinden
  stat_summary(fun = mean,
               geom = "point", color = trendcol,
               size = 4) +  # Mittelwerte als Punkte
  labs(x = "Nach 1950? (after_1950)", y = NULL, subtitle = "Temperatur (°C)") +
  theme_med(grid = "h")

d2 <- tribble(
  ~id, ~geschlecht, ~geschlechtMann,
  1,   "Mann",       1,
  2,  "Frau",       0
)

d2[1:2] |> knitr::kable()

d2 <- tribble(
  ~id, ~geschlecht, ~geschlechtMann,
  1,   "Mann",       1,
  2,  "Frau",        0
)

d2[c(1,3)] |> knitr::kable()


wetter |> 
  group_by(after_1950) |> 
  summarise(temp_mean = mean(temp))

wetter4 <-
  wetter |> 
  filter(month == 7, region == "Bayern") |> 
  mutate(after1950_TRUE = ifelse(after_1950, 1, 0)) 

lm4 <- lm(temp ~ after1950_TRUE, data = wetter4)

# Farben von beta0 (orange) und beta1 (blau) wie im Text; Orange-Text abgedunkelt
beta0col_text <- okabe_text[1]

wetter4 |> 
  ggplot(aes(x = after1950_TRUE, y = temp)) +
  geom_jitter(alpha = alpha_n(nrow(wetter4)), width = .2, color = grau_mittel) +
  referenzlinie(yintercept = coef(lm4)[1], colour = grau_dunkel) +
  referenzlinie(yintercept = coef(lm4)[1] + coef(lm4)[2], colour = grau_dunkel) +
  geom_abline(slope =  coef(lm4)[2], intercept =  coef(lm4)[1], color = grau_dunkel) +
  stat_summary(fun = "mean", color = grau_dunkel) +
  annotate("point", x = 0, y = coef(lm4)[1], 
           color = beta0col, size = 5) +
  annotate("label", x = 0, y = coef(lm4)[1], 
           color = beta0col_text, label = "hat(beta)[0]",
           parse = TRUE, hjust = "left", fontface = "bold",
           fill = alpha("white", 0.85), linewidth = 0) +
  geom_segment(x = 1, y = coef(lm4)[1], yend = coef(lm4)[1] + coef(lm4)[2], 
               color = beta1col,
               linewidth = 1.2,
             arrow = arrow(length = unit(0.03, "npc"))) +
  annotate("label", x = 1, y = coef(lm4)[1] +  coef(lm4)[2]*0.5, 
           color = beta1col, label = "hat(beta)[1]",
           parse = TRUE, hjust = 2, fontface = "bold",
           fill = alpha("white", 0.85), linewidth = 0) +
  scale_x_continuous(breaks = c(0, 1)) +
  scale_y_continuous(labels = \(x) sprintf("%.1f", x)) +
  coord_cartesian(ylim = c(16, 18)) +
  annotate("label", x = c(0, 1), y = 16, label = c("bis 1950", "nach 1950"),
           color = fast_schwarz, linewidth = 0) +
  labs(x = "after1950_TRUE (0 = bis 1950, 1 = nach 1950)", y = NULL,
       subtitle = "Temperatur im Juli in Bayern (°C)") +
  theme_med(grid = "h")
  

lm_wetter_region <- lm(temp ~ region, data = wetter)

lm_wetter_region_params <- 
  parameters(lm_wetter_region) 

lm_wetter_region_params |> 
  select(Parameter, Coefficient, CI_high, CI_low) |>
  head(6) |> 
  print_md(caption = "")

d <- tribble(
  ~id, ~Bundesland, ~BL_Bayern, ~BL_Bra,
  1,   "BaWü",       0,   0,
  2,  "Bayern",       1,  0,
  3, "Brandenburg",   0,  1
)

d[1:2] |> knitr::kable()

d[c(1,3, 4)] |> knitr::kable()

wetter_summ <- 
  wetter |> 
  group_by(region) |> 
  summarise(temp = mean(temp)) |> 
  mutate(id = 0:15) |> 
  ungroup() |>
  mutate(grandmean = mean(temp),
         delta = temp - grandmean)

wetter_summ |>  
# filter(region != "Deutschland") |> 
  ggplot(aes(y = region, x = temp)) +
  geom_label(aes(label = paste0("b", id),
                 x = grandmean + delta), 
             vjust = 1,
             size = 2,
             color = grau_dunkel, linewidth = 0) +
  # Referenzlinie beim Achsenabschnitt b0 (Farbe von beta0)
  geom_vline(xintercept = coef(lm_wetter_region)[1], linetype = "dashed",
             color = beta0col, linewidth = 0.4) +
  coord_cartesian(xlim = c(7, 10), ylim = c(0, 16))  +
  annotate("label",
           y = 1,
           x = coef(lm_wetter_region)[1],
           vjust = 1,
           label = paste0("b0"),
           fontface = "bold",
           color = okabe_text[1], linewidth = 0) +
  annotate("point", 
           y = 1, 
           x = coef(lm_wetter_region)[1], 
           color = beta0col,
           size = 4) +
  geom_segment(aes(yend = region, xend = temp), 
               x = coef(lm_wetter_region)[1],
               color = grau_mittel)  +
  geom_point() +
  labs(y = NULL,
       x = "Mittlere Temperatur (°C)") +
  theme_med(grid = "v")

lm_wetter_month <- lm(precip ~ month, data = wetter)
parameters(lm_wetter_month)

parameters(lm_wetter_month) |> print_md(caption = "")

wetter <-
  wetter |> 
  mutate(month_factor = factor(month))

lm_wetter_month_factor <- lm(precip ~ month_factor, data = wetter)
parameters(lm_wetter_month_factor) |> 
  select(Parameter, Coefficient)

parameters(lm_wetter_month_factor) |> 
  select(Parameter, Coefficient) |> 
  head(6)

wetter_summ2 <- wetter |>
  group_by(month_factor) |>
  summarise(
    mean_precip = mean(precip, na.rm = TRUE),
    sd_precip = sd(precip, na.rm = TRUE)
  )

ggerrorplot(data = wetter,
            x = "month_factor",
            y = "precip",
            desc_stat = "mean_sd")

wetter <-
  wetter |> 
  mutate(month_factor = relevel(month_factor, ref = "7"))

levels(wetter$month_factor)

wetter_month_1_7 <-
  wetter |> 
  filter(month == 1  | month == 7) 

geschlecht <- c("f", "f", "m")
geschlecht_factor <- factor(geschlecht)
geschlecht_factor

wetter_month_1_7 <-
  wetter |> 
  filter(month == 1  | month == 7) |> 
  # Faktor (und damit die Faktorstufen) neu definieren:
  mutate(month_factor = factor(month))

lm_year_month <- lm(precip ~ year_c + month_factor, 
                    data = wetter_month_1_7)

parameters(lm_year_month) |> 
  select(Coefficient, Parameter, CI_low, CI_high) |> 
  print_md(caption = "")

koef_ym <- round(coef(lm_year_month), 2)

neue_daten <- tibble(year_c = 2020-1953,
                     month_factor = factor("7"))
predict(lm_year_month, newdata = neue_daten)

# Gruppierte Punktwolke: Januar blau/Kreis, Juli orange/Dreieck (Okabe-Ito);
# Label am Geradenende, Schluessel im y-Titel (Untertitel), keine Legende
farben_monat <- c("1" = okabe_linie[2], "7" = okabe_linie[1])
texte_monat  <- c("1" = okabe_text[2],  "7" = okabe_text[1])
formen_monat <- c("1" = 16, "7" = 17)
namen_monat  <- c("1" = "Januar", "7" = "Juli")

# Vorhersagen des Modells (parallele Geraden) als Data Frame
pred_lm3 <-
  expand_grid(year_c = range(wetter_month_1_7$year_c),
              month_factor = factor(c("1", "7"))) |>
  mutate(precip = predict(lm_year_month, newdata = pick(everything())))

enden_lm3 <- pred_lm3 |>
  group_by(month_factor) |>
  filter(year_c == max(year_c)) |>
  ungroup()

ggplot(wetter_month_1_7, aes(x = year_c, y = precip, color = month_factor)) +
  geom_point(aes(shape = month_factor),
             alpha = alpha_n(nrow(wetter_month_1_7) / 2)) +
  geom_line(data = pred_lm3, linewidth = 1.2) +
  geom_label(data = enden_lm3,
             aes(label = namen_monat[as.character(month_factor)],
                 color = I(texte_monat[as.character(month_factor)])),
             hjust = 0, nudge_x = 3, fontface = "bold",
             fill = alpha("white", 0.85), linewidth = 0) +
  scale_color_manual(values = farben_monat, guide = "none") +
  scale_shape_manual(values = formen_monat, guide = "none") +
  scale_x_continuous(breaks = c(-50, 0, 50),
                     expand = expansion(mult = c(0.02, 0.2))) +
  # Range-Frame ohne Gruppierung (sonst ein Rahmen je Monat)
  rangeframe(data = wetter_month_1_7, mapping = aes(x = year_c, y = precip),
             inherit.aes = FALSE) +
  labs(x = "Jahr (zentriert, year_c)", y = NULL,
       subtitle = paste0("Niederschlag (mm); ",
                         gruppen_schluessel(c("Januar", "Juli"), farben_monat[c("1", "7")],
                                            formen_monat[c("1", "7")]))) +
  theme_streu() +
  theme(plot.subtitle = ggtext::element_markdown())


r2(lm_year_month)

lm_year_month_interaktion <- lm(
  precip ~ year_c + month_factor + year_c:month_factor, 
  data = wetter_month_1_7)

# plot(estimate_relation(lm_year_month_interaktion))

# Wie oben: Januar blau/Kreis, Juli orange/Dreieck; Label am Geradenende,
# Schluessel im y-Titel (Untertitel), keine Legende.
# Vorhersagen des Interaktionsmodells (nicht parallele Geraden) als Data Frame
gitter_interakt <-
  expand_grid(year_c = seq(min(wetter_month_1_7$year_c),
                           max(wetter_month_1_7$year_c), length.out = 50),
              month_factor = factor(c("1", "7")))

pred_interakt <-
  gitter_interakt |>
  bind_cols(predict(lm_year_month_interaktion,
                    newdata = gitter_interakt, interval = "confidence") |>
              as_tibble()) |>
  rename(precip = fit)

enden_interakt <- pred_interakt |>
  group_by(month_factor) |>
  filter(year_c == max(year_c)) |>
  ungroup()

ggplot(wetter_month_1_7, aes(x = year_c, y = precip, color = month_factor)) +
  geom_point(aes(shape = month_factor),
             alpha = alpha_n(nrow(wetter_month_1_7) / 2)) +
  geom_ribbon(data = pred_interakt,
              aes(ymin = lwr, ymax = upr, fill = month_factor),
              alpha = 0.2, color = NA) +
  geom_line(data = pred_interakt, linewidth = 1.2) +
  # Geradenenden liegen dicht beieinander: Labels abstossen, weisser Halo
  geom_text_repel(data = enden_interakt,
             aes(label = namen_monat[as.character(month_factor)],
                 color = I(texte_monat[as.character(month_factor)])),
             hjust = 0, nudge_x = 3, fontface = "bold",
             direction = "y", segment.color = NA,
             bg.color = "white", bg.r = 0.15) +
  scale_color_manual(values = farben_monat, guide = "none") +
  scale_fill_manual(values = farben_monat, guide = "none") +
  scale_shape_manual(values = formen_monat, guide = "none") +
  scale_x_continuous(breaks = c(-50, 0, 50),
                     expand = expansion(mult = c(0.02, 0.2))) +
  # Range-Frame ohne Gruppierung (sonst ein Rahmen je Monat)
  rangeframe(data = wetter_month_1_7, mapping = aes(x = year_c, y = precip),
             inherit.aes = FALSE) +
  labs(x = "Jahr (zentriert, year_c)", y = NULL,
       subtitle = paste0("Niederschlag (mm); ",
                         gruppen_schluessel(c("Januar", "Juli"), farben_monat[c("1", "7")],
                                            formen_monat[c("1", "7")]))) +
  theme_streu() +
  theme(plot.subtitle = ggtext::element_markdown())

parameters(lm_year_month_interaktion) |> select(Parameter, Coefficient, CI_low, CI_high)

koef_interakt <- coef(lm_year_month_interaktion)
fmt2 <- function(x) format(round(x, 2), nsmall = 2)
b0_fmt      <- fmt2(koef_interakt[1])
b_year_fmt  <- fmt2(koef_interakt[2])
b_month_fmt <- fmt2(koef_interakt[3])
b_int_fmt   <- fmt2(abs(koef_interakt[4]))
b_juli_fmt  <- fmt2(koef_interakt[2] + koef_interakt[4])

r2(lm_year_month_interaktion)  # aus `{easystats}`

df_3d <-
  tibble(x1 = rnorm(mean = 0, sd = 1, n=  100),
         x2 =  rnorm(mean = 0, sd = 1, n=  100),
         y = 3 + 2*x1 + x2 + rnorm(mean = 0, sd = 0.1, n = 100)
         )

lm3d <- lm(y ~ x1 + x2, data = df_3d)

lm3d_expect <- estimate_relation(lm3d)

# Selbst geplottet statt plot(estimate_relation(...)): drei Geraden fuer
# x2 = -1, 0, 1 (ca. Mittelwert +/- SD), direkt am Geradenende beschriftet
pred_3d <- 
  expand_grid(x1 = range(df_3d$x1), x2 = c(-1, 0, 1)) |> 
  mutate(y = predict(lm3d, newdata = pick(everything())),
         gruppe = factor(x2))

enden_3d <- pred_3d |> 
  group_by(gruppe) |> 
  filter(x1 == max(x1)) |> 
  ungroup()

p_3d_2d <- 
  ggplot(df_3d, aes(x = x1, y = y)) +
  geom_point() +
  geom_line(data = pred_3d, aes(color = gruppe), linewidth = 1.2) +
  geom_label(data = enden_3d, 
             aes(label = paste("x2 =", x2), color = I(okabe_text[as.integer(gruppe)])),
             hjust = 0, nudge_x = 0.1, fontface = "bold",
             fill = alpha("white", 0.85), linewidth = 0) +
  scale_color_manual(values = okabe_linie[1:3], guide = "none") +
  scale_x_continuous(expand = expansion(mult = c(0.02, 0.2))) +
  rug_grau() +
  rangeframe() +
  labs(x = "x1", y = NULL, subtitle = "y (vorhergesagt und beobachtet)") +
  theme_streu()
p_3d_2d

lm3d_expect <- estimate_relation(lm3d)
p_3d_2d  # Diagramm aus dem Chunk fig-3d-regr-2d

lm_mario_2uv <- lm(total_pr ~ start_pr + ship_pr, 
                   data = mariokart |> filter(total_pr < 100))

lm_coefs <- coef(lm_mario_2uv)

mariokart_no_extreme <- 
  mariokart |> 
  filter(total_pr < 100)

start_seq <- seq(0, 70, by = 1)
ship_seq <- seq(0, 10, by = 1)

Verkaufspreis <- t(outer(start_seq, ship_seq,
            function(x,y) {lm_coefs[1] + lm_coefs[2]*x + lm_coefs[3]*y}))

# # library(readr)
# #write_csv(mariokart_train, "data/mariokart_train.csv")
# #write_csv(mariokart_test, "data/mariokart_test.csv")

# mariokart_train <- read_csv("data/mariokart_train.csv")

mariokart_train <- read_csv("https://raw.githubusercontent.com/sebastiansauer/statistik1/main/data/mariokart_train.csv")

mariokart_test <- read_csv("https://raw.githubusercontent.com/sebastiansauer/statistik1/main/data/mariokart_test.csv")

mariokart_train_path <- paste0( "https://raw.githubusercontent.com/sebastiansauer/",
"statistik1/main/data/mariokart_train.csv")

mariokart_train <- read_csv(mariokart_train_path)

mariokart_test_path <- paste0(
 "https://raw.githubusercontent.com/sebastiansauer/",
 "statistik1/main/data/mariokart_test.csv")

mariokart_test <- read_csv(mariokart_test_path)

lm_allin <- lm(total_pr ~ ., data = mariokart_train)
r2(lm_allin)  # aus easystats

try({
predict(lm_allin, newdata = mariokart_test)
})

mariokart_train2 <-
  mariokart_train |> 
  select(-c(title, id))

lm_allin_no_title_no_id <- lm(total_pr ~ ., data = mariokart_train2)
r2(lm_allin_no_title_no_id) 

performance::rmse(lm_allin_no_title_no_id)

mariokart_test |> 
  select(id, total_pr) |> 
  head()

lm_allin_predictions <- predict(lm_allin_no_title_no_id, newdata = mariokart_test)

head(lm_allin_predictions)

mariokart_test <-
  mariokart_test |> 
  mutate(lm_allin_predictions = predict(lm_allin_no_title_no_id, 
newdata = mariokart_test))

# library(yardstick)
# 
# yardstick::mae(data = mariokart_test,
#                truth = total_pr,  # echter Verkaufspreis
#                estimate = lm_allin_predictions)  # Ihre Vorhersage
# yardstick::rmse(data = mariokart_test,
#                truth = total_pr,  # echter Verkaufspreis
#                estimate = lm_allin_predictions)  # Ihre Vorhersage

library(yardstick)

bind_rows(
  yardstick::mae(data = mariokart_test,
                 truth = total_pr,  # echter Verkaufspreis
                 estimate = lm_allin_predictions),  # Ihre Vorhersage
  yardstick::rmse(data = mariokart_test,
                  truth = total_pr,  # echter Verkaufspreis
                  estimate = lm_allin_predictions)  # Ihre Vorhersage
) |> 
  knitr::kable()

# # `rsq ` ist auch aus dem Paket yardstick:
# rsq(data = mariokart_test,
#     truth = total_pr,  # echter Verkaufspreis
#     estimate = lm_allin_predictions)  # Ihre Vorhersage

# `rsq ` ist auch aus dem Paket yardstick:
rsq(data = mariokart_test,
    truth = total_pr,  # echter Verkaufspreis
    estimate = lm_allin_predictions)  |>   # Ihre Vorhersage 
knitr::kable()

library(rsample)  # ggf. noch installieren
mariokart <- read_csv("data/mariokart.csv")  # Wenn die CSV-Datei in einem Unterordner mit Namen "data" liegt

meine_aufteilung <- initial_split(mariokart, strata = total_pr)

set.seed(42)
meine_aufteilung <- initial_split(mariokart, strata = total_pr)

mariokart_train <- 
  training(meine_aufteilung)  # Analyse-Sample
mariokart_test <- 
  testing(meine_aufteilung)  # Assessment-Sample

## 
## flowchart TD
##   S[Samples]
##   TS[Train-Sample]
##   TT[Test-Sample]
##   AS[Analyse-Sample]
##   AssS[Assessment-Sample]
## 
##   S-->TT
##   S-->TS
##   TS-->AS
##   TS-->AssS
## 

penguins <- read_csv("https://vincentarelbundock.github.io/Rdatasets/csv/palmerpenguins/penguins.csv")

penguins_path <- paste0(
  "https://vincentarelbundock.github.io/",
  "Rdatasets/csv/palmerpenguins/penguins.csv")

penguins <- read_csv(penguins_path)

ggscatter(penguins, x = "bill_length_mm", y = "bill_depth_mm", 
          add = "reg.line")  # aus `ggpubr`

lm_ping1 <- lm(bill_depth_mm ~ bill_length_mm, data = penguins)

parameters(lm_ping1) |> select(Parameter, Coefficient)

# Gruppierte Punktwolke: Farbe + Symbol je Art, Label am Geradenende,
# Schluessel im y-Titel (Untertitel); Gesamtgerade schwarz gestrichelt
penguins_ok <- penguins |> 
  drop_na(bill_length_mm, bill_depth_mm, species)

arten <- sort(unique(penguins_ok$species))  # Adelie, Chinstrap, Gentoo
farben_art <- setNames(okabe_linie[1:3], arten)
texte_art  <- setNames(okabe_text[1:3], arten)
formen_art <- setNames(formen[1:3], arten)

# Endpunkte der Geraden je Art (Vorhersage am groessten x-Wert)
enden_art <- penguins_ok |> 
  group_by(species) |> 
  filter(bill_length_mm == max(bill_length_mm)) |> 
  slice(1) |> 
  ungroup() |> 
  mutate(bill_depth_mm = map2_dbl(species, bill_length_mm, \(s, x) {
    m <- lm(bill_depth_mm ~ bill_length_mm, data = filter(penguins_ok, species == s))
    predict(m, newdata = tibble(bill_length_mm = x))
  }))

schluessel <- gruppen_schluessel(arten, farben_art, formen_art)

ggplot(penguins_ok, aes(x = bill_length_mm, y = bill_depth_mm)) +
  geom_point(aes(color = species, shape = species), alpha = 0.6) +
  geom_smooth(aes(color = species, fill = species), method = "lm") +
  geom_abline(slope = coef(lm_ping1)[2], 
              intercept = coef(lm_ping1)[1],
              color = fast_schwarz,
              linewidth = 1,
              linetype = "dashed") +
  geom_label(data = enden_art,
             aes(label = species, color = I(texte_art[as.character(species)])),
             hjust = 0, nudge_x = 0.5, fontface = "bold",
             fill = alpha("white", 0.85), linewidth = 0) +
  scale_color_manual(values = farben_art, guide = "none") +
  scale_fill_manual(values = farben_art, guide = "none") +
  scale_shape_manual(values = formen_art, guide = "none") +
  scale_x_continuous(expand = expansion(mult = c(0.02, 0.2))) +
  rug_grau() +
  rangeframe() +
  labs(x = "Schnabellänge (mm)", y = NULL,
       subtitle = paste0("Schnabeltiefe (mm); ", schluessel)) +
  theme_streu() +
  theme(plot.subtitle = ggtext::element_markdown())

lm_ping2 <- lm(bill_depth_mm ~ bill_length_mm + species, data = penguins)

parameters(lm_ping2) |> select(Parameter, Coefficient)

n <- 100

set.seed(42)

d_sim <-
  tibble(
    x = rnorm(n, 0, 0.5),
    y = rnorm(n, 0, 0.5),
    group = "A"
  ) |>
  bind_rows(
    tibble(
      x = rnorm(n, 1, 0.5),
      y = rnorm(n, 1, 0.5),
      group = "B")
  )

# (a) Eine Punktwolke, Regressionsgerade blau
p_super_korr <- 
d_sim |>
  ggplot(aes(x = x, y = y)) +
  geom_point(alpha = alpha_n(nrow(d_sim))) +
  geom_smooth(method = "lm") +
  rug_grau() +
  rangeframe() +
  labs(title = "Oh yeah, super Korrelation!",
       subtitle = "y", y = NULL) +
  theme_streu()

# (b) Zwei Gruppen: Farbe + Symbol, Label am Geradenende, Schluessel im y-Titel
farben_ab <- c(A = okabe_linie[1], B = okabe_linie[2])
texte_ab  <- c(A = okabe_text[1],  B = okabe_text[2])

enden_ab <- d_sim |> 
  group_by(group) |> 
  filter(x == max(x)) |> 
  ungroup() |> 
  mutate(y = map2_dbl(group, x, \(g, xx) {
    m <- lm(y ~ x, data = filter(d_sim, group == g))
    predict(m, newdata = tibble(x = xx))
  }))

p_no_korr <- 
d_sim |>
  ggplot(aes(x = x, y = y, color = group, shape = group)) +
  geom_point(alpha = alpha_n(nrow(d_sim))) +
  geom_smooth(aes(fill = group), method = "lm") +
  geom_label(data = enden_ab,
             aes(label = paste("Gruppe", group), color = I(texte_ab[group])),
             hjust = 0, nudge_x = 0.1, fontface = "bold",
             fill = alpha("white", 0.85), linewidth = 0) +
  scale_color_manual(values = farben_ab, guide = "none") +
  scale_fill_manual(values = farben_ab, guide = "none") +
  scale_shape_manual(values = c(A = 16, B = 17), guide = "none") +
  scale_x_continuous(breaks = -1:2, expand = expansion(mult = c(0.02, 0.3))) +
  rug_grau() +
  rangeframe(data = d_sim, mapping = aes(x = x, y = y), inherit.aes = FALSE) +
  labs(title = "Oh nein, keine Korrelation!", y = NULL,
       subtitle = paste0("y; ",
                         gruppen_schluessel(c("A", "B"), farben_ab))) +
  theme_streu() +
  theme(plot.subtitle = ggtext::element_markdown())

p_super_korr
p_no_korr

exrs_regr2 <- 
list(
  "exs/Variablenwahl.Rmd",
  "exs/RegEbene.Rmd",
  "exs/KauslalInterp.Rmd",
  "exs/LogigKodier.Rmd",
  "exs/SimpsonPara.Rmd",
  "exs/Overfitting.Rmd",
  "exs/SampleSplit.Rmd",
  "exs/Interaktion.Rmd",
  "exs/DummyKodier.Rmd",
  "exs/Zentrierung.Rmd"
)

exams2forms(exrs_regr2, box = TRUE, check = TRUE)
