# Přehled přímých redakčních úprav (Antigravity, kolo 5)

Všechny úpravy níže byly provedeny přímo v povolených souborech (`prace/kapitoly/02_dosavadni_poznatky.tex` až `05_vysledky.tex` a `prace/prilohy.tex`) nad commitem `c727fdc`. Soubor `prace/literatura.bib` nebyl upraven, protože v něm po `c727fdc` nezůstala žádná jednoznačná věcná chyba ověřitelná bez neověřeného nahrazování URL (zbývající náměty k URL a verzím viz `prace/feedback_5.md`). Nebyla změněna žádná čísla, výsledky testů, interpretace, hypotézy, struktura kapitol, tabulky ani grafy.

## Kontrola rozsahu a překladu PDF

Po úpravách byl spuštěn čistý překlad `latexmk -pdf main.tex` (TinyTeX, ze složky `prace/`): **0 chyb, 0 varování, 0 přetečení (`Overfull \hbox`), 0 varování Biberu**, výsledné PDF má 36 stran. Žádná kapitola se neprodloužila:

| Kapitola | Čistý text `.tex` před (bez citací) | Čistý text `.tex` po (bez citací) | Rozdíl `.tex` | Rozdíl vysázeného PDF bloku |
|---|---:|---:|---:|---:|
| Kapitola 2 | 3 222 | 3 219 | −3 | −14 |
| Kapitola 3 | 2 461 | 2 456 | −5 | −62 *(vč. poznámky T1)* |
| Kapitola 4 | 5 372 | 5 368 | −4 | −12 |
| Kapitola 5 | 17 247 | 17 239 | −8 | −34 |

---

## Seznam provedených změn

Celkem bylo provedeno **39 dílčích úprav** (v 5 souborech; níže seskupeno podle míst a řádků).

### 1. `prace/kapitoly/02_dosavadni_poznatky.tex` (6 míst)

| Řádek | Před | Po | Důvod |
|---|---|---|---|
| ř. 7 | `Zvýší-li se pravděpodobnost nebo rozsah daně, klesne i~část zisku, kterou akcionáři čekají. H1 proto u~dotčených akcií očekává po klíčových zprávách záporné abnormální výnosy, tedy nižší, než odpovídá pohybu trhu.` | `Zvýší-li se pravděpodobnost nebo rozsah daně, klesne i~část zisku připadající akcionářům. H1 proto po klíčových zprávách předpokládá u~dotčených akcií záporné abnormální výnosy, tedy nižší, než odpovídá pohybu trhu.` | Odstranění čtyřnásobného opakování kořene *čekat/očekávat* ve třech sousedních větách (*Očekávaný – očekávaných – čekají – očekává*), sjednocení slovesa *předpokládá* s H2 na ř. 17 a přirozenější slovosled. |
| ř. 9 | `Smysl má proto sledovat i~seanci po dni zprávy.` | `Je tedy účelné sledovat i~následující seanci.` | Odstranění opakování spojky *proto* (třikrát na pár řádcích) a hovorového obratu *Smysl má proto*. |
| ř. 11 | `\subsection{Mimořádné daně v zahraničí}` | `\subsection{Mimořádné daně v~zahraničí}` | Typografie: pevná mezera za jednopísmennou předložkou v nadpisu. |
| ř. 13 | `Nejsnáze se datuje daň, kterou trh nečekal. Za takovou považují \textcite{devito2023} italské oznámení ze srpna 2023. ... Pokles našly i~studie s~jiným srovnáním či odvětvím. Čtyři banky zasažené náhle zavedeným australským odvodem ztratily asi $5\,\%$ tržní hodnoty \parencite[s.~412]{chronopoulos2019}.` | `Nejsnáze se datuje nečekaná daň, za jakou \textcite{devito2023} považují italské oznámení ze srpna 2023. ... Pokles doložily i~studie s~jiným srovnáním či odvětvím. Čtyři banky zasažené náhle zavedeným australským odvodem ztratily asi $5\,\%$ tržní hodnoty \parencite[tab.~\mbox{1--2}]{chronopoulos2019}.` | **Oprava chybného lokátoru citace:** lokální PDF `chronopoulos2019.pdf` je nestránkovaný korekturní obtah (`xxx–xxx`), navíc na str. 1 (abstrakt, odpovídající s. 412) vůbec nestojí „čtyři banky“; údaj o 4 dotčených bankách i CAAR −5,7 % / −5,2 % stojí přímo v tabulkách 1–2 (str. 3 obtahu). Dále spojení dvou krátkých úvodních vět do plynulejšího souvětí a náhrada anglicismu *studie našly* spisovným *doložily*. |
| ř. 15 | `sazby nových úvěrů a~úvěrů firmám však nezvýšily` | `sazby nových ani firemních úvěrů však nezvýšily` | Odstranění zbytečného opakování *úvěrů a úvěrů*. |
| ř. 17 | `U~ČEZ počítal první odhad Fio banky s~odvodem 25 až 34~mld.~Kč ze zisku roku 2023 \parencite{raska2022}, tedy asi s~5~až $7\,\%$ tržní hodnoty před oznámením.` | `U~ČEZ počítal první odhad Fio banky s~odvodem 25~až 34~mld.~Kč ze zisku roku 2023 \parencite{raska2022}, podle vlastního přepočtu 5~až $7\,\%$ tehdejší tržní hodnoty.` | **Jednoznačné oddělení vlastního výpočtu od zdroje:** komentář `raska2022` uvádí pouze 25–34 mld. Kč, nikoli podíl 5–7 % tržní hodnoty (vlastní podíl vůči kapitalizaci ČEZ 501,68 mld. Kč z 6. 10. 2022). Navíc doplněna pevná mezera v `25~až`. |

### 2. `prace/kapitoly/03_dan_a_casova_osa.tex` (6 míst)

| Řádek | Před | Po | Důvod |
|---|---|---|---|
| ř. 3 | `Záleží přitom i~na tom, ve~které seanci je mohl poprvé ocenit.` | `Záleží přitom, ve~které seanci je trh mohl poprvé ocenit.` | Oprava nevyjádřeného podmětu (*mohl* odkazovalo na *trh* ukrytý až v přívlastku *Očekávání trhu* v předchozí větě) a zeštíhlení konstrukce. |
| ř. 13 | `\tabulka{tab1}{Přehled hlavních událostí v roce 2022}` | `\tabulka{tab1}{Přehled hlavních událostí v~roce 2022}` | Typografie: pevná mezera za jednopísmennou předložkou v titulku tabulky. |
| ř. 15 | `Sloupec Firmy uvádí tituly, u~nichž se zpráva testuje v~H1. ČTK značí Českou tiskovou kancelář.\\` | `Sloupec Firmy uvádí tituly, u~nichž se zpráva testuje v~H1.\\` | Odstranění nadbytečného pozůstatku z verze před `c727fdc`: zkratku ČTK nyní automaticky rozepisuje první citace `biblatex-apa` již na ř. 7 (stejně jako MF ČR na ř. 11 a PSP ČR v řádku Zdroj níže). |
| ř. 22 | `první seanci po druhém čtení (E2b) a~po schválení Senátem (E4a) a~podpisu prezidenta (E4b)` | `první seanci po druhém čtení (E2b), schválení Senátem (E4a) i~podpisu prezidenta (E4b)` | Plynulejší výčet v poznámce pod grafem bez zdvojeného *a … a*. |
| ř. 27 | `Článek o~obratu vlády vyšel 19.~října v~16:07, ještě před aukcí, dochovaná verze však pochází až z~17:52, takže nelze ověřit, co investoři předtím četli \parencite{patria2022}.` | `Článek o~obratu vlády vyšel 19.~října v~16:07, ještě před aukcí; dochovaná verze však pochází až ze~17:52, takže nelze ověřit, co investoři předtím četli \parencite{patria2022}.` | **Oprava vokalizace předložky** (*ze sedmnácti padesáti dvou*, nikoli *z 17:52*) a přehlednější oddělení souřadného přechodu středníkem po volném přístavku. |
| ř. 31 | `Tři souběhy připadají na den nula či další seanci a~výsledky je značí~$\dagger$.` | `Tři souběhy připadají na den nula či další seanci a~tabulky je značí~$\dagger$.` | Odstranění dvojznačnosti slova *výsledky* (o dvě věty níže stojí *výsledky KB a Erste* ve smyslu finančních výsledků). |

### 3. `prace/kapitoly/04_data_a_metodika.tex` (13 míst)

| Řádek | Před | Po | Důvod |
|---|---|---|---|
| ř. 3 | `\parencite{kolari2010}, a~proto se každá akcie` | `\parencite{kolari2010}, proto se každá akcie` | Úspornější vazba bez nadbytečného *a* před *proto* (v souladu s ř. 9 a 52). |
| ř. 7 | `Nulové výnosy (nejvýše $7\,\%$) na řídké obchodování neukazují ... a~část jejich poklesu by se připsala trhu.` | `Podíl nulových výnosů (do $7\,\%$) na řídké obchodování neukazuje ... a~část jejich pohybu by se připsala trhu.` | Zpřesnění, že `7 %` je *podíl dnů* s nulovým výnosem (nikoli velikost výnosu), a směrově neutrální *pohybu* místo *poklesu* v metodice. |
| ř. 15 | `Výnos očekávaný bez zprávy o~dani odhaduje metodou nejmenších čtverců (OLS) tržní model.` | `Výnos očekávaný bez zprávy o~dani odhaduje tržní model metodou nejmenších čtverců (OLS).` | Přirozenější český slovosled (podmět před příslovečným určením způsobu). |
| ř. 19 | `ale průměrným růstem nad rámec trhu v~období odhadu.` | `ale průměrným výnosem nad rámec trhu v~období odhadu.` | Věcná přesnost: odhadnutá konstanta $\alpha_i$ může být kladná i záporná, *výnos* je neutrálnější než *růst*. |
| ř. 26 | `Kumulovaný abnormální výnos ($CAR$) sčítá $AR$ za okno $W$` | `Kumulovaný abnormální výnos (CAR) sčítá AR za okno $W$` | Typografická jednotnost: v běžném textu sázet zkratky AR a CAR antikvou (stejně jako na ř. 21 a v celé kap. 5); matematická kurzíva `$CAR$` je v LaTeXu vysázena jako součin tří proměnných $C \cdot A \cdot R$. |
| ř. 30 | `Oboustranný $t$-test poměřuje $CAR$ se směrodatnou chybou.` | `Oboustranný $t$-test poměřuje CAR se směrodatnou chybou.` | Typografická jednotnost zkratky CAR v próze (viz ř. 26). |
| ř. 37 | `$AR$ lze odhadnout i~jako koeficient umělé proměnné pro den události \parencite{gelbach2013}. Nulové reziduum tohoto dne odhad rozptylu neovlivní, takže zprávy lze porovnat v~jediné regresi.` | `AR lze odhadnout i~jako koeficient umělé proměnné pro den události \parencite{gelbach2013}. Nulové reziduum tohoto dne odhad rozptylu neovlivní a~dovoluje porovnat zprávy v~jediné regresi.` | Typografická jednotnost AR v próze a odstranění opakování *lze … lze* ve dvou sousedních větách. |
| ř. 41 | `Regrese vyžaduje stacionární řady, a~proto pracuje s~výnosy.` | `Regrese vyžaduje stacionární řady, proto pracuje s~výnosy.` | Úspornější vazba bez nadbytečného *a* před *proto*. |
| ř. 43 | `\tabulka{tab5}{Tržní model s indexem STOXX Europe~600 (OLS) a testy reziduí}` | `\tabulka{tab5}{Tržní model s~indexem STOXX Europe~600 (OLS) a~testy reziduí}` | Typografie: pevné mezery za jednopísmennými předložkami a spojkou v titulku tabulky. |
| ř. 50 | `rozhoduje pořadí $AR$ mezi historickými rezidui \parencite{gelbach2013}. Dvoudenní $CAR$ se zde obdobně řadí` | `rozhoduje pořadí AR mezi historickými rezidui \parencite{gelbach2013}. Dvoudenní CAR se zde obdobně řadí` | Typografická jednotnost zkratek AR a CAR v próze (viz ř. 26). |
| ř. 56 | `připouští častější extrémy než normální rozdělení \parencite{bollerslev1987}` | `připouští častější extrémy než normální \parencite{bollerslev1987}` | Odstranění opakování slova *rozdělení* dvakrát v jedné větě (*Studentovým rozdělením … než normální rozdělení*). |
| ř. 62 | `pravděpodobnost aspoň jedné takové chyby` | `pravděpodobnost alespoň jedné takové chyby` | Spisovnější tvar *alespoň* v souladu s `prilohy.tex` (ř. 75). |
| ř. 66 | `Hypotézy i~výběr firem předcházely výpočtu $AR$, letní propady ČEZ však již byly známé. Až po prvních výsledcích byl výběr zúžen na dvě krátká okna a~doplněna Holmova korekce i~oboustranný test H2.` | `Hypotézy i~výběr firem předcházely výpočtu AR, letní propady ČEZ však již byly známé. Až po prvních výsledcích byl výběr zúžen na dvě krátká okna a~doplněny byly Holmova korekce i~oboustranný test H2.` | **Oprava gramatické shody:** pomocné sloveso *byl* (mužský rod j. č. u *výběr*) nemůže řídit přísudek u ženského rodu a několikanásobného podmětu (*Holmova korekce i oboustranný test H2*); sjednoceno také AR v próze. |

### 4. `prace/kapitoly/05_vysledky.tex` (7 míst)

| Řádek | Před | Po | Důvod |
|---|---|---|---|
| ř. 5 | `\subsection{Reakce na zprávy o dani (H1)}` | `\subsection{Reakce na zprávy o~dani (H1)}` | Typografie: pevná mezera v nadpisu. |
| ř. 22 | `\tabulka{tab2}{Abnormální výnosy v roce 2022 a oboustranné testy po Holmově korekci}` | `\tabulka{tab2}{Abnormální výnosy v~roce 2022 a~oboustranné testy po Holmově korekci}` | Typografie: pevné mezery v titulku tabulky. |
| ř. 33 | `Po říjnovém oznámení návrhu byl jednodenní výnos portfolia bank kladný` | `Po říjnovém oznámení návrhu byl jednodenní AR portfolia bank kladný` | Věcná přesnost: jde o abnormální výnos (AR), nikoli o surový tržní výnos. |
| ř. 35 | `vykazuje ČEZ nezkreslený statisticky významný pokles jen za dvě seance od 19.~srpna (E0c2)` | `vykazuje ČEZ statisticky významný pokles bez souběhu jen za dvě seance od 19.~srpna (E0c2)` | Terminologie: *nezkreslený* má v ekonometrii technický význam (*unbiased*); zde jde o absenci souběžné zprávy. |
| ř. 48 | `Večerní přehled Fio banky uvádí pro tento den snížení cílové ceny ČEZ \parencite{fio2022}` | `Večerní přehled trhu uvádí pro tento den snížení cílové ceny ČEZ \parencite{fio2022}` | Soulad textu s citací `(Chudoba, 2022)` (která má v `.bib` jako vydavatele `Akcie.cz`, nikoli `Fio banka`), při zachování plynulého navázání na *ranní přehled (Fio banka, 2022b)*. |
| ř. 112 | `U~ČEZ zamítal klasický $t$-test ve~$14{,}5\,\%$ dnů a~test SQ v~$11{,}6\,\%$. Při zohlednění předchozího kolísání v~\garcht{} klesá podíl na $7{,}2\,\%$, tedy přibližně na polovinu oproti OLS.` | `U~ČEZ zamítal klasický $t$-test v~deseti dnech ($14{,}5\,\%$) a~test SQ v~$11{,}6\,\%$. Při zohlednění předchozího kolísání v~\garcht{} klesá podíl na $7{,}2\,\%$, tedy na polovinu oproti OLS.` | Logická návaznost: odstavec na ř. 119 otevírá větou *„Sedm z deseti zamítnutí OLS u ČEZ“*, ale počet 10 dříve v textu vůbec nezazněl. Navíc 5 zamítnutí v GARCH-t oproti 10 v OLS (ověřeno v `final_priloha_placebo_mesice.tex`) je přesně polovina, slovo *přibližně* bylo nadbytečné. |
| ř. 114 | `\graf{graf3}{Podíl zamítnutí v jednodenních placebo testech bez korekce}` | `\graf{graf3}{Podíl zamítnutí v~jednodenních placebo testech bez korekce}` | Typografie: pevná mezera v titulku grafu. |

### 5. `prace/prilohy.tex` (7 míst)

| Řádek | Před | Po | Důvod |
|---|---|---|---|
| ř. 75 | `Sleduje se podíl simulovaných $CAR$ v~absolutní hodnotě alespoň tak velkých jako pozorovaný $CAR$.` | `Sleduje se podíl simulovaných CAR v~absolutní hodnotě alespoň tak velkých jako pozorovaný CAR.` | Typografická jednotnost zkratky CAR v próze. |
| ř. 86 | `\caption{Denní volatilita ČEZ a portfolia bank v roce 2022}` | `\caption{Denní volatilita ČEZ a~portfolia bank v~roce 2022}` | Typografie: pevné mezery v titulku grafu. |
| ř. 110 | `\tabulka[H]{garch}{Parametry modelů GARCH v odhadovacím okně}` | `\tabulka[H]{garch}{Parametry modelů GARCH v~odhadovacím okně}` | Typografie: pevná mezera v titulku tabulky. |
| ř. 114 | `\tabulka[H]{placebo-mesice}{Počty zamítnutí v jednodenních placebo testech podle měsíců}` | `\tabulka[H]{placebo-mesice}{Počty zamítnutí v~jednodenních placebo testech podle měsíců}` | Typografie: pevná mezera v titulku tabulky. |
| ř. 121 | `\tabulka[H]{popisna-statistika}{Denní logaritmické výnosy a likvidita v letech 2021–2022}` | `\tabulka[H]{popisna-statistika}{Denní logaritmické výnosy a~likvidita v~letech 2021--2022}` | Typografie: pevné mezery a jednotný LaTeXový zápis pomlčky `--`. |
| ř. 127 | `U~KB byla doplněna hrubá dividenda 23,86~Kč na akcii \parencite{kb2021}, na kterou nárok zanikl 10.~listopadu 2021 \parencite{fio_bez_roku}. Eurové dividendy Erste a~VIG byly převedeny posledním kurzem EUR/CZK před zánikem nároku \parencite{yahoo_eurczk}.` | `U~KB byla doplněna hrubá dividenda 23,86~Kč na akcii \parencite{kb2021}; bez nároku na ni se akcie poprvé obchodovala 10.~listopadu 2021 \parencite{fio_bez_roku}. Eurové dividendy Erste a~VIG byly převedeny posledním kurzem EUR/CZK před prvním dnem bez nároku na dividendu \parencite{yahoo_eurczk}.` | **Věcná finanční terminologie:** v ex-dividend day (*ex-date*) stávajícím akcionářům nárok na dividendu *nezaniká* — akcie se pouze poprvé obchoduje bez nároku na dividendu pro nové kupce (sjednoceno s přesnou formulací v kap. 3, ř. 22). |
| ř. 142 | `\dlouhatabulka{kontrolni}{Banky u zpráv o energetice a kontrolní firmy (40 testů)}` | `\dlouhatabulka{kontrolni}{Banky u~zpráv o~energetice a~kontrolní firmy (40 testů)}` | Typografie: pevné mezery v titulku tabulky. |
