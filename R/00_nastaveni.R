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
# t = 0 = obchodní den, kdy se zpráva mohla promítnout do cen Na PSE se
# obchoduje kontinuálně do 16:10, závěrečný kurz určí závěrečná aukce do cca 16:15;
# zpráva po stanovení závěrečného kurzu -> následující obchodní den. Zdroje: MF, ČTK, ČT24.
# tyka_se: "energetika" = zpráva se týkala jen energetických firem (banky jsou
# v ten den přirozená kontrolní skupina), "vse" = energetika i banky.
# hlavni_udalost: jen rozdělení grafů (hlavní / doplňkové události); které testy patří
# k hypotézám, určují výhradně rodiny testů na konci souboru.
# E0a–E0c jsou datované ze zpráv v médiích (ne z dat), zdroje viz CLAUDE.md.
# Kritérium výběru: zpráva měnila pravděpodobnost, rozsah, sazbu nebo časovou působnost daně
# a má doložený zdroj nezávisle na pohybu cen. Nejde o formální předregistraci (CLAUDE.md, sekce 7).
udalosti <- tribble(
  ~id,    ~typ,          ~t0,                     ~hlavni_udalost, ~tyka_se, ~popis,
  "E0a",  "neoficialni", as.Date("2022-06-27"),   TRUE,    "energetika", "26. 6. 2022 (ne), anketa ČT: čtyři z pěti koaličních stran připustily možnost sektorového zdanění energetických společností; diskutovaný návrh Pirátů počítal se sazbou až 25 %",
  "E0b",  "neoficialni", as.Date("2022-08-01"),   TRUE,    "energetika", "30. 7. 2022 (so): Fiala pro ČT – energetické firmy se musí o zisky podělit",
  "E0c1", "neoficialni", as.Date("2022-08-10"),   FALSE,   "vse",        "10. 8. 2022 dopoledne: Stanjura na CNN Prima „vážně zvažujeme“ (doplňkově)",
  "E0c2", "neoficialni", as.Date("2022-08-19"),   FALSE,   "vse",        "19. 8. 2022: energetika, banky + třetí sektor (doplňkově)",
  "E1",   "oficialni",   as.Date("2022-10-07"),   TRUE,    "vse",        "6. 10. 2022 17:47: MF/Stanjura oznámil návrh a parametry daně",
  "E2",   "neoficialni", as.Date("2022-10-19"),   TRUE,    "vse",        "18. 10. večer: koalice/Richterová – daň i za rok 2022; 19. 10. v 16:07 obrat stanoviska vlády",
  "E2b",  "neoficialni", as.Date("2022-10-26"),   FALSE,   "vse",        "26. 10. 2022: Sněmovna se nepřiklonila k dani už za rok 2022 – změna očekávání ohledně konečné podoby a časové působnosti daně (pozitivní, doplňkově; Fio 27. 10. 2022)",
  "E3",   "oficialni",   as.Date("2022-11-04"),   TRUE,    "vse",        "4. 11. 2022: schválení Poslaneckou sněmovnou",
  "E4a",  "oficialni",   as.Date("2022-11-25"),   FALSE,   "vse",        "24. 11. 2022 večer: schválení Senátem po uzávěrce (poslední hlasování před přerušením v 17:48) -> t = 0 je 25. 11. (příloha)",
  "E4b",  "oficialni",   as.Date("2022-11-28"),   FALSE,   "vse",        "28. 11. 2022: podpis prezidentem (příloha)"
)
# Očekávaný směr reakce: −1 = špatná zpráva pro firmy (H1), +1 = dobrá (jen E2b).
# Určen podle obsahu zprávy, ne podle dat; používá ho jednostranný test v 05.
udalosti <- udalosti |> mutate(smer = if_else(id == "E2b", 1, -1))

# Souběžné zprávy v oknech událostí (zdroje: Fio ranní přehledy, ČTK, Patria, výsledkové
# kalendáře firem a ČNB; viz CLAUDE.md). Okno, do kterého takový den padne, dostane ve
# výstupech 04 a 05 příznak podle typu zprávy:
#   "firemni" -> soubezna_firemni_zprava (výsledky, dividendy, valná hromada)
#   "danova"  -> jina_danova_udalost (jiná zpráva o dani; navíc se příznak nastaví
#                automaticky, když je v okně jiná zkoumaná událost z tabulky `udalosti`)
#   "makro"   -> makro_zprava (rozhodnutí ČNB, nařízení EU k cenám energií; týká se všech řad)
# rady = řady, kterých se zpráva týká: firma sama, portfolio bank, které ji obsahuje,
# a LS = ČEZ − banky, které dědí zprávy obou stran.
rady_zdanene <- c("CEZ", "KOMB", "MONET", "BANKY", "LS", "ERBAG")
rady_vse     <- c(rady_zdanene, "VIG", "TABAK")
soubezne_zpravy <- tribble(
  ~datum,                ~typ,      ~rady,                           ~zprava,
  as.Date("2022-06-23"), "firemni", c("CEZ", "LS"),                  "den po projevu o možném rozdělení ČEZ",
  as.Date("2022-06-28"), "firemni", c("CEZ", "LS"),                  "valná hromada ČEZ (dividenda 48 Kč)",
  as.Date("2022-07-28"), "firemni", c("MONET", "BANKY", "LS"),       "výsledky Monety za 2Q 2022",
  as.Date("2022-08-01"), "firemni", "ERBAG",                         "výsledky Erste za 2Q 2022",
  as.Date("2022-08-03"), "firemni", c("KOMB", "BANKY", "LS"),        "výsledky KB za 2Q 2022",
  as.Date("2022-08-04"), "makro",   rady_vse,                        "rozhodnutí ČNB o sazbách",
  as.Date("2022-08-09"), "firemni", c("CEZ", "LS"),                  "výsledky ČEZ za 2Q 2022",
  as.Date("2022-08-18"), "firemni", "VIG",                           "výsledky VIG",
  as.Date("2022-10-04"), "firemni", c("KOMB", "BANKY", "LS"),        "návrh dividendy KB 55,50 Kč",
  as.Date("2022-10-06"), "danova",  rady_zdanene,                    "únik: daň 60 % pro 6 největších bank, ČEZ se „národnímu“ řešení zatím vyhne",
  # politická dohoda Rady byla známá už 30. 9., 6. 10. šlo o formální přijetí
  as.Date("2022-10-06"), "makro",   rady_vse,                        "Rada EU formálně přijala nouzová opatření k cenám energií (nařízení 2022/1854)",
  as.Date("2022-10-19"), "danova",  rady_zdanene,                    "obrat stanoviska vlády k dani za rok 2022 (Patria 16:07, před závěrečnou aukcí)",
  as.Date("2022-10-27"), "firemni", c("MONET", "BANKY", "LS"),       "výsledky Monety za 3Q 2022",
  as.Date("2022-11-03"), "makro",   rady_vse,                        "rozhodnutí ČNB o sazbách",
  # Moneta 4. 11. výsledky nezveřejnila, ale výsledky dvou bank najednou jsou zprávou
  # o celém sektoru -> výjimečně označit také
  as.Date("2022-11-04"), "firemni", c("KOMB", "MONET", "BANKY", "LS", "ERBAG"), "výsledky KB a Erste za 3Q 2022",
  as.Date("2022-11-10"), "firemni", c("CEZ", "LS"),                  "výsledky ČEZ za 3Q 2022"
) |>
  unnest_longer(rady, values_to = "rada")

# Období pro kontroly volatility v 05_testy.R: dny od 1. 6. 2022 mimo okna [−5,+5]
# všech událostí (květen vynechán kvůli debatě o zestátnění ČEZ).
#   ex post: všechny takové dny do konce roku 2022
#   ex ante: jen ty, které předcházejí dané události; pod min_dni_ex_ante = nespolehlivé
volatilita_od   <- as.Date("2022-06-01")
min_dni_ex_ante <- 20

# Dny mimo vybraná okna událostí nejsou „čisté“: v září 2022 vyšly další zprávy o dani
# a o cenách energií. Z placeba je NEVYŘAZUJEME (vybírat dny podle zpráv až po výsledcích by
# zkreslilo četnost zamítnutí), jen je vypíšeme, aby šlo zamítnutí v těchto dnech vysvětlit.
# První tři dny vybral oponentský posudek, 14. 9. byl doplněn při dohledávání zdrojů.
placebo_zpravy <- tribble(
  ~datum,                ~zprava, ~zdroj,
  as.Date("2022-09-07"), "předsedkyně Evropské komise představila pět okamžitých opatření k cenám energií (mj. strop příjmů levných zdrojů a solidární příspěvek)",
    "Zastoupení Evropské komise v ČR, tiskové prohlášení 7. 9. 2022",
  as.Date("2022-09-08"), "MF dokončuje návrh mimořádné daně: energetika, petrochemie a banky, roky 2023–2025",
    "E15, 8. 9. 2022, 10:48",
  as.Date("2022-09-13"), "reakce na vládní cenové stropy na elektřinu a plyn oznámené 12. 9. večer",
    "ČTK / oEnergetice.cz, 13. 9. 2022, 12:58",
  as.Date("2022-09-14"), "návrh Evropské komise: strop příjmů 180 EUR/MWh a příspěvek fosilních firem",
    "ČTK / oEnergetice.cz, 14. 9. 2022, 12:38"
)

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
  "[-1,0]",    -1,   0,     # u E1 únik 6. 10. i oznámení 7. 10. (kumulovaná reakce)
  "[-1,+1]",   -1,   1,
  "[-5,+5]",   -5,   5,
  "[-5,-1]",   -5,  -1     # kontrola úniku informací
)
okno_graf <- c(-5, 5)      # rozsah grafů CAR

# --- Ostatní ----------------------------------------------------------------------
alfa <- 0.05               # hladina významnosti

# --- Rodiny testů (Holmova korekce v každé zvlášť, 05_testy.R) ----------------------
# Kombinace firem a událostí podle plánu zapsaného v CLAUDE.md v commitu 0712943
# (11. 12. 2026, 18:11), tj. před prvním výpočtem AR. Až později byla přidána Holmova
# korekce a zúžení na okna [0] a [0,+1] (plán uváděl i [−1,+1] a [−5,+5]; varianta se
# všemi čtyřmi okny je v testy_h1_holm_citlivost.csv).
# Testy mimo rodiny (E2b, E4, ČEZ u E0c, Erste, ostatní okna) jsou doplňkové.
okna_rodin <- c("[0]", "[0,+1]")
banky_vse  <- c("KOMB", "MONET", "BANKY")

# H1: ČEZ a banky u E1–E3, ČEZ navíc E0a a E0b, banky E0c -> 20 kombinací × 2 okna = 40
plan_h1 <- bind_rows(
  expand_grid(rada = c("CEZ", banky_vse), udalost = c("E1", "E2", "E3")),
  expand_grid(rada = "CEZ",               udalost = c("E0a", "E0b")),
  expand_grid(rada = banky_vse,           udalost = c("E0c1", "E0c2"))
)
rodina_h1 <- expand_grid(plan_h1, okno = okna_rodin)
# H2: long-short portfolio u E1 a E2 -> 4 testy
rodina_h2 <- expand_grid(rada = "LS", udalost = c("E1", "E2"), okno = okna_rodin)
# H3: F-testy E2 = E1 a E2 = E3 pro ČEZ, KB, Monetu a portfolio bank -> 16 testů
rodina_h3 <- expand_grid(rada = c("CEZ", banky_vse), srovnani = c("E1", "E3"), okno = okna_rodin)
# Kontrolní rodina (čekáme NEvýznamnost): banky u zpráv jen o energetice (E0a, E0b)
# a placebo firmy u všech událostí z rodiny H1 -> 12 + 28 = 40 testů
rodina_kontrolni <- bind_rows(
  expand_grid(rada = banky_vse,          udalost = c("E0a", "E0b"),         okno = okna_rodin),
  expand_grid(rada = c("VIG", "TABAK"),  udalost = unique(plan_h1$udalost), okno = okna_rodin)
)
# Citlivostní varianta H1 (12 testů): ČEZ × E0a, E0b, E1, E2 a portfolio bank × E1, E2
# (banky u E0a a E0b jsou kontrolní skupina, do H1 nepatří); byla stanovena až po první
# verzi výsledků, proto není hlavní
rodina_h1_12 <- bind_rows(
  expand_grid(rada = "CEZ",   udalost = c("E0a", "E0b", "E1", "E2"), okno = okna_rodin),
  expand_grid(rada = "BANKY", udalost = c("E1", "E2"),               okno = okna_rodin)
)
# --- Doplňky (06a_doplnky.R) ------------------------------------------------------------
# Počty vydaných akcií k 31. 12. 2022 pro změnu tržní kapitalizace
pocty_akcii <- tribble(
  ~rada,   ~ticker,    ~pocet_akcii, ~zdroj,
  "CEZ",   "CEZ.PR",   537989759, "ČEZ, výroční finanční zpráva 2022",
  "KOMB",  "KOMB.PR",  190049260, "KB, výroční finanční zpráva 2022, pozn. 35 Share capital (anglická verze)",
  # výroční zprávu nešlo automaticky stáhnout (web Monety vrací 403) -> ověřit ručně
  "MONET", "MONET.PR", 511000000, "Pražská burza, detail emise CZ0008040318; základní kapitál 10 220 mil. Kč podle dat Monety za 3Q 2022 (výroční zpráva 2022: ověřit)"
)
udalosti_hlavni <- c("E0a", "E0b", "E1", "E2", "E3")

# --- Robustnost (06_robustnost.R) ------------------------------------------------------
# GARCH(1,1): Studentovo t-rozdělení (rezidua mají těžké chvosty, normalitu zamítl JB;
# v odhadovacím okně má nižší BIC u 6 z 8 řad, viz robustnost_garch_odhad.csv). Normální rozdělení
# se počítá jako kontrola citlivosti.
# garch_info_daleko = druhá varianta informační množiny: rozptyl se předpovídá už ze dne
# t = −6, tj. před celým oknem [−5,+5] (únik z 6. 10. pak předpověď pro E1 neovlivní).
garch_rozdeleni   <- "std"
garch_info_daleko <- -6
# garch_info_unik = poslední den před únikem k E1 (5. 10. 2022, t = −2). Druhá otázka u E1:
# jak trh reagoval na celou sekvenci únik + oznámení. EXPLORATORNÍ: formulovaná až po
# výsledcích, není v žádné rodině testů.
garch_info_unik <- -2
# Startovací hodnoty (a, b): věrohodnost GARCH má u některých řad víc lokálních maxim,
# proto se odhad spustí z každého bodu a bere se nejvyšší věrohodnost. Čtyři starty riziko
# lokálního maxima snižují, ale globální optimum nezaručují.
garch_starty <- list(c(0.05, 0.90), c(0.15, 0.70), c(0.30, 0.30), c(0.60, 0.05))

# Simulované predikční rozdělení CAR (vícedenní okna a předpovědi na víc dní dopředu):
# počet trajektorií a pevný seed. Monte Carlo chyba p-hodnoty je sqrt(p(1 − p)/n),
# u p = 0,05 tedy 0,0003.
garch_sim_n    <- 500000
garch_sim_seed <- 20221007

set.seed(20221007)         # pro placebo dny a další náhodné kroky
