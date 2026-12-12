# =============================================================================
# funkce.R
# Pomocné funkce sdílené skripty 02–06b (okno, tržní model, AR, kurz), aby se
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

# Kontrola, že uložené modely (trzni_model_hlavni.rds) odpovídají nastavení i datům:
# požadovaný počet úplných pozorování, stejné dny odhadovacího okna a stejné výnosy
# jako ve vynosy.csv. Jinak chyba – je potřeba znovu spustit 03_model_diag.R.
zkontroluj_modely <- function(modely, vynosy, dny_odhadu, trh = "STOXX", delka = odhad_delka) {
  d <- vynosy[match(dny_odhadu, vynosy$datum), ]
  iwalk(modely, function(m, r) {
    if (nobs(m) != delka) {
      stop("Model ", r, " má ", nobs(m), " úplných pozorování místo ", delka, ".")
    }
    if (!all(as.Date(m$datum) == dny_odhadu)) {
      stop("Model ", r, " je odhadnutý na jiném okně, než je v nastavení – spusť 03_model_diag.R.")
    }
    mf <- model.frame(m)
    if (max(abs(mf$R - d[[r]]), abs(mf$Rm - d[[trh]])) > 1e-12) {
      stop("Model ", r, " je odhadnutý na jiných datech, než jsou ve vynosy.csv – spusť 03_model_diag.R.")
    }
  })
  invisible(TRUE)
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

# Souběžné zprávy v okně [od, do] události `id` pro danou řadu. Vrací tři příznaky
# a text ("t = −1: únik …"); zkresleno = platí aspoň jeden z nich.
# jina_danova_udalost se nastaví i automaticky, když do okna padne t0 jiné zkoumané
# události (jen u řad, kterých se daň týká, ne u placeba).
zpravy_okna <- function(rada, id, t0, od, do, kalendar) {
  zpravy <- soubezne_zpravy[soubezne_zpravy$rada == rada, c("datum", "typ", "zprava")]
  if (rada %in% rady_zdanene) {
    jine   <- udalosti[udalosti$id != id, ]
    zpravy <- bind_rows(zpravy, tibble(datum = jine$t0, typ = "danova",
                                       zprava = paste("událost", jine$id)))
  }
  zpravy <- zpravy |>
    mutate(t = relativni_den(datum, kalendar, t0)) |>
    filter(t >= od, t <= do) |>
    arrange(t)
  tibble(soubezna_firemni_zprava = any(zpravy$typ == "firemni"),
         jina_danova_udalost     = any(zpravy$typ == "danova"),
         makro_zprava            = any(zpravy$typ == "makro"),
         zkresleno               = nrow(zpravy) > 0,
         zpravy_v_okne = if (nrow(zpravy) == 0) NA_character_ else
           paste0("t = ", zpravy$t, ": ", zpravy$zprava, collapse = "; "))
}

# Odhadovací okno a okna událostí se nesmějí překrývat (jinak by reakce na událost
# ovlivnila odhad normálních výnosů).
zkontroluj_prekryv <- function(dny_odhadu, dny_udalosti) {
  spolecne <- dny_odhadu[dny_odhadu %in% dny_udalosti]
  if (length(spolecne) > 0) {
    stop("Odhadovací okno se překrývá s okny událostí: ", paste(spolecne, collapse = ", "))
  }
  invisible(TRUE)
}

# --- Testy (sdílí 05 a 06) -------------------------------------------------------------

# Dny okna [od, do] kolem t0
dny_okna <- function(t0, od, do, kalendar) kalendar[match(t0, kalendar) + od:do]

# p-hodnota t-testu: oboustranná a jednostranná ve směru očekávané reakce (smer = −1 / +1)
p_obou     <- function(t, df) 2 * pt(-abs(t), df)
p_ve_smeru <- function(t, df, smer) pt(smer * t, df, lower.tail = FALSE)

# SQ test (Gelbach, Helland & Klick 2013).
# CAR události porovnáme s rozdělením, které měla akcie v odhadovacím okně: pro okno
# délky N se všemi součty N po sobě jdoucích reziduí (250 − N + 1 hodnot).
# Nepředpokládá normalitu.
#   p-hodnota = (počet hodnot stejně nebo víc extrémních + 1) / (n + 1); +1 započítává
#   samotnou událost, takže p nikdy není 0 (nejmenší oboustranné p pro N = 1 je
#   2/251 = 0,008). Oboustranné p = 2 × menší chvost.
#   Kritické hodnoty = přímo seřazené hodnoty (pořadové statistiky), NE quantile(),
#   který mezi nimi interpoluje a mohl by být s p-hodnotou v rozporu. Nechť c je
#   největší počet s 2·c/(n + 1) < alfa. Pak p < alfa právě tehdy, když je CAR ostře
#   pod c-tou nejmenší nebo ostře nad c-tou největší hodnotou (pro n = 250 je c = 6).
#   Je-li hodnot málo (n < 40), je c = 0 a test na 5 % nemůže oboustranně zamítnout.
# Součty se překrývají -> u [−5,+5] je efektivně jen ~23 nezávislých hodnot.
# Součty N po sobě jdoucích dnů PSE (referenční rozdělení pro SQ test)
soucty_n_dni <- function(hodnoty, dny, N, kalendar) {
  poz <- match(dny, kalendar)
  zacatky <- seq_len(max(0, length(poz) - N + 1))
  zacatky <- zacatky[poz[zacatky + N - 1] - poz[zacatky] == N - 1]   # jen souvislé dny PSE
  map_dbl(zacatky, \(i) sum(hodnoty[i:(i + N - 1)]))
}
sq_test <- function(ref, hodnota, smer) {
  n <- length(ref)
  p_dolni <- (sum(ref <= hodnota) + 1) / (n + 1)
  p_horni <- (sum(ref >= hodnota) + 1) / (n + 1)
  c_krit  <- sum(2 * seq_len(n) / (n + 1) < alfa)
  serazene <- sort(ref)
  tibble(p_SQ = min(1, 2 * min(p_dolni, p_horni)),
         p_SQ_jedn = if (smer < 0) p_dolni else p_horni,
         sq_krit_dolni = if (c_krit > 0) serazene[c_krit] else -Inf,
         sq_krit_horni = if (c_krit > 0) serazene[n + 1 - c_krit] else Inf,
         sq_n = n)
}

# --- Lineární modely pro robustnost (sdílí 06 a 06a) -------------------------------------
# Obě funkce používají kalendář PSE (`kalendar`), data_rady() i výnosy (`vynosy`) načtené ve skriptu.
# Data pro jednu řadu a zvolený trh; Rm_1 = tržní výnos předchozího dne (STOXX zavírá
# později než PSE, zbytek jeho pohybu se do pražských cen promítne až další den),
# Rm_p1 = následujícího dne (jen v tabulce Dimsonových bet).
data_rady <- function(rada, trh, data = vynosy) {
  data |>
    transmute(datum, R = .data[[rada]], Rm = .data[[trh]], Rm_1 = lag(Rm), Rm_p1 = lead(Rm))
}

# Test CAR pro libovolný lineární model (zobecnění vzorce z 05):
#   CAR = Σ_τ (R_τ − x_τ'b),   Var(CAR) = σ²·N + x'·Var(b)·x,  kde x = Σ_τ x_τ.
# Pro tržní model je to přesně MacKinlayův vzorec z 05 (shodu s 05 kontrolují 06 i 06a).
test_ols <- function(model, d, dny, dny_modelu, smer = -1) {
  d_okna <- d[match(dny, d$datum), ]
  X      <- model.matrix(delete.response(terms(model)), d_okna)
  x      <- colSums(X)
  ar     <- d_okna$R - as.vector(X %*% coef(model))
  N      <- length(dny)
  se     <- sqrt(summary(model)$sigma^2 * N + as.numeric(t(x) %*% vcov(model) %*% x))
  t      <- sum(ar) / se
  sq     <- sq_test(soucty_n_dni(unname(residuals(model)), dny_modelu, N, kalendar), sum(ar), smer)
  tibble(CAR = sum(ar), se, t, p = p_obou(t, df.residual(model)), p_SQ = sq$p_SQ)
}

# --- Kurz EUR/CZK (sdílí 02 a 06a) ---------------------------------------------------------
# Yahoo značí denní kurz půlnocí londýnského času převedenou na UTC. V období letního času je
# to 23:00 předchozího dne, takže kurzy mají v surových datech datum o den dřív -> posun zpět.
nacti_kurz <- function(ceny) {
  letni_cas <- \(d) dst(as.POSIXct(paste(d, "00:00"), tz = "Europe/London"))
  kurz <- ceny |>
    filter(ticker == kurz_eurczk, !is.na(close)) |>
    transmute(datum = if_else(letni_cas(datum + 1), datum + 1, datum), eurczk = close) |>
    arrange(datum)
  stopifnot(!anyDuplicated(kurz$datum), all(wday(kurz$datum, week_start = 1) <= 5))
  kurz
}
