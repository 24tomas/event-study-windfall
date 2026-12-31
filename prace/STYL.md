# Stylový manuál pro celou práci

Těchto deset pravidel platí pro psaní i revizi všech kapitol. Vycházejí z [druhého posudku, oddílu 7](feedback_2.md#7-stylový-manuál-pro-celou-práci).

1. **Jedna věta = jeden logický vztah, ne jeden izolovaný údaj.**
   Cílte na průměrnou délku věty **15–19 slov** se střídáním delších vysvětlujících souvětí (20–26 slov se spojkami *zatímco, přestože, neboť, takže, čímž*) a krátkých úderných point (8–11 slov). Pokud má více než polovina vět v podkapitole pod 12 slov, slučujte související věty k sobě.
2. **Nejdřív *proč*, potom *jak* (zvlášť v metodice a datech).**
   Každý oddíl i odstavec otevírejte otázkou, problémem nebo hlavní tezí (*proč potřebujeme portfolio / GARCH / krátká okna*), a teprve pak popište vzorec či technický postup. Nikdy nevkládejte technickou poznámku (např. *„reziduum je nulové“*) bez toho, aby čtenář ihned věděl, co z ní plyne.
3. **Čistá dělba práce mezi kapitolami (nulové předbíhání a nulová duplicita).**
   - *Kapitola 2* = co je známo. Ze zahraničních studií jen orientační velikost reakcí, bez srovnání s vlastními výsledky.
   - *Kapitola 3* = jediný domov pro chronologii zpráv, datování a souběžné události. Píše se slovem „souběh“, značka `†` se zavádí až v poznámce k tabulce 3 (31. 12. 2026).
   - *Kapitola 4* = definice, rovnice, pravidla testování a diagnostika, která zdůvodňuje volbu testů. Výsledky reakcí na události patří až do kapitoly 5.
   - *Kapitola 5* = výsledky, interpretace a citlivost (neopakovat definice z kap. 4 ani zpravodajské souhrny z kap. 3).
   - *Kapitola 6* = číselné srovnání s literaturou, souhrnná omezení a závěr.
4. **Hlídejte si slovní tiky a jednotnou terminologii.**
   - *Statisticky významný / nevýznamný* pro výsledky testů ($p < 0{,}05$); *podporuje hypotézu* pro splnění celého rozhodovacího pravidla (směr + významnost + bez souběhu).
   - *Skupina testů* pro testy se společnou Holmovou korekcí, ne „rodina“. Čtyřicet testů bez očekávané reakce jsou *kontrolní testy*, ne „kontrolní skupina“, to by znamenalo skupinu firem (rozhodnutí autora z 31. 12. 2026).
   - Omezte sloveso **`vychází`** (max. 1× na stranu) a úplně vypusťte hovorové **`vychází na`**. Střídejte: *činí, dosahuje ztráty, představuje, vykazuje, odpovídá, klesá o, zůstává na úrovni*.
   - Vyhýbejte se hovorovému *přibyla* (→ *byla doplněna*), hodnoticímu *díky* u poklesů (→ *na základě / v důsledku*) a neosobnímu trpnému patosu (*bylo zjištěno, že…* → věcný podmět *diagnostika ukazuje…*, *akcie reagovaly…*).
   - *Však* a *proto* jen u skutečného protikladu nebo důsledku. Jinde větu přestavte (*zatímco, sice, přesto, naproti tomu, takže*) nebo spojku vynechte (rozhodnutí autora z 31. 12. 2026).
5. **Pravidlo „tabulka na straně vs. tabulka v příloze“.**
   Je-li tabulka přímo v kapitole (T1, T2, T4, T5), text **neopisuje řádky** – zdůrazní jen hlavní kontrast, extrém a ekonomický výklad a na zbytek odkáže. Je-li tabulka v příloze, klíčové číslo uveďte v textu a na přílohu v textu neodkazujte (rozhodnutí autora z 31. 12. 2026); obsah příloh A–C uvádí jedna věta na konci úvodu. U každé $p$-hodnoty v textu musí být zřejmý **model** (OLS / GARCH-t / SQ) a **stav korekce** (bez korekce / po Holmově korekci).
6. **Zkratky zavést jednou a dál dodržovat.**
   `Komerční banka (KB)`, `procentní bod (p. b.)`, `abnormální výnos (AR)`, `kumulovaný abnormální výnos (CAR)` zaveďte při prvním výskytu v práci (kap. 1 nebo 4) a už je znovu nerozepisujte. U kódů událostí (`E0a`, `E1`, `E2`, `E3`) připojujte při novém odstavci krátkou slovní oporu (*červnová vyjádření koaličních stran (E0a)*, *říjnové oznámení (E1)*), aby čtenář nemusel listovat zpět do tabulky T1.
7. **Přirozené citování v APA 7 a čísla stran.**
   - *Kdy uvést stranu.* Jen tehdy, když věta přebírá (parafrázuje nebo překládá) konkrétní větu, číslo nebo údaj z konkrétního místa dokumentu. Pak jedna strana, nejvýš úzký rozsah dvou stran: `\parencite[s.~16]{cez2023}`.
   - *Kdy stranu neuvádět.* Obecné zjištění, závěr nebo metoda článku se cituje bez strany: `\textcite{schwert1981}`, `\parencite{holm1979}`. Rozsahy typu s. 1–5 a lokátory jako „úvod“, „perex“ nebo „část o…“ se nepoužívají. U webových zpráv se strana neuvádí nikdy. U právních předpisů se místo strany uvádí článek.
   - *Doslovné citace v uvozovkách* se nepoužívají. Výjimka by vždy musela mít stranu.
   - *Strany (rozhodnutí z 31. 12. 2026).* Články se citují bez stran. Strana zůstává jen u dlouhých dokumentů, kde by údaj čtenář jinak těžko hledal (diplomové práce, výroční zprávy, stenozáznam), a u nařízení číslo článku.
   - *Programy a balíčky R* se necitují, příloha C je jen vyjmenovává (rozhodnutí autora z 31. 12. 2026).
   - *Data ze stránek bez data vydání.* Rok stažení (2026) a v hranaté závorce den stažení, ne „b. r.“.
   - *Kterou stranu.* Vždy tištěnou stranu té verze, která je v seznamu literatury, ne pořadí v souboru PDF. Z článku, od kterého máme jen rukopis nebo abstrakt, se cituje obecné zjištění bez strany. Konkrétní číslo z rukopisu vyžaduje buď publikovanou verzi, nebo označení „Přijatý rukopis“ přímo v záznamu článku.
   - *Co zdroji připsat.* Jen to, co v něm opravdu stojí. Vlastní postup nebo rozšíření metody se formuluje jako postup této práce, bez citace.
   - *Autor ve větě, nebo v závorce.* Odborné a diplomové práce střídavě `\textcite` a `\parencite`, zprávy a komentáře spíš v závorce. Když má zpráva uvedeného autora, je autorem on, ne redakce.
   - *Instituce.* V `literatura.bib` plný název bez právní formy. Zkratku (`shortauthor`) mají instituce, které mají zavedenou zkratku (ČTK, MF ČR, PSP ČR, Senát Parlamentu ČR, ČNB, Rada EU, KB, Moneta, Erste, VIG). Při první citaci ji zavede biblatex sám (celý název a zkratka v hranatých závorkách), dál se tiskne jen zkratka. Instituce, které zavádí už text (KB, Moneta, VIG, Erste, ČNB), a Senát mají v `literatura.bib` klíčové slovo `jenzkratka` a citují se vždy zkratkou. Evropská komise a Burza cenných papírů Praha jsou citovány jen jednou, proto se uvádějí plným názvem bez zkratky (31. 12. 2026).
8. **Ekonomická interpretace má přednost před defenzivní brzdou.**
   Každý empirický odstavec v kapitole 5 a 6 stavte v pořadí *hlavní zjištění → číselná opora → ekonomický význam → stručná hranice výkladu*. Opatrnost patří do jasného vymezení mezí, ne jako náhrada vlastní ekonomické úvahy.
9. **Typografie, čeština a LaTeXová hygiena.**
   - Hlídání vokalizace českých předložek před číslovkami (`ve 14,5 %`, `ve 30 %`, `se 40 testy`).
   - Dvojice jmen vždy s pomlčkou (`--`: *Durbin–Watson*, *Jarque–Bera*, *Ljung–Box*), `p-hodnota` se spojovníkem (`-`).
   - Názvy testů se nepřechylují ani neskloňují: *Jarque–Bera test*, *ve Wilcoxon testu* (rozhodnutí autora z 31. 12. 2026). *Holmova korekce*, *Dimsonova úprava* a *Studentovo rozdělení* zůstávají, nejde o názvy testů.
   - Poznámka pod grafem nebo tabulkou obsahuje jen to, co čtenář nenajde v legendě, na osách, v záhlaví ani v textu. Jinak stačí řádek se zdrojem (rozhodnutí autora z 31. 12. 2026).
   - Nepoužívat tvrdé `[H]` u plovoucích tabulek v hlavním textu ani lokální hacky `\interlinepenalty` a `trim` u grafů; grafy i tabulky mají mít jednotně sázené poznámky v LaTeXu a čistý grafický soubor bez duplicitní poznámky z R.
10. **Průběžná kontrola rozpočtu 16 normostran (28 800 znaků).**
    Počet znaků je orientační. Čtivost a přesnost mají přednost, text se nekrátí jen kvůli limitu (rozhodnutí autora z 31. 12. 2026).
    Před odevzdáním každé nové kapitoly si změřte její čistý text bez nadpisů, samostatných rovnic, tabulek, grafů a poznámek proti cílům v [osnově](../OSNOVA.md#rozpočet-čistého-textu) (2 200 + 3 500 + 2 800 + 5 600 + zbytek pro výsledky, asi 11 200, + 3 500 znaků = 16 NS). Samostatné rovnice rozpočet nečerpají – neodsouvejte proto do přílohy klíčový vzorec, který zlepší srozumitelnost metodiky.
