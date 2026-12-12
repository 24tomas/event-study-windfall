# Event study: reakce akcií ČEZ a českých bank na daň z neočekávaných zisků (windfall tax, 2022)

Semestrální práce, Empirické finance (VŠE, ZS 2026/27). Autor: Tomáš Gabriel.
Práce, komentáře v kódu i komunikace se mnou: **česky**. Výpočty: **R**.
Odevzdání **31. 12. 2026**, ústní zkouška (hlavně obhajoba práce) **19. 1. 2027**.
Cíl: výpočty hotové do 20. 12., pak psaní.

## Zadání vyučujícího
Věcný popis tématu, hypotézy, popis zdrojů dat a statistických/ekonometrických metod, grafy,
tabulky a výsledky, interpretace kvantitativních výsledků, přehled literatury. 12–15 stran.

## Výzkumná otázka a hypotézy
Jak reagovaly akcie firem zasažených windfall tax na jednotlivé kroky kolem jejího zavedení?
- **H1:** Klíčové zprávy o dani vyvolaly u dotčených akcií statisticky významné záporné
  abnormální výnosy.
- **H2:** Reakce ČEZ (plátce většiny daně) byla silnější než reakce bank (banky měly prostor
  se dani vyhnout, např. nákupem státních dluhopisů s osvobozeným výnosem).
- **H3:** Neoficiální zprávy (úniky, výroky politiků) vyvolaly větší reakci než oficiální
  kroky (představení parametrů, schválení v parlamentu, které byly do velké míry očekávané).
  Pozor: s málo událostmi má test H3 nízkou sílu → hodnotit opatrně, spíš popisně + F-test.

## Výchozí situace (proč klasické postupy nestačí)
- **Malý vzorek:** 3 hlavní firmy, ~3 hlavní události, všechny firmy mají **stejný den
  události** (event-date clustering). Bartholdy a kol. (2007) uvádějí, že průřezové testy
  potřebují ~25+ událostí. Jsme fakticky v režimu **„single-firm, single-event“**
  → testovat **firmu po firmě** a pro skupiny používat **portfolio**, ne průměr AR napříč firmami.
- **Nenormalita a ARCH efekty denních výnosů** → t-test doplnit neparametrickým testem
  vhodným pro jednu firmu (SQ test, Corrado).
- **Index PX je dominován zkoumanými firmami** (ČEZ, KB, Moneta, Erste tvoří velkou část)
  → PX jako trh by abnormální výnosy „spolkl“.

## Firmy a portfolia
- **Hlavní:** ČEZ (`CEZ.PR`), Komerční banka (`KOMB.PR`), Moneta Money Bank (`MONET.PR`).
- **Portfolio bank:** KB + Moneta, stejné váhy (jedna řada výnosů → řeší korelaci mezi bankami).
- **Long-short portfolio pro H2:** `R_CEZ − R_banky` (rozdíl ve stejný den → společné šoky
  se odečtou, test H2 jedinou OLS regresí).
- **Rozšíření:** Erste (`ERBAG.PR`, pražská kotace v CZK); daň se jí týká jen přes Českou
  spořitelnu → čekáme slabší reakci. Uvádět zvlášť.
- **Placebo firmy** (rozhodnuto 11. 12. 2026 podle `output/tables/nulove_vynosy_souhrn.csv`):
  - **hlavní: VIG (`VIG.PR`)** – nejméně nulových výnosů z akcií z PX, kterých se daň netýká
    (6,8 %, srovnatelné s Monetou), a zároveň finanční firma mimo daň → kontroluje šoky celému
    finančnímu sektoru (sazby ČNB). Nevýhoda: malý obrat na PSE (medián 1,5 mil. Kč/den,
    hlavní kotace ve Vídni). Pojišťovny pod windfall tax nespadají (podle MF; daň se týká
    bank a energetických/palivových firem) → VIG jako placebo platí.
  - **doplňková: Philip Morris ČR (`TABAK.PR`)** – nejvyšší obrat v Kč a nejnižší Amihudova
    nelikvidita z nezdaněných akcií, ale 11,5 % nulových výnosů.
  - **Kofola vyřazena:** 21,9 % nulových výnosů (nejvíc ze všech), cenový krok 1 Kč při ceně
    ~287 Kč. Trade-to-trade výnosy by nic nezměnily: Yahoo u ní hlásí kladný objem každý den,
    nulové výnosy jsou obchody za nezměněnou cenu, ne dny bez obchodu.
  - Vyloučeny i Colt CZ (zbrojní rally 2022) a Photon Energy (výrobce elektřiny, odvod
    z nadměrných tržeb). O2, Avast a Gevorkyan na Yahoo nejsou.

## Události
t = 0 je obchodní den, kdy se zpráva mohla promítnout do cen. PSE končí obchodování v 16:20;
zpráva po uzávěrce → t = 0 je následující obchodní den. Data brát z primárních zdrojů
(MF, ČTK, ČT24), **ne z Uvírové (2024)**, která má nepřesnosti.

| # | Typ | Zpráva | t = 0 |
|---|---|---|---|
| E1 | oficiální | 6. 10. 2022, 17:47: MF/Stanjura oznámil návrh a parametry (60% přirážka, 2023–2025) | **7. 10. 2022** |
| E2 | neoficiální | 18. 10. 2022 večer: lídři koalice / Richterová, daň i za rok 2022; 19. 10. odpoledne Stanjura dementoval | **19. 10. 2022** (okna [0] a [0, +1]) |
| E2b | neoficiální, **pozitivní** | 26. 10. 2022: Sněmovna se nepřiklonila k dani už za rok 2022, ČEZ +3,88 % (Fio ranní přehled 27. 10. 2022) | **26. 10. 2022** (doplňkově, očekáváme kladnou reakci) |
| E3 | oficiální | 4. 11. 2022: schválení Poslaneckou sněmovnou (během obchodování) | **4. 11. 2022** |
| E4 | oficiální | 24. 11. 2022 Senát, 28. 11. 2022 podpis prezidentem | doplňkově / příloha |
| E0a | neoficiální | neděle 26. 6. 2022: v anketě ČT se 4 z 5 koaličních stran (Piráti, STAN, KDU-ČSL, TOP 09) vyslovily pro 25% sektorovou daň pro energetické firmy | **27. 6. 2022** |
| E0b | neoficiální | 30. 7. 2022 (sobota): Fiala pro ČT – koalice se shodla, že energetické firmy se musí o mimořádné zisky podělit (speciální daň, nebo „dobrovolná“ platba) | **1. 8. 2022** |
| E0c | neoficiální | 10. 8. 2022 dopoledne: Stanjura na CNN Prima „vážně zvažujeme“ daň; 19. 8. 2022: energetika, banky + třetí sektor | 10. 8. / 19. 8. 2022 (první zmínky týkající se i bank, doplňkově) |

**E1–E3 – souběžné zprávy** (v kódu tabulka `soubezne_zpravy` v `00_nastaveni.R`; okna, do nichž
zpráva padne, mají ve výstupech 04 a 05 `zkresleno = TRUE` a text v `soubezna_zprava`):
- **E1, den −1 (6. 10. 2022) = únik:** podle předběžných informací se daň (60 %) týká 6 největších
  bank a ČEZ se „národnímu“ řešení zatím vyhne (Fio ranní přehled 6. 10. 2022). Kladný AR ČEZ
  (+5,5 %) je samostatný informační šok, ne náhoda. **E1 interpretujeme hlavně na [0] a [0, +1]**;
  [−1, +1] míchá dvě opačné zprávy.
- **4. 10. 2022 (E1, t = −3):** kladný AR KB (+5,7 %) souvisí s návrhem dividendy 55,50 Kč
  (Fio 4. 10. 2022) → zkresluje [−5, +5] a [−5, −1] u KB, bank a LS.
- **E3 (4. 11. 2022):** KB i Erste ten den zveřejnily výsledky za 3Q (Erste v 7:30 se zvýšeným
  výhledem) → E3 je pro banky a Erste zkreslené (Moneta označena také, zpráva o sektoru).
  **H2/H3 se u E3 vyhodnocují jen pro ČEZ** (výsledky ČEZ až 10. 11., tj. až v [−5, +5]).

**E0 – zdroje a poznámky** (datováno z médií, ne z dat; v textu to výslovně uvést):
- 27. 6. 2022: ČEZ −10,91 % na 1 045 Kč, „největší jednodenní ztráta za více než dva roky“
  (ČT24); Echo24 (4. 7. 2022) přisuzuje propad nedělní anketě o sektorové dani.
  **Confounding:** ve středu 22. 6. večer Fialův televizní projev o možném rozdělení ČEZ
  (23. 6. ČEZ −1,7 %); 28. 6. valná hromada ČEZ (dividenda 48 Kč místo 44 Kč) a večer Stanjura
  „připraven o dani debatovat“ (Bloomberg Tax). Okno [0] a [0, +1] interpretovat opatrně.
- 1. 7. 2022: **ex-dividend den ČEZ (48 Kč)** → pokles je z části technický. Používat upravené
  ceny (adjusted close) a ověřit, že je dividenda v datech správně zohledněna.
- 1. 8. 2022: ČEZ v 16:00 −7 % (Novinky, ČTK); analytici přisuzují propad zprávám o speciální dani.
- E0a a E0b se týkají **jen energetiky** → banky v těchto dnech slouží jako přirozená
  kontrolní skupina (u bank nečekáme významnou reakci). Pro banky jsou první relevantní
  zmínky až v srpnu (E0c).
- Květen 2022 (18.–20. 5.): spekulace o rozdělení ČEZ, ČEZ +8 % → mimo odhadovací okno
  (končí 29. 4. 2022), ale v textu zmínit jako kontext.
- **Pravidlo proti data-miningu:** další data událostí nepřidávat podle toho, kde jsou
  v datech největší propady. Každá událost musí mít doložený zdroj (zprávu) nezávisle na datech.

### Souběžné vlivy (uvést v omezeních, krátká okna je z velké části odfiltrují)
- Květen 2022: debata o zestátnění ČEZ (prudké propady ČEZ)
- Zastropování cen energií, odvod z nadměrných tržeb (ČEZ), nařízení EU 2022/1854 (říjen 2022)
- Ceny energií, sazby ČNB, windfall daně v jiných zemích EU

## Metodika
### 1. Data a výnosy
- Denní **logaritmické výnosy** z upravených cen (dividendy).
- Zarovnat akcie a index na společné obchodní dny; chybějící dny explicitně vypsat a ošetřit
  (ne tiše dropnout). Zkontrolovat nulové výnosy (thin trading) – u ČEZ/KB/Monety nečekáme.
- **Kalendář = obchodní dny PSE.** Ceny všech řad se zarovnají na kalendář PSE *před*
  výpočtem výnosů → výnos STOXX po českém svátku pokrývá stejné období jako výnos akcie.
- **Hlavní tržní index = STOXX Europe 600 z Investing.com** (rozhodnuto 11. 12. 2026;
  ruční export `data/raw/stoxx600_investing.csv`, 2020–2026). ^STOXX z Yahoo má mezery
  (13. 5. 2021, 24. 5. 2021, 26. 5., 6. 6. a **1. 8. 2022 = E0b**), Investing.com je má →
  doplňování mezer z EXSA.DE a robustnost „E0b s EXSA.DE jako trhem“ už nejsou potřeba.
  Yahoo ^STOXX se stahuje jen pro srovnání (`kontrola_stoxx_investing_vs_yahoo.csv`):
  508 společných dní, shoda na 0,005 bodu kromě 28. 4. 2022 (0,01 bodu) a 19. 5. 2022
  (Investing 427,99 vs. Yahoo 427,68, 0,07 %; mimo odhadovací okno i okna událostí).
  Investing.com má navíc 24. 12. 2021, 31. 12. 2021 a 15. 4. 2022 (poslední dva výplň O = H = L = C) –
  nejsou to obchodní dny PSE, při zarovnání na kalendář PSE vypadnou.
- **Zastaralé hodnoty STOXX:** 5. 2. 2021 a 15. 3. 2021 má STOXX (i na Investing.com) stejnou
  hodnotu jako předchozí den → výnos se doplní výnosem ETF **EXSA.DE** (iShares STOXX
  Europe 600; korelace denních výnosů se STOXX 0,994, β = 0,97, R² = 0,988, sd rozdílu
  0,11 p. b.); výnos dalšího dne = dvoudenní výnos STOXX minus doplněný výnos. Sloupce
  `stoxx_imputovano` a `stoxx_pozn` ve `data/clean/vynosy.csv`. Oba dny jsou jen v okně
  „rok 2021“ (robustnost), ne v hlavním odhadovacím okně. V textu uvést v popisu dat.
- **Oprava dividend** (`02_cisteni.R`, krok 0; přehled `kontrola_dividendy_oprava.csv`):
  - *Dividendy v EUR:* u `ERBAG.PR` a `VIG.PR` Yahoo upravuje cenu v CZK dividendou v EUR
    (např. 1,60 místo ~39,5 Kč) → přepočet kurzem `EURCZK=X` z posledního dne před ex-dnem.
  - *Dividendy, které Yahoo nemá:* ručně v tabulce `dividendy_rucne` (`00_nastaveni.R`) i se
    zdrojem. Zatím jen **KB 23,86 Kč** z nerozděleného zisku (valná hromada per rollam
    2. 11. 2021, rozhodný den 11. 11. 2021, výplata 3. 12. 2021), **ex-den 10. 11. 2021**
    (v hlavním odhadovacím okně). Očištěný výnos KB ten den +0,68 % (Yahoo −1,85 %).
  - U dotčených akcií se upravené ceny dopočítají znovu z neupravených:
    `adjusted(t) = close(t) · Π_{ex-dny j > t} (1 − D_CZK(j) / close(j−1))`.
  - **Zkontrolováno, bez opravy:** ČEZ 52 Kč (ex 1. 7. 2021) a 48 Kč (ex 1. 7. 2022);
    Moneta 3 Kč (ex 23. 12. 2021) a 7 Kč (ex 29. 4. 2022); Philip Morris ČR 1 260 Kč
    (ex 7. 4. 2021) a 1 310 Kč (ex 31. 5. 2022); KB 43,80 Kč (ex 28. 4. 2022) a 55,50 Kč
    (ex 29. 11. 2022, v okně E4 – zmínit v textu).
- **Nulové výnosy 2021–2022** (`nulove_vynosy_souhrn.csv`): Erste 0,8 %, ČEZ 2,8 %, KB 3,4 %,
  VIG 6,8 %, Moneta 7,0 %, TABAK 11,5 %, Photon 14,7 %, Colt 17,1 %, Kofola 21,9 %.
  Ve všech těchto dnech PSE obchodovala (jiné akcie se hýbaly; žádný den, kdy by měly nulový
  výnos všechny akcie) a akcie měla kladný objem (výjimka Photon: 8 dní s nulovým objemem).
  → Nulové výnosy jsou dané cenovým krokem / obchody za stejnou cenu, ne neobchodováním;
  u hlavních firem thin trading není problém.

### 2. Model normálních výnosů: tržní model (OLS)
`R_it = α_i + β_i·R_mt + ε_it` (regrese typu CAPM s konstantou z přednášky; nejčastější volba
v literatuře, viz Kiss 2025; použili ji i De Vito a kol. 2023).
- **Trh, hlavní varianta:** STOXX Europe 600 (Investing.com, viz Data a výnosy).
- **Robustnost:** PX (ukázat, že abnormální výnosy podhodnocuje), ETF STOXX Europe 600 Banks
  (`EXV1.DE`) jako sektorový benchmark pro banky.
- **Nesynchronní obchodování:** STOXX končí v 17:30, PSE v 16:20 → v robustnosti
  Dimsonova úprava (`R_m,t` a `R_m,t−1`, případně `R_m,t+1`) a ověřit, že se beta nemění zásadně.

### 3. Odhadovací okno
Musí skončit před prvními zmínkami o dani **i** před květnovými zprávami o zestátnění ČEZ.
Stejné parametry pro všechny události (období mezi událostmi je kontaminované).
- **Hlavní:** 250 obchodních dní končících **29. 4. 2022**
- **Robustnost:** 120 dní končících 29. 4. 2022; kalendářní rok 2021 (bez války na Ukrajině)
- V textu přiznat, že mezera mezi koncem okna a událostmi (~5–7 měsíců) je delší než obvykle
  a proč (kontaminace).

### 4. Diagnostika tržního modelu (styl z kurzu)
U každého testu: H0, H1, p-hodnota vs. α = 0,05, jedna věta interpretace.
- ADF: ceny I(1), výnosy stacionární
- autokorelace: Durbin-Watson, Ljung-Box
- heteroskedasticita: Breusch-Pagan / White
- ARCH LM test
- normalita: Jarque-Bera
Výsledek (nenormalita, ARCH) = zdůvodnění neparametrického testu a GARCH robustnosti.

**Výsledky (`03_model_diag.R`, okno 4. 5. 2021 – 29. 4. 2022, 250 dní, trh STOXX 600):**
- β: ČEZ 0,43 · KB 1,01 · Moneta 0,24 · banky 0,62 · LS −0,19 · Erste 1,25 · VIG 0,47 ·
  TABAK 0,19; R² jen 0,02–0,29 (STOXX vysvětluje málo, část i nesynchronní obchodování).
- **α ČEZ = 0,23 % denně (p = 0,003)**: ČEZ v okně silně rostl (ceny energií). Tržní model
  tak v oknech událostí očekává kladný drift (~2,5 % za 11 dní okna [−5, +5]) → AR ČEZ
  vychází zápornější → zkreslení ve prospěch H1. Řešení: interpretace na krátkých oknech
  (sekce 5) a tržní model s nulovou α v robustnosti (sekce 8).
- ADF: log ceny nestacionární u všech, výnosy stacionární (p ≤ 0,01) → I(1).
- JB zamítá normalitu u všech 8 řad; ARCH LM (5) zamítá u 7 z 8 (ne Moneta);
  BP 6/8, White 7/8 → heteroskedasticita. → SQ/Corrado a GARCH robustnost jsou opodstatněné.
- Autokorelace (DW) u ČEZ, KB, Monety a bank ne; zamítá u TABAK (ρ₁ = −0,25), Erste (−0,18),
  VIG (−0,13) a u LS (+0,18, kladná). Zápornou autokorelaci u Erste, VIG a TABAK popisujeme
  jako „**možné vysvětlení: zpožděné obchodování nebo bid-ask bounce**“, ne jako prokázanou
  příčinu: přidání R_m,t−1 ji neodstraní (Erste −0,18 → −0,17, VIG −0,13 → −0,14, TABAK
  −0,25 → −0,26) a zpožděná β není na 5 % významná (p = 0,62; 0,07; 0,35). Dimsonova úprava
  je v robustnosti jako kontrola.

### 5. Abnormální výnosy
- `AR_it = R_it − (α̂_i + β̂_i·R_mt)`, `CAR` pro okna [0], [0, +1], [−1, +1], [−5, +5];
  kontrola úniku informací [−5, −1].
- **Hlavní výsledky interpretujeme na krátkých oknech [0], [0, +1], [−1, +1].** Okno [−5, +5]
  je doplňkové a vždy u něj uvádíme vliv α (α̂ · počet dní okna): u ČEZ asi **2,5 p. b.**,
  zatímco v [0] jen 0,23, v [0, +1] 0,46 a v [−1, +1] 0,70 p. b. Sloupce `vliv_alfa`
  a `CAR_bez_alfa` v `output/tables/car_okna.csv`.
- Graf CAR kolem každé události (−5 až +5) pro ČEZ, portfolio bank, placebo (VIG).

**Výsledky (`04_ar_car.R`, zatím bez testů významnosti; CAR v %):**

| Událost | ČEZ [0] | ČEZ [0, +1] | ČEZ [−1, +1] | Banky [0] | Banky [0, +1] | Banky [−1, +1] | LS [0] |
|---|---|---|---|---|---|---|---|
| E0a | −12,0 | −8,1 | −8,1 | +0,5 | +3,8 | +2,7 | −12,5 |
| E0b | −7,5 | −7,6 | −8,1 | −0,6 | −0,3 | −3,4 | −6,9 |
| E1 | −6,1 | −10,7 | −5,2 | +0,7 | −0,1 | −0,9 | −6,8 |
| E2 | −4,3 | +1,0 | +2,7 | −2,6 | −0,8 | +2,4 | −1,7 |
| E2b (+) | +3,3 | +3,9 | +2,3 | +0,2 | +0,4 | −0,8 | +3,1 |
| E3 (banky zkreslené) | −0,5 | −1,9 | −2,5 | +0,3 | +1,5 | +1,4 | −0,7 |

- Okna [−5, +5] se překrývají u E1/E2 (3 společné dny), E2/E2b (6), E2b/E3 (5), E0b/E0c1
  a E0c1/E0c2 (4) a E4a/E4b (9)
  → další důvod pro krátká okna (`car_prekryv_oken.csv`).
- Denní výnosy ČEZ 27. 6. (−10,9 %) a 1. 8. 2022 (−7,0 %) odpovídají zprávám v médiích.

### 6. Testy (na úrovni firmy / portfolia)
1. **Parametrický t-test** AR a CAR se směrodatnou odchylkou reziduí z odhadovacího okna
   **včetně korekce na chybu predikce** (MacKinlay 1997):
   `Var(AR) = σ²·(1 + 1/L + (R_m,τ − R̄_m)² / Σ(R_m,t − R̄_m)²)`.
2. **Ekvivalentní kontrola: dummy-variable regrese** (Karafiath 1988): tržní model odhadnutý
   na odhadovacím okně + dnech události s dummy pro každý den události; koeficient dummy = AR,
   jeho t-statistika = test AR. CAR = součet dummy → F-test (`car::linearHypothesis`).
   Výhoda: H2 a H3 jako F-testy lineárních restrikcí (navazuje na F-test z kurzu).
   **POZOR:** u dummy pro jediný den nepoužívat HC/HAC robustní chyby (reziduum v tom dni je
   nulové → odhad rozptylu je degenerovaný). Klasické OLS chyby.
3. **Neparametricky – SQ test** (Gelbach, Helland & Klick 2013): porovnat AR (resp. CAR)
   s empirickými kvantily reziduí (resp. klouzavých CAR stejné délky) z odhadovacího okna.
   Navržen přesně pro jednu firmu a jednu událost, nepředpokládá normalitu.
4. **Neparametricky – Corradův rank test** (Corrado 1989) pro jednotlivou firmu.
5. **Volitelně** přes balíček `EventStudy`: BMP, Kolari–Pynnönen (napříč firmami) jen jako
   doplněk; s 3 firmami a ~3 událostmi mají nízkou sílu.

### 7. Testy hypotéz
- **H1:** AR/CAR ČEZ, KB, Monety a portfolia bank pro E1, E2, E3 (t-test + SQ + Corrado);
  pro ČEZ navíc E0a a E0b, pro banky E0c.
- **H2:** long-short portfolio `R_CEZ − R_banky`: dummy regrese, test γ < 0 pro E1, E2
  (ne E3: banky zkreslené výsledky za 3Q).
- **H3:** v dummy regresi F-test `γ_E2 = γ_E1` (ČEZ i banky) a `γ_E2 = γ_E3` (jen ČEZ).
  Zamítnutí rovnosti H3 podporuje jen tehdy, když je CAR_E2 zápornější.
- Průřezová regrese CAR na daňovou zátěž (jako De Vito a kol. 2023) **není proveditelná**
  se 3 firmami → zmínit jako omezení a místo toho porovnat CAR s orientační daňovou zátěží
  (podíl ČEZ na výběru daně) slovně / v tabulce.

**Výsledky (`05_testy.R`, oboustranné p-hodnoty; tabulky `testy_*.csv`):**
- **Volatilita:** AR ČEZ mají červen–prosinec 2022 mimo okna událostí σ = 2,01 % vs. 1,22 %
  v odhadovacím okně (shoda rozptylů zamítnuta); klasický t-test by označil 15 % běžných dnů
  za významné. Proto je u každého testu i `p_t_vol` (σ z června–prosince 2022).
- **H1, ČEZ:** významné ve všech testech i s vyšší volatilitou: E0a, E0b, E1, E2 v [0] a E1
  v [0, +1]. E2 v [0, +1] ne (+1,0 %, dementi). E3 ne. **Banky:** jen E2 [0] (−2,6 %, p = 0,017;
  s vyšší volatilitou 0,049); KB samotná ne (p = 0,088), Moneta ano (0,016; s vyšší vol. 0,067).
  E0c a E1 u bank nevýznamné ve [0] i [0, +1].
- **E1 u ČEZ opatrně:** 6. 10. AR +5,5 %, 7. 10. −6,1 % → součet obou dnů jen −0,6 %. Okno [0] tedy
  měří překvapení proti úniku, ne celkový dopad. Čistý efekt od 6. do 10. 10. je [−1, +1] = −5,2 %
  (t-test p = 0,016, s vyšší volatilitou 0,14). V textu uvést obojí.
- **H2:** E1 ano (LS −6,8 % v [0], −10,6 % v [0, +1], p < 0,01 ve všech testech), E2 ne
  (−1,7 %, jednostranné p = 0,09).
- **H3:** nepotvrzena. ČEZ: E2 vs. E1 v [0] bez rozdílu (p = 0,30), v [0, +1] byla silnější
  oficiální E1 (p < 0,001); E2 vs. E3 v [0] p = 0,028, s vyšší volatilitou 0,18. Banky: E2 vs. E1
  v [0] p = 0,030, s vyšší volatilitou 0,074.
- **E2b:** ČEZ +3,3 %, t-test p = 0,008, SQ 0,056, s vyšší volatilitou 0,11 → jen slabý důkaz.
- Placebo (VIG, TABAK) ve dnech hlavních událostí v [0] a [0, +1] nikde významné na 5 %.
- **Corrado:** normální aproximace pro 1 firmu a 1 den nikdy oboustranně nezamítne (|z| ≤ 1,73)
  → přesné rozdělení pořadí; v [0] je pak totožný se SQ testem, není to nezávislé potvrzení.

### 8. Robustnost
- jiný index (PX, sektorový ETF), jiná délka odhadovacího okna (120 dní, rok 2021)
- Dimsonova úprava pro nesynchronní obchodování
- **tržní model s nulovou α** (`R_it = β_i·R_mt + ε_it`, regrese bez konstanty): odstraní vliv
  kladné α ČEZ z odhadovacího okna
- **jen příloha:** tržně očištěný model (`AR = R − R_m`, tj. α = 0, β = 1) – u ČEZ nevhodný,
  protože β = 0,43 (β = 1 by přeceňovala vliv trhu); v textu jen zmínit s odkazem na přílohu
- tržní model s **GARCH(1,1)** chybami (`rugarch`), protože diagnostika ukáže ARCH efekty
- **placebo firmy** (VIG, doplňkově Philip Morris ČR) ve dnech událostí a **placebo dny** (např. 100 náhodných dní mimo
  okna; podíl „významných“ výsledků by měl být ~5 %). Placebo dny vybírat zvlášť z odhadovacího
  okna a z června–prosince 2022 (mimo okna událostí jen 68 dní), protože se liší volatilita

### 9. Rozšíření (jen pokud zbude čas)
Změna bety po zavedení daně (umělá proměnná / Chowův test). Interpretovat opatrně
(energetická krize, sazby ČNB).

## Data
- Yahoo Finance (`quantmod::getSymbols`): `CEZ.PR`, `KOMB.PR`, `MONET.PR`, `ERBAG.PR`,
  `VIG.PR`, `TABAK.PR`, `EXSA.DE`, `EXV1.DE`, `EURCZK=X` (jen přepočet dividend), `^STOXX`
  (jen srovnání s Investing.com); kvůli reprodukovatelnému
  výběru placeba i `KOFOL.PR`, `COLT.PR`, `PEN.PR`. Stahuje se od 1. 12. 2020 (cena pro
  výnos prvního dne 2021). Ověřeno v `01_data.R`: pražské akcie úplné (251 + 252 dní, žádná NA).
- STOXX Europe 600: ruční export z Investing.com → `data/raw/stoxx600_investing.csv`
  (Date MM/DD/YYYY, Price = zavírací hodnota); načítá `01_data.R`.
- PX: na Yahoo není → `01_data.R` ho stahuje z API pražské burzy
  (`https://www.pse.cz/api/indexes?page={n}&indexName=PX&dateFrom=2020-11-30&dateTo=2022-12-31`;
  JSON `data.values` po 10 záznamech, stránky od 1 – stránka 0 = stránka 1; stránkuje se
  do prázdné stránky, kontrola proti `meta.total`). Surová data `data/raw/px_pse.csv`:
  524 dní (30. 11. 2020 – 30. 12. 2022). Kalendář PX přesně odpovídá obchodním dnům akcií
  z Yahoo (523 společných dní, 0 rozdílů; `kontrola_px_kalendar.csv`); změny PX sedí
  s polem `changeValue`, žádné zastaralé hodnoty. PX je cenový index (bez dividend).
- Období: 1. 1. 2021 – 31. 12. 2022.
- Měna: akcie v CZK, STOXX v EUR. Kurz CZK/EUR byl v roce 2022 stabilizován intervencemi
  ČNB, takže hlavní model bez úpravy; zmínit v omezeních.

## Literatura (cíl 10–14 zdrojů)
- **Metodika:** MacKinlay (1997); Brown & Warner (1985); Corrado (1989); Karafiath (1988);
  Gelbach, Helland & Klick (2013); Bartholdy, Olson & Peare (2007, malé burzy);
  Kolari & Pynnönen (2010); Kiss (2025, Prague Economic Papers, přehled nastavení)
- **Regulační události a clustering:** Binder (1985)
- **Windfall tax:** De Vito, Pancotto, Perdichizzi & Reghezza (2023, Economics Letters, Itálie;
  tržní model, okno 260 dní, CAR [−1, +1], FTSE MIB a EuroStoxx); Martins (2025, Journal of
  Banking Regulation, Itálie a Španělsko; Česko vynechal kvůli málu bank na burze);
  Allee a kol. (2024, Economics Letters, UK ropa a plyn, abnormální efekt 6,0–7,3 %)
- **Česko:** Marek & Benada (2020, event study na PSE); **Uvírová (2024, DP VŠE)** – jediná česká
  práce o dani a akciích, jen grafická analýza bez tržního benchmarku; posudek kritizuje
  chybějící exaktní metodu → hlavní motivace práce
- **Kurz:** Arlt & Arltová, Ekonomické časové řady; přednášky (CAPM)
- **Kontext:** tisková zpráva MF (2022), výroční zpráva ČEZ

## Osnova (12–15 stran)
Úvod a hypotézy (1) · Přehled literatury (2) · Windfall tax a časová osa (1–1,5) · Data (1) ·
Metodika (2) · Výsledky: odhad modelu a diagnostika, tabulky AR/CAR a testů, grafy CAR (4–5) ·
Robustnost (1) · Diskuse, omezení, závěr (1–1,5) · Literatura, seznam grafů a tabulek.
Pod každým grafem/tabulkou „Zdroj: vlastní zpracování na základě dat …“.

## Pravidla pro práci v tomto repu
- **Musím kódu rozumět a umět ho obhájit.** Tržní model, AR, CAR a t-test psát ručně
  (`lm()`, dplyr), srozumitelně, s komentáři. Před větší změnou stručně vysvětli co a proč.
- `EventStudy` jen jako doplněk a **kontrola** ručních výpočtů; rozdíly vysvětlit.
- Každý výsledek ukládat i jako CSV, aby šel citovat v textu.
- `data/raw/` se nikdy neupravuje; čištění ve skriptech → `data/clean/`.
- Skripty číslované a spustitelné postupně od nuly; žádné ruční kroky (výjimka: export
  STOXX 600 z Investing.com do `data/raw/stoxx600_investing.csv`).
- Balíčky přes `renv`; nový balíček → `renv::snapshot()`.
  Očekávané: `quantmod`, `tidyverse`, `lubridate`, `lmtest`, `sandwich`, `car`, `tseries`,
  `FinTS`, `rugarch`, `EventStudy`.
  Obnova na macOS 27 s R z condy: `renv::restore()` překládá balíčky ze zdrojů a potřebuje
  `MACOSX_DEPLOYMENT_TARGET=15.0` (jinak gfortran hlásí neplatnou verzi 18.0), `cmake`
  a `pkg-config` s `PKG_CONFIG_PATH` do condy (u `textshaping` bez `--static`).
- Grafy `ggplot2` → `output/figures/`, tabulky → `output/tables/`.
- Nic s klíči/hesly do repa. **Necommituj a nepushuj bez mého pokynu.**

## Struktura
```
R/
  00_nastaveni.R     parametry: tickery, data událostí, okna (jediné místo, kde se mění)
  funkce.R           sdílené funkce pro 03–06 (odhadovací okno, odhad tržního modelu)
  01_data.R          stažení dat (Yahoo, PX z API pse.cz), načtení STOXX z Investing.com
  02_cisteni.R       výnosy, zarovnání, portfolia, kontrola chybějících hodnot
  03_model_diag.R    odhad tržního modelu, ADF, DW, LB, BP, ARCH, JB
  04_ar_car.R        AR, CAR, grafy CAR, popis E0
  05_testy.R         t-test, dummy regrese + F-testy (H2, H3), SQ test, Corrado
  06_robustnost.R    PX, sektorový ETF, okna, nulová α, Dimson, GARCH, placebo firma a dny;
                     do přílohy tržně očištěný model (β = 1)
  07_vystupy.R       finální tabulky a grafy do práce
data/raw/  data/clean/
output/figures/  output/tables/
```

## Otevřené body
- [x] E0 doloženo z médií (27. 6. a 1. 8. 2022 pro ČEZ, 10. 8. / 19. 8. 2022 i pro banky)
- [x] Upravené ceny ČEZ zohledňují dividendu: ex-date 1. 7. 2022, 48 Kč (`kontrola_dividendy.csv`)
- [x] Dividendy zkontrolované: Yahoo vynechal dividendu KB 23,86 Kč (ex 10. 11. 2021) →
  doplněna ručně; ostatní (ČEZ, Moneta, TABAK, KB 2022) sedí, ERBAG/VIG přepočtené z EUR
- [x] VIG jako placebo: pojišťovny pod windfall tax nespadají (MF)
- [ ] Ověřit v datech květnové pohyby ČEZ vůči konci odhadovacího okna
- [x] Kladná α ČEZ (0,23 % denně): hlavní výsledky na krátkých oknech, u [−5, +5] uvést vliv α;
  v robustnosti tržní model s nulovou α, tržně očištěný model (β = 1) jen v příloze
- [ ] Při psaní `06_robustnost.R` zahrnout oba modely z předchozího bodu
- [x] Ověřit dostupnost všech tickerů na Yahoo za 2021–2022
