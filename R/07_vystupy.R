# =============================================================================
# 07_vystupy.R
# Finální tabulky a grafy do práce (LaTeX v Overleafu: pdflatex, babel czech).
# Nic se tu nepočítá ani netestuje: skript jen čte hotová CSV z 02–06b, vybere řádky
# a zaokrouhlí je až při výstupu. Spouštět po 06a_doplnky.R a 06b_kontrola_eventstudy.R.
#
# Tabulky: každá dvakrát, output/tables/final_<nazev>.csv (kontrola, citace) a .tex.
#   .tex obsahuje jen tabular (dlouhé tabulky longtable); návrh titulku, zdroje a poznámky je
#   v komentáři na začátku souboru. Balíčky jsou v output/tables/preambule.tex.
#   Výjimky: tabulka 1 má v .tex zkrácené texty (souběžné zprávy jsou v poznámce) a tabulka 2 je
#   v .tex maticová. CSV mají úplné popisy a rozlišené názvy sloupců i u víceúrovňových hlaviček.
# Zarovnání čísel: v jednom sloupci má každé číslo stejný počet desetinných míst a sloupec je
#   zarovnaný vpravo -> desetinné čárky jsou pod sebou (proto není potřeba balíček siunitx).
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
  # kratší exponent doplnit neviditelnou číslicí, aby čárky ve sloupci zůstaly pod sebou
  if_else(x == 0, "$0$", paste0("$", sub(".", "{,}", sprintf("%.1f", x / 10^rad), fixed = TRUE),
                                "\\cdot10^{", rad, if_else(abs(rad) < 10, "\\phantom{0}", ""), "}$"))
}
# Číslo menší než 10 doplněné zleva neviditelnou číslicí (čísla uvnitř buňky, např. v intervalu)
doplnene <- \(text, x) paste0(if_else(!is.na(x) & abs(round(x, 2)) < 10, "\\phantom{0}", ""), text)
# Křížek u hodnoty ze zkresleného okna; \rlap = nezabírá místo, čísla zůstanou zarovnaná
krizek   <- \(text, ma) paste0(text, if_else(ma, "\\rlap{$^{\\dagger}$}", ""))
ano_ne   <- \(x) if_else(x, "ano", "ne")
# Text na víc řádků (hlavičky, hodnota s p-hodnotou pod ní)
radky    <- function(..., zarovnat = "c") paste0("\\makecell[", zarovnat, "]{", paste(..., sep = "\\\\"), "}")
datum_tex <- \(d) paste0(day(d), ". ", month(d), ". ", year(d))


typ_slovy   <- c(oficialni = "oficiální", neoficialni = "neoficiální")
typ_zkratka <- c(oficialni = "ofic.", neoficialni = "neofic.")

nazvy <- c(CEZ = "ČEZ", KOMB = "KB", MONET = "Moneta", BANKY = "Portfolio bank", LS = "ČEZ $-$ banky",
           ERBAG = "Erste", VIG = "VIG", TABAK = "Philip Morris")
okno_tex <- \(o) paste0("$", o, "$")                     # "[0,+1]" -> $[0,+1]$

# --- Z LaTeXu na prostý text (do CSV a pro výpočet šířky) ------------------------------
prosty <- function(x) {
  x |>
    str_replace_all("\\\\makecell\\[.\\]\\{(.*)\\}$", "\\1") |>
    str_replace_all(fixed("\\boldmath "), "") |>
    str_replace_all("\\\\rlap\\{\\$\\^\\{\\\\dagger\\}\\$\\}", "†") |>
    str_replace_all("\\\\phantom\\{0\\}", "") |>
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
#   csv_d      tabulka do CSV, když má .tex jiný tvar (csv_panel = její panely); jinak se zapíše d
#   nadhlavicka  názvy skupin a počty sloupců, při více úrovních seznam zdola nahoru
#   odstup     volitelný příkaz LaTeXu pro mezeru mezi řádky s delšími texty
prehled_sirek <- tibble()
uloz_tabulku <- function(d, nazev, titulek, zdroj, poznamka = NULL, panel = NULL, zarovnani = NULL,
                         dlouha = FALSE, velikost = "\\footnotesize", mezera = 6, csv_d = d, csv_panel = panel,
                         nadhlavicka = NULL, odstup = "") {
  stopifnot(!anyNA(d), is.null(panel) || length(panel) == nrow(d), velikost %in% names(velikost_pt))
  if (is.null(zarovnani)) zarovnani <- c("l", rep("r", ncol(d) - 1))

  # CSV: stejné zaokrouhlené hodnoty jako v LaTeXu, jen jako prostý text
  csv <- csv_d |> mutate(across(everything(), na_text)) |> set_names(na_text(names(csv_d)))
  if (!is.null(csv_panel)) csv <- csv |> mutate(Panel = na_text(csv_panel), .before = 1)
  write_csv(csv, file.path(cesta_tabulky, paste0("final_", nazev, ".csv")))

  tabulka <- kable(d, format = "latex", booktabs = TRUE, escape = FALSE, longtable = dlouha,
                   align = zarovnani, linesep = odstup)
  # Při dvou úrovních přidáváme nejprve modely a nad ně časová okna.
  if (!is.null(nadhlavicka)) {
    urovne <- if (is.list(nadhlavicka)) nadhlavicka else list(nadhlavicka)
    for (uroven in urovne) {
      stopifnot(sum(uroven) == ncol(d))
      tabulka <- add_header_above(tabulka, uroven, escape = FALSE)
    }
  }
  if (dlouha) tabulka <- tabulka |>
    kable_styling(latex_options = "repeat_header", repeat_header_text = "\\textit{(pokračování)}")
  if (!is.null(panel)) {
    useky <- rle(as.character(panel)); konec <- cumsum(useky$lengths)
    for (i in seq_along(konec)) tabulka <- tabulka |>
        pack_rows(useky$values[i], konec[i] - useky$lengths[i] + 1, konec[i], escape = FALSE)
  }
  # pack_rows přidává do stejných řádků neviditelný \\vphantom s mezerou, která by posunula čísla -> odstranit
  tabulka <- str_trim(as.character(tabulka)) |> str_replace_all(" *\\\\vphantom\\{\\d+\\} *", " ")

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
    # babel s češtinou může mít spojovník jako aktivní znak a \\cmidrule{2-6} by pak skončil chybou -> uvnitř
    # skupiny (jen pro tuto tabulku) mu vrátit běžný význam
    paste0("\\begingroup", velikost, if (mezera != 6) paste0("\\setlength{\\tabcolsep}{", mezera, "pt}"),
           if (!is.null(nadhlavicka)) "\\catcode`\\-=12\\relax", "%"),
    paste0(tabulka, "%"),                                # % na konci řádku = v LaTeXu žádná mezera
    "\\endgroup"
  ), file.path(cesta_tabulky, paste0("final_", nazev, ".tex")))
}

zdroj_data  <- "vlastní zpracování na základě dat Yahoo Finance a Investing.com"
zdroj_zprav <- "vlastní zpracování na základě zpráv MF ČR, ČT24, ČTK, iDNES.cz a Fio banky a záznamů PSP ČR"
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
  ~id,   ~zverejneni,                          ~obsah, ~firmy, ~soubezne, ~zdroj,
  "E0a", "26. 6. 2022 (neděle)",
    "Zjištění ČT: čtyři z pěti koaličních stran připustily jednání o sektorové dani pro energetické společnosti; návrh Pirátů se sazbou až 25 \\%",
    "ČEZ (energetika)",
    "23. 6. možné rozdělení ČEZ; 28. 6. valná hromada ČEZ (dividenda 48 Kč)", "ČT24",
  "E0b", "30. 7. 2022 (sobota)",
    "Premiér Fiala pro ČT: energetické firmy se musí o mimořádné zisky podělit (speciální daň, nebo dobrovolná platba)",
    "ČEZ (energetika)",
    "Výsledky: 28. 7. Moneta, 1. 8. Erste, 3. 8. KB; 4. 8. rozhodnutí ČNB", "ČT24",
  "E1",  "6. 10. 2022, 18:15",
    "MF oznámilo návrh a parametry daně: dodatečná daň 60 \\% v letech 2023–2025",
    "ČEZ, KB, Moneta",
    "4. 10. návrh dividendy KB; 6. 10. spekulace o výjimce pro ČEZ a nařízení EU 2022/1854", "MF ČR",
  "E2",  "18. 10. 2022 večer",
    "Lídři koalice: daň i za rok 2022",
    "ČEZ, KB, Moneta",
    "19. 10. před aukcí stanovisko MF pro začátek 2023; 26. 10. Sněmovna se nepřiklonila k dani za rok 2022", "ČTK, iDNES.cz",
  "E3",  "4. 11. 2022, během obchodování",
    "Návrh schválila Sněmovna",
    "ČEZ, KB, Moneta",
    "Výsledky: 27. 10. Moneta, 4. 11. KB a Erste, 10. 11. ČEZ; 3. 11. rozhodnutí ČNB", "PSP ČR")
# Doložení zdrojů: E2 ČTK na webu ČT24 19. 10. 2022 (dohoda lídrů „v úterý večer“ a příspěvek O. Richterové),
# stanovisko MF iDNES.cz 19. 10. 2022 (vydáno 13:06, akt. 15:59); E3 PSP ČR, 44. schůze, hlasování č. 27 dne 4. 11. 2022 ve 13:05;
# E1 tisková zpráva MF č. 48951 ze 6. 10. 2022 v 18:15
# (prezentace MF z 6. 10. 2022 a večerní komentář Fio ve 22:43); E0a a E0b viz CLAUDE.md.
tab1 <- text_udalosti |> inner_join(udalosti, by = "id")
stopifnot(identical(tab1$id, udalosti_hlavni))
kalendar <- nacti_vynosy()$datum
pwalk(tab1, function(id, t0, soubezne, ...) {
  v_okne <- soubezne_zpravy |> filter(datum %in% dny_okna(t0, -5, 5, kalendar), rada != "VIG") |> distinct(datum)
  chybi  <- v_okne$datum[!str_detect(soubezne, fixed(paste0(day(v_okne$datum), ". ", month(v_okne$datum), ".")))]
  if (length(chybi) > 0) stop("V tabulce událostí u ", id, " chybí souběžná zpráva z ", paste(chybi, collapse = ", "))
})
sloupec_textu <- \(cm) paste0(">{\\raggedright\\arraybackslash}p{", cm, "cm}")
# V sazbě stačí kratší popis (~ = nezlomitelná mezera v LaTeXu). Přesná data, souběžné zprávy a plné znění zůstávají v CSV.
kratce <- c(E0a = "Čtyři z~pěti koaličních stran připustily jednání o~sektorové dani pro energetiku.",
            E0b = "Podle premiéra chce koalice po energetických firmách zvláštní daň, nebo dobrovolnou platbu.",
            E1 = "MF ČR představilo dodatečnou 60\\% daň na roky 2023–2025.",
            E2 = "Zpráva o~dohodě koalice na zdanění už za rok 2022. Ministr financí 19.~10. podpořil začátek v~roce 2023.",
            E3 = "Sněmovna schválila návrh daně.")
# Datum t = 0 je vždy odvozeno z kalendáře událostí, v tabulce uvádíme rok jednou.
uloz_tabulku(
  tab1 |> transmute(ID = id, Typ = typ_slovy[typ], `Zveřejnění` = str_remove(zverejneni, " 2022"),
                    `$t=0$` = paste0(day(t0), ". ", month(t0), "."), `Obsah zprávy` = kratce[id],
                    Firmy = str_remove(firmy, fixed(" (energetika)")), Zdroj = zdroj),
  "tab1_udalosti", "Přehled hlavních událostí v roce 2022", zdroj_zprav,
  paste0("Den t = 0 je první obchodní den, kdy se zpráva mohla promítnout do závěrečného kurzu na PSE. ",
         "U E1 uvádíme čas zveřejnění tiskové zprávy MF (18:15, po závěrečné aukci PSE). ",
         "Souběžné zprávy v okně [-5, +5] uvádíme podle událostí. ",
         paste0(tab1$id, " (", sub("Výsledky: ", "výsledky firem ", tab1$soubezne), ")", collapse = ". "), "."),
  zarovnani = c("l", "l", sloupec_textu(2.2), "r", sloupec_textu(5.1), sloupec_textu(1.7), sloupec_textu(1.6)), mezera = 4,
  odstup = "\\addlinespace[4pt]",
  csv_d = tab1 |> transmute(ID = id, `Datum zveřejnění` = zverejneni, `$t=0$` = datum_tex(t0), `Obsah zprávy` = obsah,
                            `Dotčené firmy` = firmy, `Souběžné zprávy` = soubezne))

# --- Tabulka 2: hlavní výsledky H1 a H2 --------------------------------------------------------
# V každém řádku je jedna řada a událost. Vedle sebe jsou obě okna, v každém
# odhad a upravená p-hodnota z téhož modelu. Plný rozsah rodin zůstává v příloze.
poradi_udalosti <- udalosti$id
poradi_rad <- c("CEZ", "BANKY", "KOMB", "MONET", "LS")
hlavni <- zavery |>
  filter(udalost %in% udalosti_hlavni, rodina %in% c("H1", "H2")) |>
  mutate(panel = case_when(rada == "CEZ" ~ "ČEZ (H1)", rada == "LS" ~ "Rozdíl ČEZ $-$ banky (H2)", TRUE ~ "Banky (H1)")) |>
  arrange(match(rada, poradi_rad), match(udalost, poradi_udalosti), match(okno, okna_rodin))
ocekavane <- bind_rows(H1 = rodina_h1, H2 = rodina_h2, .id = "rodina") |> filter(udalost %in% udalosti_hlavni)
stopifnot(nrow(hlavni) == nrow(ocekavane),
          setequal(hlavni |> select(rodina, rada, udalost, okno), ocekavane),
          identical(okna_rodin, c("[0]", "[0,+1]")))
# V CSV a v příloze ponecháme dlouhý formát včetně neupravené p-hodnoty GARCH-t.
tab2 <- hlavni |>
  transmute(`Událost` = udalost, `Řada` = nazvy[rada], Okno = okno_tex(okno),
            !!radky("CAR", "OLS", "(\\%)")           := procento(CAR_OLS),
            !!radky("CAR", "GARCH-t", "(\\%)")       := procento(CAR_GARCH),
            !!radky("$p$", "OLS", "Holm")            := p_hodnota(p_OLS_holm),
            !!radky("$p$", "GARCH-t", "bez korekce") := p_hodnota(p_GARCH),
            !!radky("$p$", "GARCH-t", "Holm")        := p_hodnota(p_GARCH_holm),
            !!radky("Souběh", "zpráv")                := ano_ne(zkresleno))

# O zvýraznění rozhoduje nezaokrouhlené p po Holmovi v daném modelu.
vyznac_p <- \(p) if_else(p < alfa, paste0("{\\boldmath ", p_hodnota(p), "}"), p_hodnota(p))
matice <- hlavni |>
  transmute(rada, udalost, t0, okno, ols = krizek(procento(CAR_OLS), zkresleno), p_ols = vyznac_p(p_OLS_holm),
            garch = krizek(procento(CAR_GARCH), zkresleno), p_garch = vyznac_p(p_GARCH_holm)) |>
  pivot_wider(names_from = okno, values_from = c(ols, p_ols, garch, p_garch), names_vary = "slowest")
stopifnot(nrow(matice) * 2 == nrow(hlavni), !anyNA(matice))
# Hlavička rozlišuje nejdřív okno a pod ním vždy dvě dvojice (odhad, p po Holmovi).
hlavicky <- c(rep(c("AR (\\%)", "$p$ Holm"), 2), rep(c("CAR (\\%)", "$p$ Holm"), 2))
modely <- c(" " = 2, "OLS" = 2, "GARCH-t" = 2, "OLS" = 2, "GARCH-t" = 2)
hl_okna <- c(" " = 2, "Den události $[0]$" = 4, "Dva obchodní dny $[0,+1]$" = 4)
panel_tab2 <- c(CEZ = "ČEZ (H1)", BANKY = "Portfolio bank (H1)", KOMB = "KB (H1)",
                MONET = "Moneta (H1)", LS = "ČEZ $-$ banky (H2)")
uloz_tabulku(
  matice |> select(-rada) |> mutate(t0 = paste0(day(t0), ". ", month(t0), ".")) |>
    set_names(c("ID", "$t=0$", hlavicky)),
  "tab2_hlavni_vysledky", "Abnormální výnosy kolem hlavních událostí a testy H1 a H2", zdroj_data,
  paste("Výnosy jsou logaritmické. Data jsou z roku 2022.",
        "Holmovu korekci provádíme zvlášť pro každý model a rodinu (H1 má 40 testů, H2 má 4). Tučně značíme p < 0,05.",
        "Pro závěry používáme GARCH-t s informacemi do dne před oknem, u H2 se složkou AR(1).",
        "Křížek označuje souběžnou zprávu (E0a valná hromada ČEZ, E2 protichůdné stanovisko MF, E3 výsledky bank)."),
  panel = unname(panel_tab2[matice$rada]), mezera = 4.5,
  nadhlavicka = list(modely, hl_okna),
  csv_d = tab2, csv_panel = hlavni$panel)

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
          max(abs(rozklad$AR0 + rozklad$AR1 - rozklad$`[0,+1]`)) < 1e-12,
          max(abs(rozklad$`AR-1` + rozklad$AR0 + rozklad$AR1 - rozklad$`[-1,+1]`)) < 1e-12)
tab3 <- rozklad |> transmute(`Řada` = nazvy[rada],
                             !!radky("AR 6. 10.", "$t=-1$", "(spekulace)")  := procento(`AR-1`),
                             !!radky("AR 7. 10.", "$t=0$", "(po oznámení)") := procento(AR0),
                             !!radky("AR 10. 10.", "$t=+1$")                := procento(AR1),
                             !!radky("CAR", "$[-1,0]$")                     := procento(`[-1,0]`),
                             !!radky("CAR", "$[0,+1]$")                     := procento(`[0,+1]`),
                             !!radky("CAR", "$[-1,+1]$")                    := procento(`[-1,+1]`))
uloz_tabulku(
  tab3 |> set_names(c("Řada", radky("6. 10.", "$t=-1$"), radky("7. 10.", "$t=0$"), radky("10. 10.", "$t=+1$"),
                      "$[-1,0]$", "$[0,+1]$", "$[-1,+1]$")),
  "tab3_rozklad_e1", "Denní a kumulované abnormální výnosy kolem oznámení daně (E1)", zdroj_data,
  paste("Tržní model (OLS). Dne 6. 10. 2022 se objevila spekulace o výjimce pro ČEZ a Rada EU formálně přijala nařízení EU 2022/1854.",
        "První obchodní den po oficiálním oznámení byl 7. 10. Pro 10. 10. nemáme doloženou novou zprávu o dani.",
        "Okna od čtvrtečního komentáře jsou exploratorní. Součty vycházejí z nezaokrouhlených výnosů."),
  nadhlavicka = c(" " = 1, "Denní AR (\\%)" = 3, "Kumulované CAR (\\%)" = 3),
  velikost = "\\small", csv_d = tab3)

# --- Tabulka 4: ekonomická velikost ----------------------------------------------------------------
velikost_eko <- cti("ekonomicka_velikost")
eko <- velikost_eko |> filter(rada %in% c("CEZ", "KOMB + MONET"), okno %in% okna_rodin) |>
  transmute(udalost, sloupec = paste(rada, okno), hodnota = krizek(mld(dMV_mld), zkresleno)) |>
  pivot_wider(names_from = sloupec, values_from = hodnota) |> arrange(match(udalost, poradi_udalosti))
skutecna_e0a <- velikost_eko |> filter(udalost == "E0a", okno == "[0]", rada == "CEZ") |> pull(dMV_skutecna_mld)
tab4 <- eko |> transmute(`Událost` = udalost, `ČEZ [0]` = `CEZ [0]`, `ČEZ [0,+1]` = `CEZ [0,+1]`,
                         `KB + Moneta [0]` = `KOMB + MONET [0]`, `KB + Moneta [0,+1]` = `KOMB + MONET [0,+1]`)
uloz_tabulku(
  tab4 |> set_names(c("Událost", rep(okno_tex(okna_rodin), 2))),
  "tab4_ekonomicka_velikost", "Odhadovaná abnormální změna tržní kapitalizace (v mld. Kč)",
  paste0(zdroj_data, " a výročních finančních zpráv ČEZ, KB a Monety za rok 2022"),
  paste0("Odhady z tržního modelu (OLS). U bank sčítáme částky za KB a Monetu v Kč. V portfoliu bank v tabulce hlavních výsledků ",
         "mají obě akcie stejnou váhu. Tabulka neuvádí statistickou významnost. Částky za různé události ",
         "nelze sčítat. Křížek označuje zkreslené okno. Skutečná změna kapitalizace ČEZ u E0a [0] byla ",
         sub(".", ",", sprintf("%.1f", skutecna_e0a), fixed = TRUE), " mld. Kč."),
  nadhlavicka = c(" " = 1, "ČEZ" = 2, "KB + Moneta" = 2), mezera = 11, velikost = "\\small", csv_d = tab4)

# --- Tabulka 5: tržní model a diagnostika reziduí ------------------------------------------------------
rady_tab5 <- c("CEZ", "KOMB", "MONET", "BANKY", "LS")
testy5    <- c("Durbin-Watson", "Ljung-Box (10)", "Breusch-Pagan", "ARCH LM (5)", "Jarque-Bera")
model5    <- cti("trzni_model_odhad") |>
  left_join(cti("diagnostika_trzni_model") |> filter(test %in% testy5) |> select(rada, test, p_hodnota) |>
              pivot_wider(names_from = test, values_from = p_hodnota), by = "rada") |>
  filter(rada %in% rady_tab5) |> arrange(match(rada, rady_tab5))
# Pro poznámku pod tabulkou odvodíme závěr z nezaokrouhlených p-hodnot.
zamitame <- function(test) {
  ano <- model5$rada[model5[[test]] < alfa]
  if (length(ano) == nrow(model5)) "u všech řad" else if (!length(ano)) "u žádné řady" else paste0("pro řady ", paste(str_replace(nazvy[ano], fixed(" $-$ "), " - "), collapse = ", "))
}
tab5 <- model5 |>
  transmute(`Řada` = nazvy[rada], `$\\alpha$ (\\%)` = cislo(100 * alfa, 3), `$\\beta$` = cislo(beta, 2),
            `$t(\\beta)$` = cislo(beta_t, 2), `$R^2$` = cislo(r2, 2), `$\\sigma$ (\\%)` = procento(sigma),
            across(all_of(testy5), p_hodnota))
uloz_tabulku(
  tab5 |> set_names(c(names(tab5)[1:6], radky("Durbin-", "Watson"), radky("Ljung-", "Box"), radky("Breusch-", "Pagan"),
                      radky("ARCH", "LM"), radky("Jarque-", "Bera"))),
  "tab5_trzni_model", "Odhady tržního modelu a diagnostika reziduí", zdroj_data,
  paste0("Odhadovací okno ", datum_tex(model5$okno_od[1]), " – ", datum_tex(model5$okno_do[1]), " (", model5$n[1], " dní), trh STOXX Europe 600. ",
         "Alfa je denní, sigma je směrodatná odchylka reziduí. U beta testujeme nulovou hodnotu s klasickou chybou OLS. ",
         "Durbin-Watson a Ljung-Box testují autokorelaci (1. řád, resp. až 10. řád). Breusch-Pagan testuje ",
         "homoskedasticitu, ARCH LM absenci ARCH efektů (5 zpoždění) a Jarque-Bera normalitu. ",
         "Na hladině 5 % zamítáme normalitu ", zamitame("Jarque-Bera"),
         ". Nepřítomnost ARCH efektů zamítáme ", zamitame("ARCH LM (5)"), "."),
  mezera = 3, nadhlavicka = c(" " = 1, "Tržní model" = 5, "Testy reziduí ($p$-hodnoty)" = 5), csv_d = tab5)

# =============================================================================
# 3) Tabulky do přílohy
# =============================================================================
# --- Úplná verze tabulky 2 (OLS i GARCH-t, i neupravené p z GARCH-t) -------------------------------------------
uloz_tabulku(
  tab2, "priloha_hlavni_vysledky_uplne", "Hlavní výsledky testů H1 a H2: odhady z OLS i GARCH-t", zdroj_data,
  paste("O závěru rozhoduje p GARCH-t po Holmovi (informace do dne před oknem, u rozdílu ČEZ - banky s AR(1) složkou).",
        poznamka_holm, "Zkreslená okna: E0a [0, +1] valná hromada ČEZ, E2 protichůdné stanovisko MF 19. 10. 2022,",
        "E3 u bank výsledky KB a Erste."),
  panel = hlavni$panel, zarovnani = c("l", "l", "l", rep("r", 5), "c"), mezera = 4)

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
                  !!radky("Souběh", "zpráv")         := ano_ne(zkresleno)),
  "priloha_h1", "Kompletní výsledky testů hypotézy H1 (40 testů)", zdroj_data,
  paste(poznamka_holm, "SQ: neparametrický test (Gelbach a kol., 2013) bez korekce. Ex ante: t-test s volatilitou odhadnutou",
        "jen ze dnů před událostí mimo okna událostí; u E0a jen z 13 dnů, proto nespolehlivý."),
  panel = nazvy[h1$rada], zarovnani = c("l", "l", rep("r", 8), "c"), dlouha = TRUE, mezera = 2.8)

h2 <- cti("testy_h2") |> filter(rodina == "H2") |> left_join(garch_r, by = c("rada", "udalost", "okno")) |> serad()
uloz_tabulku(
  h2 |> transmute(`Událost` = udalost, Okno = okno_tex(okno), !!radky("CAR", "OLS", "(p. b.)") := procento(CAR_OLS_LS),
                  !!radky("$p$ OLS", "Holm")         := p_hodnota(p_t_holm),
                  !!radky("$p$ OLS", "jednostr.", "Holm") := p_hodnota(p_t_jedn_holm),
                  !!radky("$p$", "SQ")               := p_hodnota(p_SQ),
                  !!radky("$p$", "ex ante", "Holm")  := p_hodnota(p_t_vol_ex_ante_holm),
                  !!radky("CAR", "GARCH-t", "(p. b.)") := procento(CAR_GARCH),
                  !!radky("$p$", "GARCH-t")          := p_hodnota(p_GARCH),
                  !!radky("$p$", "GARCH-t", "Holm")  := p_hodnota(p_GARCH_holm),
                  !!radky("Souběh", "zpráv")          := ano_ne(zkresleno)),
  "priloha_h2", "Kompletní výsledky testů hypotézy H2 (rozdíl ČEZ $-$ portfolio bank)", zdroj_data,
  paste(poznamka_holm, "Jednostranný test má alternativu záporného rozdílu (původní plán). GARCH-t obsahuje AR(1) složku."),
  zarovnani = c("l", "l", rep("r", 8), "c"), mezera = 2.8)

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
                         !!radky("Souběh", "zpráv")  := ano_ne(zkresleno)),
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
                        !!radky("Vliv $\\alpha$", "v $[-5,+5]$") := procento(vliv_alfa)),
  "priloha_okna", "Kumulované abnormální výnosy v různých oknech události (v \\%)", zdroj_data,
  paste("Tržní model (OLS). Křížek označuje zkreslené okno. Poslední sloupec: součet odhadnuté konstanty za 11 dnů okna [-5, +5],",
        "o který se CAR v tomto okně snižuje."),
  panel = nazvy[okna_sir$rada])

# --- Popisná statistika denních výnosů a likvidity (2021–2022) --------------------------------------------------
popisna <- cti("popisna_statistika") |>
  mutate(panel = case_when(rada %in% c("CEZ", "KOMB", "MONET", "BANKY", "LS") ~ "Hlavní řady",
                           rada %in% c("ERBAG", "VIG", "TABAK") ~ "Rozšíření a kontrolní firmy",
                           TRUE ~ "Tržní indexy"),
         nazev = c(nazvy, STOXX = "STOXX Europe 600", PX = "Index PX")[rada])
uloz_tabulku(
  popisna |> transmute(`Řada` = nazev, !!radky("Průměr", "(\\%)") := cislo(100 * prumer, 3),
                       !!radky("Sm. odch.", "(\\%)") := procento(sd), !!radky("Min", "(\\%)") := procento(min),
                       !!radky("Max", "(\\%)") := procento(max), `Šikmost` = cislo(sikmost, 2),
                       `Špičatost` = cislo(spicatost, 2), !!radky("Nulové", "výnosy (\\%)") := cislo(100 * podil_nulovych, 1),
                       !!radky("Obrat", "(mil. Kč)") := cislo(obrat_median_mil, 1)),
  "priloha_popisna_statistika", "Popisná statistika denních logaritmických výnosů a likvidity (2021–2022)",
  "vlastní zpracování na základě dat Yahoo Finance, Investing.com a pse.cz",
  paste("Celé analyzované období 1. 1. 2021 – 31. 12. 2022 (503 obchodních dnů PSE). Špičatost je prostá (normální",
        "rozdělení má hodnotu 3). Nulové: podíl dnů s nulovým výnosem. Obrat: medián denního obchodovaného objemu",
        "v mil. Kč na PSE (u portfolií a indexů neuvádíme). Kofola (21,9 % nulových výnosů), Colt CZ (zbrojní rally)",
        "a Photon Energy (výrobce elektřiny) byly z výběru kontrolních firem vyřazeny."),
  panel = popisna$panel, mezera = 3)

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
                         !!radky("Dlouhodobá", "$\\sigma$ (\\%)") := procento(sigma_dlouhodoba), BIC = cislo(BIC, 3)),
  "priloha_garch", "Odhadnuté parametry modelů GARCH", zdroj_data,
  paste0("Odhad jen z odhadovacího okna (250 dní). U KB, Monety a portfolia bank vychází b přibližně 0, model je fakticky ARCH(1). ",
         "AR(1) koeficient u rozdílu ČEZ - banky: p = ", sub(".", ",", sprintf("%.3f", garch_par$p_rho[garch_par$model == "LS"]), fixed = TRUE), "."),
  panel = garch_par$panel, mezera = 4)

# --- Alternativní specifikace: trh, okno, nulová α, Dimson, β = 1 ---------------------------------------------------------------
rob <- cti("robustnost_car")
varianty_ols <- c("Hlavní (STOXX, 250 dní)"         = "Výchozí model (STOXX, 250 dnů)",
                  "Nulová α"                        = "Bez konstanty ($\\alpha=0$)",
                  "Trh = PX"                        = "Index PX",
                  "Trh = bankovní ETF"              = "Fond evropských bank",
                  "Okno 120 dní"                    = "Odhad ze 120 dnů",
                  "Okno rok 2021"                   = "Odhad z roku 2021",
                  "Okno rok 2021, STOXX_EXSA"       = "Odhad z roku 2021, opravený STOXX",
                  "Dimson (R_m,t a R_m,t−1)"        = "Dimsonova úprava (trh v $t$ a $t-1$)",
                  "Příloha: tržně očištěný (β = 1)" = "Odečtený výnos trhu ($\\beta=1$)",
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
                   "variantami přímo srovnatelné. Při tržním očištění obou stran portfolia se tržní výnos vyruší.",
                   "Rozdíl ČEZ - banky se u E3 netestuje (výsledky bank za 3. čtvrtletí)."),
             panel = rob_banky$panel, dlouha = TRUE)

# --- Měna a Dimsonova úprava ------------------------------------------------------------------------------------------------------
mena <- cti("robustnost_mena") |> select(varianta, beta, beta_kurz, p_beta_kurz, udalost, CAR_OLS) |>
  pivot_wider(names_from = udalost, values_from = CAR_OLS)
uloz_tabulku(
  mena |> transmute(Varianta = varianta,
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
varianty_vol <- c("Hlavní (STOXX, 250 dní)"          = "Konstantní rozptyl (OLS)",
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
                  `Otázka` = if_else(info == -1, "původní", "doplňková")),
  "priloha_e1", "Výnosy kolem E1 podle okna a informací pro předpověď volatility", zdroj_data,
  paste("Původní otázka se týká oznámení. GARCH-t jsme doplnili po výsledcích stejně jako otázku zahrnující čtvrteční spekulaci.",
        "Pro předpověď volatility v GARCH-t zahrnují informace do t = -1 i den spekulace 6. 10. 2022.",
        "Informace do t = -2 končí 5. 10. Odhady OLS se tím nemění. P-hodnoty uvádíme bez korekce."),
  panel = nazvy[e1$rada], zarovnani = c("l", "l", rep("r", 5), "l"), dlouha = TRUE)

# --- Placebo dny -------------------------------------------------------------------------------------------------------------------------------
testy_pl  <- c("t-test", "SQ test", "t-test, volatilita ex ante", "GARCH-t")
hl_testy  <- c("t-test (OLS)", "SQ test", radky("t-test,", "ex ante"), "GARCH-t")
podil_ci  <- \(podil, dolni, horni) paste0(procento(podil), " (", doplnene(procento(dolni), 100 * dolni), "–",
                                           doplnene(procento(horni), 100 * horni), ")")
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
spolecne <- cti("robustnost_placebo_stejne_dny")
pocty <- spolecne |> distinct(dni, n)
stopifnot(!anyDuplicated(pocty$dni))
stejne <- placebo_siroka(spolecne, "dni") |> left_join(pocty, by = "dni")
uloz_tabulku(
  stejne |> transmute(`Řada` = nazvy[rada], pick(all_of(testy_pl))) |> set_names(c("Řada", hl_testy)),
  "priloha_placebo_stejne_dny", "Srovnání metod na stejných placebo dnech (červen–prosinec 2022, v \\%)", zdroj_data,
  "Jen dny, pro které jde spočítat i volatilita ex ante. V závorce 95% binomický interval.",
  panel = paste0("Okno o délce ", stejne$dni, if_else(stejne$dni == 1, " den", " dny"), " ($n=", stejne$n, "$)"), mezera = 4)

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
                    !!radky("Sm. chyba", "(\\%)") := procento(se), !!radky("Práh bez", "korekce (\\%)") := procento(prah_bez_korekce),
                    !!radky("Práh po", "korekci (\\%)") := procento(prah_holm_1), !!radky("Síla pro", "$-3$ \\% (\\%)") := procento(sila_3pct),
                    !!radky("Efekt pro", "sílu 80 \\% (\\%)") := procento(efekt_sila80)),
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
                       !!radky("Souběh", "zpráv") := ano_ne(zkresleno)),
  "priloha_doplnkove", "Doplňkové události a Erste (bez korekce na počet testů)", paste0(zdroj_data, "; zprávy MF ČR, ČT24, ČTK, CNN Prima a Fio banky"),
  paste("E0c1: Stanjura daň vážně zvažuje. E0c2: zmíněna energetika, banky a třetí sektor. E2b: Sněmovna se nepřiklonila k dani za rok 2022",
        "(očekáváme kladnou reakci). E4a: schválení Senátem. E4b: podpis prezidentem. GARCH-t se pro E4a a E4b nepočítal."),
  panel = nazvy[doplnky$rada], zarovnani = c("l", "l", "l", rep("r", 5), "c"), dlouha = TRUE, mezera = 5)

# =============================================================================
# 3b) Úsporné tabulky, které se opravdu tisknou v přílohách A–C
# =============================================================================
# Tabulka 3 v textu uvádí p po Holmově korekci, příloha proto ukazuje jen to, co v ní není. Obě okna stojí
# vedle sebe jako v tabulce 3. Dlouhé verze z části 3 zůstávají v output/tables pro kontrolu a dotazy.
hl_dve_okna <- \(popis, n) c(" " = popis, "Den události $[0]$" = n, "Dva obchodní dny $[0,+1]$" = n)
rady_hlavni <- c("CEZ", "KOMB", "MONET", "BANKY", "LS")
tucne       <- \(text, ano) if_else(ano, paste0("{\\boldmath ", text, "}"), text)

# --- H1 a H2: p bez korekce podle čtyř testů (22 řádků × 2 okna = 40 + 4 testy) -------------------------
testy_pril <- zavery |> filter(rodina %in% c("H1", "H2")) |>
  arrange(match(rada, rady_hlavni), match(udalost, poradi_udalosti), match(okno, okna_rodin)) |>
  transmute(rada, udalost, okno, car = krizek(procento(CAR_OLS), zkresleno), ols = p_hodnota(p_OLS),
            sq = p_hodnota(p_SQ), ex_ante = p_hodnota(p_ex_ante), garch = p_hodnota(p_GARCH)) |>
  pivot_wider(names_from = okno, values_from = c(car, ols, sq, ex_ante, garch), names_vary = "slowest")
stopifnot(nrow(testy_pril) == 22, !anyNA(testy_pril))
hl_testy_p <- c("OLS", "SQ", radky("ex", "ante"), "GARCH-t")
uloz_tabulku(
  testy_pril |> select(-rada) |> set_names(c("ID", "AR (\\%)", hl_testy_p, "CAR (\\%)", hl_testy_p)),
  "priloha_testy", "Testy H1 a H2 bez korekce na počet testů", zdroj_data,
  "Odhad z OLS, p podle čtyř testů bez korekce. P-hodnoty po Holmově korekci uvádí tabulka hlavních výsledků.",
  panel = unname(panel_tab2[testy_pril$rada]), mezera = 4,
  nadhlavicka = list(c(" " = 2, "$p$ bez korekce" = 4, " " = 1, "$p$ bez korekce" = 4), hl_dve_okna(1, 5)),
  csv_d = testy_pril |> mutate(rada = nazvy[rada]))

# --- H3: rozdíly E2 minus oficiální krok (8 řádků × 2 okna = 16 testů) ------------------------------------
h3_pril <- h3 |> transmute(rada, test, okno, rozdil = procento(rozdil_OLS), f = cislo(F, 2), p = p_hodnota(p_F),
                           holm = vyznac_p(p_F_holm)) |>
  pivot_wider(names_from = okno, values_from = c(rozdil, f, p, holm), names_vary = "slowest") |>
  mutate(rada = nazvy[rada], test = paste0("E2 $-$ ", str_remove(test, "E2 = ")))
stopifnot(nrow(h3_pril) == 8, !anyNA(h3_pril))
uloz_tabulku(
  h3_pril |> mutate(rada = if_else(duplicated(rada), "", rada)) |>
    set_names(c("Řada", "Srovnání", rep(c("Rozdíl", "$F$", "$p$", "$p$ Holm"), 2))),
  "priloha_h3_strucne", "Testy H3 (F-testy OLS)", zdroj_data,
  "Rozdíl v p. b. Tučně p < 0,05 po Holmově korekci.",
  zarovnani = c("l", "l", rep("r", 8)), nadhlavicka = hl_dve_okna(2, 4), csv_d = h3_pril)

# --- Varianty modelu volatility a tržního modelu: řádek = varianta, sloupec = událost a okno -------------------
# E3 vynecháváme: po korekci tam není u ČEZ významné v žádné variantě nic (kontroluje stopifnot).
udalosti_variant <- c("E0a", "E0b", "E1", "E2")
varianty_siroka <- function(rady, varianty, hodnota_z) {
  d <- rob |> filter(rada %in% rady, okno %in% okna_rodin, varianta %in% names(varianty), rodina %in% c("H1", "H2"))
  stopifnot(all(d$p_holm[d$udalost == "E3"] > alfa))
  d |> filter(udalost %in% udalosti_variant) |>
    mutate(hodnota = hodnota_z(CAR, p_holm), sloupec = paste(udalost, okno)) |>
    select(rada, varianta, sloupec, hodnota) |>
    pivot_wider(names_from = sloupec, values_from = hodnota, values_fill = bez_cisla) |>
    arrange(match(rada, rady), match(varianta, names(varianty))) |>
    transmute(rada, Varianta = varianty[varianta],
              pick(all_of(paste(rep(udalosti_variant, 2), rep(okna_rodin, each = length(udalosti_variant))))))
}
# Křížek v hlavičce: souběh zpráv je u ČEZ vlastností události a okna, ne varianty modelu
soubeh_cez <- zavery |> filter(rada == "CEZ", rodina == "H1", zkresleno) |> transmute(paste(udalost, okno)) |> pull()
hl_variant <- \(d) { s <- names(d)[-(1:2)]; krizek(str_extract(s, "^\\S+"), s %in% soubeh_cez) }

# Kratší názvy než v dlouhých tabulkách, aby se vedle sebe vešla obě okna
modely_vol <- c("OLS (stálý rozptyl)", "Volatilita ex ante", "GARCH-t do $t=-1$", "GARCH-t do $t=-6$", "GARCH-t průběžně",
                "GARCH norm. do $t=-1$", "GARCH norm. do $t=-6$") |> set_names(names(varianty_vol))
# {<} = znaménko bez mezer kolem; tučné p-hodnoty jsou jinak na šířku stránky moc široké
vol_pril <- varianty_siroka(c("CEZ", "LS"), modely_vol, \(CAR, p) str_replace(vyznac_p(p), fixed("$<"), "${<}"))
uloz_tabulku(
  vol_pril |> select(-rada) |> set_names(c("Model volatility", hl_variant(vol_pril))),
  "priloha_volatilita_holm", "P-hodnoty po Holmově korekci podle modelu volatility", zdroj_data,
  "Tučně p < 0,05. U E3 vychází u ČEZ ve všech variantách p = 1,000.",
  panel = unname(panel_tab2[vol_pril$rada]), nadhlavicka = hl_dve_okna(1, 4), mezera = 3.8,
  csv_d = vol_pril |> select(-rada))
stopifnot(all(rob$p_holm[rob$rada == "CEZ" & rob$rodina == "H1" & rob$udalost == "E3" & rob$varianta %in% names(varianty_vol)] > 0.9995))

modely_trhu <- c("Hlavní (STOXX, 250 dní)" = "Výchozí model", "Nulová α" = "Bez konstanty", "Okno 120 dní" = "Odhad ze 120 dnů",
                 "Okno rok 2021" = "Odhad z roku 2021", "Dimson (R_m,t a R_m,t−1)" = "Dimsonova úprava", "Trh = PX" = "Index PX")
model_pril <- varianty_siroka("CEZ", modely_trhu, \(CAR, p) tucne(procento(CAR), p < alfa))
uloz_tabulku(
  model_pril |> select(-rada) |> set_names(c("Tržní model", hl_variant(model_pril))),
  "priloha_model_cez", "Abnormální výnosy ČEZ podle varianty tržního modelu (v \\%)", paste(zdroj_data, "a pse.cz"),
  "Tučně p < 0,05 po Holmově korekci v dané variantě (stálý rozptyl).",
  nadhlavicka = hl_dve_okna(1, 4), mezera = 5, csv_d = model_pril |> select(-rada))

# --- Parametry rozhodujícího modelu GARCH-t u pěti hlavních řad --------------------------------------------------
garch_t <- garch_par |> filter(str_detect(panel, "rozhodující"), rada %in% rady_hlavni) |> arrange(match(rada, rady_hlavni))
stopifnot(nrow(garch_t) == 5)
uloz_tabulku(
  garch_t |> transmute(`Řada` = nazvy[rada], `$\\rho$` = cislo(rho, 3), `$\\alpha$ (\\%)` = cislo(100 * alfa, 3),
                       `$\\beta$` = cislo(beta, 2), `$\\omega\\cdot10^{5}$` = cislo(1e5 * omega, 2), `$a$` = cislo(a, 3),
                       `$b$` = cislo(b, 3), `$\\nu$` = cislo(nu, 2)),
  "priloha_garch_t", "Odhadnuté parametry GARCH-t", zdroj_data,
  "Odhad z 250 dnů odhadovacího období. $\\rho$ je koeficient AR(1), $\\nu$ počet stupňů volnosti.", mezera = 9)

# --- Popisná statistika hlavních řad a trhu ------------------------------------------------------------------------
popisna_pril <- popisna |> filter(rada %in% c(rady_hlavni, "STOXX")) |>
  transmute(`Řada` = nazev, `Průměr` = cislo(100 * prumer, 3), `Sm. odch.` = procento(sd), Min = procento(min), Max = procento(max),
            `Šikmost` = cislo(sikmost, 2), `Špičatost` = cislo(spicatost, 2), !!radky("Nulové", "výnosy") := cislo(100 * podil_nulovych, 1))
stopifnot(nrow(popisna_pril) == 6)
uloz_tabulku(popisna_pril, "priloha_popisna_strucne", "Denní logaritmické výnosy v letech 2021–2022 (v \\%)", zdroj_data,
             "503 obchodních dnů. Šikmost a špičatost jsou bez jednotek, normálnímu rozdělení odpovídají hodnoty 0 a 3.", mezera = 7)

# --- Delší okna, která do testů hypotéz nevstupují -------------------------------------------------------------------
delsi <- okna_vse |> filter(okno %in% c("[-1,+1]", "[-5,+5]")) |>
  arrange(match(rada, rady_hlavni), match(okno, c("[-1,+1]", "[-5,+5]")), match(udalost, poradi_udalosti)) |>
  transmute(rada, sloupec = paste(udalost, okno), hodnota = krizek(procento(CAR), zkresleno)) |>
  pivot_wider(names_from = sloupec, values_from = hodnota) |> mutate(rada = nazvy[rada])
stopifnot(nrow(delsi) == 5, ncol(delsi) == 11, !anyNA(delsi))
uloz_tabulku(
  delsi |> set_names(c("Řada", rep(udalosti_hlavni, 2))),
  "priloha_delsi_okna", "Kumulované abnormální výnosy v delších oknech (OLS, v \\%)", zdroj_data,
  "Křížek označuje souběh zpráv.", nadhlavicka = c(" " = 1, "Tři obchodní dny $[-1,+1]$" = 5, "Jedenáct obchodních dnů $[-5,+5]$" = 5),
  mezera = 5, csv_d = delsi)

# --- Doplňkové události ČEZ a Erste (bez korekce) -----------------------------------------------------------------------
# U Erste stejné zprávy, jaké se v H1 testují u KB a Monety
udalosti_bank <- unique(rodina_h1$udalost[rodina_h1$rada == "KOMB"])
dopl_pril <- doplnky |> filter(rada == "CEZ" | (rada == "ERBAG" & udalost %in% udalosti_bank)) |>
  arrange(match(rada, names(nazvy)), match(udalost, poradi_udalosti), match(okno, okna_rodin)) |>
  transmute(rada, udalost, t0, okno, car = krizek(procento(CAR), zkresleno), ols = p_hodnota(p_t), garch = p_hodnota(p_GARCH)) |>
  pivot_wider(names_from = okno, values_from = c(car, ols, garch), names_vary = "slowest")
stopifnot(nrow(dopl_pril) == 10, !anyNA(dopl_pril))
uloz_tabulku(
  dopl_pril |> select(-rada) |> mutate(t0 = paste0(day(t0), ". ", month(t0), ".")) |>
    set_names(c("ID", "$t=0$", "AR (\\%)", "$p$ OLS", "$p$ GARCH-t", "CAR (\\%)", "$p$ OLS", "$p$ GARCH-t")),
  "priloha_doplnky_strucne", "Doplňkové zprávy u ČEZ a reakce Erste (bez korekce)", zdroj_data,
  "P-hodnoty bez korekce. GARCH-t se pro E4a a E4b nepočítal.",
  panel = nazvy[dopl_pril$rada], nadhlavicka = hl_dve_okna(2, 3), mezera = 5,
  csv_d = dopl_pril |> mutate(rada = nazvy[rada]))

# =============================================================================
# 4) Grafy (bez titulku v obrázku; návrh titulku a zdroje je v komentáři u každého grafu)
# =============================================================================
# Jednotná barevnost. Význam barev je stejný napříč grafy. Křivky rozlišuje i styl čáry nebo symbol.
inkoust <- "#1E3245"
seda    <- "#536577"
mrizka  <- "#DBE2E8"
podklad <- "#EDF2F6"
modra   <- "#115F94"
barvy   <- c(CEZ = modra, BANKY = "#B34D10", LS = "#384758", STOXX = "#778592")
vzhled <- theme_minimal(base_size = 10, base_family = "sans") +
  theme(text = element_text(colour = inkoust), axis.text = element_text(size = 8.5, colour = inkoust),
        axis.title = element_text(size = 9.5), axis.title.x = element_text(margin = margin(t = 5)),
        axis.title.y = element_text(margin = margin(r = 5)),
        panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = mrizka, linewidth = 0.25),
        panel.spacing = unit(3, "mm"), strip.background = element_rect(fill = podklad, colour = NA),
        strip.text = element_text(size = 9, face = "bold", colour = inkoust, lineheight = 1.05, margin = margin(4, 1, 4, 1)),
        legend.text = element_text(size = 9), legend.title = element_text(size = 9),
        legend.position = "bottom", legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(2, "mm"),
        plot.margin = margin(4, 5, 4, 4), plot.background = element_rect(fill = "white", colour = NA))
osa_cislo <- scales::label_number(decimal.mark = ",", style_negative = "minus")
uloz_graf <- function(graf, nazev, vyska) {
  soubor <- file.path(cesta_grafy, paste0("final_", nazev))
  ggsave(paste0(soubor, ".pdf"), graf, width = 16, height = vyska, units = "cm", device = cairo_pdf)
  ggsave(paste0(soubor, ".png"), graf, width = 16, height = vyska, units = "cm", dpi = 300)
}

# --- Graf 0: časová osa ------------------------------------------------------------------
# Návrh titulku: Vývoj cen akcií a evropského trhu v období zpráv o mimořádné dani
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: Základ 100 připadá na poslední obchodní den před odhadovacím oknem.
# Akcie jsou upravené o dividendy (pokles ČEZ kolem 1. 7. je tedy už po očištění o dividendu 48 Kč).
# Portfolio KB a Monety má denně stejné váhy. STOXX Europe 600 je cenový index v EUR.
# Svislice značí t = 0, šedá plocha odhadovací okno.
vynosy_g  <- nacti_vynosy()
okno_dny  <- okno_odhadu(vynosy_g)
zaklad    <- max(vynosy_g$datum[vynosy_g$datum < min(okno_dny)])             # den, ke kterému normujeme
stopifnot(zaklad == as.Date("2021-05-03"))
ceny_g <- vynosy_g |> filter(datum >= zaklad) |>
  transmute(datum, across(c(CEZ, BANKY, STOXX), \(r) 100 * exp(cumsum(if_else(datum == zaklad, 0, r))))) |>
  pivot_longer(-datum, names_to = "rada", values_to = "index") |>
  mutate(rada = factor(rada, levels = c("CEZ", "BANKY", "STOXX")))
# Kontrola: index ČEZ z výnosů musí odpovídat upraveným cenám z ceny.csv
cez_ceny <- read_csv(file.path(cesta_clean, "ceny.csv"), show_col_types = FALSE) |> filter(ticker == "CEZ.PR", datum >= zaklad) |>
  transmute(datum, z_cen = 100 * adjusted / adjusted[datum == zaklad]) |> inner_join(filter(ceny_g, rada == "CEZ"), by = "datum")
stopifnot(nrow(cez_ceny) == sum(ceny_g$rada == "CEZ"), max(abs(cez_ceny$z_cen - cez_ceny$index)) < 1e-6)

# Posunuté jsou jen popisky nad křivkami (rozestupy podle šířky popisků). Svislá část leží přesně v t = 0.
osa_g <- udalosti |> arrange(t0) |>
  mutate(x_text = as.Date(c("2022-03-26", "2022-04-22", "2022-05-24", "2022-06-29", "2022-08-01",
                            "2022-08-27", "2022-09-25", "2022-10-25", "2022-11-24", "2022-12-26")))
pata <- 80
strop <- 225
stopifnot(min(ceny_g$index) > pata, max(ceny_g$index) < strop)
kontext <- tibble(datum = as.Date(c("2022-05-19", "2022-07-01")), strana = c(1, 0),
                  text = c("Úvahy o rozdělení ČEZ (18.–20. 5.)  ", "  Ex-dividenda ČEZ (1. 7.)"))
popisky0 <- c(CEZ = "ČEZ", BANKY = "Portfolio bank", STOXX = "STOXX Europe 600")
graf0 <- ggplot(ceny_g, aes(datum, index)) +
  annotate("rect", xmin = min(okno_dny), xmax = max(okno_dny), ymin = pata, ymax = strop, fill = podklad) +
  annotate("text", x = min(okno_dny) + 10, y = 214, label = "Odhadovací okno", hjust = 0, fontface = "bold", size = 3.1, colour = inkoust) +
  annotate("text", x = min(okno_dny) + 10, y = 202, hjust = 0, size = 2.9, colour = seda,
           label = paste0(datum_tex(min(okno_dny)), " – ", datum_tex(max(okno_dny)), "  (", length(okno_dny), " dnů)")) +
  annotate("rect", xmin = as.Date("2022-05-18"), xmax = as.Date("2022-05-20"), ymin = pata, ymax = strop, fill = "#C4CED6") +
  geom_hline(yintercept = 100, colour = "#9BAAB5", linewidth = 0.35) +
  geom_segment(data = osa_g, aes(x = t0, xend = t0, y = pata, yend = strop, linetype = if_else(hlavni_udalost, "hlavni", "dalsi")),
               inherit.aes = FALSE, colour = seda, linewidth = 0.31, show.legend = FALSE) +
  geom_segment(data = osa_g, aes(x = t0, xend = x_text, y = strop, yend = 249),
               inherit.aes = FALSE, colour = seda, linewidth = 0.25) +
  geom_text(data = osa_g, aes(x = x_text, y = 257, label = id, fontface = if_else(hlavni_udalost, "bold", "plain")),
            inherit.aes = FALSE, size = 2.85, colour = inkoust) +
  annotate("segment", x = zaklad + c(6, 132), xend = zaklad + c(28, 154), y = 257, yend = 257,
           linetype = c("solid", "13"), linewidth = 0.4, colour = seda) +
  annotate("text", x = zaklad + c(34, 160), y = 257, label = c("Hlavní událost", "Doplňková událost"),
           hjust = 0, size = 2.95, colour = inkoust) +
  geom_line(aes(colour = rada, linetype = rada, linewidth = rada), lineend = "round") +
  scale_linewidth_manual(values = c(CEZ = 0.63, BANKY = 0.56, STOXX = 0.39), labels = popisky0, name = NULL) +
  geom_point(data = kontext, aes(x = datum), y = 72, shape = 17, size = 1.7, colour = seda) +
  geom_text(data = kontext, aes(x = datum, label = text, hjust = strana), y = 72, size = 2.8, colour = seda) +
  scale_colour_manual(values = barvy, labels = popisky0, name = NULL) +
  scale_linetype_manual(values = c(CEZ = "solid", BANKY = "42", STOXX = "solid", hlavni = "solid", dalsi = "13"),
                        breaks = names(popisky0), labels = popisky0, name = NULL) +
  scale_x_date(breaks = seq(as.Date("2021-05-01"), as.Date("2022-11-01"), by = "3 months"),
               labels = \(d) paste0(month(d), "/", year(d)), expand = expansion(mult = c(0.012, 0.027))) +
  scale_y_continuous(breaks = seq(100, 225, 25), limits = c(65, 264), expand = expansion(0)) +
  labs(x = NULL, y = "Index (3. 5. 2021 = 100)") +
  vzhled + theme(panel.grid.major.x = element_blank(), axis.ticks.x = element_line(colour = seda, linewidth = 0.3),
                 legend.key.width = unit(1, "cm"))
uloz_graf(graf0, "graf0_casova_osa", 9.0)

# --- Graf 1: CAR kolem hlavních událostí ------------------------------------------------
# Návrh titulku: Kumulované abnormální výnosy ČEZ a portfolia bank kolem hlavních událostí
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: CAR z tržního modelu (OLS) zahrnuje i den t = −5. Hodnota k t = 0 tak obsahuje
# i pět předchozích dní. Přerušovaná svislice označuje den události, tečkovaná spekulaci u E1.
popisky <- c(CEZ = "ČEZ", BANKY = "Portfolio bank")
kratky_nazev <- c(E0a = "Vyjádření stran", E0b = "Fiala pro ČT", E1 = "Oznámení MF",
                  E2 = "Spor o daň za 2022", E3 = "Schválení Sněmovnou")
panely <- udalosti |> filter(id %in% udalosti_hlavni) |>
  mutate(panel = paste0(id, "  ·  ", kratky_nazev[id], "\n", datum_tex(t0), "  (", typ_zkratka[typ], ")"))
car_graf <- cti("ar_udalosti") |> filter(udalost %in% udalosti_hlavni, rada %in% names(popisky)) |>
  mutate(panel = factor(udalost, levels = panely$id, labels = panely$panel), rada = factor(rada, levels = names(popisky)))
unik <- tibble(panel = factor(panely$panel[panely$id == "E1"], levels = panely$panel), t = -1)
graf1 <- ggplot(car_graf, aes(t, 100 * CAR_od_zacatku, colour = rada, shape = rada, linetype = rada)) +
  geom_hline(yintercept = 0, colour = "#84939F", linewidth = 0.38) +
  geom_vline(xintercept = 0, colour = seda, linewidth = 0.36, linetype = "42") +
  geom_vline(data = unik, aes(xintercept = t), colour = seda, linewidth = 0.36, linetype = "13") +
  geom_text(data = unik, aes(x = t, label = "spekulace"), y = -18, hjust = 1.12, size = 2.8, colour = seda, inherit.aes = FALSE) +
  geom_line(linewidth = 0.56) +
  geom_point(size = 1.65, fill = "white", stroke = 0.65) +
  facet_wrap(~ panel, ncol = 3, axes = "all_x") +
  scale_colour_manual(values = barvy, labels = popisky, name = NULL) +
  scale_shape_manual(values = c(CEZ = 16, BANKY = 24), labels = popisky, name = NULL) +
  scale_linetype_manual(values = c(CEZ = "solid", BANKY = "42"), labels = popisky, name = NULL) +
  scale_x_continuous(breaks = seq(okno_graf[1], okno_graf[2]),
                     labels = \(x) if_else(x %in% c(-5, -2, 0, 2, 5), if_else(x > 0, paste0("+", x), sub("-", "−", x)), "")) +
  scale_y_continuous(breaks = seq(-20, 5, 5), labels = osa_cislo, expand = expansion(add = c(1.25, 1.5))) +
  labs(x = "Obchodní den vůči události (t = 0)", y = "CAR od t = −5 včetně (%)") +
  vzhled + theme(panel.grid.major.x = element_blank(), axis.ticks.x = element_line(colour = seda, linewidth = 0.25),
                 legend.position = "inside", legend.position.inside = c(0.85, 0.22), legend.direction = "vertical",
                 legend.key.width = unit(1, "cm"), strip.text = element_text(size = 8.5))
uloz_graf(graf1, "graf1_car", 11.6)

# --- Graf 2: citlivost závěrů na model volatility ------------------------------------------
# Návrh titulku: Abnormální výnosy ČEZ při různých předpokladech o volatilitě
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: Úsečky ukazují pouze velikost směrodatné chyby násobené 1,96 na obě strany
# od odhadu. Pro GARCH-t nejsou 95% intervalem z prediktivního rozdělení. O významnosti
# rozhoduje p-hodnota po Holmovi v rodině H1 (40 testů pro každý model zvlášť).
# Obě varianty GARCH používají informace do t = −1. Křížek † označuje okna se souběžnou zprávou
# (E0a [0,+1] valná hromada ČEZ, E2 protichůdné stanovisko MF 19. 10. 2022).
varianty_graf <- c("Hlavní (STOXX, 250 dní)"           = "OLS",
                   "Volatilita ex ante (05)"           = "Volatilita ex ante",
                   "GARCH-t, do dne před oknem"        = "GARCH-t (rozhodující)",
                   "GARCH-normální, do dne před oknem" = "GARCH normální")
# Další dvě varianty GARCH-t v příloze musí dávat shodné rozhodnutí při 5 %.
zavery_graf <- rob |> filter(rada == "CEZ", rodina == "H1", udalost %in% udalosti_hlavni,
                             varianta %in% c("GARCH-t, do dne před oknem", "GARCH-t, do t = −6", "GARCH-t, průběžný odhad")) |>
  summarise(variant = n_distinct(varianta), stejne = n_distinct(p_holm < alfa) == 1, .by = c(udalost, okno))
stopifnot(nrow(zavery_graf) == length(udalosti_hlavni) * length(okna_rodin),
          all(zavery_graf$variant == 3), all(zavery_graf$stejne))
malo_dni <- testy05 |> filter(rada == "CEZ", udalost %in% udalosti_hlavni, !ex_ante_spolehlive) |> distinct(udalost, n_dni_ex_ante)
stopifnot(nrow(malo_dni) == 1)
stavy <- c("p < 0,05", "p ≥ 0,05", paste0("Nejistý odhad ze ", malo_dni$n_dni_ex_ante, " dnů"))
graf2_data <- rob |>
  filter(rada == "CEZ", rodina == "H1", udalost %in% udalosti_hlavni, varianta %in% names(varianty_graf)) |>
  mutate(stav = case_when(str_detect(varianta, "ex ante") & udalost %in% malo_dni$udalost ~ stavy[3],
                          p_holm < alfa ~ stavy[1], TRUE ~ stavy[2]) |> factor(levels = stavy),
         varianta = factor(varianta, levels = rev(names(varianty_graf)), labels = rev(varianty_graf)),
         udalost = factor(udalost, levels = udalosti_hlavni),
         okno = factor(okno, levels = okna_rodin, labels = c("[0]", "[0, +1]")))
stopifnot(all(with(graf2_data, table(varianta, udalost, okno)) == 1), !anyNA(graf2_data$p_holm))
soubeh_g2 <- graf2_data |> filter(zkresleno) |> distinct(udalost, okno) |> mutate(popis = "† souběh")
hlavni_radek <- match("GARCH-t, do dne před oknem", rev(names(varianty_graf)))
graf2 <- ggplot(graf2_data, aes(100 * CAR, varianta, shape = stav)) +
  annotate("rect", xmin = -Inf, xmax = Inf, ymin = hlavni_radek - 0.46, ymax = hlavni_radek + 0.46, fill = "#E8F2F9") +
  geom_vline(xintercept = 0, colour = "#81929F", linewidth = 0.36) +
  geom_linerange(aes(xmin = 100 * (CAR - 1.96 * se), xmax = 100 * (CAR + 1.96 * se)),
                 colour = modra, linewidth = 0.48) +
  geom_point(colour = modra, fill = "white", size = 2.15, stroke = 0.82) +
  geom_text(data = soubeh_g2, aes(label = popis), x = -Inf, y = Inf, hjust = -0.1, vjust = 1.05,
            size = 2.55, colour = seda, fontface = "italic", inherit.aes = FALSE) +
  facet_grid(okno ~ udalost) +
  scale_shape_manual(values = c(16, 21, 4), drop = FALSE, name = "Po Holmově korekci") +
  scale_y_discrete(expand = expansion(add = c(0.55, 0.90))) +
  scale_x_continuous(breaks = c(-20, -10, 0), labels = osa_cislo, expand = expansion(mult = 0.065)) +
  labs(x = "CAR ČEZ (%)", y = NULL) +
  vzhled + theme(panel.grid.major.y = element_blank(), legend.position = "top", legend.location = "plot",
                 legend.title = element_text(face = "bold"), legend.justification = "center",
                 panel.spacing = unit(3.2, "mm"))
uloz_graf(graf2, "graf2_volatilita", 9.1)

# --- Graf 3: placebo dny ------------------------------------------------------------------
# Návrh titulku: Podíl zamítnutí na hladině 5 % v jednodenních placebo testech
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: Úsečky jsou orientační 95% binomické intervaly. Ve dnech mimo okna událostí
# vycházely i jiné zprávy, zejména v září 2022. V odhadovacím okně byly parametry GARCH
# odhadnuty i na testovaných dnech. Podíl zamítnutí proto neměří čistou chybu prvního druhu.
testy_graf <- c("t-test" = "t-test (OLS)", "SQ test" = "SQ test", "GARCH-t" = "GARCH-t")
obdobi_graf <- c("Červen–prosinec 2022", "Odhadovací okno")
graf3_data <- placebo |> filter(dni == 1, test %in% names(testy_graf), rada %in% c("CEZ", "BANKY", "LS")) |>
  mutate(obdobi = factor(v_okne, levels = c(FALSE, TRUE), labels = obdobi_graf),
         panel = factor(rada, levels = c("CEZ", "BANKY", "LS"), labels = c("ČEZ", "Portfolio bank", "ČEZ − banky")),
         test = factor(test, levels = rev(names(testy_graf)), labels = rev(testy_graf)))
velikosti <- graf3_data |> distinct(obdobi, n) |> arrange(obdobi)
stopifnot(nrow(velikosti) == 2, all(with(graf3_data, table(obdobi, panel, test)) == 1))
popisy_obdobi <- paste0(velikosti$obdobi, " (n = ", velikosti$n, ")")
# Oběma obdobím patří stejná vodorovná stupnice. Pravý sloupec uvádí bodové odhady v %.
posun <- position_dodge(width = 0.66, reverse = TRUE, orientation = "y")
okraj <- 5 * ceiling(100 * max(graf3_data$binom_ci_horni) / 5)
graf3 <- ggplot(graf3_data, aes(100 * podil, test, shape = obdobi, colour = rada, group = obdobi)) +
  geom_vline(xintercept = 100 * alfa, colour = seda, linewidth = 0.38, linetype = "42") +
  geom_linerange(aes(xmin = 100 * binom_ci_dolni, xmax = 100 * binom_ci_horni), linewidth = 0.43, position = posun) +
  geom_point(fill = "white", size = 2.1, stroke = 0.78, position = posun) +
  geom_text(aes(x = okraj + 5.5, label = sub(".", ",", sprintf("%.1f", 100 * podil), fixed = TRUE),
                fontface = if_else(v_okne, "plain", "bold")), hjust = 1, size = 2.9,
            position = posun, show.legend = FALSE, colour = inkoust) +
  facet_wrap(~ panel, nrow = 1) +
  scale_shape_manual(values = c(16, 22), labels = popisy_obdobi, name = NULL) +
  guides(shape = guide_legend(override.aes = list(colour = inkoust))) +
  scale_colour_manual(values = barvy, guide = "none") +
  scale_x_continuous(breaks = seq(0, okraj - 5, 5), limits = c(0, okraj + 6), labels = osa_cislo,
                     expand = expansion(add = c(0.5, 0))) +
  labs(x = "Podíl zamítnutí (%)  ·  přerušovaná čára označuje hladinu 5 %", y = NULL) +
  vzhled + theme(panel.grid.major.y = element_blank(), legend.position = "top", legend.location = "plot",
                 legend.justification = "center", panel.spacing.x = unit(4, "mm"))
uloz_graf(graf3, "graf3_placebo", 6.8)

# --- Graf 4: grafická alternativa tabulky 3 ------------------------------------------------
# Návrh titulku: Abnormální výnosy v jednotlivých dnech kolem E1 a za celé třídenní okno
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: OLS. Dne 6. 10. se vedle spekulace o výjimce pro ČEZ konalo formální přijetí nařízení EU 2022/1854.
# První obchodní den po oznámení MF byl 7. 10. Pro 10. 10. chybí doložená nová zpráva
# o dani. Třídenní okno je exploratorní. Jde o stejné odhady jako v tabulce 3.
dny_e1 <- c("AR-1" = "6. 10.  ·  t = −1\nSpekulace a EU", "AR0" = "7. 10.  ·  t = 0\nPo oznámení",
            "AR1" = "10. 10.  ·  t = +1\nDalší obchodní den", "[-1,+1]" = "CAR [−1, +1]\nTři dny celkem")
rady_e1 <- c(CEZ = "ČEZ", KOMB = "KB", MONET = "Moneta", BANKY = "Portfolio bank", LS = "ČEZ − banky")
graf4_data <- rozklad |> select(rada, all_of(names(dny_e1))) |>
  pivot_longer(-rada, names_to = "den", values_to = "vynos") |>
  mutate(panel = factor(den, levels = names(dny_e1), labels = dny_e1),
         rada = factor(rada, levels = rev(names(rady_e1))),
         popis = sub("-", "−", sub(".", ",", sprintf("%+.2f", 100 * vynos), fixed = TRUE)))
stopifnot(all(with(graf4_data, table(rada, panel)) == 1), max(abs(100 * graf4_data$vynos)) < 7.6)
graf4 <- ggplot(graf4_data, aes(100 * vynos, rada)) +
  geom_rect(data = filter(graf4_data, den == "[-1,+1]") |> distinct(panel),
            xmin = -Inf, xmax = Inf, ymin = -Inf, ymax = Inf, fill = "#F2F6F9", inherit.aes = FALSE) +
  geom_col(aes(fill = rada), width = 0.50) +
  geom_vline(xintercept = 0, colour = seda, linewidth = 0.32) +
  geom_text(aes(label = popis, fontface = if_else(den == "[-1,+1]", "bold", "plain")),
            x = 14.5, hjust = 1, size = 2.9, colour = inkoust) +
  facet_wrap(~ panel, nrow = 1) +
  scale_fill_manual(values = c(barvy, KOMB = "#C57537", MONET = "#C57537"), guide = "none") +
  scale_y_discrete(labels = rady_e1) +
  scale_x_continuous(limits = c(-7.6, 15.0), breaks = c(-5, 0, 5), labels = osa_cislo, expand = expansion(0)) +
  labs(x = "Denní AR a třídenní CAR z tržního modelu (OLS, %)", y = NULL) +
  vzhled + theme(panel.grid.major = element_blank(), strip.text = element_text(size = 8.5),
                 panel.spacing.x = unit(3.2, "mm"))
uloz_graf(graf4, "graf4_rozklad_e1", 6.8)

# --- Graf 5: časový průběh podmíněné volatility GARCH-t vs. konstantní OLS --------------------
# Návrh titulku: Podmíněná denní volatilita GARCH-t a konstantní volatilita OLS v roce 2022
# Zdroj: vlastní zpracování na základě dat Yahoo Finance a Investing.com
# Poznámka: Pro přehlednost zobrazen rok 2022 (odhadovací okno začíná 4. 5. 2021 a končí 29. 4. 2022).
# Plná křivka zobrazuje jednodenní předpověď směrodatné odchylky inovací sqrt(h_t) z modelu GARCH(1,1)-t
# (parametry z odhadovacího okna, stav aktualizován do t − 1). Přerušovaná čára označuje konstantní
# směrodatnou odchylku reziduí z OLS. Body vyznačují dny hlavních událostí (t = 0). U portfolia bank
# (b ≈ 0, fakticky ARCH(1)) klesá předpověď po klidných dnech na dolní mez sqrt(ω) = 0,75 %.
g5_par <- garch_par |> filter(rada %in% c("CEZ", "BANKY"), rozdeleni == "std", typ == "GARCH(1,1)")
fmt_cz <- \(x) sub(".", ",", sprintf("%.2f", x), fixed = TRUE)
popis_panelu_g5 <- c(
  CEZ   = paste0("ČEZ  ·  GARCH(1,1)-t (a = ", fmt_cz(g5_par$a[g5_par$rada == "CEZ"]),
                 "; b = ", fmt_cz(g5_par$b[g5_par$rada == "CEZ"]), ")"),
  BANKY = paste0("Portfolio bank  ·  GARCH(1,1)-t (a = ", fmt_cz(g5_par$a[g5_par$rada == "BANKY"]),
                 "; b ≈ 0; fakticky ARCH(1))")
)
vol_g5 <- cti("garch_volatilita_denni") |>
  filter(rada %in% c("CEZ", "BANKY"), datum >= as.Date("2022-01-01")) |>
  mutate(panel = factor(rada, levels = c("CEZ", "BANKY"), labels = popis_panelu_g5[c("CEZ", "BANKY")]))
ols_g5 <- vol_g5 |> distinct(rada, panel, sigma_ols) |>
  mutate(popis_ols = paste0("OLS ", fmt_cz(100 * sigma_ols), " %"))
ev_g5 <- udalosti |> filter(id %in% udalosti_hlavni) |> select(id, t0) |>
  inner_join(vol_g5, by = c("t0" = "datum")) |>
  mutate(zvyraznit = (rada == "CEZ" & id == "E1") | (rada == "BANKY" & id == "E2"))
ev_hlavicka_g5 <- ev_g5 |> filter(rada == "CEZ") |>
  mutate(x_id = t0 + c(E0a = 0, E0b = 0, E1 = -2, E2 = 1, E3 = 0)[id])
# Přímé popisky jen u klíčových hodnot v čistém prostoru (všechna přesná čísla jsou v CSV a příloze)
ev_hodnoty_g5 <- ev_g5 |>
  filter((rada == "CEZ" & id %in% c("E0a", "E1")) | (rada == "BANKY" & id %in% c("E0b", "E2"))) |>
  mutate(
    hodnota = paste0(fmt_cz(100 * sigma_garch), " %"),
    x_lab = case_when(
      rada == "CEZ"   & id == "E0a" ~ t0 + 4,
      rada == "CEZ"   & id == "E1"  ~ t0 - 4,
      rada == "BANKY" & id == "E0b" ~ t0,
      rada == "BANKY" & id == "E2"  ~ t0 + 4
    ),
    y_lab = case_when(
      rada == "CEZ"   & id == "E0a" ~ 0.52,
      rada == "CEZ"   & id == "E1"  ~ 4.55,
      rada == "BANKY" & id == "E0b" ~ 100 * sigma_garch + 0.65,
      rada == "BANKY" & id == "E2"  ~ 100 * sigma_garch + 0.50
    ),
    zarovnani = case_when(
      rada == "CEZ"   & id == "E0a" ~ 0,
      rada == "CEZ"   & id == "E1"  ~ 1,
      rada == "BANKY" & id == "E0b" ~ 0.5,
      rada == "BANKY" & id == "E2"  ~ 0
    )
  )
okno_popis_g5 <- tibble(
  datum = as.Date("2022-01-08"), y = c(7.35, 6.45),
  panel = factor("CEZ", levels = c("CEZ", "BANKY"), labels = levels(vol_g5$panel)),
  label = c("Odhadovací okno", "závěr do 29. 4. 2022"),
  rez   = c("bold", "plain"),
  barva = c("text", "seda")
)
graf5 <- ggplot(vol_g5, aes(datum, 100 * sigma_garch)) +
  annotate("rect", xmin = as.Date("2022-01-01"), xmax = max(okno_dny), ymin = 0, ymax = 8.0, fill = podklad) +
  geom_segment(data = ev_g5, aes(x = t0, xend = t0, y = 0, yend = 8.0),
               colour = "#B0BEC9", linewidth = 0.30, linetype = "13", inherit.aes = FALSE) +
  geom_area(aes(fill = rada), alpha = 0.08, show.legend = FALSE) +
  geom_segment(data = ols_g5, aes(x = as.Date("2022-01-01"), xend = as.Date("2022-12-31"),
                                  y = 100 * sigma_ols, yend = 100 * sigma_ols, linetype = "ols"),
               colour = seda, linewidth = 0.42, inherit.aes = FALSE) +
  geom_text(data = ols_g5, aes(x = as.Date("2023-01-04"), y = 100 * sigma_ols, label = popis_ols),
            hjust = 0, size = 2.65, colour = seda, inherit.aes = FALSE) +
  geom_text(data = okno_popis_g5, aes(x = datum, y = y, label = label, fontface = rez, colour = barva),
            hjust = 0, size = 2.75, inherit.aes = FALSE, show.legend = FALSE) +
  geom_line(aes(colour = rada, linetype = "garch"), linewidth = 0.52, lineend = "round") +
  geom_point(data = ev_g5, aes(x = t0, y = 100 * sigma_garch, colour = rada, shape = "udalost"),
             fill = if_else(ev_g5$zvyraznit, barvy[ev_g5$rada], "white"),
             size = 2.1, stroke = 0.85, inherit.aes = FALSE) +
  geom_text(data = ev_hlavicka_g5, aes(x = x_id, y = 8.40, label = id),
            fontface = "bold", size = 2.7, colour = inkoust, inherit.aes = FALSE) +
  geom_text(data = ev_hodnoty_g5, aes(x = x_lab, y = y_lab, label = hodnota, hjust = zarovnani,
                                      fontface = if_else(zvyraznit, "bold", "plain"),
                                      colour = if_else(zvyraznit, rada, "text")),
            size = 2.7, inherit.aes = FALSE, show.legend = FALSE) +
  facet_wrap(~ panel, ncol = 1) +
  scale_colour_manual(values = c(barvy, text = inkoust, seda = seda), guide = "none") +
  scale_fill_manual(values = barvy, guide = "none") +
  scale_linetype_manual(
    values = c(garch = "solid", ols = "42"),
    breaks = c("garch", "ols"),
    labels = c(garch = "Podmíněná volatilita GARCH-t", ols = "Konstantní OLS"),
    name = NULL
  ) +
  scale_shape_manual(values = c(udalost = 21), labels = c(udalost = "Den události (t = 0)"), name = NULL) +
  guides(
    linetype = guide_legend(order = 1, override.aes = list(colour = c(inkoust, seda), linewidth = c(0.55, 0.45))),
    shape    = guide_legend(order = 2, override.aes = list(colour = inkoust, fill = "white", size = 2.2, stroke = 0.85))
  ) +
  scale_x_date(breaks = seq(as.Date("2022-01-01"), as.Date("2022-11-01"), by = "2 months"),
               labels = \(d) paste0(month(d), "/", year(d)),
               limits = c(as.Date("2022-01-01"), as.Date("2023-02-14")),
               expand = expansion(mult = c(0.01, 0.01))) +
  scale_y_continuous(breaks = seq(0, 8, 2), limits = c(0, 8.85), expand = expansion(0)) +
  labs(x = NULL, y = "Denní podmíněná volatilita (%)") +
  vzhled + theme(panel.grid.major.x = element_blank(), axis.ticks.x = element_line(colour = seda, linewidth = 0.3),
                 legend.position = "top", legend.location = "plot", legend.justification = "center",
                 legend.key.width = unit(0.85, "cm"), panel.spacing = unit(3.5, "mm"))
uloz_graf(graf5, "graf5_volatilita_cas", 10.6)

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
  "% Čísla jsou zarovnaná vpravo. Tabulka 2 zvýrazňuje významné p-hodnoty tučně.",
  "",
  "% Titulek dlouhých tabulek (longtable) musí být uvnitř prostředí, proto se předává tímto makrem.",
  "\\newcommand{\\titulektabulky}{}",
  "",
  "% --- Příklad: běžná tabulka ---",
  "% \\begin{table}[htbp]\\centering",
  "%   \\caption{Denní a kumulované abnormální výnosy kolem oznámení daně (E1)}\\label{tab:rozklad}",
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
