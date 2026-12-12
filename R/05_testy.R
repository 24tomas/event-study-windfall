# =============================================================================
# 05_testy.R
# Testy významnosti AR a CAR (pro každou firmu / portfolio zvlášť) a testy H1–H3.
#  1) t-test s korekcí na chybu predikce (MacKinlay 1997) – ruční výpočet
#  2) ekvivalentní regrese s umělými proměnnými (Karafiath 1988), CAR = součet
#     dummy -> F-test (car::linearHypothesis); kontrola výpočtu 1) a základ H2, H3
#  3) SQ test (Gelbach, Helland & Klick 2013) – empirické kvantily reziduí
#  4) pořadový test podle Corrada (1989) s Wilcoxonovou kalibrací – samostatně se
#     nevykazuje, jen v testy_car.csv
#  5) kontrola volatility: ex post (p_t_vol, celý červen–prosinec 2022, aproximativní
#     kontrola citlivosti) a ex ante (p_t_vol_ex_ante, p_SQ_ex_ante: jen dny před událostí)
# Rodiny testů H1, H2, H3 a kontrolní (00_nastaveni.R, plán z commitu 0712943) mají každá
# vlastní Holmovu korekci, ostatní testy jsou doplňkové.
# Hlavní p-hodnoty jsou OBOUSTRANNÉ (přísnější); jednostranné (ve směru očekávané
# reakce, sloupec `smer`) jsou uvedené vedle.
# Okna se souběžnou zprávou mají příznaky (viz soubezne_zpravy v 00). Událost E3 je kvůli
# výsledkům KB a Erste za 3Q zkreslená pro banky i LS: testy H1 a H3 se tam podle plánu
# počítají, ale jako podpora hypotézy se nepočítají.
# Výstupy: output/tables/testy_{ar_denni,car,volatilita,volatilita_ex_ante,h1,h1_holm_citlivost,h2,h3,
#          kontrolni}.csv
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

# Kontrola, že vstupy odpovídají aktuálnímu nastavení (00) a datům (02):
#  - modely: 250 úplných pozorování, stejné okno a stejné výnosy
#  - ar_denni.csv: stejné AR, jaké dávají uložené modely
#  - car_okna.csv: právě všechny kombinace událost × řada × okno, se stejným t0, směrem
#    a hranicemi oken a se stejnými příznaky souběžných zpráv
#  - odhadovací okno se nepřekrývá s okny událostí (níže, až známe dny událostí)
zkontroluj_modely(modely, vynosy, dny_odhadu, trh)
ar_znovu <- imap_dfr(modely, \(m, r) spocti_ar(vynosy, m, r, trh))
ocekavane <- expand_grid(select(udalosti, udalost = id, t0, smer), rada = rady, okna_car)
if (nrow(ar) != nrow(ar_znovu) || any(ar$datum != ar_znovu$datum) || any(ar$rada != ar_znovu$rada) ||
    max(abs(ar$AR - ar_znovu$AR)) > 1e-12) {
  stop("ar_denni.csv neodpovídá modelům – spusť 04_ar_car.R.")
}
if (nrow(car) != nrow(ocekavane) ||
    nrow(anti_join(ocekavane, car, by = c("udalost", "t0", "smer", "rada", "okno", "od", "do"))) > 0) {
  stop("car_okna.csv neodpovídá událostem nebo oknům v nastavení – spusť 04_ar_car.R.")
}
priznaky <- c("soubezna_firemni_zprava", "jina_danova_udalost", "makro_zprava")
zpravy_znovu <- pmap_dfr(transmute(car, rada, id = udalost, t0, od, do), zpravy_okna, kalendar = kalendar)
if (!identical(as.data.frame(zpravy_znovu[priznaky]), as.data.frame(car[priznaky]))) {
  stop("Příznaky zpráv v car_okna.csv neodpovídají tabulce soubezne_zpravy – spusť 04_ar_car.R.")
}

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
zkontroluj_prekryv(dny_odhadu, dny_udalosti)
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
soucty_n_dni <- function(hodnoty, dny, N) {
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

# --- 4) Pořadový test podle Corrada (1989) s Wilcoxonovou kalibrací ---------------------------
# AR z odhadovacího okna a okna události společně seřadíme (1 = nejnižší) a ptáme se,
# zda mají dny události neobvyklá pořadí. Velikost propadu nehraje roli, jen pořadí.
#   z = Σ (K_t − (T+1)/2) / sqrt(N · rozptyl pořadí), T = L + N   (Corradova statistika)
# Pro JEDNU firmu a JEDEN den má ale pořadí rovnoměrné rozdělení a |z| ≤ 1,73 < 1,96:
# normální aproximace by oboustranně nikdy nezamítla. Proto používáme přesné rozdělení
# součtu pořadí (stejné jako u Wilcoxonova dvouvýběrového testu, funkce pwilcox).
# Pro [0] proto vychází totéž co SQ test (oba jen určují pořadí jednoho dne).
# Ve vícedenních oknech má test malou sílu, když jde velký propad a částečná korekce
# po sobě: pořadí se vyruší, i když je CAR silně záporný (např. E0a [0,+1]).
poradovy_test <- function(e, ar_udalost, smer) {
  N <- length(ar_udalost); celkem <- length(e) + N
  K <- rank(c(e, ar_udalost))
  K_udalost <- tail(K, N)
  z <- sum(K_udalost - (celkem + 1) / 2) / sqrt(N * mean((K - (celkem + 1) / 2)^2))
  W <- sum(K_udalost) - N * (N + 1) / 2            # Wilcoxonova statistika, 0 … N·L
  p_dolni <- pwilcox(W, N, length(e))
  p_horni <- pwilcox(W - 1, N, length(e), lower.tail = FALSE)
  tibble(poradovy_z = z, p_poradovy = min(1, 2 * min(p_dolni, p_horni)),
         p_poradovy_jedn = if (smer < 0) p_dolni else p_horni)
}

# --- 5) Volatilita po odhadovacím okně --------------------------------------------------------
# t-test předpokládá, že rozptyl AR je v době událostí stejný jako v odhadovacím okně.
# V druhé polovině 2022 (energetická krize) to neplatí. Testy proto zopakujeme se
# směrodatnou odchylkou AR ze dnů od 1. 6. 2022 mimo okna [−5,+5] všech událostí:
#   a) p_t_vol (EX POST, aproximativní kontrola citlivosti): všechny takové dny do konce
#      roku 2022, tedy i dny po události – ty investor v den události neznal;
#   b) p_t_vol_ex_ante: jen dny PŘED danou událostí, bez budoucích informací. Dny v okně
#      některé pozdější události, které by předcházely t0, leží vždy i v okně [−5,−1]
#      této události, takže ani jejich vynechání budoucí informaci nepoužívá.
# Stejné dny (b) slouží i pro SQ test ex ante (p_SQ_ex_ante).
dny_mimo  <- kalendar[kalendar >= volatilita_od & !kalendar %in% dny_udalosti]
dny_pred  <- function(t0) dny_mimo[dny_mimo < t0]
ar_ve_dnech <- function(r, dny) ar$AR[ar$rada == r][match(dny, kalendar)]

nasobky_mimo <- map_dbl(dny_mimo, nasobek_rozptylu)      # korekce na chybu predikce po dnech

volatilita <- map_dfr(rady, function(r) {
  a <- ar_ve_dnech(r, dny_mimo)
  tibble(rada = r, n_dni = length(a), sigma_okno = sigmy[[r]], sigma_2022 = sd(a),
         pomer = sigma_2022 / sigma_okno, prumer_AR = mean(a),
         # podíl běžných dnů, které by hlavní t-test (včetně korekce na chybu predikce)
         # označil za významné; má být ~5 %
         podil_vyznamnych = mean(p_obou(a / (sigmy[[r]] * sqrt(nasobky_mimo)), L - 2) < alfa),
         # F-test shody rozptylů jen ORIENTAČNĚ: předpokládá normalitu a nezávislost, které
         # tu neplatí (JB, ARCH). Hlavní je poměr volatilit `pomer`.
         p_F_rozptyl_orientacne = 2 * min(pf(pomer^2, n_dni - 1, L - 2),
                                    pf(pomer^2, n_dni - 1, L - 2, lower.tail = FALSE)))
})
write_csv(volatilita, file.path(cesta_tabulky, "testy_volatilita.csv"))
sigmy_2022 <- set_names(volatilita$sigma_2022, volatilita$rada)
df_2022    <- set_names(volatilita$n_dni - 1, volatilita$rada)

volatilita_ex_ante <- expand_grid(udalost = udalosti$id, rada = rady) |>
  left_join(select(udalosti, udalost = id, t0), by = "udalost") |>
  mutate(n_dni        = map_int(t0, \(d) length(dny_pred(d))),
         posledni_den = map_vec(t0, \(d) max(dny_pred(d))),
         sigma_ex_ante = map2_dbl(rada, t0, \(r, d) sd(ar_ve_dnech(r, dny_pred(d)))),
         pomer        = sigma_ex_ante / unname(sigmy[rada]),
         spolehlive   = n_dni >= min_dni_ex_ante)
stopifnot(all(volatilita_ex_ante$posledni_den < volatilita_ex_ante$t0))
write_csv(volatilita_ex_ante, file.path(cesta_tabulky, "testy_volatilita_ex_ante.csv"))

# --- Všechny testy pro každou řadu × událost × okno ---------------------------------------------
testy <- car |>
  select(udalost, t0, typ, smer, hlavni_udalost, tyka_se, rada, okno, od, do, dni, CAR,
         vliv_alfa, soubezna_firemni_zprava, jina_danova_udalost, makro_zprava,
         zkresleno, zpravy_v_okne) |>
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
    # ex ante: volatilita a kvantily jen ze dnů před událostí
    pred     <- dny_pred(x$t0)
    ar_pred  <- ar_ve_dnech(x$rada, pred)
    t_ea     <- x$CAR / (sd(ar_pred) * sqrt(nas))
    ref_pred <- soucty_n_dni(ar_pred, pred, x$dni)
    sq_ea    <- sq_test(ref_pred, x$CAR, x$smer)
    bind_cols(
      x,
      tibble(se, t, p_t = p_obou(t, L - 2), p_t_jedn = p_ve_smeru(t, L - 2, x$smer),
             F = f$F, p_F = f$p_F),
      sq_test(soucty_n_dni(e, dny_odhadu, x$dni), x$CAR, x$smer),
      poradovy_test(e, ar_okna, x$smer),
      tibble(t_vol = t_v, p_t_vol = p_obou(t_v, df_2022[[x$rada]]),
             n_dni_ex_ante = length(pred), t_vol_ex_ante = t_ea,
             p_t_vol_ex_ante = p_obou(t_ea, length(pred) - 1),
             ex_ante_spolehlive = length(pred) >= min_dni_ex_ante,
             p_SQ_ex_ante = sq_ea$p_SQ, n_SQ_ex_ante = sq_ea$sq_n,
             # dost dní pro odhad volatility (ex_ante_spolehlive) ještě neznamená, že SQ
             # test může zamítnout: to jde, jen když je nejmenší dosažitelné p pod alfa (n >= 40)
             min_p_SQ_ex_ante = min(1, 2 / (sq_ea$sq_n + 1)),
             SQ_ex_ante_muze_zamitnout = min_p_SQ_ex_ante < alfa)
    )
  }) |>
  # --- Vícenásobné testování a závěr pro H1 ---
  # rodina: H1, H2 nebo kontrolní (definice v 00), jinak doplňkové
  left_join(bind_rows(mutate(rodina_h1, rodina = "H1"), mutate(rodina_h2, rodina = "H2"),
                      mutate(rodina_kontrolni, rodina = "kontrolní")),
            by = c("rada", "udalost", "okno"), relationship = "one-to-one") |>
  mutate(rodina = replace_na(rodina, "doplňkové")) |>
  # Holm (1979): p-hodnoty se v rodině seřadí, nejmenší se násobí počtem testů m, další
  # m − 1 atd.; platí i pro závislé testy (KB a Moneta vs. jejich portfolio).
  # Korekce se týká t-testu. SQ test je bez korekce, jako kontrola rozdělení: jeho
  # nejmenší možné oboustranné p je 2/251 = 0,008, krát 40 testů = 0,32, takže by po
  # korekci nezamítl nikdy, ani u největšího propadu.
  group_by(rodina) |>
  mutate(across(c(p_t, p_t_vol, p_t_vol_ex_ante),
                \(p) if (first(rodina) == "doplňkové") NA_real_ else p.adjust(p, method = "holm"),
                .names = "{.col}_holm"),
         # H2: původní plán měl jednostrannou alternativu (γ < 0) -> kontrola vedle
         # přísnějších oboustranných testů
         p_t_jedn_holm = if (first(rodina) == "H2") p.adjust(p_t_jedn, method = "holm") else NA_real_) |>
  ungroup() |>
  mutate(
    smer_souhlasi = sign(CAR) == smer,
    # významné = t-test (v rodině po Holmově korekci) A ZÁROVEŇ SQ test bez korekce
    vyznamne = coalesce(p_t_holm, p_t) < alfa & p_SQ < alfa,
    # podporuje_H1 se vyhodnocuje jen v rodině H1, jinde NA
    podporuje_H1 = if_else(rodina == "H1", vyznamne & smer_souhlasi & !zkresleno, NA))
stopifnot(sum(testy$rodina == "H1") == nrow(rodina_h1), sum(testy$rodina == "H2") == nrow(rodina_h2),
          sum(testy$rodina == "kontrolní") == nrow(rodina_kontrolni))

# Kontroly: ruční t-test = dummy regrese (F = t²); pořadový test = wilcox.test()
# a rozhodnutí SQ testu podle p-hodnoty = rozhodnutí podle kritických hodnot
rozpor_sq <- with(testy, (p_SQ < alfa) != (CAR < sq_krit_dolni | CAR > sq_krit_horni))
cat("Řádků, kde si p-hodnota a kritické hodnoty SQ testu odporují:", sum(rozpor_sq), "z", nrow(testy), "\n")
stopifnot(!any(rozpor_sq))
stopifnot(max(abs(testy$F - testy$t^2)) < 1e-6, max(abs(testy$p_F - testy$p_t)) < 1e-8)
e_cez  <- unname(residuals(modely$CEZ))
ar_e1  <- ar$AR[ar$rada == "CEZ"][match(dny_okna(as.Date("2022-10-07"), 0, 1), kalendar)]
stopifnot(abs(wilcox.test(ar_e1, e_cez, exact = TRUE)$p.value -
              poradovy_test(e_cez, ar_e1, -1)$p_poradovy) < 1e-10)
write_csv(testy, file.path(cesta_tabulky, "testy_car.csv"))

# --- H1: záporná reakce dotčených akcií ---------------------------------------------------------
# Rodina H1 (40 testů) podle plánu z commitu 0712943, viz 00_nastaveni.R. Doplňkové řádky:
# okno [−1,+1] (u E1 čistý efekt včetně úniku 6. 10.), E2b a ČEZ u E0c.
# E3 u bank v rodině zůstává, protože bylo v plánu, ale okno je zkreslené výsledky KB a Erste.
# Pořadový test se samostatně nevykazuje (je jen v testy_car.csv).
sloupce_testu <- c("rodina", "udalost", "t0", "smer", "rada", "okno", "CAR", "se", "t", "p_t",
                   "p_t_holm", "p_SQ", "p_t_vol", "p_t_vol_holm", "p_t_vol_ex_ante",
                   "p_t_vol_ex_ante_holm", "n_dni_ex_ante", "ex_ante_spolehlive", "p_SQ_ex_ante",
                   "n_SQ_ex_ante", "min_p_SQ_ex_ante", "SQ_ex_ante_muze_zamitnout",
                   "p_t_jedn", "p_SQ_jedn", "smer_souhlasi", "vyznamne",
                   "soubezna_firemni_zprava", "jina_danova_udalost", "makro_zprava", "zkresleno")
h1 <- testy |>
  filter(rada %in% c("CEZ", banky_vse), okno %in% c("[0]", "[0,+1]", "[-1,+1]"),
         rodina == "H1" | (rodina == "doplňkové" & !str_starts(udalost, "E4") &
                             (tyka_se == "vse" | rada == "CEZ"))) |>
  arrange(rodina != "H1") |>
  select(all_of(sloupce_testu), podporuje_H1, zpravy_v_okne)
write_csv(h1, file.path(cesta_tabulky, "testy_h1.csv"))

# Citlivost Holmovy korekce na vymezení rodiny H1:
#   p_holm_plan_4okna = stejné firmy a události, ale všechna čtyři okna z plánu (80 testů)
#   p_holm_12         = ČEZ × E0a, E0b, E1, E2 a portfolio bank × E1, E2 (12 testů,
#                       stanoveno dodatečně)
holm_varianta <- function(rodina, nazev) {
  testy |> semi_join(rodina, by = c("rada", "udalost", "okno")) |>
    transmute(rada, udalost, okno, "{nazev}" := p.adjust(p_t, method = "holm"))
}
holm_citlivost <- testy |>
  filter(rodina == "H1") |>
  select(udalost, rada, okno, CAR, p_t, p_holm_hlavni = p_t_holm) |>
  left_join(holm_varianta(expand_grid(plan_h1, okno = c("[0]", "[0,+1]", "[-1,+1]", "[-5,+5]")),
                          "p_holm_plan_4okna"), by = c("rada", "udalost", "okno")) |>
  left_join(holm_varianta(rodina_h1_12, "p_holm_12"), by = c("rada", "udalost", "okno"))
write_csv(holm_citlivost, file.path(cesta_tabulky, "testy_h1_holm_citlivost.csv"))

# --- Kontrolní rodina: kde reakci NEčekáme -------------------------------------------------------
# Banky u zpráv jen o energetice (E0a, E0b) a placebo firmy. Holmova korekce tu snižuje
# počet významných výsledků, tj. nahrává očekávání; proto se hodnotí i počet bez korekce
# (při platné H0 čekáme zhruba 5 % ze 40, tedy 2).
kontrolni <- testy |> filter(rodina == "kontrolní") |> select(all_of(sloupce_testu), zpravy_v_okne)
write_csv(kontrolni, file.path(cesta_tabulky, "testy_kontrolni.csv"))

# --- H2: ČEZ reagoval silněji než banky ----------------------------------------------------------
# Long-short portfolio LS = ČEZ − banky. H0: γ_LS = 0, H1: γ_LS < 0.
# Rodina H2 (4 testy): E1 a E2 v oknech [0] a [0,+1]; [−1,+1] doplňkově. Hlavní jsou
# oboustranné p-hodnoty, jednostranné po Holmovi (p_t_jedn_holm) jsou kontrola podle plánu.
# LS je rozdíl logaritmických výnosů, ne výnos obchodovatelné strategie, a rozdíl sám
# neříká nic o příčině (firmy se liší i jinak než daní).
h2 <- testy |>
  filter(rada == "LS", udalost %in% c("E1", "E2"), okno %in% c("[0]", "[0,+1]", "[-1,+1]")) |>
  arrange(rodina != "H2") |>
  select(all_of(sloupce_testu), p_t_jedn_holm, zpravy_v_okne) |>
  relocate(p_t_jedn_holm, .after = p_t_jedn) |>
  rename(CAR_LS = CAR)
write_csv(h2, file.path(cesta_tabulky, "testy_h2.csv"))

# --- H3: neoficiální zprávy (E2) vs. oficiální kroky (E1, E3) --------------------------------------
# H0: CAR_E2 = CAR_E1 (resp. CAR_E3), F-test v dummy regresi. Zamítnutí samo H3
# nepotvrzuje: H3 platí, jen když je CAR_E2 navíc ZÁPORNĚJŠÍ (rozdil < 0).
# Rodina H3 = všech 16 F-testů podle plánu, ale všechny jsou EXPLORATORNÍ: E2 je jediná
# neoficiální událost a její okno obsahuje i obrat vlády z 19. 10. zkresleno_srovnani
# kontroluje obě strany kontrastu (u bank navíc E3 zkreslují výsledky KB a Erste za 3Q).
zkresleno_test <- function(r, u, o) testy$zkresleno[testy$rada == r & testy$udalost == u & testy$okno == o]
h3 <- rodina_h3 |>
  pmap_dfr(function(rada, srovnani, okno) {
    o  <- okna_car[okna_car$okno == okno, ]
    t0 <- set_names(udalosti$t0, udalosti$id)
    d2 <- dny_okna(t0[["E2"]] |> as.Date(), o$od, o$do)
    d1 <- dny_okna(t0[[srovnani]] |> as.Date(), o$od, o$do)
    m  <- dummy_regrese[[rada]]
    f  <- f_test(m, c(vahy_okna(d2), vahy_okna(d1, -1)))
    # totéž s volatilitou z června–prosince 2022 (ex post, aproximativně): F se zmenší poměrem rozptylů
    F_vol <- f$F * (sigmy[[rada]] / sigmy_2022[[rada]])^2
    tibble(rada, test = paste0("E2 = ", srovnani), okno,
           CAR_E2 = sum(coef(m)[jmeno_dummy(d2)]), CAR_srovnani = sum(coef(m)[jmeno_dummy(d1)]),
           rozdil = f$odhad, F = f$F, p_F = f$p_F,
           p_F_vol = pf(F_vol, 1, df_2022[[rada]], lower.tail = FALSE),
           smer_podle_H3 = rozdil < 0,
           zkresleno_E2          = zkresleno_test(rada, "E2", okno),
           zkresleno_protistrana = zkresleno_test(rada, srovnani, okno),
           zkresleno_srovnani    = zkresleno_E2 | zkresleno_protistrana)
  }) |>
  mutate(p_F_holm = p.adjust(p_F, method = "holm"),            # rodina H3 = všechny F-testy
         p_F_vol_holm = p.adjust(p_F_vol, method = "holm"),
         podporuje_H3 = p_F_holm < alfa & smer_podle_H3 & !zkresleno_srovnani)
write_csv(h3, file.path(cesta_tabulky, "testy_h3.csv"))

# --- Výpis do konzole ---------------------------------------------------------------------------------
vypis <- function(d) d |>
  mutate(across(any_of(c("CAR", "CAR_LS", "se", "CAR_E2", "CAR_srovnani", "rozdil")), \(x) round(100 * x, 2)),
         across(where(is.numeric), \(x) round(x, 3))) |>
  select(-any_of(c("t0", "zpravy_v_okne", "soubezna_firemni_zprava", "jina_danova_udalost", "makro_zprava"))) |> as.data.frame() |> print(row.names = FALSE)
options(width = 200)
cat("\n=== Volatilita AR: odhadovací okno vs. červen–prosinec 2022 mimo události ===\n"); vypis(volatilita |> mutate(across(c(sigma_okno, sigma_2022, prumer_AR), \(x) 100 * x)))
cat("\n=== H1: rodina podle plánu,", nrow(rodina_h1), "testů (CAR v %) ===\n")
vypis(h1 |> filter(rodina == "H1") |>
        select(udalost, rada, okno, CAR, t, p_t, p_t_holm, p_SQ, p_t_vol_holm, p_t_vol_ex_ante,
               p_t_vol_ex_ante_holm, ex_ante_spolehlive, p_SQ_ex_ante, SQ_ex_ante_muze_zamitnout,
               zkresleno, podporuje_H1))
cat("\n=== Doplňkové, jen řádky s p_t < 0,05 (bez korekce) ===\n")
vypis(h1 |> filter(rodina != "H1", p_t < alfa) |>
        select(udalost, rada, okno, CAR, t, p_t, p_SQ, p_t_vol, p_t_vol_ex_ante, smer_souhlasi, zkresleno))
cat("\n=== H1: citlivost Holmovy korekce na vymezení rodiny (řádky s p_t < 0,05) ===\n")
vypis(holm_citlivost |> filter(p_t < alfa))
cat("\n=== Kontrolní rodina,", nrow(kontrolni), "testů: p_t < 0,05 bez korekce u", sum(kontrolni$p_t < alfa),
    ", po Holmovi u", sum(kontrolni$p_t_holm < alfa), "===\n")
vypis(kontrolni |> filter(p_t < alfa) |>
        select(udalost, rada, okno, CAR, t, p_t, p_t_holm, p_SQ, p_t_vol, p_t_vol_ex_ante,
               p_t_vol_ex_ante_holm, zkresleno))
cat("\n=== H2: LS = ČEZ − banky ===\n")
vypis(h2 |> select(rodina, udalost, okno, CAR_LS, t, p_t, p_t_holm, p_t_jedn_holm, p_SQ, p_t_vol, p_t_vol_ex_ante,
                   p_t_vol_ex_ante_holm, p_SQ_ex_ante, SQ_ex_ante_muze_zamitnout, vyznamne, zkresleno))
cat("\n=== H3: F-testy ===\n"); vypis(h3)
