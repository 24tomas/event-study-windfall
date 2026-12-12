# =============================================================================
# 06_robustnost.R
# Drží závěry z 05_testy.R i při jiném modelu normálních výnosů a jiné volatilitě?
#  1) Alternativní modely (OLS): nulová alfa, trh = PX, bankovní ETF, odhadovací okno
#     120 dní a rok 2021 (i s řadou STOXX_EXSA), Dimsonova úprava.
#     Příloha: tržně očištěný model (alfa = 0, beta = 1).
#  2) LS s AR(1) složkou ve střední hodnotě.
#  3) GARCH(1,1) s předpovědí podmíněného rozptylu dostupnou před událostí.
#  4) Placebo dny zvlášť z odhadovacího okna a z června–prosince 2022 (dny mimo vybraná okna
#     událostí): kolik % z nich jednotlivé testy označí za významné (nominálně 5 %).
#
# HIERARCHIE INFERENCE (tabulka zavery_hypotez.csv):
#   rozhodující  GARCH(1,1) se Studentovými inovacemi, informace do dne před oknem (u LS
#                s AR(1)); [0] analyticky, [0,+1] simulací
#   plánovaná    klasický tržní model z 05: zůstává zdrojem ekonomické velikosti AR/CAR
#   kontroly     SQ test, volatilita ex ante a ex post, ostatní varianty v tomto skriptu
# GARCH byl na rozhodující úroveň povýšen až PO diagnostice a placebo analýze (hlavní t-test
# v roce 2022 zamítá příliš často), ne předem. Holmova korekce v rámci jednoho modelu
# nechrání před výběrem mezi modely -> uvádět všechny varianty.
#
# Rodiny testů jsou stejné jako v 05 (definice v 00) a Holmova korekce se počítá v každé
# variantě zvlášť. Výjimka: bankovní ETF se počítá jen pro banky a Erste, takže jeho rodina
# H1 má 30 testů místo 40 a kontrolní 12 místo 40 -> korekce je mírnější a p-hodnoty po
# korekci nejsou s ostatními variantami přímo srovnatelné. Placebo firmy (VIG, TABAK) a banky
# u E0a a E0b = kontrolní rodina.
# Výstupy: output/tables/zavery_hypotez.csv, robustnost_*.csv, priloha_trzne_ocisteny_model.csv,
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
# [−1,0] a [−1,+1] jsou doplňkové (u E1 kumulovaná reakce včetně úniku).
ulohy <- testy05 |>
  filter(okno %in% c("[0]", "[0,+1]", "[-1,0]", "[-1,+1]"), !str_starts(udalost, "E4")) |>
  select(rada, udalost, t0, smer, okno, od, do, rodina, zkresleno)

# Holmova korekce v rámci rodiny a závěr pro H1 (stejná pravidla jako v 05). Sloupec p_SQ
# je nepovinný: u GARCH se SQ test nepočítá.
pridej_holm <- function(d) {
  if (!"p_SQ" %in% names(d)) d$p_SQ <- NA_real_
  d |>
    group_by(varianta, rodina) |>
    mutate(p_holm = if (first(rodina) %in% c("doplňkové", "exploratorní")) NA_real_ else p.adjust(p, method = "holm")) |>
    ungroup() |>
    mutate(vyznamne     = coalesce(p_holm, p) < alfa & (is.na(p_SQ) | p_SQ < alfa),
           podporuje_H1 = if_else(rodina == "H1", vyznamne & sign(CAR) == smer & !zkresleno, NA))
}

# --- 1) Alternativní modely normálních výnosů (OLS) ------------------------------------------
# data_rady() a test_ols() jsou ve funkce.R (sdílí je i 06a)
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
#   ε_t = sqrt(h_t)·z_t,      z_t ~ Studentovo t s ν stupni volnosti, rozptyl 1
#   h_t = ω + a·ε²_{t−1} + b·h_{t−1}                 (podmíněný rozptyl ε_t)
# Parametry se odhadnou JEN na odhadovacím okně (rugarch). Rozptyl pak aktualizujeme ručně
# podle rovnice výše den po dni skutečnými výnosy až do dne T před událostí a odtud
# předpovídáme. U LS je hlavní model s AR(1), protože OLS rezidua LS jsou autokorelovaná.
# Model s konstantním rozptylem (AR(1) bez GARCH) je zvláštní případ a = b = 0, ω = σ².
#
# Vrací nejlepší odhad a diagnostiku startů. Rm = NULL: odhad jen pro rozptyl (střední
# hodnota 0, u LS s AR(1)), použije se na hotové AR. rad = c(1, 0) je omezený ARCH(1).
odhadni_garch <- function(R, Rm = NULL, ar1 = FALSE, rozdeleni = garch_rozdeleni, rad = c(1, 1)) {
  spec <- ugarchspec(
    variance.model = list(model = "sGARCH", garchOrder = rad),
    mean.model     = list(armaOrder = c(as.integer(ar1), 0), include.mean = !is.null(Rm),
                          external.regressors = if (!is.null(Rm)) matrix(Rm)),
    distribution.model = rozdeleni)
  # odhad z více startovacích bodů; neúspěšné starty se vynechají, vezme se nejlepší
  fity <- map(garch_starty, function(s) {
    if (rad[2] == 0) s[2] <- 0
    start <- list(alpha1 = s[1], beta1 = s[2], omega = var(R) * (1 - sum(s)))
    setstart(spec) <- if (rad[2] == 0) start[c("alpha1", "omega")] else start
    tryCatch(suppressWarnings(ugarchfit(spec, R, solver = "solnp")), error = \(e) NULL)
  }) |> keep(\(f) !is.null(f) && convergence(f) == 0)
  if (length(fity) == 0) stop("GARCH nekonverguje z žádného startovacího bodu.")
  ll <- map_dbl(fity, likelihood)
  f  <- fity[[which.max(ll)]]
  list(fit = f, diag = tibble(
    startu = length(garch_starty), startu_konvergovalo = length(fity),
    startu_v_maximu = sum(max(ll) - ll < 0.01),       # kolik startů došlo do nejlepšího řešení
    LL_max = max(ll), LL_rozdil_startu = max(ll) - min(ll),
    # číslo podmíněnosti Hessiánu z rugarch (vysoké nebo NaN = špatně určené parametry)
    condH = f@fit$condH))
}
parametry <- function(f, alfa = NULL, beta = NULL) {
  k <- coef(f); hodnota <- \(jmeno, jinak) if (jmeno %in% names(k)) k[[jmeno]] else jinak
  list(alfa = hodnota("mu", alfa), beta = hodnota("mxreg1", beta), rho = hodnota("ar1", 0),
       omega = k[["omega"]], a = k[["alpha1"]], b = hodnota("beta1", 0),
       nu = hodnota("shape", Inf))                    # Inf = normální rozdělení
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

# Náhodné inovace pro simulaci: matice trajektorie × den (rozptyl 1) a zvlášť normální
# veličina pro nepřesnost α a β. Seed se nastavuje při každém volání, takže výsledek
# nezávisí na pořadí výpočtů; testy téže řady sdílejí stejné náhodné tahy.
nahodne_inovace <- function(nu, K, n = garch_sim_n) {
  set.seed(garch_sim_seed)
  z <- if (is.finite(nu)) rt(n * K, nu) * sqrt((nu - 2) / nu) else rnorm(n * K)
  list(z = matrix(z, nrow = n), ols = rnorm(n))
}
# Simulované predikční rozdělení CAR za platné H0 (žádná reakce na událost). Každá
# trajektorie začíná předpovědí h1 pro den T + 1; v každém dni se vylosuje inovace, podle
# ní se aktualizuje rozptyl pro další den a u LS i AR(1) složka. Sčítají se dny okna `k`.
simuluj_car <- function(par, h1, k, inovace, var_ols) {
  h <- h1; u <- 0; car <- 0
  for (j in seq_len(max(k))) {
    eps <- sqrt(h) * inovace$z[, j]
    u   <- par$rho * u + eps                          # odchylka od očekávané cesty
    if (j %in% k) car <- car + u
    h   <- par$omega + par$a * eps^2 + par$b * h      # rozptyl dalšího dne
  }
  car + sqrt(var_ols) * inovace$ols
}

# Test CAR v okně `dny` s informacemi do dne `info` (poslední den, který model zná).
# k = 1, 2, … je pořadí dne za dnem T = info.
#   CAR = Σ (u_{T+k} − ρ^k·u_T)   (u LS se odečte doznívající AR(1) složka)
#   Var(CAR) = Σ_j (váha_j)²·h_{T+j} + x'·Var(α̂, β̂)·x
#     h_{T+j} = střední hodnota rozptylu: h_{T+1} z rovnice, dál ω + (a + b)·h_{T+j−1}
#     váha_j  = Σ ρ^(k−j) přes dny okna k ≥ j (bez AR(1) je 1, resp. 0 pro dny mimo okno)
#     Druhý člen je jen APROXIMACE nepřesnosti α a β: bere se z OLS, ne z GARCH odhadu.
#     Nejistota parametrů ω, a, b, ν (a ρ) se nezohledňuje -> omezení, p-hodnoty mohou
#     být o něco nižší, než by měly být.
#     V simulaci se člen přičítá jako normální šum, v analytickém vzorci jen zvětší
#     rozptyl t-rozdělení; p-hodnoty se tím liší nejvýš o tisíciny. s_ols = FALSE ho vynechá.
# p-hodnota (oboustranná):
#   analyticky  jen okno z jednoho dne s předpovědí z předchozího dne (k = 1): rozptyl je
#               známý a CAR/se má standardizované t-rozdělení (resp. normální);
#               u konstantního rozptylu a normálních chyb i pro víc dní
#   simulace    všechno ostatní. Rozptyl druhého a dalšího dne závisí na náhodné inovaci
#               dne předchozího, součet proto t-rozdělení nemá (má těžší chvosty).
test_garch <- function(fi, par, dny, info, model_ols, inovace = NULL, s_ols = TRUE) {
  T_  <- match(info, dny_filtr); poz <- match(dny, dny_filtr); k <- poz - T_
  stopifnot(length(info) == 1, min(k) >= 1)
  K  <- max(k); h <- numeric(K)
  h[1] <- par$omega + par$a * fi$eps[T_]^2 + par$b * fi$h[T_]
  if (K > 1) for (j in 2:K) h[j] <- par$omega + (par$a + par$b) * h[j - 1]
  vaha <- map_dbl(1:K, \(j) sum(par$rho^(k[k >= j] - j)))
  x    <- c(length(dny), sum(Rm_filtr[poz]))
  var_ols <- if (s_ols) as.numeric(t(x) %*% vcov(model_ols) %*% x) else 0
  CAR  <- sum(fi$u[poz] - par$rho^k * fi$u[T_])
  se   <- sqrt(sum(vaha^2 * h) + var_ols)
  z    <- CAR / se
  p_analyticky <- if (is.finite(par$nu)) 2 * pt(-abs(z) * sqrt(par$nu / (par$nu - 2)), par$nu) else 2 * pnorm(-abs(z))
  jde_analyticky <- identical(as.numeric(k), 1) || (par$a == 0 && par$b == 0 && is.infinite(par$nu))
  if (jde_analyticky && is.null(inovace)) {
    p <- p_analyticky; metoda <- "analyticky"; mc_se <- NA_real_
  } else {
    if (is.null(inovace)) stop("Pro vícedenní předpověď jsou potřeba simulované inovace.")
    n <- length(inovace$ols)
    p <- (sum(abs(simuluj_car(par, h[1], k, inovace, var_ols)) >= abs(CAR)) + 1) / (n + 1)
    metoda <- "simulace"; mc_se <- sqrt(p * (1 - p) / n)
  }
  tibble(CAR, se, t = z, p, p_metoda = metoda, p_mc_se = mc_se, p_aproximace = p_analyticky,
         sigma_predpoved = sqrt(mean(h[k])))
}
# Jednodenní okna z předchozího dne analyticky, ostatní simulací
test_garch_auto <- function(fi, par, dny, info, model_ols, inovace) {
  k <- match(dny, dny_filtr) - match(info, dny_filtr)
  jednodenni <- length(k) == 1 && k == 1
  konstantni <- par$a == 0 && par$b == 0 && is.infinite(par$nu)
  test_garch(fi, par, dny, info, model_ols, if (jednodenni || konstantni) NULL else inovace)
}

# Odhady. Hlavní sada: GARCH(1,1) se Studentovými inovacemi, u LS s AR(1). Kontroly:
# normální rozdělení, LS bez AR(1) a omezený ARCH(1) u řad, kde vychází b ≈ 0.
odhad_dat <- vynosy[match(dny_odhadu, kalendar), ]
ma_ar1    <- \(r) r == "LS"
garch_modely <- c(
  set_names(rady) |> map(\(r) list(rada = r, ar1 = ma_ar1(r), rozdeleni = garch_rozdeleni, rad = c(1, 1))),
  list(LS_bez_AR1 = list(rada = "LS", ar1 = FALSE, rozdeleni = garch_rozdeleni, rad = c(1, 1))),
  set_names(rady, paste0(rady, "_norm")) |> map(\(r) list(rada = r, ar1 = ma_ar1(r), rozdeleni = "norm", rad = c(1, 1))),
  set_names(banky_vse, paste0(banky_vse, "_ARCH1")) |>
    map(\(r) list(rada = r, ar1 = FALSE, rozdeleni = garch_rozdeleni, rad = c(1, 0))))
garch_modely <- imap(garch_modely, function(g, nazev) {
  o   <- odhadni_garch(odhad_dat[[g$rada]], odhad_dat$STOXX, g$ar1, g$rozdeleni, g$rad)
  par <- parametry(o$fit)
  fi  <- filtruj(vynosy[[g$rada]][match(dny_filtr, kalendar)], par)
  # kontrola ruční rekurze proti rugarch (první dny vynechány: jiná inicializace AR(1))
  rozdil <- max(abs(sqrt(fi$h[21:L]) - as.numeric(sigma(o$fit))[21:L]))
  if (rozdil > 1e-4) stop("Ruční GARCH rekurze nesedí s rugarch (", nazev, "): ", rozdil)
  c(g, o, list(par = par, fi = fi))
})

garch_odhad <- imap_dfr(garch_modely, function(g, nazev) {
  z <- g$fi$eps[1:L] / sqrt(g$fi$h[1:L]); p <- g$par
  bind_cols(
    tibble(model = nazev, rada = g$rada, typ = if (g$rad[2] == 0) "ARCH(1)" else "GARCH(1,1)",
           rozdeleni = g$rozdeleni, rho = if (g$ar1) p$rho else NA_real_,
           p_rho = if (g$ar1) g$fit@fit$robust.matcoef["ar1", 4] else NA_real_,
           alfa = p$alfa, beta = p$beta, omega = p$omega, a = p$a, b = p$b, perzistence = p$a + p$b, nu = p$nu,
           sigma_dlouhodoba = sqrt(p$omega / (1 - p$a - p$b)),
           # H0: standardizovaná rezidua (resp. jejich čtverce) bez autokorelace -> model stačí
           p_LB_z  = Box.test(z, 10, "Ljung-Box")$p.value,
           p_LB_z2 = Box.test(z^2, 10, "Ljung-Box")$p.value,
           BIC = infocriteria(g$fit)[2]),
    g$diag,
    # b ≈ 0: rozptyl závisí jen na včerejším šoku, tj. fakticky ARCH(1)
    tibble(poznamka = case_when(p$a + p$b > 0.99 ~ "perzistence téměř 1",
                                p$a < 0.01       ~ "rozptyl nereaguje na šoky",
                                g$rad[2] > 0 & p$b < 0.01 ~ "b ≈ 0, fakticky ARCH(1)", TRUE ~ "")))
})
write_csv(garch_odhad, file.path(cesta_tabulky, "robustnost_garch_odhad.csv"))

# --- 2) LS: AR(1) s konstantním rozptylem (maximální věrohodnost, arima) ----------------------------
ar1 <- arima(odhad_dat$LS, order = c(1, 0, 0), xreg = cbind(Rm = odhad_dat$STOXX))
par_ar1 <- list(alfa = coef(ar1)[["intercept"]], beta = coef(ar1)[["Rm"]], rho = coef(ar1)[["ar1"]],
                omega = ar1$sigma2, a = 0, b = 0, nu = Inf)
std_rezidua <- \(g) g$fi$eps[1:L] / sqrt(g$fi$h[1:L])
ls_ar1 <- tibble(
  model = c("OLS", "AR(1), konstantní rozptyl", "GARCH(1,1) bez AR(1)", "AR(1) + GARCH(1,1)"),
  rho   = c(NA, par_ar1$rho, NA, garch_modely$LS$par$rho),
  p_rho = c(NA, 2 * pnorm(-abs(coef(ar1)[["ar1"]] / sqrt(ar1$var.coef["ar1", "ar1"]))), NA,
            garch_odhad$p_rho[garch_odhad$model == "LS"]),
  p_LB1_rezidua = map_dbl(list(residuals(modely$LS), residuals(ar1),
                               std_rezidua(garch_modely$LS_bez_AR1), std_rezidua(garch_modely$LS)),
                          \(e) Box.test(e, 1, "Ljung-Box")$p.value))
write_csv(ls_ar1, file.path(cesta_tabulky, "robustnost_ls_ar1.csv"))

# --- 3) Testy ---------------------------------------------------------------------------------------
# Varianty podle toho, co model ví před událostí a jaké má rozdělení:
#   do dne před oknem: parametry z odhadovacího okna, rozptyl aktualizovaný do dne před
#            testovaným oknem (u [0] a [0,+1] tedy do t = −1)
#   do t = −6: totéž, ale informace jen do dne před celým oknem [−5,+5]
#   normální: jako předchozí dvě, ale s normálním rozdělením (citlivost na těžké chvosty)
#   průběžně: i parametry rozptylu (u LS i ρ) znovu odhadnuté do dne před testovaným oknem
#            na AR z hlavního tržního modelu; zachytí trvalý nárůst volatility v roce 2022
den_info <- function(t0, posun) kalendar[match(t0, kalendar) + posun]
k_max    <- \(u, info_posun) max(u$do - if (is.null(info_posun)) u$od - 1 else info_posun)
garch_test_rada <- function(g, varianta, info_posun = NULL, u = ulohy) {
  u <- u |> filter(rada == g$rada)
  inovace <- nahodne_inovace(g$par$nu, k_max(u, info_posun))
  u |> mutate(pmap_dfr(list(t0, od, do), \(t0, od, do)
      test_garch_auto(g$fi, g$par, dny_okna(t0, od, do, kalendar),
                      den_info(t0, if (is.null(info_posun)) od - 1 else info_posun), modely[[g$rada]], inovace)),
      varianta = varianta, .before = 1)
}
prubezny <- function(r) {
  # AR z hlavního modelu: alfa a beta z OLS, GARCH se odhaduje jen pro rozptyl
  a_ols  <- coef(modely[[r]])[["(Intercept)"]]; b_ols <- coef(modely[[r]])[["Rm"]]
  ar_vse <- vynosy[[r]] - a_ols - b_ols * vynosy$STOXX
  u <- ulohy |> filter(rada == r) |> mutate(info = map2_vec(t0, od, \(d, o) den_info(d, o - 1)))
  u |> group_split(info) |> map_dfr(function(x) {
    den_T <- x$info[1]                                # jiné jméno než sloupec, jinak by ho mutate() zastínil
    o    <- odhadni_garch(ar_vse[kalendar >= min(dny_odhadu) & kalendar <= den_T], ar1 = ma_ar1(r))
    par  <- parametry(o$fit, alfa = a_ols, beta = b_ols)
    fi   <- filtruj(vynosy[[r]][match(dny_filtr, kalendar)], par)
    inovace <- nahodne_inovace(par$nu, k_max(x, NULL))
    x |> mutate(pmap_dfr(list(t0, od, do), \(t0, od, do)
        test_garch_auto(fi, par, dny_okna(t0, od, do, kalendar), den_T, modely[[r]], inovace)),
        startu_konvergovalo = o$diag$startu_konvergovalo, LL_rozdil_startu = o$diag$LL_rozdil_startu,
        condH = o$diag$condH)
  }) |> mutate(varianta = "GARCH-t, průběžný odhad", .before = 1) |> select(-info)
}

gm_hlavni <- garch_modely[rady]                       # u LS s AR(1)
gm_norm   <- garch_modely[paste0(rady, "_norm")]
garch_car <- bind_rows(
  map_dfr(gm_hlavni, garch_test_rada, varianta = "GARCH-t, do dne před oknem"),
  map_dfr(gm_hlavni, garch_test_rada, varianta = "GARCH-t, do t = −6", info_posun = garch_info_daleko),
  map_dfr(rady, prubezny),
  map_dfr(gm_norm, garch_test_rada, varianta = "GARCH-normální, do dne před oknem"),
  map_dfr(gm_norm, garch_test_rada, varianta = "GARCH-normální, do t = −6", info_posun = garch_info_daleko)
) |>
  pridej_holm()
# Monte Carlo chyba (p_mc_se) patří jen k původní p-hodnotě. Pro p po Holmovi ji neuvádíme:
# Holmova p je kumulativní maximum, takže její nejistota může pocházet z jiného testu v rodině.

# Kontrola: průběžný odhad bere α a β z OLS, takže (kromě LS s AR(1)) musí mít stejný CAR
kontrola_prub <- garch_car |> filter(varianta == "GARCH-t, průběžný odhad", rada != "LS") |>
  inner_join(testy05, by = c("rada", "udalost", "okno"), suffix = c("", "_05"))
stopifnot(nrow(kontrola_prub) > 0, max(abs(kontrola_prub$CAR - kontrola_prub$CAR_05)) < 1e-10)

# Kontrola simulace: u jednodenních oken z předchozího dne a bez aproximačního členu z OLS
# musí simulace dát totéž co přesný analytický vzorec (v mezích 5 Monte Carlo chyb)
kontrola_mc <- map_dfr(gm_hlavni, function(g) {
  inovace <- nahodne_inovace(g$par$nu, 1)
  ulohy |> filter(rada == g$rada, okno == "[0]") |>
    mutate(map_dfr(t0, \(d) test_garch(g$fi, g$par, d, den_info(d, -1), modely[[g$rada]], inovace, s_ols = FALSE)))
}) |>
  transmute(rada, udalost, p_analyticky = p_aproximace, p_simulace = p, p_mc_se,
            rozdil_v_chybach = (p_simulace - p_analyticky) / p_mc_se)
stopifnot(nrow(kontrola_mc) > 0, max(abs(kontrola_mc$rozdil_v_chybach)) < 5)
write_csv(kontrola_mc, file.path(cesta_tabulky, "robustnost_garch_kontrola_simulace.csv"))
write_csv(garch_car |> rename(CAR_GARCH = CAR), file.path(cesta_tabulky, "robustnost_garch_testy.csv"))

# --- E1: dvě výzkumné otázky ------------------------------------------------------------------------
# Den před oznámením (6. 10.) unikla informace o podobě daně. Proto rozlišujeme:
#   1) reakci na OZNÁMENÍ vzhledem k tomu, co trh věděl při předchozím závěru (informace do
#      t = −1, okna [0] a [0,+1]) – kombinace firem, události a oken z plánu (rodiny H1 a H2);
#   2) reakci na CELOU SEKVENCI únik + oznámení (informace do t = −2, tj. 5. 10., okna od
#      úniku [−1,0] a [−1,+1]). Doplňkově i [0] a [0,+1] s volatilitou známou před únikem.
# Co bylo v plánu (commit 0712943): okna [0], [0,+1], [−1,+1] a [−5,+5].
# Co přibylo až po výsledcích: výklad okna [−1,+1] jako sekvence únik + oznámení, okno [−1,0],
# informace do t = −2, Holmova korekce a povýšení GARCH na rozhodující inferenci.
# Otázka 2 je proto exploratorní, bez Holmovy korekce.
e1_unik <- map_dfr(gm_hlavni, garch_test_rada, varianta = "GARCH-t, do t = −2", info_posun = garch_info_unik,
                   u = ulohy |> filter(udalost == "E1") |> mutate(rodina = "exploratorní")) |>
  pridej_holm()
e1_otazky <- bind_rows(
  garch_car |> filter(udalost == "E1", varianta == "GARCH-t, do dne před oknem", okno %in% okna_rodin) |>
    mutate(otazka = "1: oznámení (informace do t = −1)"),
  e1_unik |> mutate(otazka = if_else(okno %in% okna_rodin, "doplňkově: oznámení, volatilita známá před únikem (t = −2)",
                                     "2: únik i oznámení (informace do t = −2), exploratorní"))) |>
  left_join(testy05 |> select(rada, udalost, okno, CAR_OLS = CAR, p_OLS = p_t, p_SQ_OLS = p_SQ),
            by = c("rada", "udalost", "okno")) |>
  transmute(otazka, rada, okno, rodina, CAR_OLS, p_OLS, p_SQ_OLS, CAR_GARCH = CAR, sigma_predpoved,
            p_GARCH = p, p_metoda, p_mc_se, p_GARCH_holm = p_holm, zkresleno) |>
  arrange(match(rada, rady), otazka)
write_csv(e1_otazky, file.path(cesta_tabulky, "robustnost_e1_dve_otazky.csv"))

# Omezený ARCH(1) u KB, Monety a portfolia bank: potvrzuje b ≈ 0 a nezměněné testy?
#   LR = 2·(LL_GARCH − LL_ARCH); H0: b = 0 leží na hranici přípustných hodnot, proto je
#   p-hodnota polovina chvostu χ²(1) (při LR = 0 je p = 1).
arch1 <- map_dfr(banky_vse, function(r) {
  g <- garch_modely[[r]]; o <- garch_modely[[paste0(r, "_ARCH1")]]
  LR <- max(0, 2 * (g$diag$LL_max - o$diag$LL_max))
  t_arch  <- garch_test_rada(o, "ARCH(1)")
  t_garch <- garch_car |> filter(rada == r, varianta == "GARCH-t, do dne před oknem")
  j <- inner_join(t_garch, t_arch, by = c("rada", "udalost", "okno"), suffix = c("", "_arch"))
  tibble(rada = r, b_GARCH = g$par$b, a_GARCH = g$par$a, a_ARCH = o$par$a, nu_GARCH = g$par$nu, nu_ARCH = o$par$nu,
         LL_GARCH = g$diag$LL_max, LL_ARCH = o$diag$LL_max, LR, p_LR = if (LR < 1e-3) 1 else pchisq(LR, 1, lower.tail = FALSE) / 2,
         BIC_GARCH = infocriteria(g$fit)[2], BIC_ARCH = infocriteria(o$fit)[2],
         condH_GARCH = g$diag$condH, condH_ARCH = o$diag$condH,
         startu_konvergovalo_ARCH = o$diag$startu_konvergovalo, LL_rozdil_startu_ARCH = o$diag$LL_rozdil_startu,
         max_rozdil_p = max(abs(j$p - j$p_arch)))
})
write_csv(arch1, file.path(cesta_tabulky, "robustnost_arch1.csv"))

# H2: další varianty LS (Holm v rodině H2 = 4 testy). Hlavní LS s AR(1)-GARCH je v garch_car.
fi_ar1 <- filtruj(vynosy$LS[match(dny_filtr, kalendar)], par_ar1)
ls_testy <- bind_rows(
  garch_test_rada(list(rada = "LS", fi = fi_ar1, par = par_ar1), "LS: AR(1), konstantní rozptyl"),
  garch_test_rada(garch_modely$LS_bez_AR1, "LS: GARCH-t bez AR(1), do dne před oknem"),
  garch_test_rada(garch_modely$LS_bez_AR1, "LS: GARCH-t bez AR(1), do t = −6", garch_info_daleko)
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
  # CAR se mezi modely liší: GARCH má vlastní α a β (odhad metodou maximální věrohodnosti).
  # LS má ve všech variantách GARCH i AR(1) složku (ma_ar1), kromě varianty „bez AR(1)“;
  # průběžný odhad bere α a β z OLS a přeodhaduje jen rozptyl (u LS i AR(1)).
  mutate(s_ar1 = ma_ar1(rada) & !str_detect(varianta, "bez AR\\(1\\)"),
         model_CAR = case_when(
           str_detect(varianta, "tržně očištěný")      ~ "tržně očištěný (α = 0, β = 1)",
           str_detect(varianta, "konstantní rozptyl")  ~ "AR(1), konstantní rozptyl",
           varianta == "GARCH-t, průběžný odhad" & s_ar1 ~ "OLS + AR(1) (rozptyl GARCH)",
           varianta == "GARCH-t, průběžný odhad"       ~ "OLS (rozptyl GARCH)",
           str_detect(varianta, "GARCH") & s_ar1       ~ "AR(1)-GARCH",
           str_detect(varianta, "GARCH")               ~ "GARCH",
           TRUE                                        ~ "OLS"),
         varianta = fct_inorder(varianta)) |>
  select(-s_ar1) |>
  relocate(varianta, model_CAR, rada, udalost, t0, okno)
write_csv(vse, file.path(cesta_tabulky, "robustnost_car.csv"))

# Rozhodující tabulka pro H1 a H2: ekonomická velikost z OLS, závěr z GARCH-t
nazev_rozhodujici <- "GARCH-t, do dne před oknem"
zavery <- garch_car |>
  filter(varianta == nazev_rozhodujici, rodina %in% c("H1", "H2")) |>
  select(rodina, udalost, t0, rada, okno, smer, CAR_GARCH = CAR, sigma_predpoved, p_GARCH = p, p_metoda, p_mc_se,
         p_GARCH_holm = p_holm, zkresleno) |>
  left_join(testy05 |> select(rada, udalost, okno, CAR_OLS = CAR, p_OLS = p_t, p_OLS_holm = p_t_holm, p_SQ,
                              p_ex_ante = p_t_vol_ex_ante, p_ex_ante_holm = p_t_vol_ex_ante_holm, ex_ante_spolehlive,
                              p_ex_post = p_t_vol, p_ex_post_holm = p_t_vol_holm, zpravy_v_okne),
            by = c("rada", "udalost", "okno")) |>
  mutate(zmena_pct_OLS = 100 * (exp(CAR_OLS) - 1),      # log AR -> procentní změna ceny
         podporuje_hypotezu = p_GARCH_holm < alfa & sign(CAR_GARCH) == smer & !zkresleno,
         podporovala_OLS    = p_OLS_holm < alfa & p_SQ < alfa & sign(CAR_OLS) == smer & !zkresleno) |>
  relocate(CAR_OLS, zmena_pct_OLS, .before = CAR_GARCH) |>
  relocate(zpravy_v_okne, .after = last_col()) |>
  arrange(rodina, match(rada, rady), udalost, okno)
stopifnot(nrow(zavery) == nrow(rodina_h1) + nrow(rodina_h2))
write_csv(zavery, file.path(cesta_tabulky, "zavery_hypotez.csv"))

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

# p-hodnota do tabulky pro čtenáře: nikdy 0,000
p_text <- \(p) if_else(p < 0.001, "< 0,001", sub(".", ",", sprintf("%.3f", p), fixed = TRUE))
# ČEZ po variantách (CAR v % a p po Holmově korekci) – tabulka do práce
cez <- vse |>
  filter(rada == "CEZ", rodina == "H1", udalost %in% c("E0a", "E0b", "E1", "E2")) |>
  transmute(varianta, model_CAR, sloupec = paste(udalost, okno),
            hodnota = paste0(sub(".", ",", sprintf("%.1f", 100 * CAR), fixed = TRUE), " (", p_text(p_holm), ")")) |>
  pivot_wider(names_from = sloupec, values_from = hodnota)
write_csv(cez, file.path(cesta_tabulky, "robustnost_prehled_cez.csv"))

# --- 4) Placebo dny ----------------------------------------------------------------------------------------
# Placebo dny = dny mimo vybraná okna událostí. Nejde o dny bez zpráv (viz placebo_zpravy v 00),
# takže četnost zamítnutí měří dohromady chybu testu a vliv ostatních zpráv. Místo náhodného
# výběru používáme VŠECHNY dostupné dny (výsledek nezávisí na losování):
#   odhadovací okno: 249 začátků (první den chybí, GARCH potřebuje den předtím); testovaný
#     den se z odhadu tržního modelu vynechá, jinak by „trénoval“ vlastní model
#   červen–prosinec 2022: 69 dní mimo okna [−5,+5] všech událostí; model z celého
#     odhadovacího okna, stejně jako u skutečných událostí
# Testy: hlavní t-test, SQ test, volatilita ex ante (jen 2022 a jen dny, před kterými je
# aspoň 20 takových dnů) a GARCH-t (u LS s AR(1); v odhadovacím okně jsou jeho parametry
# odhadnuté i na testovaných dnech -> tam jen orientačně).
obdobi_okno <- "odhadovací okno"
obdobi_2022 <- "dny mimo vybraná okna událostí (červen–prosinec 2022)"
testy_placebo <- c("t-test", "SQ test", "t-test, volatilita ex ante", "GARCH-t")
dny_mimo <- kalendar[kalendar >= volatilita_od & !kalendar %in% dny_udalosti]
placebo_test <- function(r, dny_zdroj, obdobi, N) {
  d <- data_rady(r, "STOXX")
  zacatky <- dny_zdroj[map_lgl(dny_zdroj, \(x) match(x, kalendar) + N - 1 <= length(kalendar) &&
                                 all(dny_okna(x, 0, N - 1, kalendar) %in% dny_zdroj))]
  zacatky <- zacatky[zacatky > min(dny_odhadu)]          # GARCH potřebuje aspoň jeden den předtím
  inovace <- nahodne_inovace(garch_modely[[r]]$par$nu, N)
  map_dfr(zacatky, function(den) {
    dny   <- dny_okna(den, 0, N - 1, kalendar)
    dny_m <- dny_odhadu[!dny_odhadu %in% dny]
    m     <- if (obdobi == obdobi_okno) lm(R ~ Rm, data = d[d$datum %in% dny_m, ]) else modely[[r]]
    o     <- test_ols(m, d, dny, if (obdobi == obdobi_okno) dny_m else dny_odhadu)
    g     <- test_garch_auto(garch_modely[[r]]$fi, garch_modely[[r]]$par, dny, kalendar[match(den, kalendar) - 1],
                             modely[[r]], inovace)
    pred  <- dny_mimo[dny_mimo < den]
    p_ea  <- NA_real_
    if (obdobi != obdobi_okno && length(pred) >= min_dni_ex_ante) {
      b  <- coef(modely[[r]]); ar_pred <- with(d[match(pred, d$datum), ], R - b[[1]] - b[[2]] * Rm)
      p_ea <- p_obou(o$t * summary(m)$sigma / sd(ar_pred), length(pred) - 1)
    }
    tibble(rada = r, obdobi, dni = N, den, CAR_OLS = o$CAR, CAR_GARCH = g$CAR, `t-test` = o$p, `SQ test` = o$p_SQ,
           `t-test, volatilita ex ante` = p_ea, `GARCH-t` = g$p)
  })
}
placebo_dny <- expand_grid(r = rady, N = 1:2) |>
  pmap_dfr(\(r, N) bind_rows(placebo_test(r, dny_odhadu, obdobi_okno, N),
                             placebo_test(r, dny_mimo, obdobi_2022, N)))
stopifnot(sum(placebo_dny$rada == "CEZ" & placebo_dny$dni == 1 & placebo_dny$obdobi == obdobi_okno) == L - 1)
write_csv(placebo_dny, file.path(cesta_tabulky, "robustnost_placebo_dny_detail.csv"))

# Podíl zamítnutí s 95% binomickým (Clopperovým–Pearsonovým) intervalem. Interval předpokládá
# nezávislé dny; to kvůli shlukování volatility neplatí a u dvoudenních oken se okna
# navíc překrývají -> je jen orientační (skutečný by byl širší).
zaver_cetnosti <- \(dolni, horni) if_else(dolni <= alfa & horni >= alfa,
                                          "četnost je slučitelná s nominální hladinou 5 %",
                                          if_else(dolni > alfa, "zamítá častěji než 5 %", "zamítá méně často než 5 %"))
cetnosti <- function(d, ...) {
  d |>
    filter(!is.na(p)) |>
    group_by(...) |>
    summarise(n = n(), zamitnuto = sum(p < alfa), podil = mean(p < alfa),
              binom_ci_dolni = binom.test(zamitnuto, n)$conf.int[1],
              binom_ci_horni = binom.test(zamitnuto, n)$conf.int[2], .groups = "drop") |>
    mutate(zaver = zaver_cetnosti(binom_ci_dolni, binom_ci_horni))
}
placebo_dlouhe <- placebo_dny |>
  pivot_longer(all_of(testy_placebo), names_to = "test", values_to = "p") |>
  mutate(rada = factor(rada, rady), test = factor(test, testy_placebo), obdobi = factor(obdobi, c(obdobi_okno, obdobi_2022)))
placebo_souhrn <- cetnosti(placebo_dlouhe, dni, rada, obdobi, test)
write_csv(placebo_souhrn, file.path(cesta_tabulky, "robustnost_placebo_dny.csv"))

# Srovnání metod na STEJNÝCH dnech: volatilita ex ante jde spočítat jen u dnů s aspoň 20
# předchozími dny, ostatní testy mají i červen a červenec -> bez tohoto omezení by se
# metody porovnávaly na různých vzorcích.
placebo_stejne <- placebo_dlouhe |>
  filter(obdobi == obdobi_2022) |>
  group_by(rada, dni, den) |>
  filter(!anyNA(p)) |>
  ungroup() |>
  cetnosti(dni, rada, test)
stopifnot(all((placebo_stejne |> summarise(k = n_distinct(n), .by = c(dni, rada)))$k == 1))
write_csv(placebo_stejne, file.path(cesta_tabulky, "robustnost_placebo_stejne_dny.csv"))

# Měsíční rozklad: soustředí se zamítnutí do jednoho období?
placebo_mesice <- placebo_dlouhe |>
  filter(obdobi == obdobi_2022, !is.na(p)) |>
  mutate(mesic = format(den, "%Y-%m")) |>
  group_by(dni, rada, test, mesic) |>
  summarise(n = n(), zamitnuto = sum(p < alfa), podil = mean(p < alfa),
            dny_zamitnuti = paste(paste0(day(den), ". ", month(den), ".")[p < alfa], collapse = ", "), .groups = "drop")
write_csv(placebo_mesice, file.path(cesta_tabulky, "robustnost_placebo_mesice.csv"))

# Placebo dny se známými zprávami o dani a energiích (zůstávají v placebu)
stopifnot(all(placebo_zpravy$datum %in% dny_mimo))
placebo_zpravy_tab <- placebo_zpravy |>
  inner_join(placebo_dny |> filter(dni == 1, rada %in% rady_zdanene), by = c("datum" = "den")) |>
  select(datum, rada, CAR_OLS, CAR_GARCH, all_of(testy_placebo), zprava, zdroj) |>
  arrange(datum, match(rada, rady))
write_csv(placebo_zpravy_tab, file.path(cesta_tabulky, "robustnost_placebo_zpravy.csv"))

# --- Graf: ČEZ, CAR v pěti hlavních variantách -----------------------------------------------------------------
# Ostatní varianty (nulová α, okna, Dimson, normální rozdělení, průběžný odhad) jsou v tabulce
# robustnost_prehled_cez.csv. Úsečky jsou jen orientační: CAR ± 1,96 směrodatné chyby, bez
# korekce na počet testů a bez ohledu na t-rozdělení; o významnosti rozhoduje tvar bodu.
graf_varianty <- c(
  "Hlavní (STOXX, 250 dní)"    = "Tržní model (plánovaná specifikace)",
  "Trh = PX"                   = "Tržní model, trh = PX",
  "Volatilita ex ante (05)"    = "Tržní model, volatilita ex ante",
  "GARCH-t, do dne před oknem" = "GARCH-t, informace do t = −1 (rozhodující)",
  "GARCH-t, do t = −6"         = "GARCH-t, informace do t = −6")
stopifnot(all(names(graf_varianty) %in% vse$varianta))
# Nespolehlivý odhad volatility ex ante (málo dní před událostí): počet dní se bere z testů 05
malo_dni <- testy05 |>
  filter(rada == "CEZ", udalost %in% c("E0a", "E0b", "E1", "E2"), !ex_ante_spolehlive) |>
  distinct(udalost, n_dni_ex_ante)
stopifnot(nrow(malo_dni) == 1)
popis_malo_dni <- paste("odhad volatility jen z", malo_dni$n_dni_ex_ante, "dní")
graf_data <- vse |>
  filter(rada == "CEZ", rodina == "H1", udalost %in% c("E0a", "E0b", "E1", "E2"), varianta %in% names(graf_varianty)) |>
  mutate(zaver = case_when(str_detect(varianta, "ex ante") & udalost %in% malo_dni$udalost ~ popis_malo_dni,
                           p_holm < alfa ~ "ano", TRUE ~ "ne"),
         zaver = factor(zaver, levels = c("ano", "ne", popis_malo_dni)),
         varianta = factor(varianta, levels = rev(names(graf_varianty)), labels = rev(graf_varianty)),
         okno  = factor(okno, levels = okna_rodin))
graf <- graf_data |>
  ggplot(aes(CAR, varianta, shape = zaver)) +
  geom_vline(xintercept = 0, colour = "grey60", linewidth = 0.3) +
  geom_linerange(aes(xmin = CAR - 1.96 * se, xmax = CAR + 1.96 * se), colour = "#257de0", linewidth = 0.4, alpha = 0.6) +
  geom_point(colour = "#257de0", fill = "white", size = 2, stroke = 0.8) +
  facet_grid(okno ~ udalost) +
  scale_shape_manual(values = c(16, 21, 4), drop = FALSE, name = "Významné na 5 % po Holmově korekci:") +
  scale_x_continuous(breaks = c(-0.2, -0.1, 0), minor_breaks = NULL,
                     labels = scales::label_number(scale = 100, style_negative = "minus")) +
  labs(x = "CAR ČEZ v % (úsečky ±1,96 směrodatné chyby jsou jen orientační)", y = NULL) +
  theme_minimal(base_size = 9) +
  theme(panel.grid.major.y = element_blank(),
        strip.text = element_text(face = "bold"), strip.text.y = element_text(angle = 0),
        legend.position = "top", legend.justification = "right", legend.title = element_text(size = 8),
        panel.spacing.x = unit(0.5, "cm"), panel.spacing.y = unit(0.4, "cm"),
        plot.background = element_rect(fill = "white", colour = NA))
ggsave(file.path(cesta_grafy, "robustnost_cez.png"), graf, width = 18, height = 9.5, units = "cm", dpi = 300)

# --- Výpis do konzole ---------------------------------------------------------------------------------------------
options(width = 230)
tisk <- function(d) d |> mutate(across(where(is.numeric), \(x) round(x, 3))) |> as.data.frame() |> print(row.names = FALSE)
cat("\n=== ROZHODUJÍCÍ INFERENCE: GARCH-t, do dne před oknem (řádky s p < 0,05 u OLS nebo GARCH; CAR v %) ===\n")
tisk(zavery |> filter(p_GARCH < alfa | p_OLS_holm < alfa | rodina == "H2") |>
       transmute(rodina, rada, udalost, okno, CAR_OLS = 100 * CAR_OLS, CAR_GARCH = 100 * CAR_GARCH, p_OLS_holm, p_SQ,
                 p_ex_ante_holm, p_GARCH, p_metoda, p_GARCH_holm, zkresleno, podporovala_OLS, podporuje_hypotezu))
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
cat("\n=== Omezený ARCH(1) ===\n"); tisk(arch1)
cat("\nKontrola simulace proti analytickému vzorci: největší odchylka", round(max(abs(kontrola_mc$rozdil_v_chybach)), 1),
    "Monte Carlo chyb\n")
cat("\n=== E1: dvě otázky (ČEZ, LS a portfolio bank) ===\n")
tisk(e1_otazky |> filter(rada %in% c("CEZ", "LS", "BANKY")) |> select(-rodina, -p_mc_se) |>
       mutate(across(c(CAR_OLS, CAR_GARCH, sigma_predpoved), \(x) 100 * x)))
cat("\n=== LS: AR(1) ===\n"); tisk(ls_ar1)
cat("\n=== Předpověď volatility ČEZ a LS před událostí (% denně) ===\n")
tisk(garch_car |> filter(rada %in% c("CEZ", "LS"), okno == "[0]") |> transmute(rada, varianta, udalost, sigma = 100 * sigma_predpoved) |>
       pivot_wider(names_from = udalost, values_from = sigma))
siroce <- function(d) d |>
  transmute(dni, rada, across(any_of("obdobi"), \(o) if_else(o == obdobi_okno, "okno", "2022")), test, n,
            pct = sprintf("%.1f%s", 100 * podil, if_else(str_starts(zaver, "četnost"), "", "*"))) |>
  pivot_wider(names_from = test, values_from = c(pct, n)) |>
  select(where(\(x) !all(is.na(x)))) |> as.data.frame() |> print(row.names = FALSE)
cat("\n=== Placebo dny: podíl zamítnutí na 5 % ===\n"); siroce(placebo_souhrn)
cat("\n=== Placebo 2022: srovnání metod na stejných dnech ===\n"); siroce(placebo_stejne)
cat("* = 95% binomický interval podílu neobsahuje 5 %\n")
cat("\n=== Placebo 2022 po měsících (jednodenní okno, počet zamítnutí / počet dní) ===\n")
placebo_mesice |> filter(dni == 1, rada %in% c("CEZ", "BANKY", "LS")) |>
  transmute(rada, test, mesic, x = paste0(zamitnuto, "/", n)) |>
  pivot_wider(names_from = mesic, values_from = x) |> as.data.frame() |> print(row.names = FALSE)
cat("\n=== Placebo dny se zprávami o dani a energiích ===\n")
tisk(placebo_zpravy_tab |> filter(rada %in% c("CEZ", "BANKY", "LS")) |> mutate(across(starts_with("CAR"), \(x) 100 * x)) |>
       select(-zprava, -zdroj))
