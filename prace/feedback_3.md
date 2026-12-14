# Oponentská a redakční zpětná vazba (kolo 3: kapitola 3, revize 4–5 a posouzení výstupu Claude Code)

Hodnoceny jsou nová kapitola `prace/kapitoly/03_dan_a_casova_osa.tex`, revidované kapitoly `prace/kapitoly/04_data_a_metodika.tex` a `prace/kapitoly/05_vysledky.tex`, přílohy `prace/prilohy.tex`, aktualizované `OSNOVA.md` a `prace/STYL.md`, přeložené PDF `prace/main.pdf` a přiložený výstup Claude Code (rozhodnutí u kapitoly 3 a 17 návrhů k úpravě kapitoly 4).

---

## 1. Celkové hodnocení současného stavu práce

Práce udělala za poslední kolo další velký skok a začíná skutečně znít jako souvislá, sebevědomá semestrální práce z empirických financí:
- **Kapitola 3 se stylisticky povedla nejlépe z celého dosavadního rukopisu:** průměrná délka věty je **16,1 slova** (jen 4 % vět pod 8 slov, 30 % nad 20 slov), výklad má jasnou dějovou linii (zda daň vznikne → jaká bude → parametry a výjimka ČEZ → zpětné zdanění → schválení) a rozdělení do dvou podkapitol (`3.1` a `3.2`) drží text pohromadě.
- **Většina technických a prezentačních vad z minulého kola je čistě vyřešená:** v `main.pdf` zmizela zdvojená poznámka pod grafem volatility (nyní graf 4, s. 14 PDF), tabulky 2 a 19 mají správné pomlčky (`Durbin–Watson` apod.), zmizely neohrabané APA závorky s právními formami (`[ČEZ]`, `[KB]`, `[EC]`), `Evropská komise` je česky, v 5.7.3 je správně `ve 14,5 %`, v příloze D přibyla tabulka 20 pro Erste Group a doplňkové události a v kapitole 5 úplně zmizelo 22× opakované `vychází`.
- **Přesun tabulky tržního modelu a diagnostiky (tabulka 2) do oddílu 4.4 vyřešil předčasné předbíhání výsledků** z minulého kola – čtenář nyní vidí diagnostická $p$-hodnotová data přesně v okamžiku, kdy se jimi zdůvodňuje přechod od OLS k SQ, GARCH-t a AR(1).

Zbývají ale **čtyři důležité věci**, na které je dobré zareagovat dříve, než dopíšete kapitoly 1, 2 a 6:
1. **Kapitola 3 má několik nenápadných citačních a věcných děr** (chybějící citace `mf2022` a `patria2022` v textu u přesných časů 18:15 a 16:07, nezdůvodněná aktualizace *po závěru burzy*, nevyužitý graf 1 v textu, nejasná role `E0c1`/`E0c2` mimo tabulku 1 a trojcestný nesoulad ve sloupci Zdroj v tabulce 1).
2. **Kapitola 4 je oproti kolu 2 výrazně lepší (úvodní odstavec, rovnice (3), tabulka 2, Erste, simulace), ale stále potřebuje ještě jeden redakční průchod:** 17 připomínek Claude Code míří většinou přesně na zbývající logické švy (hlavně #1, #2, #3, #4, #6, #10), je ale nutné je zapracovat **úsporně a v plynulých souvětích** – jinak vrátí telegrafický rytmus a přestřelí strop 6 000 znaků. Navíc Claude Code přehlédl pár důležitých věcí (stále slabé zdůvodnění rozdílu oproti CAPM ve 4.2, vazba tabulky 2 ve 4.4 na oddíl 5.1, chybějící odkaz na přílohu A u `SQ se uvádí bez korekce`).
3. **Do kapitoly 5 se při mazání `vychází` nenápadně vrátily dvě drobné stylistické regrese:** **`dosáhl` se zápornými čísly** (např. *„dosáhl −12,01 %“*, *„dosáhl −0,07 %“*) a věcně nešťastné ***„AR portfolia klesl na −2,63 %“*** (AR není časová úroveň, která by odněkud klesala). Navíc tabulka 4 na s. 12 PDF skočí hned pod nadpis `5.5` bez jediného úvodního řádku.
4. **Nový rozpočet v `OSNOVA.md` (2 000 / 3 000 / 2 200 / 5 400 / 13 500 / 2 700) je vychýlený v neprospěch kapitol 1, 3 a hlavně 6:** kapitola 5 dostala téměř polovinu celé práce (47 %), zatímco klíčová *Diskuse a závěr* má jen 2 700 znaků (1,5 NS). Vyplatí se rozpočet ještě před psaním kapitol 1, 2 a 6 mírně vyrovnat.

---

## 2. Kritické posouzení výstupu Claude Code

### A. K rozhodnutím Claude Code v kapitole 3 („Co jsem z podkladů nepoužil“ a „Na co si dát pozor“)

| Bod od Claude Code | Můj posudek | Zdůvodnění a doporučení |
|---|---|---|
| Vynechat **dividendu KB ze 4. 10.** v kap. 3 | **Souhlas** | Leží v $t = -3$ mimo krátká okna a poznámka pod grafem 2 v kap. 5 ji vysvětluje přesně tam, kde čtenář vidí skok křivky bank. |
| Vynechat **zářijové zprávy a komentáře z 10. a 12. 10.** v kap. 3 | **Spíše souhlas** | Při přísném rozpočtu patří do 5.7.3 a 5.3. Pokud nechcete v kap. 5 rozšiřovat rozsah, `sustr2022b` nepotřebujete. |
| Vynechat **16:25 a náhodný konec aukce** | **Souhlas** | Pro logiku přiřazení dne $t = 0$ stačí aukce 16:10–16:15. |
| Vynechat **čas aktualizace Patrie v 17:52** | **NESOUHLAS** | Právě to, že článek z 16:07 byl aktualizován **až po závěru burzy (v 17:52)**, vysvětluje, proč nelze ověřit, co investoři před aukcí v 16:15 četli! Pouhé „později byl aktualizován“ je neúplné (kdyby šlo o aktualizaci v 16:09, problém by nenastal). Přidejte čtyři slova: *„až po závěru burzy v 17:52“*. |
| Vynechat **výhradu o rozdělení ČEZ k projevu z 22. 6.** | **Souhlas** | Text správně mluví jen o „státní kontrole výroby v klíčových elektrárnách“. |
| **Tabulka 1: E3 má zdroj `ČTK`** místo `PSP ČR` | **Souhlas + DOPLNIT** | Claude Code našel jen polovinu nesouladu! V tabulce 1 (s. 1 PDF) jsou v kolonce Zdroj ještě dva další rozpory: (1) řádky E0a a E0b píší `ČT` (a poznámka vysvětluje „ČT značí web ČT24“), ale řádek E2 píše `ČTK, ČT24` – přitom pro obrat vlády u E2 je zdrojem **`Patria.cz`**, kterou citujete ve zdroji pod tabulkou, ale v tabulce chybí; (2) poznámka pod tabulkou definuje `PSP ČR`, ačkoli zkratka v tabulce nikde není. V `R/07_vystupy.R` sjednoťte sloupec Zdroj na: `ČT24`, `ČT24`, `MF ČR`, `ČTK, Patria.cz`, `PSP ČR`. |
| **Graf 1: popisek „zestátnění ČEZ“** vs. zdroj „rozdělení“ | **Souhlas** | Určitě opravit v `R/07_vystupy.R` na „Zprávy o rozdělení ČEZ (18.–20. 5.)“, aby si graf a vlastní poznámka pod ním neodporovaly. |
| **Zkratka KB bez rozepsání v kap. 3** (s tím, že se zavede v kap. 1) | **Souhlas, ale pozor na kap. 4!** | Pokud se `Komerční banka (KB)` zavede v kap. 1, musíte v `04_data_a_metodika.tex` (ř. 3) odstranit opakované rozepisování `Komerční banka (KB)` → jen `KB`. |

### B. Audit všech 17 návrhů Claude Code ke kapitole 4

Claude Code odvedl u kapitoly 4 **velmi dobrou věcnou korekturu** – zejména body #1–#4 jsou skutečně klíčové. Jako redaktor bych ale u jeho návrhů rozlišil tři skupiny a upozornil na **dvě pasti**: (a) doslovné převzetí všech 17 návrhů nafoukne kapitolu 4 o ~500–700 znaků nad strop 6 000 znaků; (b) část jeho návrhů vrací do kapitoly 4 krátké 6–10slovné telegrafické věty proti pravidlu 1 v `STYL.md`.

- **Určitě převzít (ale stylisticky provázat do plynulých vět):**
  - **#1 (ř. 9, LS):** *Naprostý souhlas* – současná formulace „rozptyl rozdílu zachytí i společné pohyby“ je věcně obráceně. Společné šoky se v rozdílu `ČEZ − banky` odečtou a rozptyl rozdílu zohledňuje kovarianci obou řad.
  - **#2 (ř. 9, logaritmy u portfolia):** *Naprostý souhlas* – „proto“ v textu nemá oporu; doplnění, že logaritmy lze sčítat v čase, ale ne průměrovat napříč akciemi, vše vyjasní.
  - **#3 (ř. 58, GARCH aktualizace a simulace):** *Souhlas* – současná třívětá pasáž je příliš zhuštěná; vysvětlení, proč dvoudenní okno vyžaduje simulaci, si 2 jasné věty zaslouží.
  - **#4 (ř. 21, definice AR):** *Naprostý souhlas* – definovat AR zpředu (rozdíl skutečného a předpovězeného výnosu), teprve pak dodat, že mimo odhadovací okno jde o chybu predikce.
  - **#5 (ř. 3, clustering → korelace):** *Souhlas* – stačí vložit krátkou klauzuli, že společné šoky v témže dni narušují nezávislost abnormálních výnosů.
  - **#7 (ř. 7, nulové výnosy → řídké obchodování):** *Souhlas* – doplnit, že nízký podíl vylučuje problém řídkého obchodování (*thin trading*).
  - **#8 (ř. 21, cena za dubnový konec okna):** *Souhlas* – „Cenou za toto okno je předpoklad…“ je přesnější a odborně poctivější.
  - **#10 (ř. 41, motivace ADF):** *Souhlas* – jedna krátká věta o nutnosti stacionarity pro regresi časových řad.
  - **#11 (ř. 56, pořadí vět u GARCH a AR(1)):** *Souhlas* – přesunout větu o novém odhadu $\alpha$ a $\beta$ v GARCH-t do předchozího odstavce hned za představení GARCH-t; pak DW ($p = 0{,}004$) u LS okamžitě přejde v AR(1).
  - **#12 (ř. 26, kumulace konstanty a opakovaná definice $t=0$):** *Souhlas* – opakovanou definici $t=0$ v 4.2 vyhodit (stačí odkaz na oddíl 3.2), čímž ušetříte ~85 znaků na jiné úpravy!
  - **#13 (ř. 48, omezení SQ), #14 (ř. 54, zavedení zkratky GARCH-t), #15 (ř. 62, vysvětlení „rodiny“), #16 (ř. 64, souběhy † v korekci), #17 (ř. 68, zasazení síly testu):** *Souhlas se všemi pěti* – u #17 ale spojte obě krátké věty do jedné plynulé (*„Nevýznamný výsledek proto ještě neznamená nulovou reakci; jak velký pohyb by test dokázal zachytit, vyjadřuje jeho síla (oddíl 5.7.3).“*).
- **Převzít, ale ještě vylepšit nad rámec Claude Code:**
  - **#6 (ř. 7, začátek 4.1):** Claude Code správně upozorňuje, že 4.1 začíná poklesem PX bez přípravy. Ještě logičtější než jeho dílčí věta je **prohodit pořadí v odstavci**: nejprve představit *vzorek a datový zdroj* (tři hlavní akcie z Yahoo Finance, oprava dividendy KB, kalendář PSE, nulové výnosy), a teprve v dalším odstavci vysvětlit *tržní benchmark* (proč k odhadu běžného výnosu potřebujeme trh neovlivněný zkoumanými tituly → STOXX 600 místo PX). Přesně tak postupuje čtenářova hlava.
  - **#9 (ř. 37, dummy regrese a nulové reziduum):** Navrhovaný dodatek *„Dny událostí tak odhad rozptylu neovlivní a koeficient se přesně rovná AR“* je dobrý, ale přidejte ještě krátkou poznámku, proč se používá **klasický** $F$-test (nulové reziduum v jediném dni brání běžnému použití HC/HAC oprav), a v poslední větě opravte vágní *„zda byl výnos při E2 **nižší**“* na přesnější ***„zápornější“*** (v souladu s `OSNOVA.md` ř. 24).
- **Co Claude Code ke kapitole 4 přehlédl:**
  1. **Napojení na CAPM z kurzu (ř. 15) je stále slabé a začíná řečnickou otázkou:** *„Jaký výnos lze při daném pohybu trhu čekat bez zprávy o dani? Podobně jako v regresi CAPM s konstantou se metodou nejmenších čtverců (OLS) odhaduje vztah k trhu, zde ovšem bez odečtení bezrizikové sazby.“* Chybí klíčová půlvěta *proč* se bezriziková sazba neodečítá (v krátkých denních oknech má zanedbatelný vliv) a *co* zde znamená volná konstanta (průměrný trend v odhadovacím okně, nikoli rovnovážná Jensenova alfa). A úvodní otázku lépe nahradit klidnou oznamovací větou, aby 4.2 nevybočovala ze stylu ostatních oddílů.
  2. **Chybějící odkaz na přílohu A u `SQ se uvádí bez korekce` (ř. 64):** V příloze A (s. 23 PDF) už máte skvělé vysvětlení `Výběrové kvantily` ($2/251 > 0{,}05/40$) i `Rozsah testů` (proč 40 testů). Odkazem `(příloha A)` přímo za *„SQ se uvádí bez korekce“* (nebo vložením 4 slov *„kvůli dolní mezi $2/251$“*) tento výklad zpřístupníte už při čtení metodiky.
  3. **Citace Yahoo Finance jako `\textcite` (ř. 7):** *„Korunové ceny z portálu Yahoo Finance (b. r.) byly…“* zní s `(b. r.)` uprostřed věty trochu mechanicky; přirozenější je závorková citace na konci věty `\parencite{yahoo_bez_roku}` (stejně jako u Investing.com o větu dříve).

---

## 3. Podrobné nálezy po kapitolách a napříč prací

### Kapitola 3: Daň a časová osa událostí (`03_dan_a_casova_osa.tex` – 2 692 zn)
- **Ř. 3 – kritérium výběru zpráv proti data-miningu:** *„Cena akcie může na daň reagovat dřív, než daň začne platit. Stačí, aby investoři změnili odhad její pravděpodobnosti, rozsahu nebo období. V roce 2022 k tomu dalo postupně důvod pět hlavních zpráv (tabulka 1).“* – Pěkný úvod, ale klíčová ochrana proti námitce „vybíral jste dny podle propadů“ (*zprávy vybrané nezávisle na vývoji cen podle obsahu a doložené dobovým zdrojem*) zůstala jen v poznámce pod tabulkou 1. Jedna vsuvka v ř. 3 (*„pět hlavních zpráv vybraných podle obsahu nezávisle na pohybech cen“*) ji dostane přímo do hlavního textu.
- **Ř. 7 – nejasný status `E0c1` a `E0c2`:** Text mluví o „pěti hlavních zprávách (tabulka 1)“ a hned o tři věty později zavádí `E0c1` a `E0c2`, které v tabulce 1 vůbec nejsou! Jedna půlvěta (*„oba srpnové výroky se testují v H1 doplňkově pro banky“*) předejde zmatku čtenáře i při čtení poznámky pod tabulkou 3 v kapitole 5.
- **Ř. 14 a ř. 27 – chybějící citace primárního zdroje `mf2022` a `patria2022` v textu:**
  - V ř. 14 u *„Večerní návrh Ministerstva financí (E1) navzdory tomuto úniku zahrnul i ČEZ“* citujete pouze makléřský komentář `(Raška, 2022)`, nikoli samotnou tiskovou zprávu MF (`mf2022`).
  - V ř. 27 u *„říjnové oznámení z 18:15 na 7. října. Článek o obratu vlády vyšel 19. října v 16:07, ještě před aukcí. Později byl aktualizován…“* chybí u obou přesných časových značek citace (`mf2022` a `patria2022`), chybí pojmenování portálu Patria.cz a chybí zásadní údaj, že aktualizace proběhla **až po závěru burzy v 17:52**.
- **Ř. 16 – srozumitelnost „přirážky 60 %“ pro neznalého čtenáře a kontrast s EU:**
  - *„Přirážka 60 % se měla v letech 2023–2025 vztahovat na část zisku nad průměrem let 2018–2021 zvýšeným o pětinu.“* – Pro čtenáře, který českou daň nezná, doplňte do závorky *(nad rámec standardní 19% daně z příjmů právnických osob)* a u věty o evropském nařízení přidejte kontrastní spojení (*„Oproti tomu evropské nařízení…“*), aby okamžitě vynikl rozdíl mezi unijním a českým opatřením.
- **Ř. 18 – nevyužitý graf 1 (`final_graf0_casova_osa`):** Graf 1 (s. 2 PDF) je v textu jen mimochodem zmíněn v závorce u E3. Jedna vlastní věta o tom, co v grafu 1 vidíme (prudký růst ČEZ během odhadovacího okna, květnový výkyv po úvahách o rozdělení a následný ústup ceny v období letních a podzimních zpráv oproti mnohem plošší křivce bankovního portfolia), přirozeně propojí kapitolu 3 s vysokou konstantou $\alpha$ ČEZ i dubnovým koncem odhadovacího okna v kapitole 4!
- **Ř. 31 – křížek `†` u valné hromady ČEZ:** *„V úterý po anketě zasedala valná hromada ČEZ, o dividendě však rozhodla až po závěru burzy.“* – Zní to trochu jako argument, proč tam `†` *nemusí* být. Přidejte krátký důvod, proč je den přesto označený: *„přesto nelze oddělit dopad samotného jednání a očekávání akcionářů od doznívání nedělní ankety“* (případně *„v úterý zasedala valná hromada ČEZ, takže dvoudenní okno mohla ovlivnit očekávání kolem dividendy, i když výsledek hlasování byl znám až po závěru“*).

### Kapitola 4: Data a metodika (`04_data_a_metodika.tex` – 5 705 zn)
- K výše vyhodnoceným 17 bodům Claude Code přidávám jeden **architektonický bod k tabulce 2 (`final_tab5_trzni_model`)**:
  - Tabulka 2 nyní leží na **straně 5 PDF** (oddíl 4.4), ale její levou polovinu ($\alpha$, $\beta$, $R^2$, $\sigma$) komentuje až oddíl **5.1** na **straně 7 PDF**! Čtenář se tak musí vracet o dvě strany zpět.
  - **Dvě čistá řešení:**
    - *Varianta A (doporučená, ušetří i ~500 znaků v kap. 5):* V oddílu **4.4** nechat tabulku 2 jako „Odhad tržního modelu a diagnostika“, přidat k ní 1 krátký odstavec o odhadech (citlivost KB vs. Monety a kladná $\alpha = 0{,}232\,\%$ u ČEZ s odkazem na krátká okna), a v **kapitole 5** tím celý oddíl 5.1 **zrušit** (začít rovnou výsledky událostí: `5.1 Reakce na zprávy o dani (H1)`). Zbavíte se skákání mezi stranami 5 a 7 i celého duplicitního 3. odstavce v 5.1!
    - *Varianta B (pokud chcete oddíl 5.1 zachovat):* Zkrátit 5.1 na jediný hutný odstavec (vyhodit celý 3. odstavec `Od června do prosince…`, který opakuje 4.4, 4.5 a 5.7.3) a v první větě 5.1 explicitně odkázat *(tabulka 2 v oddíle 4.4)*, aby čtenář věděl, že se má vrátit o dvě strany zpět.

### Kapitola 5: Výsledky (`05_vysledky.tex` – ~18 400 zn)
- **Stylistické regrese při nahrazování `vychází`:**
  - `dosáhl` se zápornými hodnotami: *„dosáhl jednodenní AR ČEZ −12,01 %“* (5.2, ř. 22), *„dosáhl AR v OLS −7,46 %“* (5.2, ř. 26), *„dosáhl CAR stejně váženého portfolia −0,07 %“* (5.5, ř. 87). Použijte *činil, vykázal, představoval, zůstal na hodnotě −0,07 %*.
  - *„AR portfolia klesl na −2,63 %“* (5.2, ř. 41): jednodenní AR není stavová veličina, která klesla z jiné hodnoty → opravit na *„AR portfolia činil −2,63 %“* nebo *„portfolio zaznamenalo abnormální ztrátu 2,63 %“*.
- **Nevyužitá tabulka 20 (`Doplňkové události a Erste Group`) v textu kapitoly 5:**
  - V 4.1 správně odkazujete na tabulku 20, ale v kapitole 5 o výsledcích Erste ani o E2b/E4a/E4b nepadne ani jediná věta. Přidejte v 5.2 (v odstavci *Banky*) jednu stručnou větu: *„U nepřímo dotčené Erste Group ani u doplňkových legislativních milníků (E2b, E4a, E4b) rovněž nenastal nezkreslený statisticky významný pokles (příloha D, tabulka 20).“*
- **Sazba tabulky 4 na s. 12 PDF (`05_vysledky.tex`, ř. 78):**
  - `\tabulka[!htbp]{tab4}` je hned za `\subsection{Ekonomická velikost reakcí}`, takže tabulka stojí přímo pod nadpisem bez úvodního textu a první odstavec se láme dvěma řádky na spodek strany 12. Přesuňte `\tabulka{tab4}` až za první odstavec (ř. 83) a odstraňte `!`.
- **Propojení 5.5 s odhadem MF z kapitoly 3.1:**
  - V 3.1 už nyní uvádíte odhad MF ~50 mld. Kč/rok za energetiku (85 mld. celkem). V 5.5 (ř. 83) přidejte krátkou vloženou větu/klauzuli pro řádovou představu (*„což řádově převyšuje tehdejší roční odhad MF pro celou energetiku, jde však o jednorázové přehodnocení víceletého dopadu a částky nelze zaměňovat se samotnou daní“*).
- **5.3, ř. 56 – drobné zpřesnění k přehledům Fio banky:**
  - *„V dobových přehledech Fio banky je pro tento den doloženo snížení cílové ceny ČEZ, žádná nová zpráva o dani se v nich však neobjevuje (Fio banka, 2022b, 2022c).“* – Přesnější je odlišit, že novou daňovou zprávu neuvádí ranní ani večerní přehled a snížení cílové ceny uvádí večerní report (`2022b`).

### Přílohy a bibliografie (`prilohy.tex`, `main.pdf` s. 18–34)
- **Celkový dojem z příloh je výborný:** nová vysvětlení `Rozsah testů` a `Výběrové kvantily` (s. 23 PDF), `Předpověď volatility` s funkčním odkazem (s. 26 PDF), zpřesněná formulace u `Yahoo Finance (b. r.)` (s. 29 PDF) i odkomentovaná tabulka 20 (s. 34 PDF) fungují skvěle.
- **Jediná drobnost:** v poznámce tabulky 20 (s. 34 PDF, `prilohy.tex` ř. 170) stojí `CNN Prima` místo plného `CNN Prima NEWS` (jak máte v bibliografii u Veselého, 2022).

---

## 4. Revize rozpočtu znaků a strategie krácení

Váš postup v `OSNOVA.md` – **nejdřív dopsat kapitoly 1, 2 a 6, pak přeměřit celek proti 28 800 znakům a krátit podle tabulky priorit od nejmenší ztráty** – je strategicky výborný. Souhlasím i s vaším pořadím škrtů v kapitole 5 (začít rozpisem 5.7.1, pak 5.7.4, 5.7.3, 5.7.2, potom duplicitní čísla v 5.2).

Mám ale jednu **zásadní redakční výhradu k cílovým podílům v nové tabulce rozpočtu (`OSNOVA.md`, ř. 30–38)**:

| Kapitola | Váš současný cíl | Dnešní stav | Doporučený vyváženější cíl | Proč posunout |
|---|---:|---:|---:|---|
| 1. Úvod a hypotézy | 2 000 (1,11 NS) | nenapsáno | **2 200** (1,22 NS) | 2 000 je na motivaci + VO + 3 hypotézy s ekonomickou logikou + přínos velmi těsné. |
| 2. Dosavadní poznatky | 3 000 (1,67 NS) | nenapsáno | **3 100** (1,72 NS) | Stačí tak akorát na Schwerta/Bindera + Uvírovou + Seeuwse + De Vita + Allee + incidence. |
| 3. Daň a časová osa | 2 200 (1,22 NS) | **2 692** | **2 500** (1,39 NS) | Kap. 3 se čte skvěle; násilně z ní škrtat 500 zn by zničilo její srozumitelnost. |
| 4. Data a metodika | 5 400 (3,00 NS) | **5 705** | **5 600** (3,11 NS) | Po zapracování návrhů z kola 3 + úspoře na duplicitě $t=0$ se pohodlně udrží kolem 5 600 zn. |
| 5. Výsledky (vč. 5.7) | 13 500 (7,50 NS) | **18 403** | **12 000** (6,67 NS) | 13 500 zn = 47 % celé práce; 12 000 zn je stále 42 % práce a uvolní 1 500 zn pro úvod, osu a diskusi! |
| 6. Diskuse a závěr | 2 700 (1,50 NS) | nenapsáno | **3 400** (1,89 NS) | **Největší riziko:** vměstnat Uvírovou, Seeuwse, Itálii/Británii, omezení i Závěr do 2 700 zn by závěr práce zbytečně zploštilo. |
| **Celkem** | **28 800 (16 NS)** | | **28 800 (16 NS)** | |

Pokud navíc využijete **Variantu A** (přesun stručného výkladu $\beta$, $\sigma$ a $\alpha$ k tabulce 2 ve 4.4 a zrušení celého oddílu 5.1, kde dnes jen 3. odstavec zbytečně opakuje 4.4/4.5), získáte v kapitole 5 okamžitě čistou úsporu přes **1 000 znaků** a zbavíte se nejhoršího skákání mezi stranami 5 a 7.

---

## 5. Ukázkové přepisy („před a po“)

### Přepis 1: Kapitola 3 – doplnění citací, času 17:52, kontextu grafu 1 a 60% přirážky při mírném zkrácení

**Před (`03_dan_a_casova_osa.tex`, ř. 14–18 a 27–31 – ~1 750 znaků):**
> Ráno 6. října popsal komentář Fio banky předběžnou podobu daně pro šest největších bank a připustil vynechání ČEZ (Hadroušek, 2022). Večerní návrh Ministerstva financí (E1) navzdory tomuto úniku zahrnul i ČEZ (Raška, 2022). U bank tak oznámení spíše potvrdilo dřívější záměr, u ČEZ však mohlo ukončit naději na výjimku.
>
> Přirážka 60 % se měla v letech 2023–2025 vztahovat na část zisku nad průměrem let 2018–2021 zvýšeným o pětinu. Z 85 mld. Kč očekávaných za rok 2023 připadalo asi 50 mld. na celou energetiku a 33 mld. na banky (MF ČR, 2022b, s. 4–5). Evropské nařízení, dohodnuté 30. září a přijaté 6. října, omezilo příjmy vybraných výrobců elektřiny a zavedlo solidární příspěvek fosilních odvětví, nikoli však zdanění bank (Rada EU, 2022a, čl. 6 a 14; Rada EU, 2022b).
>
> Ani oznámené období nebylo konečné. Koaliční lídři chtěli 18. října zpětně zdanit i rok 2022 (E2), vláda se však druhý den přiklonila k začátku v roce 2023 (ČTK, 2022c; Patria.cz, 2022). Při hlasování Sněmovny (E3) čtyři týdny po oznámení (graf 1) už zbývala hlavně otázka, zda návrh projde.
>
> *[3.2]* Dnem nula ($t=0$) je první seance, jejíž závěrečný kurz mohla zpráva ovlivnit. V Praze jej určuje aukce od 16:10 přibližně do 16:15 (BCPP, 2020; Tománek, 2021). Víkendové zprávy tak připadají na pondělí a říjnové oznámení z 18:15 na 7. října. Článek o obratu vlády vyšel 19. října v 16:07, ještě před aukcí. Později byl aktualizován, takže nelze ověřit, co investoři před závěrem věděli. […] Tři souběhy připadají na den nula či další seanci a výsledky je značí $\dagger$. V úterý po anketě zasedala valná hromada ČEZ, o dividendě však rozhodla až po závěru burzy (ČEZ, 2023, s. 22; ČTK, 2022a).

**Po (návrh přepisu – ~1 690 znaků; kratší, fakticky úplnější a lépe provázané s grafem 1):**
> Ráno 6. října popsal komentář Fio banky předběžnou podobu daně pro šest největších bank a připustil vynechání ČEZ (Hadroušek, 2022), večerní návrh Ministerstva financí (E1) však navzdory tomuto úniku ČEZ zahrnul (MF ČR, 2022a; Raška, 2022). U bank tak oznámení spíše potvrdilo dřívější záměr, zatímco u ČEZ mohlo ukončit naději na výjimku.
>
> Navržená 60% daňová přirážka (nad rámec standardní 19% daně z příjmů právnických osob) se měla v letech 2023–2025 vztahovat na část zisku nad průměrem let 2018–2021 zvýšeným o pětinu; z 85 mld. Kč očekávaných za rok 2023 připadalo asi 50 mld. na energetiku a 33 mld. na banky (MF ČR, 2022b, s. 4–5). Oproti tomu evropské nařízení, dohodnuté 30. září a přijaté 6. října, omezilo příjmy výrobců elektřiny a zavedlo solidární příspěvek fosilních odvětví, nikoli však zdanění bank (Rada EU, 2022a, čl. 6 a 14; Rada EU, 2022b).
>
> Ani časová působnost nebyla konečná: koaliční lídři 18. října navrhli zpětně zdanit již rok 2022 (E2), vláda se však následující den přiklonila k začátku v roce 2023 (ČTK, 2022c; Patria.cz, 2022), takže při listopadovém hlasování Sněmovny (E3) už zbývala hlavně otázka samotného přijetí. Jak ukazuje graf 1, akcie ČEZ během letních a podzimních zpráv odevzdaly velkou část předchozího růstu, zatímco portfolio bank se pohybovalo v užším pásmu.
>
> *[3.2]* Dnem nula ($t=0$) je první seance, jejíž závěrečný kurz mohla zpráva ovlivnit. V Praze jej určuje aukce přibližně mezi 16:10 a 16:15 (BCPP, 2020; Tománek, 2021), takže víkendové zprávy připadají na pondělí a říjnové oznámení z 18:15 na 7. října (MF ČR, 2022a). Zpráva portálu Patria.cz o obratu vlády vyšla 19. října v 16:07 ještě před aukcí, ale byla aktualizována až po závěru burzy v 17:52, takže nelze ověřit, jakou verzi investoři před závěrem četli (Patria.cz, 2022). […] Tři souběhy zasahují přímo do krátkých oken a výsledky je značí $\dagger$: v úterý po anketě zasedala valná hromada ČEZ, takže dvoudenní okno mohla ovlivnit očekávání kolem dividendy, byť výsledek hlasování byl znám až po závěru (ČEZ, 2023, s. 22; ČTK, 2022a).

---

### Přepis 2: Kapitola 4 – 4.1 a 4.2 (zapracování bodů #1, #2, #4, #6, #7, #8, #12 + napojení na CAPM bez rozsekání vět)

**Před (`04_data_a_metodika.tex`, ř. 7–26 – ~1 930 znaků):**
> **4.1 Data a konstrukce řad**
> Pokles sledovaných titulů by snížil i index PX a část ztráty by se tím připsala trhu. Trh proto zastupuje cenový index STOXX Europe 600 v eurech (Investing.com, b. r.). Korunové ceny z portálu Yahoo Finance (b. r.) byly po doplnění chybějící dividendy KB zarovnány na pražské obchodní dny. Z 503 výnosů za roky 2021 a 2022 bylo u hlavních akcií nejvýše 7 % nulových (příloha D, tabulka 14).
>
> Logaritmy poměrů sousedních cen upravených o dividendy umožňují sčítat výnosy v čase. Společnou reakci bank měří stejně vážené portfolio. Na logaritmický výnos se proto převádí až průměr obou prostých denních výnosů. U H2 se od výnosu ČEZ odečte výnos portfolia, takže rozptyl rozdílu (LS) zachytí i společné pohyby.
>
> Erste Group se sleduje zvlášť, protože ji daň zasahuje nepřímo přes Českou spořitelnu (příloha D, tabulka 20). Kontrolními tituly mimo dosah daně jsou pojišťovna Vienna Insurance Group (VIG) a mimo finanční sektor Philip Morris ČR.
>
> **4.2 Tržní model a abnormální výnosy**
> Jaký výnos lze při daném pohybu trhu čekat bez zprávy o dani? Podobně jako v regresi CAPM s konstantou se metodou nejmenších čtverců (OLS) odhaduje vztah k trhu, zde ovšem bez odečtení bezrizikové sazby.
> *(rovnice 1)*
> V den $t$ značí $R_{it}$ výnos řady $i$ a $R_{mt}$ výnos indexu. Konstanta $\alpha_i$ udává očekávaný výnos při nulovém výnosu trhu, $\beta_i$ citlivost na trh a $\varepsilon_{it}$ náhodnou odchylku.
>
> Odhad z 250 seancí od 4. 5. 2021 do 29. 4. 2022 předchází květnovým úvahám o rozdělení ČEZ (ČT24, 2022a). U listopadového hlasování se tak předpokládá stabilita parametrů přes půl roku. Obdobou rezidua mimo odhadovací okno je chyba předpovědi při známém výnosu trhu (MacKinlay, 1997, s. 20–21).
> *(rovnice 2)*
> Stříšky označují odhady, $AR$ denní a $CAR$ kumulovaný abnormální výnos za okno $W$. Dnem nula je první seance, jejíž závěr mohla zpráva ovlivnit (kapitola 3). Okna $[0]$ a $[0,+1]$ omezují vliv dalších zpráv i kumulaci konstanty, zatímco $[-1,+1]$ a $[-5,+5]$ zachycují také předchozí vývoj.

**Po (návrh přepisu – ~1 990 znaků; prakticky shodná délka, nulové věcné chyby, plynulý odborný tón):**
> **4.1 Data a konstrukce řad**
>
> Korunové ceny tří hlavních akcií za roky 2021 a 2022 pocházejí z portálu Yahoo Finance (b. r.), kde byly po doplnění chybějící dividendy KB zarovnány na pražské obchodní dny; z 503 denních výnosů činí podíl nulových u hlavních titulů nejvýše 7 %, což vylučuje problém řídkého obchodování (příloha D, tabulka 14). Erste Group se sleduje odděleně, neboť ji daň zasahuje jen nepřímo přes Českou spořitelnu (tabulka 20), zatímco kontrolními tituly mimo působnost daně jsou pojišťovna Vienna Insurance Group (VIG) a nefinanční Philip Morris ČR. Běžný vývoj trhu je potřeba měřit benchmarkem, který sledované akcie samy výrazně neovlivňují; v domácím indexu PX mají naopak velkou váhu a jejich pokles by snížil samotný index, proto trh zastupuje evropský cenový index STOXX Europe 600 (Investing.com, b. r.).
>
> Denní výnosy se počítají jako logaritmy poměrů sousedních cen upravených o dividendy, neboť logaritmické výnosy lze přesně sčítat v čase, nikoli však průměrovat napříč akciemi. U stejně váženého portfolia bank se proto na logaritmus převádí až denní průměr prostých výnosů KB a Monety. Pro testování H2 slouží přímo rozdíl logaritmických výnosů ČEZ a portfolia bank (LS), v němž se společné tržní šoky z velké části odečtou a jehož rozptyl zohledňuje vzájemnou závislost obou řad.
>
> **4.2 Tržní model a abnormální výnosy**
>
> Očekávaný výnos bez vlivu zprávy o dani odhaduje statistický tržní model, jenž má stejnou lineární podobu jako empirická regrese CAPM s konstantou, ale neodečítá bezrizikovou sazbu – v krátkých denních oknech má její změna zanedbatelný vliv a volná konstanta zde pouze zachycuje průměrný trend v odhadovacím období. Pro každou řadu se metodou nejmenších čtverců (OLS) odhadne vztah
> *(rovnice 1)*
> kde $R_{it}$ a $R_{mt}$ označují výnos řady $i$ a indexu v den $t$, $\alpha_i$ očekávaný výnos při nulovém pohybu trhu, $\beta_i$ citlivost na trh a $\varepsilon_{it}$ náhodnou odchylku. Jednotné odhadovací okno o 250 seancích od 4. 5. 2021 do 29. 4. 2022 končí před květnovými úvahami o rozdělení ČEZ (ČT24, 2022a); cenou za čistotu odhadu je předpoklad, že parametry platily i u listopadového hlasování o půl roku později.
>
> Abnormální výnos ($AR$) vyjadřuje rozdíl mezi skutečným výnosem a předpovědí modelu při daném pohybu trhu, tedy chybu předpovědi mimo odhadovací okno, a jeho součtem přes seance okna $W$ vzniká kumulovaný abnormální výnos ($CAR$) (MacKinlay, 1997, s. 20–21):
> *(rovnice 2)*
> kde stříšky značí odhady OLS a den $t=0$ určuje oddíl 3.2. Pro rozhodování o hypotézách slouží krátká okna $[0]$ a $[0,+1]$, v nichž se nasčítá jen malá část konstanty $\hat\alpha_i$ a klesá riziko souběžných zpráv, zatímco $[-1,+1]$ a $[-5,+5]$ dokreslují předchozí vývoj.

---

### Přepis 3: Kapitola 4 – závěr 4.4 a 4.5 (body #3, #11, #14–#17 bez ztráty plynulosti)

**Před (`04_data_a_metodika.tex`, ř. 54–68 – ~1 660 znaků):**
> Rozptyl $h_{t+1}$ spojuje konstantu $\omega$, čtverec poslední odchylky $\varepsilon_t$ s váhou $a$ a dosavadní rozptyl $h_t$ s váhou $b$. Odmocnina z rozptylu udává volatilitu. V GARCH-t připouští standardizované Studentovo rozdělení častější extrémy než normální rozdělení (Bollerslev, 1987, s. 542–543).
>
> Ljungův–Boxův test autokorelaci nezjistil, Durbinův–Watsonův test ji však u LS na prvním zpoždění zachytil ($p=0{,}004$). V GARCH-t se pro každou řadu znovu odhadují konstanta a beta. U LS navíc člen AR(1) přenáší do předpovědi část předchozí odchylky i se znaménkem.
>
> Po dubnu zůstávají parametry pevné, rozptyl se aktualizuje do dne před oknem. Pro další den se $p$ počítá přímo, pro delší horizont ze simulací, v nichž každý šok mění budoucí rozptyl (příloha C, Předpověď volatility). Kontrolní odhad volatility *ex ante* využívá jen dřívější dny mimo okna událostí.
>
> **4.5 Vyhodnocení hypotéz**
> Více testů zvyšuje riziko chybného zamítnutí. Holmova korekce omezuje při platných testech pravděpodobnost alespoň jedné takové chyby v rodině na 5 % (Holm, 1979, s. 65–67). […] H1 zahrnuje 40 testů, H2 čtyři (E1 a E2) a H3 celkem 16 exploratorních $F$-testů (příloha A, tabulky 5 až 7). Další rodinu tvoří 40 kontrolních testů. Korekce zahrnuje i souběhy a probíhá zvlášť pro každý model a rodinu. SQ se uvádí bez korekce. […] Reakce v procentech i korunách se vyčíslují pomocí OLS (příloha D, rovnice (5)). H1 či H2 podporuje záporný odhad v GARCH-t bez označeného souběhu, pokud je po korekci statisticky významný (oboustranné $p<0{,}05$). Síla testu udává pravděpodobnost zachytit účinek dané velikosti.

**Po (návrh přepisu – ~1 760 znaků; jen +100 zn navíc při plném zapracování všech bodů Claude Code!):**
> Rozptyl $h_{t+1}$ spojuje konstantu $\omega$, čtverec poslední odchylky $\varepsilon_t$ s váhou $a$ a dosavadní rozptyl $h_t$ s váhou $b$, přičemž jeho odmocnina udává volatilitu. Zvolená varianta se standardizovaným Studentovým rozdělením (GARCH-t) připouští častější extrémy než normální rozdělení a znovu odhaduje i konstantu a betu každé řady (Bollerslev, 1987, s. 542–543). Zatímco Ljungův–Boxův test autokorelaci nezjistil, Durbinův–Watsonův test ji zachytil na prvním zpoždění u řady LS ($p=0{,}004$), proto k ní GARCH-t přidává autoregresní člen AR(1) přenášející část předchozí odchylky i se znaménkem.
>
> Parametry volatility se odhadnou jednou na dubnovém okně a rozptyl se poté denně přepočítává až do posledního dne před oknem události, takže test zohledňuje i neklid těsně před zprávou. Pro jednodenní předpověď plyne $p$-hodnota přímo ze Studentova rozdělení, zatímco ve dvoudenním okně závisí rozptyl druhého dne na neznámém šoku z prvního dne, a proto se $p$ určuje simulací (příloha C, Předpověď volatility). Jako jednodušší kontrolu využívá analýza také výběrovou volatilitu z dřívějších dnů roku 2022 mimo okna událostí (*ex ante*).
>
> **4.5 Vyhodnocení hypotéz**
>
> S počtem testů roste riziko chybného zamítnutí, proto Holmova korekce omezuje pravděpodobnost alespoň jedné takové chyby v rodině – tedy ve skupině testů téže hypotézy – při platných dílčích testech na 5 % (Holm, 1979, s. 65–67). […] H1 zahrnuje 40 testů, H2 čtyři (E1 a E2), H3 celkem 16 exploratorních $F$-testů a kontrolní rodina dalších 40 testů (rozpis v příloze A, tabulky 5 až 7). Do korekce prováděné zvlášť pro každý model a rodinu vstupují i okna se souběžnou zprávou ($\dagger$), kdežto doplňkový test SQ se pro dolní mez $p = 2/251$ uvádí bez korekce (příloha A). […] Reakce v procentech i korunách se vyčíslují pomocí OLS (příloha D, rovnice (5)), avšak H1 či H2 podporuje pouze záporný odhad v GARCH-t bez označeného souběhu, pokud je po korekci statisticky významný (oboustranné $p<0{,}05$). Nevýznamný výsledek přitom neznamená nulovou reakci – jak velký pohyb by test dokázal zachytit, vyjadřuje jeho síla (oddíl 5.7.3).

---

## 6. Krátký checklist pro další postup (před psaním kapitol 1, 2 a 6)

1. **Dvě drobné opravy v `R/07_vystupy.R` (až budete přegenerovávat výstupy):**
   - `final_graf0_casova_osa`: změnit popisek `Zprávy o zestátnění ČEZ (18.–20. 5.)` na `Zprávy o rozdělení ČEZ (18.–20. 5.)`.
   - `final_tab1_udalosti`: sjednotit sloupec `Zdroj` na `ČT24`, `ČT24`, `MF ČR`, `ČTK, Patria.cz`, `PSP ČR` (a sladit s poznámkou pod tabulkou 1).
2. **Drobné opravy v hotových kapitolách 3, 4 a 5:**
   - **Kap. 3:** doplnit citace `mf2022` (ř. 14 a 27) a `patria2022` + `17:52` (ř. 27), upřesnit 60% přirážku nad rámec 19% DPPO (ř. 16), zmínit roli `E0c1`/`E0c2` (ř. 7), přidat 1 větu čtoucí graf 1 (ř. 18) a lehce vyjasnit křížek u VH ČEZ (ř. 31).
   - **Kap. 4:** zapracovat vylepšené návrhy #1–#17 podle Přepisů 2–3 výše, doplnit vysvětlení CAPM bez řečnické otázky (ř. 15) a po dopsání kap. 1 odstranit podruhé rozepsanou `Komerční banku (KB)` (ř. 3).
   - **Kap. 5:** odstranit `dosáhl` se zápornými čísly (ř. 22, 26, 87) a `klesl na −2,63 %` (ř. 41), posunout `\tabulka{tab4}` až za 1. odstavec oddílu 5.5, přidat 1 větu k výsledkům Erste / tabulce 20 a 1 klauzuli v 5.5 propojující částky v mld. Kč s odhadem MF z oddílu 3.1.
3. **Dopsat kapitoly 1, 2 a 6 s vyváženějším cílovým rozpočtem** (~2 200 + 3 100 + 3 400 = 8 700 zn), a teprve pak provést závěrečné krácení kapitoly 5 (ideálně se sloučením 5.1 k tabulce 2 ve 4.4 nebo vyhozením duplicitního 3. odstavce v 5.1) a zkontrolovat celkový součet proti stropu 28 800 znaků.
