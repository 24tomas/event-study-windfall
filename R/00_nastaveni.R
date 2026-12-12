# =============================================================================
# 00_nastaveni.R
# Všechny parametry analýzy na jednom místě: tickery, období, data událostí,
# odhadovací okna a okna pro CAR. Ostatní skripty tento soubor načítají přes
# source("R/00_nastaveni.R") a nic z toho si samy nedefinují.
# =============================================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(lubridate)
})

# --- Cesty --------------------------------------------------------------------
cesta_raw     <- "data/raw"
cesta_clean   <- "data/clean"
cesta_grafy   <- "output/figures"
cesta_tabulky <- "output/tables"

for (p in c(cesta_raw, cesta_clean, cesta_grafy, cesta_tabulky)) {
  dir.create(p, recursive = TRUE, showWarnings = FALSE)
}

# --- Tickery (Yahoo Finance; hlavní tržní index z Investing.com) ---------------
# role: "hlavni" = testované firmy, "rozsireni" = Erste (uvádět zvlášť),
#       "placebo" = VIG, Philip Morris ČR, "kandidat_placebo" = vyřazení kandidáti,
#       "trh" = tržní index / benchmark, "srovnani" = jen pro kontrolu dat
tickery <- tribble(
  ~ticker,    ~nazev,                            ~role,       ~burza,  ~mena,
  "CEZ.PR",   "ČEZ",                             "hlavni",    "PSE",   "CZK",
  "KOMB.PR",  "Komerční banka",                  "hlavni",    "PSE",   "CZK",
  "MONET.PR", "Moneta Money Bank",               "hlavni",    "PSE",   "CZK",
  "ERBAG.PR", "Erste Group (pražská kotace)",    "rozsireni", "PSE",   "CZK",
  "^STOXX",   "STOXX Europe 600 (Yahoo, jen srovnání s Investing.com)",
                                                 "srovnani",  "STOXX", "EUR",
  "EXSA.DE",  "iShares STOXX Europe 600 (ETF)",  "trh",       "XETRA", "EUR",
  "EXV1.DE",  "iShares STOXX Europe 600 Banks",  "trh",       "XETRA", "EUR",
  "EURCZK=X", "Kurz EUR/CZK",                    "kurz",      "FX",    "CZK",
  # Placebo a kandidáti na placebo (akcie z PX, kterých se daň netýká). Všechny
  # se stahují, aby byl výběr placeba reprodukovatelný (likvidita v 02_cisteni.R).
  "VIG.PR",   "Vienna Insurance Group",          "placebo",          "PSE", "CZK",
  "TABAK.PR", "Philip Morris ČR",                "placebo",          "PSE", "CZK",
  "KOFOL.PR", "Kofola ČeskoSlovensko (vyřazeno: 22 % nulových výnosů, krok ceny 1 Kč)",
                                                 "kandidat_placebo", "PSE", "CZK",
  "COLT.PR",  "Colt CZ Group (jen pro srovnání, vyloučeno: zbrojní rally 2022)",
                                                 "kandidat_placebo", "PSE", "CZK",
  "PEN.PR",   "Photon Energy (jen pro srovnání, vyloučeno: výrobce elektřiny, odvod z nadměrných tržeb)",
                                                 "kandidat_placebo", "PSE", "CZK"
)
tickery <- tickery |>
  mutate(zdroj = "yahoo") |>
  # Hlavní tržní index: STOXX Europe 600 z Investing.com (ruční export, viz níže).
  # Yahoo (^STOXX) má mezery (13. 5. 2021, 24. 5. 2021, 26. 5., 6. 6. a 1. 8. 2022).
  add_row(ticker = "STOXX600", nazev = "STOXX Europe 600 (Investing.com)",
          role = "trh", burza = "STOXX", mena = "EUR", zdroj = "investing") |>
  # PX (cenový index PSE) z API pražské burzy – jen robustnost (PX je dominován
  # zkoumanými firmami). burza = "PSE-index", aby se nepočítal mezi akcie.
  add_row(ticker = "PX", nazev = "Index PX (API pse.cz)",
          role = "trh", burza = "PSE-index", mena = "CZK", zdroj = "pse")

# Pozn.: O2 Czech Republic, Avast a Gevorkyan na Yahoo nejsou (a jako placebo by
# se nehodily: nabídka PPF na odkup O2, převzetí Avastu, Gevorkyan na burze až
# od prosince 2021 -> krátká historie pro odhadovací okno).

# Akcie s dividendou v EUR: Yahoo u pražské kotace (v CZK) odečítá dividendu
# v EUR, jako by byla v CZK -> upravené ceny dividendu téměř nezohledňují.
# 02_cisteni.R dividendu přepočte kurzem EUR/CZK a upravené ceny dopočítá znovu.
tickery_dividenda_eur <- c("ERBAG.PR", "VIG.PR")
kurz_eurczk <- "EURCZK=X"

# Dividendy, které Yahoo vynechal: doplní se ručně se zdrojem a 02_cisteni.R
# podle nich přepočte upravené ceny. ex_den = první obchodní den bez nároku na
# dividendu (rozhodný den − 1 obchodní den).
dividendy_rucne <- tribble(
  ~ticker,   ~ex_den,               ~dividenda_czk, ~zdroj,
  "KOMB.PR", as.Date("2021-11-10"), 23.86,
    "KB: dividenda z nerozděleného zisku, valná hromada per rollam 2. 11. 2021, rozhodný den 11. 11. 2021, výplata 3. 12. 2021"
)

# Hlavní tržní index (tržní model) a robustnostní benchmarky
trh_hlavni      <- "STOXX600"  # z Investing.com, soubor níže
soubor_stoxx_investing <- file.path(cesta_raw, "stoxx600_investing.csv")
trh_etf_stoxx   <- "EXSA.DE"   # ETF na STOXX 600: doplnění zastaralých hodnot STOXX
trh_sektor_bank <- "EXV1.DE"
# PX: na Yahoo není -> API pražské burzy (stránkované po 10 záznamech, od 1)
soubor_px <- file.path(cesta_raw, "px_pse.csv")
px_api    <- "https://www.pse.cz/api/indexes?page=%d&indexName=PX&dateFrom=%s&dateTo=%s"
px_od     <- as.Date("2020-11-30")

# Placebo firmy: VIG = nejméně nulových výnosů z nezdaněných akcií a zároveň
# finanční firma mimo daň (kontrola na šoky celému finančnímu sektoru);
# TABAK = nejvyšší obrat v Kč a nejnižší Amihudova nelikvidita. Zdůvodnění:
# output/tables/nulove_vynosy_souhrn.csv a CLAUDE.md.
placebo_hlavni     <- "VIG.PR"
placebo_doplnkove  <- "TABAK.PR"

# Portfolia (stejné váhy)
portfolio_banky <- c("KOMB.PR", "MONET.PR")

# --- Období ---------------------------------------------------------------------
# Analyzované období je 1. 1. 2021 – 31. 12. 2022. Stahujeme o měsíc dřív, aby
# existovala cena z posledního obchodního dne roku 2020 a šel spočítat výnos
# za první obchodní den roku 2021 (potřeba pro robustnostní okno "rok 2021").
obdobi_od      <- as.Date("2021-01-01")
obdobi_do      <- as.Date("2022-12-31")
stahovani_od   <- as.Date("2020-12-01")
stahovani_do   <- as.Date("2023-01-01")   # Yahoo bere konec jako "do" (exkluzivně)

# --- Události -------------------------------------------------------------------
# t = 0 = obchodní den, kdy se zpráva mohla promítnout do cen (PSE zavírá 16:20;
# zpráva po uzávěrce -> následující obchodní den). Zdroje: MF, ČTK, ČT24.
# tyka_se: "energetika" = zpráva se týkala jen energetických firem (banky jsou
# v ten den přirozená kontrolní skupina), "vse" = energetika i banky.
# E0a–E0c jsou datované ze zpráv v médiích (ne z dat), zdroje viz CLAUDE.md.
udalosti <- tribble(
  ~id,    ~typ,          ~t0,                     ~hlavni, ~tyka_se,     ~popis,
  "E0a",  "neoficialni", as.Date("2022-06-27"),   TRUE,    "energetika", "26. 6. 2022 (ne): anketa ČT, 4 z 5 koaličních stran pro 25% sektorovou daň",
  "E0b",  "neoficialni", as.Date("2022-08-01"),   TRUE,    "energetika", "30. 7. 2022 (so): Fiala pro ČT – energetické firmy se musí o zisky podělit",
  "E0c1", "neoficialni", as.Date("2022-08-10"),   FALSE,   "vse",        "10. 8. 2022 dopoledne: Stanjura na CNN Prima „vážně zvažujeme“ (doplňkově)",
  "E0c2", "neoficialni", as.Date("2022-08-19"),   FALSE,   "vse",        "19. 8. 2022: energetika, banky + třetí sektor (doplňkově)",
  "E1",   "oficialni",   as.Date("2022-10-07"),   TRUE,    "vse",        "6. 10. 2022 17:47: MF/Stanjura oznámil návrh a parametry daně",
  "E2",   "neoficialni", as.Date("2022-10-19"),   TRUE,    "vse",        "18. 10. večer: koalice/Richterová – daň i za rok 2022; 19. 10. dementi",
  "E2b",  "neoficialni", as.Date("2022-10-26"),   FALSE,   "vse",        "26. 10. 2022: Sněmovna se nepřiklonila k dani už za rok 2022 (pozitivní zpráva, doplňkově; Fio 27. 10. 2022)",
  "E3",   "oficialni",   as.Date("2022-11-04"),   TRUE,    "vse",        "4. 11. 2022: schválení Poslaneckou sněmovnou",
  "E4a",  "oficialni",   as.Date("2022-11-24"),   FALSE,   "vse",        "24. 11. 2022: schválení Senátem (příloha)",
  "E4b",  "oficialni",   as.Date("2022-11-28"),   FALSE,   "vse",        "28. 11. 2022: podpis prezidentem (příloha)"
)
# Očekávaný směr reakce: −1 = špatná zpráva pro firmy (H1), +1 = dobrá (jen E2b).
# Určen podle obsahu zprávy, ne podle dat; používá ho jednostranný test v 05.
udalosti <- udalosti |> mutate(smer = if_else(id == "E2b", 1, -1))

# Souběžné zprávy v oknech událostí (zdroje: Fio ranní přehledy, ČTK; viz CLAUDE.md).
# Okno, do kterého takový den padne, se ve výstupech 04 a 05 označí jako zkreslené.
# rady = řady, kterých se zpráva týká (LS = ČEZ − banky, dědí zkreslení obou stran).
soubezne_zpravy <- tribble(
  ~datum,                ~rady,                                           ~zprava,
  as.Date("2022-06-23"), c("CEZ", "LS"),                                  "den po projevu o možném rozdělení ČEZ",
  as.Date("2022-06-28"), c("CEZ", "LS"),                                  "valná hromada ČEZ (dividenda 48 Kč)",
  as.Date("2022-10-04"), c("KOMB", "BANKY", "LS"),                        "návrh dividendy KB 55,50 Kč",
  as.Date("2022-10-06"), c("CEZ", "KOMB", "MONET", "BANKY", "LS", "ERBAG"), "únik: daň 60 % pro 6 největších bank, ČEZ se „národnímu“ řešení zatím vyhne",
  # Moneta ten den výsledky nezveřejnila, ale jde o zprávu o sektoru -> označit také
  as.Date("2022-11-04"), c("KOMB", "MONET", "BANKY", "LS", "ERBAG"),      "výsledky KB a Erste za 3Q 2022",
  as.Date("2022-11-10"), c("CEZ", "LS"),                                  "výsledky ČEZ za 3Q 2022"
) |>
  unnest_longer(rady, values_to = "rada")

# Období pro kontrolu volatility v 05_testy.R: dny červen–prosinec 2022 mimo okna
# [−5,+5] všech událostí (květen vynechán kvůli debatě o zestátnění ČEZ)
volatilita_od <- as.Date("2022-06-01")

# Popisný graf kumulovaného AR ČEZ přes léto 2022 (kontext k E0a–E0c)
e0_graf_od <- as.Date("2022-06-09")
e0_graf_do <- as.Date("2022-08-31")
# Souběžné zprávy o ČEZ v okolí E0a/E0b (jen popis v 04_ar_car.R, netestují se).
# Zdroje viz CLAUDE.md; dny jsou vybrané podle zpráv, ne podle pohybů v datech.
e0_kontext <- tribble(
  ~datum,                  ~popis,
  as.Date("2022-06-23"),   "den po Fialově projevu o možném rozdělení ČEZ (22. 6. večer)",
  as.Date("2022-06-27"),   "E0a: anketa ČT o sektorové dani (26. 6.)",
  as.Date("2022-06-28"),   "valná hromada ČEZ (dividenda 48 Kč); večer Stanjura k dani",
  as.Date("2022-07-01"),   "ex-dividend den ČEZ (48 Kč)",
  as.Date("2022-08-01"),   "E0b: Fiala pro ČT o zdanění mimořádných zisků (30. 7.)",
  as.Date("2022-08-10"),   "E0c1: Stanjura „vážně zvažujeme“",
  as.Date("2022-08-19"),   "E0c2: energetika, banky + třetí sektor"
)

# --- Odhadovací okna ------------------------------------------------------------
# Stejné parametry pro všechny události. Okno končí před květnovou debatou
# o zestátnění ČEZ i před prvními zmínkami o dani.
odhad_konec      <- as.Date("2022-04-29")
odhad_delka      <- 250                      # hlavní varianta (obchodní dny)
odhad_delka_rob  <- 120                      # robustnost
odhad_rok2021    <- c(as.Date("2021-01-01"), as.Date("2021-12-31"))  # robustnost

# --- Okna událostí (relativní obchodní dny vůči t = 0) --------------------------
okna_car <- tribble(
  ~okno,       ~od, ~do,
  "[0]",        0,   0,
  "[0,+1]",     0,   1,
  "[-1,+1]",   -1,   1,
  "[-5,+5]",   -5,   5,
  "[-5,-1]",   -5,  -1     # kontrola úniku informací
)
okno_graf <- c(-5, 5)      # rozsah grafů CAR

# --- Ostatní ----------------------------------------------------------------------
alfa <- 0.05               # hladina významnosti
set.seed(20221007)         # pro placebo dny a další náhodné kroky
