# Jak reagovaly akcie ČEZ, Komerční banky a Monety na zprávy o windfall tax v roce 2022?

**Podrobná osnova semestrální práce a příprava k obhajobě** · Pro všechny kapitoly platí [stylový manuál STYL.md](prace/STYL.md).

Tomáš Gabriel · Empirické finance, VŠE · pracovní verze k 14. 12. 2026

**Stav rukopisu.** [Dosavadní poznatky](prace/kapitoly/02_dosavadni_poznatky.tex), [Daň a časová osa](prace/kapitoly/03_dan_a_casova_osa.tex), [Data a metodika](prace/kapitoly/04_data_a_metodika.tex) a [Výsledky](prace/kapitoly/05_vysledky.tex) jsou napsané. Citlivost uzavírá výsledky jako oddíl 5.6. Ekonomický výklad tržního modelu stojí u tabulky ve 4.4. Další [krácení kapitoly 5](#plán-závěrečného-krácení) přijde na řadu až po dopsání všech kapitol. Výklad vždy rozlišuje velikost reakce, statistickou významnost a podporu hypotézy.

**Hlavní myšlenka práce.** Největší záporný abnormální výnos ČEZ mezi sledovanými dny nastal už v červnu. U říjnového oznámení záleží na tom, odkdy reakci měříme a jakou volatilitu mohl trh očekávat. U obou bank se navíc pohyby někdy navzájem kompenzují.

[Zadání a hypotézy](CLAUDE.md#L8-L25) · [Pravidla pro závěry](CLAUDE.md#L294-L334) · [Tabulka hlavních výsledků](output/tables/final_tab2_hlavni_vysledky.csv) · [Úplná data pro H1 a H2](output/tables/zavery_hypotez.csv) · [Kontrasty H3](output/tables/final_priloha_h3.csv)

[Rozvržení práce](#rozpočet-čistého-textu) · [Podrobná osnova](#podrobná-osnova-po-kapitolách) · [Přílohy](#co-vložit-do-příloh) · [Obhajoba](#nácvik-obhajoby) · [Harmonogram](#doporučený-postup-do-odevzdání)

## Co musí čtenář po přečtení vědět

| Otázka | Co lze doložit | Kde končí důkaz |
|---|---|---|
| H1. Měly zprávy zápornou odezvu? | **Částečná podpora.** ČEZ 27. 6. v okně [0] má AR −12,01 % podle OLS a −11,90 % podle GARCH-t. Upravené p z GARCH-t je 0,001. | Jediný přesvědčivý případ podle rozhodovacího pravidla. U bank se zápornou reakci nepodařilo prokázat. |
| H2. Reagoval ČEZ záporněji než banky? | U E1 je rozdíl velký. V [0] činí −6,82 p. b. podle OLS a −7,24 p. b. podle GARCH-t. Ve druhém modelu je upravené p = 0,370. | **V rozhodující specifikaci bez podpory.** Nelze tvrdit, že reakce jsou stejné, ani z rozdílu vyčíst podíl firem na dani. |
| H3. Měla neoficiální zpráva zápornější odezvu? | Dají se srovnat konkrétní dvojice E2 s E1 a E2 s E3. Ze 16 kontrastů vycházejí dva po korekci významně. | **Obecný vliv oficiálnosti nelze oddělit.** Ve všech kontrastech je E2 s obratem vlády. Jedním dnem zastupujeme celou kategorii. |
| Jak velká byla reakce v Kč? | U E0a je skutečná změna kapitalizace ČEZ −68,9 mld. Kč a odhadovaná abnormální změna −71,7 mld. Kč. | Odhad proti modelovému vývoji nedává částku daně, kterou firma nakonec zaplatila. |

Pro účely H2 a H3 znamená „silnější“ **zápornější výnos**. Testuje se rozdíl se znaménkem. Srovnání absolutních hodnot by odpovídalo jiné otázce. Původní znění hypotéz zachovej a hned za nimi vylož, jak se vyhodnocují.

## Rozpočet čistého textu

Strop je **16 normostran, tedy 28 800 znaků včetně mezer**. Počítá se souvislý text včetně odkazů a citací, bez nadpisů, samostatných rovnic, tabulek, grafů, titulků, poznámek pod objekty a příloh. Jedna normostrana odpovídá 1 800 znakům.

| Kapitola | Znaky | Normostrany | Obsah a výstupy |
|---|---:|---:|---|
| [1. Úvod a hypotézy](prace/kapitoly/01_uvod.tex) | 2 200 | 1,22 | Výzkumná otázka, hypotézy, přínos |
| [2. Dosavadní poznatky](prace/kapitoly/02_dosavadni_poznatky.tex) | 3 500 | 1,94 | Česká i zahraniční literatura |
| [3. Daň a časová osa událostí](prace/kapitoly/03_dan_a_casova_osa.tex) | 2 800 | 1,56 | Obsah zpráv, datování, T1 a G0 |
| [4. Data a metodika](prace/kapitoly/04_data_a_metodika.tex) | 5 600 | 3,11 | Řady, tržní model, diagnostika (T5), testy a rozhodovací pravidlo |
| [5. Výsledky](prace/kapitoly/05_vysledky.tex) | zbytek (asi 11 200) | asi 6,22 | T2, T4, G1 a G4, v oddílu 5.6 také G2 a G3 |
| [6. Diskuse a závěr](prace/kapitoly/06_diskuse_a_zaver.tex) | 3 500 | 1,94 | Srovnání s literaturou, meze výkladu a odpovědi k H1–H3 |
| **Celkem** | **28 800** | **16** | |

Výsledky dostanou to, co po ostatních kapitolách zbude do 28 800 znaků. Při splnění všech cílů je to 11 200 znaků včetně citlivosti závěrů. Krátit se budou [až na konci](#plán-závěrečného-krácení), až bude znám skutečný rozsah kapitol 1, 2 a 6. Kapitoly 2, 3 a 4 jsou napsané a mají 3 485, 2 787 a 5 596 znaků.

T1–T5 a G0–G5 označují soubory v repozitáři. Čísla v dokumentu určuje pořadí v LaTeXu. T3 patří do přílohy B, G5 do C a popisná statistika do D.

## Podrobná osnova po kapitolách

### 1. Úvod a hypotézy

1. **Motivace.** Změny očekávaných budoucích zisků a dividend se mohou projevit v cenách ještě před účinností zákona. Představ konkrétní problém. Který den má investor reagovat, pokud se daň objevuje nejdřív v politické debatě, potom v návrhu a až nakonec v zákoně?
2. **Výzkumná otázka.** „Jak velké byly abnormální výnosy ČEZ, Komerční banky a Monety kolem vybraných zpráv o české dani z neočekávaných zisků v roce 2022 a jak se lišily mezi firmami a událostmi?“ Vymezení na tři tituly brání nepřiměřenému zobecnění na celý sektor.
3. **H1–H3.** Ke každé dej jednu ekonomickou úvahu. H1 vychází z možnosti poklesu očekávaných toků akcionářům. H2 z rozdílné expozice firem. H3 z možnosti, že předběžná zpráva přináší víc nové informace než pozdější legislativní krok. U H3 výslovně uveď, že překvapivost samostatně neměříš.
4. **Přínos a výsledek.** Vymez přínos vůči oběma pracím o českých bankách. Jednou větou předznamenej silný červnový výsledek a citlivost dalších závěrů na volatilitu.

> Uvírová (2024) sleduje vývoj cen bankovních akcií během debaty o české mimořádné dani. Seeuws (2025) v evropské event study zkoumá u českých bank hlasování Poslanecké sněmovny. Tato práce sleduje, jak se reakce měnily od prvních politických výroků po schválení návrhu ve Sněmovně. Vedle KB a Monety zahrnuje ČEZ a zkoumá, nakolik závěry o statistické průkaznosti závisí na volatilitě před jednotlivými událostmi.

**Pozor u H2.** Nesrovnávej 50 a 33 mld. Kč (očekávaný výnos za energetiku a za banky v [prezentaci MF, s. 5](https://www.mfcr.cz/assets/cs/media/2022-10-06_Prezentace-Zavedeni-Windfall-Tax-v-CR.pdf#page=5)) s kapitalizacemi našich firem. Částka za banky zahrnuje i banky, které na pražské burze nejsou. Argumentuj zátěží vůči hodnotě firmy a jen tím, co je doložené. [Večerní komentář Fio](https://www.fio.cz/zpravodajstvi/zpravy-z-burzy/273465-ministerstvo-financi-predstavilo-windfall-tax-bude-se-vztahovat-i-na-cez) odhadl daň ČEZ ze zisku roku 2023 na 25–34 mld. Kč, tedy asi 5–7 % jeho tržní hodnoty před oznámením. Srovnatelný dobový odhad pro KB a Monetu nemáme. Banky navíc mohly základ daně snížit osvobozenými výnosy státních dluhopisů. Takto je H2 zdůvodněná v kapitole 2, v úvodu stačí jedna věta. Odhad Fio vznikl až po představení návrhu. Nepřenášej jej do červnových očekávání.

### 2. Dosavadní poznatky

**První odstavec věnuj očekáváním.** U regulatorních zásahů záleží na tom, kdy se změnila pravděpodobnost přijetí opatření a očekávaná výše zátěže (Schwert, 1981, Binder, 1985). Očekávané schválení může mít i při velké budoucí dani malý cenový dopad. Tím připravíš čtenáře na rozdíl mezi letní debatou, říjnovými parametry a listopadovým hlasováním.

**Druhý odstavec propoj s H3.** Možné znění pro českou literaturu — vyber jen údaje, které pak využiješ v diskusi.

> Uvírová (2024, s. 51–55, 64 a 70–71) sleduje v týdenních grafech ceny a objemy obchodů u šesti bank či jejich mateřských skupin v letech 2022–2023. Srpnový pokles akcií KB a říjnový vývoj Monety spojuje s předběžnými zprávami o dani. Podle její interpretace měly spekulace větší dopad než následné oficiální potvrzení. Hypotéza H3 zkoumá užší otázku, zda po očištění o tržní pohyb byla reakce na zprávu o možném zdanění roku 2022 zápornější než reakce na představení parametrů a schválení návrhu ve Sněmovně.

**Třetí odstavec věnuj nejbližšímu srovnání.**

> Seeuws (2025, s. 18–19 a 26–28) zahrnuje do evropské event study také KB a Monetu. Pro Česko volí 4. listopad 2022, kdy Poslanecká sněmovna schválila daňový balíček. Z denních logaritmických výnosů počítá abnormální výnosy vůči indexu STOXX Europe 600 a jako alternativu používá třífaktorový model Famy a Frenche. Shoda obou titulů, data a tržního indexu umožňuje porovnat jeho výsledky s třídenním oknem kolem události E3.

**Čtvrtý odstavec rozšiř o zahraniční zkušenost.** U [De Vita a kol. (2023)](https://doi.org/10.1016/j.econlet.2023.111407) vysvětli překvapivé oznámení v Itálii a soubor 16 bank. U [Allee a kol. (2024)](https://doi.org/10.1016/j.econlet.2024.111670) vysvětli britský sektor těžby ropy a plynu a výnos očištěný odečtením trhu. [Martins (2025)](https://doi.org/10.1057/s41261-024-00246-x) je doplňkový. Z abstraktu lze uvést výraznější zápornou reakci přímo dotčených španělských a italských bank. V kapitole 2 stačí orientační velikost u Austrálie (asi 5 %) a Británie (6–7 %). Číselné srovnání s vlastními výsledky nech do diskuse. U De Vita a kol. máme jen přijatý rukopis, proto kapitola 2 cituje jeho obecné zjištění bez čísla a bez strany.

**Podklady pro citace českého případu**

- [Uvírová, Veronika (2024). *Dopad daně z mimořádných zisků bank*. Diplomová práce, VŠE v Praze, FFÚ.](https://vskp.vse.cz/91976) Tabulka 5 na s. 53 obsahuje týdenní údaje KB. Na s. 55 je výrok z 18. 10. Uvažované možnosti bank snížit daňovou povinnost na s. 67–69 využij jako možné vysvětlení rozdílů mezi firmami. Pro tvrzení o očekáváních v roce 2022 potřebuješ dobové prameny.
- [Seeuws, Wout (2025). *Bank taxes in Europe and the impact on bank stock market valuations and dividend expectations*. Diplomová práce, Ghent University, akademický rok 2024/25.](https://drive.google.com/file/d/1D4-a9wu--fPkhBsyk2epAGtpjiqYc7-N/view) Pro metodu cituj rovnici 5.2 na s. 18, pro česká čísla tabulku 5.5, panel A na s. 27. [Autorovo shrnutí v Belgian Financial Forum](https://financialforum.be/en/rbf-digital/bank-taxes-in-europe-and-the-impact-on-bank-stock-market-valuations-dividend-expectations-and-cds-spreads) uvádí i evropské průměry. Jde o stejný výzkum.
- **Dle místa k H2.** [Troják](https://theses.cz/id/p8dtyp/) modeluje daňové dopady na vybrané podniky a [Bednáriková](https://is.muni.cz/th/b7pwj/) sleduje agregované účetní ukazatele bank. Jde o tipy z abstraktů pro širší kontext. V rozpočtu kapitoly 2 mají přednost přímé studie akciových výnosů.

- **Metodické opory.** MacKinlay (1997) pro tržní model, Gelbach, Helland a Klick (2013, s. 508–509) pro jednotlivé události a dummy regresi. Do metodiky zařaď také [Holma (1979)](https://www.jstor.org/stable/4615733) pro vícenásobné testování, [Bollersleva (1986)](https://scholars.duke.edu/publication/651658) pro GARCH a [Bollersleva (1987)](https://doi.org/10.2307/1925546) pro Studentovy inovace (doplněno i do pracovního seznamu v `CLAUDE.md`).

### 3. Daň a časová osa událostí

**3.1 Co se investor dozvídal.** Na jednom odstavci vysvětli návrh z října 2022. Podle [dobové prezentace MF, s. 4](https://www.mfcr.cz/assets/cs/media/2022-10-06_Prezentace-Zavedeni-Windfall-Tax-v-CR.pdf#page=4) šlo o přirážku 60 % na nadměrnou část základu pro roky 2023–2025. Srovnávací základ vycházel z průměru let 2018–2021 zvýšeného o 20 %. Odděl daň od tehdejší debaty o stropech příjmů výrobců elektřiny.

**3.2 Datování.** Zahrň zprávy měnící pravděpodobnost, sazbu, okruh firem či období zdanění. Popiš pravidlo prvního dosažitelného závěrečného kurzu. [Harmonogram PSE](https://www.pse.cz/obchodovani/informace-o-obchodovani/kalendar-burzovnich-dni) uvádí přibližnou závěrečnou aukci 16:10–16:15. Následně už se obchoduje za stanovenou cenu.

| Událost a t = 0 | Co doložit v textu | Podklad k citaci |
|---|---|---|
| E0a · 27. 6. | Nedělní debata o sektorové dani pro energetiku. Čtyři strany připustily možnost zdanění, podpora konkrétní sazby se lišila. | [ČT24, 26. 6.](https://ct24.ceskatelevize.cz/clanek/domaci/koalicni-strany-pripousteji-sektorovou-dan-pro-energeticke-firmy-18991) |
| E0b · 1. 8. | Sobotní výrok premiéra připouštěl různé formy platby. Ani zde ještě nebyla známá konečná konstrukce. | [ČT24, 30. 7.](https://ct24.ceskatelevize.cz/clanek/domaci/bud-dobrovolna-platba-nebo-specialni-dan-vlada-zatlaci-na-energeticke-firmy-18016) |
| E0c1 a E0c2 · 10. a 19. 8. | Doplňkové milníky. V rodině H1 jsou pro KB, Monetu a jejich portfolio. | [CNN Prima NEWS, 10. 8.](https://cnn.iprima.cz/zvazujeme-zavedeni-valecne-dane-potvrdil-stanjura-prozradil-podrobnosti-169955) a [ČTK přes E15, 19. 8.](https://www.e15.cz/byznys/krome-bank-a-energetiky-se-bude-sektorova-dan-tykat-jeste-jednoho-odvetvi-rekl-stanjura-1392480) |
| E1 · 7. 10. | Ráno 6. 10. trh zvažoval i možnost, že ČEZ zůstane mimo národní řešení. Podvečerní oznámení zahrnulo ČEZ. | [Fio ráno](https://www.akcie.cz/komentare-a-doporuceni/192032-akciovy-vyhled/?Z=login), [MF v 18:15](https://mf.gov.cz/cs/ministerstvo/media/tiskove-zpravy/2022/mimoradna-dan-z-neocekavanych-zisku-bude-48951), [Fio večer](https://www.fio.cz/zpravodajstvi/zpravy-z-burzy/273465-ministerstvo-financi-predstavilo-windfall-tax-bude-se-vztahovat-i-na-cez) |
| E2 · 19. 10. | Večer 18. 10. možnost zdanit i rok 2022. U článku z 19. 10. je doložen čas vydání před aukcí, obsah před pozdější aktualizací není ověřen. Viz [podklady](prace/podklady_kap3.md). | [ČTK přes ČT24](https://ct24.ceskatelevize.cz/clanek/domaci/dan-z-mimoradnych-zisku-by-mela-platit-zpetne-i-pro-rok-2022-oznamil-jurecka-15135) a [Patria, zveřejněno 16:07, aktualizováno 17:52](https://www.patria.cz/zpravodajstvi/5191671/odvolavam-co-jsem-odvolal-slibuji-co-jsem-slibil-vlada-chce-dan-z-neocekavanych-zisku-od-roku-2023.html) |
| E3 · 4. 11. | Schválení balíčku v době obchodování. U bank do výkladu vstupují výsledky KB a Erste. | [Sněmovní tisk 254](https://public.psp.cz/sqw/historie.sqw?o=9&t=254) a [hlasování č. 27 ve 13:05](https://public.psp.cz/sqw/hlasy.sqw?G=79097) |

**K citacím (vyřešeno).** Nezávislé ověření nepotvrdilo dřívější údaj ČTK 17:47 (agenturní převzetí na webech nesou večerní časy po 18. hodině). [T1](output/tables/final_tab1_udalosti.tex), [07](R/07_vystupy.R#L196-L233) i [00](R/00_nastaveni.R#L125) jsou proto sjednocené na ověřený čas zveřejnění tiskové zprávy MF č. 48951 **6. 10. 2022 v 18:15** (večerní komentář Fio vyšel ve **22:43**), tedy prokazatelně po závěrečné aukci PSE. Tisková zpráva MF byla později aktualizována, proto pro původní parametry cituj říjnovou prezentaci MF. Datování t = 0 = 7. 10. se nemění.

**3.3 Kontext.** Do [časové osy G0](output/figures/final_graf0_casova_osa.pdf) zahrň ve vysvětlivce i E2b, E4a a E4b. Mají doplňkovou roli. V poznámce pod G0 zdůrazni, že vykreslené řady jsou **upravené o dividendy**: pokles ČEZ 1. 7. (cena 1 063 → 970 Kč, tedy −93 Kč při dividendě 48 Kč; očištěný log výnos −4,53 %) jde tedy nad rámec technické ex-dividend úpravy. U květnové debaty o zestátnění/rozdělení ČEZ (18.–20. 5.) piš o prudkém růstu (+13,01 %) a následné korekci (23.–24. 5.), ne o „prudkých propadech“. V hlavním textu věnuj prostor pěti hlavním událostem a jednou větou vysvětli srpnové testy bank. K E0a zmiň [projev premiéra 22. 6.](https://vlada.gov.cz/cz/media-centrum/aktualne/projev-predsedy-vlady-petra-fialy-k-aktualni-politicke-a-ekonomicke-situaci-197352/) a [valnou hromadu ČEZ 28. 6.](https://www.cez.cz/webpublic/file/edee/ospol/fileexport/investori/vz-2022/skupina-cez-vyrocni-financni-zprava-2022-pdf.pdf#page=22). Valná hromada vstupuje až do dvoudenního okna.

### 4. Data a metodika

Společná data zpráv a pouhé tři firmy omezují vypovídací schopnost průřezového testu. Každá akcie a portfolio se proto porovnávají s vlastní historií. Uveď riziko společných šoků a odkaž na [Kolariho a Pynnönena](literatura/poznamky/kolari_2010.md), s. 3996.

**4.1 Data a konstrukce řad.** Uveď období 2021–2022, denní data z Yahoo Finance, STOXX Europe 600 z Investing.com a PX z PSE. Přidej zdroje počtů akcií ve výročních zprávách. Vysvětli volbu ČEZ, KB a Monety a důvod, proč sleduješ Erste odděleně. U VIG a Philip Morris ČR jde o kontrolní firmy. Podíl nulových výnosů dosahuje 2,8 % u ČEZ, 3,4 % u KB a 7,0 % u Monety (mediány denního obratu 185,3, 113,5 a 51,3 mil. Kč); úplný přehled s extrémy a špičatostí je v [popisné statistice](output/tables/final_priloha_popisna_statistika.tex), která je v příloze D. Kladné objemy nevylučují rozdíly v likviditě.

**Transformace.** Zarovnej v popisu nejprve ceny na kalendář PSE, poté počítej logaritmické výnosy z upravených cen. Uveď konkrétní zásah, doplnění dividendy KB 23,86 Kč k ex-dni 10. 11. 2021. Oprava eurových dividend se týká Erste a VIG. Vysvětli rozdíl mezi řadou upravenou o dividendy a cenovým indexem. U tržní kapitalizace pracuješ s neupravenou cenou.

**Banky a rozdíl.** [Kód v 02](R/02_cisteni.R#L220-L225) přiděluje KB a Monetě na začátku každého dne poloviční váhu. Nejprve se průměrují jednoduché výnosy a výnos portfolia se převede na logaritmický. Pro H2 platí `LS = R_ČEZ − R_banky`. Modeluj tuto řadu přímo. Její variabilita zohledňuje souběh pohybů titulů. Závislost společných dnů tím nezmizí ve všech ostatních testech.

**Trh.** Ve STOXX se sledované české tituly nepromítají tak silně jako v PX. Zmiň rozdílnou měnu a čas závěru. U alternativního roku 2021 lze v příloze poznamenat dvě podezřelé nulové změny STOXX a kontrolu s EXSA. Obě data předcházejí hlavnímu odhadovacímu oknu.

**4.2 Tržní model a abnormální výnosy.** Vysvětli, proč se zde oproti regresi CAPM neodečítá bezriziková sazba. Popiš společný odhad a dvě krátká okna. [Původní podklad k metodice](prace/podklady_kap5.md) používá starší číslo kapitoly v názvu souboru.

Pracovní zápis výpočtu výnosu, tržního modelu a AR/CAR. V rukopisu stačí výpočet výnosu popsat slovy. Ve výpočtech jsou výnosy v desetinném tvaru, v tabulkách násobené stem.

$$
R_{it}=\ln(P^{adj}_{it}/P^{adj}_{i,t-1}),\qquad
R_{it}=\alpha_i+\beta_i R_{mt}+\varepsilon_{it}.
$$

$$
AR_{it}=R_{it}-(\hat\alpha_i+\hat\beta_i R_{mt}),\qquad
CAR_i[a,b]=\sum_{t=a}^{b} AR_{it}.
$$

- Klasický tržní model je odhadnut metodou nejmenších čtverců na 250 seancích od 4. 5. 2021 do 29. 4. 2022. Výhodou jednoho okna je společný základ bez pozdějších sledovaných zpráv. Cenou je předpoklad přenositelnosti parametrů. K E0a je odstup asi dva měsíce, k E3 přes šest měsíců.
- **Ověřený květnový bod.** [Zdrojové ceny ČEZ](data/raw/CEZ.PR.csv#L367-L371) činily 17., 18., 19. a 20. 5. postupně 1 038, 1 121, 1 128 a 1 173 Kč. Prostý výnos 18. 5. je `1 121 / 1 038 − 1 = 8,00 %`. Za seance 18.–20. 5. činí `1 173 / 1 038 − 1 = 13,01 %`. Jednodenní pokles o 4,77 % následoval 23. 5. Všechny tyto dny jsou mimo [odhadovací okno](output/tables/trzni_model_odhad.csv#L1-L2). V textu stačí první dva údaje s označením „prosté cenové výnosy“. Tím je věcně uzavřen [otevřený bod](CLAUDE.md#L819).
- Pro rozhodování použij [0] a [0, +1]. Delší okna slouží k popisu vývoje a citlivosti. [Překryvy](output/tables/car_prekryv_oken.csv) a další zprávy omezují jejich interpretaci. [−5, −1] zachycuje pohyby před událostí. Samotný předchozí pohyb ještě nedokazuje únik informace.

**4.3 Testy abnormálních výnosů.** Vysvětli oboustranný t-test nulového AR nebo CAR, nejistotu odhadu normálního výnosu a srovnání zpráv pomocí F-testů v regresi s umělými proměnnými. Pro okno délky N, odhad délky L a průměr trhu v odhadovacím okně $\bar R_m$ použij [rozptyl ze skriptu 05](R/05_testy.R#L63-L80).

$$
\widehat{\mathrm{Var}}(CAR)=\hat\sigma^2\left[N+\frac{N^2}{L}
+\frac{\left(\sum_{\tau\in W}(R_{m\tau}-\bar R_m)\right)^2}
{\sum_{t\in O}(R_{mt}-\bar R_m)^2}\right].
$$

W je okno události a O odhadovací okno. Pro N = 1 dostaneš rozptyl AR. Při klasických předpokladech má t-statistika 248 stupňů volnosti. Sdílený odhad parametrů vytváří kovariance mezi denními chybami predikce. V oddíle 4.3 je stejná korekce zapsána jako součet rozptylu denních šoků a rozptylu součtu předpovědí. [SQ test](R/funkce.R#L121-L148) porovnává výsledek s historickými rezidui nebo jejich klouzavými součty stejné délky. Výsledek bez korekce slouží ke kontrole citlivosti na rozdělení.

**4.4 Diagnostika a proměnlivá volatilita.** [T5](output/tables/final_tab5_trzni_model.tex) patří sem. Jarqueův–Berův test zamítá normalitu u všech pěti řad, což motivuje SQ a Studentovo rozdělení. Breuschův–Paganův test zamítá stálý rozptyl u všech kromě LS, ARCH LM zachycuje shlukování u všech kromě Monety. Autokorelaci prvního řádu u LS zachytil Durbinův–Watsonův test (p = 0,004 bez korekce). Vysvětli proto AR(1) u LS a aktualizaci rozptylu u všech řad. [Úplná diagnostika](output/tables/final_priloha_diagnostika.tex) včetně ADF je v příloze D.

**Ekonomický výklad T5.** Přímo u tabulky vylož, proč je stejná odchylka výnosu u Monety překvapivější než u KB (σ 0,99 a 1,65 %, β 0,24 a 1,01). U ČEZ ukaž, že denní α +0,232 % za 11 dní přidá k očekávanému výnosu přibližně 2,55 p. b. Navazuj tím na volbu krátkých oken a kontrolní odhad bez konstanty. Samostatný oddíl o tržním modelu v kapitole 5 už není. Vyšší kolísání ČEZ mimo sledovaná okna ve druhé části roku dokládá [srovnání volatilit](output/tables/testy_volatilita.csv).

**Pro obhajobu.** Nulová hypotéza ARCH LM říká, že zpožděné čtverce reziduí nemají společnou vysvětlující sílu. Alternativou je nenulový účinek alespoň jednoho z pěti zpoždění. U ČEZ je p < 0,001, u Monety p = 0,716. Na hladině 5 % se tak nulová hypotéza zamítá pouze u první z těchto dvou akcií. [Hodnoty testů](output/tables/diagnostika_trzni_model.csv).

**Volatilita.** Vysvětli, proč může být stejný pohyb výjimečný v klidném období a poměrně běžný během energetické krize. Uveď jedinou rovnici podmíněného rozptylu.

$$
h_t=\omega+a\varepsilon_{t-1}^2+b h_{t-1}.
$$

V rozhodující variantě mají inovace standardizované Studentovo rozdělení. U LS navíc zachycuješ autokorelaci pomocí AR(1). Parametry se odhadují na stejných 250 seancích, stav volatility se aktualizuje do dne před začátkem okna. Pro jednodenní předpověď z předchozího dne počítáš p analyticky. Pro delší horizonty simuluješ 500 000 cest, v každé aktualizuješ rozptyl. Rozlišení odhadu parametrů, aktualizace stavu a výpočtu p je důležitější než popis optimalizátoru. [Rekurze a simulace v 06](R/06_robustnost.R#L183-L260).

**4.5 Vyhodnocení hypotéz.** Pro každou rodinu seřaď p-hodnoty vzestupně. V kroku j srovnávej s hranicí $0{,}05/(m-j+1)$ a při prvním nezamítnutí zastav. Korekce je zvlášť podle rodin a modelů.

| Rodina | Jak vznikl počet testů | Co rozhoduje |
|---|---|---|
| H1 | (4 řady × 3 společné zprávy + ČEZ × 2 letní + 3 bankovní řady × 2 srpnové) × 2 okna = 40 | GARCH-t, upravené p < 0,05, záporné znaménko a okno bez označeného souběhu |
| H2 | 1 rozdílová řada × 2 události × 2 okna = 4 | Stejné pravidlo pro LS. Záporný rozdíl znamená slabší vývoj ČEZ. |
| H3 | 4 řady × 2 srovnání × 2 okna = 16 | Exploratorní F-testy v OLS, kontrola směru a souběhů na obou stranách |
| Kontrolní | (3 bankovní řady × 2 letní zprávy + 2 kontrolní firmy × 7 událostí) × 2 okna = 40 | Uveď počty před korekcí i po ní. Posuzuj odděleně od H1. |

**Co uvést o plánu.** V commitu `0712943` před skriptem 04 byly hypotézy, kombinace firem a událostí, čtyři okna a GARCH jako kontrola. Plán obsahoval jednostrannou H2. Zúžení rodin na dvě okna, Holm, hlavní oboustranná H2 a rozhodující role GARCH-t přišly po prvních výsledcích. Také E2b, [−1, 0] a výklad E1 od úniku s informacemi do t = −2 přišly dodatečně. [−1, +1] samo v plánu bylo. Propady z léta byly z médií známé. Popiš časovou posloupnost rozhodnutí a vyhni se označení „předregistrace“. [Podrobnosti](CLAUDE.md#L323-L343).

### 5. Výsledky

#### 5.1 Reakce na zprávy o dani (H1)

Vlož [G1](output/figures/final_graf1_car.pdf) a [T2](output/tables/final_tab2_hlavni_vysledky.tex). U grafu vysvětli, že křivka v t = 0 zahrnuje i předchozích pět dnů. Pro jednodenní reakci čti změnu křivky od −1 do 0. T2 obsahuje **32 kombinací řady, události a okna**. Ve formulaci H1 odkaž ještě na [úplnou H1](output/tables/final_priloha_h1.tex), kde je 12 dalších kombinací u E0c1 a E0c2. Oprava používá celou rodinu, i když její část v hlavní tabulce neukazuješ.

1. **E0a.** Začni výsledkem z úvodní tabulky této osnovy. Vysvětli, proč je [0] přesvědčivější než [0, +1]. V delším okně je valná hromada a upravené p z GARCH-t činí 0,080. U [0] přiznej širší debatu o vlastnictví ČEZ. Chybějící příznak souběhu nezaručuje kauzalitu.
2. **E0b.** V [0] dávají OLS a GARCH-t −7,46 a −7,38 %. U GARCH-t se p posune z 0,007 na 0,275 po korekci (v [0, +1] z 0,028 na 0,999; v textu drž 3 desetinná místa jako v T2). Ukaž, že neshoda testů může nastat i při podobných odhadech.
3. **E1.** V [0] dosahuje ČEZ −6,08 a −6,06 %, ve dvou dnech −10,70 a −10,62 %. Dvoudenní p z GARCH-t je 0,051 před korekcí a 1,000 po ní. Následuje samostatný rozklad.
4. **E2 a E3.** U E2 je ČEZ podle OLS první den −4,30 %, za dva dny +1,00 %. Denní data nerozliší obě zprávy. U E3 je AR ČEZ −0,45 % podle OLS a −0,28 % podle GARCH-t. U bank upozorni na čtvrtletní výsledky.
5. **Verdikt H1.** Klasický t-test po Holmovi zamítá v sedmi případech. Po kontrole směru, SQ a souběžných zpráv podporuje H1 pět kombinací. V GARCH-t zbývá jedna. Jde o počty kombinací, některé patří téže události.

#### 5.2 Říjnové oznámení (E1) a volba začátku okna

Použij [G4](output/figures/final_graf4_rozklad_e1.pdf) a podrobnosti ponech v [T3](output/tables/final_tab3_rozklad_e1.tex). Ukaž dvě odlišné otázky na stejných dnech.

- **Co se stalo po oznámení?** Závěr 6. 10. už zahrnuje předběžnou zprávu. První další seance je 7. 10. GARCH-t předpovídá pro ČEZ denní volatilitu 3,90 %. Pro [0] vychází neupravené p = 0,103.
- **Co se stalo od předběžné zprávy?** V OLS se +5,50 % z 6. 10. a −6,08 % ze 7. 10. téměř vyruší. CAR [−1, 0] činí −0,58 %. Dne 6. 10. navíc [Rada EU přijala opatření k cenám energií](https://www.consilium.europa.eu/cs/press/press-releases/2022/10/06/council-formally-adopts-emergency-measures-to-reduce-energy-prices/). Pro 10. 10. činí AR −4,62 %, takže [−1, +1] dosahuje −5,20 %. Pro tento den nemáme doloženou novou zprávu o dani. [Report Fio](https://www.akcie.cz/komentare-a-doporuceni/192108-denni-report-pondeli-10-10-2022/?graf=23333) uvádí i snížení cílové ceny ČEZ.
- **Co skrývá portfolio?** V [−1, +1] má KB +2,12 %, Moneta −4,00 % a portfolio −0,94 %. Čtenář musí vidět všechna tři čísla. Pro H2 se pak vrať k plánovaným událostem a krátkým oknům.

#### 5.3 Rozdíl mezi ČEZ a bankami (H2) a povaha zpráv (H3)

**H2.** Použij [rozdílovou řadu](output/tables/final_priloha_h2.csv). Doplň k E1 [0] také [0, +1] s −10,63 p. b. podle OLS a −10,99 p. b. podle GARCH-t. V obou oknech vychází OLS po Holmovi pod 0,001. Při odhadu volatility ex ante jsou upravené p-hodnoty 0,036 a 0,024. V rozhodujícím GARCH-t vychází 0,370 a 0,339. Znaménko i velikost rozdílu jsou u E1 poměrně stabilní, statistická významnost závisí na odhadu volatility. Upozorni (stačí jednou větou nebo v poznámce), proč se CAR_GARCH u LS (−7,24 % v [0]) nerovná prostému rozdílu ČEZ mínus banky (−6,06 − 0,41 = −6,47 %) a v [−1, 0] má opačné znaménko než OLS (+0,41 vs. −0,45 %): řada LS má vlastní MLE parametry a AR(1) složku (ρ̂ = 0,103), která pro 7. 10. odečítá přenos +0,67 p. b. z úniku 6. 10. (bez AR(1) vychází −6,58 % a −10,27 %, p po Holmovi 0,465 a 0,345, závěr beze změny). U E2 nebyl rozdíl statisticky významný a E3 v rodině H2 nebyla. O významnosti rozdílu rozhoduje přímý test rozdílové řady.

**H3.** Vyčleň alespoň jeden odstavec, i když [úplná tabulka](output/tables/final_priloha_h3.tex) bude v příloze. Pro ČEZ je rozdíl E2 minus E1 za dva dny **+11,71 p. b.**, upravené p < 0,001. Zápornější byla oficiální E1. U Monety vychází rozdíl E2 minus E3 v [0] **−4,27 p. b.**, upravené p = 0,041. Směr odpovídá H3, ale obě strany mají souběžné zprávy. E2 je společná všem 16 kontrastům. Stručně vysvětli, proč do H3 nevstoupily neoficiální letní události E0a a E0b: rodina H3 z plánu srovnává jen společné události všech čtyř řad (E1–E3), letní propady ČEZ byly předem známé z médií a jejich ex post zařazení by bylo výběrem podle výsledku (navíc by neoddělilo oficiálnost od míry překvapení a načasování). Samostatnou roli oficiálnosti nelze zjistit.

#### 5.4 Ekonomická velikost reakcí

Vlož [T4](output/tables/final_tab4_ekonomicka_velikost.tex). Vysvětli rozdíl mezi skutečnou a modelově očištěnou změnou kapitalizace na E0a. Vzorec je v příloze D. Další příklad pro obhajobu je níže.

Základem je kapitalizace při posledním závěru před začátkem okna (počítáno z celkového počtu vydaných akcií k 31. 12. 2022 včetně vlastních akcií v držení emitenta). U bank je částka v Kč součtem změn kapitalizací obou firem. U E1 [0, +1] je součet +1,9 mld. Kč, přestože stejně vážené portfolio má CAR −0,07 %: KB měla před E1 kapitalizaci 129,2 mld. Kč oproti 37,0 mld. Kč u Monety (poměr ~3,5 : 1), takže růst KB v Kč převáží pokles Monety. Částky mezi událostmi nesčítej. Každá může odrážet nové ocenění téže budoucí povinnosti.

#### 5.5 Vyhodnocení hypotéz

Uzavři H1–H3 po jedné větě a přejdi k tomu, co se změní při jiném odhadu běžného výnosu a jeho volatility. Při krácení ponech souhrn a omez opakované verdikty v předchozích oddílech.

#### 5.6 Citlivost závěrů

**5.6.1 Očekávaný výnos.** Z [variant ČEZ](output/tables/final_priloha_robustnost_cez.csv) ukaž u E0a [0] základ −12,01 %, nulovou konstantu −11,78 %, kratší okno −12,06 % a PX −9,85 %. Tím konkrétně vysvětlíš, které volby mění velikost odhadu. U [měnové kontroly](output/tables/final_priloha_mena.csv) omez závěr na ČEZ a [0]. Kontrolu zpožděného trhu a sektorový index bank odkaž do přílohy. U bankovního ETF má H1 menší rodinu o 30 testech.

**5.6.2 Volatilita.** Vlož [G2](output/figures/final_graf2_volatilita.pdf). Plné body značí významnost po Holmovi. Úsečky jsou orientační rozpětí ±1,96 směrodatné chyby. Z průsečíku s nulou nelze vyčíst výsledek simulovaného testu. Graf nyní přímo vyznačuje zkreslená okna popiskem `† souběh` (E0a [0, +1] a E2) v souladu s T2; vysvětlivku zachovej i v poznámce pod grafem. Pro vizuální vysvětlení, *proč* GARCH-t mění výsledky oproti OLS (3,90 % u E1 ČEZ vs. OLS 1,22 %) i *proč* má bankovní portfolio vyšší placebo zamítnutí (b ≈ 0 a návrat na dolní mez √ω = 0,75 %), odkaž na [G5](output/figures/final_graf5_volatilita_cas.pdf) v příloze C. U E0b [0] vychází po korekci při normálních inovacích 0,009 a při Studentových 0,275. U E0a je odhad volatility ex ante založen jen na 13 dnech. Na [ostatní varianty](output/tables/final_priloha_garch_varianty.tex) odkaž i tehdy, když vedou k jinému závěru. U H2 pro E1 [0] například vychází při informacích do t = −6 upravené p = 0,010 oproti 0,370 při informacích do t = −1.

**5.6.3 Placebo dny a síla testů.** Vlož [G3](output/figures/final_graf3_placebo.pdf). V 69 dnech od června do prosince mimo sledovaná okna OLS u ČEZ zamítá 10krát a GARCH-t 5krát, tedy 14,5 % a 7,2 %. Sedm zamítnutí OLS připadá na [září](output/tables/final_priloha_placebo_mesice.csv), kdy přicházely i zprávy o energetice. Četnosti proto směšují skutečné pohyby s možnými chybami testu. U bankovního portfolia i LS je u GARCH-t podíl 11,6 % (u portfolia bank víc než OLS 8,7 %, u Monety 13,0 %). Vysvětli roli poslední odchylky. U portfolia bank je b ≈ 0, ale a + b ≈ 0,563. Po klidném dni se předpověď volatility může přiblížit dolní mezi √ω (u portfolia 0,75 % vs. OLS 1,09 %). U samotné Monety má standardizované t-rozdělení s nízkým ν na 5% hladině užší kritickou hodnotu než normální rozdělení (při ν = 2,87 jen 1,80 vs. 1,96), zatímco v prvním kroku Holma (0,05/40) těžké chvosty práh prudce zvednou (5,49 u bank, 7,10 u Monety). Pro srovnání s volatilitou ex ante použij [společných 49 dnů](output/tables/final_priloha_placebo_stejne_dny.csv). U bank není po korekci žádná záporná reakce v H1 statisticky významná, takže kalibrace GARCH-t závěr H1 u bank nemění.

**5.6.4 Kontrolní firmy.** Odliš, co dělají jiné firmy ve stejný den, od toho, co dělá stejná firma v jiné dny. V [kontrolní rodině](output/tables/final_priloha_kontrolni.csv) vycházejí v OLS před korekcí 3 ze 40 testů, po ní jeden. Moneta u E0a měla první den AR +0,30 %, ve dvou dnech CAR +6,06 %. V rozhodující variantě GARCH-t vycházejí před korekcí dva významné výsledky, po ní žádný. Uvedená dvoudenní reakce Monety má upravené p = 0,184. Příčinu pohybu Monety neznáme.

**Co znamená nízká síla.** Pro [jednodenní bankovní portfolio](output/tables/final_priloha_sila_testu.csv) vychází v OLS při hranici prvního kroku Holma přibližně 30% síla pro skutečný efekt −3 %. Pro 80% sílu je třeba zhruba 4,49 %. Jde o výpočet pro danou kritickou hladinu. Pozdější kroky Holma pracují s jinými hranicemi.

### 6. Diskuse a závěr

Z celkových 3 500 znaků vyhraď přibližně 2 700 na srovnání s literaturou a omezení a 800 na závěr. Srovnávací tabulka níže je pomůcka k psaní. V textu postačí čísla v odstavcích.

#### 6.1 Uvírová a reakce na předběžné zprávy

> Uvírová (2024, s. 64 a 71) přisuzuje předběžným zprávám silnější dopad než oficiálnímu potvrzení daně. V jednodenním okně byly u KB, Monety i portfolia bank abnormální výnosy při E2 zápornější než při E1 i E3. Ve dvoudenním okně už toto pořadí nebylo jednotné. Z šesti jednodenních bankovních kontrastů vyšel po Holmově korekci významně pouze rozdíl mezi E2 a E3 u Monety (−4,27 p. b., p = 0,041). Obě události však doprovázely další zprávy. Směr jednodenních výsledků je tedy s výkladem Uvírové slučitelný, obecný vliv oficiálnosti zprávy z těchto dat určit nelze.

**Při dotazu u obhajoby** zdůrazni, že šest kontrastů sdílí E2 a portfolio tvoří stejné dvě banky. Holm se počítá ze všech 16 kontrastů H3. Ve dvoudenním okně se například u Monety rozdíl E2 minus E1 mění z −2,35 na +0,28 bodu. [Kontrasty H3](output/tables/final_priloha_h3.csv#L6-L17)

**Volitelná ilustrace pro KB.** Uvírová (s. 53, tab. 5) zachycuje pokles z 595 na 531 Kč, tedy o 10,76 %. Po spárování týdnů podle objemů odpovídají prvnímu a čtvrtému řádku v našich datech páteční závěry 12. 8. a 2. 9. (644 a 574,50 Kč, pokles o 10,79 %). Přímo ve dnech zpráv 10. a 19. 8. však vycházejí AR KB podle OLS −0,10 % a +1,83 %. Pokles během několika týdnů mohl probíhat i mimo sledované seance. První zpráva navíc předchází prvnímu spárovanému závěru. Příčinu rozdílných cenových úrovní nelze z diplomové práce ověřit. [Denní ceny a objemy](data/raw/KOMB.PR.csv) · [Srpnová okna H1](output/tables/final_priloha_h1.csv#L12-L15)

#### 6.2 Seeuws a hlasování ve Sněmovně

> Pro hlasování 4. listopadu 2022 uvádí Seeuws (2025, s. 27, tab. 5.5) v okně [−1, +1] průměrný kumulovaný abnormální výnos KB a Monety +1,01 % v jednofaktorovém modelu a +0,94 % ve třífaktorovém modelu. V této práci dosahuje srovnatelný průměr obou individuálních CAR podle OLS +1,43 %. Odhady se shodují ve znaménku a jsou podobné velikostí. Vlastní test stejně váženého portfolia dává CAR +1,44 % a p = 0,450. Do třídenního okna spadají také rozhodnutí ČNB o sazbách a čtvrtletní výsledky KB a Erste, takže kladnou reakci nelze jednoznačně připsat hlasování.

| E3, seance 3., 4. a 7. listopadu 2022 | Výnos | Jak číst statistický výsledek |
|---|---:|---|
| Seeuws, panel A, model označený CAPM | +1,01 % | Průřezový t-test p = 0,0130, Wilcoxon p = 0,5000 |
| Seeuws, panel A, Fama–French 3 faktory | +0,94 % | Průřezový t-test p = 0,0051, Wilcoxon p = 0,5000 |
| Vlastní průměr individuálních CAR podle OLS | +1,43 % | Popisný protějšek jeho CAAR, vypočtený z obou nezaokrouhlených hodnot |
| Vlastní CAR denně vyvažovaného portfolia podle OLS | +1,44 % | Test s historickou volatilitou portfolia, p = 0,450 před korekcí, SQ p = 0,345 |

**Poznámky k přesnosti srovnání**

- Průměr dvou CAR je (1,48023 + 1,38867) / 2 ≈ 1,43445 %. U portfolia skládáš nejprve denní prosté výnosy a pak odhaduješ tržní model. Přiřaď p = 0,450 pouze portfoliu. Okno [−1, +1] je doplňkové a do rozhodování H1 nevstupuje. [KB](output/tables/car_okna.csv#L347) · [Moneta](output/tables/car_okna.csv#L353) · [Test portfolia](output/tables/testy_car.csv#L359)
- Seeuwsova rovnice 5.2 má stejný tvar jako náš tržní model s konstantou. Obě práce používají logaritmické výnosy a STOXX Europe 600. Liší se zdroj dat a odhadovací období. Seeuws pracuje s výnosovými indexy Refinitiv a pro rok 2022 váže odhad na období od 250. do 10. dne před maďarskou událostí. Příčinu rozdílu přibližně 0,42 bodu bez replikace neurčíš.
- Uveď konkrétní test a okno. Slovní výklad na s. 26 popisuje slabou reakci, ale v tabulce 5.5 vycházejí oba třídenní t-testy pod 5 %. Wilcoxon stejný závěr nedává. Při dvou bankách je průřezový rozptyl velmi citlivý na podobnost jejich výnosů. Vlastní test odvozuje nejistotu z historie portfolia. [Seeuws, kap. 5.2.3](https://drive.google.com/file/d/1D4-a9wu--fPkhBsyk2epAGtpjiqYc7-N/view)

#### 6.3 Zahraniční srovnání a omezení

1. **Itálie a E1.** De Vito a kol. (2023) uvádějí pro 16 bank v [−1, +1] CAR přibližně −3 % (s. 6 přijatého rukopisu; před citací je potřeba publikovaná verze, nebo samostatný záznam pro rukopis podle APA 7). U českého portfolia činí −0,94 %, u KB +2,12 % a u Monety −4,00 %. Menší záporný pohyb platí pro portfolio, u Monety je propad větší. Autoři datují událost na večer 7. 8. 2023, my na první následující seanci po večerní zprávě. V Česku navíc mohla část informace vstoupit do cen už v létě. [Rozklad E1](output/tables/final_tab3_rozklad_e1.csv)
2. **Británie a ČEZ.** Allee a kol. (2024) uvádějí pro 27 britských firem průměrný třídenní výnos očištěný o trh přibližně −6 %. Pro bližší srovnání použij i u ČEZ rozdíl výnosu akcie a trhu v [−1, +1]. Vychází −7,88 % u E0b a −3,24 % u E1. Porovnáváš jednu firmu s odvětvovým průměrem. U obou zahraničních studií jde o popis velikosti, rozdíl mezi zeměmi statisticky netestuješ. [Výpočet pro ČEZ](output/tables/priloha_trzne_ocisteny_model.csv) · [Podklady k literatuře](CLAUDE.md#L656-L683)
3. **Omezení.** Předchozí očekávání, souběžné regulace a různá expozice firem mohou vysvětlit heterogenitu. Ze tří akcií nezískáš přesvědčivou průřezovou identifikaci daňové zátěže. Z denních cen neoddělíš jednotlivé vnitrodenní zprávy. U GARCH-t zůstává nejistota parametrů a dodatečná volba modelu.

#### 6.4 Závěr

Vrať se k otázce z první strany. Doporučené pořadí vět je hlavní výsledek ČEZ a jeho velikost v Kč, nízká síla testů u bank, rozdíl ČEZ vůči bankám, meze H3, přínos rozkladu E1. Poslední dvě věty mohou znít takto.

> U říjnového oznámení se kladný abnormální výnos ČEZ ze dne předběžné zprávy a záporný výnos z prvního dne po oznámení téměř vyrovnaly. Pro interpretaci postupně zveřejňovaného opatření je proto podstatné, které informace už byly při zahájení sledovaného okna veřejné.

---

## Co vložit do příloh

| Priorita | Obsah | Kdy odkazovat |
|---|---|---|
| A | [H1](output/tables/final_priloha_h1.tex), [H2](output/tables/final_priloha_h2.tex), [H3](output/tables/final_priloha_h3.tex) | Úplný počet testů, jednostranná H2 a všechny kontrasty |
| B | [T3](output/tables/final_tab3_rozklad_e1.tex) a [dvě otázky u E1](output/tables/final_priloha_e1.tex) | Denní rozklad, informace do t = −1 a −2 |
| C | [Varianty GARCH](output/tables/final_priloha_garch_varianty.tex), [G5](output/figures/final_graf5_volatilita_cas.pdf), [parametry GARCH](output/tables/final_priloha_garch.tex), [placebo po měsících](output/tables/final_priloha_placebo_mesice.tex), [síla](output/tables/final_priloha_sila_testu.tex) | Časový průběh volatility GARCH-t vs. OLS, placebo a proč opatrně vykládat nezamítnutí |
| D | [Popisná statistika](output/tables/final_priloha_popisna_statistika.tex), [kontrolní rodina](output/tables/final_priloha_kontrolni.tex), [model ČEZ](output/tables/final_priloha_robustnost_cez.tex), [měna](output/tables/final_priloha_mena.tex), [model bank](output/tables/final_priloha_robustnost_banky.tex), [diagnostika](output/tables/final_priloha_diagnostika.tex), [Erste a doplňkové události](output/tables/final_priloha_doplnkove.tex) | Ceny, výpočet kapitalizace, volba trhu a citlivost odhadů |
| Elektronické podklady | Další specifikace, [kontrola EventStudy](output/tables/final_priloha_eventstudy.tex) | Úplný soubor výstupů uchovej pro případ dotazů |

V textu uváděj písmeno přílohy a číslo tabulky, grafu nebo rovnice. [Přílohy](prace/prilohy.tex) načítají původní výstupy R. Nadpis, zdroj a vysvětlivky se sázejí v LaTeXu podle [preambule](output/tables/preambule.tex).

## Nácvik obhajoby

### Jeden příklad, který se vyplatí umět na papíře

**ČEZ, 27. června.** Použij [závěrečné ceny](data/raw/CEZ.PR.csv#L395-L396), [parametry modelu](output/tables/trzni_model_odhad.csv#L2), [denní výsledek](output/tables/ar_udalosti.csv) a [přepočet na Kč](output/tables/ekonomicka_velikost.csv#L2).

1. Cena 1 173 → 1 045 Kč. Prostý výnos je −10,91 %, logaritmický −11,55 %.
2. STOXX vykázal logaritmický výnos +0,522 %. Dosazení do modelu dává 0,2317 % + 0,4308 × 0,5217 % ≈ +0,4565 %.
3. OLS AR je přibližně −11,55 % − 0,46 % = −12,01 %. Převod přes exponenciálu dává přibližně −11,32 % proti modelové ceně.
4. Skutečná cena byla o 128 Kč pod předchozím závěrem. Po vynásobení počtem 537 989 759 akcií jde o −68,9 mld. Kč. Model očekával mírný růst, proto je rozdíl proti modelu −71,7 mld. Kč.
5. GARCH-t má vlastní odhad výnosu −11,90 % a po Holmovi p = 0,001. Významnost platí pod předpoklady modelu. Událost časově souvisí s debatou o dani, ale jediná seance neposkytuje jednoznačný rozklad příčin.

### Patnáct pravděpodobných otázek a jádro dobré odpovědi

1. **Co je vlastně identifikováno?** Odchylka výnosu od modelové předpovědi při skutečném výnosu trhu v konkrétním okně. K připsání celého pohybu dani bych potřeboval vyloučit jiné neočekávané zprávy a věřit stabilitě modelu.
2. **Proč nestačí porovnat cenové grafy tří akcií?** Každý titul má jinou citlivost na trh a běžnou volatilitu. AR odečte modelovaný výnos a test zohlední nejistotu. Při společných datech neposkytují tři tituly tři nezávislé experimenty.
3. **Proč STOXX, proč ne PX nebo CAPM?** PX výrazně ovlivňují sledované tituly, takže část cenového pohybu vstoupí do benchmarku. V tržním modelu odhaduji volnou konstantu a pracuji s výnosy bez odečtení bezrizikové sazby. Měnu a časové nesrovnalosti prověřuji citlivostními variantami.
4. **Jak obhájíte dubnový konec odhadu a kladnou α?** Brání vstupu květnových a dalších zpráv do odhadu. Starší parametry mohou hůře odpovídat podzimu. U E0a změna na nulovou α posune AR z −12,01 na −11,78 %. U dlouhých oken je riziko větší.
5. **Jak vyloučíte výběr událostí podle největších propadů?** Mám datované zprávy a plán před výpočtem AR. Součástí je i E3 s malým pohybem. Letní propady jsem znal z médií, takže úplnou nezávislost výběru na výsledcích nemohu zaručit.
6. **Kde se ve vzorci pro CAR bere N²/L?** Stejnou chybu odhadu průměrné složky přičítám Nkrát. Při výpočtu rozptylu se tato váha umocní. Zbývající člen zachycuje nejistotu sklonu vůči trhu.
7. **Jak souvisí dummy regrese a AR? Proč ne HC nebo HAC?** Každý den události má vlastní indikátor a jeho koeficient zachytí odchylku od tržního modelu. Tento den je přesně proložený a reziduum je nulové. Běžné robustní odhady nemají použitelnou informaci o jeho vlastním šoku. F-test kontrastu v této práci používá klasickou kovarianční matici.
8. **Proč potřebujete SQ a proč není rozhodující?** Velikost výnosu zasadí do historického rozdělení i při nenormalitě. U [0] je nejmenší dosažitelné oboustranné p přibližně 2/251. To v H1 nemůže projít prvním krokem 0,05/40. Navíc historická rezidua nemusí dobře vystihnout podzimní volatilitu.
9. **Proč se liší závěr OLS a GARCH-t?** Odhady výnosu jsou podobné. GARCH pracuje s měnícím se rozptylem a těžšími chvosty. Pro ČEZ vychází odhad počtu stupňů volnosti ν přibližně 5,30. GARCH dostal rozhodující úlohu po diagnostice a placebo analýze. Holm nekoriguje dodatečný výběr modelu.
10. **Proč zahájit předpověď E1 právě 6. 10.?** Při měření dodatečné reakce 7. 10. už trh znal předběžnou zprávu. Pro celou sekvenci končím 5. 10. Předpověď volatility pro 7. 10. se pak mění z 3,90 na 2,33 %. Neupravené p = 0,022 v této doplňkové variantě platí pro [0]. V okně [−1, 0] je p = 0,842.
11. **Proč simulujete dva dny?** Druhý den závisí na inovaci prvního dne. Simuluji celé cesty při nulové hypotéze, sčítám příslušné odchylky a počítám podíl stejně či více extrémních absolutních hodnot s korekcí +1. Nejistotu α a β aproximuji z OLS. Nejistotu parametrů volatility a AR(1) simulace nepokrývá.
12. **Jak může být −10,62 % nevýznamných?** U E1 je předpovězená volatilita vysoká a rozdělení má těžké chvosty. Pro [0, +1] už neupravené p dosahuje 0,051. Hodnota 1 po korekci není pravděpodobnost pravdivosti nulové hypotézy. Práh 19,22 % z tabulky síly platí pro ČEZ u E1 v jednodenním okně a v prvním kroku Holma.
13. **Proč testovat rozdíl ČEZ a bank přímo a proč u E1 nesedí CAR_GARCH LS s rozdílem obou řad?** Významnost jednoho titulu a nevýznamnost druhého nestačí k tvrzení, že se liší. Rozdílová řada využívá společnou kovarianci. U OLS se stejnými regresory se odhady odečtou lineárně. GARCH-t u LS má vlastní parametry včetně AR(1) (ρ̂ = 0,103): pro 7. 10. odečte přenos +0,67 p. b. ze dne úniku (+6,54 %), čímž posune CAR_GARCH na −7,24 % oproti −6,47 % prostého rozdílu (v [−1, 0] otočí znaménko na +0,41 % kvůli zápornému šoku 5. 10.). Varianta bez AR(1) dává stejný závěr (p po Holmovi 0,465 a 0,345). Výnos rozdílové řady nepředstavuji jako zisk obchodní strategie.
14. **Proč H3 nevychází, když jsou dva kontrasty významné, a proč do ní nepatří E0a a E0b?** Jeden má opačný směr, druhý obsahuje souběžné zprávy u obou událostí. E0a a E0b do plánované rodiny H3 nepatřily, protože se týkaly hlavně energetiky (ne všech čtyř řad) a jejich letní propady byly známy předem; jejich dodatečné zařazení by bylo výběrem podle dat a stejně by neodlišilo oficiálnost od míry prvního překvapení. Pro obecný účinek oficiálnosti bych potřeboval více obsahově srovnatelných zpráv s různým stupněm oficiálnosti. Vnitrodenní data by pomohla oddělit dvě fáze E2.
15. **Co kontroluje placebo (proč GARCH-t u bank zamítá ve 11,6 %) a co balíček EventStudy?** Placebo dny ukazují, jak často testy zamítají mimo vybraná okna. I tam se objevují zprávy a v odhadovacím okně GARCH využívá testované dny při odhadu parametrů. U bank GARCH-t sklouzává k bezpaměťovému ARCH(1) (b ≈ 0), takže po klidném dni spadne předpověď volatility k √ω (0,75 % u portfolia), a při nízkém ν je 95% kvantil standardizovaného t-rozdělení užší než normální (1,80 u Monety vs. 1,96) – bez korekce tak zamítá častěji, zatímco v prvním kroku Holma chvosty práh prudce zvednou. Závěr pro banky v H1 se tím nemění (nevycházejí v žádném modelu). U OLS balíček EventStudy reprodukuje AR a CAR; rozdíl v p-hodnotách mizí po započtení chyby predikce. Jeho GARCH používá jiné rozdělení a jinou volatilitu pro test, takže jeho p-hodnoty přímo nesrovnávám.

### Kde při obhajobě najít konkrétní výpočet

| Na co se vyučující ptá | Odkaz na kód | Co ukázat |
|---|---|---|
| Výběr obchodních dnů a rodin | [00](R/00_nastaveni.R#L238-L258) a [funkce](R/funkce.R#L15-L36) | Tři firmy, pět hlavních zpráv, z nich tři společné. Portfolio ani LS nepřidávají novou firmu. |
| Denní AR a příznak souběhu | [funkce](R/funkce.R#L59-L100) | Rozdíl skutečnosti a modelu, pak kontrola dalších zpráv pro konkrétní řadu a datum |
| Třetí hypotéza | [05](R/05_testy.R#L318-L348) | Kladné váhy pro dny E2, záporné pro protistranu. Znaménko rozdílu se ověřuje mimo F-statistiku. |
| Simulace a závěr | [06, simulace](R/06_robustnost.R#L194-L254) a [06, rozhodnutí](R/06_robustnost.R#L462-L479) | Inovace, rekurzi rozptylu a podmínky ve sloupci `podporuje_hypotezu`. H3 má vlastní tabulku. |
| Změna kapitalizace a síla testu | [06a](R/06a_doplnky.R#L22-L58) a [výpočet síly](R/06a_doplnky.R#L93-L130) | Odlišení skutečné změny ceny od AR a kritické hranice od pravděpodobnosti odhalení |
| Co bylo zkontrolováno nezávisle | [06b](R/06b_kontrola_eventstudy.R) a [příloha](output/tables/final_priloha_eventstudy.csv) | Rozsah shody s balíčkem a omezení jeho GARCH testu |

**Test připravenosti.** Zakryj odpovědi. Zkus za 90 sekund shrnout H1–H3, potom na papír odvoď E0a a vysvětli bez počítače, proč pro E1 [0] existují dvě různé podmíněné předpovědi. Pokud se zasekneš u vzorce, vrať se k odkazovanému skriptu. Pokud je příčina pohybu z dat nerozlišitelná, řekni to a navrhni, jaká další data by pomohla.

## Doporučený postup do odevzdání

- [x] **12.–14. 12.** Napsat kapitoly 3, 4 a 5, spojit výsledky s citlivostí a zkontrolovat odkazy do příloh.
- [ ] **15.–26. 12.** Literatura, diskuse, úvod a závěr. Ověřit každou větu o očekávání investorů proti tomu, co bylo známo k danému dni.
- [ ] **27.–30. 12.** Po dopsání všech kapitol přeměřit čistý text, zkrátit podle plánu níže a přeložit celý dokument. Kontrola limitu, čitelnosti, zdrojů, číslování a odkazů. Uložit finální verzi skriptu i všech vybraných výstupů. Zkontrolovat, že součástí odevzdávané verze jsou i dosud nesledované soubory.
- [ ] **31. 12. 2026** Odevzdání. Před obhajobou **19. 1. 2027** zopakovat příklad E0a, časování E1, obě významná srovnání H3 a vlastní vysvětlení kódu pro testy.

## Plán závěrečného krácení

**Až po dopsání kapitol 1 a 6.** Plán vychází ze [čtvrtého posudku, oddílu 4](prace/feedback_4.md#4-konkrétní-plán-krácení-kapitoly-5-úspora-6-100-znaků-s-minimální-ztrátou), a nahrazuje dřívější odhad úspor. Kapitola 5 má nyní 17 399 znaků, kapitoly 2, 3 a 4 dohromady 11 868. Pokud kapitoly 1 a 6 dodrží 2 200 a 3 500 znaků, zbude na výsledky 11 232 znaků. Potřeba je tedy ušetřit asi 6 170 znaků. Řádky tabulky dávají dohromady asi 6 700 (posudek v součtu uvádí 6 170, jeho vlastní řádky ale dají víc), takže rezerva je zhruba 500 znaků. Před škrty přepočítej skutečný rozdíl proti 28 800 a začni tím, co čtenáři chybět nebude.

Samotné přesunutí grafu či tabulky neušetří žádné znaky. Úspory jsou odhady čistého textu.

| Oddíl | Úspora znaků | Co zkrátit, přesunout nebo vypustit | Co musí zůstat |
|---|---:|---|---|
| Úvod kapitoly | 155 | Zkrátit na dvě věty o kontrastu června a listopadu a o roli volatility pro říjen a H2. | Hlavní teze kapitoly. |
| 5.1 Reakce na zprávy (H1) | 1 925 | Návod ke čtení grafu CAR do jeho poznámky. Neopisovat dvojice odhadů OLS a GARCH-t z tabulky. Výpočet 35 × 0,051 → p = 1,000 jednou větou do poznámky tabulky. Sloučit E2 a E3. Vypustit rozpis 7 → 5 → 3 zprávy a okno E0c2 u ČEZ. | E0a [0] −12,01 %, p = 0,001 v GARCH-t, okno [0, +1] s p = 0,080 a valnou hromadou. Růst volatility u E0b z 1,14 na 2,21 %. Neupravené p u E1 (0,103 a 0,051) s odkazem na práh 19,2 %. Obrat znaménka u E2. E3 −0,45 %. Banky bez významného výsledku po Holmovi. Pět nezkreslených výsledků v OLS, jeden v GARCH-t. |
| 5.2 Rozklad E1 | 605 | Sloučit výklad čtvrtečního růstu a pátečního návratu. Pondělí a rozdíl KB a Monety po dvou větách. Dodatečnou volbu výkladu jednou větou. | +5,50 %, −0,58 %, −5,20 %, pondělí −4,62 % s cílovou cenou. Předpověď volatility 2,33 → 3,90 %. KB +2,12 %, Moneta −4,00 %, portfolio −0,94 %. |
| 5.3 H2 a H3 | 910 | Neopisovat všechna čísla H2. Výpočet rozdílu −6,47 a −7,24 p. b. kvůli AR(1) k tabulce v příloze C. E2 a E3 v H2 na dvě věty, H3 do jednoho odstavce. | E1 významné v OLS i s volatilitou ex ante, v GARCH-t ne. Výklad rozdílnou mírou překvapení. Oba významné kontrasty H3 a to, že E2 je ve všech. |
| 5.4 Ekonomická velikost | 350 | Neopisovat tabulku, vysvětlení nesčítání zkrátit na jednu větu, zhustit přepočet bank. | 631,1 mld. Kč, −68,9 a −71,7 mld. u E0a, −50,8 mld. u E1. Nesčítání zpráv. Změna znaménka u bank kvůli váze KB. |
| 5.5 Vyhodnocení hypotéz | 501 | Zrušit jako samostatný oddíl, přechod přesunout do úvodu citlivosti. | Verdikty zůstanou v 5.1, 5.3 a v závěru kapitoly 6. |
| 5.6.1 Očekávaný výnos | 765 | Zkrátit úvod. Varianty E0a do jednoho souvětí s rozpětím. Měnovou kontrolu a bankovní ETF po jedné až dvou větách, mechanismus PX neopakovat z kapitoly 4. | Rozpětí −11,78 až −12,10 %, stejných pět výsledků v OLS. Měna nejvýš 0,06 p. b. (E3 0,23). PX −9,85 %. ETF bez významného poklesu. |
| 5.6.2 Volatilita | 465 | Návod k výplni bodů a úsečkám nechat jen v poznámce grafu, zhustit formulace. | E0a stabilní, E0b citlivé na rozdělení (0,009 a 0,275), E1 nevýznamné ve všech GARCH. H2 u E1 s informacemi do t = −6 (0,010 proti 0,370). |
| 5.6.3 Placebo dny a síla testů | 690 | Sloučit začátek s výkladem září a uvést i počet 10 ze 69 dnů. Rozpis čtyř a dvou odlišných zamítnutí do přílohy C. Vysvětlení prvního kroku Holma k tabulce síly testu. | 14,5 % a 7,2 % u ČEZ, 7 z 10 v září. Banky 11,6 % proti 8,7 % a dolní mez volatility. Síla 30 % při −3 %, prahy 6,0 a 19,2 %. |
| 5.6.4 Kontrolní firmy | 340 | Sloučit oba odstavce. | Tři zamítnutí v OLS a dvě v GARCH-t proti dvěma očekávaným. Po korekci jen Moneta u E0a [0, +1], +6,06 %, v GARCH-t p = 0,184. |
| **Celkem** | **asi 6 700** | Potřeba je asi 6 170. | |

| Kapitola | Cílový rozsah | Normostrany |
|---|---:|---:|
| 1. Úvod a hypotézy | 2 200 | 1,22 |
| 2. Dosavadní poznatky | 3 485 | 1,94 |
| 3. Daň a časová osa událostí | 2 787 | 1,55 |
| 4. Data a metodika | 5 596 | 3,11 |
| 5. Výsledky po krácení | nejvýš 11 230 | 6,24 |
| 6. Diskuse a závěr | 3 500 | 1,94 |
| **Celkem** | **28 798** | **16,00** |

Po každém kroku znovu změř rozsah. Jakmile se celá práce vejde do limitu, další škrty zvaž jen podle srozumitelnosti. U každé zbývající dvojice odhadu a p-hodnoty musí být zřejmý model i stav korekce. Při škrtech v kapitole 3 hlídej, aby dál pokrývala všechny odkazy z výsledků podle [podkladů k časové ose](prace/podklady_kap3.md).
