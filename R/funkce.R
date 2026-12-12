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

# Abnormální výnosy AR_it = R_it − (alfa_i + beta_i · R_mt) pro VŠECHNY dny ve
# `vynosy`. Parametry pocházejí z modelu odhadnutého na odhadovacím okně, takže
# mimo okno je AR chyba predikce: skutečný výnos minus výnos, který bychom podle
# trhu čekali bez události. Počítáme ručně z koeficientů (ne přes predict()).
spocti_ar <- function(vynosy, model, rada, trh = "STOXX") {
  a <- coef(model)[["(Intercept)"]]
  b <- coef(model)[["Rm"]]
  vynosy |>
    transmute(datum, rada = rada, R = .data[[rada]], Rm = .data[[trh]],
              R_ocekavany = a + b * Rm,
              AR          = R - R_ocekavany)
}

# Relativní obchodní den vůči události: pořadí dne v kalendáři PSE minus pořadí
# dne t0 (t0 = 0, předchozí obchodní den = −1, následující = +1).
relativni_den <- function(datum, kalendar, t0) {
  if (!t0 %in% kalendar) stop("Den události ", t0, " není obchodním dnem PSE.")
  match(datum, kalendar) - match(t0, kalendar)
}

# Souběžné zprávy v okně události: pro danou řadu a okno [od, do] vrátí text
# "t = −1: únik …" (víc zpráv oddělených středníkem), nebo NA, když v okně nic není.
najdi_soubezne <- function(rada, t0, od, do, kalendar) {
  z <- soubezne_zpravy[soubezne_zpravy$rada == rada, ]
  t <- relativni_den(z$datum, kalendar, t0)
  v_okne <- t >= od & t <= do
  if (!any(v_okne)) return(NA_character_)
  paste0("t = ", t[v_okne], ": ", z$zprava[v_okne], collapse = "; ")
}
