# Oponentní a redakční zpětná vazba k rukopisu (4. kolo)

Tato zpětná vazba hodnotí práci jako celek po dopsání kapitoly 2 a revizích kapitol 3–5 (`prace/kapitoly/02_dosavadni_poznatky.tex` až `05_vysledky.tex`, `prace/prilohy.tex`, `prace/main.pdf`). Citace, lokátory a bibliografie APA 7 jsou podrobně vyhodnoceny zvlášť v [prace/audit_citaci.md](audit_citaci.md).

Protože osnovu (`OSNOVA.md`), stylový manuál (`prace/STYL.md`) i samotný text připravovaly modely Claude, záměrně nic neberu jako nedotknutelné — hodnotím i jejich vlastní rozhodnutí (hypotézy, rozpočet, strukturu i pravidla psaní).

---

## 1. Celkové hodnocení: kde práce stojí a co jí ještě brání být špičková

**Co se za poslední dvě kola výrazně povedlo:**
- **Kapitola 4 (Data a metodika)** se proměnila z dříve strohého výčtu v jeden z nejčistších a nejsrozumitelnějších oddílů celé práce. Přesun ekonomického výkladu tržního modelu k Tabulce 2 (oddíl 4.4), srozumitelné napojení na CAPM, vysvětlení logaritmických výnosů portfolia i poctivé popsání *ex post* změn plánu (oddíl 4.5) působí vyspěle a akademicky věrohodně.
- **Jazyková hygiena a disciplína:** Průměrná délka věty se v kapitolách 3–5 stabilizovala v ideálním pásmu **16,7–17,6 slov**, zmizel dřívější slovní tik *vychází* (0 výskytů v celém rukopisu!), LaTeX překládá `main.pdf` s nulou varování a přetečení a práce důsledně rozlišuje velikost efektu od statistické významnosti.
- **Analytické jádro v kapitole 5 (zejména oddíl 5.2 o rozkladu E1 a oddíl 5.6.3 o síle testů a placebo dnech)** má úroveň nad běžným standardem semestrální práce z empirických financí.

**Tři hlubší problémy, které z textu vystupují při nezávislém čtení:**
1. **Syndrom „forenzního auditu R-skriptu“ na úkor ekonomické interpretace.** Rukopis věnuje stovky znaků technickým vysvětlivkám výpočtů (jak vzniklo $p = 1{,}000$ násobením $35 \times 0{,}051$, proč se samostatný model LS liší o $0{,}67\text{ p. b.}$ od prostého rozdílu, jak číst výplň bodů v grafu 4), ale nápadně šetří ekonomickou úvahou. Čtenář se nedozví klíčové *ekonomické proč*: proč červen smazal ČEZ 72 mld. Kč, proč banky vykazovaly rozdílnou reakci (KB vs. Moneta), a proč je argumentace pro H2 v kapitole 2 ekonomicky děravá (viz oddíl 3).
2. **Strojově rovnoměrný rytmus („kapsulové“ odstavce z dílny AI).** Kapitoly 2–5 jsou složené téměř výhradně z 3–5větých odstavců stejné kostry (*konstatování → číslo → opatrná brzda „nelze však…“*). V nové kapitole 2 má třetina vět pod 12 slov a celý oddíl 2.2 čte spíš jako zhuštěná anotovaná bibliografie bez jediného čísla než jako odborná syntéza.
3. **Asymetrický rozpočet a formálně nefunkční H3.** Kapitola 5 má nyní **~17 600 znaků** čistého textu — tedy 61 % stropu 16 normostran (28 800 znaků), zatímco kapitoly 2 a 3 mají dohromady 6 000 znaků. Přitom velká část přebytku v kapitole 5 vzniká opisováním tabulek, které jsou na téže straně, a opakováním téhož metodického varování na třech místech.

---

## 2. Nezávislá kritika rozhodnutí v `OSNOVA.md`, `STYL.md` a designu hypotéz

Než opravíte jednotlivé věty, vyplatí se zrevidovat čtyři systémová rozhodnutí, která si práce nese z předchozích iterací:

### A. Hypotéza H3 jako „mrtvá větev“
- **Problém:** H3 tvrdí, že neoficiální zprávy vyvolaly zápornější reakci než oficiální kroky. V empirickém testu ji ale zastupuje **jediný neoficiální den (E2)**, v němž navíc vláda obratem změnila stanovisko (`†`), zatímco nejsilnější neoficiální zprávy léta (E0a, E0b) do rodiny H3 vůbec nevstoupily. Všech 16 kontrastů H3 je tak z povahy konstrukce zkreslených a hypotézu nelze podle vašeho vlastního pravidla ani potvrdit, ani vyvrátit.
- **Důvod, proč to vadí oponentovi:** U obhajoby se okamžitě objeví otázka: *„Proč jste si ponechali formální hypotézu H3, o níž už před tabulkami víte, že ji jedním zkresleným dnem nelze otestovat?“*
- **Návrh (bez přepočítávání R):** V kapitole 1 (kterou teprve píšete) jasně odlište **dvě hlavní testované hypotézy (H1, H2)** od **doplňkové exploratorní hypotézy H3** — a vysvětlete, že formální $F$-testy pro společné události (E1–E3) zachycují jen úzký průnik dostupných dat, takže kvalitativní srovnání letních (E0a–E0b) a podzimních kroků ČEZ (E1, E3) je nutné číst vedle nich. Tím se z obrany slabého místa stane promyšlená metodická transparentnost.

### B. Slepost „automatického rozhodovacího pravidla“ (ekonometrické dilema GARCH-t)
- **Problém:** Text v `04:66` poctivě přiznává, že GARCH-t se stal rozhodujícím až *ex post*. Současně ale v `05:121–125` sám přináší dvě zjištění, která jeho výlučnou autoritu zpochybňují:
  1. **U portfolia bank má GARCH-t horší placebo kalibraci než OLS** ($11{,}6\,\%$ vs. $8{,}7\,\%$ zamítnutí), protože $b \approx 0$ stlačuje předpověď po klidném dni na $0{,}75\,\%$.
  2. **U ČEZ při E1 vyžene kombinace čtvrtečního skoku ($+5{,}50\,\%$), Studentových chvostů a 40testového Holma jednodenní práh zamítnutí na $19{,}2\,\%$** — tedy na pohyb, jaký na pražské burze nastává jednou za dekádu.
- **Důvod:** Pokud práce na jedné straně mechanicky prohlásí, že *„H1 má podporu jen v jednom případě a H2 nemá podporu vůbec“*, a na druhé straně sama ukáže, že použitý test by u E1 nezamítl ani patnáctiprocentní jednodenní krach, působí verdikt jako příliš rigidní oběť zvolené procedury.
- **Návrh:** Rozhodovací pravidlo klidně ponechte kvůli konzistenci s R výstupy, ale v závěru kapitoly 5 a především v kapitole 6 jasně pojmenujte **ekonometrické dilema mezi chybou I. a II. druhu**: OLS v turbulentním roce 2022 nadměrně zamítá ($14{,}5\,\%$ placebo dnů u ČEZ), kdežto GARCH-t s 40testovým Holmem po silném předchozím šoku sráží sílu testu k nule (kritický práh $19{,}2\,\%$ u ČEZ a $6{,}0\,\%$ u bank). Právě tato rovnováha vysvětluje, proč je červen (E0a) neprůstřelný a říjen (E1) statisticky nerozhodnutý, ačkoli ekonomicky smazal přes 50 mld. Kč.

### C. Kde `prace/STYL.md` a `OSNOVA.md` zbytečně svazují text
1. **Zákaz čísel v kapitole 2 (`OSNOVA.md:69` + `STYL.md` bod 3):** Pravidlo *„číselné srovnání nech do diskuse“* vedlo k tomu, že v celé kapitole 2 není **jediná hodnota abnormálního výnosu** z citovaných studií. Bez řádových hodnot (−3 % v Itálii, −5 až −6 % v Austrálii a Británii, +1 % u Seeuwse) visí přehled literatury ve vzduchoprázdnu. Stručná řádová čísla do kapitoly 2 patří; kapitola 6 se pak nemusí zdržovat popisem studií a může vysvětlovat *příčiny rozdílů*.
2. **Globální hack `\AtEveryCitekey{\clearname{shortauthor}}` (`main.tex:22` podle `STYL.md` bod 7):** Snaha o krátké závorky porušila pravidlo APA 7 o prvním zavedení zkratek korporátních autorů (`BCPP`, `Rada EU`, `Senát PČR` nejsou v textu nikde rozepsány — viz [audit_citaci.md](audit_citaci.md)).
3. **Rozpočet 16 normostran (28 800 znaků):** V současném rozdělení zabírá kapitola 5 cílových **12 000 znaků (42 % práce)**, zatímco kapitola 6 má jen 3 400 znaků (12 %). Doporučuji zkrátit kapitolu 5 o **~5 800–6 200 znaků** (ze 17 600 na **11 400–11 800 znaků**): uvolní se tím 400–600 znaků pro plnohodnotnou diskusi v kapitole 6 (~3 800 zn.) a zůstane bezpečná rezerva pod stropem 28 800 znaků.

---

## 3. Podrobná zpětná vazba po kapitolách

### Kapitola 2: Dosavadní poznatky (`prace/kapitoly/02_dosavadni_poznatky.tex` — ~3 295 zn.)

Kapitola má dobrou třídílnou kostru (2.1 očekávání → 2.2 zahraniční daně → 2.3 české práce a přínos) a neopakuje časovou osu z kapitoly 3. Obsahuje ale **jeden zásadní ekonomický omyl** a několik slabin v obsahu i stylu:

1. **Ekonomická chyba v odvození H2 (`02:15`, poslední věta):**
   - *Text:* „V Česku měla větší část výnosu daně připadnout na energetiku než na banky (kapitola 3), a H2 proto u ČEZ předpokládá zápornější reakci.“
   - *Problém a důvod:* Absolutní rozpočtové inkaso celého sektoru (cca 50 mld. Kč z energetiky vs. 33 mld. Kč z bank, poměr ~1,5 : 1) **nezdůvodňuje zápornější procentní výnos ČEZ oproti KB a Monetě**! Před červnem měl samotný ČEZ tržní kapitalizaci 631 mld. Kč, kdežto KB a Moneta dohromady asi 166 mld. Kč (poměr téměř 3,8 : 1). Kdyby rozhodovalo jen rozdělení korunového výnosu v poměru 50 : 33, vycházela by relativní zátěž na korunu kapitalizace vyšší u bank! (Na toto úskalí ostatně upozorňovala i sama `OSNOVA.md:55`, přesto se dostalo do kapitoly 2.)
   - *Návrh:* Odvodit H2 z ekonomicky obhajitelných mechanismů: (a) ČEZ čelil **dvojímu zásahu** (národní windfall tax + evropské cenové stropy) a burzovně tvořená velkoobchodní cena elektřiny výrobci neumožňuje přenést daň na odběratele, kdežto banky mohly část zátěže tlumit úpravou marží či daňovou optimalizací (Capelle-Blancard & Havrylchyk; Uvírová); (b) navíc tržní odhady z 6. října přisuzovaly samotnému ČEZ podstatnou část celosektorového výnosu (Raška, 2022).
2. **Zjednodušení mechanismu přenosu daně v Maďarsku (`02:15`):**
   - *Problém:* Věta *„Maďarské banky přenesly daň z aktiv hlavně na klienty s nejméně pružnou poptávkou, například na domácnosti“* jednak příliš těsně opisuje Highlights pracovního papíru z roku 2013 (viz audit citací), jednak skrývá dva zásadní ekonomické rozdíly: (i) maďarské banky zvedly sazby **pouze u stávajících hypoték** (kde právo dovolovalo jednostranné změny), nikoli u nových úvěrů ani u firem; (ii) maďarská daň zatěžovala **aktiva** (rozvahu), zatímco česká windfall tax byla **daní z nadměrného zisku**, u níž je ekonomický přenos na mezní ceny úvěrů teoreticky slabší než u bilančního odvodu.
   - *Návrh:* Přesně uvést stávající hypotéky a jednou polovětu upozornit na rozdíl mezi daní z aktiv a daní ze zisku — čtenáři i oponentovi tím ukážete skutečné ekonomické myšlení, ne jen citaci z abstraktu.
3. **Absence jakýchkoli čísel v 2.2 a 2.3 (`02:13–19`):**
   - *Problém:* „v průměru ztratilo“, „ztrácely“, „zaostalo“, „kladnou“ — bez orientačních hodnot čtenář netuší, zda typická reakce na mimořádnou daň bývá −0,5 % nebo −10 %.
   - *Návrh:* Přidat u každé ze čtyř klíčových srovnávacích studií jedno číslo (Itálie cca −3 %, Austrálie kolem −5 %, Británie zhruba −6 %, Seeuws v Česku kolem +1 %). Přidá to ~80 znaků a zpětinásobí informační hodnotu kapitoly.
4. **Kratší a strohý rytmus vět v 2.2 a 2.3 (`02:13`, `02:19`):**
   - 32 % vět v kapitole 2 má pod 12 slov (nejvíc ze všech kapitol; např. 8slovné úvodní věty *„Nejsnáze se datuje daň, kterou trh nečekal.“*, *„Dvě diplomové práce sledují české banky z opačných úhlů.“*, *„Očekávaný krok tedy možná už mnoho nového nepřinesl.“*). Navíc zkratka `KB` se v `02:19` a `02:21` objevuje dříve, než ji zavede kapitola 4 (`04:3`) — musíte ji zavést v kapitole 1.
   - *Návrh:* Viz ukázkový přepis 1 v oddílu 6.
5. **Nepřesný popis metody Marka a Benady (`02:9`):**
   - *Problém:* Formulace *„po náhlých šocích“* nevystihuje, že autoři na BCPP nezkoumali ohlášené zprávy, nýbrž statisticky detekované cenové skoky (kde podreagování u záporných skoků trvalo 1–3 dny).
   - *Návrh:* Upřesnit na „po náhlých cenových skocích (1–3 dny u záporných)“ a opravit stranu z `s. 332` na `s. 346–347`.

---

### Kapitola 3: Daň a časová osa událostí (`prace/kapitoly/03_dan_a_casova_osa.tex` — ~2 713 zn.)

**Co se zlepšilo od 3. kola:** Opraven zdroj `PSP ČR` v Tabulce 1, zpřesněn popisek Grafu 1 na „Úvahy o rozdělení ČEZ“, sjednocen čas 18:15 a doplněn čas aktualizace 17:52 u Patrie.

**Zbývající nálezy:**
1. **Faktická nepřesnost u 19. srpna a chybějící vysvětlení výběru firem (`03:7`):**
   - *Problém:* Jak ukázal audit (`ctk2022a`), ministr financí 19. srpna banky k energetice poprvé *nepřiřadil* — mluvil o třetím odvětví vedle energetiky a bank, o kterých se už vědělo. Navazující strohá věta *„Oba výroky se v H1 testují jen u bank.“* navíc neříká *proč* (čtenář neví, proč se netestují i u ČEZ).
   - *Návrh:* Přepsat na: *„Ministr financí 10. srpna (E0c1) vážné úvahy o mimořádné dani potvrdil (Veselý, 2022) a 19. srpna (E0c2) k energetice a bankám avizoval zvažování třetího odvětví (ČTK, 2022b). Protože u energetiky debata běžela už od června, vstupují oba srpnové výroky do H1 jen u bank.“*
2. **Chybějící celková sazba 79 % a rozdíl mezi sektorovou daní a přirážkou (`03:16`):**
   - *Problém:* Text píše *„Přirážka 60 % k běžné 19% sazbě“*, ale nevyjádří jednoduchou, údernou ekonomickou skutečnost, že z nadměrné části základu tak firmy odváděly celkem **79 %**. Zároveň v Tabulce 1 u E0a stojí „sektorová daň“ a u E1 „60% přirážka“, aniž by text jednou větou vysvětlil posun od plošné sektorové daně k přirážce jen na nadměrný zisk.
   - *Návrh:* Doplnit krátkou vsuvku „(celkem 79 % z nadměrného zisku)“ a uvést citaci `\parencite[s.~4 a~7]{mf2022b}` hned za 1. větou.
3. **Sirotčí `\clearpage` v `prace/main.tex:128`:**
   - *Problém:* V `main.pdf` str. 5 leží Graf 1 sám na stránce s velkou bílou plochou jen kvůli dočasnému `\clearpage` před kapitolou 4, které tam zůstalo z doby, kdy kapitoly 1–3 byly prázdné.
   - *Návrh:* Odstranit `\ifvystupy\else\clearpage\fi` na ř. 128 `main.tex`.
4. **Drobnosti:** Závěrečná citace `patria2022` v `03:27` stojí až na druhé ze dvou vět o časech 16:07 a 17:52 (lepší obě věty spojit); v `03:29` doplnit chybějící citace `hadrousek2022,rada2022b` k 6. říjnu; v poznámce Grafu 1 doplnit strany `s. 1 a 33` u `senat2022` a zdroj ex-dividendy ČEZ 1. 7. 2022.

---

### Kapitola 4: Data a metodika (`prace/kapitoly/04_data_a_metodika.tex` — ~5 646 zn.)

**Co se zlepšilo od 3. kola:** Výrazný skok v kvalitě! Všech 17 připomínek k návaznosti a srozumitelnosti (CAPM, log-výnosy portfolia, LS, AR jako chyba předpovědi, ADF, pořadí AR(1) a GARCH-t, ekonomický výklad Tabulky 2) zvedlo kapitolu 4 na výbornou úroveň.

**Zbývající nálezy (už jen precizování):**
1. **Zavedení zkratky `KB` podruhé (`04:3`):** Jakmile `Komerční banka (KB)` zavedete v kapitole 1 (musíte, protože se používá už v 2.3 a 3.1), v `04:3` už ji podruhé nerozepisujte.
2. **Dvě přepsané citace `gelbach2013` (`04:37`, `04:50`):** Oddělit citaci od vlastního dodatku o nulovém reziduu a od vlastního rozšíření testu SQ na dvoudenní CAR (přesné formulace viz [audit_citaci.md](audit_citaci.md)).
3. **Kolize zkratek `AR` vs. `AR(1)` (`04:56`):** Celá práce používá `AR` pro *abnormální výnos*, v `04:56` se najednou objeví `člen AR(1)` bez přívlastku *autoregresní*. Stačí napsat *„autoregresní člen AR(1)“* jednou při prvním výskytu.
4. **Rovnice (3) pro rozptyl CAR (`04:31–34`):** Současný zápis $\widehat{\mathrm{Var}}(CAR) = N\hat\sigma^2 + \widehat{\mathrm{Var}}\!\bigl(N\hat\alpha + \hat\beta\sum_{t\in W} R_{mt}\bigr)$ je čitelný, ale skrývá konkrétní tvar druhého členu (z `OSNOVA.md:131`). Protože samostatné rovnice nečerpají limit znaků, stojí za úvahu uvést explicitní tvar s $\bar R_m$ a $L$ buď přímo v rovnici (3) (na druhém řádku `align`), nebo v příloze D — u obhajoby tím okamžitě zodpovíte otázku, jak přesně se počítala kovariance chyb předpovědi.
5. **Chybějící zmínka o zdrojích dat pro robustnost (`04:7`, `04:11`, `04:21`):** Doplnit odkaz `(příloha D)` za doplněnou dividendu KB v `04:7`, citaci `\parencite{ct2022d}` za květnové úvahy o rozdělení ČEZ v `04:21`, a v příloze D (`prilohy.tex:127`) doplnit stručnou větu uvádějící tickery `EXV1.DE`, `EXSA.DE`, kurz `EURCZK=X` a API indexu PX (`pse.cz`).

---

### Kapitola 5: Výsledky (`prace/kapitoly/05_vysledky.tex` — ~17 601 zn.)

Kapitola je po 3. kole čtivější a jazykově čistá, ale má **dva hlavní strukturální nedostatky**:
1. **Porušuje vlastní pravidlo č. 5 ze `STYL.md` („neopisovat tabulky na téže straně“):** V 5.1 opisuje text páry čísel z Tabulky 3 (`−12,01 %` a `−11,90 %`, `−8,05 %` a `−7,85 %`, `−7,46 %` a `−7,38 %`, `−6,08 %` a `−6,06 %`, `−10,70 %` a `−10,62 %`), v 5.4 opisuje Tabulku 4, v 5.6.2 popisuje legendu Grafu 4 (která stojí přímo pod grafem!).
2. **Důležitá ekonomická a statistická zjištění zapadají pod technickým balastem:**
   - **Kritický práh $19{,}2\,\%$ u ČEZ a $6{,}0\,\%$ u bank při E1 (`05:125`)** je nejsilnější vysvětlení, proč GARCH-t po Holmovi u E1 nezamítá, ale objevuje se až na samotném konci oddílu 5.6.3 bez jakéhokoli předchozího odkazu v 5.1/5.2! Krátký odkaz už v 5.1 (*„jak ukazuje oddíl 5.6.3, práh zamítnutí u E1 dosahuje 19,2 %“*) okamžitě spojí příběh kapitoly.
   - **Věta `05:119` („Sedm z deseti zamítnutí OLS u ČEZ…“)** odkazuje na počet „deseti“, který v předchozím odstavci `05:112` nezazněl (tam bylo jen `14,5 %` z `69` dnů). Stačí doplnit v `05:112` „v deseti dnech (14,5 %)“.
   - **Oddíl 5.5 („Vyhodnocení hypotéz“, 501 zn.)** jen parafrázuje závěrečné věty 5.1 a 5.3 a o dvě strany později jej znovu zopakuje Závěr v kapitole 6. Jako samostatný pododdíl je zbytečný — stačí dvouvětý můstek na konci 5.4 nebo na úvodu 5.6.
   - **Odstavec `05:27` (aritmetika $35 \times 0{,}051 > 1 \Rightarrow p = 1{,}000$, 496 zn.)** a **odstavec `05:58` (technický rozdíl $-6{,}47$ vs. $-7{,}24\text{ p. b.}$ vlivem AR(1), 436 zn.)** jsou typické příklady obsahu, který patří do **poznámky k tabulce** nebo do **přílohy A/C**, ne do hlavního proudu textu (dohromady ušetří skoro 900 znaků bez jakékoli věcné ztráty!).
   - **Odstavec `05:35`** míchá 4 různé mikro-zprávy (SQ pro ČEZ → účetnictví 7 vs. 5 výsledků OLS → doplňkové okno E0c2 pro ČEZ → verdikt H1). Po zkrácení oddělit jasně verdikt od technických detailů.

### Přílohy (`prace/prilohy.tex`) a sazba `main.pdf`
- Přílohy A–D jsou přehledné, kompaktní a vhodně drží doplňkové tabulky mimo hlavní text.
- **Vizuální kontrola:** V `main.pdf` zkontrolujte poznámku pod Tabulkou 5 (str. 23, `E0c1 a E0c2 označují zprávy...`), kde `longtable` bez `\raggedright` natěsnal mezislovní mezery na první řádce, a zvažte odstranění `\clearpage` v `main.tex:128`.
- Do `prilohy.tex` (odstavec `Ceny a dividendy`, ř. 127) doplnit tickery `EXV1.DE`, `EXSA.DE`, kurz `EURCZK=X` a API indexu PX (`pse.cz`), a na ř. 135 opravit stranu ČEZ ze `s. 20` na `s. 16`.

---

## 4. Konkrétní plán krácení Kapitoly 5 (úspora ~6 100 znaků s minimální ztrátou)

Současný rozsah čistého textu kapitoly 5 je **~17 600 znaků** (9,78 NS). Cíl v osnově je cca 12 000 znaků (úspora ~5 600 znaků). Níže navrhuji chirurgický plán na **úsporu ~6 100 znaků** (výsledná kapitola 5 bude mít **~11 500 znaků**), čímž spolehlivě splníte limit 28 800 znaků a získáte rezervu ~400–600 znaků pro silnější diskusi v kapitole 6.

### Přehled po oddílech

| Oddíl kapitoly 5 | Nyní (zn.) | Cíl (zn.) | Úspora (zn.) | Co přesně zkrátit / přesunout / vypustit | Co NESMÍ zmizet |
|---|---:|---:|---:|---|---|
| **Úvod kap. 5** (`L3`) | 367 | ~210 | **−155** | Zkrátit na 2 úderné věty (červen vs. listopad + role volatility pro říjen a H2). | Hlavní teze kapitoly. |
| **5.1 Reakce na zprávy H1** (`L7–35`) | 4 874 | ~2 950 | **−1 925** | • `L7`: návod k čtení Grafu 2 (2 věty) do poznámky grafu (−240).<br>• `L14–16`: sloučit E0a `[0]` a `[0,+1]`, neopisovat oba modely z Tab. 3 (−350).<br>• `L18`: u E0b neopisovat obě AR z Tab. 3 (−140).<br>• **`L27` (496 zn.):** aritmetiku $35 \times 0{,}051 \to p=1{,}000$ **přesunout do 1 věty v poznámce Tab. 3 / přílohy A** (−496) a v `L20` neopisovat obě dvojice OLS+GARCH-t (−140).<br>• `L29–31`: sloučit E2 a E3 do jednoho odstavce, neopakovat popis obratu vlády z kap. 3 (−280).<br>• `L33–35`: vypustit rozpis „7 → 5 → 3 zprávy“ a detail E0c2 u ČEZ (nechat v příloze D) (−280). | • E0a `[0]` `−12,01 %`, GARCH-t `p=0,001` a `[0,+1]` `p=0,080` + valná hromada.<br>• E0b růst volatility `1,14 % → 2,21 %` (`p=0,007 → 0,275`).<br>• E1 neupravené `p=0,103` a `0,051` + křížový odkaz na práh `19,2 %`.<br>• E2 obrat znaménka a E3 `−0,45 %` dle Schwerta (s. 122, 132).<br>• Banky: E1 kladné, E2 `−2,63 %` (SQ `p=0,032`), po Holmovi nic významného (vč. srpna a Erste).<br>• Závěr H1: 5 nezkreslených v OLS, 1 v GARCH-t. |
| **5.2 Rozklad E1** (`L39–52`) | 2 004 | ~1 400 | **−605** | • `L39+46`: sloučit výklad čtvrtečního úniku a pátečního návratu, neopakovat souběh EU ze 3.2 (−220).<br>• `L48`: zhuštit pondělí 10. 10. na 2 věty (−110).<br>• `L50`: zhuštit KB vs. Moneta na 2 věty (−115).<br>• `L52`: 3 věty o exploratornosti zkrátit na 1 větu (−160; detaily v pozn. Tab. 9). | • `+5,50 %`, `−0,58 %`, `−5,20 %`, pondělí `−4,62 %` + cílová cena (Chudoba, 2022).<br>• Volatilita GARCH-t `2,33 % → 3,90 %` (dvojí efekt čtvrtečního skoku!).<br>• Divergence KB `+2,12 %` vs. Moneta `−4,00 %` (portfolio `−0,94 %`). |
| **5.3 H2 a H3** (`L56–66`) | 2 530 | ~1 620 | **−910** | • `L56`: neopisovat všechna 4 čísla H2 z Tab. 3 (uvést klíčová `−6,82` / `−10,63 p. b.` a GARCH-t `p=0,370`/`0,339` + zmínku o *ex ante*) (−180).<br>• **`L58` (436 zn.):** technický výpočet `−6,47` vs. `−7,24` a `+0,67 p. b.` z AR(1) **přesunout do přílohy C (k tab. 12)**, v textu nechat 1 kratičkou větu (−360).<br>• `L62`: E2 a E3 v H2 zkrátit na 2 věty (−160).<br>• `L64–66`: sloučit H3 do jednoho odstavce (−210). | • E1 rozdíl v OLS i *ex ante* významný, v GARCH-t nevýznamný.<br>• **Ekonomická interpretace `L60` (rozdílná míra překvapení) — zachovat!**<br>• Oba významné $F$-testy H3 (`+11,71 p. b.`, `p<0,001` u ČEZ; `−4,27 p. b.`, `p=0,041` u Monety) + strukturální mez E2. |
| **5.4 Ekonomická velikost** (`L70–79`) | 1 228 | ~880 | **−350** | • `L70`: neopisovat detailně Tab. 4 (−130).<br>• `L77`: zkrátit vysvětlení nesčítatelnosti na 1–2 věty (už je v pozn. Tab. 4) (−110).<br>• `L79`: zhuštit přepočet bank o ~110 zn. | • ČEZ: `631,1 mld.`, skutečná změna `−68,9 mld.`, abnormální `−71,7 mld.` (~11 %) u E0a; `−50,8 mld.` u E1.<br>• Nesčítatelnost událostí.<br>• Změna znaménka u bank (`−0,07 %` vs. `+1,9 mld.` kvůli poměru 129,2 vs. 37,0 mld.). |
| **5.5 Vyhodnocení hypotéz** (`L83`) | 501 | **0** *(zrušit)* | **−501** | **Zrušit jako samostatný pododdíl** (duplikuje 5.1, 5.3 i kap. 6); 1–2 věty přechodu dát do úvodu oddílu 5.5 (dříve 5.6) Citlivost závěrů. | Žádná unikátní informace se neztratí — vše je v 5.1, 5.3 a v Závěru kap. 6. |
| **5.6.1 Očekávaný výnos** (`L87–95`) | 1 867 | ~1 100 | **−765** | • `L87`: zkrátit úvod citlivosti na 1–2 věty (−130).<br>• `L91`: sloučit 4 varianty E0a do jednoho souvětí s rozsahem `−11,78 %` až `−12,10 %` vč. Dimsona (−280).<br>• `L93`: zhuštit měnovou kontrolu na 1–2 věty (−185).<br>• `L95`: neopakovat mechanismus PX z 4.1, zhuštit ETF (−170). | • Stabilita E0a (`−11,78 %` až `−12,10 %`, stejných 5 významných v OLS).<br>• Měna (≤ 0,06 p. b., u E3 0,23 p. b.).<br>• PX (`−9,85 %`) a bankovní ETF (30 testů, bez významného poklesu). |
| **5.6.2 Volatilita** (`L104–108`) | 1 273 | ~810 | **−465** | • `L104`: vyhodit návod k výplni bodů a úsečkám v Grafu 4 (stojí přímo v poznámce grafu!) (−320).<br>• `L106–108`: mírně zhuštit formulace (−145). | • Kontrast bodů vs. šířky úseček u E1.<br>• E0a robustní všude; E0b citlivé na chvosty (`0,009` vs. `0,275`); E1 nevýznamné ve všech GARCH.<br>• H2 při E1 do `t = −6` (`p = 0,010` vs. `0,370`). |
| **5.6.3 Placebo a síla** (`L112–125`) | 2 168 | ~1 480 | **−690** | • `L112+119`: sloučit a doplnit „10 ze 69 dnů“ před zmínkou „sedm z deseti v září“ (−230).<br>• `L121+123`: přesunout mikrorozpis „ve všech 4 dnech vs. ve 2 dnech“ do přílohy C (−360).<br>• `L125`: přesunout 1 vysvětlovací větu o prvním kroku Holma do pozn. Tab. 11 (−100). | • ČEZ: `14,5 %` OLS vs. `7,2 %` GARCH-t, 7/10 v září.<br>• Banky: `11,6 %` GARCH-t vs. `8,7 %` OLS (`b ≈ 0`, spodní mez `0,75 %` vs. `1,09 %`), LS `11,6 %`.<br>• **Síla testu: 30 % u −3 % bank, prahy `6,0 %` (banky) a `19,2 %` (ČEZ) u E1!** |
| **5.6.4 Kontrolní firmy** (`L129–131`) | 818 | ~480 | **−340** | Sloučit oba odstavce do jednoho stručného bloku. | • Očekávaná 2 vs. 3 (OLS) a 2 (GARCH-t) před korekcí.<br>• Po korekci jen Moneta u E0a `[0,+1]` `+6,06 %` v OLS (`p=0,001`), v GARCH-t `p=0,184`, bez firemní zprávy (Král, 2022). |
| **CELKEM KAPITOLA 5** | **17 601** | **~11 430** | **−6 170** | **Cíl ~12 000 splněn s rezervou ~570 znaků!** | **100 % analytické i ekonomické hodnoty zachováno.** |

### Kontrola celkového rozpočtu 16 normostran (28 800 znaků) po úpravách

| Kapitola | Doporučený rozsah (zn.) | Normostrany | Poznámka |
|---|---:|---:|---|
| 1. Úvod a hypotézy | 2 200 | 1,22 | Nově napsat |
| 2. Dosavadní poznatky | 3 300 | 1,83 | Ponechat (~3 295 zn.), jen věcně a číselně zkvalitnit |
| 3. Daň a časová osa událostí | 2 700 | 1,50 | Současných 2 713 zn. (drobné zkrácení o 20–50 zn.) |
| 4. Data a metodika | 5 600 | 3,11 | Současných 5 646 zn. |
| 5. Výsledky (vč. Citlivosti) | 11 400–11 600 | 6,33–6,44 | Po krácení podle tabulky výše |
| 6. Diskuse a závěr | 3 500–3 600 | 1,94–2,00 | Posílená ekonomická syntéza + závěr |
| **Celkem** | **~28 700–28 800** | **≤ 16,00** | Přesně pod stropem s vyváženým profilem práce |

---

## 5. Doporučený obsah a stavba nenapsaných kapitol 1 a 6

### Kapitola 1: Úvod a hypotézy (~2 200 znaků)

Nepřepisujte osnovu mechanicky — kapitola 1 má v několika odstavcích čtenáře *získat* a vyčistit pojmy pro zbytek práce:

1. **Odstavec 1 — Ekonomický paradox jako háček (~450 zn.):** Nezačínejte obecnou učebnicovou frází. Otevřete přímo kontrastem: *když Poslanecká sněmovna v listopadu 2022 schválila 60% přirážku k dani z příjmů pro energetiku a velké banky, akcie ČEZ se za tento den téměř nepohnuly; naproti tomu už po červnové televizní anketě, v níž daň teprve připustily koaliční strany, ztratil ČEZ přes desetinu tržní hodnoty.* Položte z toho plynoucí problém: jak měřit dopad postupně vznikající daně na akcionáře a jak odlišit skutečnou reakci od běžného neklidu v krizovém roce?
2. **Odstavec 2 — Výzkumná otázka a vymezení souboru (~400 zn.):** Přesně vymezte výzkumnou otázku na **ČEZ, Komerční banku (KB) a MONETA Money Bank (Monetu)** — **zde poprvé zaveďte zkratky `KB` a `Moneta` (a případně `Burza cenných papírů Praha (BCPP)`!)**, aby je kapitoly 2–4 mohly čistě používat bez duplicit. Vymezení na tři pražské tituly vysvětlete jako vědomou obranu proti nepodloženému zobecňování na celé odvětví.
3. **Odstavec 3 — Hypotézy H1–H3 s pevnou ekonomickou oporou (~750 zn.):**
   - **H1:** Klíčové zprávy vyvolají u dotčených titulů záporné abnormální výnosy (pokles očekávaných budoucích zisků a dividend).
   - **H2:** ČEZ bude při společných zprávách reagovat záporněji než portfolio bank — **ekonomicky zdůvodnit** kombinací dvojího zásahu (windfall tax + cenové stropy elektřiny), nižší přenositelnosti daně na spotřebitele u burzovně tvořené ceny elektřiny oproti bankám a vyšších očekávaných relativních dopadů na ziskovost ČEZ (nikoli klamným srovnáním absolutních miliard za celé sektory!).
   - **H3 (otevřeně označit jako doplňkovou / exploratorní):** Neoficiální politická vyjádření vyvolají zápornější reakci než formální legislativní kroky (větší míra překvapení, přičemž překvapivost samostatně neměříte a testovatelný průnik společných zpráv je úzký).
   - Jednou větou uvést, že „silnější“ u H2 a H3 znamená *zápornější* výnos se znaménkem.
4. **Odstavec 4 — Přínos, hlavní výsledek a stavba práce (~600 zn.):** Vymezit přínos vůči Uvírové (2024) a Seeuwsovi (2025) (spojení celé časové osy od června do listopadu s očištěním o trh, přidání ČEZ, citlivost na volatilitu). Jednou větou naznačit hlavní zjištění (silný a robustní červnový propad ČEZ; citlivost říjnové reakce a H2 na volatilitu; neprůkaznost u bank při nízké síle testů) a uzavřít jednovětou mapou kapitol 2–6.

### Kapitola 6: Diskuse a závěr (~3 500–3 600 znaků)

Místo rozdrobení na tři „recenze po jednotlivých autorech“ (jak navrhuje `OSNOVA.md` v 6.1–6.3) doporučuji **tematickou diskusi** (6.1–6.3, ~2 700 zn.) a **úderný závěr** (6.4, ~850 zn.):

- **6.1 Načasování a míra překvapení: české studie v kontextu výsledků (~950 zn.):**
  - *Srovnání se Seeuwsem (2025, s. 27, tab. 5.5):* Pro hlasování 4. 11. 2022 (`[-1, +1]`) hlásí CAAR KB a Monety `+1,01 %` (CAPM, průřezový $t$-test $p=0{,}0130$, Wilcoxon $p=0{,}5000$) a `+0,94 %` (FF3); náš průměr individuálních CAR v OLS je `+1,43 %` a portfolio `+1,44 %` ($p=0{,}450$). Vyložte *ekonomický i metodický smysl shody*: oba výpočty potvrzují mírně kladný pohyb při schválení, avšak (i) do okna spadají výsledky KB a Erste a zasedání ČNB, a (ii) průřezový $t$-test ze dvou podobně se pohybujících bank podhodnocuje nejistotu oproti časovému testu z historie portfolia.
  - *Srovnání s Uvírovou (2024, s. 64 a 71):* Její teze o silnějším dopadu předběžných zpráv sedí na kontrast června a listopadu u ČEZ i na směr jednodenních kontrastů E2 vs. E1/E3 u bank, avšak po očištění o trh a korekci nelze z jednoho zkresleného dne (E2) oddělit povahu sdělení od jeho obsahu.
- **6.2 Proč banky reagovaly slaběji než ČEZ a zahraniční paralely (~950 zn.):**
  - *Srovnání s Itálií a Británií:* De Vito et al. (2023) uvádějí pro 16 italských bank v `[-1, +1]` cca `−3 %` po zcela nečekaném srpnovém oznámení; v Česku u E1 činí třídenní CAR portfolia `−0,94 %`, ale za průměrem se skrývá protichůdný pohyb KB (`+2,12 %`, podpořené čerstvým návrhem mimořádné dividendy) a Monety (`−4,00 %`). U ČEZ činí tržně očištěný výnos `[-1, +1]` `−7,88 %` u E0b a `−3,24 %` u E1 oproti průměru `−6 %` u 27 britských ropných/plynárenských firem (Allee et al., 2024) — porovnáváte jednu firmu se sektorovým průměrem.
  - *Ekonomická vysvětlení rozdílu mezi ČEZ a bankami:* (i) v říjnu už trh se zdaněním bank počítal od srpna, kdežto u ČEZ trvala do 6. 10. naděje na výjimku; (ii) ČEZ čelil současně evropským cenovým stropům i národní 60% přirážce a nemohl daň přenést na burzovní cenu elektřiny; (iii) banky měly prostor částečně tlumit zátěž v maržích či účetně/daňově (Uvírová, 2024, s. 67–69; Capelle-Blancard & Havrylchyk) — a k tomu měly naše testy u bank jen ~30% sílu zachytit reálný pokles o 3 %.
- **6.3 Metodologická lekce a meze výkladu (~800 zn.):**
  - Pojmenovat jádro zjištěného ekonometrického *trade-offu*: klasický OLS selhává v turbulentním roce 2022 směrem k falešným zamítnutím ($14{,}5\,\%$ placebo dnů u ČEZ), kdežto GARCH-t s Holmem ze 40 testů po velkém předchozím šoku sráží sílu testu (práh $19{,}2\,\%$ u E1) a u bank trpí na $b \approx 0$ ($11{,}6\,\%$ placebo dnů).
  - Stručně shrnout klíčová omezení: malý počet titulů ($N = 3$) bez možnosti průřezové identifikace daňové zátěže, nemožnost rozlišit vnitrodenní zprávy z denních závěrů, souběžné regulace (státní kontrola ČEZ, stropy EU), a *ex post* volba GARCH-t jako rozhodující specifikace.
- **6.4 Závěr (~850 zn.):**
  - Přímá, věcná odpověď na výzkumnou otázku a na H1 (částečná podpora: červnový propad ČEZ `−12,01 %` / `−71,7 mld. Kč`, u bank bez průkazu při nízké síle), H2 (ekonomicky velký říjnový rozdíl, ale v rozhodující specifikaci neprůkazný) a H3 (neprokazatelná z jediného zkresleného dne).
  - Silná závěrečná pointa (převzít a vybrousit myšlenku z `OSNOVA.md:250`): rozklad říjnového oznámení ukazuje, že u postupně připravovaných daní rozhoduje o velikosti i statistické průkaznosti reakce to, jaké informace a výkyvy už trh započítal těsně před otevřením sledovaného okna.

---

## 6. Ukázkové přepisy („před a po“)

### Přepis 1: Kapitola 2, oddíl 2.2 (`02:13–15`) — čísla, oprava ekonomického zdůvodnění H2 a plynulost

**PŘED (~1 190 znaků, bez čísel, s ekonomicky slabým odvozením H2 a nesouladem verzí v citacích):**
> Nejsnáze se datuje daň, kterou trh nečekal. Za takovou považují De Vito et al. (2023, rukopis, s. 2–7) italské oznámení ze srpna 2023. Šestnáct bank po něm podle tržního modelu za tři dny v průměru ztratilo a pokles rostl s očekávanou zátěží. Zápornou reakci našly i studie s jiným srovnáním či odvětvím. Čtyři banky zasažené australským odvodem ztrácely vůči domácímu trhu i světovému bankovnímu indexu (Chronopoulos et al., 2019, tab. 1–2). Za trhem zaostalo v průměru i 27 britských ropných a plynárenských firem, jejichž výnosy autoři očistili pouhým odečtením trhu (Allee et al., 2024, s. 2–3).
>
> Reakce se přitom liší podle toho, koho daň skutečně zatíží. Po oznámení ve Španělsku a Itálii klesaly z bank eurozóny výrazněji ty přímo dotčené (Martins, 2025, abstrakt). Ani ony však nemusí nést celý náklad. Maďarské banky přenesly daň z aktiv hlavně na klienty s nejméně pružnou poptávkou, například na domácnosti (Capelle-Blancard & Havrylchyk, 2017, pracovní verze, s. 3). Pokud s podobným přenosem investoři počítají, může být pokles bankovních akcií mírnější. V Česku měla větší část výnosu daně připadnout na energetiku než na banky (kapitola 3), a H2 proto u ČEZ předpokládá zápornější reakci.

**PO (~1 240 znaků — konkrétní řádové hodnoty, ekonomicky čisté zdůvodnění H2, přesná interpretace Maďarska, plynulejší věty; pozn.: citace `devito2023` a `capelleblancard2013` upraveny podle varianty B v auditu, v případě přístupu k publikovaným PDF doplnit jejich strany):**
> Nejsnáze se daňový šok zachycuje u opatření, které investoři nepředvídali. Takový charakter mělo nečekané italské oznámení ze srpna 2023, po němž šestnáct tamních bank za tři dny podle tržního modelu ztratilo v průměru zhruba $3\,\%$ a pokles rostl s očekávanou daňovou zátěží (De Vito et al., 2023, s. 2–4, 6–7 a 19–20). Podobně výrazné ztráty dokumentují i studie s odlišnou metodikou či odvětvím: čtyři banky zasažené australským odvodem přišly za týden o více než $5\,\%$ hodnoty vůči domácímu trhu i světovému bankovnímu indexu (Chronopoulos et al., 2019, tab. 1–2) a 27 britských ropných a plynárenských firem zaostalo za trhem v průměru o $6$ až $7\,\%$ (Allee et al., 2024, s. 2–3).
>
> Rozsah reakce přitom závisí jak na přímém dopadu daně, tak na schopnosti firem část zátěže přenést. Po španělském a italském oznámení oslabovaly z bank eurozóny výrazněji ty přímo zdaněné (Martins, 2025, abstrakt), avšak ani přímý poplatník nemusí nést celý náklad. V Maďarsku dokázaly velké banky přenést část odvodu z aktiv na méně pružné klienty — zejména na domácnosti se stávajícími hypotékami, u nichž šlo sazby jednostranně upravit (Capelle-Blancard & Havrylchyk, 2013, s. 12–13). Přestože u daně ze zisku bývá takový přenos slabší než u bilančního odvodu, mohly české banky dopad částečně tlumit maržemi či daňovou optimalizací, zatímco ČEZ čelil souběhu mimořádné daně s evropským cenovým stropem při burzovní tvorbě ceny elektřiny (kapitola 3). Hypotéza H2 proto u ČEZ očekává zápornější reakci než u bank.

*Co se zlepšilo:* Text najednou dává čtenáři měřítko (`3 %`, `>5 %`, `6–7 %`), opravuje klamnou úvahu o sektorových miliardách, poctivě odlišuje maďarskou daň z aktiv (a stávající hypotéky) od české daně ze zisku, zbavuje se těsné parafráze Highlights a místo sekání vět na 8slovné útržky staví přirozenou ekonomickou argumentaci.

---

### Přepis 2: Kapitola 5, oddíl 5.1 (`05:14–27` — letní zprávy a říjnové oznámení ČEZ) — ukázka krácení o 50 % bez ztráty obsahu

**PŘED (~2 315 znaků, 5 odstavců — opisuje Tabulku 3 a dlouze počítá $35 \times 0{,}051$):**
> *Letní zprávy o energetice.* Po červnové anketě České televize (E0a) činil jednodenní AR ČEZ $-12{,}01\,\%$ podle OLS a $-11{,}90\,\%$ podle GARCH-t. V obou modelech je pokles statisticky významný i po korekci, v GARCH-t s $p=0{,}001$. Ke snížení ceny akcie přitom může stačit už to, že investoři považují budoucí zdanění za pravděpodobnější. I když ještě neznají sazbu, mohou očekávat, že z mimořádných zisků zbude akcionářům méně. Cenu ČEZ přitom mohla ovlivnit i souběžná debata o státní kontrole výroby elektřiny (kapitola 3).
>
> Za dvě seance už záleží na volbě modelu. Část ztráty se totiž do úterního závěru vyrovnala, takže dvoudenní CAR činil v OLS $-8{,}05\,\%$ a v GARCH-t $-7{,}85\,\%$. V OLS zůstává pokles statisticky významný, zatímco v GARCH-t se po korekci zvyšuje $p$ z $0{,}002$ na $0{,}080$. Dvoudenní okno navíc zahrnuje valnou hromadu ČEZ, přestože samotný výsledek hlasování o dividendě před závěrem obchodování znám nebyl (kapitola 3).
>
> Po srpnovém výroku premiéra (E0b) přetrvala ztráta ČEZ i ve druhé seanci. Za první den činil AR v OLS $-7{,}46\,\%$ a v GARCH-t $-7{,}38\,\%$. Předpověď denní volatility ČEZ v GARCH-t však vzrostla z červnových $1{,}14\,\%$ na $2{,}21\,\%$. Menší propad tak připadl na podstatně neklidnější období. V OLS je i po korekci statisticky významný, kdežto v GARCH-t se jednodenní $p$ po úpravě za celou rodinu H1 zvýšilo z $0{,}007$ na $0{,}275$.
>
> *Od návrhu ke schválení.* Po říjnovém oznámení parametrů daně (E1) ztrácel ČEZ dvě seance po sobě. Podle OLS činil AR za první den $-6{,}08\,\%$ a CAR za oba dny $-10{,}70\,\%$. Oba poklesy jsou v OLS statisticky významné i po korekci. V GARCH-t se odhady liší jen mírně, za první den činí $-6{,}06\,\%$ a za oba dny $-10{,}62\,\%$. Po prudkém čtvrtečním růstu však model počítá s větším kolísáním. Oba poklesy jsou proto v GARCH-t statisticky nevýznamné už před korekcí ($p=0{,}103$ za první den a $p=0{,}051$ za oba dny).
>
> Proč přitom tabulka 3 uvádí u ČEZ v obou oknech E1 po korekci v GARCH-t dokonce $p=1{,}000$? Vysvětlení nabízí dvoudenní výsledek. Seřadí-li se 40 testů H1 podle neupravených $p$-hodnot od nejnižší, tento výsledek je šestý (příloha A, tabulka 5). Včetně něj zbývá v pořadí ještě 35 testů, takže se tímto počtem násobí původní hodnota $0{,}051$. Součin přesahuje jedničku, a proto se upravená hodnota zastaví na této horní hranici. Ani tak vysoké $p$ neznamená jistotu, že daň neměla na cenu vliv.

**PO (~1 140 znaků, 2 hutné odstavce — úspora ~1 175 znaků = 51 %!):**
> *Letní zprávy o energetice.* Největší jednodenní propad ČEZ přinesla už červnová anketa (E0a) s AR $-12{,}01\,\%$ v OLS (tabulka 3), statisticky významným i po korekci v GARCH-t ($p=0{,}001$). Ke stlačení ceny tak stačil samotný růst pravděpodobnosti budoucího zdanění ještě před známou sazbou, třebaže v pozadí běžela i debata o státní kontrole elektráren (kapitola 3). Ve dvoudenním okně, kam už zasáhla valná hromada, se část ztráty vyrovnala na $-8{,}05\,\%$ a upravené $p$ v GARCH-t vzrostlo z $0{,}002$ na $0{,}080$. Po srpnovém výroku premiéra (E0b) ztráta přetrvala i druhou seanci ($-7{,}46\,\%$ první den), jenže předpověď volatility v GARCH-t mezitím vyskočila z červnových $1{,}14\,\%$ na $2{,}21\,\%$. Stejný pokles tak v neklidnějším prostředí ztratil po korekci průkaznost ($p=0{,}007$ před korekcí, $0{,}275$ po ní).
>
> *Od návrhu ke schválení.* Po říjnovém oznámení parametrů (E1) ztrácel ČEZ dvě seance po sobě (CAR $-10{,}70\,\%$ v OLS, po korekci významný v obou oknech), avšak prudký čtvrteční růst zvedl v GARCH-t očekávané kolísání natolik, že obě okna zůstala nevýznamná už před korekcí ($p=0{,}103$ a $0{,}051$, po násobení zbývajícími 35 testy v Holmově kroku $p=1{,}000$; příloha A, tabulka 5). Jak ukazuje oddíl 5.6.3, jednodenní práh zamítnutí zde dosahuje $19{,}2\,\%$, takže ani $p=1{,}000$ neznamená nulový dopad daně.

*Co se zlepšilo:* Poloviční rozsah, nula duplicitního opisování sloupců OLS a GARCH-t z Tabulky 3, vysvětlení $p = 1{,}000$ vyřízeno jednou přesnou vsuvkou místo celého odstavce a navíc propojeno s kritickým prahem $19{,}2\,\%$!

---

### Přepis 3: Kapitola 5, oddíl 5.6.1 a 5.6.2 (`05:91–108`) — ukázka krácení citlivosti bez ztráty argumentu

**PŘED (~2 848 znaků, 6 odstavců):**
> *(5.6.1)* Stabilitu červnového výsledku lze posoudit na variantách, které mění období odhadu nebo způsob zachycení pohybu trhu. Při zkrácení odhadovacího okna na 120 dnů činil jednodenní AR ČEZ po anketě (E0a) $-12{,}06\,\%$. Při použití samotného roku 2021 je to $-11{,}95\,\%$. Ani po vypuštění kladné konstanty se ztráta příliš nezmenší ($-11{,}78\,\%$). Pro případ, že pražské kurzy zachycují část evropského vývoje až následující den, byla použita i omezená varianta postupu, který popisuje Dimson (1979, s. 203–204). Po přidání výnosu indexu z předchozí seance se odhad změnil na $-12{,}10\,\%$ (příloha D, tabulka 16).
>
> Ve všech těchto variantách OLS zůstává po korekci statisticky významných stejných pět poklesů ČEZ v oknech bez označeného souběhu zpráv. Malý vliv má také měna indexu, neboť největší změna jednodenního AR po přepočtu do korun činí u letních a říjnových zpráv přibližně $0{,}06\text{ p. b.}$ Nejvíce se odhad mění při listopadovém hlasování (E3), a to o $0{,}23\text{ p. b.}$ I zde zůstává reakce blízká nule (příloha D, tabulka 17).
>
> Větší rozdíl vzniká při použití domácího indexu PX. Část červnového propadu ČEZ pak model přičte vývoji trhu (oddíl 4.1) a AR ČEZ se zmírní na $-9{,}85\,\%$. Stejný mechanismus může u ostatních titulů zdánlivě zlepšit výsledek, protože klesá výnos, s nímž se srovnávají. Pro srovnání s bankami v zahraničí byl použit také burzovně obchodovaný fond (ETF) sledující evropské banky. Ani vůči odvětví není pokles portfolia bank po korekci statisticky významný. Tato varianta H1 zahrnuje jen 30 testů, protože se týká výhradně bank (příloha D, tabulka 18).
>
> *(5.6.2)* V grafu 4 leží body pro tutéž událost většinou blízko sebe, délka úseček se však mezi modely výrazně liší. Zvlášť dobře je to vidět po říjnovém oznámení (E1), kdy odhady zůstávají podobné i při podstatně větší nejistotě v modelech GARCH. Statistickou významnost po korekci ukazuje výplň bodu. I když úsečka neprotíná nulu, může být bod prázdný, protože úsečky korekci nezohledňují a v GARCH-t navíc neodpovídají přesným kvantilům prediktivního rozdělení.
>
> Jednodenní červnový pokles (E0a) je statisticky významný ve všech zobrazených variantách. U srpnové reakce (E0b) už záleží i na tom, jak často model připouští mimořádně velké odchylky. V GARCH s normálním rozdělením činí po korekci pro první den $p=0{,}009$, v GARCH-t s těžšími chvosty $p=0{,}275$. Při říjnovém oznámení (E1) není pokles ČEZ po korekci statisticky významný v žádné ze zkoumaných variant GARCH.
>
> U rozdílu ČEZ a bank se při E1 závěr mění i v rámci téhož modelu. Jestliže se předpověď v GARCH-t opře pouze o údaje do $t=-6$, je rozdíl statisticky významný v obou oknech (v obou po korekci $p=0{,}010$, příloha C, tabulka 10). Předpověď tak pomíjí pět posledních seancí včetně čtvrtečního růstu ČEZ. Pro posouzení překvapení po zveřejnění návrhu je podstatné, že před páteční seancí už byl tento výkyv znám.

**PO (~1 660 znaků — úspora ~1 190 znaků = 42 %!):**
> *(5.5.1)* Odhad červnového propadu ČEZ (E0a) zůstává mimořádně stabilní napříč volbami tržního modelu: při zkrácení odhadovacího okna na 120 dnů, posunu na rok 2021, vypuštění kladné konstanty i přidání zpožděného tržního výnosu podle omezené varianty postupu, jejž popisuje Dimson (1979, s. 203–204), se jednodenní AR pohybuje v úzkém rozpětí $-11{,}78\,\%$ až $-12{,}10\,\%$ a v OLS zůstává významných stejných pět nezkreslených poklesů ČEZ (příloha D, tabulka 16). Zanedbatelný je i vliv měny indexu — přepočet do korun mění odhady letních a říjnových zpráv nejvýše o $0{,}06\text{ p. b.}$ a při E3 o $0{,}23\text{ p. b.}$ (příloha D, tabulka 17).
>
> Znatelně se odhad posouvá až při náhradě evropského trhu domácím indexem PX, který kvůli vysoké váze ČEZ (oddíl 4.1) zmírní jeho červnový AR na $-9{,}85\,\%$ a ostatním titulům pokles trhu opticky vylepší. Ani srovnání bank s evropským bankovním fondem ETF (EXV1.DE, 30 testů v H1) nepřináší po korekci žádný statisticky významný pokles portfolia (příloha D, tabulka 18).
>
> *(5.5.2)* Graf 4 ukazuje, že zatímco bodové odhady pro tutéž událost leží blízko sebe, délka úseček nejistoty se mezi modely dramaticky rozchází — nejzřetelněji u E1. Jednodenní červnový pokles (E0a) obstojí ve všech variantách, kdežto u srpnového výroku (E0b) rozhoduje už tloušťka chvostů rozdělení (po korekci $p=0{,}009$ v normálním GARCH oproti $0{,}275$ v GARCH-t) a u říjnového oznámení (E1) neprojde žádná varianta GARCH. U rozdílu ČEZ a bank (H2) při E1 se závěr obrací i v rámci téhož modelu: opře-li se GARCH-t jen o údaje do $t=-6$ (mimo čtvrteční skok ČEZ), vychází rozdíl v obou oknech po korekci významný ($p=0{,}010$; příloha C, tabulka 10). Pro vyhodnocení pátečního překvapení je však podstatné, že čtvrteční výkyv už byl trhu předem znám.

---

## 7. Prioritní checklist před odevzdáním

1. **Opravit chyby z [auditu citací](audit_citaci.md):** stranu ČEZ `s. 20 → s. 16` (`05:75`, `prilohy:135`), autory `fio2022` (Chudoba) a `fio2022e` (Král), `Redakce Patria.cz → Patria.cz`, nesoulad verzí `devito2023` a `capelleblancard2017` (a opravit maďarskou formulaci), rozdělit citace `gelbach2013` v `04:37` a `04:50`, opravit věcný popis 19. 8. (`ctk2022a`) a `mf2022`/`mf2022b` v kap. 3, zrušit `\AtEveryCitekey{\clearname{shortauthor}}` (nebo rozepsat všechny zkratky před první citací) a doplnit datové zdroje (`pse.cz`, `EXV1.DE`, `EXSA.DE`, `EURCZK=X`).
2. **Opravit ekonomické odvození H2 v kapitole 2 (`02:15`)** a doplnit do 2.2–2.3 řádová čísla citovaných studií.
3. **Napsat kapitolu 1** (otevřít paradoxem červen vs. listopad, zavést zkratky `KB` a `Moneta`, poctivě zařadit H3 jako exploratorní) a smazat druhé zavedení `KB` v `04:3` i dočasné `\clearpage` v `main.tex:128`.
4. **Napsat kapitolu 6** v tematické stavbě (časování a české práce → asymetrie ČEZ vs. banky a zahraničí → metodické *trade-off* OLS vs. GARCH-t a omezení → závěr).
5. **Teprve nakonec provést závěrečné krácení kapitoly 5** podle plánu v oddílu 4 (~6 100 znaků), přesně na míru zbývajícímu prostoru do stropu 28 800 znaků.
