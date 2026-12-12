# =============================================================================
# 06a_doplnky.R
# Doplňky k hlavním výsledkům (tržní model z 05, GARCH z 06):
#  1) ekonomická velikost: odhadovaná abnormální změna tržní kapitalizace v mld. Kč
#  2) měnová citlivost: STOXX 600 je v EUR, akcie v CZK
#  3) síla testu: jak velkou reakci by testy vůbec dokázaly odhalit
#  4) popisná statistika denních log výnosů a likvidity (2021–2022)
#  5) denní podmíněná volatilita GARCH-t pro graf časového průběhu volatility
# Výstupy: output/tables/{ekonomicka_velikost,robustnost_mena,sila_testu,
#          popisna_statistika,garch_volatilita_denni}.csv
# =============================================================================

source("R/00_nastaveni.R")
source("R/funkce.R")

vynosy     <- nacti_vynosy()
kalendar   <- vynosy$datum
dny_odhadu <- okno_odhadu(vynosy)
modely     <- readRDS(file.path(cesta_clean, "trzni_model_hlavni.rds"))
zkontroluj_modely(modely, vynosy, dny_odhadu)
ceny       <- read_csv(file.path(cesta_clean, "ceny.csv"), show_col_types = FALSE)
car        <- read_csv(file.path(cesta_tabulky, "car_okna.csv"), show_col_types = FALSE)
testy05    <- read_csv(file.path(cesta_tabulky, "testy_car.csv"), show_col_types = FALSE)

# --- 1) Odhadovaná abnormální změna tržní kapitalizace ----------------------------------------------
#   ΔMV = MV₋₁ · exp(R̂_normal) · (exp(AR) − 1)
#   MV₋₁            tržní kapitalizace na závěru dne před oknem (NEupravená cena × počet akcií)
#   exp(R̂_normal)  růst, který by podle tržního modelu nastal i bez události
#   exp(AR) − 1     abnormální výnos převedený z logaritmu na procentní změnu ceny
# AR je z OLS (plánovaná specifikace). ΔMV je bodový odhad, o významnosti rozhoduje GARCH-t.
# Počítá se s celým počtem vydaných akcií (včetně vlastních akcií firmy).
# Pro srovnání i skutečná změna: (cena na konci okna − cena před oknem) × počet akcií. Od ΔMV se liší
# o růst, který by podle modelu nastal i bez události (R̂_normal).
velikost <- car |>
  filter(udalost %in% udalosti_hlavni, rada %in% pocty_akcii$rada,
         okno %in% okna_rodin | (udalost == "E1" & okno %in% c("[-1,0]", "[-1,+1]"))) |>
  left_join(pocty_akcii, by = "rada") |>
  mutate(datum_ceny = kalendar[match(t0, kalendar) + od - 1],
         datum_konec = kalendar[match(t0, kalendar) + do]) |>
  left_join(ceny |> transmute(ticker, datum_ceny = datum, cena_pred = close), by = c("ticker", "datum_ceny")) |>
  left_join(ceny |> transmute(ticker, datum_konec = datum, cena_po = close), by = c("ticker", "datum_konec")) |>
  mutate(R_normal   = R_soucet - CAR,
         MV_pred    = cena_pred * pocet_akcii / 1e9,
         zmena_pct  = 100 * (exp(CAR) - 1),
         dMV        = MV_pred * exp(R_normal) * (exp(CAR) - 1),
         dMV_skutecna = (cena_po - cena_pred) * pocet_akcii / 1e9)
# Kontrola: v těchto oknech není ex-dividend den, takže neupravená cena musí odpovídat výnosu
stopifnot(!anyNA(velikost$cena_pred),
          max(abs(velikost$cena_pred * exp(velikost$R_soucet) / velikost$cena_po - 1)) < 1e-4)
velikost <- velikost |>
  transmute(udalost, t0, okno, rada, pocet_akcii, datum_ceny, cena_pred, MV_pred_mld = MV_pred,
            R_normal, CAR_OLS = CAR, zmena_pct, dMV_mld = dMV, dMV_skutecna_mld = dMV_skutecna, zkresleno, zdroj_poctu_akcii = zdroj)
soucet_bank <- velikost |>
  filter(rada %in% c("KOMB", "MONET")) |>
  summarise(rada = "KOMB + MONET", MV_pred_mld = sum(MV_pred_mld), dMV_mld = sum(dMV_mld),
            dMV_skutecna_mld = sum(dMV_skutecna_mld), zkresleno = any(zkresleno),
            .by = c(udalost, t0, okno, datum_ceny))
velikost <- bind_rows(velikost, soucet_bank) |>
  arrange(match(udalost, udalosti$id), match(okno, okna_car$okno), match(rada, c(pocty_akcii$rada, "KOMB + MONET")))
write_csv(velikost, file.path(cesta_tabulky, "ekonomicka_velikost.csv"))

# --- 2) Měnová citlivost ------------------------------------------------------------------------------
# Akcie jsou v CZK, STOXX 600 v EUR. Dvě kontroly k hlavnímu modelu:
#   STOXX v CZK:     R_m,CZK = R_m,EUR + Δln(EURCZK)  (beta pro trh i kurz společná)
#   STOXX + kurz:    R = α + β·R_m,EUR + δ·Δln(EURCZK) + ε  (kurz jako samostatný faktor)
# Kurz se zarovná na kalendář PSE (poslední známý kurz). Yahoo ho zaznamenává na konci dne,
# tedy po závěru PSE -> i tady je malá časová neshoda.
kurz <- nacti_kurz(ceny)
eurczk_pse  <- kurz$eurczk[findInterval(as.numeric(kalendar), as.numeric(kurz$datum))]
vynosy_mena <- vynosy |>
  mutate(KURZ = c(log(eurczk_pse[1] / kurz$eurczk[findInterval(as.numeric(kalendar[1]) - 1, as.numeric(kurz$datum))]),
                  diff(log(eurczk_pse))),
         STOXX_CZK = STOXX + KURZ)
stopifnot(!anyNA(vynosy_mena$KURZ), max(abs(vynosy_mena$KURZ)) < 0.05)

mena_varianty <- list(
  list(nazev = "STOXX v EUR (hlavní)",  trh = "STOXX",     vzorec = R ~ Rm),
  list(nazev = "STOXX v CZK",           trh = "STOXX_CZK", vzorec = R ~ Rm),
  list(nazev = "STOXX v EUR + kurz",    trh = "STOXX",     vzorec = R ~ Rm + KURZ))
mena <- map_dfr(mena_varianty, function(v) {
  d <- data_rady("CEZ", v$trh, vynosy_mena) |> mutate(KURZ = vynosy_mena$KURZ)
  m <- lm(v$vzorec, data = d |> filter(datum %in% dny_odhadu))
  k <- summary(m)$coefficients
  udalosti |> filter(id %in% udalosti_hlavni) |> select(udalost = id, t0, smer) |>
    mutate(map2_dfr(t0, smer, \(d0, s) test_ols(m, d, d0, dny_odhadu, s))) |>
    transmute(varianta = v$nazev, rada = "CEZ", udalost, okno = "[0]", beta = k["Rm", 1],
              beta_kurz = if ("KURZ" %in% rownames(k)) k["KURZ", 1] else NA_real_,
              p_beta_kurz = if ("KURZ" %in% rownames(k)) k["KURZ", 4] else NA_real_,
              CAR_OLS = CAR, t, p, p_SQ)
})
kontrola_mena <- mena |> filter(varianta == "STOXX v EUR (hlavní)") |>
  inner_join(testy05, by = c("rada", "udalost", "okno"), suffix = c("", "_05"))
stopifnot(nrow(kontrola_mena) == length(udalosti_hlavni), max(abs(kontrola_mena$CAR_OLS - kontrola_mena$CAR)) < 1e-10)
write_csv(mena, file.path(cesta_tabulky, "robustnost_mena.csv"))

# --- 3) Síla testu ----------------------------------------------------------------------------------------
# „Nevýznamné“ neznamená „žádná reakce“. Počítáme:
#   prah_bez_korekce  nejmenší |CAR|, který t-test na 5 % zamítne
#   prah_holm_1       totéž v prvním kroku Holma, tj. na hladině 5 % / počet testů v rodině
#                     (první krok musí projít aspoň jeden test, jinak nezamítne žádný)
#   sila_3pct         pravděpodobnost, že test v prvním kroku odhalí skutečnou reakci −3 %
#   efekt_sila80      jak velká by reakce musela být, aby ji odhalil s pravděpodobností 80 %
# OLS: t-rozdělení, tržní výnos v den události na svém průměru (člen s R_m vynechán).
# GARCH-t: jednodenní okno, skutečná předpověď volatility pro danou událost z 06.
garch_odhad <- read_csv(file.path(cesta_tabulky, "robustnost_garch_odhad.csv"), show_col_types = FALSE)
garch_testy <- read_csv(file.path(cesta_tabulky, "robustnost_garch_testy.csv"), show_col_types = FALSE)
L <- length(dny_odhadu)
sila <- function(model, udalost, rada, okno, se, kvantil, pst_nad) {
  m    <- if (rada == "LS") nrow(rodina_h2) else nrow(rodina_h1)
  krit <- kvantil(alfa / m)
  s    <- \(efekt) pst_nad(krit, efekt / se)
  tibble(model, udalost, rada, okno, testu_v_rodine = m, se, prah_bez_korekce = kvantil(alfa) * se,
         prah_holm_1 = krit * se, sila_3pct = s(0.03),
         efekt_sila80 = uniroot(\(e) s(e) - 0.8, c(0, 2))$root)
}
sila_ols <- expand_grid(rada = c("CEZ", banky_vse, "LS"), okno = okna_rodin) |>
  pmap_dfr(function(rada, okno) {
    i <- match(okno, okna_car$okno)
    N <- okna_car$do[i] - okna_car$od[i] + 1            # počet dní okna podle 00_nastaveni.R
    sila("OLS (tržní model)", "všechny", rada, okno, summary(modely[[rada]])$sigma * sqrt(N + N^2 / L),
         kvantil = \(p) qt(1 - p / 2, L - 2),
         # posunuté t-rozdělení (necentrální)
         pst_nad = \(k, d) pt(k, L - 2, ncp = d, lower.tail = FALSE) + pt(-k, L - 2, ncp = d))
  })
sila_garch <- garch_testy |>
  filter(varianta == "GARCH-t, do dne před oknem", okno == "[0]", udalost %in% c("E1", "E2", "E3"),
         rada %in% c("CEZ", banky_vse, "LS"), !(rada == "LS" & udalost == "E3")) |>
  select(udalost, rada, okno, se) |>
  pmap_dfr(function(udalost, rada, okno, se) {
    nu <- garch_odhad$nu[garch_odhad$model == rada]; w <- sqrt((nu - 2) / nu)
    sila("GARCH-t, do dne před oknem", udalost, rada, okno, se, kvantil = \(p) qt(1 - p / 2, nu) * w,
         pst_nad = \(k, d) pt((k - d) / w, nu, lower.tail = FALSE) + pt((-k - d) / w, nu))
  })
sila_testu <- bind_rows(sila_ols, sila_garch)
write_csv(sila_testu, file.path(cesta_tabulky, "sila_testu.csv"))

# --- 4) Popisná statistika denních výnosů a likvidity (2021–2022) ---------------------------------------
# Souhrn za celé analyzované období (503 obchodních dnů PSE) pro kapitolu Data / přílohu:
# střední hodnota, sm. odchylka, extrémy, šikmost, špičatost (normální = 3), podíl nulových
# výnosů a medián denního obratu v mil. Kč (u jednotlivých akcií PSE z nulove_vynosy_souhrn.csv).
nulove <- read_csv(file.path(cesta_tabulky, "nulove_vynosy_souhrn.csv"), show_col_types = FALSE) |>
  transmute(rada = sub("\\..*$", "", ticker), obrat_median_mil)
rady_popis <- c("CEZ", "KOMB", "MONET", "BANKY", "LS", "ERBAG", "VIG", "TABAK", "STOXX", "PX")
popisna <- map_dfr(rady_popis, function(r) {
  x <- vynosy[[r]]
  m <- mean(x); m2 <- mean((x - m)^2)
  tibble(rada = r, n = length(x), prumer = m, sd = sd(x), min = min(x), max = max(x),
         sikmost = mean((x - m)^3) / m2^(3 / 2), spicatost = mean((x - m)^4) / m2^2,
         podil_nulovych = mean(x == 0))
}) |>
  left_join(nulove, by = "rada")
write_csv(popisna, file.path(cesta_tabulky, "popisna_statistika.csv"))

# --- 5) Denní podmíněná volatilita GARCH-t v čase (pro graf v 07_vystupy.R) -----------------------------
# Rekonstrukce jednodenní předpovědi volatility sqrt(h_t) z parametrů v robustnost_garch_odhad.csv
# (stejná rekurze jako v 06_robustnost.R) a kontrola shody s sigma_predpoved ve dnech událostí.
dny_filtr <- kalendar[kalendar >= min(dny_odhadu)]
Rm_filtr  <- vynosy$STOXX[match(dny_filtr, kalendar)]
garch_vol <- map_dfr(c("CEZ", "BANKY", "LS"), function(r) {
  p   <- garch_odhad |> filter(model == r)
  rho <- if (is.na(p$rho)) 0 else p$rho
  u   <- vynosy[[r]][match(dny_filtr, kalendar)] - p$alfa - p$beta * Rm_filtr
  eps <- u - rho * lag(u, default = 0)
  h   <- numeric(length(u)); h[1] <- mean(eps[1:L]^2)
  for (t in 2:length(h)) h[t] <- p$omega + p$a * eps[t - 1]^2 + p$b * h[t - 1]
  tibble(datum = dny_filtr, rada = r, sigma_garch = sqrt(h), sigma_ols = summary(modely[[r]])$sigma,
         sigma_podlaha = sqrt(p$omega))
})
kontrola_vol <- garch_testy |>
  filter(varianta == "GARCH-t, do dne před oknem", okno == "[0]", rada %in% c("CEZ", "BANKY", "LS")) |>
  inner_join(garch_vol, by = c("rada", "t0" = "datum"))
stopifnot(nrow(kontrola_vol) > 0, max(abs(kontrola_vol$sigma_garch - kontrola_vol$sigma_predpoved)) < 1e-12)
write_csv(garch_vol, file.path(cesta_tabulky, "garch_volatilita_denni.csv"))

# --- Výpis do konzole -------------------------------------------------------------------------------------
options(width = 200)
tisk <- function(d) d |> mutate(across(where(is.numeric), \(x) round(x, 3))) |> as.data.frame() |> print(row.names = FALSE)
cat("\n=== Odhadovaná abnormální změna tržní kapitalizace (dMV_mld) a skutečná změna (mld. Kč) ===\n")
tisk(velikost |> select(udalost, okno, rada, datum_ceny, cena_pred, MV_pred_mld, CAR_OLS, zmena_pct, dMV_mld, dMV_skutecna_mld, zkresleno) |>
       mutate(CAR_OLS = 100 * CAR_OLS))
cat("\n=== Měnová citlivost: ČEZ [0] (CAR v %) ===\n"); tisk(mena |> mutate(CAR_OLS = 100 * CAR_OLS))
cat("\n=== Síla testu (prahy a efekty v %) ===\n")
tisk(sila_testu |> mutate(across(c(se, prah_bez_korekce, prah_holm_1, sila_3pct, efekt_sila80), \(x) 100 * x)))
