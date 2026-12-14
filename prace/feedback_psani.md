# Zpětná vazba k psaní: kapitoly 6 (Výsledky) a 7 (Citlivost závěrů)

Posuzovány jsou soubory `prace/kapitoly/06_vysledky.tex`, `prace/kapitoly/07_citlivost.tex` a přeložená verze v `prace/main.pdf` (včetně navazujících tabulek, grafů, poznámek, citací a příloh) v kontextu `OSNOVA.md`, `CLAUDE.md` a `literatura/poznamky/`.

---

## 1. Celkové hodnocení

Po metodické a obsahové stránce má text mimořádně pevné základy: je vidět disciplinovaná práce s daty, poctivé rozlišení mezi plánovanými a dodatečnými kroky, velmi pěkně zpracované tabulky a grafy i chvályhodná snaha vysvětlovat pokročilé ekonometrické pojmy (ARCH, GARCH-t, Holmovu korekci) srozumitelnou češtinou. Jako oponent na VŠE bych okamžitě ocenil, že autor nepřehání sílu svých závěrů, neplete si statistickou nevýznamnost s nulovým efektem a poctivě přiznává souběžné zprávy i nízkou sílu testů.

Jako **odborný text ke čtení** ale obě kapitoly zatím znějí spíš jako převedené poznámky z osnovy nebo defenzivní protokol pro oponenta než jako plynulá empirická studie. Vaše vlastní diagnóza je přesná – a čísla ji potvrzují: v kapitole 6 má průměrná věta jen **11,0 slova** (69 % vět má nejvýše 12 slov, téměř třetina nejvýše 8 slov a nejdelší věta v celé kapitole má 22 slov) a text je rozdrobený do 30 krátkých odstavců. K tomu přistupují další tři zásadní problémy, které čtení brzdí ještě víc než samotná délka vět: (1) systematické nahrazování standardního pojmu *statisticky významný* slovem *průkazný* (16× v obou kapitolách oproti 0 výskytům slova *významný*), což je nejen jednotvárné, ale místy i věcně zavádějící; (2) přehnaně defenzivní tón, kdy téměř každý odstavec končí metodickou výhradou, a ztrácí se tak samotný ekonomický příběh reakce trhu na windfall tax; (3) nejasná dělba práce s dosud nenapsanými kapitolami 3 a 5, kvůli níž kapitola 6 vysvětluje metodiku i zpravodajský kontext, zatímco kapitola 7 je na 350 slovech příliš úsporná a nechává bez vysvětlení klíčové slabiny (např. proč GARCH-t u bank v placebo dnech zamítá častěji než OLS).

Pokud text provzdušníte plynulejšími souvětími, doplníte vlastní ekonomický výklad tam, kde dnes zůstává jen strohé konstatování čísel, a sjednotíte terminologii i odkazy, půjde o výrazně nadprůměrnou semestrální práci.

---

## 2. Nejdůležitější změny seřazené podle dopadu

### 1. Odstranit telegrafický styl a rozdrobené odstavce (spojovat věty do logických vztahů)
V současné podobě vedle sebe stojí izolované jednoduché věty bez jasné hierarchie příčiny, následku a kontrastu (typicky v 6.3 pět krátkých odstavců po 2–5 krátkých větách). Čtenář si musí souvislosti domýšlet sám. Řešením není psát dlouhé úřednické věty, ale **střídat rytmus**: vztah mezi příčinou, výsledkem a omezením zachytit v jednom přehledném souvětí (18–26 slov se spojkami *zatímco, přestože, jelikož, takže, což*) a pointu uzavřít kratší větou (8–12 slov). Odstavce by měly mít jednu nosnou myšlenku a zhruba 4–7 vět, nikoli dvě věty po 9 slovech.

### 2. Vrátit do textu pojem „statisticky významný“ místo nadužívaného „průkazný“
V obou kapitolách se ani jednou neobjevuje výraz *statisticky významný / nevýznamný*, zatímco *průkazný / neprůkazný* se vyskytuje 16× (a k tomu 4× *prokázal / neprokázal*). V české ekonometrii je *statisticky významný* základní odborný termín. Slovo *průkazný* nese silnější epistemický význam („prokazující jev“) – použít ho pro zamítnutí nulové hypotézy v modelu OLS před korekcí nebo v kontrolní skupině (*„Ze 40 testů byly před korekcí průkazné tři v OLS“*, oddíl 7.4) je věcně nešťastné, protože právě 2–3 falešně pozitivní testy ze 40 se čekají čistou náhodou. Používejte *statisticky významný* pro výsledek testu ($p < 0{,}05$) a *průkazný / přesvědčivý* si nechte jen pro celkové věcné vyhodnocení hypotéz.

### 3. Posílit ekonomickou interpretaci a vyvážit defenzivní tón
V obou kapitolách je patrná velká opatrnost – téměř každý odstavec končí brzdou (*„není důkazem“, „výklad komplikuje“, „příčina zůstává otevřená“, „nelze připsat“, „neurčují“*). Metodická poctivost je velká přednost práce, ale v této dávce přebíjí ekonomický výklad. Čtenář-ekonom se dozví, proč si ničím nelze být jist, ale málo se dozví, **co výsledky říkají o fungování finančního trhu**: proč trh odepsal 71,7 mld. Kč už po letní politické anketě (diskontování pravděpodobnosti budoucího zdanění u firmy s viditelnými mimořádnými zisky), proč listopadové schválení téměř nepohnulo cenou (zapracování očekávání do cen předem), proč se reakce KB a Monety rozcházely a co řádově znamená 71,7 či 50,8 mld. Kč v kontextu velikosti ČEZ a odhadovaného výnosu daně. Opatrnost patří do věty o mezích výkladu, nikoli jako náhrada samotného výkladu.

### 4. Zpřístupnit logiku GARCH-t, upravených $p$-hodnot ($p = 1{,}000$) a párování OLS/GARCH-t
Pro čtenáře se základy ekonometrie z kurzu (bez GARCH a Holma) vznikají v textu tři zádrhely:
- **Párování čísel z různých modelů v jedné závorce:** V 6.2 a 6.4 uvádíte bodový odhad z OLS a hned za ním v závorce $p$-hodnotu z GARCH-t – např. *„AR ČEZ −12,01 % ($p = 0{,}001$)“* (pro GARCH-t je ale AR −11,90 %, v OLS je $p < 0{,}001$) nebo *„o 6,82 procentního bodu ($p = 0{,}370$)“* (GARCH-t odhad je −7,24 p. b.). Přestože je toto pravidlo zmíněno o dvě strany dříve v 6.1, na první pohled to vypadá jako chyba přepisu. Vždy buď uveďte oba odhady (u hlavních čísel), nebo u $p$-hodnoty v závorce explicitně připište model ($p_{\text{GARCH-t}} = 0{,}370$).
- **Nevysvětlené $p = 1{,}000$ u velkých poklesů:** Čtenář, který nezná upravené $p$-hodnoty z Holmovy korekce, nepochopí, jak může mít pokles ČEZ o −10,70 % hodnotu $p = 1{,}000$. Chybí přitom klíčová informace, že **před korekcí** bylo u E1 [0, +1] v GARCH-t $p = 0{,}051$ (a u E0b [0] dokonce $p = 0{,}007$), a že násobení počtem testů v rodině o 40 testech s ořezáním na jedničku posune i hraniční či pod-5% hodnotu k $1{,}000$.
- **Rozdíl u LS v tabulce 2:** V tabulce 2 má v GARCH-t ČEZ −6,06 %, portfolio bank +0,41 %, ale jejich rozdíl `ČEZ − portfolio bank` činí −7,24 p. b. (nikoli −6,47). Pozorný oponent to spočítá z hlavy a bude se ptát na chybu. Jedna věta v 6.4 (nebo poznámka pod tabulkou 2), že řada LS má vlastní parametry GARCH-t a autoregresní člen AR(1) přenášející čtvrteční růst, tomu úplně předejde.

### 5. Vyřešit dělbu práce mezi kapitolami 3, 5, 6 a 7 a hlídat rozsah 12–15 stran
Kapitola 6 vznikla jako první, a proto si do sebe vtáhla i věci, které patří do metodiky (definice GARCH-t s citacemi Bollersleva, definice Holmovy korekce s citací Holma, chronologie dodatečných úprav plánu v 6.1) a do kapitoly 3 (opakované vyprávění obsahu jednotlivých zpráv v 6.2). Až dopíšete kapitoly 3 a 5, vznikne nepříjemná duplicita. Navíc už teď mají kapitoly 6 a 7 v `main.pdf` dohromady zhruba **7 stran** (oproti 5 stranám plánovaným v `OSNOVA.md`), takže při limitu 12–15 stran na celou práci je každá zbytečně zdvojená pasáž drahá. Z 6.1 přesuňte metodické definice do kapitoly 5 a v 6.1 nechte jen krátké přemostění od diagnostiky k volbě rozhodujícího modelu; v 6.2 události jen stručně připomínejte, nerozepisujte znovu jejich zpravodajský obsah (ponechte jen konkrétní souběžné zprávy a vnitrodenní kontext důležitý pro výklad čísel).

### 6. Doplnit chybějící obsah v diagnostice (6.1) a klíčová nedopovězená místa v kapitole 7
- **V 6.1** neodpovídá text požadavku z kurzu (`CLAUDE.md` / `OSNOVA.md`) ani tomu, co je v tabulce 1: z pěti řad a pěti diagnostických testů komentujete jen ČEZ ($R^2$, $\alpha$), ARCH LM a JB. Úplně chybí komentář k **Breuschovu–Paganovu testu** (heteroskedasticita zamítnuta u 4 z 5 řad), k **Durbinovu–Watsonovu testu** u rozdílové řady `ČEZ − banky` ($p = 0{,}004$, takže pozdější zmínka o AR(1) v 6.4 spadne z nebe), k **ADF testu** (alespoň odkaz na kapitolu 4 / přílohu D) i ke srovnání bet a volatility bank a ČEZ. V celé kapitole 6 také vůbec nezmiňujete **neparametrický SQ test**, přestože figuruje v přílohách i v grafu 4.
- **V kapitole 7** je text příliš heslovitý (350 slov na 4 podkapitoly a 2 velké grafy). Nejvíc bolí **oddíl 7.3**: konstatujete, že u bank GARCH-t v placebo dnech zamítal častěji než OLS, ale neuvádíte čísla (11,6 % vs. 8,7 % v červnu–prosinci 2022), nevysvětlujete ekonometrickou příčinu ($b \approx 0$ → model sklouzává k bezpaměťovému ARCH(1), takže po klidném dni klesne předpověď volatility k dolní mezi 0,75 %, a těžké chvosty při nízkém $\nu$ zúží 5% kritickou mez bez korekce) a neříkáte čtenáři to nejdůležitější – že to **nemění** závěr o nevýznamnosti bank v H1 (banky nevycházejí ani v OLS, SQ či ex ante). Stejně tak u **síly testu** uvádíte jen OLS (30 % pro −3 % u bank), ale opomíjíte dramatické prahy pro rozhodující **GARCH-t** z tabulky 10 (19,2 % pro ČEZ a 6,0 % pro portfolio bank u E1 v prvním kroku Holma), které přitom přímo vysvětlují nevýznamnost E1!

### 7. Opravit a zpřesnit odkazy do příloh, poznámky pod tabulkami a sjednocení grafů
- **Chybějící tabulka za odkazem:** V oddílu 7.1 odkazujete u „přepočtu indexu na koruny“ na `(příloha D)`, jenže tabulka měnové citlivosti (`final_priloha_mena`) je v `prilohy.tex` zakomentovaná uvnitř `\iffalse` a v `main.pdf` vůbec není!
- **Nejednotné odkazy na přílohové tabulky a grafy:** V 7.3–7.4 píšete `(graf 5)`, `(tabulka 10)`, `(tabulka 11)` bez uvedení, že jde o přílohu C či D (v hlavním textu přitom končí tabulky číslem 3). Čtenář je bude marně hledat na okolních stranách.
- **Neúplné poznámky pod tabulkami a grafy:** Tabulka 1 v poznámce neuvádí délku a období odhadovacího okna (4. 5. 2021 – 29. 4. 2022, 250 dnů) ani počty zpoždění testů; tabulka 2 neuvádí rok 2022, velikosti rodin (40 testů H1, 4 testy H2) ani stručný výčet souběžných zpráv za $\dagger$; poznámka pod grafem 4 (*„Ve srovnávacím období sloužily tytéž dny i k odhadu“*) jednak používá jiný termín než legenda grafu (*Odhadovací okno*), jednak je věcně nepřesná (u OLS a SQ se testovaný den z odhadu vynechával, in-sample odhad se týká jen GARCH-t). V grafu 3 a 4 navíc nejsou sjednocené poznámky vložené přímo v obrázku z R s poznámkami sázenými v LaTeXu.

### 8. Vyčistit citace a zbavit se kolokvialismů i mechanických formulací
V textu se opakují dvě rušivé věci:
- **Přetížené lokátory v závorkových citacích:** U krátkých novinových zpráv působí odkazy typu `(ČT24, 2022a, perex)`, `(Česká tisková kancelář, 2022c, pasáž o Richterové)`, `(Redakce Patria.cz, 2022, záhlaví a úvod)`, `(Fio banka, 2022a, popis trhu)` nebo `(ČEZ, a. s., 2023, PDF s. 22)` nepřirozeně a často zaberou víc slov než samotná věta. V kombinaci s nezkrácenými institucionálními autory (`Poslanecká sněmovna Parlamentu České republiky`, `Ministerstvo financí České republiky`, `Komerční banka, a. s.`) citace rozbíjejí plynulost čtení. Chybí také narativní citace (`\textcite`) – vrcholem je zdvojení jména v 7.1: *„podle Dimsona (Dimson, 1979, s. 203–204)“*.
- **Opakované slovní šablony a mírné kolokvialismy:** Osmkrát v kapitole 6 *„dosáhl AR/CAR −X %“* (spojení *dosáhnout* se záporným číslem zní v češtině neidiomaticky), zpravodajské zkratky *„Večer už Fio počítalo…“*, *„Podle Patrie…“*, *„přibyly po prvních výsledcích“*, *„daň by mohla ČEZ minout“*, *„H1 má částečnou podporu díky poklesu ČEZ“* (*díky* implikuje kladné hodnocení).

---

## 3. Podrobné nálezy po podkapitolách

### Kapitola 6 – Úvodní odstavec (`06_vysledky.tex`, ř. 3)
- **Citace:** *„Proč je jednodenní propad ČEZ po červnové anketě průkaznější než podobně velká ztráta za dvě říjnové seance? Po srovnání pohybů cen s obvyklým kolísáním následuje rozklad říjnové reakce po dnech, porovnání ČEZ s bankami a přepočet na koruny.“*
- **Co je špatně a proč:** Úvodní řečnická otázka působí publicisticky (ještě výrazněji se tento motiv vrací v úvodu kapitoly 7). Navíc hned v první větě srovnává dvě konkrétní události, jejichž čísla čtenář ještě neviděl, a používá problematické slovo *průkaznější*. Druhá věta je jen technický obsah kapitoly bez hlavní teze.
- **Návrh:** Nahradit řečnickou otázku 2–3 oznamovacími větami, které nejprve shrnou **ústřední zjištění kapitoly** (nejsilnější a napříč modely nejodolnější pokles nastal u ČEZ již po červnových politických výrocích, zatímco hodnocení podzimních zpráv silně závisí na volatilitě a výchozím dnu okna; u bank se zápornou reakci prokázat nepodařilo) a poté přirozeně uvedou stavbu kapitoly.

### 6.1 Co zachytí tržní model a co zůstává v reziduích (`06_vysledky.tex`, ř. 5–21)
- **Chybějící práce s většinou tabulky 1 (ř. 7–16):**
  - *Citace:* *„Výnos evropského indexu vysvětlil v odhadovacím okně jen asi 12 % variability denních výnosů ČEZ (tabulka 1). Samotná odchylka od vývoje trhu tak ještě není důkazem reakce na daň.“*
  - *Problém:* Tabulka 1 obsahuje 5 řad a 10 sloupců, ale text z nich komentuje jen $R^2$ a $\alpha$ u ČEZ a obecně testy ARCH LM a JB. Úplně mlčí o odhadech $\beta$ (přitom rozdíl mezi cyklickou KB s $\beta = 1{,}01$, $R^2 = 0{,}29$ a málo citlivou Monetou s $\beta = 0{,}24$, $R^2 = 0{,}06$ či ČEZ s $\beta = 0{,}43$ je ekonomicky zajímavý a vysvětluje, proč později nefunguje tržně očištěný model s $\beta = 1$), o **Breuschovu–Paganovu testu** ($p < 0{,}05$ u 4 z 5 řad), o **Durbinovu–Watsonovu testu** u rozdílové řady `ČEZ − banky` ($p = 0{,}004$, bez čehož později v 6.4 visí AR(1) ve vzduchu) a o **stacionaritě (ADF)**, kterou vyžaduje kurzový standard diagnostiky.
  - *Návrh:* Přidat odstavec (nebo 3–4 hutné věty), který tabulku 1 vytěží uceleně: stručně srovnat citlivost titulů na evropský trh ($\beta$, $R^2$, $\sigma$), uvést výsledky diagnostiky s jasnou hladinou $\alpha = 0{,}05$ (odkazem na ADF v kapitole 4 / příloze D, zamítnutí homoskedasticity v BP u čtyř řad, absence autokorelace v DW a LB u jednotlivých akcií kromě rozdílové řady s $p = 0{,}004$, zamítnutí normality v JB všude a přítomnost ARCH efektů kromě Monety s $p = 0{,}716$).
- **Metodická duplicita v závěru 6.1 (ř. 18–20):**
  - *Citace:* *„Abnormální logaritmické výnosy v textu vycházejí z plánovaného tržního modelu (OLS). U H1 a H2 rozhodují $p$-hodnoty ze samostatně odhadnutého modelu GARCH-t. Ten předpovídá kolísání podle předchozího vývoje a připouští častější extrémy než normální rozdělení (Bollerslev, 1986, s. 309; Bollerslev, 1987, s. 542). Holmova korekce omezuje riziko alespoň jednoho chybného zamítnutí v rodině testů na 5 % (Holm, 1979, s. 65–67). V textu jsou uvedeny upravené $p$-hodnoty. Korekce i zúžení na dvě okna přibyly po prvních výsledcích…“*
  - *Problém:* Jednak jsou oba odstavce rozsekané na 3 + 5 velmi krátkých vět (6–16 slov), jednak celý výklad Bollersleva, Holma i chronologie úprav plánu patří podle `OSNOVA.md` do **kapitoly 5 (5.3 a 5.4)**. Pokud zůstane i tady, budete totéž říkat dvakrát. Současně tu zůstává poněkud hovorové sloveso *„přibyly“* (lépe *„byly doplněny“*).
  - *Návrh:* Až bude napsaná kapitola 5, zkrátit závěr 6.1 na jediný přemostovací odstavec (3–4 věty): diagnostika v tabulce 1 potvrzuje důvody pro vyhodnocení hypotéz pomocí modelu GARCH-t a Holmovy korekce zavedených v kapitole 5 (včetně doplnění členu AR(1) pro rozdílovou řadu); v textu budou u velikosti reakcí uváděny logaritmické výnosy z OLS (vedle případných odlišností v GARCH-t) a u testů upravené $p$-hodnoty, přičemž u hraničních výsledků budou pro srozumitelnost doplněny i neupravené hodnoty.
- **Poznámka k odstavci o $\alpha$ u ČEZ (ř. 14):**
  - *Citace:* *„Při nulovém výnosu trhu předpovídá model u ČEZ denní růst o 0,232 %. Za jedenáct dnů by konstanta přidala k očekávanému výnosu 2,55 procentního bodu. Pokud by dřívější růst nepokračoval, model by ztrátu nadhodnotil. Krátká okna toto riziko omezují.“*
  - *Hodnocení:* Věcně výborná úvaha! Jen stylisticky zní jako čtyři useknuté odrážky a vynechává důvod, *proč* byla konstanta tak vysoká (prudký růst cen elektřiny a akcií ČEZ v odhadovacím období 2021–2022). Spojením do dvou plynulejších vět s jednou ekonomickou zmínkou a připomenutím, že v jednodenním okně jde jen o 0,23 p. b., odstavec výrazně zlepšíte.

### 6.2 Průběh reakcí a H1 (`06_vysledky.tex`, ř. 22–52)
- **Nevyužitý graf 1 a strohý úvod (ř. 24):**
  - *Citace:* *„H1 předpokládá záporné abnormální výnosy po zprávách o dani. V grafu 1 ukazuje denní reakci (AR) změna křivky od předchozího závěru. Její výška zahrnuje i pět předchozích dnů. Tabulka 2 srovnává AR s kumulovanou reakcí (CAR) do závěru další seance.“*
  - *Problém:* Opravdu užitečná instrukce, jak číst graf 1, ale text se ke grafu 1 už nikdy nevrátí! Přitom graf 1 na první pohled ukazuje hlavní vizuální příběh práce: u ČEZ hluboký schod dolů při E0a, E0b a E1 a prakticky vodorovná křivka při E3, zatímco křivka bankovního portfolia se kolem nuly téměř nehýbe (vyjma skoku v $t = -3$ před E1 po oznámení dividendy KB).
  - *Návrh:* Přidat 1–2 věty, které čtenáři ukážou tento celkový obraz grafu 1 ještě předtím, než se ponoří do jednotlivých událostí.
- **Párování OLS výnosu s GARCH-t $p$-hodnotou a nejasné $p = 1{,}000$ (ř. 37, 40, 42, 44):**
  - *Citace:* *„V pondělí po anketě (E0a) dosáhl AR ČEZ −12,01 % ($p = 0{,}001$).“* / *„dvoudenní CAR už nebyl průkazný (−8,05 %, $p = 0{,}080$).“* / *„zatímco v GARCH-t vychází $p = 1{,}000$.“*
  - *Problém:* Hodnoty `−12,01 %` a `−8,05 %` jsou z OLS, kdežto `0,001` a `0,080` jsou upravené $p$-hodnoty z GARCH-t (k odhadům `−11,90 %` a `−7,85 %`). U E0b a E1 navíc neuvádíte **neupravené** $p$-hodnoty z GARCH-t (`0,007` u E0b [0], `0,103` u E1 [0] a `0,051` u E1 [0, +1]) ani velikost testované rodiny (40 testů). Čtenář vidí u poklesu `−10,70 %` výsledek `p = 1,000` a netuší, jak je to matematicky možné.
  - *Návrh:* Vysvětlit na E0b a E1 mechanismus jednou jasnou větou (v GARCH-t vychází před korekcí $p = 0{,}007$ u E0b a $p = 0{,}051$ u dvoudenní E1; při Holmově korekci za celou rodinu 40 testů se však tato hodnota posune na $0{,}275$, resp. na strop $1{,}000$). U klíčových údajů buď uvádět oba odhady (např. *„−12,01 % podle OLS a −11,90 % podle GARCH-t, upravené $p = 0{,}001$“*), nebo u $p$-hodnoty vždy uvést model.
- **Kratší a strohá ekonomická interpretace E0a, E0b, E1 (ř. 37–44):**
  - *Citace:* *„Už možnost zdanění mohla změnit ocenění firmy.“* (ř. 37)
  - *Problém:* Pro ztrátu přes 12 % za jediný den (téměř 72 mld. Kč) je jedna sedmislovná věta jako ekonomický komentář příliš málo. Navíc tu schází propojení s těmi předchozími/následujícími událostmi: v červnu byl trh klidný (podmíněná volatilita GARCH-t jen 1,14 %) a zpráva byla prvním silným signálem politické shody; v srpnu už byla volatilita téměř dvojnásobná (2,21 %), a v říjnu ji vyhnal těsně před oznámením ještě výše čtvrteční skok (+5,50 %) na 3,90 %. Právě tato čísla dělají z abstraktní věty *„Předpověď volatility ale byla oproti červnu téměř dvojnásobná“* přesvědčivý argument.
  - *Detail u ř. 40:* *„Obrat však nelze připsat výsledku hlasování o dividendě, který byl znám až večer“* – přesnější než „až večer“ je *„až po závěru pražské burzy“* (klíčová hranice pro denní závěrečné kurzy).
  - *Detail u ř. 42:* *„možnost dobrovolné platby energetických firem“* – lépe *„možnost dobrovolného příspěvku ze strany energetických firem“*.
- **E2 a E3 – nadměrné zpravodajské detaily a těžké citace (ř. 46–49):**
  - *Citace:* *„Večer 18. října se zvažovala daň už za rok 2022 (Česká tisková kancelář, 2022c, pasáž o Richterové). Podle Patrie vláda následující den upřednostnila pozdější začátek. Článek vyšel v 16:07 s aktualizací v 17:52 (Redakce Patria.cz, 2022, záhlaví a úvod). Původní znění není doloženo a denní ceny obě zprávy nerozliší.“*
  - *Problém:* (1) U E2 vůbec neuvádíte ani základní orientační hodnotu pohybu (AR ČEZ −4,30 %, CAR +1,00 %; portfolio bank −2,63 %, resp. −0,78 %) – jen *„byl záporný, dvoudenní už kladný“*, přestože u E0a, E0b i E1 čísla píšete. (2) Formulace *„pasáž o Richterové“* je matoucí, když text o Richterové vůbec nemluví, a *„Původní znění není doloženo“* zní krypticky (lépe: *„přesné znění původní verze zprávy z 16:07 není ověřitelné“*). (3) Podrobnou časovou osu E2 (18. 10. večer vs. 19. 10. 16:07/17:52) by měla nést kapitola 3; tady stačí stručná připomínka, proč je okno E2 zkreslené. (4) V ř. 49 *„Při hlasování v listopadu (E3) byl AR ČEZ blízko nule. Sněmovna tehdy schválila návrh daně (Poslanecká sněmovna Parlamentu České republiky, 2022, 3. čtení).“* – citace je delší než věta a informaci, že Sněmovna schválila návrh, čtenář zná z kapitoly 3 i z názvu panelu v grafu 1. Místo *„blízko nule“* lépe *„poblíž nuly (−0,45 % v OLS)“*, místo *„Při hlasování v listopadu“* lépe *„Při listopadovém hlasování“* (paralelně s *červnovou anketou* a *říjnovým oznámením*).
- **Závěr 6.2 a zapomenuté banky + SQ test (ř. 51):**
  - *Citace:* *„Ze sedmi průkazných výsledků OLS po korekci zbývá po vyloučení souběhů zpráv pět. Všechny se týkají ČEZ a některé zachycují tutéž zprávu v obou oknech. V GARCH-t obstál jen první den po červnové anketě. U bank se záporná reakce neprokázala ani po zahrnutí srpnových zpráv (příloha A). Menší ztráty však mohly zůstat nezachyceny (oddíl 7.3).“*
  - *Problém:* Bankám věnujete v celé podkapitole 6.2 jen **jedinou větu** na úplném konci! Přitom tvoří dvě třetiny tabulky 2 (Portfolio bank, KB, Moneta). Chybí aspoň stručný popis vzorce v datech (např. že u bank jsou bodové odhady v E1 i E3 blízko nuly či mírně kladné a jediné výraznější záporné pohyby nastaly ve zkresleném okně E2, kde portfolio kleslo o −2,63 %, avšak ani tam neprošly korekcí). Dále v celé podkapitole vůbec nezmiňujete **neparametrický SQ test** (že potvrzuje výsledky OLS pro ČEZ u E0a, E0b a E1). A u odkazu `(příloha A)` je lepší upřesnit konkrétní tabulku (`příloha A, tabulka 4`).

### 6.3 Proč u E1 záleží na začátku okna (`06_vysledky.tex`, ř. 53–78)
- **Extrémní rozdrobenost na mikro-odstavce (ř. 62–78):**
  - Na jedné straně PDF (s. 5–6) se v 6.3 mačká **sedm samostatných odstavců**, z toho dva mají jen 2 krátké věty (ř. 62: 18 slov; ř. 64: 21 slov) a jeden končí dvouvětou/čtyřslovnou tečkou (*„Jsou exploratorní (příloha B).“*, ř. 75). Text tak ztrácí tah a působí jako sada samostatných poznámek pod čarou.
  - *Návrh:* Celou podkapitolu 6.3 lze přirozeně postavit na **3–4 hutných odstavcích**: (1) čtvrteční únik a večerní oznámení (sloučit ř. 55, 62 a 64 do plynulého chronologického výkladu před/po grafu 2); (2) metodický důsledek pro měření výnosu i volatility (sloučit ř. 67 a 75 – dvě otázky: reakce na oznámení od čtvrtečního závěru vs. celá sekvence od středy, včetně jasného označení, co je exploratorní); (3) pondělí 10. října a otevřená příčina navazujícího poklesu (ř. 71); (4) rozdílná reakce KB a Monety uvnitř bankovního portfolia (ř. 77 – ideálně s jedním náznakem možného důvodu, např. čerstvý návrh mimořádné dividendy KB).
- **Stylistické a věcné drobnosti v 6.3:**
  - *Ř. 55:* *„že česká daň by mohla ČEZ minout“* (hovorové *minout* → *„že by se národní daň nemusela na ČEZ vztahovat“*); *„Týž den však přijala Rada EU…“* (knižní *Týž den* → *„Téhož dne však…“*).
  - *Ř. 62 a 64:* *„Večer už Fio počítalo se zdaněním ČEZ (Raška, 2022, úvod).“* a *„Takto obrat vyložilo i Fio (Fio banka, 2022c, PDF s. 2).“* – zkratka *Fio* v roli podmětového „aktéra“ je neformální; lépe *„analytik Fio banky (Raška, 2022)“* / *„komentář Fio banky“*. Všimněte si také, že Raškův komentář je uveden v bibliografii pod `Raška, J.`, nikoli `Fio banka` – čtenáři se tak text (*Fio*) a závorka (*Raška*) rozcházejí.
  - *Ř. 71:* *„Ranní ani večerní přehled Fio nedokládá novou zprávu o dani pro tento den (Fio banka, 2022c, PDF s. 1–2; Fio banka, 2022b, zprávy o ČEZ). Večerní report uvádí snížení cílové ceny. Příčina poklesu zůstává otevřená.“* – Zaprvé, z vaší vlastní poznámky `fio_2022f.md` plyne, že ranní přehled vyšel v 9:02, takže zprávy z průběhu pondělí 10. 10. zachytit nemohl (spíš pokrýval víkend a ráno; pondělní seanci pokrývá až večerní report). Zadruhé, spojení *„nedokládá novou zprávu o dani pro tento den“* je kostrbaté (*„neuvádí žádnou novou zprávu o dani k tomuto dni“*). Zatřetí, u *„snížení cílové ceny“* by stálo za to uvést kým (PKO BP Securities, máte v poznámce `fio_2022.md`) a případně zmínit dobový výklad v médiích o doznívání kritiky návrhu (`sustr2022b`), samozřejmě bez kauzálního tvrzení.
  - *Ř. 77:* *„U bank skrývá třídenní CAR portfolia −0,94 % dva opačné pohyby.“* – Chybí vazba/závorka před číslem (*„třídenní CAR portfolia ve výši −0,94 %“* nebo *„třídenní CAR portfolia (−0,94 %)“*).
  - *Využití grafu 2:* V textu zmiňujete součet `[−1, 0]` (`−0,58 %`), který ale na grafu 2 nemá vlastní sloupec (jsou tam dny `−1`, `0`, `+1` a celkový `CAR [−1, +1]`). Krátká poznámka *„součet prvních dvou sloupců v grafu 2 tak dává jen −0,58 %“* čtenáři okamžitě ukáže, kam se má dívat.

### 6.4 H2 a H3 (`06_vysledky.tex`, ř. 79–90)
- **Název podkapitoly (ř. 79):** Kódové označení `H2 a H3` vybočuje z popisných názvů ostatních podkapitol (`Co zachytí…`, `Proč u E1…`, `Ekonomická velikost`). Lépe např. *„Rozdíl mezi ČEZ a bankami (H2) a povaha zpráv (H3)“* – nebo dokonce rozdělit na krátké 6.4 (H2) a 6.5 (H3), protože jde o dvě tematicky i metodicky zcela odlišné otázky.
- **Ř. 81 – smíchání modelů a opakování jednotky:**
  - *Citace:* *„Po oznámení návrhu ČEZ zaostal za portfoliem bank první den o 6,82 procentního bodu ($p = 0{,}370$). Za dvě seance dosáhl rozdíl −10,63 procentního bodu ($p = 0{,}339$).“*
  - *Problém:* Znovu OLS body (`−6,82`, `−10,63`) spárované v závorce s GARCH-t $p$-hodnotami (`0,370`, `0,339`), které patří k GARCH-t rozdílům `−7,24` a `−10,99` p. b.! Navíc po zavedení zkratky `p. b.` už nemusíte opakovat *procentního bodu* dvakrát za sebou.
- **Ř. 83 – náhlý skok na AR(1) a nevysvětlený rozpor v tabulce 2:**
  - *Citace:* *„Kvůli autokorelaci reziduí má rozdílová řada vlastní model s členem AR(1).“*
  - *Problém:* Tato věta stojí na konci odstavce úplně osamoceně. Čtenář neví, (a) kde se autokorelace zjistila (v tabulce 1, DW $p = 0{,}004$), (b) co je `AR(1)` (aspoň stručně *autoregresní člen prvního řádu*, pokud není čerstvě v paměti z kap. 5) a hlavně (c) **jaký má AR(1) praktický dopad** – totiž že právě kvůli němu (a vlastním MLE parametrům) vychází v tabulce 2 rozdíl v GARCH-t `−7,24` p. b., a nikoli prostý rozdíl `−6,06 − 0,41 = −6,47` p. b. (přičemž kontrola bez AR(1) závěr nemění).
- **Ř. 85 – tři nesourodá témata v jednom odstavci:**
  - *Citace:* *„U bank se o dani mluvilo už v srpnu (Česká tisková kancelář, 2022b, perex). U ČEZ se ještě těsně před oznámením spekulovalo o výjimce. Návrh tak mohl akcionáře ČEZ více překvapit. Odhady výnosu daně za celá odvětví (Ministerstvo financí České republiky, 2022b, snímek 5) zatížení jednotlivých firem neurčují. U E2 se navíc s délkou okna mění i směr rozdílu.“*
  - *Problém:* První tři věty vysvětlují překvapení u E1, čtvrtá najednou vytahuje obecnou výhradu k odhadům MF (bez uvedení samotných čísel, o nichž je řeč – 50 vs. 33 mld. Kč? – čtenář z této kapitoly neví, na co odkazujete) a pátá bez jakékoli souvislosti přilepuje E2! Výsledek E2 (rozdíl −1,68 p. b. v [0] vs. +1,78 p. b. v [0, +1], $p = 0{,}459$, a skutečnost, že E3 do rodiny H2 pro souběh výsledků bank nevstoupila) patří hned za výsledky E1 do prvního/druhého odstavce H2, nikoli na chvost ekonomického výkladu E1.
- **Ř. 87–89 (H3) – opačný extrém: nulová čísla pro tabulku, která je až v příloze:**
  - *Citace:* *„Ze šestnácti F-testů v regresi OLS byly po Holmově korekci průkazné dva (příloha A). U ČEZ byl dvoudenní výnos nižší při oficiálním oznámení než při E2. U Monety byl naopak jednodenní výnos při E2 nižší než v den hlasování, ale obě okna provázely jiné zprávy. Srovnání jsou proto exploratorní.“*
  - *Problém:* Tady je tabulka až v příloze A (tabulka 6), ale v hlavním textu chybí obě klíčová čísla (`+11,71 p. b.`, $p < 0{,}001$ u ČEZ – tedy opačný směr než předpokládá H3; a `−4,27 p. b.`, $p = 0{,}041$ u Monety)! Výraz *„výnos nižší“* je u záporných výnosů méně přehledný než *„výrazně zápornější“* (a čtenáři by pomohlo výslovně říct, že výsledek u ČEZ jde **proti** směru hypotézy H3). V poslední větě *„Srovnání jsou proto exploratorní“* nesedí logická vazba *proto* – srovnání nejsou exploratorní jen proto, že u Monety byla zkreslená okna, ale proto, že celou kategorii neoficiálních zpráv zastupuje jediná zkreslená událost (E2) a z mála událostí nelze oddělit oficiálnost zprávy od jejího obsahu a překvapivosti.

### 6.5 Ekonomická velikost (a Shrnutí) (`06_vysledky.tex`, ř. 91–106)
- **Chybí ekonomické zasazení částek a stručná metodická opora (ř. 94):**
  - *Citace:* *„Po červnové anketě klesla kapitalizace ČEZ za den o 68,9 mld. Kč. Model přitom předpokládal mírný růst, takže oproti očekávání byla hodnota firmy nižší o 71,7 mld. Kč (tabulka 3). Za dvě seance po říjnovém oznámení dosáhla odchylka −50,8 mld. Kč. I statisticky neprůkazný pokles může být pro akcionáře podstatný.“*
  - *Problém:* (1) Hned na začátku by mělo být přesnější *„tržní kapitalizace“* (ne jen *kapitalizace*). (2) Chybí orientační měřítko – bez uvedení, jak velkou část hodnoty firmy 71,7 mld. Kč představuje (zhruba 11 % tehdejší kapitalizace ČEZ) nebo jak tato částka řádově stojí vůči očekávanému ročnímu výběru daně z celého energetického sektoru či celé daně (85 mld. Kč pro rok 2023 dle říjnového odhadu MF, resp. odhad analytiků Fio pro ČEZ v říjnu – samozřejmě s jasnou výhradou, že jde jen o ilustraci řádu, nikoli odhad skutečné daně), zůstává číslo viset ve vzduchoprázdnu. (3) Podle `OSNOVA.md` chybí i stručná zmínka, z čeho je kapitalizace počítána (celkový počet vydaných akcií k 31. 12. 2022 včetně zanedbatelného podílu ~0,5 % vlastních akcií u ČEZ a KB).
- **Ř. 102 – skvělá pointa, ale lépe s konkrétními kapitalizacemi:**
  - *Citace:* *„Kapitalizace KB byla zhruba třiapůlnásobkem kapitalizace Monety. V korunách proto převážil růst KB.“*
  - *Návrh:* Přidat do závorky konkrétní hodnoty před E1 (`129,2 mld. Kč oproti 37,0 mld. Kč`) a spojit obě krátké věty do jedné (*„Vzhledem k tomu, že tržní kapitalizace KB byla před oznámením zhruba třiapůlnásobná oproti Monetě (129,2 oproti 37,0 mld. Kč), v korunovém součtu převážil mírný růst KB.“*).
- **Ř. 106 – „Shrnutí.“ nepatří dovnitř oddílu 6.5 + slovo „díky“:**
  - *Citace:* *„\textbf{Shrnutí.} H1 má částečnou podporu díky jednodennímu poklesu ČEZ po červnové anketě. H2 v rozhodující specifikaci podporu nezískala. Ani shodu reakcí z toho však vyvodit nelze. Pro H3 chybějí podklady k oddělení povahy zprávy od jejího obsahu a míry překvapení.“*
  - *Problém:* (1) Strukturálně sedí celkové shrnutí všech tří hypotéz jako poslední odstavec podkapitoly *6.5 Ekonomická velikost*, kam tematicky nepatří. Lepší je vyčlenit krátký pododdíl (např. *6.6 Souhrnné vyhodnocení hypotéz* – nebo shrnout hypotézy na konci 6.4 a kapitolu 6 zakončit ekonomickou velikostí jako vyvrcholením). (2) Slovo *„díky“* v *„díky jednodennímu poklesu“* nese pozitivní hodnoticí zabarvení; v odborné češtině je neutrálnější *„na základě jednodenního poklesu“* nebo *„především v podobě jednodenního poklesu“*.

### Kapitola 7 – Úvodní odstavec (`07_citlivost.tex`, ř. 1–3)
- **Citace:** *„Závisí odhad ztráty ČEZ na volbě tržního indexu? A kdy se změní závěr o její průkaznosti?“*
- **Co je špatně a proč:** Celý úvod kapitoly tvoří jen dvě kratičké řečnické otázky (po 8 slovech), z nichž druhá začíná spojkou *„A…“*. V semestrální práci na VŠE to působí jako novinový mezititulek nebo nedokončený koncept.
- **Návrh:** Nahradit 2–3 klidnými oznamovacími větami, které vysloví **hlavní pointu celé kapitoly 7**: bodové odhady abnormálních výnosů jsou vůči změnám modelu normálních výnosů překvapivě stabilní (s očekávanou výjimkou domácího indexu PX), zatímco statistická významnost klíčových událostí výrazně závisí na modelování volatility; kapitola proto postupně ověřuje citlivost na specifikaci střední hodnoty, na model volatility, na chování testů mimo okna událostí (placebo dny a sílu testů) a na kontrolní firmy.

### 7.1 Očekávaný výnos (`07_citlivost.tex`, ř. 5–8)
- **Citace:** *„Po červnové anketě se AR ČEZ téměř nemění při zkrácení odhadovacího okna na 120 dnů, vypuštění konstanty ani přepočtu indexu na koruny. Totéž platí po přidání zpožděného výnosu trhu podle Dimsona (Dimson, 1979, s. 203–204). S indexem PX vychází mírnější AR −9,85 %, protože propad ČEZ snižuje i index. Záporná reakce bank se neprokázala ani vůči ETF na index evropských bank (příloha D).“*
- **Co je špatně a proč:**
  1. **Jeden odstavec na celou podkapitolu bez klíčových čísel:** *„téměř nemění“* je vágní – přitom stačí uvést konkrétní rozpětí u E0a [0]: oproti výchozím `−12,01 %` vychází při zkrácení okna `−12,06 %`, při nulové konstantě `−11,78 %`, s Dimsonovou úpravou `−12,10 %` a v okně roku 2021 `−11,95 %` (přesně jak doporučuje `OSNOVA.md`). Okno roku 2021 (bez války na Ukrajině) navíc text v 7.1 vůbec nezmiňuje, ačkoli je v tabulkách 12 a 13!
  2. **Rozbitý odkaz do přílohy D u měny:** Tabulka měnové citlivosti (`final_priloha_mena`) je v `prilohy.tex` vypnutá (`\iffalse`), takže odkaz `(příloha D)` na konci odstavce čtenáři k „přepočtu indexu na koruny“ nic neukáže! Buď tabulku do přílohy D zařadit, nebo uvést výsledek jednou přesnou větou přímo v textu (např. *„přepočet indexu STOXX do korun či doplnění kurzového faktoru mění jednodenní AR ČEZ u hlavních událostí nejvýše o 0,06 p. b., přičemž kurzový faktor není statisticky významný ($p = 0{,}450$)“* – s poznámkou, že jde o doplňkový výpočet).
  3. **Zdvojené jméno v citaci:** *„podle Dimsona (Dimson, 1979, s. 203–204)“* → opravit na narativní citaci *„podle Dimsona (1979, s. 203–204)“* (`\textcite`).
  4. **Chybí upozornění u PX na banky a u ETF na velikost rodiny:** U PX je dobré jednou frází dodat, že podhodnocení propadu ČEZ se zrcadlí v uměle kladných AR ostatních titulů (což potvrzuje, proč PX nemůže být hlavní benchmark); u bankovního ETF by měla zaznít stručná poznámka, že rodina H1 má jen 30 testů (bez ČEZ).
  5. **Věcné vymezení:** *„Po červnové anketě se AR ČEZ téměř nemění…“* – čtenář by měl vědět, že stabilita velikosti odhadů platí nejen pro E0a, ale napříč všemi sledovanými událostmi (všech pět výsledků podporujících H1 v OLS zůstává stejných).

### 7.2 Volatilita (`07_citlivost.tex`, ř. 9–18)
- **Citace:** *„V grafu 3 jsou odhady ztrát podobné, délka úseček ale ukazuje rozdílnou nejistotu. Jednodenní červnový propad je průkazný ve všech variantách. Srpnový AR je po Holmově korekci na počet testů průkazný v GARCH s normálním rozdělením. V GARCH-t, který připouští častější extrémy, už průkazný není.“* … *„Pokles ČEZ při E1 po korekci neobstál v žádné variantě GARCH. U H2 je rozdíl vůči bankám v GARCH-t průkazný v obou oknech, pokud předpověď vychází jen z údajů do $t = -6$ (upravené $p = 0{,}010$). Pomíjí tak čtvrteční růst ČEZ (příloha C).“*
- **Co je špatně a proč:**
  1. **Čtyřnásobné opakování slova „průkazný“** v šesti větách!
  2. **Nepřesnost u „odhady ztrát“:** Graf 3 zobrazuje i E2 [0, +1], kde je CAR kladný (+1,00 až +1,15 %). Lépe *„bodové odhady abnormálních výnosů“*.
  3. **Nepřímé mapování na graf 3:** V grafu 3 jsou panely nadepsané kódy `E0a, E0b, E1, E2, E3`, zatímco text píše jen *„červnový propad“* a *„srpnový AR“* bez kódu v závorce. Uveďte `červnový propad (E0a)` a `srpnový AR (E0b)`.
  4. **Chybí vysvětlení čtení úseček a křížku v grafu 3:** V grafu 3 úsečky (`±1,96 SE` bez korekce) u `E0b [0]` (GARCH-t) nebo `E1 [0, +1]` (GARCH normální) neprotínají nulu, a přesto je bod prázdný (nevýznamný po Holmovi)! Bez jedné vysvětlující věty v textu (že úsečky zachycují orientační 95% rozpětí bez korekce, zatímco výplň bodu odráží přísnější test po Holmově korekci, u GARCH-t navíc s těžkými chvosty a simulací) bude graf čtenáře mást. Stejně tak text nijak nekomentuje značku křížku (`×`) u E0a pro volatilitu *ex ante* (nespolehlivý odhad jen ze 13 dnů).
  5. **Zbytečné znovu-vysvětlování Holma a chybějící $p$-hodnoty:** *„po Holmově korekci na počet testů“* – proč definovat Holma podruhé? Místo toho uveďte konkrétní $p$-hodnoty pro E0b [0]: `0,009` při normálních inovacích oproti `0,275` v GARCH-t (a bez korekce `0,007`), aby byl vidět vliv těžkých chvostů.
  6. **Chybějící označení události u H2 (ř. 17):** *„U H2 je rozdíl vůči bankám v GARCH-t průkazný v obou oknech, pokud předpověď vychází jen z údajů do $t = -6$ (upravené $p = 0{,}010$).“* – Chybí výslovné **u E1** (u E2 vychází `0,361`). A odkaz `(příloha C)` zpřesnit na `(příloha C, tabulka 9)`.

### 7.3 Placebo a síla testu (`07_citlivost.tex`, ř. 19–31)
- **Citace:** *„Placebo testy opakují stejný postup ve dnech mimo vybraná okna. U ČEZ zamítal bez korekce klasický test nulovou hypotézu ve 14,5 % dnů, GARCH-t v 7,2 % (graf 4). Většina zamítnutí OLS připadla na září, kdy se projednávaly stropy příjmů výrobců elektřiny (European Commission, 2022, druhý návrh). Podíly tak mohou zahrnovat i reakce na jiné zprávy a neměří přímo chybovost testů.“*
- **Co je špatně a proč:**
  1. **Neuvedené období u 14,5 % a 7,2 %:** Graf 4 ukazuje **dvě** období (`Červen–prosinec 2022, n = 69` a `Odhadovací okno, n = 249`), ale text vůbec neřekne, že 14,5 % a 7,2 % platí pro **druhou polovinu roku 2022**, a zcela přejde srovnání s odhadovacím oknem (kde všechny metody leží kolem nominálních 5 %, tj. 4,0–6,8 %)! Přitom právě tento kontrast mezi klidným odhadovacím oknem a neklidným druhým pololetím 2022 je jádrem grafu 4. Nezmíněný zůstává i **SQ test** (u ČEZ 11,6 %) a panel **ČEZ − banky** (14,5 % OLS vs. 11,6 % GARCH-t).
  2. **Zúžený kontext září 2022:** V září (kde připadlo 7 z 10 zamítnutí OLS u ČEZ) se neřešily jen návrhy Evropské komise, ale i české vládní cenové stropy a zprávy o samotné windfall tax (např. E15 z 8. 9.). Uvést konkrétní podíl (7 z 10 zamítnutí) a šíři zářijových zpráv posílí přesvědčivost argumentu.
  3. **Nedopovězený a zranitelný odstavec o bankách (ř. 28):** *„U portfolia bank naopak GARCH-t zamítal častěji než OLS. Předpověď tu závisí hlavně na posledním výkyvu. Po klidném dni se tak i menší pohyb může jevit jako neobvyklý (graf 5).“* – Tohle je možná **největší obsahová slabina kapitoly 7**. Pokud řeknete oponentovi, že váš „rozhodující“ model GARCH-t zamítá u bank častěji než OLS (přičemž ani neuvedete 11,6 % vs. 8,7 %!), a neodpovíte hned v další větě (a) proč technicky ($b \approx 0$, model sklouzává k ARCH(1) bez paměti a nízké stupně volnosti $\nu$ zužují 5% kritickou mez bez korekce) a (b) **jaký to má dopad na závěry práce** (závěr pro banky v H1 se nemění, protože banky nejsou významné v žádném modelu; naopak u případného významného výsledku by byla nutná zvýšená opatrnost), dáváte oponentovi zbytečně nabitou zbraň. Navíc odkaz `(graf 5)` neříká, že je v **příloze C**.
  4. **Nevytěžená síla testu (ř. 30):** *„Síla testu udává pravděpodobnost, že odhalí skutečný efekt. Při prahu prvního kroku Holmovy korekce by jednodenní test OLS zachytil abnormální pokles portfolia o 3 % jen asi ve 30 % případů (tabulka 10). Neprůkazný výsledek proto nevylučuje ztrátu.“* – Zaprvé definice síly testu patří spíš do kapitoly 5 (nebo ji lze elegantně zapojit do věty bez učebnicové poučky). Zadruhé u *„portfolia“* upřesněte *„bankovního portfolia“* (v tabulce 10 je i LS) a přidejte odkaz na `přílohu C`. Zatřetí – a to je klíčové – tabulka 10 ukazuje i prahy pro **rozhodující GARCH-t**: u bankovního portfolia při E1 by pro zamítnutí v prvním kroku Holma musel denní pokles přesáhnout `6,0 %` (oproti `3,6 %` v OLS), a u ČEZ při E1 dokonce `19,2 %`! Uvést toto číslo jednou větou propojí kapitolu 7 přímo zpět s úvodní otázkou kapitoly 6, proč říjnová ztráta ČEZ v GARCH-t neprošla!

### 7.4 Kontrolní firmy (`07_citlivost.tex`, ř. 32–34)
- **Citace:** *„Ve dnech událostí sloužily jako kontrola VIG a Philip Morris ČR, u letních zpráv o energetice i banky. Ze 40 testů byly před korekcí průkazné tři v OLS a dva v GARCH-t. Po korekci se prokázal jen dvoudenní růst Monety po anketě v OLS (tabulka 11). Příčina růstu není doložena (Fio banka, 2022a, popis trhu). Obdobný propad jako u ČEZ se v kontrolní skupině neprokázal.“*
- **Co je špatně a proč:**
  1. **Opakování kořene *prokáz-/průkazn-*:** Třikrát za sebou ve třech větách (*průkazné*, *se prokázal*, *neprokázal*). Zvlášť u výsledků před korekcí (*„byly před korekcí průkazné tři“*) musí být *„statisticky významné na 5% hladině“*.
  2. **Chybí srovnávací kotva „2 ze 40 náhodou“:** Samotný údaj „3 v OLS a 2 v GARCH-t ze 40“ nic neřekne, pokud čtenáři nepřipomenete, že na 5% hladině se čistou náhodou očekávají právě **dvě** zamítnutí ze 40 testů.
  3. **Chybí klíčový detail k Monetě:** Uvést velikost a časování (`CAR +6,06 %`, $p = 0{,}001$ v OLS oproti nevýznamným $p = 0{,}184$ v GARCH-t, přičemž v samotný den události byl AR jen `+0,30 %` a téměř celý růst nastal až druhý den) okamžitě vyvrátí pochybnost, zda snad na pondělní anketu o energetice reagovaly i banky.
  4. **Chybí odkaz na přílohu D** u `(tabulka 11)`.

---

### Průřezové nálezy: tabulky, grafy, citace a typografie

#### Tabulky a grafy (v `main.pdf`)
- **Silné stránky:** Vizuálně velmi čistá sazba (`booktabs`), přehledná barevná paleta, skvělý rozklad E1 (graf 2), dobře vyřešené zarovnání $\dagger$ pomocí `\rlap`.
- **Tabulka 1 (s. 2 PDF):**
  - V poznámce chybí **odhadovací okno** (`4. 5. 2021 – 29. 4. 2022, 250 obchodních dnů`) a **počty zpoždění** (Ljung–Box 10, ARCH LM 5; v přílohové tabulce 14 je máte, tady ne).
  - V záhlaví tabulky (i v přílohové tabulce 14) jsou u dvojic jmen krátké **spojovníky** (`Durbin-Watson`, `Ljung-Box`, `Breusch-Pagan`, `Jarque-Bera`) místo **pomlček** (`–`, v LaTeXu `--`), ačkoli v textu správně píšete `Jarqueův–Berův`. (Generuje `R/07_vystupy.R` – až budete ladit finální výstupy, stojí za sjednocení.)
- **Graf 1 (s. 3 PDF):**
  - Poznámka by měla jednou krátkou větou propojit zmínku o mimořádné dividendě KB s tím, co čtenář vidí v panelu E1 (růst křivky bank v $t = -3$).
- **Tabulka 2 (s. 4 PDF):**
  - Poznámka je příliš lakonická: doplnit rok (`2022`), velikost rodin (`H1: 40 testů včetně srpnových zpráv u bank v příloze A; H2: 4 testy`), specifikaci GARCH-t (`informace do t = −1, u H2 s AR(1)`) a stručné vysvětlení křížku (`E0a [0, +1] valná hromada ČEZ, E2 obrat vlády, E3 výsledky bank`). V komentáři na začátku `final_tab2_hlavni_vysledky.tex` většinu těchto údajů už máte, jen se při přenosu do `06_vysledky.tex` ztratily.
- **Tabulka 3 (s. 7 PDF):**
  - Do poznámky doplnit, že jde o bodové odhady bez ohledu na statistickou významnost a že částky napříč událostmi nelze sčítat.
- **Graf 3 a Graf 4 (s. 8–9 PDF):**
  - **Vizuální nejednotnost poznámek:** Graf 3 má vysvětlivku (`Úsečky ukazují CAR ± 1,96 SE…`) zapečenou přímo v PDF z `ggplot2` (bezpatkové šedé písmo) a pod ním v LaTeXu jen řádek `Zdroj: …`, zatímco graf 4 má poznámku v LaTeXu (patkové černé písmo). Lepší je mít všechny poznámky pod grafy jednotně v LaTeXu (4. argument makra `\graf`).
  - **Poznámka pod grafem 4:** *„Ve srovnávacím období sloužily tytéž dny i k odhadu.“* – (a) v legendě grafu se totéž období jmenuje **Odhadovací okno**, ne „srovnávací období“; (b) u OLS a SQ se testovaný den z odhadu vynechával, takže věta je nepřesná – zpřesnit na *„V odhadovacím okně se testovaný den vynechával z odhadu OLS a SQ, zatímco parametry GARCH-t byly odhadnuty z celého okna.“*

#### Citace a bibliografie (`main.pdf`, s. 11–13)
- **Zredukovat umělé lokátory u krátkých webových zpráv:** Ponechte přesné stránky u článků, knih a výročních zpráv (`s. 309`, `s. 65–67`, `s. 22`), ale u jedno- až tříodstavcových zpráv ze zpravodajských webů odstraňte lokátory typu `perex`, `úvod`, `záhlaví a úvod`, `popis trhu`, `pasáže o dani a ČEZ`, `pasáž o Richterové`, `zprávy o ČEZ`, `druhý návrh`. Namísto `PDF s. 22` pište jednotně `s. 22` (u PDF s odlišnou vnitřní paginací lze v krajním případě použít `s. 22`, v `MONETA Money Bank` už `s. 100` bez `PDF` máte).
- **Zkrátit dlouhé institucionální autory v textu:** V `literatura.bib` doplnit `shortauthor` (nebo zkrátit oficiální názvy bez právních forem v závorkových citacích): např. `MF ČR`, `ČTK`, `PSP ČR`, `ČEZ`, `KB`, `Erste Group`, `Patria.cz` – citace pak přestanou být delší než věty, k nimž patří.
- **Používat i narativní citace (`\textcite`):** Zejména tam, kde je autor už součástí věty (*„podle Dimsona (1979, s. 203–204)“*, *„jak uvádí Schwert (1981, s. 122)“*, *„analytik Raška (2022) ve večerním komentáři Fio banky“*).
- **Drobnosti v seznamu literatury:**
  - `European Commission (2022)` je v angličtině (zatímco `Rada Evropské unie` v češtině) a URL obsahuje parametr `?prefLang=bg` (bulharské rozhraní irského zastoupení EK). Odstraňte zbytečné URL parametry i u `Hadroušek (2022)` (`?Z=login`) a `Fio banka (2022b)` (`?graf=23333`).
  - V `06_vysledky.tex` jsou dvě neuzavřené `% TODO` poznámky (ř. 47 k archivní verzi Patrie v 16:07 a ř. 73 k archivu ČTK za 8.–10. 10.) – před odevzdáním vyřešit nebo smazat.

#### Čeština a typografie (LaTeX)
- **Pochvala:** Výborně držíte nezlomitelné mezery (`~`) za jednoslabičnými předložkami a u jednotek, správně používáte desetinnou čárku `{,}` v matematickém režimu, správně skloňujete desetinná čísla v genitivu singuláru (`2,55 procentního bodu`, `−10,63 procentního bodu`) a neosobní styl nikde neujíždí do první osoby.
- **Co sjednotit a opravit:**
  - **Sazba čísel a `%`:** V textu se náhodně střídá textový režim (`12\,\%`, `2,33\,\%`, `68,9~mld.~Kč`) a matematický režim (`$0{,}232\,\%$`, `$-50{,}8$~mld.~Kč`). V `main.tex` máte načtený balíček `siunitx` s českým nastavením, ale vůbec ho nevyužíváte – buď sjednoťte ruční sazbu (např. kladná čísla textově, čísla se znaménkem v `$...$`), nebo používejte `\qty{-12.01}{\percent}`.
  - **Jednotka „procentní bod“:** Jednou uvést plný tvar se zkratkou (*„procentního bodu (p. b.)“*) a dál v textu i tabulkách používat jednotně `p.~b.`
  - **Předčasné ruční zásahy do stránkového zlomu:** V `06_vysledky.tex` jsou vložené bloky `\begingroup\interlinepenalty=10000` (ř. 36, 93) a `\begingroup\clubpenalty=10000` (ř. 66, 70). Dokud nejsou napsané kapitoly 1–5, každý stránkový zlom se stejně změní; raději nastavte globálně `\clubpenalty=10000\widowpenalty=10000` v `main.tex` a lokální zásahy odstraňte až do finální typografické korektury.
  - **Opakované slovní vazby k obměně:** *dosáhl* (8× v kap. 6 se zápornými čísly → *činil, vykázal, klesl o, zůstal na*), *průkazný* (16× → *statisticky významný, potvrzený, odolný*), *komplikuje* (2× těsně u sebe v 6.2), *přibyly* (2× → *byly doplněny dodatečně*), *neobstál* (3× → *ztratil statistickou významnost, neprošel testem*), *díky* u poklesu (ř. 106 → *na základě / v důsledku*).

---

## 4. Ukázkové přepisy („před a po“)

Všechny číselné hodnoty v přepisech odpovídají přesně vašim výstupům v `main.pdf` a `output/tables/`. Citace jsou zjednodušené v souladu s doporučením v oddílu 2.8.

### Ukázka 1: Podkapitola 6.2 – „První signály“ a přechod k E1

**Před (`06_vysledky.tex`, ř. 37–44):**
> **První signály.** V nedělní anketě ČT připustily čtyři koaliční strany sektorovou daň pro energetiku (ČT24, 2022a, perex). V pondělí po anketě (E0a) dosáhl AR ČEZ −12,01 % ($p = 0{,}001$). Už možnost zdanění mohla změnit ocenění firmy. Premiér ale krátce předtím hovořil i o státní kontrole výroby v klíčových elektrárnách (Fiala, 2022, část o energetické strategii).
>
> V úterý se část červnové ztráty vyrovnala a dvoudenní CAR už nebyl průkazný (−8,05 %, $p = 0{,}080$). Výklad komplikuje úterní valná hromada ČEZ (ČEZ, a. s., 2023, PDF s. 22). Obrat však nelze připsat výsledku hlasování o dividendě, který byl znám až večer (Česká tisková kancelář, 2022a, perex).
>
> Koncem července premiér zmínil zvláštní daň i možnost dobrovolné platby energetických firem (ČT24, 2022b, perex). V první srpnové seanci (E0b) dosáhl AR ČEZ −7,46 %. V OLS byl pokles průkazný i po korekci. Předpověď volatility ale byla oproti červnu téměř dvojnásobná. V GARCH-t tak pokles po korekci neobstál ($p = 0{,}275$).
>
> **Od návrhu ke schválení.** Po říjnovém oznámení parametrů daně (E1) dosáhl AR ČEZ −6,08 %, za dvě seance CAR −10,70 %. V obou oknech je pokles po korekci průkazný v OLS, zatímco v GARCH-t vychází $p = 1{,}000$. Prudký pohyb před oznámením totiž zvýšil předpověď volatility v GARCH-t. Klasický test takovou změnu nezachytí.

**Po (návrh přepisu):**
> **Letní politické signály.** Nejsilnější jednodenní reakce v celém sledovaném období přišla u ČEZ hned po nedělní anketě České televize z 26. června, v níž čtyři z pěti koaličních stran připustily sektorové zdanění energetiky (ČT24, 2022a). V pondělní seanci (E0a) vykázaly akcie ČEZ abnormální výnos −12,01 % v modelu OLS a −11,90 % v modelu GARCH-t, přičemž pokles zůstává statisticky významný i po Holmově korekci za celou rodinu 40 testů ($p_{\text{GARCH-t}} = 0{,}001$, tabulka 2). Z ekonomického hlediska naznačuje tento propad, že trh promítl do ceny již samotný nárůst pravděpodobnosti budoucího zdanění – ačkoli tehdy neexistoval konkrétní návrh sazby ani základu daně, ČEZ byl při mimořádných ziscích z drahé elektřiny nejviditelnějším cílem takového opatření. Jednoznačné kauzální připsání celého poklesu dani nicméně omezuje širší politický kontext, neboť premiér o několik dnů dříve zmínil i možnost posílení státní kontroly nad klíčovými elektrárnami (Fiala, 2022). V úterní seanci akcie část ztráty korigovaly, takže dvoudenní CAR zmírnil na −8,05 % (v GARCH-t −7,85 %) a po korekci již nebyl v rozhodujícím modelu významný ($p = 0{,}080$, bez korekce $p = 0{,}002$). Druhý den navíc zasahovala valná hromada ČEZ (ČEZ, 2023, s. 22), byť samotný výsledek hlasování o vyšší dividendě byl zveřejněn až po závěru pražské burzy (ČTK, 2022a).
>
> Výrazný propad následoval také 1. srpna (E0b) po víkendovém výroku premiéra o zvláštní dani či dobrovolném příspěvku energetických firem (ČT24, 2022b): jednodenní AR ČEZ činil −7,46 % v OLS (−7,38 % v GARCH-t) a ztráta přetrvala i v následující seanci (CAR −7,55 %). Zatímco v klasickém modelu OLS i v neparametrickém SQ testu je tento pohyb jasně významný, v modelu GARCH-t ztrácí významnost po započtení vícenásobného testování (před korekcí $p = 0{,}007$, po Holmově korekci $p = 0{,}275$). Hlavním důvodem rozdílu není odlišný odhad samotné ztráty, nýbrž změna tržního prostředí: podmíněná volatilita ČEZ v modelu GARCH-t před srpnovou událostí dosahovala 2,21 % oproti 1,14 % před červnovou anketou, takže obdobně velký pohyb představoval v neklidnějším létě výrazně méně extrémní odchylku.
>
> **Od představení návrhu ke schválení.** Ještě výrazněji se vliv proměnlivé volatility projevil po říjnovém představení konkrétních parametrů daně (E1). V pátek 7. října činil abnormální výnos ČEZ −6,08 % a za dvě seance kumulovaně −10,70 % (v GARCH-t −6,06 % a −10,62 %). Přestože v OLS jde po korekci o statisticky významný pokles v obou oknech ($p < 0{,}001$), v rozhodujícím modelu GARCH-t dosahují neupravené $p$-hodnoty 0,103 pro první den a 0,051 pro dvoudenní okno, což po Holmově korekci v rodině 40 testů vede k horní hranici $p = 1{,}000$. Takto prudký rozpor mezi ekonomickou velikostí ztráty a jejím statistickým vyhodnocením způsobil výrazný růst akcií ČEZ den před oficiálním oznámením, který v GARCH-t zvedl předpověď denní volatility až na 3,90 % – na rozdíl od klasického modelu se stálým rozptylem, jenž s touto změnou nepočítá.

**Co se změnilo a proč to funguje:**
- Místo čtyř úsečných odstavců po 3–5 krátkých větách má text plynulou výstavbu a jasnou dějovou linku (klidný červen → rozkolísaný srpen → vysoce volatilní říjen).
- „Průkazný“ a „dosáhl −X %“ zmizely ve prospěch přesného *statisticky významný* a přirozených sloves (*vykázaly, činil, ztrácí významnost*).
- Čtenář bez znalosti GARCH a Holma okamžitě chápe, **proč** má −10,70 % hodnotu $p = 1{,}000$ (vidí neupravených $p = 0{,}051$, velikost rodiny 40 testů i konkrétní skok volatility `1,14 % → 2,21 % → 3,90 %`).
- Odhady OLS a GARCH-t jsou spárované poctivě a bez nejasností; u E0a přibyla jasná ekonomická interpretace a u E0b krátké zapojení SQ testu.

---

### Ukázka 2: Podkapitola 6.3 – Rozklad říjnového oznámení (E1)

**Před (`06_vysledky.tex`, ř. 55–77):**
> U E1 se očekávání mohla změnit během jediného dne. Ve čtvrtek 6. října ráno připouštěl analytik Fio banky, že česká daň by mohla ČEZ minout. U velkých bank už počítal se zdaněním (Hadroušek, 2022, pasáže o dani a ČEZ). Čtvrteční AR ČEZ dosáhl +5,50 % (graf 2). K růstu mohla přispět naděje na výjimku. Týž den však přijala Rada EU i opatření k cenám energií (Rada Evropské unie, 2022, úvod).
>
> *[Graf 2]*
>
> Návrh vyšel po závěru burzy v 18:15 (Ministerstvo financí České republiky, 2022a, PDF s. 1). Večer už Fio počítalo se zdaněním ČEZ (Raška, 2022, úvod).
>
> Páteční pokles mohl odrážet zklamání z toho, že se spekulace o výjimce nepotvrdila. Takto obrat vyložilo i Fio (Fio banka, 2022c, PDF s. 2).
>
> Páteční výnos se měří od zvýšené čtvrteční ceny. Od středečního závěru se oba pohyby téměř vyruší a CAR dosahuje jen −0,58 %. Změnila se i předpověď páteční volatility. S údaji do středy vycházela v GARCH-t 2,33 %, po zahrnutí čtvrtka už 3,90 %.
>
> V pondělí 10. října dosáhl AR ČEZ −4,62 %. Na tento den připadá většina třídenního CAR ve výši −5,20 %. Ranní ani večerní přehled Fio nedokládá novou zprávu o dani pro tento den (Fio banka, 2022c, PDF s. 1–2; Fio banka, 2022b, zprávy o ČEZ). Večerní report uvádí snížení cílové ceny. Příčina poklesu zůstává otevřená.
>
> Třídenní okno bylo součástí plánu. Jeho výklad od úniku informace, okno od čtvrtka do pátku a předpověď s údaji jen do středy přibyly po prvních výsledcích. Jsou exploratorní (příloha B).
>
> U bank skrývá třídenní CAR portfolia −0,94 % dva opačné pohyby. U Komerční banky vychází +2,12 %, u Monety −4,00 %. Ve stejně váženém portfoliu se zčásti vyrovnaly.

**Po (návrh přepisu):**
> Říjnové oznámení (E1) názorně ukazuje, jak zásadně výsledek event study závisí na tom, jaké informace už byly v ceně v okamžiku otevření sledovaného okna. Ve čtvrtek 6. října ráno ještě analytik Fio banky připouštěl možnost, že by se národní mimořádná daň nemusela na ČEZ vztahovat, zatímco u velkých bank už se zdaněním počítal (Hadroušek, 2022). Akcie ČEZ v tento den posílily o abnormálních +5,50 % (graf 2), k čemuž vedle naděje na výjimku mohlo přispět i formální přijetí nouzových opatření k cenám energií Radou EU (Rada EU, 2022). Ministerstvo financí však po závěru burzy v 18:15 zveřejnilo návrh, který ČEZ do zdanění zahrnul (MF ČR, 2022a; Raška, 2022). Páteční propad o −6,08 % proto pravděpodobně neodráží jen dopad samotných parametrů daně, ale také zklamání trhu z toho, že se předchozí spekulace o výjimce nepotvrdila – shodně ostatně páteční obrat vysvětloval i dobový komentář Fio banky (2022c, s. 2).
>
> *[Graf 2]*
>
> Z tohoto dvoufázového průběhu plynou dvě odlišné otázky nad týmiž daty. Pokud se měří reakce na samotné oznámení vůči zvýšenému čtvrtečnímu závěru, vychází silný pokles (−6,08 %), ale čtvrteční skok zároveň zvedá předpověď páteční volatility v GARCH-t z 2,33 % (při údajích do středy) na 3,90 %, čímž tlumí statistickou významnost. Pokud se naopak hodnotí celá sekvence od středečního závěru, první dva sloupce grafu 2 se téměř vyruší a dvoudenní CAR $[{-1}, 0]$ dosahuje jen −0,58 %. Většina třídenní ztráty ČEZ (−5,20 %) proto připadá až na pondělí 10. října (AR −4,62 %), ke kterému ani ranní přehled před otevřením trhu, ani večerní report Fio banky neuvádějí novou daňovou zprávu, nýbrž pouze snížení cílové ceny ze strany PKO BP Securities (Fio banka, 2022b, 2022c). Příčina pondělního oslabení tak zůstává otevřená a nelze jej bez dalšího označit za zpožděnou reakci na daň. Zatímco samotné třídenní okno $[{-1}, +1]$ bylo součástí původního plánu, jeho výklad jako sekvence od úniku, okno $[{-1}, 0]$ i předpověď volatility z dat do středy byly doplněny dodatečně a mají exploratorní povahu (příloha B, tabulky 7 a 8).
>
> Na straně bank zakrývá nenápadný třídenní výnos portfolia (−0,94 %) výrazně rozdílný vývoj obou titulů: zatímco Komerční banka za třídenní okno připsala +2,12 %, Moneta ztratila −4,00 %. Ve stejně váženém portfoliu se tyto protichůdné pohyby zčásti vyrušily, což připomíná, jak opatrně je nutné interpretovat průměr dvou titulů s odlišnou firemní situací.

**Co se změnilo a proč to funguje:**
- Sedm drobných odstavců se sloučilo do tří pevných bloků s jasnou funkcí: (1) děj 6.–7. října, (2) metodický a statistický dopad dvou výchozích bodů + pondělí 10. 10., (3) rozpor uvnitř bankovního portfolia.
- Zmizely hovorové zkratky (*Fio počítalo*, *daň minout*) i přebujelé lokátory v citacích, a naopak přibyla explicitní vazba na sloupce grafu 2 i konkrétní odkazy na tabulky 7 a 8 v příloze B.
- Zpřesněna byla role ranního přehledu Fio banky (před otevřením trhu) i původ snížení cílové ceny (PKO BP Securities).

---

### Ukázka 3: Podkapitola 7.3 – Placebo a síla testu

**Před (`07_citlivost.tex`, ř. 21–30):**
> Placebo testy opakují stejný postup ve dnech mimo vybraná okna. U ČEZ zamítal bez korekce klasický test nulovou hypotézu ve 14,5 % dnů, GARCH-t v 7,2 % (graf 4). Většina zamítnutí OLS připadla na září, kdy se projednávaly stropy příjmů výrobců elektřiny (European Commission, 2022, druhý návrh). Podíly tak mohou zahrnovat i reakce na jiné zprávy a neměří přímo chybovost testů.
>
> *[Graf 4]*
>
> U portfolia bank naopak GARCH-t zamítal častěji než OLS. Předpověď tu závisí hlavně na posledním výkyvu. Po klidném dni se tak i menší pohyb může jevit jako neobvyklý (graf 5).
>
> Síla testu udává pravděpodobnost, že odhalí skutečný efekt. Při prahu prvního kroku Holmovy korekce by jednodenní test OLS zachytil abnormální pokles portfolia o 3 % jen asi ve 30 % případů (tabulka 10). Neprůkazný výsledek proto nevylučuje ztrátu.

**Po (návrh přepisu):**
> Ověření kalibrace testů mimo sledovaná okna událostí (placebo testy na 5% hladině bez korekce) potvrzuje, proč nelze v roce 2022 spoléhat na předpoklad stálého rozptylu (graf 4). Zatímco v klidnějším odhadovacím okně ($n = 249$) leží podíly zamítnutí u všech metod i řad poblíž nominálních 5 % (4,0 až 6,8 %), v neklidném období od června do prosince 2022 ($n = 69$) zamítal klasický $t$-test u ČEZ ve 14,5 % dnů (a neparametrický SQ test v 11,6 %), kdežto GARCH-t snížil podíl zamítnutí na 7,2 %, tedy do rozmezí slučitelného s 5% hladinou. Sedm z deseti zamítnutí OLS u ČEZ nicméně připadlo na září, kdy se na české i evropské úrovni intenzivně projednávaly cenové stropy a mimořádné zdanění energetiky (European Commission, 2022); naměřené podíly tedy směšují případnou nesprávnou kalibraci testu se skutečnými reakcemi na jiné zprávy.
>
> *[Graf 4]*
>
> Model GARCH-t však není v placebo dnech univerzálně spolehlivější pro všechny řady: u bankovního portfolia zamítal v druhé polovině roku 2022 častěji než OLS (11,6 % oproti 8,7 %) a obdobně zvýšený podíl vykazoval i u rozdílové řady (11,6 %). Příčinou je odhadovaná struktura volatility bank, kde parametr perzistence klesá téměř k nule ($b \approx 0$); model se tak chová jako bezpaměťový proces ARCH(1), v němž předpověď volatility po jediném klidném dni spadne k dolní mezi 0,75 % oproti 1,09 % v OLS (příloha C, graf 5), a navíc standardizované Studentovo rozdělení s nízkým počtem stupňů volnosti zužuje 5% kritickou mez před korekcí. Hlavní závěry práce tato vlastnost nezpochybňuje, neboť u bank nevychází významná reakce ani v OLS, SQ testu či při volatilitě *ex ante*; znamená však, že případné významné výsledky GARCH-t u bank by bylo nutné hodnotit se zvýšenou opatrností.
>
> Nevýznamné výsledky u bank i u říjnové reakce ČEZ je současně nutné číst s vědomím omezené statistické síly testů (příloha C, tabulka 10). Již v jednodušším modelu OLS by jednodenní test při hranici prvního kroku Holmovy korekce odhalil skutečný pokles bankovního portfolia o −3 % jen zhruba ve 30 % případů (pro 80% sílu by byla nutná ztráta 4,5 %). V rozhodujícím modelu GARCH-t zvedají těžké chvosty a zvýšená volatilita požadovaný práh ještě výrazně výše: v prvním kroku Holmovy korekce u E1 dosahuje hranice zamítnutí 6,0 % pro portfolio bank a dokonce 19,2 % pro ČEZ. Statistická nevýznamnost tedy nedokazuje nulový dopad daně, ale odráží i to, že při přísném testování s proměnlivou volatilitou lze spolehlivě zachytit pouze mimořádně prudké šoky.

**Co se změnilo a proč to funguje:**
- Čtenář konečně vidí **celý příběh grafu 4** – kontrast odhadovacího okna (~5 %) proti druhé polovině roku 2022, včetně SQ testu a rozdílové řady.
- Potenciálně nebezpečná slabina GARCH-t u bank (11,6 % vs. 8,7 %) není zametená pod koberec ani ponechaná bez vysvětlení; naopak je jasně vysvětlená a vyhodnocená z hlediska dopadu na závěry práce.
- Odstavec o síle testu využívá silná čísla GARCH-t z tabulky 10 (`6,0 %` a `19,2 %`), čímž elegantně vysvětluje a uzavírá otázku kolem říjnového poklesu ČEZ.

---

## 5. Obecná doporučení pro psaní dalších kapitol

Tato pravidla vám pomohou udržet jednotný, čtivý a profesionální styl při psaní zbývajících kapitol (1–5, 8 a 9) a při následné revizi kapitol 6 a 7.

1. **Stavba odstavce podle schématu „teze → opora → výklad → hranice“.**
   Začínejte odstavec hlavní myšlenkou (co má čtenář vidět), pak ji opřete o čísla, literaturu nebo metodu, přidejte vlastní ekonomickou či ekonometrickou interpretaci a až nakonec (pokud je třeba) přidejte stručnou výhradu. Nepište odstavce o dvou větách a nezačínejte každý druhý odstavec surovým datem či číslem.
2. **Střídejte délku vět (cíl: průměr kolem 15–19 slov).**
   Krátká věta (7–10 slov) funguje skvěle jako úderná pointa po delším vysvětlujícím souvětí (18–26 slov). Když jsou krátké všechny věty, žádná nemá váhu. Aktivně používejte podřadné spojky (*zatímco, přestože, jelikož, neboť, takže, čímž, aniž by*) k vyjádření logických vztahů namísto kladení faktů vedle sebe tečkou.
3. **Držte přesnou a jednotnou terminologii v celé práci:**
   - pro výsledek testu ($p < 0{,}05$): **statisticky významný / nevýznamný** (nikoli *průkazný*);
   - pro vyhodnocení hypotézy v kontextu všech testů a souběhů: **podporuje hypotézu / nepodporuje / empiricky přesvědčivý**;
   - pro velikosti výnosů: střídat slovesa (**činil, vykázal, poklesl o, dosáhl ztráty, zůstal poblíž nuly**) – vyhýbat se spojení *dosáhl −X %*;
   - pro měnový přepočet: **odhadovaná abnormální změna tržní kapitalizace** (jak uvádí `CLAUDE.md`);
   - pro jednotky: zavést jednou **procentní bod (p. b.)**, pak držet `p. b.`;
   - u kódů událostí (`E0a`, `E1`, …) v nadpisech a při novém odstavci vždy připojit krátkou slovní oporu (např. *červnová anketa (E0a)*, *říjnové oznámení (E1)*), aby čtenář nemusel listovat zpět do kapitoly 3.
4. **Neopakujte tabulky v textu, ale nenechávejte čtenáře bez čísel u příloh.**
   Pokud je tabulka přímo na téže straně, text nemá přepisovat každý řádek – stačí vypíchnout hlavní kontrast, extrém a ekonomický smysl a odkázat na tabulku. Naopak pokud je tabulka až v příloze (jako H3, síla testu nebo robustnost v kap. 7), musíte klíčová čísla uvést přímo v textu **a** v odkazu uvést obojí: konkrétní přílohu i číslo tabulky či grafu (`příloha C, tabulka 10`).
5. **Nepřenášejte do textu styl interních pracovních poznámek.**
   Poznámky v `CLAUDE.md`, `OSNOVA.md` a `literatura/poznamky/` jsou skvělé pro kontrolu faktů, ale mají podobu stručných tezí a seznamů výhrad. Při psaní z nich tvořte plynulý výklad, nikoli jejich doslovný přepis. Stejně tak do citací nepřenášejte pracovní lokátory (`perex`, `úvod`, `PDF s. 1`, `pasáž o…`) ani hovorové zkratky (*Fio*, *Patria*).
6. **Střídejte závorkové (`\parencite`) a narativní (`\textcite`) citace.**
   Zejména v kapitole 2 (*Dosavadní poznatky*) a 8 (*Diskuse*) by výklad literatury neměl být sledem vět končících závorkou; přirozené je uvádět autory přímo v podmětu (*„De Vito et al. (2023) dokumentují u italských bank…“*, *„Na českém trhu navazuje předkládaná práce na analýzu Uvírové (2024)…“*). Institucionálním zdrojům nastavte v `.bib` zkrácené názvy pro citace v textu.
7. **Dodržujte čistou dělbu práce mezi kapitolami a hlídejte limit 12–15 stran.**
   - **Kapitola 3** nese chronologii, obsah zpráv a zdůvodnění datování $t = 0$ → v kapitole 6 už události nerozepisujte od začátku, jen připomeňte klíčový detail pro výklad (souběžné zprávy, vnitrodenní obrat).
   - **Kapitola 5** nese definice všech modelů (OLS, GARCH-t, AR(1)), testů (včetně SQ a síly testu), Holmovy korekce i časovou posloupnost úprav plánu → kapitoly 6 a 7 se na ni jen krátce odvolají a soustředí se na výsledky a interpretaci.
   - **Kapitola 8** nese systematické srovnání s literaturou (Uvírová, Seeuws, De Vito et al., Allee et al.) a souhrn omezení → díky tomu můžete z kapitol 6 a 7 ubrat část opakujících se metodických brzd a uvolnit místo ekonomické interpretaci.
   - Sledujte průběžně celkový rozsah v `main.pdf`: protože samotné kapitoly 6 a 7 s tabulkami a grafy zabírají už ~7 stran, vyplatí se u kapitol 1–5 a 8–9 psát hutně, bez vaty, a u finální sazby zvážit mírné zkompaktnění výšky grafů či přesun jedné méně klíčové tabulky do přílohy, aby práce pohodlně zůstala v zadání 12–15 stran.
8. **Neosobní styl držte přirozeně, bez úřednického patosu.**
   Není nutné nahrazovat každou větu těžkopádným trpným rodem (*„bylo zjištěno, že…“*). Přirozený neosobní odborný styl v češtině pracuje hlavně s věcným podmětem (*„Model odhaduje…“, „Akcie ČEZ reagovaly…“, „Diagnostika reziduí ukazuje…“, „Výsledky naznačují…“*) a jen střídmě se zvratným pasivem (*„lze pozorovat“, „nelze vyloučit“*).
