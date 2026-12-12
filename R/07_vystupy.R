# =============================================================================
# 07_vystupy.R
# Finální tabulky a grafy do práce (LaTeX v Overleafu: pdflatex, babel czech).
# Nic se tu nepočítá ani netestuje: skript jen čte hotová CSV z 04–06b, vybere řádky
# a zaokrouhlí je až při výstupu. Spouštět po 06a_doplnky.R a 06b_kontrola_eventstudy.R.
#
# Tabulky: každá dvakrát, output/tables/final_<nazev>.csv (kontrola, citace) a .tex.
#   .tex obsahuje jen tabular (dlouhé tabulky longtable); návrh titulku, zdroje a poznámky je
#   v komentáři na začátku souboru. Balíčky jsou v output/tables/preambule.tex.
# Grafy: output/figures/final_<nazev>.pdf (vektor) a .png (300 dpi), šířka 16 cm.
#
# Obsah: 1) pomocné funkce  2) tabulky do hlavního textu  3) tabulky do přílohy
#        4) grafy           5) preambule.tex a kontrola šířky
# =============================================================================

source("R/00_nastaveni.R")
source("R/funkce.R")
suppressPackageStartupMessages({
  library(knitr)
  library(kableExtra)
})

cti <- \(soubor) read_csv(file.path(cesta_tabulky, paste0(soubor, ".csv")), show_col_types = FALSE)

# =============================================================================
# 1) Pomocné funkce
# =============================================================================

# --- Čísla pro LaTeX: desetinná čárka {,} a matematické mínus -------------------------
bez_cisla <- "–"                                         # chybějící nebo nepočítaná hodnota
cislo <- function(x, mista = 2) {
  text <- sprintf("%.*f", mista, x)
  text <- if_else(!is.na(x) & round(x, mista) == 0, sub("-", "", text), text)     # ne „−0,00“
  if_else(is.na(x), bez_cisla, paste0("$", sub(".", "{,}", text, fixed = TRUE), "$"))
}
procento  <- \(x) cislo(100 * x, 2)                      # podíl nebo log výnos -> %, 2 místa
p_hodnota <- \(p) if_else(!is.na(p) & p < 0.001, "$<0{,}001$", cislo(p, 3))
mld       <- \(x) cislo(x, 1)
vedecky   <- function(x) {                               # velmi malá čísla: 4,2 · 10^-16
  rad <- if_else(x == 0, 0, floor(log10(abs(x))))
  if_else(x == 0, "$0$", paste0("$", sub(".", "{,}", sprintf("%.1f", x / 10^rad), fixed = TRUE),
                                "\\cdot10^{", rad, "}$"))
}
# Křížek u hodnoty ze zkresleného okna; \rlap = nezabírá místo, čísla zůstanou zarovnaná
krizek   <- \(text, ma) paste0(text, if_else(ma, "\\rlap{$^{\\dagger}$}", ""))
ano_ne   <- \(x) if_else(x, "ano", "ne")
# Text na víc řádků (hlavičky, hodnota s p-hodnotou pod ní)
radky    <- function(..., zarovnat = "c") paste0("\\makecell[", zarovnat, "]{", paste(..., sep = "\\\\"), "}")
datum_tex <- \(d) paste0(day(d), ". ", month(d), ". ", year(d))

nazvy <- c(CEZ = "ČEZ", KOMB = "KB", MONET = "Moneta", BANKY = "Portfolio bank", LS = "ČEZ $-$ banky",
           ERBAG = "Erste", VIG = "VIG", TABAK = "Philip Morris")
okno_tex <- \(o) paste0("$", o, "$")                     # "[0,+1]" -> $[0,+1]$

# --- Z LaTeXu na prostý text (do CSV a pro výpočet šířky) ------------------------------
prosty <- function(x) {
  x |>
    str_replace_all("\\\\makecell\\[.\\]\\{(.*)\\}$", "\\1") |>
    str_replace_all("\\\\rlap\\{\\$\\^\\{\\\\dagger\\}\\$\\}", "†") |>
    str_replace_all("\\\\cdot10\\^\\{(-?\\d+)\\}", "e\\1") |>
    str_replace_all("\\{,\\}", ",") |>
    str_replace_all(c("\\\\leq" = "≤", "\\\\hat\\\\sigma" = "σ", "\\\\alpha" = "α", "\\\\beta" = "β", "\\\\rho" = "ρ",
                      "\\\\omega" = "ω", "\\\\nu" = "ν", "\\\\sigma" = "σ", "\\\\delta" = "δ", "\\\\Delta" = "Δ",
                      "\\\\cdot" = "·", "\\\\%" = "%", "\\$" = "", "[{}^_]" = ""))
}
na_text <- \(x) str_squish(str_replace_all(prosty(x), "\\\\\\\\", " "))

# --- Šířka tabulky -----------------------------------------------------------------------
# LaTeX na tomto počítači není, proto šířku počítáme z metrik písma Computer Modern, které jsou
# součástí R (stejné písmo používá LaTeX). Velikosti odpovídají dokumentu s 12pt písmem
# (\small = 10,95 pt, \footnotesize = 10 pt); při 11pt nebo 10pt dokumentu bude tabulka užší.
sirka_stranky <- 16                                                  # cm (A4, okraje 2,5 cm)
velikost_pt   <- c("\\normalsize" = 12, "\\small" = 10.95, "\\footnotesize" = 10, "\\scriptsize" = 8)
afm    <- readLines(gzfile(system.file("afm", "CM_regular_10.afm.gz", package = "grDevices")))
afm    <- str_match(afm, "^C (\\d+) ; WX ([0-9.]+) ; N (\\S+)")
afm    <- afm[!is.na(afm[, 1]), ]
znaky  <- setNames(as.numeric(afm[, 3]) / 1000, map_chr(as.integer(afm[, 2]), intToUtf8))
znaky  <- znaky[names(znaky) %in% c(letters, LETTERS, 0:9, strsplit("()[]%+=,.:;/*!", "")[[1]])]
znaky  <- c(znaky, " " = 0.333, "-" = 0.778, "~" = 0.333, "<" = 0.778, "≤" = 0.778, "–" = 0.5, "†" = 0)
# šířka jednoho řádku textu v em; neznámé znaky (řecká písmena, uvozovky) bereme jako 0,65
sirka_em <- function(x) {
  x <- str_replace_all(x, "(?<=[[:alpha:]])-(?=[[:alpha:]])", "~")     # spojovník je užší než mínus
  x <- chartr("áčďéěíňóřšťúůýžÁČĎÉĚÍŇÓŘŠŤÚŮÝŽ", "acdeeinorstuuyzACDEEINORSTUUYZ", x)
  map_dbl(strsplit(x, ""), \(z) sum(coalesce(unname(znaky[z]), 0.65)))
}
sirka_bunky <- \(x) map_dbl(strsplit(prosty(x), "\\\\", fixed = TRUE), \(r) max(0, sirka_em(str_squish(r))))
sirka_cm <- function(d, zarovnani, velikost, mezera, panely) {
  pevne <- as.numeric(str_match(zarovnani, "p\\{([0-9.]+)cm\\}")[, 2])       # sloupce s danou šířkou
  volne <- map_dbl(seq_along(d), \(j) max(sirka_bunky(c(names(d)[j], d[[j]])))) * velikost_pt[[velikost]]
  if (panely) volne[1] <- volne[1] + velikost_pt[[velikost]]                 # odsazení 1em pod panelem
  pt_na_cm <- 2.54 / 72.27
  sum(coalesce(pevne, volne * pt_na_cm)) + 2 * mezera * length(d) * pt_na_cm
}

# --- Uložení tabulky -----------------------------------------------------------------------
#   d          tabulka s hotovými texty (LaTeX), názvy sloupců = hlavička
#   panel      nepovinný vektor délky nrow(d): název panelu pro každý řádek (pack_rows)
#   dlouha     TRUE = longtable (zalomí se přes stránky, hlavička se opakuje)
#   mezera     mezera po stranách sloupce v bodech (\tabcolsep, výchozí v LaTeXu je 6)
prehled_sirek <- tibble()
uloz_tabulku <- function(d, nazev, titulek, zdroj, poznamka = NULL, panel = NULL, zarovnani = NULL,
                         dlouha = FALSE, velikost = "\\footnotesize", mezera = 6) {
  stopifnot(!anyNA(d), is.null(panel) || length(panel) == nrow(d), velikost %in% names(velikost_pt))
  if (is.null(zarovnani)) zarovnani <- c("l", rep("r", ncol(d) - 1))

  # CSV: stejné zaokrouhlené hodnoty jako v LaTeXu, jen jako prostý text
  csv <- d |> mutate(across(everything(), na_text)) |> set_names(na_text(names(d)))
  if (!is.null(panel)) csv <- csv |> mutate(Panel = na_text(panel), .before = 1)
  write_csv(csv, file.path(cesta_tabulky, paste0("final_", nazev, ".csv")))

  tabulka <- kable(d, format = "latex", booktabs = TRUE, escape = FALSE, longtable = dlouha,
                   align = zarovnani, linesep = "")
  if (dlouha) tabulka <- tabulka |>
    kable_styling(latex_options = "repeat_header", repeat_header_text = "\\textit{(pokračování)}")
  if (!is.null(panel)) {
    useky <- rle(as.character(panel)); konec <- cumsum(useky$lengths)
    for (i in seq_along(konec)) tabulka <- tabulka |>
        pack_rows(useky$values[i], konec[i] - useky$lengths[i] + 1, konec[i], escape = FALSE)
  }
  tabulka <- str_trim(as.character(tabulka))
  # Dlouhá tabulka má titulek uvnitř prostředí longtable -> vloží ho makro \titulektabulky,
  # které se nastaví v Overleafu před \input (viz preambule.tex)
  # kableExtra nechává patičku stránky prázdnou -> nahradit linkou, aby tabulka na konci stránky nevisela
  if (dlouha) tabulka <- tabulka |>
    str_replace("(\\\\begin\\{longtable\\}[^\n]*)\n", "\\1\n\\\\titulektabulky\n") |>
    str_replace("\\\\endhead\\s*\\\\endfoot", "\\\\endhead\n\\\\midrule\n\\\\endfoot")

  sirka <- sirka_cm(d, zarovnani, velikost, mezera, !is.null(panel))
  prehled_sirek <<- bind_rows(prehled_sirek, tibble(tabulka = nazev, radku = nrow(d), sloupcu = ncol(d),
                                                    velikost, sirka_cm = sirka, longtable = dlouha))
  writeLines(c(
    "% Vygeneroval skript R/07_vystupy.R, neupravovat ručně.",
    paste("% Návrh titulku:", titulek),
    paste("% Zdroj:", zdroj),
    if (!is.null(poznamka)) paste("%", strwrap(paste("Návrh poznámky:", poznamka), 110, exdent = 2)),
    if (dlouha) "\\providecommand{\\titulektabulky}{}",
    paste0("\\begingroup", velikost, if (mezera != 6) paste0("\\setlength{\\tabcolsep}{", mezera, "pt}"), "%"),
    paste0(tabulka, "%"),                                # % na konci řádku = v LaTeXu žádná mezera
    "\\endgroup"
  ), file.path(cesta_tabulky, paste0("final_", nazev, ".tex")))
}

zdroj_data  <- "vlastní zpracování na základě dat Yahoo Finance a Investing.com"
zdroj_zprav <- "vlastní zpracování na základě zpráv MF ČR, ČT24, ČTK, Patria.cz a Fio banky"
poznamka_holm <- paste("p po Holmovi: korekce v rámci rodiny testů (H1 40 testů, H2 4 testy), zvlášť pro každý model.",
                       "V okně [0] je CAR roven AR. CAR jsou logaritmické.")

# =============================================================================
# 2) Tabulky do hlavního textu
# =============================================================================
zavery <- cti("zavery_hypotez")

# --- Tabulka 1: přehled hlavních událostí --------------------------------------------------
# Texty jsou zkrácené pro tabulku; t = 0 se bere z 00_nastaveni.R. Souběžné zprávy = všechny dny
# z tabulky soubezne_zpravy v okně [−5,+5], úplnost hlídá kontrola pod tabulkou.
text_udalosti <- tribble(
  ~id,   ~zverejneni,                          ~obsah, ~firmy, ~soubezne,
  "E0a", "26. 6. 2022 (neděle)",
    "Anketa ČT: čtyři z pěti koaličních stran připustily sektorovou daň pro energetické společnosti; návrh Pirátů se sazbou až 25 \\%",
    "ČEZ (energetika)",
    "23. 6. možné rozdělení ČEZ; 28. 6. valná hromada ČEZ (dividenda 48 Kč)",
  "E0b", "30. 7. 2022 (sobota)",
    "Premiér Fiala pro ČT: energetické firmy se musí o mimořádné zisky podělit (speciální daň, nebo dobrovolná platba)",
    "ČEZ (energetika)",
    "Výsledky: 28. 7. Moneta, 1. 8. Erste, 3. 8. KB; 4. 8. rozhodnutí ČNB",
  "E1",  "6. 10. 2022, 17:47",
    "MF oznámilo návrh a parametry daně: přirážka 60 \\% v letech 2023–2025",
    "ČEZ, KB, Moneta",
    "4. 10. návrh dividendy KB; 6. 10. únik podoby daně a nařízení EU 2022/1854",
  "E2",  "18. 10. 2022 večer",
    "Lídři koalice: daň i za rok 2022",
    "ČEZ, KB, Moneta",
    "19. 10. v 16:07 obrat stanoviska vlády; 26. 10. Sněmovna se nepřiklonila k dani za rok 2022",
  "E3",  "4. 11. 2022, během obchodování",
    "Návrh schválila Poslanecká sněmovna",
    "ČEZ, KB, Moneta",
    "Výsledky: 27. 10. Moneta, 4. 11. KB a Erste, 10. 11. ČEZ; 3. 11. rozhodnutí ČNB")
tab1 <- text_udalosti |> inner_join(udalosti, by = "id")
stopifnot(identical(tab1$id, udalosti_hlavni))
kalendar <- nacti_vynosy()$datum
pwalk(tab1, function(id, t0, soubezne, ...) {
  v_okne <- soubezne_zpravy |> filter(datum %in% dny_okna(t0, -5, 5, kalendar), rada != "VIG") |> distinct(datum)
  chybi  <- v_okne$datum[!str_detect(soubezne, fixed(paste0(day(v_okne$datum), ". ", month(v_okne$datum), ".")))]
  if (length(chybi) > 0) stop("V tabulce událostí u ", id, " chybí souběžná zpráva z ", paste(chybi, collapse = ", "))
})
sloupec_textu <- \(cm) paste0(">{\\raggedright\\arraybackslash}p{", cm, "cm}")
uloz_tabulku(
  tab1 |> transmute(ID = id, `Datum zveřejnění` = zverejneni, `$t=0$` = datum_tex(t0), `Obsah zprávy` = obsah,
                    `Dotčené firmy` = firmy, `Souběžné zprávy` = soubezne),
  "tab1_udalosti", "Přehled hlavních událostí", zdroj_zprav,
  paste("t = 0 je první obchodní den, kdy se zpráva mohla promítnout do závěrečného kurzu na PSE. Oficiální události jsou",
        "E1 a E3, neoficiální E0a, E0b a E2. Souběžné zprávy jsou uvedeny pro okno [-5, +5]."),
  zarovnani = c("l", sloupec_textu(1.9), "l", sloupec_textu(4.1), sloupec_textu(1.9), sloupec_textu(3.7)), mezera = 4)

# --- Tabulka 2: hlavní výsledky H1 a H2 --------------------------------------------------------
# Banky: portfolio u všech tří hlavních událostí, KB a Moneta zvlášť jen u E1 (zbytek v příloze)
poradi_udalosti <- udalosti$id
hlavni <- zavery |>
  filter(udalost %in% udalosti_hlavni, rada %in% c("CEZ", "BANKY", "LS") | udalost == "E1") |>
  mutate(panel = case_when(rada == "CEZ" ~ "ČEZ (H1)", rada == "LS" ~ "Rozdíl ČEZ $-$ banky (H2)", TRUE ~ "Banky (H1)")) |>
  arrange(match(panel, c("ČEZ (H1)", "Banky (H1)", "Rozdíl ČEZ $-$ banky (H2)")),
          match(rada, c("CEZ", "BANKY", "KOMB", "MONET", "LS")), match(udalost, poradi_udalosti), match(okno, okna_rodin))
tab2 <- hlavni |>
  transmute(`Událost` = udalost, `Řada` = nazvy[rada], Okno = okno_tex(okno),
            !!radky("CAR", "OLS", "(\\%)")           := procento(CAR_OLS),
            !!radky("CAR", "GARCH-t", "(\\%)")       := procento(CAR_GARCH),
            !!radky("$p$", "OLS", "Holm")            := p_hodnota(p_OLS_holm),
            !!radky("$p$", "GARCH-t", "bez korekce") := p_hodnota(p_GARCH),
            !!radky("$p$", "GARCH-t", "Holm")        := p_hodnota(p_GARCH_holm),
            !!radky("Zkres.", "okno")                := ano_ne(zkresleno))
uloz_tabulku(
  tab2, "tab2_hlavni_vysledky", "Abnormální výnosy kolem hlavních událostí a testy hypotéz H1 a H2", zdroj_data,
  paste("O závěru rozhoduje p GARCH-t po Holmovi (informace do dne před oknem, u rozdílu ČEZ - banky s AR(1) složkou).",
        poznamka_holm, "Zkreslená okna: E0a [0, +1] valná hromada ČEZ, E2 obrat stanoviska vlády 19. 10. 2022,",
        "E3 u bank výsledky KB a Erste. KB a Moneta u E2 a E3 a události E0c jsou v příloze."),
  panel = hlavni$panel, zarovnani = c("l", "l", "l", rep("r", 5), "c"), mezera = 4)

# --- Tabulka 3: rozklad E1 po dnech --------------------------------------------------------------
ar_e1  <- cti("ar_udalosti") |> filter(udalost == "E1", t %in% -1:1)
car_e1 <- cti("car_okna") |> filter(udalost == "E1", okno %in% c("[-1,0]", "[0,+1]", "[-1,+1]"))
rozklad <- ar_e1 |> transmute(rada, sloupec = paste0("AR", t), hodnota = AR) |>
  bind_rows(car_e1 |> transmute(rada, sloupec = okno, hodnota = CAR)) |>
  pivot_wider(names_from = sloupec, values_from = hodnota) |>
  filter(rada %in% c("CEZ", banky_vse, "LS")) |> arrange(match(rada, c("CEZ", banky_vse, "LS")))
# Kontrola dat a součtů: sloupce AR musí dát CAR
stopifnot(identical(sort(unique(ar_e1$datum)), as.Date(c("2022-10-06", "2022-10-07", "2022-10-10"))),
          max(abs(rozklad$`AR-1` + rozklad$AR0 - rozklad$`[-1,0]`)) < 1e-12,
          max(abs(rozklad$AR0 + rozklad$AR1 - rozklad$`[0,+1]`)) < 1e-12)
uloz_tabulku(
  rozklad |> transmute(`Řada` = nazvy[rada],
                       !!radky("AR 6. 10.", "$t=-1$", "(únik)")        := procento(`AR-1`),
                       !!radky("AR 7. 10.", "$t=0$", "(po oznámení)")  := procento(AR0),
                       !!radky("AR 10. 10.", "$t=+1$")                 := procento(AR1),
                       !!radky("CAR", "$[-1,0]$")                      := procento(`[-1,0]`),
                       !!radky("CAR", "$[0,+1]$")                      := procento(`[0,+1]`),
                       !!radky("CAR", "$[-1,+1]$")                     := procento(`[-1,+1]`)),
  "tab3_rozklad_e1", "Rozklad reakce na oznámení daně (E1) po dnech (v \\%)", zdroj_data,
  paste("Tržní model (OLS). Dne 6. 10. 2022 unikla informace o podobě daně; 7. 10. je první obchodní den po oznámení MF",
        "(6. 10. v 17:47, po uzávěrce). Okna od úniku obsahují i nařízení EU 2022/1854 a jsou exploratorní."),
  velikost = "\\small")

# --- Tabulka 4: ekonomická velikost ----------------------------------------------------------------
velikost_eko <- cti("ekonomicka_velikost")
eko <- velikost_eko |> filter(rada %in% c("CEZ", "KOMB + MONET"), okno %in% okna_rodin) |>
  transmute(udalost, sloupec = paste(rada, okno), hodnota = krizek(mld(dMV_mld), zkresleno)) |>
  pivot_wider(names_from = sloupec, values_from = hodnota) |> arrange(match(udalost, poradi_udalosti))
skutecna_e0a <- velikost_eko |> filter(udalost == "E0a", okno == "[0]", rada == "CEZ") |> pull(dMV_skutecna_mld)
uloz_tabulku(
  eko |> transmute(`Událost` = udalost,
                   !!radky("ČEZ", "$[0]$")             := `CEZ [0]`,
                   !!radky("ČEZ", "$[0,+1]$")          := `CEZ [0,+1]`,
                   !!radky("KB + Moneta", "$[0]$")     := `KOMB + MONET [0]`,
                   !!radky("KB + Moneta", "$[0,+1]$")  := `KOMB + MONET [0,+1]`),
  "tab4_ekonomicka_velikost", "Odhadovaná abnormální změna tržní kapitalizace (v mld. Kč)",
  paste0(zdroj_data, " a výročních finančních zpráv ČEZ, KB a Monety za rok 2022"),
  paste0("Bodové odhady z tržního modelu (OLS), o statistické významnosti nevypovídají. Hodnoty za jednotlivé události ",
         "nelze sčítat. Křížek označuje zkreslené okno. Skutečná změna kapitalizace ČEZ u E0a [0] byla ",
         sub(".", ",", sprintf("%.1f", skutecna_e0a), fixed = TRUE), " mld. Kč."),
  velikost = "\\small")

# =============================================================================
# 3) Tabulky do přílohy
# =============================================================================
garch   <- cti("robustnost_garch_testy")
garch_r <- garch |> filter(varianta == "GARCH-t, do dne před oknem") |>
  select(rada, udalost, okno, CAR_GARCH, p_GARCH = p, p_GARCH_holm = p_holm)
testy05 <- cti("testy_car")
serad   <- \(d, rady = names(nazvy)) d |>
  arrange(match(rada, rady), match(udalost, poradi_udalosti), match(okno, okna_car$okno))
hl_car  <- radky("CAR", "OLS (\\%)"); hl_garch <- radky("CAR", "GARCH-t", "(\\%)")

# --- H1 (40 testů) a H2 (4 testy) ---------------------------------------------------------------------
h1 <- zavery |> filter(rodina == "H1") |> serad()
uloz_tabulku(
  h1 |> transmute(`Událost` = udalost, Okno = okno_tex(okno), !!hl_car := procento(CAR_OLS),
                  !!radky("$p$", "OLS")             := p_hodnota(p_OLS),
                  !!radky("$p$", "OLS", "Holm")     := p_hodnota(p_OLS_holm),
                  !!radky("$p$", "SQ")              := p_hodnota(p_SQ),
                  !!radky("$p$", "ex ante", "Holm") := p_hodnota(p_ex_ante_holm),
                  !!hl_garch := procento(CAR_GARCH),
                  !!radky("$p$", "GARCH-t")         := p_hodnota(p_GARCH),
                  !!radky("$p$", "GARCH-t", "Holm") := p_hodnota(p_GARCH_holm),
                  !!radky("Zkres.", "okno")         := ano_ne(zkresleno)),
  "priloha_h1", "Kompletní výsledky testů hypotézy H1 (40 testů)", zdroj_data,
  paste(poznamka_holm, "SQ: neparametrický test (Gelbach a kol., 2013) bez korekce. Ex ante: t-test s volatilitou odhadnutou",
        "jen ze dnů před událostí mimo okna událostí; u E0a jen z 13 dnů, proto nespolehlivý."),
  panel = nazvy[h1$rada], zarovnani = c("l", "l", rep("r", 8), "c"), dlouha = TRUE, mezera = 3)

h2 <- cti("testy_h2") |> filter(rodina == "H2") |> left_join(garch_r, by = c("rada", "udalost", "okno")) |> serad()
uloz_tabulku(
  h2 |> transmute(`Událost` = udalost, Okno = okno_tex(okno), !!hl_car := procento(CAR_OLS_LS),
                  !!radky("$p$ OLS", "Holm")         := p_hodnota(p_t_holm),
                  !!radky("$p$ OLS", "jednostr.", "Holm") := p_hodnota(p_t_jedn_holm),
                  !!radky("$p$", "SQ")               := p_hodnota(p_SQ),
                  !!radky("$p$", "ex ante", "Holm")  := p_hodnota(p_t_vol_ex_ante_holm),
                  !!hl_garch := procento(CAR_GARCH),
                  !!radky("$p$", "GARCH-t")          := p_hodnota(p_GARCH),
                  !!radky("$p$", "GARCH-t", "Holm")  := p_hodnota(p_GARCH_holm),
                  !!radky("Zkres.", "okno")          := ano_ne(zkresleno)),
  "priloha_h2", "Kompletní výsledky testů hypotézy H2 (rozdíl ČEZ $-$ portfolio bank)", zdroj_data,
  paste(poznamka_holm, "Jednostranný test má alternativu záporného rozdílu (původní plán). GARCH-t obsahuje AR(1) složku."),
  zarovnani = c("l", "l", rep("r", 8), "c"), mezera = 3)

# --- H3 (16 F-testů) ---------------------------------------------------------------------------------------
h3 <- cti("testy_h3") |> arrange(match(rada, names(nazvy)), test, match(okno, okna_rodin))
stopifnot(!any(h3$podporuje_H3), all(h3$zkresleno_srovnani))
uloz_tabulku(
  h3 |> transmute(`Srovnání` = paste0("E2 a ", sub("E2 = ", "", test)), Okno = okno_tex(okno),
                  !!radky("CAR E2", "(\\%)")           := procento(CAR_OLS_E2),
                  !!radky("CAR E1/E3", "(\\%)")        := procento(CAR_OLS_srovnani),
                  !!radky("Rozdíl", "(p. b.)")         := procento(rozdil_OLS),
                  `$F$` = cislo(F, 2), `$p$` = p_hodnota(p_F),
                  !!radky("$p$", "Holm")               := p_hodnota(p_F_holm),
                  !!radky("$p$ ex post", "Holm")       := p_hodnota(p_F_vol_holm),
                  !!radky("E2", "nižší")        := ano_ne(smer_podle_H3)),
  "priloha_h3", "Testy hypotézy H3: shoda reakcí na neoficiální (E2) a oficiální události (E1, E3)", zdroj_data,
  paste("F-testy lineárních restrikcí v regresi s umělými proměnnými (OLS). Okno E2 obsahuje i opačnou zprávu vlády, proto",
        "jsou všechny kontrasty zkreslené a exploratorní; žádný nepočítáme jako podporu H3. Ex post: volatilita z dnů od června 2022."),
  panel = nazvy[h3$rada], zarovnani = c("l", "l", rep("r", 7), "c"), mezera = 4)

# --- Kontrolní rodina (banky u E0a, E0b a placebo firmy) ------------------------------------------------------
kontrolni <- cti("testy_kontrolni") |> left_join(garch_r, by = c("rada", "udalost", "okno")) |> serad()
uloz_tabulku(
  kontrolni |> transmute(`Událost` = udalost, Okno = okno_tex(okno), !!hl_car := procento(CAR_OLS),
                         !!radky("$p$", "OLS")      := p_hodnota(p_t),
                         !!radky("$p$ OLS", "Holm") := p_hodnota(p_t_holm),
                         !!radky("$p$", "SQ")       := p_hodnota(p_SQ),
                         !!hl_garch := procento(CAR_GARCH),
                         !!radky("$p$", "GARCH-t")  := p_hodnota(p_GARCH),
                         !!radky("$p$ GARCH-t", "Holm") := p_hodnota(p_GARCH_holm),
                         !!radky("Zkres.", "okno")  := ano_ne(zkresleno)),
  "priloha_kontrolni", "Kontrolní testy: banky u zpráv o energetice a placebo firmy (40 testů)", zdroj_data,
  paste0("Očekáváme nevýznamné výsledky. Bez korekce je v OLS na 5 % významných ", sum(kontrolni$p_t < alfa), " a v GARCH-t ",
         sum(kontrolni$p_GARCH < alfa), " ze 40 testů (náhodou čekáme asi 2), po Holmovi ", sum(kontrolni$p_t_holm < alfa),
         " a ", sum(kontrolni$p_GARCH_holm < alfa), "."),
  panel = nazvy[kontrolni$rada], zarovnani = c("l", "l", rep("r", 7), "c"), dlouha = TRUE, mezera = 4)

# --- Všechna okna u hlavních událostí -------------------------------------------------------------------------------
okna_vse <- testy05 |> filter(udalost %in% udalosti_hlavni, rada %in% c("CEZ", banky_vse, "LS"))
okna_sir <- okna_vse |> transmute(rada, udalost, okno, hodnota = krizek(procento(CAR), zkresleno)) |>
  pivot_wider(names_from = okno, values_from = hodnota) |>
  left_join(okna_vse |> filter(okno == "[-5,+5]") |> select(rada, udalost, vliv_alfa), by = c("rada", "udalost")) |>
  arrange(match(rada, names(nazvy)), match(udalost, poradi_udalosti))
uloz_tabulku(
  okna_sir |> transmute(`Událost` = udalost, across(all_of(okna_car$okno), identity, .names = "${.col}$"),
                        !!radky("z toho $\\alpha$", "v $[-5,+5]$") := procento(vliv_alfa)),
  "priloha_okna", "Kumulované abnormální výnosy v různých oknech události (v \\%)", zdroj_data,
  paste("Tržní model (OLS). Křížek označuje zkreslené okno. Poslední sloupec: součet odhadnuté konstanty za 11 dnů okna [-5, +5],",
        "o který se CAR v tomto okně snižuje."),
  panel = nazvy[okna_sir$rada])

# --- Odhady tržního modelu ---------------------------------------------------------------------------------------------
odhad <- cti("trzni_model_odhad") |> arrange(match(rada, names(nazvy)))
uloz_tabulku(
  odhad |> transmute(`Řada` = nazvy[rada], !!radky("$\\alpha$", "(\\% denně)") := cislo(100 * alfa, 3),
                     `$p$ ($\\alpha$)` = p_hodnota(alfa_p), `$\\beta$` = cislo(beta, 2),
                     !!radky("sm. chyba", "$\\beta$") := cislo(beta_se, 2), `$p$ ($\\beta$)` = p_hodnota(beta_p),
                     `$R^2$` = cislo(r2, 2), !!radky("$\\sigma$ reziduí", "(\\%)") := procento(sigma),
                     `$n$` = paste0("$", n, "$")),
  "priloha_trzni_model", "Odhady tržního modelu", zdroj_data,
  paste0("Odhadovací okno ", datum_tex(odhad$okno_od[1]), " – ", datum_tex(odhad$okno_do[1]), ", trh STOXX Europe 600, klasické OLS chyby."))

# --- Diagnostika -----------------------------------------------------------------------------------------------------------
# ADF výnosů: tseries::adf.test() nevrací p pod 0,01 -> zapisujeme „≤ 0,010“
diag_p <- cti("diagnostika_p_hodnoty")
uloz_tabulku(
  diag_p |> mutate(across(-test, \(p) if_else(str_detect(test, "ADF") & !is.na(p) & p <= 0.01,
                                               "$\\leq0{,}010$", p_hodnota(p)))) |>
    set_names(c("Test", "ČEZ", "KB", "Moneta", radky("Portfolio", "bank"), radky("ČEZ $-$", "banky"), "Erste", "VIG",
                radky("Philip", "Morris"), radky("STOXX", "600"))),
  "priloha_diagnostika", "Diagnostika tržního modelu (p-hodnoty)", zdroj_data,
  paste("Nulové hypotézy: ADF jednotkový kořen; Durbin-Watson a Ljung-Box nulová autokorelace; Breusch-Pagan a White",
        "homoskedasticita; ARCH LM žádný ARCH efekt; Jarque-Bera normalita. ADF je pro řady cen a výnosů, ostatní testy pro rezidua."),
  mezera = 3)

# --- Parametry GARCH ----------------------------------------------------------------------------------------------------------
garch_par <- cti("robustnost_garch_odhad") |>
  mutate(panel = case_when(model == "LS_bez_AR1" ~ "Pro srovnání: bez AR(1) složky",
                           typ == "ARCH(1)" ~ "Pro srovnání: omezený ARCH(1), Studentovy inovace",
                           rozdeleni == "norm" ~ "Pro srovnání: GARCH(1,1), normální inovace",
                           TRUE ~ "GARCH(1,1), Studentovy inovace (rozhodující)")) |>
  arrange(match(panel, unique(panel)), match(rada, names(nazvy)))
uloz_tabulku(
  garch_par |> transmute(`Řada` = nazvy[rada], `$\\rho$` = cislo(rho, 3), !!radky("$\\alpha$", "(\\%)") := cislo(100 * alfa, 3),
                         `$\\beta$` = cislo(beta, 2), !!radky("$\\omega$", "$\\cdot10^{5}$") := cislo(1e5 * omega, 2),
                         `$a$` = cislo(a, 3), `$b$` = cislo(b, 3), `$a+b$` = cislo(perzistence, 3),
                         `$\\nu$` = cislo(if_else(is.finite(nu), nu, NA), 2),
                         !!radky("dlouhodobá", "$\\sigma$ (\\%)") := procento(sigma_dlouhodoba), BIC = cislo(BIC, 3)),
  "priloha_garch", "Odhadnuté parametry modelů GARCH", zdroj_data,
  paste("Odhad jen z odhadovacího okna (250 dní). U KB, Monety a portfolia bank vychází b přibližně 0, model je fakticky ARCH(1).",
        "AR(1) koeficient u rozdílu ČEZ - banky: p = ", sub(".", ",", sprintf("%.3f", garch_par$p_rho[garch_par$model == "LS"]), fixed = TRUE), "."),
  panel = garch_par$panel, mezera = 4)

# --- Alternativní specifikace: trh, okno, nulová α, Dimson, β = 1 ---------------------------------------------------------------
rob <- cti("robustnost_car")
varianty_ols <- c("Hlavní (STOXX, 250 dní)"         = "Hlavní model",
                  "Nulová α"                        = "Nulová $\\alpha$",
                  "Trh = PX"                        = "Trh PX",
                  "Trh = bankovní ETF"              = "Trh bankovní ETF",
                  "Okno 120 dní"                    = "Okno 120 dní",
                  "Okno rok 2021"                   = "Okno rok 2021",
                  "Okno rok 2021, STOXX_EXSA"       = "Okno 2021, opravený STOXX",
                  "Dimson (R_m,t a R_m,t−1)"        = "Dimsonova úprava",
                  "Příloha: tržně očištěný (β = 1)" = "Tržně očištěný ($\\beta=1$)",
                  "LS: AR(1), konstantní rozptyl"   = "AR(1), konstantní rozptyl")
stopifnot(all(names(varianty_ols) %in% rob$varianta))
# Řádky = varianty, sloupce = události, buňka = dva řádky textu podle funkce `bunka`
tabulka_variant <- function(rady, varianty, sloupce, bunka) {
  rob |> filter(rada %in% rady, udalost %in% sloupce, okno %in% okna_rodin, varianta %in% names(varianty),
                rodina %in% c("H1", "H2")) |>
    mutate(hodnota = bunka(CAR, p, p_holm), panel = paste0(nazvy[rada], ", okno ", okno_tex(okno))) |>
    select(panel, rada, okno, varianta, udalost, hodnota) |>
    pivot_wider(names_from = udalost, values_from = hodnota, values_fill = bez_cisla) |>
    arrange(match(rada, rady), match(okno, okna_rodin), match(varianta, names(varianty))) |>
    transmute(panel, Varianta = varianty[varianta], pick(all_of(sloupce)))
}
car_a_holm <- \(CAR, p, p_holm) radky(procento(CAR), paste0("(", p_hodnota(p_holm), ")"), zarovnat = "r")
p_a_holm   <- \(CAR, p, p_holm) radky(p_hodnota(p), paste0("(", p_hodnota(p_holm), ")"), zarovnat = "r")
poznamka_variant <- "CAR v %, v závorce p po Holmovi (v každé variantě zvlášť). Konstantní rozptyl."

rob_cez <- tabulka_variant("CEZ", varianty_ols, udalosti_hlavni, car_a_holm)
uloz_tabulku(rob_cez |> select(-panel), "priloha_robustnost_cez", "Citlivost výsledků ČEZ na specifikaci tržního modelu",
             paste(zdroj_data, "a pse.cz"), poznamka_variant, panel = rob_cez$panel)
rob_banky <- tabulka_variant(c("BANKY", "LS"), varianty_ols, c("E1", "E2", "E3"), car_a_holm)
uloz_tabulku(rob_banky |> select(-panel), "priloha_robustnost_banky",
             "Citlivost výsledků portfolia bank a rozdílu ČEZ $-$ banky na specifikaci tržního modelu",
             paste(zdroj_data, "a pse.cz"),
             paste(poznamka_variant, "Bankovní ETF (STOXX Europe 600 Banks) má rodinu H1 jen o 30 testech, p po Holmovi proto nejsou s ostatními",
                   "variantami přímo srovnatelné. Rozdíl ČEZ - banky se u E3 netestuje (výsledky bank za 3. čtvrtletí)."),
             panel = rob_banky$panel, dlouha = TRUE)

# --- Měna a Dimsonova úprava ------------------------------------------------------------------------------------------------------
mena <- cti("robustnost_mena") |> select(varianta, beta, beta_kurz, p_beta_kurz, udalost, CAR_OLS) |>
  pivot_wider(names_from = udalost, values_from = CAR_OLS)
uloz_tabulku(
  mena |> transmute(Varianta = c("STOXX v EUR (hlavní)", "STOXX v CZK", "STOXX v EUR a kurz")[match(varianta, unique(varianta))],
                    `$\\beta$` = cislo(beta, 2), !!radky("$\\delta$", "(kurz)") := cislo(beta_kurz, 2),
                    `$p$ ($\\delta$)` = p_hodnota(p_beta_kurz), across(all_of(udalosti_hlavni), procento)),
  "priloha_mena", "Citlivost abnormálních výnosů ČEZ na měnu tržního indexu (okno $[0]$, v \\%)", zdroj_data,
  "Kurz: změna logaritmu EUR/CZK jako druhý faktor tržního modelu. Hlavní varianta odpovídá tabulce hlavních výsledků.")
dimson <- cti("robustnost_dimson") |> arrange(match(rada, names(nazvy)))
uloz_tabulku(
  dimson |> transmute(`Řada` = nazvy[rada], !!radky("$\\beta$ hlavní", "model") := cislo(beta_hlavni, 2),
                      `$\\beta_{t-1}$` = cislo(beta_lag, 2), `$p$ ($\\beta_{t-1}$)` = p_hodnota(p_lag),
                      `$\\beta_t$` = cislo(beta_0, 2),
                      `$\\beta_{t+1}$` = cislo(beta_lead, 2), `$p$ ($\\beta_{t+1}$)` = p_hodnota(p_lead),
                      !!radky("součet", "$\\beta$") := cislo(beta_soucet, 2), !!radky("sm. chyba", "součtu") := cislo(se_soucet, 2)),
  "priloha_dimson", "Dimsonova úprava pro nesynchronní obchodování", zdroj_data,
  "Regrese výnosu na výnos trhu ve dnech t-1, t a t+1; součet tří koeficientů je Dimsonova beta.")

# --- Varianty modelu volatility (informační sady GARCH) -----------------------------------------------------------------------------
varianty_vol <- c("Hlavní (STOXX, 250 dní)"          = "Konstantní rozptyl (plán)",
                  "Volatilita ex ante (05)"          = "Volatilita ex ante",
                  "GARCH-t, do dne před oknem"       = "GARCH-t, do $t=-1$ (rozhodující)",
                  "GARCH-t, do t = −6"               = "GARCH-t, do $t=-6$",
                  "GARCH-t, průběžný odhad"          = "GARCH-t, průběžný odhad",
                  "GARCH-normální, do dne před oknem" = "GARCH normální, do $t=-1$",
                  "GARCH-normální, do t = −6"        = "GARCH normální, do $t=-6$")
stopifnot(all(names(varianty_vol) %in% rob$varianta))
rob_vol <- tabulka_variant(c("CEZ", "BANKY", "LS"), varianty_vol, udalosti_hlavni, p_a_holm)
uloz_tabulku(rob_vol |> select(-panel), "priloha_garch_varianty", "P-hodnoty podle modelu volatility a informační sady", zdroj_data,
             paste("První řádek buňky: p bez korekce, v závorce p po Holmovi (v každé variantě zvlášť). Uvedeny jsou jen testy z rodin H1 a H2.",
                   "Volatilita ex ante je u E0a odhadnutá jen z 13 dnů, proto nespolehlivá."),
             panel = rob_vol$panel, dlouha = TRUE)

# --- E1: dvě výzkumné otázky ------------------------------------------------------------------------------------------------------------
e1 <- cti("robustnost_e1_dve_otazky") |> filter(rada %in% c("CEZ", banky_vse, "LS")) |>
  mutate(info = if_else(str_detect(otazka, "^1"), -1, -2)) |>
  arrange(match(rada, names(nazvy)), desc(info), match(okno, okna_car$okno))
uloz_tabulku(
  e1 |> transmute(!!radky("Informace", "do") := paste0("$t=", info, "$"), Okno = okno_tex(okno), !!hl_car := procento(CAR_OLS),
                  !!radky("$p$", "OLS") := p_hodnota(p_OLS), !!hl_garch := procento(CAR_GARCH),
                  !!radky("předpověď", "$\\sigma$ (\\%)") := procento(sigma_predpoved), !!radky("$p$", "GARCH-t") := p_hodnota(p_GARCH),
                  Test = if_else(info == -1, "z plánu", "exploratorní")),
  "priloha_e1", "Reakce na E1: samotné oznámení a celá sekvence únik a oznámení", zdroj_data,
  paste("Informace do t = -1 (6. 10. 2022) zahrnují únik, informace do t = -2 (5. 10. 2022) ne. P-hodnoty jsou bez korekce.",
        "Testy s informacemi do t = -2 byly formulovány až po výsledcích."),
  panel = nazvy[e1$rada], zarovnani = c("l", "l", rep("r", 5), "l"), dlouha = TRUE)

# --- Placebo dny -------------------------------------------------------------------------------------------------------------------------------
testy_pl  <- c("t-test", "SQ test", "t-test, volatilita ex ante", "GARCH-t")
hl_testy  <- c("t-test (OLS)", "SQ test", radky("t-test,", "ex ante"), "GARCH-t")
podil_ci  <- \(podil, dolni, horni) paste0(procento(podil), " (", procento(dolni), "–", procento(horni), ")")
placebo_siroka <- function(d, skupiny) {
  d |> mutate(hodnota = podil_ci(podil, binom_ci_dolni, binom_ci_horni)) |>
    select(all_of(skupiny), rada, test, hodnota) |>
    pivot_wider(names_from = test, values_from = hodnota, values_fill = bez_cisla) |>
    arrange(across(all_of(skupiny)), match(rada, names(nazvy)))
}
placebo <- cti("robustnost_placebo_dny") |>
  mutate(v_okne = obdobi == "odhadovací okno")
pocet_dni <- \(okno_odhadu, N, jaky_test) placebo |> filter(v_okne == okno_odhadu, dni == N, test == jaky_test) |> pull(n) |> unique()
placebo_tab <- placebo_siroka(placebo, c("v_okne", "dni")) |>
  rowwise() |>
  mutate(panel = paste0(if_else(v_okne, "Odhadovací okno", "Červen–prosinec 2022"), ", okno o délce ", dni, if_else(dni == 1, " den", " dny"),
                        " ($n=", pocet_dni(v_okne, dni, "GARCH-t"), "$",
                        if_else(v_okne, "", paste0(", ex ante $", pocet_dni(FALSE, dni, "t-test, volatilita ex ante"), "$")), ")")) |>
  ungroup()
uloz_tabulku(
  placebo_tab |> transmute(`Řada` = nazvy[rada], pick(all_of(testy_pl))) |> set_names(c("Řada", hl_testy)),
  "priloha_placebo", "Četnost zamítnutí ve dnech mimo vybraná okna událostí (v \\%)", zdroj_data,
  paste("Podíl dnů s p < 0,05, v závorce 95% binomický interval (předpokládá nezávislé dny, proto jen orientační). Nominální hodnota je 5 %.",
        "Dny nejsou bez zpráv, nejde tedy o čistý odhad chyby prvního druhu. V odhadovacím okně jsou parametry GARCH odhadnuté",
        "i na testovaných dnech. Ex ante se počítá jen pro dny, kterým předchází aspoň 20 dnů mimo okna."),
  panel = placebo_tab$panel, dlouha = TRUE, mezera = 4)
stejne <- placebo_siroka(cti("robustnost_placebo_stejne_dny"), "dni")
uloz_tabulku(
  stejne |> transmute(`Řada` = nazvy[rada], pick(all_of(testy_pl))) |> set_names(c("Řada", hl_testy)),
  "priloha_placebo_stejne_dny", "Srovnání metod na stejných placebo dnech (červen–prosinec 2022, v \\%)", zdroj_data,
  "Jen dny, pro které jde spočítat i volatilita ex ante. V závorce 95% binomický interval.",
  panel = paste0("Okno o délce ", stejne$dni, if_else(stejne$dni == 1, " den ($n=49$)", " dny ($n=45$)")), mezera = 4)
stopifnot(all(cti("robustnost_placebo_stejne_dny")$n == if_else(cti("robustnost_placebo_stejne_dny")$dni == 1, 49, 45)))

# Měsíční rozklad: počty zamítnutí, dny zamítnutí hlavního t-testu
mesice_nazvy <- c("06" = "červen", "07" = "červenec", "08" = "srpen", "09" = "září", "10" = "říjen", "11" = "listopad", "12" = "prosinec")
mesice <- cti("robustnost_placebo_mesice") |> filter(dni == 1, rada %in% c("CEZ", "BANKY", "LS"), test != "t-test, volatilita ex ante")
mesice_tab <- mesice |> select(rada, mesic, n, test, zamitnuto) |> pivot_wider(names_from = test, values_from = zamitnuto) |>
  left_join(mesice |> filter(test == "t-test") |> select(rada, mesic, dny_zamitnuti), by = c("rada", "mesic")) |>
  arrange(match(rada, names(nazvy)), mesic)
uloz_tabulku(
  mesice_tab |> transmute(`Měsíc 2022` = mesice_nazvy[str_sub(mesic, 6)], `Dnů` = paste0("$", n, "$"),
                          across(c(`t-test`, `SQ test`, `GARCH-t`), \(x) paste0("$", x, "$")),
                          `Dny zamítnutí t-testem` = coalesce(dny_zamitnuti, bez_cisla)),
  "priloha_placebo_mesice", "Počet zamítnutí ve dnech mimo okna událostí podle měsíců (jednodenní okno)", zdroj_data,
  "Počet dnů s p < 0,05. V říjnu 2022 žádný den mimo okna událostí nezbyl.",
  panel = nazvy[mesice_tab$rada], zarovnani = c("l", rep("r", 4), "l"))
zpravy_pl <- cti("robustnost_placebo_zpravy") |> filter(rada == "CEZ")
uloz_tabulku(
  zpravy_pl |> transmute(Datum = datum_tex(datum), `Zpráva` = zprava, !!radky("AR ČEZ", "(\\%)") := procento(CAR_OLS),
                         !!radky("$p$", "t-test") := p_hodnota(`t-test`), !!radky("$p$", "GARCH-t") := p_hodnota(`GARCH-t`)),
  "priloha_placebo_zpravy", "Zprávy o dani a cenách energií v placebo dnech (září 2022)",
  paste("vlastní zpracování na základě", paste(c("dat Yahoo Finance a Investing.com", unique(zpravy_pl$zdroj)), collapse = "; ")),
  "Dny se známou zprávou z placeba nevyřazujeme. P-hodnoty jsou bez korekce.",
  zarovnani = c("l", sloupec_textu(7), "r", "r", "r"))

# --- Síla testu ---------------------------------------------------------------------------------------------------------------------------------------
sila <- cti("sila_testu") |> mutate(panel = if_else(str_detect(model, "OLS"), "Tržní model (OLS), všechny události", "GARCH-t, předpověď pro danou událost"))
uloz_tabulku(
  sila |> transmute(`Řada` = nazvy[rada], `Událost` = if_else(udalost == "všechny", bez_cisla, udalost), Okno = okno_tex(okno),
                    !!radky("sm. chyba", "(\\%)") := procento(se), !!radky("práh bez", "korekce (\\%)") := procento(prah_bez_korekce),
                    !!radky("práh,", "Holm (\\%)") := procento(prah_holm_1), !!radky("síla pro", "$-3$ \\% (\\%)") := procento(sila_3pct),
                    !!radky("efekt pro", "sílu 80 \\% (\\%)") := procento(efekt_sila80)),
  "priloha_sila_testu", "Jak velkou reakci by testy dokázaly odhalit", zdroj_data,
  paste("Práh: nejmenší absolutní hodnota CAR, kterou test zamítne na 5 % bez korekce, resp. v prvním kroku Holmovy korekce (40 testů,",
        "u rozdílu ČEZ - banky 4). Síla a efekt jsou spočítané pro první krok Holmovy korekce."),
  panel = sila$panel, zarovnani = c("l", "l", "l", rep("r", 5)), mezera = 4)

# --- Kontrola balíčkem EventStudy --------------------------------------------------------------------------------------------------------------------------
es <- cti("kontrola_eventstudy") |> arrange(match(model, unique(model)), match(rada, names(nazvy))) |>
  summarise(across(c(rozdil_alfa, rozdil_beta, rozdil_CAR, rozdil_p, rozdil_p_po_korekci), \(x) max(abs(x))), .by = c(model, rada)) |>
  arrange(desc(str_detect(model, "OLS")))
uloz_tabulku(
  es |> transmute(`Řada` = nazvy[rada], `$\\Delta\\alpha$` = vedecky(rozdil_alfa), `$\\Delta\\beta$` = vedecky(rozdil_beta),
                  !!radky("$\\Delta$CAR", "(p. b.)") := vedecky(100 * rozdil_CAR), `$\\Delta p$` = vedecky(rozdil_p),
                  !!radky("$\\Delta p$ po", "korekci") := if_else(str_detect(model, "OLS"), vedecky(rozdil_p_po_korekci), bez_cisla)),
  "priloha_eventstudy", "Kontrola ručních výpočtů balíčkem EventStudy", zdroj_data,
  paste("Největší absolutní rozdíl přes události E0a-E3 a okna [0] a [0, +1]. Balíček nemá v t-testu korekci na chybu predikce;",
        "po jejím doplnění jsou p-hodnoty shodné. U GARCH používá průměrnou volatilitu odhadovacího okna, p-hodnoty proto nejsou srovnatelné."),
  panel = if_else(str_detect(es$model, "OLS"), "Tržní model (OLS)", "GARCH(1,1), normální inovace"))

# --- Doplňkové události a Erste ------------------------------------------------------------------------------------------------------------------------------------
doplnky <- testy05 |>
  filter(okno %in% okna_rodin, rodina == "doplňkové",
         rada == "CEZ" | (rada == "BANKY" & udalost %in% c("E2b", "E4a", "E4b")) | rada == "ERBAG") |>
  left_join(garch_r |> select(-p_GARCH_holm), by = c("rada", "udalost", "okno")) |> serad()
uloz_tabulku(
  doplnky |> transmute(`Událost` = udalost, `$t=0$` = datum_tex(t0), Okno = okno_tex(okno), !!hl_car := procento(CAR),
                       !!radky("$p$", "OLS") := p_hodnota(p_t), !!radky("$p$", "SQ") := p_hodnota(p_SQ),
                       !!hl_garch := procento(CAR_GARCH), !!radky("$p$", "GARCH-t") := p_hodnota(p_GARCH),
                       !!radky("Zkres.", "okno") := ano_ne(zkresleno)),
  "priloha_doplnkove", "Doplňkové události a Erste (bez korekce na počet testů)", paste0(zdroj_data, "; zprávy MF ČR, ČT24, ČTK, CNN Prima a Fio banky"),
  paste("E0c1: Stanjura daň vážně zvažuje. E0c2: zmíněna energetika, banky a třetí sektor. E2b: Sněmovna se nepřiklonila k dani za rok 2022",
        "(očekáváme kladnou reakci). E4a: schválení Senátem. E4b: podpis prezidentem. GARCH-t se pro E4a a E4b nepočítal."),
  panel = nazvy[doplnky$rada], zarovnani = c("l", "l", "l", rep("r", 5), "c"), dlouha = TRUE, mezera = 5)

# =============================================================================
# 4) Grafy (bez titulku v obrázku; návrh titulku a zdroje je v komentáři u každého grafu)
# =============================================================================
# Řady se liší barvou, tvarem bodu i typem čáry -> graf je čitelný i černobíle
modra    <- "#1c5cab"
oranzova <- "#eb6834"
vzhled <- theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "grey90", linewidth = 0.3),
        strip.text = element_text(face = "bold"), axis.title = element_text(size = 9), axis.text = element_text(size = 8.5),
        legend.text = element_text(size = 9), legend.title = element_text(size = 9),
        plot.margin = margin(2, 2, 2, 2), plot.background = element_rect(fill = "white", colour = NA))
osa_cislo <- scales::label_number(decimal.mark = ",", style_negative = "minus")
uloz_graf <- function(graf, nazev, vyska) {
  soubor <- file.path(cesta_grafy, paste0("final_", nazev))
  ggsave(paste0(soubor, ".pdf"), graf, width = 16, height = vyska, units = "cm", device = cairo_pdf)
  ggsave(paste0(soubor, ".png"), graf, width = 16, height = vyska, units = "cm", dpi = 300)
}

# --- Graf 1: CAR kolem hlavních událostí -----------------------------------------------------------------------
# Návrh titulku: Kumulované abnormální výnosy ČEZ a portfolia bank kolem hlavních událostí
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: CAR z tržního modelu (OLS) kumulovaný od t = −5. Přerušovaná čára: t = 0, první obchodní den, kdy se
#   zpráva mohla promítnout do cen; tečkovaná čára u E1: únik informací 6. 10. 2022 (t = −1). Portfolio bank: KB a
#   Moneta se stejnými vahami.
popisky <- c(CEZ = "ČEZ", BANKY = "Portfolio bank")
panely  <- udalosti |> filter(id %in% udalosti_hlavni) |> mutate(panel = paste0(id, " (", datum_tex(t0), ")"))
car_graf <- cti("ar_udalosti") |> filter(udalost %in% udalosti_hlavni, rada %in% names(popisky)) |>
  mutate(panel = factor(udalost, levels = panely$id, labels = panely$panel), rada = factor(rada, levels = names(popisky)))
unik <- tibble(panel = factor(panely$panel[panely$id == "E1"], levels = panely$panel), t = -1)
graf1 <- ggplot(car_graf, aes(t, 100 * CAR_od_zacatku, colour = rada, shape = rada, linetype = rada)) +
  geom_hline(yintercept = 0, colour = "grey50", linewidth = 0.3) +
  geom_vline(xintercept = 0, colour = "grey30", linewidth = 0.35, linetype = "42") +
  geom_vline(data = unik, aes(xintercept = t), colour = "grey30", linewidth = 0.35, linetype = "11") +
  geom_text(data = unik, aes(x = t, label = "únik"), y = -20.5, hjust = 1.15, size = 2.9, colour = "grey20", inherit.aes = FALSE) +
  geom_line(linewidth = 0.6) +
  geom_point(size = 1.5, fill = "white", stroke = 0.6) +
  facet_wrap(~ panel, ncol = 3, axes = "all_x") +
  scale_colour_manual(values = c(CEZ = modra, BANKY = oranzova), labels = popisky, name = NULL) +
  scale_shape_manual(values = c(CEZ = 16, BANKY = 24), labels = popisky, name = NULL) +
  scale_linetype_manual(values = c(CEZ = "solid", BANKY = "31"), labels = popisky, name = NULL) +
  scale_x_continuous(breaks = seq(okno_graf[1], okno_graf[2], 1),
                     labels = \(x) if_else(x %in% c(-5, 0, 5), if_else(x > 0, paste0("+", x), sub("-", "−", x)), "")) +
  scale_y_continuous(labels = osa_cislo) +
  labs(x = "Obchodní den vůči události", y = "CAR od t = −5 (%)") +
  vzhled + theme(panel.grid.major.x = element_blank(), axis.ticks.x = element_line(colour = "grey50", linewidth = 0.3),
                 legend.position = "inside", legend.position.inside = c(0.86, 0.28), legend.direction = "vertical",
                 legend.key.width = unit(1, "cm"))
uloz_graf(graf1, "graf1_car", 10.5)

# --- Graf 2: citlivost závěrů na model volatility -------------------------------------------------------------------
# Návrh titulku: Citlivost závěrů o reakci ČEZ na model volatility
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: Body jsou CAR, tvar bodu ukazuje významnost na hladině 5 % po Holmově korekci (v každé variantě zvlášť,
#   40 testů rodiny H1). Úsečky ±1,96 směrodatné chyby jsou jen orientační a korekci nezahrnují. Křížek: volatilita ex
#   ante odhadnutá jen z několika dnů. Okna E2 a E0a [0, +1] jsou zkreslená jinými zprávami.
varianty_graf <- c("Hlavní (STOXX, 250 dní)"           = "Konstantní rozptyl\n(plánovaný model)",
                   "Volatilita ex ante (05)"           = "Volatilita ex ante",
                   "GARCH-t, do dne před oknem"        = "GARCH-t, do t = −1\n(rozhodující)",
                   "GARCH-t, do t = −6"                = "GARCH-t, do t = −6",
                   "GARCH-t, průběžný odhad"           = "GARCH-t, průběžný odhad",
                   "GARCH-normální, do dne před oknem" = "GARCH normální, do t = −1")
malo_dni <- testy05 |> filter(rada == "CEZ", udalost %in% c("E0a", "E0b", "E1", "E2"), !ex_ante_spolehlive) |> distinct(udalost, n_dni_ex_ante)
stopifnot(all(names(varianty_graf) %in% rob$varianta), nrow(malo_dni) == 1)
stavy <- c("významné", "nevýznamné", paste0("nespolehlivé (odhad z ", malo_dni$n_dni_ex_ante, " dnů)"))
graf2_data <- rob |>
  filter(rada == "CEZ", rodina == "H1", udalost %in% c("E0a", "E0b", "E1", "E2"), varianta %in% names(varianty_graf)) |>
  mutate(stav = case_when(str_detect(varianta, "ex ante") & udalost %in% malo_dni$udalost ~ stavy[3],
                          p_holm < alfa ~ stavy[1], TRUE ~ stavy[2]) |> factor(levels = stavy),
         varianta = factor(varianta, levels = rev(names(varianty_graf)), labels = rev(varianty_graf)),
         okno = factor(okno, levels = okna_rodin, labels = c("okno [0]", "okno [0, +1]")))
graf2 <- ggplot(graf2_data, aes(100 * CAR, varianta, shape = stav)) +
  geom_vline(xintercept = 0, colour = "grey50", linewidth = 0.3) +
  geom_linerange(aes(xmin = 100 * (CAR - 1.96 * se), xmax = 100 * (CAR + 1.96 * se)), colour = modra, linewidth = 0.4, alpha = 0.6) +
  geom_point(colour = modra, fill = "white", size = 2, stroke = 0.8) +
  facet_grid(okno ~ udalost) +
  scale_shape_manual(values = c(16, 21, 4), drop = FALSE, name = "CAR po Holmově korekci na hladině 5 %:") +
  guides(shape = guide_legend(title.position = "top", title.hjust = 0.5)) +
  scale_x_continuous(breaks = c(-20, -10, 0), labels = osa_cislo) +
  labs(x = "CAR ČEZ (%)", y = NULL) +
  vzhled + theme(panel.grid.major.y = element_blank(), legend.position = "top", legend.location = "plot", legend.justification = "center",
                 legend.margin = margin(0, 0, 0, 0), legend.box.margin = margin(0, 0, -4, 0),
                 panel.spacing.x = unit(0.4, "cm"), panel.spacing.y = unit(0.4, "cm"))
uloz_graf(graf2, "graf2_volatilita", 10.5)

# --- Graf 3 (volitelný): četnost zamítnutí v placebo dnech -----------------------------------------------------------------
# Návrh titulku: Podíl zamítnutí na hladině 5 % ve dnech mimo vybraná okna událostí (jednodenní okno)
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: Úsečky jsou 95% binomické intervaly, svislá čára nominálních 5 %. Dny mimo okna nejsou bez zpráv (zejména
#   září 2022), nejde tedy o čistý odhad chyby prvního druhu. V odhadovacím okně jsou parametry GARCH odhadnuté i na
#   testovaných dnech.
testy_graf <- c("t-test" = "t-test (OLS)", "SQ test" = "SQ test", "GARCH-t" = "GARCH-t")
graf3_data <- placebo |> filter(dni == 1, test %in% names(testy_graf), rada %in% c("CEZ", "BANKY", "LS")) |>
  mutate(obdobi = factor(if_else(v_okne, "odhadovací okno", "červen–prosinec 2022"), levels = c("červen–prosinec 2022", "odhadovací okno")),
         rada = factor(rada, levels = c("CEZ", "BANKY", "LS"), labels = c("ČEZ", "Portfolio bank", "ČEZ − banky")),
         test = factor(test, levels = rev(names(testy_graf)), labels = rev(testy_graf)))
posun <- position_dodge(width = 0.55, reverse = TRUE)
graf3 <- ggplot(graf3_data, aes(100 * podil, test, shape = obdobi, colour = obdobi, group = obdobi)) +
  geom_vline(xintercept = 100 * alfa, colour = "grey30", linewidth = 0.35, linetype = "42") +
  geom_linerange(aes(xmin = 100 * binom_ci_dolni, xmax = 100 * binom_ci_horni), linewidth = 0.4, position = posun) +
  geom_point(fill = "white", size = 2, stroke = 0.8, position = posun) +
  facet_wrap(~ rada, nrow = 1) +
  scale_shape_manual(values = c(16, 22), name = NULL) +
  scale_colour_manual(values = c(modra, "grey45"), name = NULL) +
  scale_x_continuous(breaks = c(0, 5, 10, 15, 20, 25), limits = c(0, NA), labels = osa_cislo) +
  labs(x = "Podíl dnů s p < 0,05 (%)", y = NULL) +
  vzhled + theme(panel.grid.major.y = element_blank(), legend.position = "top", legend.justification = "right",
                 legend.box.margin = margin(0, 0, -4, 0), panel.spacing.x = unit(0.5, "cm"))
uloz_graf(graf3, "graf3_placebo", 6.5)

# =============================================================================
# 5) Preambule a kontroly
# =============================================================================
writeLines(c(
  "% Balíčky potřebné pro output/tables/final_*.tex. Vygeneroval skript R/07_vystupy.R.",
  "% Předpoklad: pdflatex, \\usepackage[utf8]{inputenc}, \\usepackage[T1]{fontenc}, \\usepackage[czech]{babel}.",
  "\\usepackage{booktabs}    % \\toprule, \\midrule, \\bottomrule, \\addlinespace",
  "\\usepackage{array}       % sloupce >{\\raggedright\\arraybackslash}p{...}",
  "\\usepackage{makecell}    % víceřádkové hlavičky a buňky",
  "\\usepackage{longtable}   % dlouhé tabulky v příloze",
  "\\usepackage{graphicx}    % grafy final_*.pdf",
  "% Nepovinné: \\usepackage{threeparttable} pro poznámky pod tabulkou. Tabulky samy nepoužívají multirow, xcolor ani tabularx.",
  "",
  "% Titulek dlouhých tabulek (longtable) musí být uvnitř prostředí, proto se předává tímto makrem.",
  "\\newcommand{\\titulektabulky}{}",
  "",
  "% --- Příklad: běžná tabulka ---",
  "% \\begin{table}[htbp]\\centering",
  "%   \\caption{Rozklad reakce na oznámení daně (E1) po dnech (v \\%)}\\label{tab:rozklad}",
  "%   \\input{tables/final_tab3_rozklad_e1.tex}",
  "%   \\par\\smallskip\\footnotesize Zdroj: ...",
  "% \\end{table}",
  "% --- Příklad: dlouhá tabulka (mimo prostředí table) ---",
  "% \\renewcommand{\\titulektabulky}{\\caption{Kompletní výsledky testů H1}\\label{tab:h1}\\\\}",
  "% \\input{tables/final_priloha_h1.tex}",
  "% \\noindent{\\footnotesize Zdroj: ...}",
  "% --- Příklad: graf ---",
  "% \\includegraphics[width=\\textwidth]{figures/final_graf1_car.pdf}"
), file.path(cesta_tabulky, "preambule.tex"))

# Znaky, které pdflatex s T1 a inputenc nezná (řecká písmena, matematické mínus …), by překlad zastavily
tex_soubory <- list.files(cesta_tabulky, "^final_.*\\.tex$", full.names = TRUE)
nezname <- map(set_names(tex_soubory, basename(tex_soubory)), \(s) {
  z <- unique(strsplit(paste(readLines(s), collapse = ""), "")[[1]])
  z[utf8ToInt(paste(z, collapse = "")) > 127 & !str_detect("áčďéěíňóřšťúůýžÁČĎÉĚÍŇÓŘŠŤÚŮÝŽ–„“", fixed(z))]
}) |> keep(\(z) length(z) > 0)
if (length(nezname) > 0) stop("Znaky, které pdflatex nezná: ", paste(names(nezname), map_chr(nezname, paste, collapse = " "), collapse = "; "))

options(width = 160)
cat("\n=== Šířka tabulek (cm, dokument s písmem 12 pt, k dispozici 16 cm) ===\n")
prehled_sirek |> mutate(sirka_cm = round(sirka_cm, 1)) |> as.data.frame() |> print(row.names = FALSE)
if (any(prehled_sirek$sirka_cm > sirka_stranky))
  stop("Na stránku se nevejdou: ", paste(prehled_sirek$tabulka[prehled_sirek$sirka_cm > sirka_stranky], collapse = ", "))
