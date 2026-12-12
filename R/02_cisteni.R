# =============================================================================
# 02_cisteni.R
# 1) Kalendář PSE a zarovnání všech cen na něj.
# 2) STOXX Europe 600 (Investing.com): hlavní varianta (sloupec STOXX) = původní
#    hodnoty indexu. Alternativa (STOXX_EXSA): zastaralé hodnoty z 5. 2. a 15. 3. 2021
#    nahrazené výnosem EXSA.DE (předtím kontrola korelace), jen pro robustnost.
# 3) Denní logaritmické výnosy z upravených cen, portfolia.
# 4) Kontroly: chybějící výnosy, nulové výnosy (thin trading) a likvidita
#    kandidátů na placebo, zohlednění dividend v upravených cenách.
# Výstupy: data/clean/vynosy.csv, output/tables/{kontrola_*,nulove_vynosy_*}.csv
# =============================================================================

source("R/00_nastaveni.R")

# Krátký název sloupce z tickeru: "CEZ.PR" -> "CEZ", "EXSA.DE" -> "EXSA";
# hlavní tržní index (STOXX 600 z Investing.com) -> "STOXX"
zkratka <- function(t) if_else(t == trh_hlavni, "STOXX", gsub("\\^|\\..*$", "", t))

# ^STOXX z Yahoo slouží jen ke srovnání v 01_data.R, dál se nepoužívá
ceny <- read_csv(file.path(cesta_clean, "ceny.csv"), show_col_types = FALSE) |>
  filter(datum <= obdobi_do, ticker != "^STOXX") |>
  left_join(select(tickery, ticker, burza), by = "ticker")

pse_tickery <- tickery$ticker[tickery$burza == "PSE"]

# --- 0) Oprava upravených cen (dividendy v EUR a dividendy, které Yahoo nemá) --
# Yahoo upravuje ceny před ex-dividend dnem faktorem f < 1 (adjusted = f · close);
# v ex-dividend den t faktor skočí a implikovaná dividenda je
#   D = close(t-1) · (1 − f(t-1) / f(t)).
# Dva problémy:
#   a) U ERBAG.PR a VIG.PR vychází D v EUR (např. 1,60 = dividenda Erste 2022
#      v EUR), ale cena je v CZK -> D převedeme posledním kurzem EUR/CZK před
#      ex-dividend dnem (datum_kurzu < ex_den). Hledá se v celé kurzové řadě, ne na
#      kalendáři PSE: kurz se kotuje i ve dnech, kdy má pražská burza svátek.
#   b) Některé dividendy Yahoo vůbec nemá -> doplníme je z ručně zadané tabulky
#      `dividendy_rucne` (00_nastaveni.R, i se zdrojem).
# U dotčených akcií pak upravené ceny dopočítáme znovu z neupravených cen:
#   adjusted(t) = close(t) · Π_{ex-dny j > t} (1 − D_CZK(j) / close(j-1)).
# Pozor na datum: Yahoo značí denní kurz půlnocí londýnského času převedenou na UTC.
# V období letního času je to 23:00 předchozího dne, takže kurzy mají v surových datech
# datum o den dřív (neděle–čtvrtek místo pondělí–pátek). Posuneme je zpět, jinak by
# se jako "poslední kurz před ex-dnem" použil kurz z ex-dne samotného.
letni_cas <- \(d) dst(as.POSIXct(paste(d, "00:00"), tz = "Europe/London"))
kurz <- ceny |>
  filter(ticker == kurz_eurczk, !is.na(close)) |>
  transmute(datum = if_else(letni_cas(datum + 1), datum + 1, datum), eurczk = close) |>
  arrange(datum)
stopifnot(!anyDuplicated(kurz$datum), all(wday(kurz$datum, week_start = 1) <= 5))
# Pořadí posledního dne kurzové řady PŘED daným dnem (left.open -> ostře menší)
posledni_kurz <- \(ex_den) findInterval(as.numeric(ex_den), as.numeric(kurz$datum), left.open = TRUE)

tickery_oprava <- union(tickery_dividenda_eur, dividendy_rucne$ticker)

# a) dividendy, které Yahoo má (u akcií s dividendou v EUR přepočtené na CZK)
dividendy_yahoo <- ceny |>
  filter(ticker %in% tickery_oprava) |>
  arrange(ticker, datum) |>
  group_by(ticker) |>
  mutate(f          = adjusted / close,
         ex         = !is.na(lag(f)) & abs(f / lag(f) - 1) > 1e-4,
         div_yahoo  = lag(close) * (1 - lag(f) / f)) |>
  ungroup() |>
  filter(ex) |>
  mutate(v_eur     = ticker %in% tickery_dividenda_eur,
         kurz_pred = kurz$eurczk[posledni_kurz(datum)],
         kurz_den  = kurz$datum[posledni_kurz(datum)]) |>
  transmute(ticker, ex_den = datum,
            dividenda_yahoo = div_yahoo,
            datum_kurzu     = if_else(v_eur, kurz_den, as.Date(NA)),
            kurz_eurczk     = if_else(v_eur, kurz_pred, NA_real_),
            dividenda_czk   = if_else(v_eur, div_yahoo * kurz_pred, div_yahoo),
            zdroj = if_else(v_eur, "Yahoo (částka v EUR, přepočet kurzem EURCZK=X)", "Yahoo"))

stopifnot(all(dividendy_yahoo$datum_kurzu < dividendy_yahoo$ex_den, na.rm = TRUE))

# b) + ručně doplněné dividendy
dividendy_opr <- bind_rows(dividendy_yahoo, dividendy_rucne) |>
  arrange(ticker, ex_den)
if (anyDuplicated(select(dividendy_opr, ticker, ex_den))) {
  stop("Ručně zadaná dividenda už v datech Yahoo je – zkontroluj dividendy_rucne.")
}
if (!all(paste(dividendy_rucne$ticker, dividendy_rucne$ex_den) %in%
         paste(ceny$ticker, ceny$datum))) {
  stop("Ex-dividend den z dividendy_rucne není obchodním dnem dané akcie v datech.")
}
write_csv(dividendy_opr, file.path(cesta_tabulky, "kontrola_dividendy_oprava.csv"))

ceny_opr <- ceny |>
  filter(ticker %in% tickery_oprava) |>
  left_join(select(dividendy_opr, ticker, datum = ex_den, dividenda_czk),
            by = c("ticker", "datum")) |>
  arrange(ticker, datum) |>
  group_by(ticker) |>
  mutate(
    k              = if_else(is.na(dividenda_czk), 1, 1 - dividenda_czk / lag(close)),
    faktor         = rev(cumprod(rev(c(k[-1], 1)))),  # součin k přes pozdější ex-dny
    adjusted_yahoo = adjusted,
    adjusted       = close * faktor
  ) |>
  ungroup()

# Kontrola: výnos v ručně doplněné ex-dividend dny před a po opravě
kontrola_rucne <- ceny_opr |>
  group_by(ticker) |>
  mutate(r_yahoo   = log(adjusted_yahoo / lag(adjusted_yahoo)),
         r_opraveny = log(adjusted / lag(adjusted))) |>
  ungroup() |>
  semi_join(dividendy_rucne, by = c("ticker", "datum" = "ex_den")) |>
  select(ticker, datum, close, r_yahoo, r_opraveny)

ceny <- ceny |>
  filter(!ticker %in% tickery_oprava) |>
  bind_rows(select(ceny_opr, all_of(names(ceny)))) |>
  arrange(ticker, datum)

# --- 1) Kalendář PSE a zarovnání ----------------------------------------------
# Kalendář PSE = dny, kdy se obchodovala aspoň jedna pražská akcie. Všechny řady
# (i STOXX a ETF) zarovnáme na tento kalendář PŘED výpočtem výnosů. Díky tomu
# výnos STOXX po českém svátku (např. 7. 7. po 5.–6. 7.) pokrývá stejné období
# jako výnos akcie (od posledního obchodního dne PSE), takže jsou srovnatelné.
kalendar <- ceny |>
  filter(ticker %in% pse_tickery, !is.na(adjusted)) |>
  distinct(datum) |>
  arrange(datum)

logp <- ceny |>
  filter(ticker != kurz_eurczk) |>       # kurz slouží jen k přepočtu dividend (krok 0)
  transmute(datum, nazev = zkratka(ticker), lp = log(adjusted)) |>
  pivot_wider(names_from = nazev, values_from = lp)

logp_pse <- kalendar |> left_join(logp, by = "datum")   # dny mimo kalendář PSE vypadnou

# --- 2a) Kontrola: koreluje EXSA.DE dost těsně se STOXX 600? -------------------
# Na společných dnech obou řad (jejich vlastní kalendář, ne PSE). Vyřadíme dny se
# zastaralou hodnotou STOXX (nulová změna indexu) a den po nich.
spolecne <- ceny |>
  filter(ticker %in% c(trh_hlavni, trh_etf_stoxx)) |>
  transmute(datum, nazev = zkratka(ticker), lp = log(adjusted)) |>
  pivot_wider(names_from = nazev, values_from = lp) |>
  drop_na() |>
  arrange(datum) |>
  mutate(r_stoxx = STOXX - lag(STOXX), r_exsa = EXSA - lag(EXSA)) |>
  filter(datum >= obdobi_od,
         r_stoxx != 0, lag(r_stoxx) != 0)

model_exsa <- lm(r_stoxx ~ r_exsa, data = spolecne)
kontrola_exsa <- tibble(
  n_dni         = nrow(spolecne),
  korelace      = cor(spolecne$r_stoxx, spolecne$r_exsa),
  alfa          = coef(model_exsa)[1],
  beta          = coef(model_exsa)[2],
  r2            = summary(model_exsa)$r.squared,
  sd_rozdilu    = sd(spolecne$r_stoxx - spolecne$r_exsa),   # typická chyba doplnění
  sd_stoxx      = sd(spolecne$r_stoxx)
)
write_csv(kontrola_exsa, file.path(cesta_tabulky, "kontrola_exsa_vs_stoxx.csv"))
if (kontrola_exsa$korelace < 0.95) {
  stop("Korelace EXSA.DE se STOXX 600 je jen ", round(kontrola_exsa$korelace, 3),
       " – doplnění mezer z EXSA.DE není obhajitelné, nutno přehodnotit.")
}

# --- 2b) Alternativní řada STOXX_EXSA ------------------------------------------------
# Hlavní varianta STOXX používá původní hodnoty indexu beze změny: 5. 2. a 15. 3. 2021
# má nulový výnos a následující den dvoudenní. Oba dny leží mimo hlavní odhadovací okno,
# týkají se jen robustnostního okna "rok 2021". Níže popsané doplnění je alternativa.
# Problémový den g:
#   - "zastaralá hodnota": STOXX má přesně stejnou hodnotu jako předchozí den,
#     přičemž EXSA.DE se pohnulo. Nulová změna indexu 600 akcií je velmi nepravděpodobná,
#     proto ji považujeme za podezřelou; že jde o chybu poskytovatele, ale prokázané není
#     (5. 2. a 15. 3. 2021 ji mají shodně Investing.com i Yahoo),
#   - "mezera": STOXX v den obchodování PSE chybí (v datech z Investing.com za
#     2021–2022 nenastává, větev je jen pojistka).
# Postup: chybějící log cenu STOXX dopočítáme jako předchozí log cenu posunutou
# o výnos EXSA.DE:  lp_STOXX(g) = lp_STOXX(g-1) + r_EXSA(g).
# Z toho automaticky plyne:
#   - výnos STOXX v den g = výnos EXSA.DE v den g,
#   - výnos STOXX v den po mezeře = dvoudenní výnos STOXX minus doplněný výnos,
#   - pokud chybí i EXSA.DE, zůstane cena NA -> výnos v den g i v den po něm je NA
#     (výnos dne po mezeře by jinak pokrýval dva dny, zatímco výnos akcie jeden).
stoxx <- logp_pse |>
  select(datum, STOXX, EXSA) |>
  mutate(problem = case_when(
    is.na(STOXX)                                  ~ "mezera",
    STOXX == lag(STOXX) & EXSA != lag(EXSA)       ~ "zastaralá hodnota",
    .default = NA_character_
  ))

lp <- stoxx$STOXX
lp[!is.na(stoxx$problem)] <- NA                 # problémové hodnoty nepoužijeme
for (i in seq_along(lp)[-1]) {
  if (!is.na(stoxx$problem[i])) {
    lp[i] <- lp[i - 1] + (stoxx$EXSA[i] - stoxx$EXSA[i - 1])
  }
}

stoxx <- stoxx |>
  mutate(
    STOXX_dopl = lp,
    r_stoxx    = STOXX_dopl - lag(STOXX_dopl),       # alternativa (STOXX_EXSA)
    r_puvodni  = STOXX - lag(STOXX),                 # hlavní varianta (STOXX)
    stoxx_problem = !is.na(problem) | !is.na(lag(problem)),  # den g a den po něm
    stoxx_pozn = case_when(
      !is.na(problem) &  is.na(r_stoxx) ~ paste0("NA: ", problem, " ve STOXX a chybí i EXSA.DE"),
      !is.na(problem)                   ~ paste0("doplněno výnosem EXSA.DE (", problem, " ve STOXX)"),
      !is.na(lag(problem)) & is.na(r_stoxx) ~ "NA: den po nedoplnitelné mezeře (výnos by pokrýval 2 dny)",
      !is.na(lag(problem))              ~ "dvoudenní výnos STOXX minus doplněný výnos",
      .default = NA_character_
    )
  )

kontrola_stoxx <- stoxx |>
  filter(datum >= obdobi_od, !is.na(stoxx_pozn)) |>
  select(datum, r_stoxx_puvodni = r_puvodni, r_stoxx_exsa = r_stoxx, pozn_k_exsa = stoxx_pozn)
write_csv(kontrola_stoxx, file.path(cesta_tabulky, "kontrola_stoxx_doplneni.csv"))

# --- 3) Výnosy -------------------------------------------------------------------
# Log výnos = rozdíl log cen po sobě jdoucích dnů PSE. Chybí-li cena, je výnos NA
# v ten den i v den následující (nic se tiše nevyhazuje, NA jsou vypsané níže).
vynosy <- logp_pse |>
  mutate(across(-datum, \(x) x - lag(x))) |>
  left_join(select(stoxx, datum, STOXX_EXSA = r_stoxx, stoxx_problem, stoxx_pozn),
            by = "datum") |>
  # Portfolio bank: stejné váhy, denně rebalancované. Průměr se počítá
  # z jednoduchých výnosů (ty se přes akcie sčítají), pak zpět na log výnos.
  mutate(
    BANKY = log((exp(KOMB) + exp(MONET)) / 2),
    LS    = CEZ - BANKY                 # long-short portfolio pro H2
  ) |>
  filter(datum >= obdobi_od) |>
  relocate(datum, CEZ, KOMB, MONET, BANKY, LS, ERBAG, STOXX, STOXX_EXSA,
           stoxx_problem, stoxx_pozn, EXSA, EXV1)

write_csv(vynosy, file.path(cesta_clean, "vynosy.csv"))

# Explicitní seznam všech chybějících výnosů
chybejici_vynosy <- vynosy |>
  select(-stoxx_problem, -stoxx_pozn) |>
  pivot_longer(-datum, names_to = "rada", values_to = "r") |>
  filter(is.na(r)) |>
  select(datum, rada)
write_csv(chybejici_vynosy, file.path(cesta_tabulky, "kontrola_chybejici_vynosy.csv"))

# --- 4a) Nulové výnosy a likvidita pražských akcií -------------------------------
# U každého dne s nulovým výnosem ověřujeme:
#   - pse_obchodovala: aspoň jedna jiná pražská akcie měla ten den nenulový výnos
#     (tj. nejde o den, kdy Yahoo jen zopakoval ceny celého trhu),
#   - objem > 0: akcie se ten den skutečně obchodovala (nulový výnos = uzavřela
#     na stejné ceně, typicky kvůli cenovému kroku), nebo neobchodovala vůbec.
akcie_dlouze <- ceny |>
  filter(ticker %in% pse_tickery) |>
  arrange(ticker, datum) |>
  group_by(ticker) |>
  mutate(r = log(adjusted) - lag(log(adjusted))) |>
  ungroup() |>
  filter(datum >= obdobi_od) |>
  group_by(datum) |>
  mutate(ostatni_nenulove = map_int(seq_along(r), \(i) sum(r[-i] != 0, na.rm = TRUE))) |>
  ungroup()

nulove_dny <- akcie_dlouze |>
  filter(r == 0) |>
  transmute(ticker, datum, close, high, low, volume,
            pse_obchodovala = ostatni_nenulove > 0,
            akcie_obchodovana = volume > 0)

dny_bez_pohybu_trhu <- akcie_dlouze |>
  group_by(datum) |>
  summarise(vse_nulove = all(r == 0, na.rm = TRUE)) |>
  filter(vse_nulove)

nulove_souhrn <- akcie_dlouze |>
  group_by(ticker) |>
  summarise(
    dni                = sum(!is.na(r)),
    nulove_vynosy      = sum(r == 0, na.rm = TRUE),
    podil_nulovych     = mean(r == 0, na.rm = TRUE),
    nul_pse_obchodovala = sum(r == 0 & ostatni_nenulove > 0, na.rm = TRUE),
    nul_objem_nula     = sum(r == 0 & volume == 0, na.rm = TRUE),
    nul_high_eq_low    = sum(r == 0 & high == low, na.rm = TRUE),
    cena_median        = median(close),
    krok_ceny_min      = min(diff(sort(unique(close)))),   # nejmenší rozdíl cen
    obrat_median_mil   = median(volume * close) / 1e6,     # mil. Kč za den
    amihud             = mean(abs(r) / (volume * close / 1e6), na.rm = TRUE) * 1e3,
    .groups = "drop"
  ) |>
  left_join(select(tickery, ticker, role), by = "ticker") |>
  relocate(role, .after = ticker) |>
  arrange(podil_nulovych)
# amihud = průměr |r| / obrat v mil. Kč, × 1000; vyšší = méně likvidní

write_csv(nulove_souhrn, file.path(cesta_tabulky, "nulove_vynosy_souhrn.csv"))
write_csv(nulove_dny,    file.path(cesta_tabulky, "nulove_vynosy_dny.csv"))

# --- 4b) Dividendy v upravených cenách (po opravě z kroku 0) ------------------------
# Implikovaná dividenda D = close(t-1) · (1 − f(t-1) / f(t)), viz krok 0.
dividendy <- ceny |>
  filter(ticker %in% pse_tickery) |>
  arrange(ticker, datum) |>
  group_by(ticker) |>
  mutate(f = adjusted / close,
         skok = f / lag(f) - 1,
         close_pred = lag(close),                    # poslední cena před ex-dnem
         dividenda_impl = close_pred * (1 - lag(f) / f)) |>
  filter(abs(skok) > 1e-4) |>
  ungroup() |>
  select(ticker, ex_den = datum, dividenda_impl, close_pred, close_ex = close)
write_csv(dividendy, file.path(cesta_tabulky, "kontrola_dividendy.csv"))

# --- Výpis do konzole ----------------------------------------------------------------
cat("\n=== Opravené dividendy (v CZK) ===\n");           print(dividendy_opr, width = Inf)
cat("\nVýnos v ručně doplněné ex-dividend dny (Yahoo vs. opravený):\n"); print(kontrola_rucne)
cat("\n=== EXSA.DE vs STOXX 600 (denní log výnosy) ===\n");  print(kontrola_exsa)
cat("\n=== STOXX 600: původní výnosy vs. alternativa z EXSA.DE ===\n");                       print(kontrola_stoxx, n = Inf)
cat("\n=== Chybějící výnosy ===\n");                       print(chybejici_vynosy, n = Inf)
cat("\n=== Nulové výnosy a likvidita (PSE) ===\n");        print(nulove_souhrn, width = Inf)
cat("\nDny, kdy měly nulový výnos všechny pražské akcie:", nrow(dny_bez_pohybu_trhu), "\n")
cat("\n=== Ex-dividend dny podle upravených cen ===\n");   print(dividendy, n = Inf)
