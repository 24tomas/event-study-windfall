# =============================================================================
# 05_testy.R
# Testy významnosti AR a CAR (pro každou firmu / portfolio zvlášť) a testy H1–H3.
#  1) t-test s korekcí na chybu predikce (MacKinlay 1997) – ruční výpočet
#  2) ekvivalentní regrese s umělými proměnnými (Karafiath 1988), CAR = součet
#     dummy -> F-test (car::linearHypothesis); kontrola výpočtu 1) a základ H2, H3
#  3) SQ test (Gelbach, Helland & Klick 2013) – empirické kvantily reziduí
#  4) Corradův pořadový test (Corrado 1989) – s přesným rozdělením pořadí
#  5) kontrola volatility: rozptyl AR po odhadovacím okně vs. v něm
# Hlavní p-hodnoty jsou OBOUSTRANNÉ (přísnější); jednostranné (ve směru očekávané
# reakce, sloupec `smer`) jsou uvedené vedle.
# Okna se souběžnou zprávou jsou označená (zkresleno, soubezna_zprava). Událost E3
# je kvůli výsledkům KB a Erste za 3Q zkreslená pro banky i LS -> H2 se pro E3
# netestuje a H3 se u E3 testuje jen pro ČEZ.
# Výstupy: output/tables/testy_{ar_denni,car,volatilita,h1,h2,h3}.csv
# =============================================================================

source("R/00_nastaveni.R")
source("R/funkce.R")

vynosy   <- nacti_vynosy()
modely   <- readRDS(file.path(cesta_clean, "trzni_model_hlavni.rds"))
rady     <- names(modely)
trh      <- "STOXX"
kalendar <- vynosy$datum
dny_odhadu <- okno_odhadu(vynosy)

ar  <- read_csv(file.path(cesta_clean, "ar_denni.csv"), show_col_types = FALSE)
car <- read_csv(file.path(cesta_tabulky, "car_okna.csv"), show_col_types = FALSE)
if (!setequal(car$udalost, udalosti$id)) stop("car_okna.csv neodpovídá událostem – spusť 04_ar_car.R.")

# Dny okna [od, do] kolem t0
dny_okna <- function(t0, od, do) kalendar[match(t0, kalendar) + od:do]

# --- 1) t-test (MacKinlay 1997) ----------------------------------------------------
# H0: CAR = 0, H1: CAR ≠ 0. CAR je součet N chyb predikce. Jeho rozptyl má tři části:
#   Var(CAR) = σ² · [ N  +  N²/L  +  (Σ_τ (R_m,τ − R̄_m))² / Σ_t (R_m,t − R̄_m)² ]
#   N      … vlastní šum N dní události
#   N²/L   … nepřesnost odhadu alfa (stejná chyba ve všech dnech, proto N²)
#   zbytek … nepřesnost odhadu beta
# Pro N = 1 je to přesně vzorec pro jeden den z CLAUDE.md. Součet jednodenních rozptylů
# by pro N > 1 nestačil, protože chyby predikce sdílejí stejné odhady alfa a beta.
# t = CAR / sqrt(Var(CAR)) má t-rozdělení s L − 2 stupni volnosti.
Rm_odhad <- vynosy[[trh]][match(dny_odhadu, kalendar)]
L        <- length(dny_odhadu)
sigmy    <- map_dbl(modely, \(m) summary(m)$sigma)

nasobek_rozptylu <- function(dny) {
  Rm_udalost <- vynosy[[trh]][match(dny, kalendar)]
  N <- length(dny)
  N + N^2 / L + sum(Rm_udalost - mean(Rm_odhad))^2 / sum((Rm_odhad - mean(Rm_odhad))^2)
}
p_obou     <- function(t, df) 2 * pt(-abs(t), df)
p_ve_smeru <- function(t, df, smer) pt(smer * t, df, lower.tail = FALSE)

# --- 2) Regrese s umělými proměnnými (Karafiath 1988) ----------------------------------
# Vzorek = odhadovací okno + všechny dny v oknech [−5,+5]; každý den události má
# vlastní dummy (D = 1 jen v ten den). Koeficient dummy = AR toho dne a jeho
# t-statistika = test z bodu 1. Alfa, beta a sigma zůstávají určené odhadovacím oknem.
# POZOR: HC/HAC chyby zde nejdou použít – reziduum dne s vlastní dummy je nulové.
dny_udalosti <- sort(unique(do.call(c, map(udalosti$t0, dny_okna, od = -5, do = 5))))
jmeno_dummy  <- function(d) paste0("D", format(as.Date(d), "%Y%m%d"))

dummy_regrese <- set_names(rady) |> map(function(r) {
  d <- vynosy |>
    filter(datum %in% c(dny_odhadu, dny_udalosti)) |>
    transmute(datum, R = .data[[r]], Rm = .data[[trh]])
  for (den in as.character(dny_udalosti)) d[[jmeno_dummy(den)]] <- as.numeric(d$datum == as.Date(den))
  lm(R ~ . - datum, data = d)
})

# F-test lineární restrikce. `vahy` = pojmenovaný vektor: dummy -> váha, H0: Σ váha·γ = 0.
# Pro jednu restrikci platí F = t².
f_test <- function(model, vahy) {
  K <- setNames(numeric(length(coef(model))), names(coef(model)))
  K[names(vahy)] <- vahy
  h <- car::linearHypothesis(model, matrix(K, nrow = 1), rhs = 0, test = "F")
  tibble(odhad = sum(vahy * coef(model)[names(vahy)]), F = h$F[2], p_F = h$`Pr(>F)`[2])
}
vahy_okna <- function(dny, vaha = 1) set_names(rep(vaha, length(dny)), jmeno_dummy(dny))

# Testy AR pro každý den zvlášť (z dummy regrese)
ar_testy <- imap_dfr(dummy_regrese, function(m, r) {
  k <- summary(m)$coefficients[jmeno_dummy(dny_udalosti), ]
  tibble(rada = r, datum = dny_udalosti, AR = k[, 1], se = k[, 2], t = k[, 3], p_t = k[, 4])
})
kontrola_ar <- ar_testy |> left_join(select(ar, rada, datum, AR_04 = AR), by = c("rada", "datum"))
stopifnot(max(abs(kontrola_ar$AR - kontrola_ar$AR_04)) < 1e-10)   # dummy = AR z 04
write_csv(ar_testy, file.path(cesta_tabulky, "testy_ar_denni.csv"))

# --- 3) SQ test (Gelbach, Helland & Klick 2013) ------------------------------------------
# CAR události porovnáme s rozdělením, které měla akcie v odhadovacím okně: pro okno
# délky N se všemi klouzavými součty N po sobě jdoucích reziduí (250 − N + 1 hodnot).
# Nepředpokládá normalitu. p-hodnota = podíl hodnot stejně nebo víc extrémních; +1
# v čitateli i jmenovateli započítává samotnou událost (p nikdy není přesně 0,
# nejmenší oboustranné p pro N = 1 je 2/251 = 0,008). Oboustranné p = 2 × menší chvost.
# Klouzavé součty se překrývají -> u [−5,+5] je efektivně jen ~23 nezávislých hodnot.
sq_test <- function(e, hodnota, N, smer) {
  ref <- as.numeric(stats::filter(e, rep(1, N), sides = 1)) |> na.omit()
  p_dolni <- (sum(ref <= hodnota) + 1) / (length(ref) + 1)
  p_horni <- (sum(ref >= hodnota) + 1) / (length(ref) + 1)
  tibble(sq_q025 = unname(quantile(ref, 0.025)), sq_q975 = unname(quantile(ref, 0.975)),
         p_SQ = min(1, 2 * min(p_dolni, p_horni)),
         p_SQ_jedn = if (smer < 0) p_dolni else p_horni)
}

# --- 4) Corradův pořadový test (Corrado 1989) ----------------------------------------------
# AR z odhadovacího okna a okna události společně seřadíme (1 = nejnižší) a ptáme se,
# zda mají dny události neobvyklá pořadí. Velikost propadu nehraje roli, jen pořadí.
#   z = Σ (K_t − (T+1)/2) / sqrt(N · rozptyl pořadí), T = L + N   (Corradova statistika)
# Pro JEDNU firmu a JEDEN den má ale pořadí rovnoměrné rozdělení a |z| ≤ 1,73 < 1,96:
# normální aproximace by oboustranně nikdy nezamítla. Proto používáme přesné rozdělení
# součtu pořadí (stejné jako u Wilcoxonova dvouvýběrového testu, funkce pwilcox).
# Pro [0] proto vychází totéž co SQ test (oba jen určují pořadí jednoho dne).
# Ve vícedenních oknech má test malou sílu, když jde velký propad a částečná korekce
# po sobě: pořadí se vyruší, i když je CAR silně záporný (např. E0a [0,+1]).
corrado_test <- function(e, ar_udalost, smer) {
  N <- length(ar_udalost); celkem <- length(e) + N
  K <- rank(c(e, ar_udalost))
  K_udalost <- tail(K, N)
  z <- sum(K_udalost - (celkem + 1) / 2) / sqrt(N * mean((K - (celkem + 1) / 2)^2))
  W <- sum(K_udalost) - N * (N + 1) / 2            # Wilcoxonova statistika, 0 … N·L
  p_dolni <- pwilcox(W, N, length(e))
  p_horni <- pwilcox(W - 1, N, length(e), lower.tail = FALSE)
  tibble(corrado_z = z, p_corrado = min(1, 2 * min(p_dolni, p_horni)),
         p_corrado_jedn = if (smer < 0) p_dolni else p_horni)
}

# --- 5) Volatilita po odhadovacím okně --------------------------------------------------------
# t-test předpokládá, že rozptyl AR je v době událostí stejný jako v odhadovacím okně.
# V druhé polovině 2022 (energetická krize) to neplatí. Směrodatnou odchylku proto
# spočítáme i ze dnů červen–prosinec 2022 mimo okna [−5,+5] všech událostí a testy
# zopakujeme s ní (p_t_vol). Je-li σ v tomto období vyšší, je p_t příliš optimistické.
volatilita <- ar |>
  filter(datum >= volatilita_od, !datum %in% dny_udalosti) |>
  group_by(rada) |>
  summarise(n_dni = n(), sigma_2022 = sd(AR), prumer_AR = mean(AR),
            # podíl běžných dnů, které by klasický t-test označil za významné (má být ~5 %)
            podil_vyznamnych = mean(abs(AR) > qt(1 - alfa / 2, L - 2) * sigmy[first(rada)])) |>
  mutate(sigma_okno = unname(sigmy[rada]), pomer = sigma_2022 / sigma_okno,
         # F-test shody rozptylů (H0: rozptyl se nezměnil)
         p_shoda_rozptylu = 2 * pmin(pf(pomer^2, n_dni - 1, L - 2),
                                     pf(pomer^2, n_dni - 1, L - 2, lower.tail = FALSE))) |>
  arrange(match(rada, rady)) |>
  relocate(rada, n_dni, sigma_okno, sigma_2022, pomer)
write_csv(volatilita, file.path(cesta_tabulky, "testy_volatilita.csv"))
sigmy_2022 <- set_names(volatilita$sigma_2022, volatilita$rada)
df_2022    <- set_names(volatilita$n_dni - 1, volatilita$rada)

# --- Všechny testy pro každou řadu × událost × okno ---------------------------------------------
testy <- car |>
  select(udalost, t0, typ, smer, hlavni, tyka_se, rada, okno, od, do, dni, CAR,
         vliv_alfa, zkresleno, soubezna_zprava) |>
  pmap_dfr(function(...) {
    x   <- tibble(...)
    dny <- dny_okna(x$t0, x$od, x$do)
    e   <- unname(residuals(modely[[x$rada]]))
    ar_okna <- ar$AR[ar$rada == x$rada][match(dny, kalendar)]
    nas <- nasobek_rozptylu(dny)
    se  <- sigmy[[x$rada]] * sqrt(nas)
    t   <- x$CAR / se
    t_v <- x$CAR / (sigmy_2022[[x$rada]] * sqrt(nas))
    f   <- f_test(dummy_regrese[[x$rada]], vahy_okna(dny))
    bind_cols(
      x,
      tibble(se, t, p_t = p_obou(t, L - 2), p_t_jedn = p_ve_smeru(t, L - 2, x$smer),
             F = f$F, p_F = f$p_F),
      sq_test(e, x$CAR, x$dni, x$smer),
      corrado_test(e, ar_okna, x$smer),
      tibble(t_vol = t_v, p_t_vol = p_obou(t_v, df_2022[[x$rada]]))
    )
  }) |>
  # Robustní závěr: zamítá t-test i oba neparametrické testy (oboustranně, 5 %)
  mutate(vyznamne_vsechny = p_t < alfa & p_SQ < alfa & p_corrado < alfa,
         vyznamne_i_vol   = vyznamne_vsechny & p_t_vol < alfa)

# Kontroly: ruční t-test = dummy regrese (F = t²); pořadový test = wilcox.test()
stopifnot(max(abs(testy$F - testy$t^2)) < 1e-6, max(abs(testy$p_F - testy$p_t)) < 1e-8)
e_cez  <- unname(residuals(modely$CEZ))
ar_e1  <- ar$AR[ar$rada == "CEZ"][match(dny_okna(as.Date("2022-10-07"), 0, 1), kalendar)]
stopifnot(abs(wilcox.test(ar_e1, e_cez, exact = TRUE)$p.value -
              corrado_test(e_cez, ar_e1, -1)$p_corrado) < 1e-10)
write_csv(testy, file.path(cesta_tabulky, "testy_car.csv"))

# --- H1: záporná reakce dotčených akcií ---------------------------------------------------------
# E1–E3 pro ČEZ i banky; E0a, E0b jen ČEZ (zpráva o energetice); E0c a E2b doplňkově.
# Hlavní okna: [0] a [0,+1]; [−1,+1] doplňkově (u E1 míchá únik 6. 10. s oznámením).
h1 <- testy |>
  filter(okno %in% c("[0]", "[0,+1]", "[-1,+1]"),
         rada %in% c("CEZ", portfolio_banky |> sub(pattern = "\\..*$", replacement = ""), "BANKY"),
         tyka_se == "vse" | rada == "CEZ", !str_starts(udalost, "E4")) |>
  select(udalost, t0, smer, rada, okno, CAR, se, t, p_t, p_SQ, p_corrado, p_t_vol,
         p_t_jedn, p_SQ_jedn, p_corrado_jedn, vyznamne_vsechny, vyznamne_i_vol,
         zkresleno, soubezna_zprava)
write_csv(h1, file.path(cesta_tabulky, "testy_h1.csv"))

# --- H2: ČEZ reagoval silněji než banky ----------------------------------------------------------
# Long-short portfolio LS = ČEZ − banky. H0: γ_LS = 0, H1: γ_LS < 0 (jednostranně).
# Jen E1 a E2: E3 zkreslují výsledky KB a Erste, E0a/E0b se bank netýkaly.
h2 <- testy |>
  filter(rada == "LS", udalost %in% c("E1", "E2"), okno %in% c("[0]", "[0,+1]", "[-1,+1]")) |>
  select(udalost, t0, okno, CAR_LS = CAR, se, t, p_t_jedn, p_SQ_jedn, p_corrado_jedn,
         p_t, p_SQ, p_corrado, p_t_vol, zkresleno, soubezna_zprava)
write_csv(h2, file.path(cesta_tabulky, "testy_h2.csv"))

# --- H3: neoficiální zprávy (E2) vs. oficiální kroky (E1, E3) --------------------------------------
# H0: CAR_E2 = CAR_E1 (resp. CAR_E3), F-test v dummy regresi. Zamítnutí samo H3
# nepotvrzuje: H3 platí, jen když je CAR_E2 navíc ZÁPORNĚJŠÍ (rozdil < 0).
# U E3 jen ČEZ (u bank souběžné výsledky za 3Q).
h3 <- expand_grid(rada = c("CEZ", "KOMB", "MONET", "BANKY"), srovnani = c("E1", "E3"),
                  okno = c("[0]", "[0,+1]")) |>
  filter(srovnani == "E1" | rada == "CEZ") |>
  pmap_dfr(function(rada, srovnani, okno) {
    o  <- okna_car[okna_car$okno == okno, ]
    t0 <- set_names(udalosti$t0, udalosti$id)
    d2 <- dny_okna(t0[["E2"]] |> as.Date(), o$od, o$do)
    d1 <- dny_okna(t0[[srovnani]] |> as.Date(), o$od, o$do)
    m  <- dummy_regrese[[rada]]
    f  <- f_test(m, c(vahy_okna(d2), vahy_okna(d1, -1)))
    # totéž s volatilitou z června–prosince 2022: F se zmenší poměrem rozptylů
    F_vol <- f$F * (sigmy[[rada]] / sigmy_2022[[rada]])^2
    tibble(rada, test = paste0("E2 = ", srovnani), okno,
           CAR_E2 = sum(coef(m)[jmeno_dummy(d2)]), CAR_srovnani = sum(coef(m)[jmeno_dummy(d1)]),
           rozdil = f$odhad, F = f$F, p_F = f$p_F,
           p_F_vol = pf(F_vol, 1, df_2022[[rada]], lower.tail = FALSE),
           smer_podle_H3 = rozdil < 0)
  })
write_csv(h3, file.path(cesta_tabulky, "testy_h3.csv"))

# --- Výpis do konzole ---------------------------------------------------------------------------------
vypis <- function(d) d |>
  mutate(across(any_of(c("CAR", "CAR_LS", "se", "CAR_E2", "CAR_srovnani", "rozdil")), \(x) round(100 * x, 2)),
         across(where(is.numeric), \(x) round(x, 3))) |>
  select(-any_of(c("t0", "soubezna_zprava"))) |> as.data.frame() |> print(row.names = FALSE)
options(width = 200)
cat("\n=== Volatilita AR: odhadovací okno vs. červen–prosinec 2022 mimo události ===\n"); vypis(volatilita |> mutate(across(c(sigma_okno, sigma_2022, prumer_AR), \(x) 100 * x)))
cat("\n=== H1 (CAR a se v %) ===\n"); vypis(h1)
cat("\n=== H2: LS = ČEZ − banky ===\n"); vypis(h2)
cat("\n=== H3: F-testy ===\n"); vypis(h3)
cat("\n=== Erste a placebo, okna [0] a [0,+1] ===\n")
vypis(testy |> filter(rada %in% c("ERBAG", "VIG", "TABAK"), hlavni, okno %in% c("[0]", "[0,+1]")) |>
        select(udalost, rada, okno, CAR, t, p_t, p_SQ, p_corrado, p_t_vol, zkresleno))
