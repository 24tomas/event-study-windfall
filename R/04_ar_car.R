# =============================================================================
# 04_ar_car.R
# 1) Abnormální výnosy AR_it = R_it − (alfa_i + beta_i · R_mt) s parametry
#    tržního modelu z hlavního odhadovacího okna (03_model_diag.R).
# 2) Kumulované abnormální výnosy CAR = součet AR přes okna [0], [0,+1], [−1,0],
#    [−1,+1], [−5,+5] a [−5,−1] (kontrola úniku informací) pro všechny události.
#    Hlavní výsledky = krátká okna. U každého okna je uveden i vliv alfy
#    (alfa · počet dní): kladná alfa ČEZ snižuje CAR v [−5,+5] asi o 2,5 p. b. Nejde automaticky
#    o zkreslení, ale o riziko, že model do roku 2022 protahuje růst ČEZ z odhadovacího okna.
#    Okna se souběžnou zprávou (soubezne_zpravy v 00) mají příznaky
#    soubezna_firemni_zprava, jina_danova_udalost a makro_zprava.
# 3) Grafy CAR kolem událostí a popis ČEZ v létě 2022 (E0).
# Statistické testy (významnost AR a CAR) jsou až v 05_testy.R.
# Výstupy: data/clean/ar_denni.csv (AR pro všechny dny, vstup pro 05),
#          output/tables/{ar_udalosti,car_okna,car_prehled,car_prekryv_oken,
#          e0_popis}.csv, output/figures/car_*.png
# =============================================================================

source("R/00_nastaveni.R")
source("R/funkce.R")

vynosy   <- nacti_vynosy()
modely   <- readRDS(file.path(cesta_clean, "trzni_model_hlavni.rds"))
rady     <- names(modely)
kalendar <- vynosy$datum                      # obchodní dny PSE (seřazené)
stopifnot(!is.unsorted(kalendar, strictly = TRUE))

# Modely musí odpovídat aktuálnímu nastavení okna (jinak znovu spustit 03)
dny_odhadu <- okno_odhadu(vynosy)
zkontroluj_modely(modely, vynosy, dny_odhadu)

# --- 1) Abnormální výnosy ------------------------------------------------------------
ar <- imap_dfr(modely, \(m, r) spocti_ar(vynosy, m, r))
write_csv(ar, file.path(cesta_clean, "ar_denni.csv"))

# Kontroly výpočtu:
#  a) v odhadovacím okně se AR musí rovnat reziduím z lm()
#  b) OLS je lineární a LS = CEZ − BANKY -> AR_LS = AR_CEZ − AR_BANKY
kontrola_rez <- imap_dbl(modely, \(m, r) {
  ar_okno <- ar$AR[ar$rada == r & ar$datum %in% dny_odhadu]
  max(abs(ar_okno - unname(residuals(m))))
})
ar_siroce <- ar |> select(datum, rada, AR) |> pivot_wider(names_from = rada, values_from = AR)
kontrola_ls <- max(abs(ar_siroce$LS - (ar_siroce$CEZ - ar_siroce$BANKY)))
stopifnot(max(kontrola_rez) < 1e-10, kontrola_ls < 1e-10)

# --- 2) Okna událostí a CAR ----------------------------------------------------------
# Jeden řádek = řada × událost × relativní den t v rozsahu −5 až +5.
# CAR v tomto přehledu je kumulace od začátku okna (pro grafy).
ar_udalosti <- pmap_dfr(select(udalosti, id, t0), function(id, t0) {
  ar |>
    mutate(udalost = id, t = relativni_den(datum, kalendar, t0)) |>
    filter(t >= okno_graf[1], t <= okno_graf[2])
}) |>
  arrange(udalost, rada, t) |>
  group_by(udalost, rada) |>
  mutate(CAR_od_zacatku = cumsum(AR)) |>
  ungroup() |>
  relocate(udalost, rada, t, datum)
if (anyNA(ar_udalosti$AR)) stop("V oknech událostí chybí abnormální výnosy.")
write_csv(ar_udalosti, file.path(cesta_tabulky, "ar_udalosti.csv"))

alfy <- map_dbl(modely, \(m) coef(m)[["(Intercept)"]])

# CAR pro jednotlivá okna.
#   vliv_alfa    = alfa · počet dní: kolik model v okně očekává jen díky konstantě,
#                  tj. o kolik kladná alfa CAR snižuje
#   CAR_bez_alfa = CAR + vliv_alfa (stejná beta, konstanta se neodečítá)
car <- pmap_dfr(okna_car, function(okno, od, do) {
  ar_udalosti |>
    filter(t >= od, t <= do) |>
    group_by(udalost, rada) |>
    summarise(okno = okno, od = od, do = do, dni = n(), R_soucet = sum(R), CAR = sum(AR), .groups = "drop") |>
    mutate(dni_ma_byt = do - od + 1)
}) |>
  mutate(vliv_alfa    = unname(alfy[rada]) * dni,
         CAR_bez_alfa = CAR + vliv_alfa,
         rada         = factor(rada, levels = rady),
         okno         = factor(okno, levels = okna_car$okno)) |>
  left_join(select(udalosti, udalost = id, t0, typ, hlavni_udalost, tyka_se, smer), by = "udalost") |>
  mutate(pmap_dfr(list(rada = as.character(rada), id = udalost, t0 = t0, od = od, do = do),
                  zpravy_okna, kalendar = kalendar)) |>
  arrange(match(udalost, udalosti$id), rada, okno)
stopifnot(all(car$dni == car$dni_ma_byt))
car <- car |>
  select(udalost, t0, typ, smer, hlavni_udalost, tyka_se, rada, okno, od, do, dni, R_soucet, CAR,
         vliv_alfa, CAR_bez_alfa, soubezna_firemni_zprava, jina_danova_udalost,
         makro_zprava, zkresleno, zpravy_v_okne)
write_csv(car, file.path(cesta_tabulky, "car_okna.csv"))

# Přehled do práce: CAR v %, sloupce = okna; hvězdička by se pletla s významností,
# proto je označení zkreslených oken ve zvláštním sloupci
car_prehled <- car |>
  mutate(CAR_pct = round(100 * CAR, 2)) |>
  select(udalost, t0, rada, okno, CAR_pct) |>
  pivot_wider(names_from = okno, values_from = CAR_pct) |>
  left_join(car |> filter(zkresleno) |> group_by(udalost, rada) |>
              summarise(zkreslena_okna = paste(okno, collapse = " "), .groups = "drop"),
            by = c("udalost", "rada"))
write_csv(car_prehled, file.path(cesta_tabulky, "car_prehled.csv"))

# Překryv oken [−5,+5]: události blíž než 11 obchodních dní sdílejí některé dny,
# jejich CAR v dlouhém okně proto nejsou nezávislé (další důvod pro krátká okna).
prekryv <- expand_grid(a = udalosti$id, b = udalosti$id) |>
  filter(match(a, udalosti$id) < match(b, udalosti$id)) |>
  mutate(vzdalenost_dni = match(udalosti$t0[match(b, udalosti$id)], kalendar) -
                          match(udalosti$t0[match(a, udalosti$id)], kalendar),
         spolecne_dny_dlouhe_okno  = pmax(0, 11 - vzdalenost_dni),   # [−5,+5]
         spolecne_dny_kratke_okno  = pmax(0, 3 - vzdalenost_dni)) |> # [−1,+1]
  filter(spolecne_dny_dlouhe_okno > 0)
write_csv(prekryv, file.path(cesta_tabulky, "car_prekryv_oken.csv"))

# --- 3) Popis E0: ČEZ v létě 2022 ----------------------------------------------------
# Jednoduchý výnos v % jde přímo porovnat se zprávami v médiích (log výnos je
# u velkých propadů zápornější: ln(1 − 0,109) = −0,116).
e0_popis <- e0_kontext |>
  left_join(filter(ar, rada == "CEZ"), by = "datum") |>
  left_join(transmute(ar_siroce, datum, AR_BANKY = BANKY), by = "datum") |>
  transmute(datum, popis,
            CEZ_vynos_pct = 100 * (exp(R) - 1),
            CEZ_AR_pct    = 100 * AR,
            BANKY_AR_pct  = 100 * AR_BANKY)
write_csv(e0_popis, file.path(cesta_tabulky, "e0_popis.csv"))

# --- 4) Grafy ----------------------------------------------------------------------------
# Řady se liší barvou i tvarem bodu a typem čáry (čitelné i v černobílém tisku).
popisky <- c(CEZ = "ČEZ", BANKY = "Portfolio bank (KB + Moneta)", VIG = "VIG (placebo)")
barvy   <- c(CEZ = "#257de0", BANKY = "#f47230", VIG = "#00b894")
tvary   <- c(CEZ = 16, BANKY = 17, VIG = 15)
cary    <- c(CEZ = "solid", BANKY = "solid", VIG = "22")
procenta <- scales::label_number(scale = 100, suffix = " %", decimal.mark = ",",
                                 style_negative = "minus")
datum_cz <- \(d) paste0(day(d), ". ", month(d), ". ", year(d))

vzhled <- theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(colour = "grey90", linewidth = 0.3),
        strip.text = element_text(face = "bold", hjust = 0),
        legend.position = "top", legend.justification = "left",
        plot.background = element_rect(fill = "white", colour = NA))

# CAR kumulovaný od t = −5; stejná osa y ve všech panelech -> události jdou porovnat
graf_car <- function(ids, ncol = 2) {
  nadpisy <- udalosti |>
    mutate(nadpis = paste0(id, " – ", datum_cz(t0),
                           if_else(typ == "oficialni", " (oficiální", " (neoficiální"),
                           if_else(smer > 0, ", pozitivní)", ")")))
  panely <- nadpisy |> filter(id %in% ids) |> mutate(panel = factor(id, levels = nadpisy$id, labels = nadpisy$nadpis))
  # U E1 vyznačit den úniku (t = −1) i den, kdy se do cen promítlo oznámení MF (t = 0)
  e1_popis <- panely |> filter(id == "E1") |> select(panel) |>
    expand_grid(tibble(t = c(-1, 0), popis = c("únik\n6. 10.", "oznámení\n6. 10. večer"), hjust = c(1.1, -0.08)))
  ar_udalosti |>
    filter(udalost %in% ids, rada %in% names(popisky)) |>
    mutate(panel = factor(udalost, levels = nadpisy$id, labels = nadpisy$nadpis),
           rada  = factor(rada, levels = names(popisky))) |>
    ggplot(aes(t, CAR_od_zacatku, colour = rada, shape = rada, linetype = rada)) +
    geom_hline(yintercept = 0, colour = "grey60", linewidth = 0.3) +
    geom_vline(xintercept = 0, colour = "grey60", linewidth = 0.3, linetype = "42") +
    geom_vline(data = filter(e1_popis, t < 0), aes(xintercept = t), colour = "grey60", linewidth = 0.3, linetype = "12") +
    geom_text(data = e1_popis, aes(x = t, label = popis, hjust = hjust), y = -Inf, vjust = -0.25, size = 2.6,
              lineheight = 0.9, colour = "grey30", inherit.aes = FALSE) +
    geom_line(linewidth = 0.7) +
    geom_point(size = 1.7) +
    facet_wrap(~ panel, ncol = ncol, axes = "all_x") +
    scale_colour_manual(values = barvy, labels = popisky, name = NULL) +
    scale_shape_manual(values = tvary, labels = popisky, name = NULL) +
    scale_linetype_manual(values = cary, labels = popisky, name = NULL) +
    scale_x_continuous(breaks = okno_graf[1]:okno_graf[2],
                       labels = \(x) sub("-", "−", x)) +
    scale_y_continuous(labels = procenta) +
    labs(x = "Obchodní den vůči události (t = 0)", y = "CAR kumulovaný od t = −5") +
    vzhled
}

ggsave(file.path(cesta_grafy, "car_hlavni_udalosti.png"),
       graf_car(udalosti$id[udalosti$hlavni_udalost]),
       width = 17, height = 18, units = "cm", dpi = 300)
ggsave(file.path(cesta_grafy, "car_doplnkove_udalosti.png"),
       graf_car(udalosti$id[!udalosti$hlavni_udalost]),
       width = 17, height = 18, units = "cm", dpi = 300)

# Kumulovaný AR ČEZ přes léto 2022. Za ~60 dní se alfa nasčítá na víc než 10 p. b.,
# proto ukazujeme i variantu bez alfy; graf je popisný, ne test.
e0_data <- ar |>
  filter(rada == "CEZ", datum >= e0_graf_od, datum <= e0_graf_do) |>
  mutate(`Tržní model` = cumsum(AR),
         `Tržní model bez odečtení α` = cumsum(AR + alfy[["CEZ"]])) |>
  pivot_longer(starts_with("Tržní"), names_to = "varianta", values_to = "CAR")
e0_svisle <- udalosti |> filter(t0 >= e0_graf_od, t0 <= e0_graf_do)

graf_e0 <- ggplot(e0_data, aes(datum, CAR)) +
  geom_hline(yintercept = 0, colour = "grey60", linewidth = 0.3) +
  geom_vline(data = e0_svisle, aes(xintercept = t0), colour = "grey50",
             linewidth = 0.3, linetype = "42") +
  geom_text(data = e0_svisle, aes(x = t0, y = Inf, label = id), vjust = 1.2,
            hjust = -0.15, size = 3, colour = "grey30") +
  geom_line(aes(linetype = varianta), colour = barvy[["CEZ"]], linewidth = 0.7) +
  scale_linetype_manual(values = c("solid", "22"), name = NULL) +
  scale_x_date(date_breaks = "2 weeks", labels = \(d) paste0(day(d), ". ", month(d), ".")) +
  scale_y_continuous(labels = procenta, expand = expansion(mult = c(0.05, 0.12))) +
  labs(x = NULL, y = paste0("Kumulovaný AR ČEZ od ", datum_cz(e0_graf_od))) +
  vzhled
ggsave(file.path(cesta_grafy, "car_cez_leto2022.png"), graf_e0,
       width = 17, height = 9, units = "cm", dpi = 300)

# --- Výpis do konzole ------------------------------------------------------------------
cat("\nKontroly: max |AR − reziduum| v okně =", format(max(kontrola_rez), digits = 2),
    "| max |AR_LS − (AR_CEZ − AR_BANKY)| =", format(kontrola_ls, digits = 2), "\n")
cat("\n=== CAR v % (hlavní události) ===\n")
print(car_prehled |> filter(udalost %in% udalosti$id[udalosti$hlavni_udalost]), n = Inf, width = Inf)
cat("\n=== CAR v % (doplňkové události) ===\n")
print(car_prehled |> filter(!udalost %in% udalosti$id[udalosti$hlavni_udalost]), n = Inf, width = Inf)
cat("\n=== Vliv alfy v oknech (p. b.) ===\n")
print(car |> filter(udalost == "E1") |> mutate(vliv = round(100 * vliv_alfa, 2)) |>
        select(rada, okno, vliv) |> pivot_wider(names_from = okno, values_from = vliv), width = Inf)
cat("\n=== Události s překrývajícími se okny [−5,+5] ===\n"); print(prekryv)
cat("\n=== ČEZ v létě 2022 (E0) ===\n"); print(e0_popis, width = Inf)
