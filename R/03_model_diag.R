# =============================================================================
# 03_model_diag.R
# 1) Odhad tržního modelu R_it = alfa_i + beta_i · R_mt + e_it (OLS) na hlavním
#    odhadovacím okně (250 obchodních dní PSE končících 29. 4. 2022), trh =
#    STOXX Europe 600.
# 2) Diagnostika (styl z kurzu): u každého testu H0, H1, p-hodnota vs. alfa
#    a jedna věta interpretace.
#      - ADF: soulad s předpokladem log ceny I(1), výnosy stacionární
#      - autokorelace reziduí: Durbin-Watson, Ljung-Box
#      - heteroskedasticita reziduí: Breusch-Pagan, White
#      - ARCH LM test
#      - normalita reziduí: Jarque-Bera
# Výstupy: output/tables/trzni_model_odhad.csv, diagnostika_*.csv,
#          data/clean/trzni_model_hlavni.rds (modely pro 04 a 05)
# =============================================================================

source("R/00_nastaveni.R")
source("R/funkce.R")
suppressPackageStartupMessages({
  library(lmtest)    # dwtest, bptest
  library(tseries)   # adf.test, jarque.bera.test
  library(FinTS)     # ArchTest
})

vynosy <- nacti_vynosy()

# Řady, pro které model odhadujeme: hlavní firmy, portfolio bank, long-short
# portfolio (H2), Erste (rozšíření) a placebo firmy.
placebo <- sub("\\..*$", "", c(placebo_hlavni, placebo_doplnkove))   # "VIG", "TABAK"
rady <- c("CEZ", "KOMB", "MONET", "BANKY", "LS", "ERBAG", placebo)
trh <- "STOXX"

dny_odhadu <- okno_odhadu(vynosy)
cat("Odhadovací okno:", format(min(dny_odhadu)), "až", format(max(dny_odhadu)),
    "(", length(dny_odhadu), "obchodních dní PSE )\n")

# Upozornění, pokud do okna padá zastaralá hodnota STOXX (viz 02_cisteni.R)
dopl <- vynosy |> filter(datum %in% dny_odhadu, stoxx_problem)
if (nrow(dopl) > 0) message("V okně jsou zastaralé hodnoty STOXX: ", paste(dopl$datum, collapse = ", "))

# --- 1) Odhad tržního modelu ------------------------------------------------------
modely <- set_names(rady) |> map(\(r) odhadni_trzni_model(vynosy, r, trh, dny_odhadu))
zkontroluj_modely(modely, vynosy, dny_odhadu, trh)      # mj. přesně 250 úplných pozorování
saveRDS(modely, file.path(cesta_clean, "trzni_model_hlavni.rds"))

# Rm z okna: průměr a součet čtverců odchylek jsou potřeba pro korekci rozptylu
# AR na chybu predikce (MacKinlay 1997) ve 05_testy.R
Rm_okno <- vynosy |> filter(datum %in% dny_odhadu) |> pull(all_of(trh))

odhad <- imap_dfr(modely, function(m, r) {
  k <- summary(m)$coefficients
  tibble(
    rada      = r,
    alfa      = k["(Intercept)", "Estimate"],
    alfa_se   = k["(Intercept)", "Std. Error"],
    alfa_p    = k["(Intercept)", "Pr(>|t|)"],
    beta      = k["Rm", "Estimate"],
    beta_se   = k["Rm", "Std. Error"],
    beta_t    = k["Rm", "t value"],
    beta_p    = k["Rm", "Pr(>|t|)"],
    r2        = summary(m)$r.squared,
    sigma     = summary(m)$sigma,             # sd reziduí (n − 2 stupňů volnosti)
    n         = nobs(m),
    okno_od   = min(dny_odhadu),
    okno_do   = max(dny_odhadu),
    Rm_prumer = mean(Rm_okno),
    Rm_ssq    = sum((Rm_okno - mean(Rm_okno))^2)
  )
})
write_csv(odhad, file.path(cesta_tabulky, "trzni_model_odhad.csv"))

# --- 2) Diagnostika -------------------------------------------------------------------
# Jeden řádek na test: statistika, p-hodnota, rozhodnutí při alfa = 0,05 a věta
# interpretace (podle toho, zda H0 zamítáme).
radek_testu <- function(rada, test, h0, h1, statistika, p, veta_zamitame, veta_nezamitame) {
  zamitame <- p < alfa
  tibble(rada, test, H0 = h0, H1 = h1, statistika = unname(statistika), p_hodnota = p,
         zamitame_H0 = zamitame,
         interpretace = if_else(zamitame, veta_zamitame, veta_nezamitame))
}

# a) ADF (tseries::adf.test: s konstantou a trendem, zpoždění k = (n − 1)^(1/3),
#    tj. 6 pro 250 dní). p-hodnoty jsou interpolované z tabulek a oříznuté na
#    interval [0,01; 0,99] -> "0,01" znamená p ≤ 0,01.
#    Log cenu v okně rekonstruujeme jako kumulovaný součet log výnosů (liší se od
#    skutečné log ceny jen o konstantu, na kterou je ADF test s konstantou necitlivý).
adf_rady <- c(setdiff(rady, "LS"), trh)   # LS je rozdíl výnosů, "cena" nemá smysl
adf <- map_dfr(adf_rady, function(r) {
  x <- vynosy |> filter(datum %in% dny_odhadu) |> pull(all_of(r))
  t_cena  <- suppressWarnings(adf.test(cumsum(x)))
  t_vynos <- suppressWarnings(adf.test(x))
  bind_rows(
    radek_testu(r, "ADF – log cena", "jednotkový kořen (nestacionarita)", "stacionarita",
                t_cena$statistic, t_cena$p.value,
                "Log cena je stacionární kolem trendu (u ceny akcie neobvyklé).",
                "Jednotkový kořen nezamítáme."),
    radek_testu(r, "ADF – výnos", "jednotkový kořen (nestacionarita)", "stacionarita",
                t_vynos$statistic, t_vynos$p.value,
                "Jednotkový kořen zamítáme; spolu s testem log ceny jsou výsledky v souladu s předpokladem, že logaritmické ceny jsou I(1) a výnosy stacionární.",
                "Jednotkový kořen ve výnosech nezamítáme – výnosy nejsou stacionární, model na výnosech je sporný.")
  )
})

# b)–f) Testy reziduí tržního modelu
diag_rezidui <- imap_dfr(modely, function(m, r) {
  e  <- residuals(m)
  dw <- dwtest(m, alternative = "two.sided")
  lb <- Box.test(e, lag = 10, type = "Ljung-Box")
  bp <- bptest(m)                                   # Koenker (studentizovaný)
  # White: pomocná regrese e^2 na Rm a Rm^2 (s jedním regresorem nejsou křížové členy)
  d  <- data.frame(R = model.frame(m)$R, Rm = model.frame(m)$Rm)
  wh <- bptest(R ~ Rm, varformula = ~ Rm + I(Rm^2), data = d)
  ar <- ArchTest(e, lags = 5)
  jb <- jarque.bera.test(e)
  bind_rows(
    radek_testu(r, "Durbin-Watson", "rezidua bez autokorelace 1. řádu", "autokorelace 1. řádu",
                dw$statistic, dw$p.value,
                "Rezidua jsou autokorelovaná (1. řád) → klasické směrodatné chyby mohou být zkreslené.",
                "Autokorelaci reziduí 1. řádu neprokazujeme."),
    radek_testu(r, "Ljung-Box (10)", "rezidua bez autokorelace do 10. řádu", "autokorelace do 10. řádu",
                lb$statistic, lb$p.value,
                "Rezidua jsou autokorelovaná do 10. řádu → klasické směrodatné chyby mohou být zkreslené.",
                "Autokorelaci reziduí do 10. řádu neprokazujeme."),
    radek_testu(r, "Breusch-Pagan", "homoskedasticita", "rozptyl závisí na Rm",
                bp$statistic, bp$p.value,
                "Rozptyl reziduí závisí na tržním výnosu (heteroskedasticita).",
                "Heteroskedasticitu závislou na tržním výnosu neprokazujeme."),
    radek_testu(r, "White", "homoskedasticita", "rozptyl závisí na Rm a Rm²",
                wh$statistic, wh$p.value,
                "Rozptyl reziduí závisí na tržním výnosu nebo jeho čtverci (heteroskedasticita).",
                "Heteroskedasticitu (White) neprokazujeme."),
    radek_testu(r, "ARCH LM (5)", "bez ARCH efektů", "ARCH efekty (shlukování volatility)",
                ar$statistic, ar$p.value,
                "Rezidua mají ARCH efekty (shlukování volatility) → GARCH robustnost.",
                "ARCH efekty neprokazujeme."),
    radek_testu(r, "Jarque-Bera", "normální rozdělení reziduí", "nenormální rozdělení",
                jb$statistic, jb$p.value,
                "Rezidua nejsou normálně rozdělená → t-test doplnit neparametrickým SQ testem.",
                "Normalitu reziduí nezamítáme.")
  )
})

diagnostika <- bind_rows(adf, diag_rezidui) |>
  mutate(rada = factor(rada, levels = c(rady, trh))) |>
  arrange(rada) |>
  mutate(rada = as.character(rada))
write_csv(diagnostika, file.path(cesta_tabulky, "diagnostika_trzni_model.csv"))

# Přehledová tabulka p-hodnot (řádky = testy, sloupce = řady) do práce
p_prehled <- diagnostika |>
  select(test, rada, p_hodnota) |>
  pivot_wider(names_from = rada, values_from = p_hodnota)
write_csv(p_prehled, file.path(cesta_tabulky, "diagnostika_p_hodnoty.csv"))

# --- Výpis do konzole ----------------------------------------------------------------
cat("\n=== Tržní model (trh = STOXX Europe 600) ===\n")
print(odhad |> select(rada, alfa, alfa_p, beta, beta_se, beta_p, r2, sigma, n), width = Inf)
cat("\n=== p-hodnoty diagnostických testů (alfa =", alfa, ") ===\n")
print(p_prehled |> mutate(across(-test, \(x) round(x, 3))), width = Inf)
cat("\nPočet řad, kde H0 zamítáme:\n")
print(diagnostika |> group_by(test) |>
        summarise(zamitnuto = sum(zamitame_H0), z = n(), .groups = "drop"))
