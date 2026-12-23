# Setup für alle Musterlösungen: Buch-Theme und Datensatz.
# _common.R liest Dateien relativ zum Hauptordner, daher der kurze Wechsel.
library(tidyverse)
alt_wd <- setwd("..")
source("_common.R")
mariokart <- read_csv("data/mariokart.csv", show_col_types = FALSE)
setwd(alt_wd)

# Vergleicht mit den Kontrollwerten im Buch; bricht bei Abweichung ab.
pruefe <- function(ist, soll, tol = 0.0051) {
  stopifnot(length(ist) == length(soll), all(abs(ist - soll) <= tol))
  invisible(TRUE)
}

# Tabellen mit zwei Nachkommastellen, nicht mit zwei gültigen Ziffern
options(digits = 7)
kable <- function(x, digits = 2, ...) knitr::kable(x, digits = digits, ...)
registerS3method("knit_print", "data.frame", function(x, ...) {
  knitr::asis_output(paste(c("", "", kable(x)), collapse = "\n"))
})
