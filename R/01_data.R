# =============================================================================
# 01_data.R
# 1) Stáhne denní ceny z Yahoo Finance do data/raw/ (jeden CSV na ticker).
#    Už stažený soubor se znovu nestahuje (data/raw se nemá měnit; Yahoo navíc
#    zpětně přepočítává upravené ceny, takže opakované stažení nemusí dát
#    přesně stejná čísla). Nové stažení: smazat soubor, nebo prepsat <- TRUE.
# 2) Načte hlavní tržní index STOXX Europe 600 z Investing.com (ruční export
#    v data/raw/stoxx600_investing.csv) a porovná ho s ^STOXX z Yahoo.
# 3) Stáhne index PX z API pražské burzy do data/raw/px_pse.csv.
# 4) Ověří úplnost dat za 2021–2022 (i kalendář PX vs. obchodní dny akcií)
#    a výsledky kontroly uloží jako CSV.
# Výstupy: data/clean/ceny.csv, output/tables/kontrola_*.csv
# =============================================================================

source("R/00_nastaveni.R")
suppressPackageStartupMessages(library(quantmod))

prepsat <- FALSE

# Název souboru z tickeru: "^STOXX" -> "STOXX.csv", "CEZ.PR" -> "CEZ.PR.csv"
soubor_tickeru <- function(ticker) {
  file.path(cesta_raw, paste0(gsub("\\^", "", ticker), ".csv"))
}

# --- 1) Stažení z Yahoo -------------------------------------------------------
stahni_ticker <- function(ticker) {
  soubor <- soubor_tickeru(ticker)
  if (file.exists(soubor) && !prepsat) {
    message("Už staženo, přeskakuji: ", ticker)
    return(invisible(soubor))
  }
  message("Stahuji: ", ticker)
  x <- getSymbols(ticker, src = "yahoo", from = stahovani_od, to = stahovani_do,
                  auto.assign = FALSE)
  # xts -> tabulka; sloupce mají tvar "CEZ.PR.Close" -> necháme jen "Close"
  df <- tibble(datum = index(x), as_tibble(coredata(x)))
  names(df) <- c("datum", sub(".*\\.", "", names(df)[-1]))
  write_csv(df, soubor)
  invisible(soubor)
}

tickery_yahoo <- tickery$ticker[tickery$zdroj == "yahoo"]
walk(tickery_yahoo, stahni_ticker)

ceny_yahoo <- map_dfr(tickery_yahoo, function(t) {
  read_csv(soubor_tickeru(t), show_col_types = FALSE) |>
    mutate(ticker = t, .before = 1)
}) |>
  rename(open = Open, high = High, low = Low, close = Close,
         volume = Volume, adjusted = Adjusted)

# --- 2) STOXX Europe 600 z Investing.com ----------------------------------------
# Formát exportu: Date = MM/DD/YYYY, Price = zavírací hodnota, čísla v uvozovkách
# s desetinnou tečkou, objem jako "196.39M". Index je cenový (bez dividend),
# takže adjusted = close.
if (!file.exists(soubor_stoxx_investing)) {
  stop("Chybí ", soubor_stoxx_investing, " (export STOXX Europe 600 z Investing.com).")
}
prevod_objemu <- function(x) {
  nasobek <- c(K = 1e3, M = 1e6, B = 1e9)[str_sub(x, -1)]
  parse_number(x) * ifelse(is.na(nasobek), 1, nasobek)
}
stoxx_investing <- read_csv(soubor_stoxx_investing,
                            col_types = cols(.default = col_character())) |>
  transmute(ticker   = trh_hlavni,
            datum    = mdy(Date),
            open     = parse_number(Open),
            high     = parse_number(High),
            low      = parse_number(Low),
            close    = parse_number(Price),
            volume   = prevod_objemu(na_if(`Vol.`, "")),
            adjusted = close) |>
  filter(datum >= stahovani_od, datum < stahovani_do)

# --- 3) PX z API pražské burzy ---------------------------------------------------
# API vrací JSON: data.values = 10 záznamů na stránku (nejnovější první),
# meta.total = celkový počet dní. Stránky se číslují od 1 (stránka 0 vrací totéž
# co stránka 1). Stránkujeme, dokud nepřijde prázdná stránka. Ukládáme surová
# data tak, jak přišla (všechna pole).
stahni_px <- function() {
  if (file.exists(soubor_px) && !prepsat) {
    message("Už staženo, přeskakuji: PX")
    return(invisible(soubor_px))
  }
  message("Stahuji: PX (API pse.cz)")
  stranky <- list()
  n <- 1
  repeat {
    odpoved <- jsonlite::fromJSON(sprintf(px_api, n, px_od, obdobi_do))
    hodnoty <- odpoved$data$values
    if (length(hodnoty) == 0 || nrow(hodnoty) == 0) break
    stranky[[n]] <- hodnoty
    celkem <- odpoved$meta$total
    n <- n + 1
    if (n > 500) stop("PX: příliš mnoho stránek, API se nechová podle očekávání.")
    Sys.sleep(0.2)                          # šetrně k serveru burzy
  }
  px_raw <- bind_rows(stranky) |> arrange(stockExchangeDay)
  if (anyDuplicated(px_raw$stockExchangeDay)) stop("PX: duplicitní dny v odpovědi API.")
  if (nrow(px_raw) != celkem) {
    stop("PX: staženo ", nrow(px_raw), " dní, API hlásí ", celkem, ".")
  }
  write_csv(px_raw, soubor_px)
  invisible(soubor_px)
}
stahni_px()

px <- read_csv(soubor_px, show_col_types = FALSE) |>
  transmute(ticker   = "PX",
            datum    = as.Date(stockExchangeDay),
            open     = openingValue,
            high     = maxDailyPrice,
            low      = minDailyPrice,
            close    = closingValue,
            volume   = NA_real_,
            adjusted = close)               # cenový index, dividendy neobsahuje

# --- Všechny řady do jedné dlouhé tabulky -----------------------------------------
ceny <- bind_rows(ceny_yahoo, stoxx_investing, px) |>
  arrange(ticker, datum)

write_csv(ceny, file.path(cesta_clean, "ceny.csv"))

# --- Porovnání STOXX: Investing.com vs. Yahoo ve 2021–2022 ------------------------
# Hodnoty indexu jsou zaokrouhlené na 2 desetinná místa -> rozdíl do 0,005 bodu
# je jen zaokrouhlení. Vypisujeme větší rozdíly a dny, které má jen jeden zdroj.
srovnani_stoxx <- full_join(
  stoxx_investing |> select(datum, investing = close),
  ceny_yahoo |> filter(ticker == "^STOXX") |> select(datum, yahoo = close),
  by = "datum"
) |>
  filter(datum >= obdobi_od, datum <= obdobi_do) |>
  arrange(datum) |>
  mutate(rozdil     = investing - yahoo,
         rozdil_pct = 100 * rozdil / yahoo,
         typ = case_when(is.na(yahoo)     ~ "jen Investing.com",
                         is.na(investing) ~ "jen Yahoo",
                         abs(rozdil) > 0.005 ~ "rozdíl hodnot",
                         .default = "shoda"))
write_csv(srovnani_stoxx, file.path(cesta_tabulky, "kontrola_stoxx_investing_vs_yahoo.csv"))

spolecne_stoxx <- srovnani_stoxx |> filter(!is.na(investing), !is.na(yahoo))
srovnani_souhrn <- tibble(
  spolecnych_dni    = nrow(spolecne_stoxx),
  shoda_do_0_005    = sum(abs(spolecne_stoxx$rozdil) <= 0.005),
  max_abs_rozdil    = max(abs(spolecne_stoxx$rozdil)),
  max_abs_rozdil_pct = max(abs(spolecne_stoxx$rozdil_pct)),
  jen_investing     = sum(srovnani_stoxx$typ == "jen Investing.com"),
  jen_yahoo         = sum(srovnani_stoxx$typ == "jen Yahoo")
)

# --- 4) Kontrola úplnosti za 2021–2022 ------------------------------------------
ceny_obd <- ceny |> filter(datum >= obdobi_od, datum <= obdobi_do)

# a) Souhrn po tickerech: rozsah, počty dní, NA, nulové objemy a nulové změny ceny
souhrn <- ceny_obd |>
  group_by(ticker) |>
  arrange(datum, .by_group = TRUE) |>
  summarise(
    prvni_den       = min(datum),
    posledni_den    = max(datum),
    dni_2021        = sum(year(datum) == 2021),
    dni_2022        = sum(year(datum) == 2022),
    na_adjusted     = sum(is.na(adjusted)),
    duplicitni_dny  = sum(duplicated(datum)),
    nulovy_objem    = sum(volume == 0, na.rm = TRUE),
    nulova_zmena    = sum(diff(adjusted) == 0, na.rm = TRUE),   # thin trading
    max_mezera_dni  = as.numeric(max(diff(datum))),             # kalendářní dny
    .groups = "drop"
  ) |>
  left_join(select(tickery, ticker, role, burza), by = "ticker") |>
  relocate(role, burza, .after = ticker)

# b) Kalendář PSE = sjednocení dní, kdy obchodovala aspoň jedna pražská akcie.
#    Pro každou pražskou akcii vypíšeme dny z tohoto kalendáře, které jí chybí
#    (nebo mají NA). Pro STOXX a EXV1.DE totéž vůči jejich vlastnímu kalendáři
#    nejde ověřit, tak je porovnáme s kalendářem PSE (rozdíly = svátky, které
#    se v ČR a v Německu liší; to se řeší v 02_cisteni.R při zarovnání).
kalendar_pse <- ceny_obd |>
  filter(str_ends(ticker, "\\.PR"), !is.na(adjusted)) |>
  distinct(datum) |>
  pull(datum) |>
  sort()

chybejici <- map_dfr(tickery$ticker, function(t) {
  dny_t <- ceny_obd |> filter(ticker == t, !is.na(adjusted)) |> pull(datum)
  bind_rows(
    tibble(ticker = t, datum = as.Date(setdiff(kalendar_pse, dny_t)),
           typ = "chybí oproti kalendáři PSE"),
    tibble(ticker = t, datum = as.Date(setdiff(dny_t, kalendar_pse)),
           typ = "navíc oproti kalendáři PSE")
  )
}) |>
  arrange(ticker, datum)

souhrn <- souhrn |>
  left_join(count(chybejici |> filter(typ == "chybí oproti kalendáři PSE"),
                  ticker, name = "chybi_vs_pse"), by = "ticker") |>
  left_join(count(chybejici |> filter(typ == "navíc oproti kalendáři PSE"),
                  ticker, name = "navic_vs_pse"), by = "ticker") |>
  mutate(across(c(chybi_vs_pse, navic_vs_pse), \(x) replace_na(x, 0L)))

# c) Jsou v datech všechny dny událostí a celé okno [-5, +5] kolem nich?
kontrola_udalosti <- udalosti |>
  mutate(t0_v_kalendari_pse = t0 %in% kalendar_pse,
         dni_pred = map_int(t0, \(d) sum(kalendar_pse <  d & kalendar_pse >= d - 30)),
         dni_po   = map_int(t0, \(d) sum(kalendar_pse >  d & kalendar_pse <= d + 30))) |>
  select(id, t0, t0_v_kalendari_pse, dni_pred, dni_po)

# d) Kalendář PX vs. obchodní dny pražských akcií z Yahoo (celé stažené období)
dny_akcie <- ceny |>
  filter(str_ends(ticker, "\\.PR"), !is.na(adjusted)) |>
  distinct(datum) |> pull(datum)
dny_px <- px$datum
spolecny_rozsah <- c(max(min(dny_akcie), min(dny_px)), min(max(dny_akcie), max(dny_px)))
v_rozsahu <- \(d) d[d >= spolecny_rozsah[1] & d <= spolecny_rozsah[2]]
kontrola_px <- bind_rows(
  tibble(datum = as.Date(setdiff(v_rozsahu(dny_akcie), dny_px)), typ = "akcie obchodovány, PX chybí"),
  tibble(datum = as.Date(setdiff(v_rozsahu(dny_px), dny_akcie)), typ = "PX je, akcie z Yahoo chybí")
)
write_csv(kontrola_px, file.path(cesta_tabulky, "kontrola_px_kalendar.csv"))

# e) Odhadovací okno: je k dispozici 250 obchodních dní PSE končících 29. 4. 2022?
dni_do_konce_odhadu <- sum(kalendar_pse <= odhad_konec)

write_csv(souhrn,            file.path(cesta_tabulky, "kontrola_dat_souhrn.csv"))
write_csv(chybejici,         file.path(cesta_tabulky, "kontrola_dat_chybejici_dny.csv"))
write_csv(kontrola_udalosti, file.path(cesta_tabulky, "kontrola_dat_udalosti.csv"))

# --- Výpis do konzole ---------------------------------------------------------
cat("\n=== STOXX Europe 600: Investing.com vs. Yahoo (2021–2022) ===\n")
print(srovnani_souhrn, width = Inf)
print(srovnani_stoxx |> filter(typ != "shoda"), n = Inf)

cat("\n=== Kontrola dat", format(obdobi_od), "až", format(obdobi_do), "===\n")
cat("Obchodních dní PSE (kalendář ze sjednocení pražských akcií):",
    length(kalendar_pse), "\n")
print(souhrn, width = Inf)
cat("\nChybějící / přebývající dny vůči kalendáři PSE:\n")
print(chybejici, n = Inf)
cat("\nDny událostí:\n")
print(kontrola_udalosti)
cat("\n=== Kalendář PX vs. obchodní dny akcií (", format(spolecny_rozsah[1]), "až",
    format(spolecny_rozsah[2]), ") ===\n")
cat("Dní PX celkem:", length(dny_px), "(", format(min(dny_px)), "–", format(max(dny_px)), ")\n")
cat("Dní PX ve společném rozsahu:", length(v_rozsahu(dny_px)),
    "| dní akcií:", length(v_rozsahu(dny_akcie)), "| rozdílů:", nrow(kontrola_px), "\n")
print(kontrola_px)

cat("\nObchodních dní PSE do", format(odhad_konec), "včetně (od", format(obdobi_od), "):",
    dni_do_konce_odhadu, "– potřeba", odhad_delka, "\n")
