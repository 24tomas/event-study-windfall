# =============================================================================
# 06b_kontrola_eventstudy.R
# Nezávislá kontrola ručních výpočtů balíčkem EventStudy. NENÍ součástí řetězce
# výsledků (žádný výpočet na něm nezávisí, jen přílohová tabulka v 07_vystupy.R); spouští se
# samostatně po 06_robustnost.R.
#
# Verze: kontrola je napsaná pro EventStudy 0.70 (CRAN 31. 10. 2026). Stejnou verzi má
# i soubor DESCRIPTION v hlavní větvi https://github.com/sipemu/eventstudy (stav
# k 12. 12. 2026); poslední vydání označené na GitHubu je starší (0.66.0). Vzorce testů
# v README odpovídají kódu nainstalované verze:
#   AR:  t = AR / σ          CAR: t = CAR / (√N · σ)          stupně volnosti L − 2
#
# Čím se balíček liší od našich výpočtů (naše podle něj neměníme):
#   1) t-test balíčku NEMÁ korekci na chybu predikce (1/L a odchylka trhu od průměru),
#      takže má o něco menší směrodatnou chybu a menší p. Po doplnění korekce ze statistik,
#      které balíček sám vrací, musí p-hodnoty sedět přesně.
#   2) GARCH balíčku: normální rozdělení, jedno spuštění optimalizace, bez AR(1) u LS a hlavně
#      test s PRŮMĚRNOU podmíněnou volatilitou z odhadovacího okna, ne s předpovědí
#      volatility pro den události. Srovnatelné jsou proto hlavně α, β a CAR, ne p.
#   3) Balíček má jako výchozí jednoduché výnosy; my používáme logaritmické -> LogReturn.
#   4) Odhadovací okno se zadává posunem od události. Posun počítáme pro každou událost tak,
#      aby okno bylo vždy 4. 5. 2021 – 29. 4. 2022 (250 dní) jako u nás.
# Výstup: output/tables/kontrola_eventstudy.csv
# =============================================================================

source("R/00_nastaveni.R")
source("R/funkce.R")
suppressPackageStartupMessages(library(EventStudy))

verze <- as.character(packageVersion("EventStudy"))
cat("EventStudy", verze, "\n")
if (verze != "0.70") warning("Kontrola je napsaná pro EventStudy 0.70, nainstalovaná je ", verze, ".")

vynosy     <- nacti_vynosy()
kalendar   <- vynosy$datum
dny_odhadu <- okno_odhadu(vynosy)
L          <- length(dny_odhadu)
rady_k     <- c("CEZ", banky_vse, "LS")
udalosti_k <- udalosti |> filter(id %in% udalosti_hlavni) |> select(udalost = id, t0)

# --- Vstupy pro balíček ---------------------------------------------------------------------------
# Balíček počítá výnosy z cen, proto z našich vyčištěných log výnosů složíme index (start 100).
# Stejně se zpracují i portfolia (02_cisteni.R): BANKY = log výnosu denně rovnoměrně váženého
# portfolia, log((exp(KOMB) + exp(MONET)) / 2), tedy ne průměr log výnosů; LS = CEZ − BANKY.
den_pred  <- min(kalendar) - 1
na_index  <- \(r) 100 * exp(c(0, cumsum(r)))
firmy_tbl <- map_dfr(rady_k, \(r) tibble(symbol = r, date = c(den_pred, kalendar), adjusted = na_index(vynosy[[r]])))
trh_tbl   <- tibble(symbol = "STOXX", date = c(den_pred, kalendar), adjusted = na_index(vynosy$STOXX))
zadani <- expand_grid(firm_symbol = rady_k, udalosti_k) |>
  transmute(event_id = paste(firm_symbol, udalost), firm_symbol, index_symbol = "STOXX", event_date = t0,
            group = firm_symbol, event_window_start = 0, event_window_end = 1,
            # konec odhadovacího okna v obchodních dnech od události (záporné číslo)
            shift_estimation_window  = match(odhad_konec, kalendar) - match(t0, kalendar),
            estimation_window_length = L)

# Spustí balíček s daným modelem a vrátí pro každou řadu, událost a okno α, β, σ, CAR, t, p
spust <- function(model) {
  nastaveni <- ParameterSet$new(return_calculation = LogReturn$new(), return_model = model,
                                single_event_statistics = SingleEventStatisticsSet$new(), multi_event_statistics = NULL)
  uloha <- EventStudyTask$new(firmy_tbl, trh_tbl, zadani) |>
    prepare_event_study(nastaveni) |> fit_model(nastaveni) |> calculate_statistics(nastaveni)
  pmap_dfr(uloha$data_tbl |> ungroup() |> select(event_id, firm_symbol, data, model), function(event_id, firm_symbol, data, model) {
    # kontrola, že balíček použil stejné odhadovací okno
    okno <- data$date[data$estimation_window == 1]
    stopifnot(length(okno) == L, all(okno == dny_odhadu))
    s  <- model$statistics
    ar <- data$abnormal_returns[data$event_window == 1]
    N  <- 1:2                                                    # okna [0] a [0,+1]
    t  <- cumsum(ar) / (sqrt(N) * s$sigma)                       # vzorec balíčku (CARTTest)
    # korekce na chybu predikce ze statistik balíčku: (R_m − R̄_m)/√SS v jednotlivých dnech
    se_korekce <- s$sigma * sqrt(N + N^2 / L + cumsum(s$forecast_error_corrected_sigma_car)^2)
    tibble(rada = firm_symbol, udalost = sub(".* ", "", event_id), okno = okna_rodin, alfa = unname(s$alpha),
           beta = unname(s$beta), sigma = s$sigma, sv = s$degree_of_freedom, CAR = cumsum(ar), t = t,
           p = 2 * pt(-abs(t), s$degree_of_freedom),
           p_s_korekci = 2 * pt(-abs(cumsum(ar) / se_korekce), s$degree_of_freedom))
  }) |> list(uloha = uloha) |> set_names(c("tab", "uloha"))
}
es_trzni <- spust(MarketModel$new())
es_garch <- spust(GARCHModel$new())

# Kontrola, že t počítané výše je opravdu to, co balíček sám hlásí (CARTTest)
t_balicku <- es_trzni$uloha$data_tbl |> ungroup() |>
  transmute(rada = firm_symbol, udalost = sub(".* ", "", event_id), CART = map(CART, \(x) tibble(okno = okna_rodin, t_bal = x$car_t))) |>
  unnest(CART)
stopifnot(max(abs(left_join(es_trzni$tab, t_balicku, by = c("rada", "udalost", "okno")) |> with(t - t_bal))) < 1e-10)

# --- Naše výsledky ----------------------------------------------------------------------------------
modely <- readRDS(file.path(cesta_clean, "trzni_model_hlavni.rds"))
zkontroluj_modely(modely, vynosy, dny_odhadu)
testy05     <- read_csv(file.path(cesta_tabulky, "testy_car.csv"), show_col_types = FALSE)
garch_odhad <- read_csv(file.path(cesta_tabulky, "robustnost_garch_odhad.csv"), show_col_types = FALSE)
garch_testy <- read_csv(file.path(cesta_tabulky, "robustnost_garch_testy.csv"), show_col_types = FALSE)

nase_trzni <- testy05 |>
  filter(rada %in% rady_k, udalost %in% udalosti_hlavni, okno %in% okna_rodin) |>
  transmute(rada, udalost, okno, alfa = map_dbl(rada, \(r) coef(modely[[r]])[[1]]), beta = map_dbl(rada, \(r) coef(modely[[r]])[[2]]),
            sigma = map_dbl(rada, \(r) summary(modely[[r]])$sigma), CAR, t, p = p_t)
nase_garch <- garch_testy |>
  filter(varianta == "GARCH-normální, do dne před oknem", rada %in% rady_k, udalost %in% udalosti_hlavni, okno %in% okna_rodin) |>
  left_join(garch_odhad |> filter(model %in% paste0(rady_k, "_norm")) |> select(rada, alfa, beta), by = "rada") |>
  transmute(rada, udalost, okno, alfa, beta, sigma = sigma_predpoved, CAR = CAR_GARCH, t, p)

# --- Srovnání ------------------------------------------------------------------------------------------
srovnej <- function(nase, balicek, model) {
  inner_join(nase, balicek, by = c("rada", "udalost", "okno"), suffix = c("_nase", "_balicek")) |>
    mutate(model = model, across(ends_with("_nase"), \(x) get(sub("_nase$", "_balicek", cur_column())) - x,
                                 .names = "rozdil_{sub('_nase$', '', .col)}"))
}
trzni <- srovnej(nase_trzni, es_trzni$tab, "tržní model (OLS)") |>
  mutate(rozdil_p_po_korekci = p_s_korekci - p_nase,
         vysvetleni = "α, β, σ a CAR shodné; balíček nemá v t-testu korekci na chybu predikce, po jejím doplnění p shodné")
garch <- srovnej(nase_garch, es_garch$tab, "GARCH(1,1) s normálním rozdělením") |>
  mutate(p_s_korekci = NA_real_,
         vysvetleni = paste0(if_else(rada == "LS", "náš model má u LS navíc AR(1); ", ""),
                             "σ balíčku je průměrná volatilita odhadovacího okna, naše je předpověď pro den události -> p nejsou srovnatelná"))
n_ocekavane <- length(rady_k) * length(udalosti_hlavni) * length(okna_rodin)
stopifnot(nrow(trzni) == n_ocekavane, nrow(garch) == n_ocekavane,
          max(abs(select(trzni, rozdil_alfa, rozdil_beta, rozdil_sigma, rozdil_CAR, rozdil_p_po_korekci))) < 1e-10,
          all(trzni$sv == L - 2), all(trzni$p_balicek <= trzni$p_nase))
kontrola <- bind_rows(trzni, garch) |>
  select(model, rada, udalost, okno, starts_with("alfa"), starts_with("beta"), starts_with("sigma"), starts_with("CAR"),
         t_nase, t_balicek, p_nase, p_balicek, p_balicek_s_korekci = p_s_korekci, starts_with("rozdil"), sv_balicek = sv, vysvetleni) |>
  arrange(desc(model), match(rada, rady_k), udalost, okno)
write_csv(kontrola, file.path(cesta_tabulky, "kontrola_eventstudy.csv"))

# --- Výpis ------------------------------------------------------------------------------------------------
options(width = 190)
tisk <- function(d) d |> mutate(across(where(is.numeric), \(x) signif(x, 4))) |> as.data.frame() |> print(row.names = FALSE)
cat("\n=== Největší absolutní rozdíl balíček − naše výpočty ===\n")
tisk(kontrola |> summarise(across(starts_with("rozdil"), \(x) max(abs(x))), .by = c(model, rada)))
cat("\n=== Mění balíček závěr na 5 % (bez Holma)? Tržní model ===\n")
tisk(trzni |> filter((p_nase < .env$alfa) != (p_balicek < .env$alfa)) |> select(rada, udalost, okno, CAR_nase, p_nase, p_balicek))
cat("\n=== GARCH: α, β a CAR [0] v % ===\n")
tisk(garch |> filter(okno == "[0]") |> transmute(rada, udalost, alfa_nase, alfa_balicek, beta_nase, beta_balicek,
     CAR_nase = 100 * CAR_nase, CAR_balicek = 100 * CAR_balicek, sigma_nase, sigma_balicek, p_nase, p_balicek))
