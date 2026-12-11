# =============================================================================
# funkce.R
# Pomocné funkce sdílené skripty 03–06 (odhadovací okno, tržní model), aby se
# stejný výpočet nepsal na více místech. Načítá se přes source("R/funkce.R")
# až po 00_nastaveni.R.
# =============================================================================

# Denní log výnosy z 02_cisteni.R (široká tabulka: datum + sloupec na řadu)
nacti_vynosy <- function() {
  read_csv(file.path(cesta_clean, "vynosy.csv"), show_col_types = FALSE)
}

# Odhadovací okno = posledních `delka` obchodních dní PSE končících dnem `konec`
# (včetně). Vrací vektor dat.
okno_odhadu <- function(vynosy, konec = odhad_konec, delka = odhad_delka) {
  dny <- sort(vynosy$datum[vynosy$datum <= konec])
  if (length(dny) < delka) stop("Před ", konec, " je jen ", length(dny), " dní.")
  tail(dny, delka)
}

# Tržní model R_it = alfa_i + beta_i · R_mt + e_it odhadnutý OLS na zadaných
# dnech. `rada` a `trh` jsou názvy sloupců ve `vynosy` (např. "CEZ", "STOXX").
# Dny, kde chybí výnos akcie nebo trhu, lm() vynechá; jejich počet se vypíše.
odhadni_trzni_model <- function(vynosy, rada, trh = "STOXX", dny) {
  data_odhad <- vynosy |>
    filter(datum %in% dny) |>
    transmute(datum, R = .data[[rada]], Rm = .data[[trh]])
  chybi <- sum(!complete.cases(data_odhad))
  if (chybi > 0) message(rada, " ~ ", trh, ": vynechávám ", chybi, " dní s NA.")
  model <- lm(R ~ Rm, data = data_odhad)
  model$datum <- data_odhad$datum[complete.cases(data_odhad)]  # data k reziduím
  model
}
