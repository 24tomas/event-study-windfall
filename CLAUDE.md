# Event study: reakce akcií ČEZ a českých bank na daň z neočekávaných zisků (windfall tax, 2022)

Seminární práce, 1FP414 Empirické finance II (VŠE, ZS 2026/27). Autor: Tomáš Gabriel.
Práce, komentáře v kódu i komunikace se mnou: **česky**. Výpočty: **R**.
Odevzdání **31. 12. 2026**, ústní zkouška (hlavně obhajoba práce) **19. 1. 2027**.
Cíl: výpočty hotové do 20. 12., pak psaní.

## Zadání vyučujícího
Věcný popis tématu, hypotézy, popis zdrojů dat a statistických/ekonometrických metod, grafy,
tabulky a výsledky, interpretace kvantitativních výsledků, přehled literatury. 12–15 stran.

## Výzkumná otázka a hypotézy
Jak reagovaly akcie firem zasažených windfall tax na jednotlivé kroky kolem jejího zavedení?
- **H1:** Klíčové zprávy o dani vyvolaly u dotčených akcií záporné abnormální výnosy.
- **H2:** Reakce ČEZ byla silnější než reakce bank. Zdůvodnění **ex ante**: MF při oznámení
  6. 10. 2022 odhadovalo výnos daně za rok 2023 (všechna odvětví) na 85 mld. Kč, z toho banky
  33 mld. (Stanjura, ČT24 6. 10. 2022); většina tedy měla připadnout na energetiku, rafinerie a těžbu. Banky navíc měly
  prostor daň omezit (např. nákupem státních dluhopisů s osvobozeným výnosem). Nezdůvodňovat
  skutečně zaplacenou daní, ta byla známa až později.
- **H3:** Neoficiální zprávy (úniky, výroky politiků) vyvolaly větší reakci než oficiální
  kroky (představení parametrů, schválení v parlamentu, které byly do velké míry očekávané).
  S málo událostmi má test nízkou sílu → kontrasty jsou exploratorní, hodnotit popisně.

Hypotézy jsou formulované ekonomicky. Statistická významnost patří k jejich vyhodnocení
(pravidla v Metodice, sekce 6b), ne do znění hypotéz.

## Výchozí situace (proč klasické postupy nestačí)
- **Malý vzorek:** 3 hlavní firmy, ~3 hlavní události, všechny firmy mají **stejný den
  události** (event-date clustering). Bartholdy a kol. (2007) uvádějí, že průřezové testy
  potřebují ~25+ událostí. Jsme fakticky v režimu **„single-firm, single-event“**
  → testovat **firmu po firmě** a pro skupiny používat **portfolio**, ne průměr AR napříč firmami.
- **Nenormalita a ARCH efekty denních výnosů** → t-test doplnit neparametrickým testem
  vhodným pro jednu firmu (SQ test).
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
t = 0 je obchodní den, kdy se zpráva mohla promítnout do cen. Na PSE se
obchoduje kontinuálně do 16:10 a závěrečný kurz stanoví závěrečná aukce do cca 16:15; zpráva
po stanovení závěrečného kurzu → t = 0 je následující obchodní den. Data brát z primárních zdrojů
(MF, ČTK, ČT24), **ne z Uvírové (2024)**, která má nepřesnosti.

**Kritérium výběru:** zpráva, která měnila **pravděpodobnost, rozsah, sazbu nebo časovou působnost
daně** a má zdroj doložený nezávisle na pohybu cen. Nejde o formální předregistraci (sekce 7).

| # | Typ | Zpráva | t = 0 |
|---|---|---|---|
| E1 | oficiální | 6. 10. 2022 (tisková zpráva MF č. 48951 v 18:15, večerní komentář Fio ve 22:43; po uzávěrce PSE): MF/Stanjura oznámil návrh a parametry (60% přirážka, 2023–2025) | **7. 10. 2022** |
| E2 | neoficiální | 18. 10. 2022 večer: lídři koalice / Richterová, daň i za rok 2022; 19. 10. obrat stanoviska vlády (Patria 16:07, před závěrečnou aukcí) | **19. 10. 2022** (okna [0] a [0, +1]) |
| E2b | neoficiální, **pozitivní** | 26. 10. 2022: Sněmovna se nepřiklonila k dani už za rok 2022, ČEZ +3,88 % (Fio ranní přehled 27. 10. 2022) | **26. 10. 2022** (doplňkově, očekáváme kladnou reakci) |
| E3 | oficiální | 4. 11. 2022: schválení Poslaneckou sněmovnou (během obchodování), daň na roky 2023–2025, ne za rok 2022 (psp.cz/zprava/16670) | **4. 11. 2022** |
| E4a | oficiální | 24. 11. 2022 večer: schválení Senátem **po uzávěrce** (poslední hlasování před přerušením v 17:48, ČTK/iROZHLAS 18:48) | **25. 11. 2022** (doplňkově / příloha) |
| E4b | oficiální | 28. 11. 2022: podpis prezidentem | 28. 11. 2022 (doplňkově / příloha) |
| E0a | neoficiální | neděle 26. 6. 2022, zjištění ČT: „Čtyři z pěti koaličních stran připustily možnost sektorového zdanění energetických společností; diskutovaný návrh Pirátů počítal se sazbou až 25 %.“ (Piráti, STAN, KDU-ČSL, TOP 09) | **27. 6. 2022** |
| E0b | neoficiální | 30. 7. 2022 (sobota): Fiala pro ČT – koalice se shodla, že energetické firmy se musí o mimořádné zisky podělit (speciální daň, nebo „dobrovolná“ platba) | **1. 8. 2022** |
| E0c | neoficiální | 10. 8. 2022 dopoledne: Stanjura na CNN Prima „vážně zvažujeme“ daň; 19. 8. 2022: energetika, banky + třetí sektor | 10. 8. / 19. 8. 2022 (doplňkově; milníky konkretizace návrhu, ne „první zmínka“ o bankách) |

**Souběžné zprávy** (tabulka `soubezne_zpravy` v `00_nastaveni.R`). Výstupy 04 a 05 mají tři příznaky,
`zkresleno` (aspoň jeden z nich) a text `zpravy_v_okne`:
- `soubezna_firemni_zprava`: 23. 6. rozdělení ČEZ, 28. 6. valná hromada ČEZ, 28. 7. výsledky
  Monety 2Q, 1. 8. Erste 2Q, 3. 8. KB 2Q, 9. 8. ČEZ 2Q, 18. 8. VIG, 4. 10. návrh dividendy KB,
  27. 10. Moneta 3Q, 4. 11. KB a Erste 3Q, 10. 11. ČEZ 3Q. Týká se firmy samotné, portfolia
  bank a LS; jen 4. 11. (dvě banky najednou) je označena i Moneta.
- `jina_danova_udalost`: automaticky, když je v okně jiná zkoumaná událost. **Zahrnuje i daňové
  zprávy, které nejsou samostatnými testovanými událostmi:** únik 6. 10. a obrat stanoviska
  vlády 19. 10. 2022.
- `makro_zprava`: rozhodnutí ČNB 4. 8. a 3. 11.; **6. 10. 2022** Rada EU formálně přijala nouzová
  opatření k cenám energií (nařízení 2022/1854; politická dohoda byla už 30. 9.) → týká se
  všech oken E1, která obsahují t = −1.

**Interpretace událostí pro psaní:**
- **E1:** 6. 10. 2022 (den −1) unikla informace, že se daň (60 %) týká 6 největších bank a ČEZ se
  „národnímu“ řešení zatím vyhne (Fio ranní přehled 6. 10. 2022) → AR ČEZ +5,5 %, 7. 10. −6,1 %,
  součet jen −0,6 %. Proto **dvě výzkumné otázky** (`robustnost_e1_dve_otazky.csv`):
  1. *Reakce na oznámení* vzhledem k informacím při předchozím závěru (t = −1): okna [0] a [0, +1],
     volatilita předpovězená z 6. 10. Firmy, událost i okna jsou z plánu (rodiny H1 a H2);
     GARCH a Holm přibyly až po výsledcích (sekce 7).
  2. *Reakce na celou sekvenci únik + oznámení:* okna od úniku [−1, 0] a [−1, +1], volatilita
     předpovězená z 5. 10. (t = −2). **Exploratorní, formulovaná až po výsledcích**, bez Holma.
     Okno [−1, +1] samo v plánu bylo; dodatečný je jeho výklad jako sekvence, okno [−1, 0] a t = −2.
     Kumulovaná reakce včetně úniku je u ČEZ −0,6 % (p = 0,84) a −5,2 % (p = 0,15).
  Okna od úniku obsahují i nařízení 2022/1854 a únik se ČEZ týkal příznivě → vždy uvádět obojí.
  Příznivé čtení úniku dokládá Fio (**Ranní přehled 10. 10. 2022**): růst ČEZ se vypařil, protože se
  nepotvrdila spekulace, že ČEZ dani nebude podléhat. Ranní přehled 7. 10. 2022 uvádí jen růst ČEZ
  6. 10. o 5,61 % na 932 Kč, důvod ne.
- **E1 a regulace cen elektřiny:** týž večer 6. 10. 2022 ministr mluvil i o regulaci cen elektřiny podle nákladů
  jednotlivých typů elektráren (Echo24 7. 10. 2022, 6:45; Fio 6. 10. 2022, 22:43). Týká se ČEZ, ne bank → reakci ČEZ
  na E1 ani rozdíl ČEZ − banky nepřipisovat samotné dani. Dohledáno až 31. 12. 2026, příznak `zkresleno` se u E1 nemění;
  závěry podle GARCH-t by se nezměnily, v OLS by z pěti podporujících výsledků zbyly tři.
- **Dobový odhad pro banky (H2):** Patria Finance čekala růst efektivní míry zdanění z 19 % u KB na 19–21 % a u Monety
  na 22–27 % (Ekonomický deník 7. 10. 2022).
- **28.–29. 7. 2022 (E0b, t = −2 a −1):** CAR portfolia bank −5,92 % (ČEZ 28. 7. AR −4,47 %) ještě před premiérovým výrokem. Fio
  (ranní přehled 1. 8. 2022) pokles spojuje s možnou mimořádnou daní; Moneta 28. 7. při výsledcích předpokládala
  zdanění i finančního sektoru. Dohledáno až podle pohybu cen → **netestovat**, jen přiznat v textu. Závěr o bankách
  formulovat „po testovaných zprávách se pokles neprokázal“.
- **4. 10. 2022 (E1, t = −3):** kladný AR KB (+5,7 %) souvisí s návrhem dividendy 55,50 Kč, který KB zveřejnila 3. 10. 2022
  v 18:00, tedy po uzávěrce PSE (kb.cz; Fio 4. 10. 2022) → zkresluje [−5, +5] a [−5, −1] u KB, bank a LS.
- **E2 [0] obsahuje obě protichůdné zprávy** (večer 18. 10. daň i za rok 2022, 19. 10. v 16:07
  obrat vlády) → je to **reakce na celý den**, ne na samotnou zprávu koalice. Proto `zkresleno`
  a `podporuje_H1 = FALSE`, i když je záporný AR ČEZ významný.
- **E2b:** změna očekávání ohledně konečné podoby a časové působnosti daně, **ne důkaz reakce
  na odstranění retroaktivity**.
- **E3 (4. 11. 2022):** KB i Erste ten den zveřejnily výsledky za 3Q (Erste v 7:30 se zvýšeným
  výhledem) → okna bank jsou zkreslená. Testy H1 a H3 se pro banky u E3 počítají, protože byly
  v plánu, ale **neinterpretují se jako podpora hypotéz**; bez zkreslení je jen ČEZ (výsledky
  až 10. 11.). H2 se u E3 netestuje.

**E0 – zdroje a poznámky** (datováno z médií, ne z dat; v textu to výslovně uvést):
- 27. 6. 2022: ČEZ −10,91 % na 1 045 Kč, „největší jednodenní ztráta za více než dva roky“
  (ČT24); Echo24 (4. 7. 2022) přisuzuje propad nedělním vyjádřením stran o sektorové dani. „Anketou“ je nazývá jen Echo24, ČT24 píše „podle zjištění ČT“ → v práci „červnová vyjádření koaličních stran“ (31. 12. 2026).
  **Confounding:** ve středu 22. 6. večer Fialův televizní projev o možném rozdělení ČEZ
  (23. 6. ČEZ −1,7 %); 28. 6. valná hromada ČEZ (dividenda 48 Kč místo 44 Kč) a večer Stanjura
  „připraven o dani debatovat“ (Bloomberg Tax). Okno [0] a [0, +1] interpretovat opatrně.
  **Obhajoba:** premiér 28. 6. sektorovou daň odmítl, ale zpráva vyšla až po závěrečné aukci (ČTK 16:28, Fio 16:42)
  a ČEZ rostl už ráno (Fio 9:37 +3,16 %, 10:30 +4,7 %) → úterní růst jí vysvětlit nejde a do okna [0, +1] nepatří.
- 1. 7. 2022: **ex-dividend den ČEZ (48 Kč)** → pokles je z části technický. Používat upravené
  ceny (adjusted close) a ověřit, že je dividenda v datech správně zohledněna.
- 1. 8. 2022: ČEZ v 16:00 −7 % (Novinky, ČTK); analytici přisuzují propad zprávám o speciální dani. Novinkou 30. 7. byla
  **shoda koalice**; dočasnou sektorovou daň připustil premiér už 2. 7. 2022 (ČT24) → nepsat „už i premiér zvažoval“.
- E0a a E0b se týkají hlavně energetiky → u bank v těchto dnech nečekáme významnou reakci. Banky
  jsou ale **jen nedokonalá kontrola**, hlavně u E0b: o zdanění bank se mluvilo už v červenci
  a Fio (1. 8. 2022) připouští dopad i na banky.
- **E0c = milníky konkretizace návrhu**, ne „první zmínka“ o zdanění bank.
- Květen 2022 (18.–20. 5.): spekulace o rozdělení / zestátnění ČEZ – prostý cenový výnos +8,00 % dne 18. 5.,
  souhrnně +13,01 % za 18.–20. 5. (1 038 → 1 173 Kč), následná korekce 23.–24. 5. (−4,77 % a −3,40 %) → mimo
  odhadovací okno (končí 29. 4. 2022), v textu zmínit jako kontext.
- **Pravidlo proti data-miningu:** další data událostí nepřidávat podle toho, kde jsou
  v datech největší propady. Každá událost musí mít doložený zdroj (zprávu) nezávisle na datech.

### Souběžné vlivy (uvést v omezeních, krátká okna je z velké části odfiltrují)
- Květen 2022: debata o zestátnění / rozdělení ČEZ (prudký růst 18.–20. 5. o +13,0 % a následná korekce 23.–24. 5.)
- Zastropování cen energií, odvod z nadměrných tržeb (ČEZ), nařízení EU 2022/1854 (říjen 2022)
- Ceny energií, sazby ČNB, windfall daně v jiných zemích EU
- **Metodická omezení:** blokový bootstrap, který by zachoval závislost a shlukování volatility
  v SQ testu, neděláme; rozptyl ex post i ex ante je aproximativní (malý počet dní, ARCH);
  nejistotu odhadu parametrů GARCH testy nezahrnují (bootstrap parametrů neděláme) → p-hodnoty
  GARCH jsou podmíněné odhadnutými parametry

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
  robustnost „E0b s EXSA.DE jako trhem“ už není potřeba.
  Yahoo ^STOXX se stahuje jen pro srovnání (`kontrola_stoxx_investing_vs_yahoo.csv`):
  508 společných dní, shoda na 0,005 bodu kromě 28. 4. 2022 (0,01 bodu) a 19. 5. 2022
  (Investing 427,99 vs. Yahoo 427,68, 0,07 %; mimo odhadovací okno i okna událostí).
  Investing.com má navíc 24. 12. 2021, 31. 12. 2021 a 15. 4. 2022 (poslední dva výplň O = H = L = C) –
  nejsou to obchodní dny PSE, při zarovnání na kalendář PSE vypadnou.
- **Pravděpodobně zastaralé hodnoty STOXX:** 5. 2. 2021 a 15. 3. 2021 má STOXX (Investing.com
  i Yahoo) stejnou hodnotu jako předchozí den. Nulová změna indexu 600 akcií je podezřelá, ale
  chyba poskytovatele není prokázaná. **Hlavní varianta (`STOXX`) používá původní hodnoty indexu**
  (nulový výnos a další den dvoudenní). Alternativa `STOXX_EXSA` je nahrazuje výnosem ETF
  **EXSA.DE** (korelace denních výnosů 0,994, β = 0,97, R² = 0,988, sd rozdílu 0,11 p. b.).
  Označení dní: `stoxx_problem`, `stoxx_pozn` ve `data/clean/vynosy.csv`. Oba dny jsou jen
  v okně „rok 2021“ (robustnost) → hlavní výsledky se nemění. V textu uvést v popisu dat.
- **Oprava dividend** (`02_cisteni.R`, krok 0; přehled `kontrola_dividendy_oprava.csv`):
  - *Dividendy v EUR:* u `ERBAG.PR` a `VIG.PR` Yahoo upravuje cenu v CZK dividendou v EUR
    (např. 1,60 místo ~39,5 Kč) → přepočet posledním kurzem `EURCZK=X` před ex-dnem
    (`datum_kurzu < ex_den`), hledaným v celé kurzové řadě, ne na kalendáři PSE.
    **Pozor:** Yahoo má v období letního času kurzy datované o den dřív (neděle–čtvrtek místo
    pondělí–pátek, půlnoc v Londýně = 23:00 UTC); `02_cisteni.R` data posouvá, surová nemění.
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
`R_it = α_i + β_i·R_mt + ε_it`. Psát **„tržní model“**, ne CAPM: je to statistický model bez
bezrizikové sazby a bez omezení α = 0 (nejčastější volba v literatuře, viz Kiss 2025; použili ho
i De Vito a kol. 2023).
- **Trh, hlavní varianta:** STOXX Europe 600 (Investing.com, viz Data a výnosy).
- **Robustnost:** PX (ukázat, že abnormální výnosy podhodnocuje), ETF STOXX Europe 600 Banks
  (`EXV1.DE`) jako sektorový benchmark pro banky.
- **Nesynchronní obchodování:** STOXX končí v 17:30, na PSE se závěrečný kurz stanoví
  v aukci do cca 16:15 → v robustnosti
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
- ADF: soulad s předpokladem, že log ceny jsou I(1) a výnosy stacionární
- autokorelace: Durbin-Watson, Ljung-Box
- heteroskedasticita: Breusch-Pagan / White
- ARCH LM test
- normalita: Jarque-Bera
Výsledek (nenormalita, ARCH) = zdůvodnění neparametrického testu a GARCH robustnosti.

**Výsledky (`03_model_diag.R`, okno 4. 5. 2021 – 29. 4. 2022, 250 dní, trh STOXX 600):**
- β: ČEZ 0,43 · KB 1,01 · Moneta 0,24 · banky 0,62 · LS −0,19 · Erste 1,25 · VIG 0,47 ·
  TABAK 0,19; R² jen 0,02–0,29 (STOXX vysvětluje málo, část i nesynchronní obchodování).
- **α ČEZ = 0,23 % denně (p = 0,003)**: ČEZ v okně silně rostl (ceny energií). Tržní model
  tak v oknech událostí očekává kladný drift (~2,5 % za 11 dní okna [−5, +5]). **Není to
  automaticky zkreslení**, ale riziko, že model protahuje historický růst ČEZ do období, kde už
  nemusel pokračovat; pak by AR ČEZ vycházely příliš záporné. Řešení: interpretace na krátkých
  oknech (sekce 5) a tržní model s nulovou α v robustnosti (sekce 8, závěry beze změny).
- ADF: u log cen jednotkový kořen nezamítáme, u výnosů zamítáme (p ≤ 0,01) → výsledky jsou
  v souladu s předpokladem, že logaritmické ceny jsou I(1) a výnosy stacionární.
- JB zamítá normalitu u všech 8 řad; ARCH LM (5) zamítá u 7 z 8 (ne Moneta);
  BP 6/8, White 7/8 → heteroskedasticita. → SQ test a GARCH robustnost jsou opodstatněné.
- Autokorelace (DW) u ČEZ, KB, Monety a bank ne; zamítá u TABAK (ρ₁ = −0,25), Erste (−0,18),
  VIG (−0,13) a u LS (+0,18, kladná). Zápornou autokorelaci u Erste, VIG a TABAK popisujeme
  jako „**možné vysvětlení: zpožděné obchodování nebo bid-ask bounce**“, ne jako prokázanou
  příčinu: přidání R_m,t−1 ji neodstraní (Erste −0,18 → −0,17, VIG −0,13 → −0,14, TABAK
  −0,25 → −0,26) a zpožděná β není na 5 % významná (p = 0,62; 0,07; 0,35). Dimsonova úprava
  je v robustnosti jako kontrola.

### 5. Abnormální výnosy
- `AR_it = R_it − (α̂_i + β̂_i·R_mt)`, `CAR` pro okna [0], [0, +1], [−1, 0], [−1, +1], [−5, +5];
  kontrola úniku informací [−5, −1].
- **Hlavní výsledky interpretujeme na krátkých oknech [0], [0, +1], [−1, +1].** Okno [−5, +5]
  je doplňkové a vždy u něj uvádíme vliv α (α̂ · počet dní okna): u ČEZ asi **2,5 p. b.**,
  zatímco v [0] jen 0,23, v [0, +1] 0,46 a v [−1, +1] 0,70 p. b. Sloupce `vliv_alfa`
  a `CAR_bez_alfa` v `output/tables/car_okna.csv`.
- Graf CAR kolem každé události: pracovní grafy z `04_ar_car.R` zahrnují ČEZ, portfolio bank i placebo (VIG),
  finální graf do práce `final_graf1_car.pdf` (`07_vystupy.R`) zobrazuje pro přehlednost ČEZ a portfolio bank
  (VIG je v kontrolní rodině / příloze). CAR je **kumulovaný od t = −5** (ne od 0), u E1 je vyznačen únik
  (t = −1) i oznámení (t = 0). Obojí uvádí popisek osy a graf sám, do poznámky se to neopakuje (31. 12. 2026).
- AR a CAR jsou logaritmické. Procentní změna ceny je `exp(AR) − 1`: E0a [0] −12,0 % log = −11,3 %,
  E0b −7,5 = −7,2 %, E1 −6,1 = −5,9 %, E1 [0, +1] −10,7 = −10,2 %. V textu říct, co se uvádí.

**Výsledky (`04_ar_car.R`, CAR v %; významnost viz sekce 7):**

| Událost | ČEZ [0] | ČEZ [0, +1] | ČEZ [−1, +1] | Banky [0] | Banky [0, +1] | Banky [−1, +1] | LS [0] |
|---|---|---|---|---|---|---|---|
| E0a | −12,0 | −8,0 | −8,1 | +0,5 | +3,7 | +2,7 | −12,5 |
| E0b | −7,5 | −7,5 | −8,1 | −0,6 | −0,3 | −3,4 | −6,8 |
| E1 | −6,1 | −10,7 | −5,2 | +0,7 | −0,1 | −0,9 | −6,8 |
| E2 | −4,3 | +1,0 | +2,7 | −2,6 | −0,8 | +2,4 | −1,7 |
| E2b (+) | +3,3 | +3,9 | +2,3 | +0,2 | +0,4 | −0,8 | +3,1 |
| E3 (banky zkreslené) | −0,5 | −1,9 | −2,5 | +0,3 | +1,5 | +1,4 | −0,7 |

- Hodnoty v textu zaokrouhlovat přímo z nezaokrouhlených CSV (`car_okna.csv`), ne z `car_prehled.csv`
  (dvojí zaokrouhlení).
- Okna [−5, +5] se překrývají u E1/E2 (3 společné dny), E2/E2b (6), E2b/E3 (5), E0b/E0c1
  a E0c1/E0c2 (4) a E4a/E4b (10, navíc 2 dny i v [−1, +1])
  → další důvod pro krátká okna (`car_prekryv_oken.csv`).
- Denní výnosy ČEZ 27. 6. (−10,9 %) a 1. 8. 2022 (−7,0 %) odpovídají zprávám v médiích.

### 6. Testy (na úrovni firmy / portfolia)
1. **Parametrický t-test** AR a CAR se směrodatnou odchylkou reziduí z odhadovacího okna
   **včetně korekce na chybu predikce** (MacKinlay 1997):
   `Var(AR) = σ²·(1 + 1/L + (R_m,τ − R̄_m)² / Σ(R_m,t − R̄_m)²)`.
2. **Ekvivalentní kontrola: dummy-variable regrese** (citace viz Literatura): tržní model odhadnutý
   na odhadovacím okně + dnech události s dummy pro každý den události; koeficient dummy = AR,
   jeho t-statistika = test AR. CAR = součet dummy → F-test (`car::linearHypothesis`).
   Výhoda: H2 a H3 jako F-testy lineárních restrikcí (navazuje na F-test z kurzu).
   **POZOR:** u dummy pro jediný den nepoužívat HC/HAC robustní chyby (reziduum v tom dni je
   nulové → odhad rozptylu je degenerovaný). Klasické OLS chyby.
3. **Neparametricky – SQ test** (Gelbach, Helland & Klick 2013): porovnat AR (resp. CAR)
   s rozdělením reziduí (resp. klouzavých součtů stejné délky) z odhadovacího okna.
   Navržen přesně pro jednu firmu a jednu událost, nepředpokládá normalitu. p-hodnota
   s korekcí +1; kritické hodnoty jsou přímo pořadové statistiky reziduí (ne `quantile()`),
   takže si s p-hodnotou nemohou odporovat (skript to kontroluje u všech řádků).
   **Uvádí se bez Holmovy korekce, jako kontrola rozdělení:** nejmenší dosažitelné oboustranné
   p je 2/251 = 0,008 (250 reziduí + samotná událost), krát 40 testů = 0,32 → po korekci by
   nezamítl nikdy, ani u největšího propadu.
4. **Pořadový test podle Corrada s Wilcoxonovou kalibrací** – **samostatně se nevykazuje**
   (jen sloupce v `testy_car.csv`). Normální aproximace pro 1 firmu a 1 den oboustranně nikdy
   nezamítne (|z| ≤ 1,73), proto přesné rozdělení součtu pořadí; v [0] je pak totožný se SQ
   testem, nejde o nezávislé potvrzení.
5. **Volitelně** přes balíček `EventStudy`: BMP, Kolari–Pynnönen (napříč firmami) jen jako
   doplněk; s 3 firmami a ~3 událostmi mají nízkou sílu.

### 6b. Hierarchie inference
1. **Rozhodující:** tržní model s **GARCH(1,1) a Studentovými inovacemi**, informace do dne před
   oknem (u LS s AR(1)), [0] analyticky, [0, +1] simulací, Holm v rodině. Podpora hypotézy = p po
   Holmovi < 0,05, správný směr a nezkreslené okno. Tabulka **`zavery_hypotez.csv`**.
2. **Plánovaná specifikace a ekonomická velikost:** klasický tržní model (OLS, skript 05). Uvádět
   vždy vedle GARCH; z něj jsou velikosti AR/CAR v textu a v mld. Kč.
3. **Kontroly:** SQ test (rozdělení), volatilita ex ante a ex post, ostatní varianty robustnosti.

**Přiznat v textu:**
- GARCH byl na rozhodující úroveň povýšen **až po diagnostice a placebo analýze** (hlavní t-test
  v roce 2022 zamítá mimo okna událostí častěji než v 5 % dnů), ne předem.
- Holm v rámci jednoho modelu **nechrání před výběrem mezi modely** → vždy ukázat všechny varianty.
- GARCH není ve všem nejlepší: u bank a LS v roce 2022 sám zamítá častěji než v 5 % (sekce 8) a má
  malou sílu (viz níže). Volatilita ex ante má v placebo dnech četnost slučitelnou s 5 % u všech řad,
  ale je odhadnutá z málo dní (u E0a jen 13).
- CAR_OLS a CAR_GARCH se mírně liší (GARCH má vlastní α a β, E0a [0] −12,0 vs. −11,9 %) →
  v tabulkách jsou odlišené názvem sloupce, v textu říct, který se uvádí.

### 7. Testy hypotéz
**Rodiny testů** (v textu práce „skupiny testů“, 31. 12. 2026; v `00_nastaveni.R`; v každé zvlášť Holmova korekce t-testů, resp. F-testů):
- **H1 (40 testů):** ČEZ, KB, Moneta a portfolio bank × E1, E2, E3; ČEZ navíc E0a a E0b; banky
  (KB, Moneta, portfolio) navíc E0c1 a E0c2; okna [0] a [0, +1].
- **H2 (4 testy):** LS × E1, E2 × [0] a [0, +1].
- **H3 (16 testů):** F-testy E2 = E1 a E2 = E3 pro ČEZ, KB, Monetu a portfolio bank × [0] a [0, +1].
- **Kontrolní (40 testů, čekáme nevýznamnost):** banky u E0a a E0b (zprávy hlavně o energetice,
  u E0b jen nedokonalá kontrola) a placebo firmy VIG, TABAK u všech událostí z rodiny H1 (`testy_kontrolni.csv`). Holm tu
  očekávání nahrává → vždy uvést i počet významných bez korekce (náhodou čekáme asi 2).
- Ostatní (E2b, E4, ČEZ u E0c, Erste, okna [−1, +1] a [−5, +5]) je doplňkové, bez korekce.

**Původ plánu:** hypotézy a kombinace firem a událostí pro H1–H3 byly zaznamenány v repozitáři
**před výpočtem AR**: commit `071294331aeec215726cf380723d28f43e312e47` (11. 12. 2026, 18:11),
CLAUDE.md, sekce 7; skript 04 vznikl až 12. 12. 2026. V textu přesně rozlišit, co v plánu **nebylo**:
- plán uváděl okna [0], [0, +1], [−1, +1] a [−5, +5]; zúžení rodin na [0] a [0, +1] a Holmova
  korekce přibyly až po prvních výsledcích,
- H2 testujeme hlavně **oboustranně**, plán měl jednostrannou alternativu γ < 0 (oboustranný test
  je přísnější; jednostranné p po Holmovi je jako kontrola ve sloupci `p_t_jedn_holm`),
- E4a se později posunula na 25. 11. (není v žádné rodině), E2b byla přidána 12. 12.,
- 12. 12. 2026 až po výsledcích přibylo: GARCH jako rozhodující inference, okno [−1, 0], informace
  do t = −2 a výklad okna [−1, +1] u E1 jako sekvence únik + oznámení (okno samo v plánu bylo),
- plán nebyl „naslepo“: propady ČEZ 27. 6. (−10,9 %) a 1. 8. 2022 (−7 %) byly z médií známé
  a v CLAUDE.md už uvedené. Nejde tedy o předregistraci v přísném smyslu.

**Citlivost na vymezení rodiny H1** (`testy_h1_holm_citlivost.csv`): (a) všechna čtyři plánovaná okna
(80 testů), (b) dodatečná rodina o 12 testech (ČEZ × E0a, E0b, E1, E2 a portfolio bank × E1, E2).
Které testy v [0] a [0, +1] jsou po Holmovi významné, je ve všech variantách stejné.

**Sloupce závěru:** rozhodující je `podporuje_hypotezu` v `zavery_hypotez.csv` (GARCH-t).
V tabulkách `testy_h*.csv` jde o klasický tržní model: `vyznamne_OLS` = t-test po Holmově korekci
(mimo rodiny bez korekce) i SQ test bez korekce pod 5 %; `smer_souhlasi` = znaménko CAR odpovídá
očekávání; `podporuje_H1_OLS` = významné + správný směr + nezkreslené okno (jen v rodině H1).

- **H1:** AR/CAR dotčených akcií, t-test + SQ test.
- **H2:** long-short portfolio `R_CEZ − R_banky`: dummy regrese, oboustranný test γ = 0 pro E1, E2
  (kontrola: jednostranně γ < 0; ne E3: banky zkreslené výsledky za 3Q).
  **Omezení:** LS je rozdíl logaritmických výnosů, ne výnos obchodovatelné strategie, a z rozdílu
  nelze přímo vyvodit kauzální příčinu (ČEZ a banky se liší i jinak než daňovou zátěží).
- **H3 (znění hypotézy beze změny, všechny kontrasty exploratorní):** v dummy regresi F-testy `γ_E2 = γ_E1` a `γ_E2 = γ_E3`,
  obě srovnání u všech čtyř řad (ČEZ, KB, Moneta, portfolio bank) v [0] a [0, +1]. Zamítnutí rovnosti
  H3 podporuje jen tehdy, když je CAR_E2 zápornější a obě strany kontrastu jsou nezkreslené
  (`zkresleno_srovnani` = E2 nebo protistrana). E2 je **jediná neoficiální událost** v plánu H3
  a její okno obsahuje i obrat vlády → zkreslené jsou všechny kontrasty, `podporuje_H3` je vždy FALSE.
- Průřezová regrese CAR na daňovou zátěž (jako De Vito a kol. 2023) **není proveditelná**
  se 3 firmami → zmínit jako omezení a místo toho porovnat CAR s orientační daňovou zátěží
  (podíl ČEZ na výběru daně) slovně / v tabulce.

**Výsledky klasického tržního modelu (`05_testy.R`, oboustranné p-hodnoty; tabulky `testy_*.csv`).
Rozhodující závěry podle GARCH jsou v sekci 8b:**
- **Volatilita:** AR ČEZ mají červen–prosinec 2022 mimo okna událostí σ = 1,99 % vs. 1,22 %
  v odhadovacím okně (**poměr 1,63**; F-test shody rozptylů jen orientačně). Hlavní t-test by
  označil za významné 14 % dnů mimo okna událostí (nominálně 5 %; část těchto dnů ale obsahuje
  zprávy o dani a energiích, sekce 8). Proto dvě kontroly:
  - `p_t_vol` = **ex post** (všechny dny od června 2022 mimo okna, i po události; aproximativní
    kontrola citlivosti),
  - `p_t_vol_ex_ante` a `p_SQ_ex_ante` = jen dny **před** událostí (E0a 13 dní → nespolehlivé,
    E0b a E0c 25, E1–E3 48). `ex_ante_spolehlive` (aspoň 20 dní) se týká jen odhadu volatility;
    zda může zamítnout SQ test, říká `SQ_ex_ante_muze_zamitnout` (`min_p_SQ_ex_ante` = 2/(n + 1)
    < 0,05, tj. n ≥ 40): u E0a, E0b a E0c nemůže, u E1–E3 ano.
- **Pro psaní – shrnutí H1:** v hlavní specifikaci podporuje H1 **pět výsledků**, všechny u ČEZ: E0a [0],
  E0b [0] a [0, +1], E1 [0] a [0, +1]. Nejpřísnější kombinaci (volatilita ex ante, Holm, aspoň 20 dní)
  **projde jen E0b [0]** (p = 0,033). S GARCH (sekce 8) zůstává jen
  E0a [0] a E1 není po Holmovi významná v žádné variantě.
- **H1, ČEZ:** po Holmově korekci významné v [0] E0a, E0b, E1 (p < 0,001) a E2 (0,018) a v [0, +1]
  E0a, E0b, E1 (p < 0,001). **Nezkreslená podpora H1:** E0a [0], E0b [0] a [0, +1], E1 [0]
  a [0, +1]. E3 nevýznamné (−0,5 %, −1,9 %) → uvést v hlavním textu.
  - Volatilita ex ante **bez korekce:** E0b (0,001; 0,012) a E1 (0,010; 0,002) drží, E2 [0] ne (0,064).
  - Volatilita ex ante **i Holm (40 testů):** spolehlivě jen E0b [0] (0,033), E0b [0, +1] ne (0,41);
    E1 [0, +1] těsně ne (0,063), E1 [0] ne (0,37). E0a vychází v obou oknech ([0] 0,00004,
    [0, +1] 0,041), ale odhad volatility je jen z 13 dní → nespolehlivé.
- **H1, banky: formulovat opatrně.** Po Holmovi **nic významného** u žádné banky ani portfolia.
  Nejblíž je E2 [0]: Moneta −2,4 % (p = 0,016, po korekci 0,53), portfolio −2,6 % (0,017 → 0,55);
  okno navíc obsahuje obě protichůdné zprávy. Psát „pro banky jsme záporný efekt neprokázali“,
  ne „daň na banky neměla vliv“.
- **E1, kumulovaná reakce ČEZ včetně úniku [−1, +1]:** −5,2 %, p = 0,016 (bez korekce), ex post 0,14,
  ex ante 0,19, GARCH s informacemi do t = −2 0,15; v [−1, 0] jen −0,6 %.
- **H2:** E1 ano v obou oknech (LS −6,8 % a −10,6 %, Holm p < 0,001; ex ante po korekci 0,036
  a 0,024; SQ ex ante 0,08 a 0,13), E2 ne (−1,7 % a +1,8 %, po korekci 0,37).
  Jednostranně podle plánu (`p_t_jedn_holm`) totéž: E1 p < 0,001, E2 0,19 a 0,84.
- **H3: nepotvrzena (exploratorní).** Po Holmovi jsou významné dva rozdíly ze 16:
  - ČEZ E2 vs. E1 v [0, +1] (p < 0,001): **opačný směr**, silnější byla oficiální E1;
  - Moneta E2 vs. E3 v [0] (0,041): směr podle H3, ale E3 zkreslují výsledky KB a Erste (Moneta
    ten den +1,9 %) a s vyšší volatilitou nevychází (0,38) → nepočítáme jako podporu, v textu uvést.
  - **Samostatný vliv oficiálnosti zprávy z dat nelze identifikovat** (události se liší i obsahem,
    překvapením a souběžnými zprávami).
- **E2b:** ČEZ +3,3 %, t-test p = 0,008, SQ 0,056, ex ante 0,15 → jen slabý exploratorní náznak.
- **Kontrolní rodina:** bez korekce významné 3 ze 40 testů (náhodou čekáme 2), po Holmovi 1:
  **Moneta u E0a v [0, +1] +6,1 %** (p = 0,001; portfolio bank +3,7 %, po korekci 0,62). Převážná část
  kladného CAR Monety vznikla až následující obchodní den; v den události byl AR +0,30 % a nevýznamný.
  Jedním z možných vysvětlení jsou spekulace o změně akcionářské struktury (Fio 29. 6. 2022: +6,08 %
  „bez nových fundamentálních zpráv“; Fio 24. 6. 2022: Petrus Advisers prodává část podílu J&T
  Finance). Do `soubezne_zpravy` nezapisovat, konkrétní zpráva z 28. 6. doložená není. Placebo
  VIG a TABAK po Holmovi nikde.

### 8. Robustnost
- jiný index (PX, sektorový ETF), jiná délka odhadovacího okna (120 dní, rok 2021)
- Dimsonova úprava pro nesynchronní obchodování
- **tržní model s nulovou α** (`R_it = β_i·R_mt + ε_it`, regrese bez konstanty): odstraní vliv
  kladné α ČEZ z odhadovacího okna
- **jen příloha:** tržně očištěný model (`AR = R − R_m`, tj. α = 0, β = 1) – u ČEZ nevhodný,
  protože β = 0,43 (β = 1 by přeceňovala vliv trhu); v textu jen zmínit s odkazem na přílohu
- tržní model s **GARCH(1,1)** chybami (`rugarch`), protože diagnostika ukáže ARCH efekty;
  testová statistika s **předpovědí podmíněného rozptylu dostupnou před událostí** (jen data do
  dne před oknem události). U **LS** navíc **AR(1) složka** ve střední hodnotě
- **placebo firmy** (VIG, doplňkově Philip Morris ČR) ve dnech událostí a **placebo dny** (podíl
  „významných“ výsledků by měl být ~5 %), zvlášť z odhadovacího okna a z června–prosince 2022
  (mimo okna událostí jen 69 dní), protože se liší volatilita. Místo 100 náhodných dní se berou
  **všechny** dostupné dny (nezávisí na losování); v odhadovacím okně se testovaný den z odhadu vynechá
- alternativní řada `STOXX_EXSA` v okně „rok 2021“ (dvě zastaralé hodnoty indexu)
- **Nedělat:** blokový bootstrap (uvést v omezeních), SQ test s kvantily z celého
  června–prosince 2022

**Jak je udělaný GARCH (`06_robustnost.R`):**
- Parametry jen z odhadovacího okna, rozptyl se pak den po dni aktualizuje ruční rekurzí
  `h_t = ω + a·ε²_{t−1} + b·h_{t−1}` (kontrola proti `rugarch`) až do posledního dne, jehož informace
  smíme použít, a odtud se předpovídá. Studentovo t-rozdělení: nižší BIC u 6 z 8 řad (ne Erste a
  TABAK), vybráno jen z odhadovacího okna, ne podle výsledků testů.
- **p-hodnoty:** analyticky jen u jednodenní předpovědi z předchozího dne ([0], informace do t = −1),
  kde je rozdělení známé. Jinde (víc dní, starší informace) je rozptyl každého dalšího dne sám náhodný
  a CAR nemá t-rozdělení → **simulace**: 500 000 trajektorií, pevný seed 20221007, pevné odhadnuté
  parametry, v každém simulovaném dni se rozptyl aktualizuje podle simulované inovace, u LS
  i s AR(1). Monte Carlo chyba je ve sloupci `p_mc_se` (přibližně do 0,0007; u E1 [0, +1] 0,0003)
  a platí **jen pro původní p**. Pro p po Holmovi se neuvádí: je to kumulativní maximum a jeho
  nejistota může pocházet z jiného testu v rodině.
  Kontrola simulace proti analytickému vzorci: `robustnost_garch_kontrola_simulace.csv`.
- **Aproximace a omezení:** nejistota α a β vstupuje členem s `vcov` z OLS; nejistotu parametrů
  rozptylu GARCH nezahrnujeme (bez bootstrapu) → p-hodnoty jsou spíš o něco menší, než by měly být.
- **Víc lokálních maxim věrohodnosti:** čtyři pevné starty (`garch_starty`), bere se nejvyšší
  věrohodnost. **Snižuje to riziko lokálního maxima, globální optimum nezaručuje.** V
  `robustnost_garch_odhad.csv` je počet konvergujících startů (všude 4 ze 4), kolik jich došlo
  do maxima, rozdíl věrohodností a `condH`. U ČEZ a LS došly do maxima všechny, u KB, Monety a bank
  jen 2 ze 4 (rozdíl logaritmu věrohodnosti 0,7–1,9).
- **KB, Moneta, banky: b ≈ 0.** Omezený **ARCH(1)** (`robustnost_arch1.csv`) má stejnou věrohodnost,
  nižší BIC, běžný `condH` a p-hodnoty se liší nejvýš o 0,002 → hranice parametru výsledky neovlivňuje.
- **LS má vždy AR(1)-GARCH**, i v placebo dnech; bez AR(1) jen pro srovnání. Do textu: „U LS byla kvůli
  kladné autokorelaci reziduí původního modelu (ρ₁ ≈ 0,18) zahrnuta AR(1) složka; v modelu GARCH-t činí
  její odhad 0,103 (p = 0,107).“ (0,18 patří i AR(1) modelu s konstantním rozptylem, ne GARCH-t.)
- Varianty: informace do t = −6, do t = −2 (jen E1, exploratorní), průběžně přeodhadnuté parametry
  rozptylu, normální rozdělení. **Uvádět všechny**, ne jen tu příznivou.
- H3 se v robustnosti nepočítá (exploratorní, všechny kontrasty zkreslené).

**Výsledky (`robustnost_*.csv`, graf `robustnost_cez.png`; p po Holmovi v každé variantě zvlášť):**
- **Velikost efektů je stabilní, významnost závisí na modelu volatility.** Nulová α, PX, okno 120 dní,
  rok 2021 (i `STOXX_EXSA`), Dimson i příloha β = 1: pokaždé stejných pět výsledků podporujících H1
  (ČEZ E0a [0], E0b a E1 v [0] i [0, +1]). Všechny ale předpokládají konstantní rozptyl.
- **ČEZ po variantách volatility** (p po Holmovi; v závorce bez korekce):

| Varianta | E0a [0] | E0b [0] | E0b [0, +1] | E1 [0] | E1 [0, +1] |
|---|---|---|---|---|---|
| Tržní model, konstantní rozptyl (plán) | < 0,001 | < 0,001 | < 0,001 | < 0,001 | < 0,001 |
| Volatilita ex ante (05) | nespolehlivé (13 dní) | 0,033 | 0,41 | 0,37 | 0,063 |
| **GARCH-t, do dne před oknem (rozhodující)** | **0,001** | **0,275** (0,007) | **0,999** (0,028) | **1,000** (0,103) | **1,000** (0,051) |
| GARCH-t, do t = −6 | 0,022 | 0,10 | 0,28 | 0,48 | 0,28 |
| GARCH-t, průběžný odhad | 0,009 | 0,68 | 1,00 | 1,00 | 1,00 |
| GARCH normální, do dne před oknem | < 0,001 | 0,009 | 0,59 | 1,00 | 1,00 |
| GARCH normální, do t = −6 | 0,001 | 0,016 | 0,12 | 0,20 | 0,11 |

- **E0a [0]** (−12 %): významné ve všech variantách (u volatility ex ante jen s odhadem z 13 dní).
  Platí dál výhrada k souběžným zprávám kolem 27. 6. (sekce Události).
- **E0b [0]** (−7,5 %): bez korekce významné všude, po Holmovi jen s konstantním rozptylem,
  volatilitou ex ante a normálními inovacemi, ne s GARCH-t.
- **E1:** po Holmovi nevýznamné v žádné variantě GARCH. Únik 6. 10. (AR +5,5 %) zvedl předpověď
  volatility ČEZ z asi 2,3 % (předpověď z 5. 10.) na 3,9 % denně (z 6. 10.). S volatilitou známou před
  únikem (t = −2, exploratorně) vychází bez korekce [0] 0,022 a [0, +1] 0,011. U [0, +1] v
  rozhodující variantě je p = 0,051 (dřívější analytická aproximace dávala 0,0501) → psát
  „těsně nad 5 % i bez korekce“, ne „významné“. Psát „reakce na E1 je velká, ale její
  významnost závisí na předpokladu o volatilitě“, ne „E1 byla prokázána“.
- **H2 (LS u E1):** významné s konstantním rozptylem (i s AR(1)), s volatilitou ex ante a s GARCH do
  t = −6 (0,010), **ne v rozhodující variantě** (0,37 a 0,34; bez korekce 0,12 a 0,085) ani
  v průběžném odhadu (0,42). Důvod je stejný: únik 6. 10.
- **Banky:** po Holmovi nic v žádné variantě (nejblíž portfolio u E2 [0] v okně 2021 (0,08) a KB u E3 [0]
  proti PX (0,07), obojí ve zkreslených oknech).
- **PX jako trh:** AR ČEZ menší (E0a −9,8 místo −12,0; E0b −5,6 místo −7,5; E2 −2,3 místo −4,3 %;
  E1 téměř stejné) a naopak uměle kladné AR bank ve dnech propadu ČEZ (KB u E0a [0] +4,8 %, v kontrolní
  rodině po Holmovi 4 zamítnutí místo 1) → potvrzuje, proč PX není hlavní trh.
- **Bankovní ETF** se počítá jen pro banky a Erste: rodina H1 má 30 testů místo 40 a kontrolní 12 →
  p po Holmovi nejsou s ostatními variantami přímo srovnatelné.
- **Dimson:** zpožděná β není nikde na 5 % významná, závěry beze změny.
- **Měna** (`robustnost_mena.csv`): se STOXX v CZK i se STOXX + kurzovým faktorem se CAR ČEZ [0]
  u E0a, E0b, E1 a E2 změní přibližně do 0,06 p. b. (E3 o 0,23, dál nevýznamné); kurzový faktor není
  významný (p = 0,45) → závěry nezávisí na měně indexu.
- Kontrolní rodina s GARCH: bez korekce 2–3 ze 40, po Holmovi 0 (s normálním rozdělením do dne
  před oknem 1).
- V grafu `robustnost_cez.png` jsou úsečky jen orientační (±1,96 směrodatné chyby); E0a u volatility
  ex ante má zvláštní značku (odhad jen z 13 dní).

**Placebo dny = „dny mimo vybraná okna událostí“** (`robustnost_placebo_*.csv`; podíl zamítnutí na 5 %):
- V odhadovacím okně (249 začátků jednodenního okna; první den chybí, protože GARCH potřebuje
  den předtím) jsou četnosti všech metod slučitelné s nominální hladinou (3–7 %).
- Červen–prosinec 2022, jednodenní okno, 69 dní (zamítnutí v %, v závorce 95% binomický interval):

| Řada | t-test (plán) | SQ test | GARCH-t (rozhodující) |
|---|---|---|---|
| ČEZ | 14,5 (7,2–25,0) | 11,6 (5,1–21,6) | 7,2 (2,4–16,1) |
| Portfolio bank | 8,7 (3,3–18,0) | 8,7 (3,3–18,0) | 11,6 (5,1–21,6) |
| LS | 14,5 (7,2–25,0) | 11,6 (5,1–21,6) | 11,6 (5,1–21,6) |

  Četnost slučitelnou s nominální hladinou má GARCH-t u ČEZ, **ne u portfolia bank, Monety (13,0 %)
  a LS** – tam je vyšší než 5 % (u portfolia bank dokonce vyšší než OLS 8,7 %). Nevýznamné výsledky bank a H2
  to nezpochybňuje (banky nevycházejí ani v OLS, SQ či ex ante), ale případnou významnost by bylo třeba brát
  s rezervou. **Ekonometrický důvod (pro diskusi i obhajobu):** u bank a portfolia bank vychází b ≈ 0
  (bezpaměťový ARCH(1)), takže po jediném klidném dni klesne předpověď volatility na dolní mez √ω (u portfolia
  bank 0,75 % vs. OLS 1,09 %, u Monety 0,88 % vs. 0,99 %); standardizované t-rozdělení s nízkým ν má navíc na
  5% hladině užší kritickou hodnotu než normální rozdělení (u Monety při ν = 2,87 jen 1,80 vs. 1,96), zatímco
  v prvním kroku Holma (0,05/40) těžké chvosty práh prudce zvednou (5,49 u bank, 7,10 u Monety, 4,93 u ČEZ).
  Dvoudenní okno ČEZ: t-test 25 %, GARCH-t 9,4 %.
- **Není to čistý odhad chyby prvního druhu:** část těchto dnů obsahuje zprávy o dani a energiích
  (viz Měsíce), takže zamítnutí může odrážet i skutečnou reakci.
- **Přiznat:** v odhadovacím okně se testovaný den vynechá jen z odhadu α, β a σ (OLS). Parametry GARCH
  jsou odhadnuté z celého okna, tedy **i na testovaných dnech** → četnost GARCH-t v odhadovacím okně je
  jen orientační. Dnů z června–prosince 2022 se to netýká.
- **Srovnání metod na stejných 49 dnech** (`robustnost_placebo_stejne_dny.csv`), ČEZ: t-test 18,4 %,
  SQ 14,3 %, GARCH-t 10,2 % (3,4–22,2), volatilita ex ante 2,0 % (0,1–10,9). GARCH-t i volatilita
  ex ante jsou slučitelné s 5 %; intervaly jsou tak široké, že mezi nimi nelze rozhodnout.
- **Měsíce** (`robustnost_placebo_mesice.csv`): u ČEZ je 7 z 10 zamítnutí hlavního t-testu v září 2022.
  V září byly zprávy o dani i energiích: 7. 9. (opatření EK k cenám energií, AR ČEZ +5,9 %), 8. 9. (E15:
  daň se má týkat energetiky, petrochemie i bank), 13. 9. (vládní cenové stropy) a 14. 9. (návrh EK
  na strop příjmů výrobců elektřiny; `robustnost_placebo_zpravy.csv`). Nejde tedy o dny bez zpráv
  a část zamítnutí nemusí být chyba testu. Přesto je **nevyřazujeme**: vyřazení podle výsledku by
  četnost uměle snížilo.

**Ekonomická velikost = odhadovaná abnormální změna tržní kapitalizace** (`06a_doplnky.R` →
`ekonomicka_velikost.csv`; z modelu OLS, bodové odhady; pojem používat v celém textu):
`ΔMV = MV₋₁ · exp(R̂_normal) · (exp(AR) − 1)`, neupravená cena × počet vydaných akcií.

| Událost | ČEZ [0] | ČEZ [0, +1] | KB + Moneta [0] | KB + Moneta [0, +1] |
|---|---|---|---|---|
| E0a | **−71,7** | −49,2 | +1,0 | +4,4 |
| E0b | −42,3 | −42,9 | −1,6 | −0,5 |
| E1 | −29,5 | −50,8 | +2,0 | +1,9 |
| E2 (zkreslené) | −17,5 | +4,2 | −4,6 | −0,2 |
| E3 (banky zkreslené) | −2,0 | −8,4 | −1,1 | +0,8 |

  (mld. Kč; E1 včetně úniku [−1, +1]: ČEZ −24,0, banky +1,3.)
- **U E0a uvést obojí:** skutečná změna tržní kapitalizace ČEZ byla −68,9 mld. Kč (1 173 → 1 045 Kč),
  odhadovaná abnormální −71,7 mld. Kč (bez události by podle modelu cena mírně vzrostla). Skutečná
  změna je ve sloupci `dMV_skutecna_mld`.
- **Srovnání s výnosem daně jen jako ilustrace řádu:** MF odhadovalo 85 mld. Kč **za rok 2023 za všechna
  odvětví**, daň byla plánovaná na tři roky (2023–2025). Není to tedy odhad celé daně ani daně ČEZ.
- Reakce jednotlivých událostí **nesčítat** (opakované přehodnocování téže daně).
- Počty akcií (`pocty_akcii` v 00): ČEZ 537 989 759 (výroční zpráva 2022), KB 190 049 260 (výroční zpráva
  2022, pozn. 35), Moneta 511 000 000 (výroční finanční zpráva 2022; moneta.cz, Financial Results). Jde o celkový
  počet vydaných akcií k 31. 12. 2022 včetně vlastních akcií v držení emitenta (u ČEZ a KB řádově ~0,5 %, zanedbatelný
  vliv na odhady v mld. Kč; stručně zmínit v textu). U E1 [0, +1] je součet bank +1,9 mld. Kč při CAR portfolia
  −0,07 % proto, že KB měla před E1 kapitalizaci 129,2 mld. Kč oproti 37,0 mld. Kč u Monety (poměr ~3,5 : 1).

**Síla testu** (`sila_testu.csv`; proč „nevýznamné“ neznamená „žádná reakce“):
- Portfolio bank v [0]: aby aspoň jeden test prošel **prvním krokem Holma** (hladina 0,05/40), musel
  by být |AR| asi **3,6 %** (klasický tržní model, σ = 1,09 %); bez korekce stačí 2,2 %. Skutečnou
  reakci −3 % by test odhalil jen s pravděpodobností 30 %, 80% síly dosahuje až pro 4,5 %.
- V rozhodujícím GARCH-t je práh ještě vyšší (těžké chvosty a vyšší volatilita): banky 6,0 % u E1,
  ČEZ u E1 dokonce **19 %** (u E2 8,6 %, u E3 4,5 %). Nevýznamnost E1 tak z velké části odráží
  nízkou sílu přísného testu, **ne doklad nulové reakce**.

### 8b. Závěry hypotéz (doporučené znění)
**Hlavní výsledky: u každého řádku uvádět bodový odhad z OLS i z GARCH-t** (CAR v %, `zavery_hypotez.csv`).
**Ekonomické velikosti (mld. Kč) jsou z OLS**, o významnosti rozhoduje GARCH-t. ΔMV = odhadovaná abnormální
změna tržní kapitalizace.

| Výsledek | CAR OLS | CAR GARCH-t | p OLS po Holmovi | p GARCH-t po Holmovi (bez korekce) | ΔMV z OLS, mld. Kč |
|---|---|---|---|---|---|
| ČEZ, E0a [0] | −12,01 | −11,90 | < 0,001 | **0,001** (< 0,001) | −71,7 |
| ČEZ, E0a [0, +1] (zkreslené) | −8,05 | −7,85 | < 0,001 | 0,080 (0,002) | −49,2 |
| ČEZ, E0b [0] | −7,46 | −7,38 | < 0,001 | 0,275 (0,007) | −42,3 |
| ČEZ, E0b [0, +1] | −7,55 | −7,41 | < 0,001 | 0,999 (0,028) | −42,9 |
| ČEZ, E1 [0] | −6,08 | −6,06 | < 0,001 | 1,00 (0,10) | −29,5 |
| ČEZ, E1 [0, +1] | −10,70 | −10,62 | < 0,001 | 1,00 (0,051) | −50,8 |
| ČEZ, E2 [0] (zkreslené) | −4,30 | −4,25 | 0,018 | 0,94 (0,025) | −17,5 |
| ČEZ, E3 [0] | −0,45 | −0,28 | 1,00 | 1,00 (0,72) | −2,0 |
| ČEZ, E3 [0, +1] | −1,94 | −1,67 | 1,00 | 1,00 (0,17) | −8,4 |
| Portfolio bank, E1 [0] | +0,73 | +0,41 | 1,00 | 1,00 (0,63) | +2,0 |
| Portfolio bank, E1 [0, +1] | −0,07 | −0,52 | 1,00 | 1,00 (0,64) | +1,9 |
| Portfolio bank, E2 [0] (zkreslené) | −2,63 | −2,78 | 0,55 | 1,00 (0,20) | −4,6 |
| LS, E1 [0] (H2) | −6,82 | −7,24 | < 0,001 | 0,37 (0,12) | – |
| LS, E1 [0, +1] (H2) | −10,63 | −10,99 | < 0,001 | 0,34 (0,085) | – |
| LS, E2 [0] (H2, zkreslené) | −1,68 | −1,37 | 0,37 | 0,46 (0,28) | – |
| LS, E2 [0, +1] (H2, zkreslené) | +1,78 | +2,13 | 0,37 | 0,46 (0,23) | – |

  (ΔMV u bank je součet KB + Moneta s vahami podle kapitalizace, CAR je z rovnoměrně váženého portfolia
  → u E1 [0, +1] mají opačné znaménko. E2 u ČEZ v [0, +1] je kladné, +1,00 a +1,15 %.)

- **H1 – částečná podpora:** „V rozhodující specifikaci (GARCH-t, Holmova korekce) je záporná reakce
  statisticky prokázána jen u ČEZ po vyjádřeních koaličních stran z 26. 6. 2022 (E0a, abnormální výnos −12,0 % podle OLS
  a −11,9 % podle GARCH-t, p po korekci 0,001). Odhadovaná abnormální změna tržní kapitalizace podle OLS
  činila asi −72 mld. Kč. Reakce na E0b (−7,5 % a −7,4 %) a E1 (−6,1 % podle obou modelů, za dva dny −10,7 %
  a −10,6 %) jsou ekonomicky velké a významné v plánovaném tržním modelu, ale jejich významnost závisí na
  předpokladu o volatilitě. U bank jsme zápornou reakci neprokázali; test by ale spolehlivě odhalil jen
  velké pohyby.“
  *Zdůvodnění H1 (nižší očekávaný zisk a dividendy)* ceny přímo neověřují, dokládají ho ale odhady Fio: 27. 6. 2022 by 25% daň na celý
  ČEZ snížila očištěný čistý zisk za rok 2022 ze 47,8 na 32,9 mld. Kč (−31 %), 6. 10. 2022 klesl odhad dividendy vyplacené v roce
  2024 ze 124 na 60–75 Kč na akcii (kvůli dani i cenovým limitům). V práci oddíly 5.1 a 6.1 (31. 12. 2026).
- **H2 – nepotvrzena v rozhodující specifikaci:** „V rozhodující specifikaci jsme H2 nepotvrdili. U E1 však
  plánovaný tržní model i kontrola s volatilitou ex ante ukazují výrazně záporný rozdíl mezi ČEZ a bankami.“
  Čísla k tomu: rozdíl −6,8 p. b. podle OLS a −7,2 p. b. podle GARCH-t, za dva dny −10,6 a −11,0 p. b.;
  p po korekci 0,370 a 0,339 (GARCH-t bere v úvahu zvýšenou volatilitu po úniku z 6. 10.), ex ante 0,036
  a 0,024. U E2 rozdíl prokázán nebyl.
  *Poznámka k AR(1) u LS (pro diskusi/obhajobu):* CAR_GARCH u LS (−7,24 % v [0]) se liší od prostého rozdílu
  CAR_GARCH ČEZ − banky (−6,06 − 0,41 = −6,47 %) a v [−1, 0] má opačné znaménko než OLS (+0,41 vs. −0,45 %)
  kvůli vlastnímu odhadu α, β a odečtení přenosu ρ·u_T (dne 6. 10. vyskočilo LS o +6,54 % → přenos +0,67 p. b.
  do 7. 10. a předpověď volatility 4,96 %; dne 5. 10. bylo u_−2 = −3,83 %). Varianta `LS_bez_AR1` závěr nemění
  (−6,58 % a −10,27 %, p_holm 0,465 a 0,345).
- **H3 – nedostatečné podklady:** „Silnější reakci na neoficiální zprávy se nepodařilo doložit. Plán
  obsahuje jedinou neoficiální událost (E2), jejíž okno navíc zahrnuje i opačnou oficiální zprávu. Obecný
  vliv oficiálnosti proto z dat identifikovat nelze a kontrasty jsou exploratorní.“
  *Proč H3 netestuje E0a a E0b:* rodina H3 z plánu (commit `0712943`) srovnává jen události společné všem čtyřem
  řadám (E1–E3); letní propady ČEZ byly předem známé z médií a jejich dodatečné zařazení by bylo výběrem podle
  výsledku (navíc by stejně neoddělily oficiálnost od míry překvapení a načasování).

**Rozklad E1 po dnech** (do výsledkové kapitoly; AR a CAR z tržního modelu OLS v %, `ar_udalosti.csv`
a `car_okna.csv`):

| Řada | [−1] únik, 6. 10. | [0] 7. 10., první obchodní den po oznámení (6. 10. po uzávěrce) | [+1] 10. 10. | [−1, 0] | [0, +1] | [−1, +1] |
|---|---|---|---|---|---|---|
| ČEZ | +5,50 | −6,08 | −4,62 | **−0,58** | −10,70 | −5,20 |
| KB | −0,03 | +1,55 | +0,60 | +1,52 | +2,15 | +2,12 |
| Moneta | −1,70 | −0,07 | −2,22 | −1,77 | −2,29 | −4,00 |
| Portfolio bank | −0,87 | +0,73 | −0,81 | −0,14 | −0,07 | −0,94 |
| LS (ČEZ − banky) | +6,37 | −6,82 | −3,81 | −0,45 | −10,63 | −4,26 |

- **ČEZ, formulace do práce:** „Za 6. a 7. října činil kumulovaný abnormální výnos ČEZ −0,58 %, 10. října
  −4,62 %, za třídenní okno tedy −5,20 %. Pro 10. říjen jsme nenašli novou zprávu o dani; dobové komentáře
  pokles spojovaly s dalším promítáním oznámených parametrů a kritikou návrhu. Jedinou firemní zprávou bylo
  snížení cílové ceny PKO BP Securities.“
- **Banky, formulace do práce:** „Třídenní CAR portfolia českých bank činil −0,94 %. Tento údaj zakrývá
  opačné reakce KB (+2,12 %) a Monety (−4,00 %). Záporný výnos českého portfolia byl v absolutní hodnotě
  menší než souhrnný údaj pro italské banky; pro jednotlivé české banky to obecně neplatí.“
- **LS:** stejný obraz jako ČEZ, [−1, 0] = −0,45 %; z −4,26 p. b. připadá −3,81 p. b. na 10. 10.
- **Zprávy k 10. 10. 2022** (dohledáno):
  - Žádná nová zpráva o dani. Fio, Denní report 10. 10. 2022: ČEZ −4,46 % na 836 Kč, kumulovaně téměř −11 % od
    ohlášení parametrů, bez explicitní příčiny; STOXX 600 −0,25 %, energetika −1,19 %.
  - Jediná firemní zpráva: PKO BP Securities snížila cílovou cenu z 1 057 na 886 Kč (důvod neuveden).
  - Víkend 8.–9. 10. bez českých zpráv o ČEZ či dani (Fio, Ranní přehled 10. 10. 2022).
  - Dobový výklad: CNN Prima NEWS 12. 10. 2022 („Pád akcií ČEZ a sílící kritika“), pokles „již třetím dnem“,
    návrh daně „nepřestává dráždit ekonomy a investory“. Citovat CNN Prima jako původní zdroj; text na webu
    Komory daňových poradců je převzatá verze se stejným titulkem. 11. 10. ČEZ znovu
    přes −4 % (ČTK).
  - Kontrola proti našim datům: ČEZ 10. 10. 875 → 836 Kč (−4,46 %), 11. 10. 800 Kč (−4,31 %); od 6. 10. do
    10. 10. 932,5 → 836 Kč, tj. −10,3 % (Fio píše „téměř −11 %“); STOXX 600 za celý den −0,40 % (Fio −0,25 %).
    V textu uvádět naše hodnoty.
- **Pro psaní:** okna od úniku jsou exploratorní a zahrnují i nařízení 2022/1854. Pokles z 10. 10. popsat
  časově a s odkazem na dobové komentáře, ne jako prokázanou zpožděnou reakci na daň.

**Hierarchie síly důkazů** (od nejsilnějšího):
1. **ČEZ, E0a [0]:** významné ve všech modelech volatility i po Holmovi; výhrada: souběžné zprávy
   o ČEZ z 22.–28. 6.
2. **ČEZ, E0b [0]:** významné v plánovaném tržním modelu po dodatečně zavedené Holmově korekci,
   s volatilitou ex ante a s normálním GARCH; v GARCH-t jen bez korekce (p = 0,003–0,018 podle varianty).
3. **ČEZ, E1 a rozdíl ČEZ − banky u E1 (H2):** velké a významné v plánovaném tržním modelu po dodatečně
   zavedené Holmově korekci, v rozhodující specifikaci ne (E1 [0, +1] p = 0,051 bez korekce); citlivé
   na únik 6. 10.
4. **ČEZ, E2 [0]:** záporné, ale zkreslené okno a po Holmovi v GARCH nevýznamné → nepočítat.
5. **Banky a E3:** žádný průkazný efekt (nízká síla, u E3 souběžné výsledky bank).
6. **H3, E2b a okna E1 od úniku:** jen exploratorní popis.

### 8c. Nezávislá kontrola balíčkem EventStudy
`06b_kontrola_eventstudy.R` (mimo řetězec) → `kontrola_eventstudy.csv`. Verze 0.70 = verze na CRAN
i v souboru DESCRIPTION na GitHubu `sipemu/eventstudy` (12. 12. 2026). Stejné odhadovací okno i události.
- **Tržní model:** α, β, σ, AR a CAR shodné na přesnost počítače (rozdíly přibližně do 10⁻¹⁵) u ČEZ, KB, Monety,
  portfolia bank i LS. t-test balíčku nemá **korekci na chybu predikce** → jeho p jsou o něco menší (nejvýš
  o 0,004), po doplnění korekce shodné. Závěr na 5 % to nemění u žádného z 50 testů.
- **GARCH:** balíček má jen normální rozdělení; proti naší normální variantě se α, β a CAR shodují
  (rozdíl β přibližně do 0,00004, CAR přibližně do 0,0002 p. b.), u LS se CAR liší až o 0,61 p. b. kvůli
  naší AR(1) složce. **p-hodnoty srovnatelné nejsou:** balíček dělí AR průměrnou volatilitou odhadovacího okna, ne předpovědí pro den události.

### 8d. Srovnání s literaturou (do diskuse)
Jen popisně, **bez testu rozdílu**: studie se liší počtem firem, oknem, modelem, vážením i datováním.
Naše čísla jsou z tržního modelu (OLS), není-li uvedeno jinak.

| Studie | Koho se týká | Výsledek | U nás (třídenní okno [−1, +1]) |
|---|---|---|---|
| De Vito a kol. (2023) | 16 italských bank, srpen 2023 | logaritmické výnosy asi −7 %, CAR asi −3 % | banky E1 −0,94 % (KB +2,12, Moneta −4,00 %) |
| Allee a kol. (2024) | 27 britských firem těžby ropy a plynu, květen 2022 | CAAR [−1, +1] −6,0 % (v širším okně [−5, +5] −7,3 %) | ČEZ E0b −8,1 %, E1 −5,2 % |
| Martins (2025) | banky eurozóny | výraznější záporná reakce přímo dotčených španělských a italských bank | banky bez průkazné reakce |

- **K De Vito a kol.:** průměr přes 16 bank; výsledky uvádějí, že na vážení (stejné váhy, nebo podle kapitalizace)
  nezáleží. Naše portfolio má jen dvě banky se stejnými vahami. Daň byla oznámena pozdě večer 7. 8. 2023
  a článek událost datuje na tento den; my večerní zprávu datujeme až na následující obchodní den.
- **K Allee a kol.:** používají **tržně očištěné výnosy** (bez α a β). Srovnatelnější je proto náš tržně
  očištěný model z přílohy (`priloha_trzne_ocisteny_model.csv`): ČEZ v [−1, +1] **−7,88 % u E0b a −3,24 %
  u E1**. Srovnávat hlavně okno [−1, +1].
- **K Martinsovi:** psát jen to, co je v tabulce; žádné okno, velikost efektu ani typ výnosů.
- **ČEZ** reagoval řádově stejně jako britské těžební firmy. U **bank** použít formulaci ze sekce 8b: portfolio
  mělo v absolutní hodnotě menší záporný výnos než italské banky, pro jednotlivé banky to obecně neplatí.
- **Možné důvody rozdílu u bank** (psát jako možnosti, ne jako zjištění):
  - *Překvapivost:* italská daň přišla nečekaně (oznámena pozdě večer 7. 8. 2023). České zdanění bank
    se probíralo od léta 2022, takže část reakce mohla být v cenách už před E1.
  - *Postupné zveřejňování:* u nás šlo o řadu dílčích zpráv (léto, 8. 9., únik 6. 10., oznámení), reakce
    se mohla rozložit do víc dní a jednotlivá událost zachytí jen rozdíl proti předchozímu očekávání.
  - *Počet firem:* máme dvě banky a jednu energetickou firmu. Průměr dvou bank s opačnou reakcí je
    málo přesný a test má nízkou sílu; zahraniční studie průměrují víc firem.
  - Další rozdíly: konstrukce daně a možnost se jí vyhnout, a tržní index. De Vito a kol. používají FTSE
    MIB, ve kterém mají banky velkou váhu, Allee a kol. výnos očištěný jen o trh (bez α a β).
- Doplňkově: Chronopoulos a kol. (2019) našli u čtyř zdaněných australských bank v [−3, +3] pokles
  **−5,2 % vůči globálnímu bankovnímu indexu a −5,7 % vůči australskému trhu** (vždy uvést benchmark, nebo
  rozpětí) → i malý vzorek může dát průkazný výsledek.

### 8e. Přínos práce (do úvodu a závěru)
Základní věta: „Práce rozšiřuje dosavadní grafickou analýzu českých bankovních akcií (Uvírová, 2024) o formální
event study s tržním benchmarkem a statistickým testováním.“ Nepsat „jediná česká práce“. Práce dále:
1. dokumentuje **časový průběh reakce českého trhu na postupně zveřejňovanou daň**, od letních
   politických výroků po schválení zákona;
2. ukazuje **ekonomicky velké reakce ČEZ**: u E0a činila odhadovaná abnormální změna tržní kapitalizace
   asi −72 mld. Kč za jediný den (skutečná změna −68,9 mld. Kč);
3. ukazuje **význam předběžných informací**: největší jednodenní reakce přišly na zprávy z léta
   a u E1 se únik a první obchodní den po oznámení téměř vyrušily, takže samotný den [0] by reakci zkreslil;
4. ukazuje, **jak závěry závisí na modelu volatility**: „Ve dnech mimo vybraná okna událostí zamítal klasický
   t-test u ČEZ ve 14,5 % případů, GARCH-t v 7,2 %. Z pěti výsledků podporujících H1 v klasickém modelu zůstal
   v rozhodující specifikaci jediný.“

K bodu 4:
- V klasickém modelu je po Holmovi významných **sedm** výsledků H1, všechny u ČEZ; dva z nich (E0a [0, +1]
  a E2 [0]) jsou ve zkreslených oknech, proto podporuje H1 pět.
- Zamítnutí mimo okna událostí **nejsou čistý odhad chyby prvního druhu**: 7 z 10 zamítnutí u ČEZ připadá na
  září 2022, kdy byly zprávy o dani i energiích. Nepsat proto „zamítá ve 14,5 % místo 5 %“ jako chybu testu.

Bod 3 nezaměňovat s potvrzením H3 (vliv oficiálnosti z dat identifikovat nelze).

### 9. Rozšíření (jen pokud zbude čas)
Posuvné odhadovací okno. **Nedělat:** Chowův test změny bety, GJR/EGARCH, bootstrap parametrů GARCH.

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
  ČNB, takže hlavní model bez úpravy; citlivost na měnu v sekci 8 závěry nemění.

## Literatura (cíl byl 10–14 zdrojů, seznam je širší → v práci citovat jen použité)
- **Metodika:** MacKinlay (1997); Brown & Warner (1985); Corrado (1989);
  Kothari & Warner (2007, Econometrics of Event Studies, Handbook of Corporate Finance: Empirical
  Corporate Finance, kap. 1); Boehmer, Musumeci & Poulsen (1991, Journal of Financial Economics 30;
  růst rozptylu vyvolaný událostí); Dimson (1979, Journal of Financial Economics 7, 197–226;
  nesynchronní obchodování); Gelbach, Helland & Klick (2013, American Law and Economics Review 15(2),
  495–541); Bartholdy, Olson & Peare (2007, malé
  burzy); Kolari & Pynnönen (2010); **Holm (1979, Scandinavian Journal of Statistics 6(2), 65–70;
  sekvenční korekce vícenásobného testování)**; **Bollerslev (1986, Journal of Econometrics 31(3),
  307–327; GARCH)**; **Bollerslev (1987, Review of Economics and Statistics 69(3), 542–547; Studentovy inovace)**
- **Dummy regrese:** pro jednodenní dummy primárně **Gelbach, Helland & Klick (2013, s. 508–509)**;
  **Binder (1985, RAND Journal of Economics 16(2), 167–183)** pro obecnou regresní metodiku a regulatorní
  události (ověřeno v plném textu). Karafiath (1988) je **jen volitelný**, plný text nemáme. Kothari & Warner
  (2007) regresi s dummy **nepopisují** (v rukopisu kapitoly není) → pro ni je necitovat, jen obecně
  pro metodiku event study.
- **Doplňkově:** Kiss (2025, Prague Economic Papers 34(4), přehled nastavení event studies)
- **Regulační události a clustering:** Schwert (1981, Using Financial Data to Measure Effects of
  Regulation, Journal of Law and Economics 24, 121–158; záleží na tom, kdy se změní očekávání);
  Binder (1985)
- **Windfall tax:** De Vito, Pancotto, Perdichizzi & Reghezza (2023, Economics Letters 233, čl. 111407, Itálie;
  tržní model, okno 260 dní, CAR [−1, +1], trh FTSE MIB, kontrola EuroStoxx); Martins (2025, Journal of Banking Regulation
  26, 54–61; banky eurozóny, výraznější záporná reakce přímo dotčených španělských a italských bank); Allee, Speitmann, Stenzel
  & Wu (2024, Economics Letters 238, čl. 111670, UK ropa a plyn, tržně očištěné výnosy, CAAR [−1, +1] −6,0 %)
- **Bankovní daně a jejich dopad:** Chronopoulos, Sobiech & Wilson (2019, The Australian bank levy: Do
  shareholders pay?, Finance Research Letters 28; čtyři zdaněné banky, [−3, +3]: −5,2 % globální bankovní index, −5,7 % australský trh); Capelle-Blancard &
  Havrylchyk (2017, Incidence of Bank Levy and Bank Market Power, Review of Finance 21(3), 1023–1046;
  Maďarsko, banky daň přenesly na klienty s nejmenší elasticitou → možný důvod slabší reakce akcií)
- **Česko:** Marek & Benada (2020, event study na PSE); **Uvírová (2024, DP VŠE)** – grafická
  analýza akcií českých bank bez tržního benchmarku, na kterou práce navazuje (sekce 8e); posudek kritizuje
  chybějící exaktní metodu → hlavní motivace práce; **Seeuws (2025, DP Ghent University)** – evropská
  event study bankovních daní zahrnující KB a Monetu k 4. 11. 2022 (E3, [−1, +1], STOXX Europe 600; srovnání v `OSNOVA.md`)
- **Kurz:** Arlt & Arltová, Ekonomické časové řady; přednášky (regrese, CAPM)
- **Programy (od 31. 12. 2026 se necitují, příloha C je jen vyjmenovává):** R Core Team (2025, R 4.5.1); tseries (Trapletti & Hornik, 2026: ADF, JB);
  lmtest (Zeileis & Hothorn, 2002: DW, BP, White); FinTS (Graves, 2024: ARCH LM); rugarch (Galanos, 2026: GARCH).
- **Komentáře Fio** citovat z fio.cz (Akcie.cz měla 31. 12. 2026 údržbu a odkazy vracely 404).
- **Kontext:** tisková zpráva MF (6. 10. 2022, 85 mld. Kč za rok 2023, všechna odvětví), ČT24 (6. 10. 2022, z toho banky 33 mld.),
  nařízení Rady (EU) 2022/1854, výroční zprávy 2022 ČEZ, KB a Monety (počty akcií)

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
  `FinTS`, `rugarch`, `EventStudy`, `knitr`, `kableExtra` (jen 07).
  **Požadovaná verze R: 4.5.1** (conda, prostředí `r_env`; stejná verze je v `renv.lock`).
  Pozor: `/usr/local/bin/Rscript` je R 4.5.2 a balíčky projektu nevidí („there is no package called
  ‘tidyverse’“) → spouštět `/opt/anaconda3/envs/r_env/bin/Rscript` nebo nejdřív `conda activate r_env`.
  Obnova na macOS 27 s R z condy: `renv::restore()` překládá balíčky ze zdrojů a potřebuje
  `MACOSX_DEPLOYMENT_TARGET=15.0` (jinak gfortran hlásí neplatnou verzi 18.0), `cmake`
  a `pkg-config` s `PKG_CONFIG_PATH` do condy (u `textshaping` bez `--static`).
- Grafy `ggplot2` → `output/figures/`, tabulky → `output/tables/`.
- **Do práce (LaTeX, Overleaf, pdflatex) jdou jen výstupy z `07_vystupy.R`:** `output/tables/final_*.tex`,
  `preambule.tex` a `output/figures/final_*.pdf`. Ručně neupravovat, měnit skript. Titulek, label a zdroj
  se píšou v Overleafu (návrhy jsou v komentáři na začátku `.tex`); u dlouhých tabulek (longtable) přes makro
  `\titulektabulky`, návod je v `preambule.tex`. Šířku (nejvýš 16 cm při písmu 12 pt) hlídá skript. V přílohách A–C se od 31. 12. 2026 tisknou jen úsporné tabulky z části 3b skriptu, dlouhé verze zůstávají v `output/tables/` pro dotazy.
- Nic s klíči/hesly do repa. **Necommituj a nepushuj bez mého pokynu.**

## Struktura
```
R/
  00_nastaveni.R     parametry: tickery, data událostí, okna (jediné místo, kde se mění)
  funkce.R           sdílené funkce (okno, tržní model a jeho kontrola, AR, příznaky zpráv, test OLS, kurz EURCZK)
  01_data.R          stažení dat (Yahoo, PX z API pse.cz), načtení STOXX z Investing.com
  02_cisteni.R       výnosy, zarovnání, portfolia, kontrola chybějících hodnot
  03_model_diag.R    odhad tržního modelu, ADF, DW, LB, BP, ARCH, JB
  04_ar_car.R        AR, CAR, grafy CAR, popis E0
  05_testy.R         t-test, dummy regrese + F-testy, SQ test, volatilita ex post/ex ante, Holm, H1–H3,
                     kontrolní rodina
  06_robustnost.R    rozhodující inference (GARCH-t, zavery_hypotez.csv); PX, sektorový ETF, okna, nulová α,
                     Dimson, ARCH(1), E1 od úniku, placebo dny; do přílohy tržně očištěný model (β = 1)
  06a_doplnky.R      ekonomická velikost v mld. Kč, měnová citlivost, síla testu, popisná statistika,
                     denní podmíněná volatilita GARCH-t
  06b_kontrola_eventstudy.R  kontrola balíčkem EventStudy (mimo řetězec; čte ji jen příloha v 07)
  07_vystupy.R       finální tabulky (CSV + LaTeX) a grafy (PDF + PNG) do práce; jen čte CSV, nic nepočítá
data/raw/  data/clean/
output/figures/  output/tables/
```

## Otevřené body
- [x] **Prohlášení o využití AI:** pravidla VŠE pro studenty vyžadují využití GenAI v písemné práci deklarovat
  (příloha, metodika nebo prohlášení), pokud sylabus předmětu nestanoví jinak. Od 31. 12. 2026 je na konci příloh, znění určuje autor.
- [x] E0 doloženo z médií (27. 6. a 1. 8. 2022 pro ČEZ, 10. 8. / 19. 8. 2022 i pro banky)
- [x] Upravené ceny ČEZ zohledňují dividendu: ex-date 1. 7. 2022, 48 Kč (`kontrola_dividendy.csv`)
- [x] Dividendy zkontrolované: Yahoo vynechal dividendu KB 23,86 Kč (ex 10. 11. 2021) →
  doplněna ručně; ostatní (ČEZ, Moneta, TABAK, KB 2022) sedí, ERBAG/VIG přepočtené z EUR
- [x] VIG jako placebo: pojišťovny pod windfall tax nespadají (MF)
- [x] Ověřit v datech květnové pohyby ČEZ vůči konci odhadovacího okna (18. 5. +8,00 %, 18.–20. 5. +13,01 %,
  korekce 23.–24. 5. −4,77 % a −3,40 %; vše mimo odhadovací okno končící 29. 4. 2022)
- [x] Kladná α ČEZ (0,23 % denně): hlavní výsledky na krátkých oknech, u [−5, +5] uvést vliv α;
  v robustnosti tržní model s nulovou α, tržně očištěný model (β = 1) jen v příloze
- [x] `06_robustnost.R`: oba modely z předchozího bodu, GARCH(1,1) s předpovědí před událostí,
  AR(1) u LS, PX, sektorový ETF, okna, Dimson, placebo dny (výsledky v sekci 8)
- [x] Recenze skriptů 00–05 (Codex) zapracována 12. 12. 2026
- [x] Moneta 28. 6. 2022 (AR +5,8 %): možné vysvětlení viz výsledky kontrolní rodiny v sekci 7
- [x] Druhá recenze (Codex): příznaky, kontroly vstupů, dokumentace; numerické výsledky beze změny
- [x] Ověřit dostupnost všech tickerů na Yahoo za 2021–2022
- [x] Třetí recenze (Codex): simulované p-hodnoty GARCH, E1 od úniku, placebo po měsících, hierarchie
  inference, ekonomická velikost, měna, síla testu, kontrola EventStudy
- [x] Počet akcií Monety (511 000 000) potvrzen: výroční finanční zpráva 2022 (moneta.cz, Financial Results)
- [x] Zprávy z 10. 10. 2022 (E1, t = +1): žádná nová zpráva o dani, jediná firemní zpráva je snížení cílové ceny
  PKO BP Securities (sekce 8b, rozklad E1)
- [x] Kontrola před skriptem 07 (Codex): MC chyba po Holmovi odstraněna, formulace závěrů a srovnání s literaturou
- [x] Nezávislá kontrola výpočtů a závěrů (13. 12. 2026): přepočet OLS, diagnostiky, AR/CAR, F-testů H3,
  GARCH-t log-věrohodnosti a 500k simulace sedí na strojovou přesnost; čas E1 sjednocen na ověřenou tiskovou
  zprávu MF 18:15 (17:47 se nepodařilo nezávisle doložit), opraveny drobnosti v `00`/`07` a doplněny metodické
  nuance (placebo GARCH-t u bank, AR(1) přenos u LS, vymezení H3 bez E0a/E0b, ex-dividenda v Grafu 0)
- [x] Kontrola a doplnění grafů a tabulek (13. 12. 2026): do `G2` doplněno označení `† souběh` pro zkreslená okna
  (soulad s `T2`), přidán nový graf `G5` (`final_graf5_volatilita_cas.pdf`, časový průběh podmíněné volatility
  GARCH-t vs. OLS pro ČEZ a banky) a nová tabulka `final_priloha_popisna_statistika.tex` (výnosy, špičatost,
  nulové výnosy a medián obratu)
- [x] Přílohy zkráceny (31. 12. 2026) z 10 na 4 strany a z 11 na 8 tabulek (část 3b v `07_vystupy.R`), balíčky R se necitují.
  Všech 566 hodnot v úsporných tabulkách souhlasí s dlouhými verzemi. Názvy testů se nepřechylují (Jarque–Bera test).
