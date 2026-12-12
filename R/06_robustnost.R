# =============================================================================
# 06_robustnost.R
# Drží závěry z 05_testy.R i při jiném modelu normálních výnosů a jiné volatilitě?
#  1) Alternativní modely (OLS): nulová alfa, trh = PX, bankovní ETF, odhadovací okno
#     120 dní a rok 2021 (i s řadou STOXX_EXSA), Dimsonova úprava.
#     Příloha: tržně očištěný model (alfa = 0, beta = 1).
#  2) LS s AR(1) složkou ve střední hodnotě.
#  3) GARCH(1,1) s předpovědí podmíněného rozptylu dostupnou před událostí.
#  4) Placebo dny zvlášť z odhadovacího okna a z června–prosince 2022: kolik % běžných
#     dnů jednotlivé testy označí za významné (správně má být 5 %).
# Rodiny testů a Holmova korekce jsou stejné jako v 05 (definice v 00), korekce se počítá
# v každé variantě zvlášť. Placebo firmy (VIG, TABAK) a banky u E0a a E0b = kontrolní rodina.
# Výstupy: output/tables/robustnost_*.csv, priloha_trzne_ocisteny_model.csv,
#          output/figures/robustnost_cez.png
# =============================================================================

source("R/00_nastaveni.R")
source("R/funkce.R")
suppressPackageStartupMessages(library(rugarch))

vynosy     <- nacti_vynosy()
kalendar   <- vynosy$datum
dny_odhadu <- okno_odhadu(vynosy)
modely     <- readRDS(file.path(cesta_clean, "trzni_model_hlavni.rds"))
zkontroluj_modely(modely, vynosy, dny_odhadu)
rady       <- names(modely)
testy05    <- read_csv(file.path(cesta_tabulky, "testy_car.csv"), show_col_types = FALSE)

dny_udalosti <- sort(unique(do.call(c, map(udalosti$t0, dny_okna, od = -5, do = 5, kalendar = kalendar))))

# Co se testuje: řada × událost × okno, s rodinou a příznakem zkreslení z 05.
# [−1,+1] je doplňkové (čistý efekt E1 včetně úniku).
ulohy <- testy05 |>
  filter(okno %in% c("[0]", "[0,+1]", "[-1,+1]"), !str_starts(udalost, "E4")) |>
  select(rada, udalost, t0, smer, okno, od, do, rodina, zkresleno)

# Holmova korekce v rámci rodiny a závěr pro H1 (stejná pravidla jako v 05). Sloupec p_SQ
# je nepovinný: u GARCH se SQ test nepočítá.
pridej_holm <- function(d) {
  if (!"p_SQ" %in% names(d)) d$p_SQ <- NA_real_
  d |>
    group_by(varianta, rodina) |>
    mutate(p_holm = if (first(rodina) == "doplňkové") NA_real_ else p.adjust(p, method = "holm")) |>
    ungroup() |>
    mutate(vyznamne     = coalesce(p_holm, p) < alfa & (is.na(p_SQ) | p_SQ < alfa),
           podporuje_H1 = if_else(rodina == "H1", vyznamne & sign(CAR) == smer & !zkresleno, NA))
}

# --- 1) Alternativní modely normálních výnosů (OLS) ------------------------------------------
# Data pro jednu řadu a zvolený trh; Rm_1 = tržní výnos předchozího dne (STOXX zavírá
# později než PSE, zbytek jeho pohybu se do pražských cen promítne až další den),
# Rm_p1 = následujícího dne (jen v tabulce Dimsonových bet).
data_rady <- function(rada, trh) {
  vynosy |>
    transmute(datum, R = .data[[rada]], Rm = .data[[trh]], Rm_1 = lag(Rm), Rm_p1 = lead(Rm))
}

# Test CAR pro libovolný lineární model (zobecnění vzorce z 05):
#   CAR = Σ_τ (R_τ − x_τ'b),   Var(CAR) = σ²·N + x'·Var(b)·x,  kde x = Σ_τ x_τ.
# Pro tržní model je to přesně MacKinlayův vzorec z 05 (kontrola níže).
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

dny_2021 <- kalendar[kalendar >= odhad_rok2021[1] & kalendar <= odhad_rok2021[2]]
dny_120  <- okno_odhadu(vynosy, delka = odhad_delka_rob)
walk(list(dny_odhadu, dny_2021, dny_120), zkontroluj_prekryv, dny_udalosti = dny_udalosti)

banky_erste <- c(banky_vse, "ERBAG")
varianty <- list(
  list(nazev = "Hlavní (STOXX, 250 dní)", vzorec = R ~ Rm,        trh = "STOXX",      dny = dny_odhadu, rady = rady),
  list(nazev = "Nulová α",                vzorec = R ~ 0 + Rm,    trh = "STOXX",      dny = dny_odhadu, rady = rady),
  list(nazev = "Trh = PX",                vzorec = R ~ Rm,        trh = "PX",         dny = dny_odhadu, rady = rady),
  list(nazev = "Trh = bankovní ETF",      vzorec = R ~ Rm,        trh = "EXV1",       dny = dny_odhadu, rady = banky_erste),
  list(nazev = "Okno 120 dní",            vzorec = R ~ Rm,        trh = "STOXX",      dny = dny_120,    rady = rady),
  list(nazev = "Okno rok 2021",           vzorec = R ~ Rm,        trh = "STOXX",      dny = dny_2021,   rady = rady),
  list(nazev = "Okno rok 2021, STOXX_EXSA", vzorec = R ~ Rm,      trh = "STOXX_EXSA", dny = dny_2021,   rady = rady),
  list(nazev = "Dimson (R_m,t a R_m,t−1)", vzorec = R ~ Rm + Rm_1, trh = "STOXX",     dny = dny_odhadu, rady = rady)
)

rob_modely <- list(); rob_car <- list()
for (v in varianty) for (r in v$rady) {
  d   <- data_rady(r, v$trh)
  d_o <- d |> filter(datum %in% v$dny) |> drop_na(all_of(all.vars(v$vzorec)))
  m   <- lm(v$vzorec, data = d_o)
  k   <- coef(m)
  rob_modely[[length(rob_modely) + 1]] <- tibble(
    varianta = v$nazev, rada = r,
    alfa = if ("(Intercept)" %in% names(k)) k[["(Intercept)"]] else 0,
    beta = k[["Rm"]], beta_lag = if ("Rm_1" %in% names(k)) k[["Rm_1"]] else NA_real_,
    r2 = if ("(Intercept)" %in% names(k)) summary(m)$r.squared else NA_real_,  # bez konstanty R² nesrovnatelné
    sigma = summary(m)$sigma, n = nobs(m), okno_od = min(d_o$datum), okno_do = max(d_o$datum))
  rob_car[[length(rob_car) + 1]] <- ulohy |> filter(rada == r) |>
    mutate(pmap_dfr(list(t0, od, do, smer), \(t0, od, do, smer)
      test_ols(m, d, dny_okna(t0, od, do, kalendar), d_o$datum, smer)),
      varianta = v$nazev, .before = 1)
}
rob_modely <- bind_rows(rob_modely)
rob_car    <- bind_rows(rob_car) |> pridej_holm()
write_csv(rob_modely, file.path(cesta_tabulky, "robustnost_modely.csv"))

# Kontrola: hlavní varianta musí dát přesně výsledky z 05
kontrola <- rob_car |> filter(varianta == varianty[[1]]$nazev) |>
  inner_join(testy05, by = c("rada", "udalost", "okno"), suffix = c("", "_05"))
stopifnot(nrow(kontrola) == nrow(ulohy), max(abs(kontrola$CAR - kontrola$CAR_05)) < 1e-10,
          max(abs(kontrola$se - kontrola$se_05)) < 1e-10, max(abs(kontrola$p_SQ - kontrola$p_SQ_05)) < 1e-10,
          max(abs(kontrola$p_holm - kontrola$p_t_holm), na.rm = TRUE) < 1e-10)

# Dimsonovy bety: zpožděný (t−1) i předstihový (t+1) člen. Nesynchronní obchodování by se
# projevilo významnou zpožděnou betou a součtem bet výrazně vyšším než beta z hlavního modelu.
dimson <- map_dfr(rady, function(r) {
  m <- lm(R ~ Rm_1 + Rm + Rm_p1, data = data_rady(r, "STOXX") |> filter(datum %in% dny_odhadu))
  k <- summary(m)$coefficients
  w <- c(0, 1, 1, 1)
  tibble(rada = r, beta_hlavni = coef(modely[[r]])[["Rm"]],
         beta_lag = k["Rm_1", 1], p_lag = k["Rm_1", 4], beta_0 = k["Rm", 1],
         beta_lead = k["Rm_p1", 1], p_lead = k["Rm_p1", 4],
         beta_soucet = sum(w * coef(m)), se_soucet = sqrt(as.numeric(t(w) %*% vcov(m) %*% w)))
})
write_csv(dimson, file.path(cesta_tabulky, "robustnost_dimson.csv"))

# Příloha: tržně očištěný model AR = R − R_m (alfa = 0, beta = 1). Nic se neodhaduje, takže
# Var(CAR) = N·σ², σ² = průměr AR² v odhadovacím okně. U LS se trh odečte z obou stran:
# (CEZ − R_m) − (BANKY − R_m) = LS, proto AR_LS = R_LS.
priloha <- map_dfr(rady, function(r) {
  d   <- data_rady(r, "STOXX") |> mutate(AR = if (r == "LS") R else R - Rm)
  ar0 <- d$AR[match(dny_odhadu, d$datum)]
  ulohy |> filter(rada == r) |>
    mutate(pmap_dfr(list(t0, od, do, smer), function(t0, od, do, smer) {
      x  <- d$AR[match(dny_okna(t0, od, do, kalendar), d$datum)]
      se <- sqrt(length(x) * mean(ar0^2))
      tibble(CAR = sum(x), se, t = CAR / se, p = p_obou(t, length(ar0)),
             p_SQ = sq_test(soucty_n_dni(ar0, dny_odhadu, length(x), kalendar), sum(x), smer)$p_SQ)
    }), varianta = "Příloha: tržně očištěný (β = 1)", .before = 1)
}) |> pridej_holm()
write_csv(priloha, file.path(cesta_tabulky, "priloha_trzne_ocisteny_model.csv"))

# --- 2) a 3) AR(1) a GARCH(1,1): model --------------------------------------------------------------
#   R_t = α + β·R_mt + u_t,   u_t = ρ·u_{t−1} + ε_t  (ρ jen u LS, jinde 0),
#   h_t = ω + a·ε²_{t−1} + b·h_{t−1}                 (podmíněný rozptyl ε_t)
# Parametry se odhadnou JEN na odhadovacím okně (rugarch). Rozptyl pak aktualizujeme ručně
# podle rovnice výše den po dni skutečnými výnosy až do dne T před událostí a odtud
# předpovídáme: h_{T+1} podle rovnice, dál h_{T+k} = ω + (a + b)·h_{T+k−1}.
# Model s konstantním rozptylem (AR(1) bez GARCH) je zvláštní případ a = b = 0, ω = σ².
# Rm = NULL: odhad jen pro rozptyl (střední hodnota 0), použije se na hotové AR.
odhadni_garch <- function(R, Rm = NULL, ar1 = FALSE, rozdeleni = garch_rozdeleni) {
  spec <- ugarchspec(
    variance.model = list(model = "sGARCH", garchOrder = c(1, 1)),
    mean.model     = list(armaOrder = c(as.integer(ar1), 0), include.mean = !is.null(Rm),
                          external.regressors = if (!is.null(Rm)) matrix(Rm)),
    distribution.model = rozdeleni)
  # odhad z více startovacích bodů; neúspěšné starty se vynechají, vezme se nejlepší
  fity <- map(garch_starty, function(s) {
    setstart(spec) <- list(alpha1 = s[1], beta1 = s[2], omega = var(R) * (1 - sum(s)))
    tryCatch(suppressWarnings(ugarchfit(spec, R, solver = "solnp")), error = \(e) NULL)
  }) |> keep(\(f) !is.null(f) && convergence(f) == 0)
  if (length(fity) == 0) stop("GARCH nekonverguje z žádného startovacího bodu.")
  fity[[which.max(map_dbl(fity, likelihood))]]
}
parametry <- function(f) {
  k <- coef(f)
  list(alfa = k[["mu"]], beta = k[["mxreg1"]], rho = if ("ar1" %in% names(k)) k[["ar1"]] else 0,
       omega = k[["omega"]], a = k[["alpha1"]], b = k[["beta1"]],
       nu = if ("shape" %in% names(k)) k[["shape"]] else Inf)   # Inf = normální rozdělení
}

# u, ε a h pro všechny dny od začátku odhadovacího okna do konce roku 2022. h[t] je
# předpověď rozptylu pro den t ze dne t − 1. Počáteční h = průměr ε² v odhadovacím okně.
dny_filtr <- kalendar[kalendar >= min(dny_odhadu)]
Rm_filtr  <- vynosy$STOXX[match(dny_filtr, kalendar)]
L         <- length(dny_odhadu)
filtruj <- function(R, par) {
  u   <- R - par$alfa - par$beta * Rm_filtr
  eps <- u - par$rho * lag(u, default = 0)
  h   <- numeric(length(u)); h[1] <- mean(eps[1:L]^2)
  for (t in 2:length(h)) h[t] <- par$omega + par$a * eps[t - 1]^2 + par$b * h[t - 1]
  list(u = u, eps = eps, h = h)
}

# Test CAR v okně `dny` s informacemi do dne `info` (poslední den, který model zná).
# k = 1, 2, … je pořadí dne za dnem T = info.
#   očekávaný výnos:  α + β·R_m + ρ^k·u_T   (AR(1) složka doznívá)
#   Var(CAR) = Σ_j (váha_j)²·h_{T+j}, kde váha_j = Σ ρ^(k−j) přes dny okna k ≥ j
#              (chyba ze dne j se přes AR(1) přenáší do dalších dnů; pro ρ = 0 je váha 1)
#              + nepřesnost odhadu α a β převzatá z OLS (malá)
# p-hodnota: standardizované t-rozdělení s ν stupni volnosti; pro víc dní je to mírně
# přísná aproximace (součet má lehčí chvosty než jeden den).
test_garch <- function(fi, par, dny, info, model_ols) {
  T_  <- match(info, dny_filtr); poz <- match(dny, dny_filtr); k <- poz - T_
  stopifnot(min(k) >= 1)
  K  <- max(k); h <- numeric(K)
  h[1] <- par$omega + par$a * fi$eps[T_]^2 + par$b * fi$h[T_]
  if (K > 1) for (j in 2:K) h[j] <- par$omega + (par$a + par$b) * h[j - 1]
  vaha <- map_dbl(1:K, \(j) sum(par$rho^(k[k >= j] - j)))
  x    <- c(length(dny), sum(Rm_filtr[poz]))
  CAR  <- sum(fi$u[poz] - par$rho^k * fi$u[T_])
  se   <- sqrt(sum(vaha^2 * h) + as.numeric(t(x) %*% vcov(model_ols) %*% x))
  z    <- CAR / se
  p    <- if (is.finite(par$nu)) 2 * pt(-abs(z) * sqrt(par$nu / (par$nu - 2)), par$nu) else 2 * pnorm(-abs(z))
  tibble(CAR, se, t = z, p, sigma_predpoved = sqrt(mean(h[k])))
}

# Odhady: GARCH(1,1) pro všechny řady (t-rozdělení a pro kontrolu normální), u LS navíc s AR(1)
odhad_dat <- vynosy[match(dny_odhadu, kalendar), ]
garch_modely <- c(
  set_names(rady) |> map(\(r) list(rada = r, ar1 = FALSE, rozdeleni = garch_rozdeleni)),
  list(LS_AR1 = list(rada = "LS", ar1 = TRUE, rozdeleni = garch_rozdeleni)),
  set_names(rady, paste0(rady, "_norm")) |> map(\(r) list(rada = r, ar1 = FALSE, rozdeleni = "norm")))
garch_modely <- imap(garch_modely, function(g, nazev) {
  f   <- odhadni_garch(odhad_dat[[g$rada]], odhad_dat$STOXX, g$ar1, g$rozdeleni)
  par <- parametry(f)
  fi  <- filtruj(vynosy[[g$rada]][match(dny_filtr, kalendar)], par)
  # kontrola ruční rekurze proti rugarch (první dny vynechány: jiná inicializace AR(1))
  rozdil <- max(abs(sqrt(fi$h[21:L]) - as.numeric(sigma(f))[21:L]))
  if (rozdil > 1e-4) stop("Ruční GARCH rekurze nesedí s rugarch (", nazev, "): ", rozdil)
  c(g, list(fit = f, par = par, fi = fi))
})

garch_odhad <- imap_dfr(garch_modely, function(g, nazev) {
  z <- g$fi$eps[1:L] / sqrt(g$fi$h[1:L]); p <- g$par
  tibble(model = nazev, rada = g$rada, rozdeleni = g$rozdeleni, rho = if (g$ar1) p$rho else NA_real_,
         p_rho = if (g$ar1) g$fit@fit$robust.matcoef["ar1", 4] else NA_real_,
         alfa = p$alfa, beta = p$beta, omega = p$omega, a = p$a, b = p$b, perzistence = p$a + p$b, nu = p$nu,
         sigma_dlouhodoba = sqrt(p$omega / (1 - p$a - p$b)),
         # H0: standardizovaná rezidua (resp. jejich čtverce) bez autokorelace -> model stačí
         p_LB_z  = Box.test(z, 10, "Ljung-Box")$p.value,
         p_LB_z2 = Box.test(z^2, 10, "Ljung-Box")$p.value,
         log_verohodnost = likelihood(g$fit), BIC = infocriteria(g$fit)[2],
         # b ≈ 0: rozptyl závisí jen na včerejším šoku, tj. fakticky ARCH(1)
         poznamka = case_when(p$a + p$b > 0.99 ~ "perzistence téměř 1",
                              p$a < 0.01       ~ "rozptyl nereaguje na šoky",
                              p$b < 0.01       ~ "b ≈ 0, fakticky ARCH(1)", TRUE ~ ""))
})
write_csv(garch_odhad, file.path(cesta_tabulky, "robustnost_garch_odhad.csv"))

# --- 2) LS: AR(1) s konstantním rozptylem (maximální věrohodnost, arima) ----------------------------
ar1 <- arima(odhad_dat$LS, order = c(1, 0, 0), xreg = cbind(Rm = odhad_dat$STOXX))
par_ar1 <- list(alfa = coef(ar1)[["intercept"]], beta = coef(ar1)[["Rm"]], rho = coef(ar1)[["ar1"]],
                omega = ar1$sigma2, a = 0, b = 0, nu = Inf)
ls_ar1 <- tibble(
  model = c("OLS", "AR(1), konstantní rozptyl", "GARCH(1,1)", "AR(1) + GARCH(1,1)"),
  rho   = c(NA, par_ar1$rho, NA, garch_modely$LS_AR1$par$rho),
  p_rho = c(NA, 2 * pnorm(-abs(coef(ar1)[["ar1"]] / sqrt(ar1$var.coef["ar1", "ar1"]))), NA,
            garch_odhad$p_rho[garch_odhad$model == "LS_AR1"]),
  p_LB1_rezidua = map_dbl(list(residuals(modely$LS), residuals(ar1),
      garch_modely$LS$fi$eps[1:L] / sqrt(garch_modely$LS$fi$h[1:L]),
      garch_modely$LS_AR1$fi$eps[1:L] / sqrt(garch_modely$LS_AR1$fi$h[1:L])),
    \(e) Box.test(e, 1, "Ljung-Box")$p.value))
write_csv(ls_ar1, file.path(cesta_tabulky, "robustnost_ls_ar1.csv"))

# --- 3) Testy ---------------------------------------------------------------------------------------
# Varianty podle toho, co model ví před událostí a jaké má rozdělení:
#   hlavní:  parametry z odhadovacího okna, rozptyl aktualizovaný do dne před testovaným oknem
#   t = −6:  totéž, ale informace jen do dne před celým oknem [−5,+5]
#   normální: jako hlavní a t = −6, ale s normálním rozdělením (citlivost na těžké chvosty)
#   průběžně: i parametry rozptylu znovu odhadnuté do dne před testovaným oknem (na AR
#            z hlavního tržního modelu; zachytí trvalý nárůst volatility v roce 2022)
den_info <- function(t0, posun) kalendar[match(t0, kalendar) + posun]
garch_test_rada <- function(g, varianta, info_posun) {
  ulohy |> filter(rada == g$rada) |>
    mutate(pmap_dfr(list(t0, od, do), \(t0, od, do)
      test_garch(g$fi, g$par, dny_okna(t0, od, do, kalendar),
                 den_info(t0, if (is.null(info_posun)) od - 1 else info_posun), modely[[g$rada]])),
      varianta = varianta, .before = 1)
}
prubezny <- function(r) {
  # AR z hlavního modelu: alfa a beta z OLS, GARCH se odhaduje jen pro rozptyl
  ar_vse <- vynosy[[r]] - coef(modely[[r]])[[1]] - coef(modely[[r]])[["Rm"]] * vynosy$STOXX
  ul   <- ulohy |> filter(rada == r) |> mutate(info = map2_vec(t0, od, \(d, o) den_info(d, o - 1)))
  fity <- set_names(as.character(unique(ul$info))) |> map(function(i) {
    k <- coef(odhadni_garch(ar_vse[kalendar >= min(dny_odhadu) & kalendar <= as.Date(i)]))
    list(alfa = coef(modely[[r]])[[1]], beta = coef(modely[[r]])[["Rm"]], rho = 0, omega = k[["omega"]],
         a = k[["alpha1"]], b = k[["beta1"]], nu = k[["shape"]])
  })
  ul |> mutate(pmap_dfr(list(t0, od, do, info), function(t0, od, do, info) {
    par <- fity[[as.character(info)]]
    test_garch(filtruj(vynosy[[r]][match(dny_filtr, kalendar)], par), par,
               dny_okna(t0, od, do, kalendar), info, modely[[r]])
  }), varianta = "GARCH, průběžný odhad", .before = 1) |> select(-info)
}

garch_car <- bind_rows(
  map_dfr(garch_modely[rady], garch_test_rada, varianta = "GARCH(1,1)", info_posun = NULL),
  map_dfr(garch_modely[rady], garch_test_rada, varianta = "GARCH, informace do t = −6", info_posun = garch_info_daleko),
  map_dfr(rady, prubezny),
  map_dfr(garch_modely[paste0(rady, "_norm")], garch_test_rada, varianta = "GARCH, normální rozdělení", info_posun = NULL),
  map_dfr(garch_modely[paste0(rady, "_norm")], garch_test_rada, varianta = "GARCH, normální, informace do t = −6",
          info_posun = garch_info_daleko)
) |> pridej_holm()
write_csv(garch_car, file.path(cesta_tabulky, "robustnost_garch_testy.csv"))

# H2: LS ve všech variantách včetně AR(1) (Holm v rodině H2 = 4 testy)
fi_ar1 <- filtruj(vynosy$LS[match(dny_filtr, kalendar)], par_ar1)
ls_testy <- bind_rows(
  garch_test_rada(list(rada = "LS", fi = fi_ar1, par = par_ar1), "AR(1), konstantní rozptyl", NULL),
  garch_test_rada(garch_modely$LS_AR1, "AR(1) + GARCH(1,1)", NULL),
  garch_test_rada(garch_modely$LS_AR1, "AR(1) + GARCH, informace do t = −6", garch_info_daleko)
) |> pridej_holm()

# --- Souhrn všech variant ------------------------------------------------------------------------------
ex_ante <- testy05 |>
  semi_join(ulohy, by = c("rada", "udalost", "okno")) |>
  transmute(varianta = "Volatilita ex ante (05)", rada, udalost, t0, smer, okno, od, do, rodina, zkresleno,
            CAR, se = CAR / t_vol_ex_ante, t = t_vol_ex_ante, p = p_t_vol_ex_ante, p_SQ, ex_ante_spolehlive) |>
  pridej_holm() |>
  # jako v 05: volatilita odhadnutá z méně než 20 dní (E0a) se jako podpora H1 nepočítá
  mutate(podporuje_H1 = podporuje_H1 & ex_ante_spolehlive)
vse <- bind_rows(rob_car, ex_ante, garch_car, ls_testy, priloha) |>
  mutate(varianta = fct_inorder(varianta))
write_csv(vse, file.path(cesta_tabulky, "robustnost_car.csv"))

souhrn <- vse |>
  group_by(varianta) |>
  summarise(
    testu_H1      = sum(rodina == "H1"),
    ktere         = paste(paste(rada, udalost, okno)[which(podporuje_H1)], collapse = "; "),
    podporuje_H1  = sum(podporuje_H1, na.rm = TRUE),
    H2_E1_den0    = p_holm[rodina == "H2" & udalost == "E1" & okno == "[0]"][1],
    H2_E1_den0_1  = p_holm[rodina == "H2" & udalost == "E1" & okno == "[0,+1]"][1],
    H2_E2_min_p   = suppressWarnings(min(p_holm[rodina == "H2" & udalost == "E2"])),
    kontrolnich   = sum(rodina == "kontrolní"),
    kontrolni_p05 = sum(rodina == "kontrolní" & p < alfa),
    kontrolni_holm = sum(rodina == "kontrolní" & p_holm < alfa), .groups = "drop") |>
  mutate(H2_E2_min_p = if_else(is.finite(H2_E2_min_p), H2_E2_min_p, NA_real_))
write_csv(souhrn, file.path(cesta_tabulky, "robustnost_souhrn.csv"))

# ČEZ po variantách (CAR v % a p po Holmově korekci) – tabulka do práce
cez <- vse |>
  filter(rada == "CEZ", rodina == "H1", udalost %in% c("E0a", "E0b", "E1", "E2")) |>
  transmute(varianta, sloupec = paste(udalost, okno), hodnota = sprintf("%.1f (%.3f)", 100 * CAR, p_holm)) |>
  pivot_wider(names_from = sloupec, values_from = hodnota)
write_csv(cez, file.path(cesta_tabulky, "robustnost_prehled_cez.csv"))

# --- 4) Placebo dny ----------------------------------------------------------------------------------------
# Místo 100 náhodných dnů používáme VŠECHNY dostupné běžné dny (výsledek nezávisí na
# losování): 250 dnů odhadovacího okna a dny červen–prosinec 2022 mimo okna událostí.
#   odhadovací okno: testovaný den se z odhadu vynechá (jinak by „trénoval“ vlastní model)
#   červen–prosinec 2022: model z celého odhadovacího okna, stejně jako u skutečných událostí
# Testy: hlavní t-test, SQ test, volatilita ex ante (jen 2022 a jen dny, před kterými je
# aspoň 20 běžných dnů) a GARCH (v odhadovacím okně jsou parametry GARCH odhadnuté i na
# testovaných dnech -> tam jen orientačně).
dny_mimo <- kalendar[kalendar >= volatilita_od & !kalendar %in% dny_udalosti]
placebo_test <- function(r, dny_zdroj, obdobi, N) {
  d <- data_rady(r, "STOXX")
  zacatky <- dny_zdroj[map_lgl(dny_zdroj, \(x) match(x, kalendar) + N - 1 <= length(kalendar) &&
                                 all(dny_okna(x, 0, N - 1, kalendar) %in% dny_zdroj))]
  zacatky <- zacatky[zacatky > min(dny_odhadu)]          # GARCH potřebuje aspoň jeden den předtím
  map_dfr(zacatky, function(den) {
    dny  <- dny_okna(den, 0, N - 1, kalendar)
    dny_m <- dny_odhadu[!dny_odhadu %in% dny]
    m    <- if (obdobi == "odhadovací okno") lm(R ~ Rm, data = d[d$datum %in% dny_m, ]) else modely[[r]]
    o    <- test_ols(m, d, dny, if (obdobi == "odhadovací okno") dny_m else dny_odhadu)
    g    <- test_garch(garch_modely[[r]]$fi, garch_modely[[r]]$par, dny, kalendar[match(den, kalendar) - 1], modely[[r]])
    pred <- dny_mimo[dny_mimo < den]
    p_ea <- NA_real_
    if (obdobi != "odhadovací okno" && length(pred) >= min_dni_ex_ante) {
      b  <- coef(modely[[r]]); ar_pred <- with(d[match(pred, d$datum), ], R - b[[1]] - b[[2]] * Rm)
      p_ea <- p_obou(o$t * summary(m)$sigma / sd(ar_pred), length(pred) - 1)
    }
    tibble(rada = r, obdobi, dni = N, den, CAR = o$CAR, `t-test` = o$p, `SQ test` = o$p_SQ,
           `t-test, volatilita ex ante` = p_ea, `GARCH(1,1)` = g$p)
  })
}
placebo_dny <- expand_grid(r = rady, N = 1:2) |>
  pmap_dfr(\(r, N) bind_rows(placebo_test(r, dny_odhadu, "odhadovací okno", N),
                             placebo_test(r, dny_mimo, "červen–prosinec 2022", N)))
write_csv(placebo_dny, file.path(cesta_tabulky, "robustnost_placebo_dny_detail.csv"))

placebo_souhrn <- placebo_dny |>
  pivot_longer(`t-test`:`GARCH(1,1)`, names_to = "test", values_to = "p") |>
  filter(!is.na(p)) |>
  group_by(rada, obdobi, dni, test) |>
  summarise(n = n(), zamitnuto = sum(p < alfa), podil = mean(p < alfa),
            # 95% interval podílu (binomické rozdělení); obsahuje-li 5 %, test je v pořádku.
            # U dvoudenních oken se okna překrývají -> interval je jen orientační.
            ci_dolni = binom.test(zamitnuto, n)$conf.int[1],
            ci_horni = binom.test(zamitnuto, n)$conf.int[2], .groups = "drop") |>
  mutate(v_poradku = ci_dolni <= alfa & ci_horni >= alfa) |>
  arrange(dni, match(rada, rady), obdobi, test)
write_csv(placebo_souhrn, file.path(cesta_tabulky, "robustnost_placebo_dny.csv"))

# --- Graf: ČEZ, CAR s 95% intervalem podle variant -------------------------------------------------------------
graf_data <- vse |>
  filter(rada == "CEZ", rodina == "H1", udalost %in% c("E0a", "E0b", "E1", "E2"),
         !str_detect(varianta, "Příloha|EXSA|normální")) |>
  mutate(varianta = fct_rev(fct_drop(varianta)),
         varianta = fct_relabel(varianta, \(x) str_replace(x, fixed("Dimson (R_m,t a R_m,t−1)"), "Dimsonova úprava")),
         okno     = factor(okno, levels = okna_rodin),
         zaver    = factor(if_else(p_holm < alfa, "ano", "ne"), levels = c("ano", "ne")))
graf <- graf_data |>
  ggplot(aes(CAR, varianta, shape = zaver)) +
  geom_vline(xintercept = 0, colour = "grey60", linewidth = 0.3) +
  geom_linerange(aes(xmin = CAR - 1.96 * se, xmax = CAR + 1.96 * se), colour = "#257de0", linewidth = 0.5) +
  geom_point(colour = "#257de0", fill = "white", size = 1.9, stroke = 0.8) +
  facet_grid(okno ~ udalost) +
  scale_shape_manual(values = c(ano = 16, ne = 21), name = "Významné na 5 % po Holmově korekci:") +
  scale_x_continuous(breaks = c(-0.2, -0.1, 0), minor_breaks = NULL,
                     labels = scales::label_number(scale = 100, suffix = " %", style_negative = "minus")) +
  labs(x = "CAR ČEZ; úsečka = ±1,96 směrodatné chyby (bez korekce na počet testů)", y = NULL) +
  theme_minimal(base_size = 9) +
  theme(panel.grid.major.y = element_blank(),
        strip.text = element_text(face = "bold"), strip.text.y = element_text(angle = 0),
        legend.position = "top", panel.spacing.x = unit(0.5, "cm"), panel.spacing.y = unit(0.5, "cm"),
        plot.background = element_rect(fill = "white", colour = NA))
ggsave(file.path(cesta_grafy, "robustnost_cez.png"), graf, width = 18, height = 13, units = "cm", dpi = 300)

# --- Výpis do konzole ---------------------------------------------------------------------------------------------
options(width = 230)
tisk <- function(d) d |> mutate(across(where(is.numeric), \(x) round(x, 3))) |> as.data.frame() |> print(row.names = FALSE)
cat("\n=== Souhrn variant ===\n"); tisk(souhrn)
cat("\n=== ČEZ: CAR v % (p po Holmovi) ===\n"); tisk(cez)
cat("\n=== LS (H2): varianty ===\n")
tisk(vse |> filter(rada == "LS", rodina == "H2") |> transmute(varianta, udalost, okno, CAR = 100 * CAR, t, p, p_holm) |>
       filter(udalost == "E1"))
cat("\n=== Banky v rodině H1 s p < 0,05 bez korekce ===\n")
tisk(vse |> filter(rodina == "H1", rada != "CEZ", p < alfa) |> transmute(varianta, rada, udalost, okno, CAR = 100 * CAR, p, p_holm, zkresleno))
cat("\n=== Modely ===\n"); tisk(rob_modely |> filter(rada %in% c("CEZ", "KOMB", "MONET", "BANKY", "LS")) |> mutate(alfa = 100 * alfa, sigma = 100 * sigma))
cat("\n=== Dimsonovy bety ===\n"); tisk(dimson)
cat("\n=== GARCH: odhady ===\n"); tisk(garch_odhad |> mutate(across(c(alfa, sigma_dlouhodoba), \(x) 100 * x), omega = omega * 1e4))
cat("\n=== LS: AR(1) ===\n"); tisk(ls_ar1)
cat("\n=== Předpověď volatility ČEZ a LS před událostí (% denně) ===\n")
tisk(garch_car |> filter(rada %in% c("CEZ", "LS"), okno == "[0]") |> transmute(rada, varianta, udalost, sigma = 100 * sigma_predpoved) |>
       pivot_wider(names_from = udalost, values_from = sigma))
cat("\n=== Placebo dny: podíl zamítnutí na 5 % ===\n")
tisk(placebo_souhrn |> transmute(dni, rada, obdobi, test, pct = sprintf("%.1f%s", 100 * podil, if_else(v_poradku, "", "*"))) |>
       pivot_wider(names_from = test, values_from = pct))
cat("* = 95% interval podílu neobsahuje 5 %\n")
