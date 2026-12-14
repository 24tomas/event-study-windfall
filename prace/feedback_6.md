# Posudek 6 · Co má práce říkat a co před odevzdáním opravit

14. prosince 2026 · Stav `4e47fdf` · [Rukopis v PDF](main.pdf) · [Osnova](../OSNOVA.md) · [Styl](STYL.md)

**Kapitolu 1 lze začít psát.** Žádný z kontrolovaných výpočtů mě nevede ke změně rozhodnutí o H1–H3. Před psaním bych ale zpřesnil, **jakou otázku práce zodpovídá**. Nejpřesvědčivější výsledek je načasování přecenění ČEZ. Nejpřínosnější částí je vysvětlení, proč se při říjnovém oznámení mění jak měřená ztráta, tak měřítko její neobvyklosti. Nejslabším místem je přechod od těchto zjištění k výrokům o tom, čemu investoři skutečně věřili a kolik je daň stála.

**Rychlá navigace** · [Změny](#zmeny) · [Začátky kapitol](#zacatky) · [Události](#cas) · [Ekonometrie](#metody) · [Výsledky](#vysledky) · [Literatura a diskuse](#literatura) · [Citace a sazba](#pdf) · [Škrty](#rozsah) · [Úvod](#uvod) · [Přepočet](#kontrola)

## Rozhodnutí na první přečtení

| Priorita | Místo | Co bych udělal |
|---|---|---|
| A · před převzetím do úvodu | 2.2, 3.1, 5.1–5.2, 6.1–6.2 | Opravit záměnu data výroku E0b (30. července) za měsíc reakce (1. srpna). Oddělit velikost daňové povinnosti od změny jejího očekávání. Ranní komentář o ČEZ označit za spekulaci. O zdanění bank se veřejně mluvilo už v červnu. |
| A | 3.2, tab. 1, 5.1 a H3 | Doplnit zprávu o postoji ministra financí doloženou již v 15:59 dne 19. října. Zachovat datum E2 a příznak souběhu. |
| A | 4.1–4.2 a 4.4 | Opravit slovní popis portfolia, význam konstanty a výrok o nadhodnocení ztrát. Kód již počítá portfolio správně. |
| A | 5.6.3, 6.3 | Rozlišit kritickou hodnotu, sílu testu a četnost zamítnutí v jiných dnech. Z hodnoty 19,2 % nelze odvodit, že menší skutečnou reakci nelze zachytit. |
| A | 2.2 a 6.2 | Zrušit žebříček zemí. U Seeuwse ukázat rozdíl mezi podobností dvou bank a výjimečností jejich pohybu v čase. U Uvírové vymezit rozdílné otázky. |
| B · souvislá redakce | Začátky kapitol, 5.5 a 6.1–6.4 | Vstup do 4 ponechat a zostřit. První odstavec 5 sloučit s první větou 5.1. Verdikt o hypotézách soustředit do diskuse. |
| B | Rozsah | Při úvodu na 2 200 znaků chybí přibližně 6 570 znaků místa. Nejdřív krátit výklady opakované v několika kapitolách a technické detaily citlivosti. |
| C · po doplnění úvodu | Odkazy, bibliografie, sazba | Znovu zkontrolovat označení autorů, přelomy u grafů 1 a 3 a pokračování dlouhých tabulek. |

Řádky níže odkazují na aktuální zdrojové soubory v [kapitolách](kapitoly/). Čísla grafů a tabulek odpovídají vysázené práci, nikoli názvům souborů v R. Navržené formulace lze převzít jednotlivě. U přepisů je třeba ponechat příslušné citace a dynamické odkazy.

<a id="zmeny"></a>

## 1. Co se změnilo od poslední společné verze

Výchozí je `d882a21` z posledního společného přepisu. V době zahájení kontroly byl pracovní strom čistý. Od výchozího stavu přibyly tři commity, celkem 35 změněných souborů, 1 342 přidaných a 227 smazaných řádků.

| Commit | Změna důležitá pro čtenáře | Hodnocení |
|---|---|---|
| `aeff2fd` | Přibyl text české časové osy, upravil se výklad metodiky i výsledků, tabulka událostí a úvodní graf. | Čtenář konečně ví, jaké rozhodnutí se ve kterém okamžiku čekalo. Zkratky v popisu výnosů a konstanty ale změnily jejich význam. |
| `c727fdc` | Přibyl text kapitoly 2 a zpřesnily se citace, označení datových řad a verze článků. | Výrazně lepší dohledatelnost, zejména u parametrů daně a dat. Zbývá několik případů, kdy zdroj dokládá méně, než věta vyvozuje. |
| `4e47fdf` | Nová diskuse a závěr, další úpravy rešerše. | Dobře zvolené srovnání s českými bankami. Stejná odpověď o H1 se nyní objevuje na příliš mnoha místech. |

V metodice je diagnostika v oddílu 4.4, výsledky začínají rovnou reakcemi na zprávy a citlivost je v 5.6. Z analytických skriptů se změnil jen [skript 07](../R/07_vystupy.R) v prezentaci časové osy a tabulky událostí. Zdrojová data ani výsledková CSV se v tomto rozdílu neměnila. [Kapitola 1](kapitoly/01_uvod.tex) má zatím jen nadpis. Její funkci proto posuzuji podle osnovy.

<a id="zacatky"></a>

## 2. Co je přidaná hodnota a co bych napsal místo úvodních odstavců

### Nosná myšlenka práce

Při prvním čtení by měla zůstat v paměti následující trojice zjištění.

1. **Na výběru dne záleží.** Při listopadovém hlasování se výnos ČEZ od modelu téměř neodchýlil. Po červnové anketě se odchýlil mimořádně. Z jediného hlasování by se podstatná část příběhu ztratila. Z rozdílu obou dnů nelze určit, kolik daně už bylo v ceně.
2. **Říjen nabízí ekonomické vysvětlení rozdílu mezi okny.** Ve čtvrtek se veřejně diskutovala výjimka pro ČEZ. Páteční pokles téměř vyrovnal čtvrteční růst. Většina třídenní abnormální ztráty připadla na pondělí, pro které chybí doložená nová daňová zpráva. Zároveň čtvrteční pohyb zvýšil odhad páteční volatility. To jsou dva různé důvody, proč samotný páteční propad nestačí k závěru o velikosti nového daňového překvapení.
3. **Pro banky záleží na tom, co se průměruje a s čím se srovnává.** Malý říjnový CAR portfolia zakrývá protichůdné odchylky KB a Monety. V listopadu jsou naopak obě odchylky velmi podobné. Ani jejich shoda sama o sobě neznamená neobvykle velkou reakci. Tady se nabízí skutečný příspěvek vůči Seeuwsovi.

### Začátek kapitoly 4 · ponechat funkci, změnit formulaci

[04, ř. 3](kapitoly/04_data_a_metodika.tex#L3). Dnešní odstavec má důvod existovat. Rozhodnutí, odkud vzít srovnávací rozdělení, je pro práci zásadní. Formulace o stejných dnech všech zpráv je příliš široká. E0a a E0b se v H1 týkají jen ČEZ, srpnové E0c1 a E0c2 jen bank. Čtenáři také pomůže konkrétní situace místo abstraktního „průřezového testu“.

> Pokud se obě bankovní akcie v den oznámení pohnou stejně, může jít o reakci na jedinou společnou zprávu. Při společném datu události může i slabá kladná korelace abnormálních výnosů vést v průřezovém testu k příliš častému zamítání nulové hypotézy (Kolari & Pynnönen, 2010). Velikost odchylky se proto u každé akcie i u portfolia bank posuzuje podle toho, jak tyto výnosy kolísaly v minulosti.

Tento odstavec připravuje vysvětlení výsledku českých bank v 6.2. Při krácení lze jeho první a druhou větu sloučit. Druhá část metody, volba STOXX místo PX, má dobré místo až v 4.1.

### Začátek kapitoly 5 · původní odstavec vypustit

[05, ř. 3–7](kapitoly/05_vysledky.tex#L3). Červen a listopad se nyní porovnávají dvakrát těsně za sebou, pak znovu u E3, v 6.1 a 6.4. Věta o tom, jaký pohyb byl „na trhu běžný“, navíc zaměňuje volatilitu trhu s podmíněným kolísáním výnosu konkrétní akcie po očištění o trh. Za nadpisem 5 bych přešel rovnou k 5.1 a oba dosavadní vstupy nahradil jediným odstavcem.

> U ČEZ se po obou letních zprávách i po říjnovém oznámení objevily prudké poklesy, zatímco při listopadovém hlasování se výnos od očekávání odchýlil jen málo. U bank podobná série poklesů patrná není (graf 2). Červnovou a říjnovou ztrátu přitom odlišuje ještě jedna okolnost. V říjnu už před zveřejněním návrhu cena ČEZ prudce vzrostla, takže se změnilo i měřítko, podle kterého se posuzuje následující pokles.

Poslední dvojici vět o čtení křivky z ř. 7 přesunout pod graf 2 ve znění „Křivka sčítá AR od dne −5. Denní AR odpovídá změně křivky mezi dvěma seancemi.“ Je užitečná. Výšku křivky při nule si lze snadno splést s jednodenním AR. Informaci o dividendě KB ponechat.

### Kratší vstupy do 2 a 3

- [02, ř. 3–7](kapitoly/02_dosavadni_poznatky.tex#L3). První odstavec i věta „Kdyby trh čekal na účinnost zákona…“ uvádějí stejnou úvahu. První odstavec lze vypustit. Oddíl 2.1 otevřít větou „Pro cenu akcie je rozhodující, kdy se změnil odhad budoucích příjmů akcionářů. Taková změna může předcházet schválení zákona i jeho účinnosti (Schwert, 1981).“
- [03, ř. 3, 7 a 13–16](kapitoly/03_dan_a_casova_osa.tex#L3). Zde naopak krátký vstup chybět nesmí. Řeší zdánlivý rozpor mezi pěti řádky tabulky a sedmi zprávami v H1. „Tabulka 1 zachycuje pět hlavních událostí. U bank se navíc sledují dva srpnové výroky ministra financí, takže do testů H1 vstupuje celkem sedm zpráv.“ V 3.1 pak vysvětlit výběr, v 3.2 přiřazení k seanci.


<a id="cas"></a>

## 3. Časová osa a ekonomická interpretace

### 3.1 E2 lze doložit lépe, než naznačuje rukopis · A

[03, ř. 18 a 27–31](kapitoly/03_dan_a_casova_osa.tex#L18), [05, ř. 29 a 64–66](kapitoly/05_vysledky.tex#L29), [06, ř. 9](kapitoly/06_diskuse_a_zaver.tex#L9).

Dosavadní opatrnost vůči později aktualizovanému článku Patria.cz byla správná. Pro datování jsou ale k dispozici dva přesnější doklady.

- [ČTK na iROZHLASu, 19. 10.](https://www.irozhlas.cz/ekonomika/dan-z-mimoradnych-prijmu-2022-jurecka_2210191029_cen) výslovně připisuje Olze Richterové veřejnou informaci už v úterý večer. Řeší se tím rozdíl mezi okamžikem politické dohody a okamžikem, kdy o ní mohl vědět trh.
- [Lacina a Mazúchová, iDNES.cz, 19. 10.](https://www.idnes.cz/ekonomika/domaci/windfall-tax-zmeny-vlada-pravo-platnost-dan.A221019_094549_ekonomika_jla) uvádějí vydání ve 13:06 a aktualizaci v **15:59**. Dochovaná verze již obsahuje Stanjurovo vyjádření pro začátek v roce 2023, přičemž možnost jiného rozhodnutí Sněmovny zůstávala otevřená. Není nutné předpokládat, co stálo v první verzi ani kdy přesně trh reagoval.

**Navržené znění pro 3.2**

> O možnosti zdanit také zisky za rok 2022 informovala Olga Richterová už večer 18. října. Ještě před závěrečnou aukcí následujícího dne však bylo zveřejněno i stanovisko ministra financí, podle něhož se vláda přikláněla k začátku v roce 2023. Závěrečný kurz z 19. října tak mohl odrážet dvě protichůdné informace.

Pro 5.1 stačí „Už první den E2 se mohla do ceny promítnout i zpráva, která původní záměr zpochybnila. Změnu znaménka dvoudenního CAR proto nelze přiřadit přesně načasovanému obratu vlády.“ H3 tím získává jasné omezení. I její jednodenní kontrast obsahuje smíšený signál.

Při zapracování doplnit oba zdroje do poznámek a `literatura.bib`. V tabulce 1 upravit „vláda změnila stanovisko“ na „ministr financí poté podpořil původní termín“ a aktualizovat zdroj v [07, ř. 200–209](../R/07_vystupy.R#L200). V popisu události v [00, ř. 126 a 161](../R/00_nastaveni.R#L126) je vhodná stejná věcná oprava. Čas 16:07 v podkladech označuje vydání článku Patrie. Není to zjištěný okamžik změny postoje. Datum 19. 10., výnosy i označení † zůstávají.

### 3.2 Co bylo nové pro banky a co pro ČEZ · A

[03, ř. 7–9](kapitoly/03_dan_a_casova_osa.tex#L7), [05, ř. 60, 129–131](kapitoly/05_vysledky.tex#L60), [06, ř. 7 a 15](kapitoly/06_diskuse_a_zaver.tex#L7).

O možném zdanění bank se veřejně diskutovalo **už v červnu**. Dokládá to [dobová zpráva o energetice a bankách](https://www.idnes.cz/ekonomika/domaci/sektorova-dan-zisky-energetika-banky-rozpocet.A220627_104423_ekonomika_ven) i [Ventura, 1. 7.](https://www.idnes.cz/ekonomika/domaci/stanjura-dane-energie-sazby-zvysovani-windfall-sektor.A220701_120548_ekonomika_ven). [Veselý, 10. 8.](https://cnn.iprima.cz/zvazujeme-zavedeni-valecne-dane-potvrdil-stanjura-prozradil-podrobnosti-169955) zachycuje potvrzení úvah o typu daně. Ministr v tomto rozhovoru konkrétní sektory jmenovat odmítl. Zmínka o bankách odkazovala na dřívější úvahy. Výslovné uvedení bank má lepší oporu ve [zprávě z 19. srpna](../literatura/poznamky/ctk_2022a.md).

- V 3.1 bych napsal „Dne 10. srpna ministr financí upřesnil, že se zvažuje zdanění mimořádného zisku. O devět dní později výslovně zmínil i banky. V H1 se oba výroky sledují u bank, zatímco pro ČEZ jsou zařazeny mezi doplňkové události.“ Připojit stávající dvě citace a předchozí zmínku o červnové debatě, pokud bude použita.
- V 6.2 změnit „mluvilo už od srpna“ na „možnost zdanění bank se veřejně probírala několik měsíců před říjnovým návrhem“. Zároveň vynechat tvrzení o míře překvapení, kterou studie neměří.
- V 5.6.4 upřesnit „U výroků zaměřených na energetiku slouží banky jako srovnání mimo výslovně jmenované odvětví. Také jejich akcionáři ale mohli z politické debaty vyvozovat riziko budoucího zdanění.“ To je silnější a poctivější interpretace kontrolní rodiny. VIG a Philip Morris ČR bych proto v interpretaci oddělil od bank.
- Označení E0a jako **první vybrané zprávy** je obhajitelné. Výrazy „první informace na trhu“, „počátek debaty“ a „testy celé debaty“ bych vypustil. Nový článek není důvodem po zhlédnutí výsledků měnit rodinu H1.

### 3.3 E1, informace o výjimce a evropské opatření · A

[03, ř. 9, 11 a 29](kapitoly/03_dan_a_casova_osa.tex#L9), [05, ř. 11, 39–52](kapitoly/05_vysledky.tex#L39), [příloha B, ř. 51](prilohy.tex#L51).

[Ranní výhled z 6. října](https://www.akcie.cz/komentare-a-doporuceni/192032-akciovy-vyhled/?Z=login) dokládá, že před otevřením trhu kolovala možnost výjimky pro ČEZ. Samotný komentář nedokládá původ informace, její první zveřejnění ani převládající názor investorů. Výklad v 5.2 je opatrnější než slovo „únik“ v popiscích. Sjednotil bych je.

> Ráno 6. října se v komentáři Fio banky objevila možnost, že by ČEZ zůstal mimo českou daň. Večer zveřejněný návrh s jeho zdaněním počítal. Pro investory, kteří přikládali výjimce významnou pravděpodobnost, tak mohla být zpráva nepříznivější než pro akcionáře bank.

Samostatnou větu si zaslouží souběh s EU. [Rada EU uvádí](https://www.consilium.europa.eu/cs/press/press-releases/2022/10/06/council-formally-adopts-emergency-measures-to-reduce-energy-prices/), že politická dohoda předcházela formálnímu přijetí už **30. září**. V bibliografii je již klíč `rada2022`. „Rada EU téhož dne formálně přijala opatření k cenám energií, na kterých se ministři politicky shodli již 30. září. Rozsah nové informace z evropského rozhodnutí je proto nejistý.“ To zpřesňuje význam † u širšího okna a oslabuje argument používat strop jako důkaz nové říjnové zátěže.

Při budoucí úpravě [07, ř. 819 a 926](../R/07_vystupy.R#L819) změnit „únik“ v grafu 2 na „spekulace“ nebo „možná výjimka“, v grafu 3 na „Spekulace a EU“. V textu „okno od úniku“ změnit na „okno od čtvrtečního komentáře“. Také sjednotit tabulku 9 a zdrojové popisky na ř. 199, 303, 315 a 609–610. U 10. října ponechat dosavadní přesnou formulaci o tom, co se nepodařilo doložit. [Ranní přehled](../literatura/poznamky/fio_2022f.md) popisuje pátek, [večerní report](../literatura/poznamky/fio_2022.md) nedokazuje příčinu pondělního pohybu.

### 3.4 Daňová sazba, expozice a H2 · A

[02, ř. 7 a 15–17](kapitoly/02_dosavadni_poznatky.tex#L15), [03, ř. 11](kapitoly/03_dan_a_casova_osa.tex#L11), [06, ř. 7](kapitoly/06_diskuse_a_zaver.tex#L7).

„Přirážku 60 % k běžné dani“ lze číst jako navýšení běžné daňové povinnosti o 60 %. Základ popsat přímo. „Pro roky 2023–2025 navrhlo ministerstvo dodatečnou daň se sazbou 60 %. Vztahovala se na část základu daně převyšující průměr za roky 2018–2021 zvýšený o pětinu.“ Jde o zjednodušený popis říjnového návrhu. [Prezentace MF, snímky 4–5](https://www.mfcr.cz/assets/cs/media/2022-10-06_Prezentace-Zavedeni-Windfall-Tax-v-CR.pdf#page=4) podporuje parametry i rozpočtové odhady. U evropského [nařízení 2022/1854](https://eur-lex.europa.eu/legal-content/CS/ALL/?uri=CELEX%3A32022R1854) zúžit větu na dva nástroje. „Evropský strop tržních příjmů vybraných výrobců elektřiny a solidární příspěvek ve fosilních odvětvích se na banky nevztahovaly (čl. 6–7 a 14).“ Nařízení zahrnovalo i další opatření.

[Raškův odhad ze 6. 10.](https://www.fio.cz/zpravodajstvi/zpravy-z-burzy/273465-ministerstvo-financi-predstavilo-windfall-tax-bude-se-vztahovat-i-na-cez) dává v poměru ke kapitalizaci ČEZ při čtvrtečním závěru 25/501,68 až 34/501,68, tedy **4,98–6,78 %**. Zaokrouhlení v kapitole 2 je správné. Připojit „vlastní přepočet ke kurzu ze 6. října“. Jde o odhad jednoho analytika po oznámení, za jediný rok. Ani jeho součin se třemi, ani součet odhadovaných poklesů v korunách nedává hodnotu, kterou měli akcionáři ztratit.

**Silnější zdůvodnění H2**

> Pro reakci ceny je podstatné, nakolik zpráva změnila očekávanou zátěž vzhledem k hodnotě firmy. U ČEZ se vedle výše odvodu rozhodovalo i o samotném zahrnutí do návrhu. Pokud investoři považovali zdanění bank za pravděpodobnější už před oznámením, mohlo potvrzení daně více překvapit akcionáře ČEZ. U říjnové debaty o zpětném zdanění je opora pro stejné pořadí slabší, protože návrh rozšiřoval zdanění u obou skupin.

Tuto interpretaci E1 uvést až u výsledků. Pro obecnou H2 v úvodu stačí podmínka větší revize očekávaných toků v poměru k hodnotě firmy. Popis H2 se nesmí zpětně zúžit jen na E1. Předem očekávaná úroveň zátěže jednotlivých bank není v datech měřena.

**Doplněk s vysokou návratností pro diskusi.** [Raška, 27. 6. 2022 v 17:31](https://www.fio.cz/zpravodajstvi/zpravy-z-burzy/269385-sektorova-dan-optikou-cezu-vs-moznosti-vyuziti-dividendove-politiky) ještě týž den ilustroval scénář mimořádné daně na celou společnost a spojil jej s omezením prostoru pro dividendu. To je přímá dobová opora pro mechanismus v 5.1. Komentář vyšel po závěru burzy. Použít ho jako doklad tehdejší ekonomické úvahy, ne jako impulz pondělního propadu. Věta „Při nezměněném výplatním poměru by nižší očekávaný čistý zisk snížil i očekávanou dividendu“ stačí. Pokud se zdroj přidá, doplnit i poznámku, bibliografii a ověřit automatické rozlišení obou Raškových prací z roku 2022.


<a id="metody"></a>

## 4. Data a ekonometrie · připomínky k přesnosti

### 4.1 Výnos portfolia a význam LS · A

[04, ř. 7–11](kapitoly/04_data_a_metodika.tex#L7), [02 v R, ř. 223–224](../R/02_cisteni.R#L223).

„Logaritmuje až průměr prostých výnosů“ postrádá jedničku. Při průměrném výnosu −2 % by takto popsaný logaritmus ani nebyl definován. Průměr dvou logaritmických výnosů spočítat lze, ale obecně nedá logaritmický výnos stejně váženého portfolia. Při značení rukopisu jsou `R` logaritmické výnosy, takže přesně platí

`R_B,t = ln[(exp(R_KB,t) + exp(R_Moneta,t))/2]`.

**Úsporná náhrada celého odstavce**

> Denní logaritmické výnosy z cen upravených o dividendy lze sčítat v čase. U portfolia bank se na začátku každé seance předpokládají stejné váhy. Prosté výnosy obou bank se nejprve zprůměrují a k výsledku se před logaritmováním přičte jedna. Pro H2 se od logaritmického výnosu ČEZ odečte výnos portfolia bank. Rozptyl této rozdílové řady (LS) zohledňuje i souběžný pohyb obou stran.

V dalším textu stačí „rozdíl ČEZ − banky“. LS představuje rozdíl logaritmických výnosů vyjádřený v procentních bodech. Bez definice financování a vloženého kapitálu bych jej nevydával za procentní výnos obchodní strategie.

Do první věty 4.1 přidat „Za roky 2021–2022 je pro každý ze tří titulů k dispozici 503 denních výnosů.“ Viz [popisná statistika](../output/tables/popisna_statistika.csv). Výrok, že podíl nulových výnosů na řídké obchodování neukazuje, je silnější než samotná statistika. Nulový výnos může vzniknout i při obchodech. Nahradil bych jej větou „Podíl nulových výnosů dosahuje nejvýše 7 %. Možné zpoždění pražských cen vůči evropskému trhu proto prověřuje i model se zpožděným výnosem indexu.“ Přesunout zavedení KB před první použití v textu, nejlépe už do kapitoly 1.

**Ještě jedno rozlišení u indexu.** V [01, ř. 63–72](../R/01_data.R#L63) se přebírá cenová řada STOXX. V 4.1 bych napsal „Akciové výnosy zohledňují dividendy, trh zastupuje cenový index STOXX Europe 600 v eurech.“ V grafu 1 zpřesnit titulek na „Akcie a portfolio po úpravě o dividendy a cenový index STOXX Europe 600“. Měnová kontrola v tab. 17 řeší převod do korun. Neověřuje shodu cenového indexu s indexem včetně reinvestovaných dividend. Při popisu kladné konstanty ČEZ není důvod dávat celému rozdílu jedinou ekonomickou příčinu.

### 4.2 Konstanta, CAPM a dlouhá okna · A

[04, ř. 19 a 48](kapitoly/04_data_a_metodika.tex#L19). Vzorec je v pořádku. Vysvětlení „průměrný výnos nad rámec trhu“ se snadno zamění za průměr `R_i − R_m`. V OLS s konstantou platí `α̂ = průměr(R_i) − β̂ × průměr(R_m)`. U ČEZ je beta jen 0,43. Také není potřeba předpokládat nulovou denní bezrizikovou sazbu ani tvrdit, že tržní model je CAPM.

> Stejně jako v regresní podobě CAPM vyjadřuje beta citlivost výnosu akcie na pohyb trhu. Zde se pracuje přímo s výnosy akcie a indexu bez odečtení bezrizikové sazby. Konstanta udává výnos, který model předpovídá při nulovém výnosu indexu.

V 4.4 nahradit závěr o nadhodnocení touto větou.

> Při nezměněné betě zvyšuje kladná konstanta ČEZ očekávaný výnos za jedenáct seancí o 2,55 procentního bodu. Pokud se dřívější růst vyčerpal, mohl proto model v delších oknech ztráty nadhodnocovat.

Součin `11 × 0,231695 = 2,5486` p. b. je mechanický příspěvek do předpovědi. Skutečné zkreslení by vyžadovalo znát správný výnos bez události. Při novém odhadu bez konstanty se navíc může změnit i beta. Zde dává smysl odkázat na 5.6.1.

### 4.3 Co změnit u testů bez přidávání dalších metod · B

| Místo | Doporučená náhrada a důvod |
|---|---|
| [04, ř. 29–35](kapitoly/04_data_a_metodika.tex#L29) | „Je-li očekávaná abnormální reakce nulová a platí uvedené předpoklady, má podíl CAR a jeho směrodatné chyby Studentovo rozdělení s 248 stupni volnosti.“ Nulová hypotéza se týká očekávané reakce. Rovnici (3) ponechat. [MacKinlay, s. 21](../literatura/pdf/MacKinlay-1996-Event-Studies-in-Economics-and-Finance.pdf#page=9) skutečně zdůvodňuje společnou chybu odhadu. Jeho rovnice (11) už obsahuje asymptotické zjednodušení. |
| [04, ř. 37](kapitoly/04_data_a_metodika.tex#L37) | „Každý den porovnávaných oken má v regresi vlastní umělou proměnnou. Její koeficient zachytí odchylku od tržního modelu, jehož parametry se tak nadále odhadují z předchozích seancí. U H3 se F-testem porovnávají součty těchto koeficientů.“ Nulové reziduum příslušného dne je důsledek konstrukce. Důvodem společné regrese je možnost přímo testovat rozdíl. Doplnit, že H3 používá klasický F-test OLS, bez GARCH. |
| [04, ř. 41](kapitoly/04_data_a_metodika.tex#L41) | Vypustit „Regrese vyžaduje stacionární řady“. „U akcií a indexu test ADF v hladinách logaritmů cen jednotkový kořen nezamítá, u výnosů jej zamítá (příloha D, tabulka 19).“ Závěr nešířit na LS, kde ADF v tabulce chybí. |
| [04, ř. 48–52](kapitoly/04_data_a_metodika.tex#L48) | K diagnostice lze místo jedné technické věty dodat „Index vysvětluje u KB 29 % kolísání výnosů, u Monety jen 6 %. Velká část denních pohybů tak zůstává i po očištění o trh.“ Nízké R² není samo o sobě důkaz špatného modelu. Test SQ potřebuje srovnatelné rozdělení odchylek, shodná volatilita sama nestačí. Dvoudenní pořadí označit za vlastní rozšíření s překrývajícími se dvojicemi. |
| [04, ř. 52–58](kapitoly/04_data_a_metodika.tex#L52) | „Veličina h označuje podmíněný rozptyl inovace. Parametr a určuje bezprostřední reakci na nový šok, b váhu minulého rozptylu. O rychlosti návratu předpovědi k dlouhodobé úrovni rozhoduje jejich součet.“ U LS je inovace očištěna i o AR(1). Durbinův–Watsonův test dává podnět pro AR(1), zatímco souhrnný Ljungův–Boxův test na deseti zpožděních nezamítá. Vyhnout se dojmu, že všechny testy ukazují totéž. |
| [04, ř. 62–68](kapitoly/04_data_a_metodika.tex#L62) | U Holma doplnit „při platných dílčích p-hodnotách“. Postup připouští závislé testy, ale neřeší špatně odhadnuté rozdělení ani dodatečnou volbu modelu. Větu o změnách po prvních výsledcích zachovat. Přesně uvést „V H1 a H2 rozhoduje GARCH-t. H3 se hodnotí samostatně pomocí F-testů OLS.“ |

### 4.4 Jak pojmenovat sílu důkazů · A

[05, ř. 112–125](kapitoly/05_vysledky.tex#L112), [06, ř. 21](kapitoly/06_diskuse_a_zaver.tex#L21), [tab. 11](../output/tables/final_priloha_sila_testu.csv), [06a, ř. 96–134](../R/06a_doplnky.R#L96).

V oddílu 5.6.3 je rozdíl mezi silou a prahem zachycen podstatně lépe než v diskusi. Formulaci „rozpoznal až pohyb o 19,2 %“ v 6.3 odstranit.

- **19,22 %** je kritická absolutní hodnota pozorovaného jednodenního AR ČEZ při E1 pro nejpřísnější krok H1 v daném modelu. První hranice pro neupravené p je 0,05/40. Není to obecný práh všech událostí ani nejmenší možný skutečný účinek.
- **22,03 %** odpovídá modelové velikosti účinku pro 80% sílu při stejném kritériu. Je to jiný sloupec. Do hlavního textu bych druhé číslo nepřidával.
- **30,48 %** je ilustrativní síla OLS pro skutečnou jednodenní odchylku bankovního portfolia −3 % v prvním kroku. Používá tržní výnos na průměru. Není to pravděpodobnost výsledku u E1 v GARCH-t.
- **10/69 proti 5/69** u ČEZ a **6/69 proti 8/69** u bank jsou pozorované četnosti zamítnutí bez korekce. V jiných dnech mohly přijít skutečné cenotvorné informace a zamítnutí se shlukují. V tab. 13 je v září sedm z deseti zamítnutí OLS u ČEZ. Říjen v tomto souboru nemá žádný volný den. Graf 5 proto neověřuje přesnost říjnové předpovědi přímo. To je podstatnější omezení než další desetinné místo podílu.

**Navržené znění pro 6.3**

> Mimo vybraná okna označil GARCH-t u ČEZ za mimořádný zhruba poloviční počet denních pohybů oproti OLS. U bank bylo pořadí opačné. V těchto dnech mohly ceny reagovat na jiné zprávy, takže z četnosti zamítnutí nelze přímo určit chybovost testů. Zvláště v říjnu zároveň vysoká předpověď volatility ČEZ ztěžovala rozlišení daňové reakce od běžného kolísání. Volba rozhodujícího modelu následovala až po prvních výsledcích, proto jsou uvedeny i závěry původní specifikace.

Vliv modelové nejistoty je přiznán v [příloze C, ř. 73–75](prilohy.tex#L73). U GARCH se nejistota konstanty a bety aproximuje kovarianční maticí OLS, další odhadnuté parametry se při předpovědi považují za dané. Tuto poznámku bych ponechal. Další model ani nový výběr událostí nepovažuji za potřebný.


<a id="vysledky"></a>

## 5. Výsledky · kde přidat vysvětlení a kde ubrat

### 5.1 ČEZ a H1 · vysvětlit tři různé důvody pro tři různé závěry

[05, ř. 14–35](kapitoly/05_vysledky.tex#L14). V této části je nejvíc čísel na jednu myšlenku. Čtenář si má zapamatovat rozdíl mezi reakcemi v červnu, srpnu a říjnu. Pro věty ve výsledcích bych zvolil následující pořadí.

> Po červnové anketě zaostal ČEZ za předpovědí tržního modelu OLS o 12,01 %. Tak velká odchylka byla statisticky významná i při zohlednění předchozí volatility a vícenásobného testování (GARCH-t po Holmově korekci, p = 0,001). Vyšší pravděpodobnost mimořádného odvodu mohla snížit očekávanou dividendu už v době, kdy sazba ještě nebyla známa. Ve stejné době se však jednalo i o státní kontrole výroby elektřiny.

> V první srpnové seanci po premiérově výroku byla ztráta menší a předchozí kolísání ČEZ výraznější než v červnu. Samostatně by srpnový pokles v GARCH-t statisticky významný byl. Po zohlednění ostatních testů H1 se však p-hodnota zvyšuje z 0,007 na 0,275. Při stálém rozptylu v OLS zůstává pokles statisticky významný i po korekci.

> V říjnu se oba modely na velikosti dvoudenní ztráty téměř shodují. OLS ji odhaduje na 10,70 %, GARCH-t na 10,62 %. Při zvýšené volatilitě po čtvrtečním růstu ale dvoudenní výsledek v GARCH-t těsně nedosahuje statistické významnosti už před korekcí (p = 0,051). V OLS zůstává statisticky významný i po ní.

Mezi první a druhý odstavec vložit jednu větu o úterním částečném obratu, valné hromadě a ztrátě významnosti dvoudenního výsledku v GARCH-t. **U E0b opravit měsíc výroku.** Psát „po výroku z konce července“ nebo „v první srpnové seanci“. Rozhovor byl zveřejněn 30. července. Označení „po srpnovém výroku premiéra“ na ř. 18 zaměňuje zveřejnění a první obchodní den. Totéž platí pro zkratku „srpnový výrok“ na ř. 35 a v 6.2 na ř. 13. Srpnové výroky ministra financí představují E0c1 a E0c2.

Vysvětlení `p = 1,000` na ř. 27 je správné. Nechal bych ho jednou, v kratší podobě.

> Dvoudenní výsledek je podle neupravené p-hodnoty šestý ze 40 testů H1. Po vynásobení počtem zbývajících testů přesáhne hodnota 0,051 × 35 jedničku, takže se v tabulce uvádí 1,000. Z toho nelze usuzovat na nulový účinek daně.

Kontrolní přepočet z [nezaokrouhlených hodnot](../output/tables/zavery_hypotez.csv) dává 0,050952 × 35 ≈ 1,783. Směrodatná chyba simulované p-hodnoty je přibližně 0,00031. Na rozhodnutí po korekci nemá zaokrouhlení vliv. Dvoudenní pokles u E0c2 na ř. 35 je **doplňkový výsledek před korekcí**. Jeho čtyři čísla přesunout k tabulce 20. Uprostřed uzavření H1 se snadno zamění za druhou podporu H1.

### 5.2 Říjen · zachovat jako těžiště práce

[05, ř. 39–52](kapitoly/05_vysledky.tex#L39). Zde bych krátil nejméně. Po chronologickém popisu od čtvrtka do pondělí se vyplatí odlišit změnu v informacích pro předpověď od posunu začátku okna. [Tabulka 9](../output/tables/final_priloha_e1.csv) to umožňuje. Podstatné jsou dva odlišné výpočty.

| Otázka | Co se v datech mění | Co může čtenář vyvodit |
|---|---|---|
| Jak mimořádný byl **pátek**? | Při stejném pátečním okně pro ČEZ vzrostla předpověď σ z 2,33 % s informacemi do středy na 3,90 % po zahrnutí čtvrtka. Odpovídající p bez korekce jsou 0,022 a 0,103. | O předvídaném kolísání rozhoduje i jeden mimořádný den. Odhad s informacemi do středy je doplňkový. |
| Jak moc se změnilo ocenění **od středy do pátku**? | Čtvrteční AR +5,50 % a páteční AR −6,08 % dávají v OLS CAR −0,58 %. | Investor držící akcii už ve středu zažil jinou změnu relativně k trhu než ten, kdo ji koupil při čtvrtečním závěru. |
| Co přidá **pondělí**? | K uvedeným dvěma dnům se přidá AR −4,62 %. Třídenní CAR je −5,20 %. | Většina třídenní odchylky připadá na den bez doložené nové daňové zprávy. Delší okno může zhoršit možnost připsat pohyb konkrétnímu oznámení. |

**Náhrada závěru ř. 46 a ř. 52**

> Páteční pokles téměř vyrovnal čtvrteční růst. Tentýž pohyb ve čtvrtek zároveň zvýšil předpověď páteční volatility. Prodloužením okna se tedy mění velikost měřené reakce, zatímco zahrnutím čtvrtka do předpovědi se mění její statistické hodnocení.

Doplnit „Třídenní okno bylo plánováno. Jeho výklad od ranní spekulace i výpočty s informační sadou do středy byly doplněny po prvních výsledcích (příloha B, tabulka 9).“ K současné větě „Rozdíl mezi předpověďmi popisuje příloha C“ patří přesnější odkaz. B obsahuje porovnávaná čísla, C postup simulace. V tab. 9 končí informace středou (t = −2). V tab. 10 končí alternativní předpověď s informacemi do t = −6, tedy pět seancí před čtvrtečním závěrem.

### 5.3 H2 a H3 · vysvětlit, co je předmětem testu

[05, ř. 56–66](kapitoly/05_vysledky.tex#L56). U H2 se vyplatí chránit následující rozdíl. Se stejným regresorem a stejným vzorkem je OLS lineární, takže rozdíl odhadů AR odpovídá odhadu AR rozdílové řady až na zaokrouhlení. U GARCH-t se zvlášť odhaduje střední hodnota i proměnlivý rozptyl a u LS se přidává AR(1).

> V GARCH-t se páteční odchylka rozdílové řady odhaduje na −7,24 p. b. Samostatné modely pro ČEZ a banky dávají po odečtení −6,47 p. b. Většinu rozdílu vysvětluje čtvrteční náskok ČEZ, který v modelu s AR(1) zvýšil očekávaný páteční rozdíl o 0,67 p. b. Zbytek připadá na samostatný odhad konstanty a citlivosti na trh.

Rozdíl 0,77 p. b. proto není chyba zaokrouhlení. Podrobnost lze přesunout k tab. 9. Ve výsledcích ponechat, že vypuštění AR(1) samo verdikt nemění, kdežto ukončení předpovědi v `t = −6` ano. Jde o výsledek závislý na tom, kdy byly informace dostupné. Z této citlivosti nelze vybírat okamžik, při kterém test zamítne.

**H3 má silnější omezení než pouhý malý počet pozorování.** Všech 16 kontrastů sdílí E2 a všechny mají označený souběh. Podle [podmínky v 05, ř. 319–346](../R/05_testy.R#L319) nemohl žádný kontrast splnit úplné kritérium podpory, ať by p-hodnota byla jakákoli. Také u H2 obsahuje E2 souběh, takže pro podporu podle stanoveného pravidla zbývají jen dvě okna jediného oznámení E1. To je důležité říct před vyhodnocením. „Čtyři testy“ by jinak mohly čtenáři připadat jako čtyři samostatné příležitosti pro potvrzení H2.

> Srovnání E2 s oficiálními kroky slouží pouze k popisu rozdílů mezi konkrétními dny. Ve všech srovnáních se do E2 promítají dvě protichůdné zprávy. Samostatný vliv formálního postavení zprávy proto z dostupných událostí určit nelze.

U H3 je správně znaménko E2 minus E1 či E3. Doplnil bych nejvýše jednu větu k dosud nevysvětlenému sloupci tab. 7. „Při orientačním přepočtu s volatilitou z druhé části roku není po korekci statisticky významný ani jeden rozdíl.“ Konkrétně pro ČEZ 0,072 a pro Monetu 0,384. Patří do poznámky k tabulce, včetně informace, že `ex post` pracuje i s pozdějšími dny. Viz [výsledky H3](../output/tables/final_priloha_h3.csv).

### 5.4 Ekonomická velikost · nenechat se svést převodem do korun

[05, ř. 70–79](kapitoly/05_vysledky.tex#L70), [06, ř. 5](kapitoly/06_diskuse_a_zaver.tex#L5), [přepočet](../output/tables/ekonomicka_velikost.csv).

> V pondělí po anketě klesla tržní kapitalizace ČEZ o 68,9 mld. Kč. Vzhledem k růstu evropského trhu přitom model pro ČEZ předpovídal mírné posílení. Oproti této předpovědi byla kapitalizace při závěru obchodování nižší o 71,7 mld. Kč.

Současná 5.4 už tento rozdíl vystihuje. V 6.1 se ztrácí a slovní spojení „v přepočtu asi 72 mld.“ svádí k násobení 631,1 × 12,01 %. Použít **„asi 72 mld. Kč pod hodnotou předpovídanou modelem“**. Vzorec (5) správně převádí logaritmy exponenciálou. Jde o srovnání dvou cen ke stejnému okamžiku. Částka se nerovná očekávanému odvodu státu ani jeho současné hodnotě.

Výklad rozdílu vah u bank na ř. 79 ponechat. Dvoudenní CAR stejně váženého portfolia −0,07 % a součet abnormálních změn kapitalizace +1,9 mld. Kč mohou platit současně. KB měla před oznámením přibližně 3,5krát větší tržní hodnotu než Moneta. Toto je dobrý příklad, kdy tabulka v korunách skutečně něco přidává.

### 5.5 a 5.6 · přesunout techniku, ponechat změny závěru

- [05, ř. 81–87](kapitoly/05_vysledky.tex#L81). Samostatné 5.5 v nynější podobě opakuje 6.1 a předbíhá citlivost. Vypustit a citlivost začít „O závěru pro srpen a říjen rozhoduje především to, jak velké kolísání se před zprávou dalo čekat. Změny odhadu běžného výnosu mají většinou menší vliv.“ Nechat přečíslování na LaTeXu, opravit případné pevné číslování v osnově.
- [Ř. 91–95](kapitoly/05_vysledky.tex#L91). Pro varianty délky okna, nulové konstanty a zpoždění postačí rozpětí −12,10 až −11,78 % pro E0a. PX uvést samostatně, protože −9,85 % leží mimo toto rozpětí. Smyslem je ukázat, kolik vlastního pohybu ČEZ může převzít domácí index. Výhradu, že ETF má užší rodinu 30 testů, přesunout k tabulce 18, kde už je.
- [Ř. 99–108](kapitoly/05_vysledky.tex#L99). U E0b uvést „Po novém odhadu s normálními inovacemi se mění i rozhodnutí testu.“ Nelze celou změnu p z 0,009 na 0,275 přičítat výhradně tvaru chvostů při stejné volatilitě. Znovu se odhadují parametry. U E0a oddělit nejistou variantu ex ante z pouhých 13 dnů. Značka × v grafu 4 neznamená nezamítnutí.
- [Ř. 119–131](kapitoly/05_vysledky.tex#L119). Ponechat kontrast ČEZ a bank. Do přílohy C přesunout čtyři proti dvěma nesouhlasným dnům a podrobnosti o dolní hranici volatility bank. „Počet tedy sám o sobě neukazuje na společný pohyb kontrolních titulů“ nahradit „Po korekci se u kontrolních titulů v GARCH-t žádný výsledek neudržel.“ Počet zamítnutí nerozlišuje směr ani souběžný pohyb.


<a id="literatura"></a>

## 6. Literatura, citace a návrh diskuse

### 6.1 Nejpřesnější české srovnání dát na první místo · A

[02, ř. 21–23](kapitoly/02_dosavadni_poznatky.tex#L21), [06, ř. 17](kapitoly/06_diskuse_a_zaver.tex#L17). V 6.2 bych pořadí obrátil. Začít stejnými českými tituly ve stejném okně. Pak přejít k rozdílu mezi předběžnými zprávami a hlasováním. Teprve potom má smysl srovnání s jinými zeměmi.

**Seeuws.** [Tabulka 5.5, panel A, tištěná s. 27](../literatura/pdf/masterproef_Wout_Seeuws.pdf#page=34) skutečně uvádí u dvou českých bank v okně [−1,+1] průměr +1,01 %, směrodatnou odchylku 0,03 a p-hodnoty 0,0130 a 0,5000. První je z t-testu, druhá z Wilcoxonova testu. Věta „podle t-testu dokonce kladnou“ v kapitole 2 směšuje znaménko odhadu s testem. Na s. 18–19 navíc není úplný vzorec směrodatné chyby každé buňky. Vysvětlení založené na malém průřezovém rozptylu je velmi dobře slučitelné s čísly, ale jako doložený detail autorova programu bych je neuváděl.

> Seeuws (2025, s. 27) uvádí u KB a Monety za tři seance kolem hlasování průměrný CAR +1,01 %. Kladná odchylka je statisticky významná v jeho t-testu, ve Wilcoxonově testu však nikoli. V této práci dosáhl CAR portfolia ve stejném okně +1,44 %. Vzhledem k obvyklému kolísání portfolia nebyla tato odchylka výjimečná ani před korekcí (OLS, p = 0,450). Obě banky se tedy mohly vychýlit velmi podobně, aniž šlo o neobvyklý pohyb jejich společného výnosu. Ve stejném okně navíc vyšly výsledky KB a Erste.

**Kontrola pro autora, do práce bych ji jako nový test nepřidával.** V [datech k E3](../output/tables/testy_car.csv) mají KB a Moneta třídenní CAR +1,4802 a +1,3887 %. Prostý průměr činí +1,4344 %. Skutečný CAR denně vyvažovaného portfolia činí +1,4379 %, takže samotnou konstrukcí vah se rozdíl statistických závěrů vysvětlit nedá. U obyčejného jednovýběrového t-testu dvou hodnot by platilo `t = (x₁ + x₂)/|x₁ − x₂|`. Po dosazení vychází přibližně 31,33 a dvoustranné p při jednom stupni volnosti asi 0,020. Malý rozdíl obou CAR vytváří mimořádně malý jmenovatel. V časovém testu portfolia vychází p = 0,450. První výpočet ukazuje citlivost na volbu srovnání při společném datu a dvou firmách. Nereplikuje Seeuwsův kód a není samostatným důkazem pro reakci bank. Liší se i zdroj cen a období odhadu.

**Dohledatelnost.** Tabulka 21 uvádí +1,44 %, ale p = 0,450 v ní není. Do [poznámky pod tab. 21, ř. 176–178](prilohy.tex#L176) přidat „U portfolia bank při E3 v okně [−1,+1] je p OLS před korekcí 0,450.“ V diskusi odkázat přímo na tuto poznámku. Doplnit † slovně, protože souběh je pro srovnání zásadní.

**Uvírová.** [Diplomová práce](../literatura/pdf/zaverecna_prace-2.pdf), s. 51, 54–56, 64 a 68–71. Nepoužil bych závěr „po očištění o trh a korekci se to neprokázalo“. Navozuje dojem, že se testovala tatáž tvrzení na týchž dnech. Autorčina grafická interpretace zahrnuje jiné zprávy i tituly. Vlastní H3 neporovnává letní výroky s listopadem. Ani dovětek „obdobný průběh mají jen ztráty ČEZ“ není přesný. U portfolia bank je pokles při E2 také větší než při E3.

> Uvírová (2024, s. 64) přikládá v týdenních grafech bankovních akcií větší význam předběžným výrokům než následnému potvrzení daně. Podobné pořadí je patrné u Monety při srovnání říjnové debaty o zpětném zdanění s listopadovým hlasováním. Obě okna však obsahují další zprávy a u ČEZ se při jiném páru událostí znaménko rozdílu obrací. Dostupná srovnání proto neoddělují povahu oznámení od jeho obsahu.

K větě o státních dluhopisech na ř. 7 navrhuji „Uvírová (2024, s. 68–69) ilustruje, jak mohly osvobozené výnosy ze státních dluhopisů snížit daňový základ bank.“ Tabulka 7 je modelový příklad. Skutečné daňové chování jednotlivých bank ani očekávání akcionářů v říjnu z něj nevyplývají. Při krácení lze větu zcela vypustit. Pro tvrzení o vazbě Erste a České spořitelny v [04, ř. 11](kapitoly/04_data_a_metodika.tex#L11) je naopak přímo použitelná s. 56. Doplnit do [poznámky ke zdroji](../literatura/poznamky/uvirova_2024.md) a použít „Erste Group se sleduje zvlášť kvůli expozici přes Českou spořitelnu“. Prezentace MF na s. 4 sama nedokládá vlastnický vztah ani výlučnost slova „jen“.

### 6.2 Zahraniční studie · co skutečně porovnávat

[02, ř. 13–17](kapitoly/02_dosavadni_poznatky.tex#L13), [06, ř. 13–15](kapitoly/06_diskuse_a_zaver.tex#L13).

| Zdroj a kontrolované místo | Co sedí | Co konkrétně upravit |
|---|---|---|
| [De Vito et al., přijatý rukopis](../literatura/pdf/De-Vito-etal-EL-2023-Market-reaction-to-an-unexpected-windfall-tax-on-banks.pdf), s. 4–6, příloha A | Třídenní součet AR z tržního modelu, logaritmické výnosy, FTSE MIB, přibližně −3 % CAR. Přibližně −7 % se týká samotných výnosů. Na s. 5 je motivace očekávanou relativní zátěží. | Toto je nejbližší zahraniční srovnání. Uvést, že v českém [−1,+1] je i den spekulace. Stejná délka neznamená stejné rozložení nových informací. „Samotná Moneta ztratila 4 %“ změnit na „CAR Monety dosáhl −4,00 %“. Její skutečný logaritmický výnos byl asi −4,29 %, u KB +0,15 % proti CAR +2,12 %. |
| [Chronopoulos et al.](../literatura/pdf/chronopoulos2019.pdf), tab. 1 a 2 | Čtyři dotčené banky ze šesti, logaritmické výnosy, sedm seancí [−3,+3]. Vůči australskému trhu −5,7 %, vůči světovému bankovnímu indexu −5,2 %. | V 2.2 změnit „ztratily asi 5 % tržní hodnoty“ na „průměrný sedmidenní CAR čtyř zasažených bank byl přibližně −5 %“. Držet se tabulek, jejich slovní komentář část hodnot přiřazuje obráceně. V 6.2 už bych australská čísla neopakoval. |
| [Allee et al.](../literatura/pdf/1-s2.0-S0165176524001538-main.pdf#page=2), s. 2, rov. (1), s. 3, tab. 2, panel A, příloha A | U 27 firem skutečně uvádějí −0,060, −0,070 a −0,073. Odečítají výnos britského trhu. | Rovnice (1) obsahuje faktor 1/T, zatímco česká práce denní rozdíly sčítá. Typ denního výnosu není jednoznačný. Vynechat „o něco víc“, „při stejném odečtení“ jako příslib shodného měření a „reakce ČEZ není výjimečná“. Výsledek svévolně nenásobit třemi. Ani obecná věta, že jedna konkrétní akcie musí kolísat víc než jakékoli portfolio 27 firem, neplatí. |
| [Martins, abstrakt](https://ideas.repec.org/a/pal/jbkreg/v26y2025i1d10.1057_s41261-024-00246-x.html) | Záporná reakce bank eurozóny a výraznější reakce přímo dotčených italských a španělských bank jsou doloženy. | Ponechat jednou v 2.2 ve znění „Podle abstraktu studie Martinse (2025) byl pokles výraznější u přímo dotčených italských a španělských bank.“ Poslední větu v 6.2 vynechat. Věta v LaTeXu může začít `\textcite{martins2025} podle abstraktu uvádí…`. |
| [Capelle-Blancard a Havrylchyk](../literatura/pdf/capelle-blancard2017.pdf), s. 1041 a 1043 | U stávajících hypoték domácností je podklad pro přenos maďarského odvodu z aktiv. Na s. 1043 je výslovný předpoklad modelu pro daň ze zisku. | „Sazby … nezvýšily“ změnit na „u nových úvěrů a úvěrů firmám autoři obdobný přenos nedoložili“. Místo výroku, že českou daň by měli nést spíše akcionáři, napsat „V rozsahu, v němž banka nedokáže přenést dodatečnou daň na klienty, může klesnout očekávaný výnos akcionářů.“ |

**Navržený společný odstavec pro 6.2 po českém srovnání**

> V českém třídenním okně kolem říjnového oznámení dosáhl CAR portfolia bank −0,94 %. De Vito et al. (2023b, s. 6) uvádějí pro italské banky přibližně −3 %. Rozdíl mezi zeměmi je však menší než rozdíl mezi oběma českými bankami. Zatímco CAR Monety dosáhl −4,00 %, u KB byl kladný. Nízký průměr českých bank proto nelze sám o sobě vysvětlit tím, že se zde o dani jednalo déle.

Přidanou hodnotu má srovnání velikosti obou rozdílů. Rozdíl mezi českými CAR je asi **6,12 p. b.**, rozdíl mezi českým portfoliem a italským údajem zhruba **2 p. b.** Jde o popis velikostí bez testu mezizemního rozdílu. Písmeno roku v citaci má doplnit Biber.

U ČEZ stačí v 6.2 „Záporné odchylky se objevují i u britských těžebních firem po oznámení mimořádné daně (Allee et al., 2024). Přesnému porovnání velikostí brání odlišná agregace výnosů a rozdílné složení vzorku.“ Pokud budou zachována tři česká čísla, správný odkaz je **poznámka** pod tabulkou 21. Součty rozdílů proti STOXX jsou −9,33 %, −7,88 % a −3,24 %. Ve vlastním těle tabulky jsou jiné hodnoty z OLS. U E0a a E1 jsou tato třídenní okna označena †.

### 6.3 Závěr · formulace, která unese otázky u obhajoby

[06, ř. 5–9 a 21–25](kapitoly/06_diskuse_a_zaver.tex#L5). Nadpis „Jak trh daň oceňoval“ bych zpřesnil na „Kdy se ceny odchýlily od očekávání“. V ř. 5 není jasné, k čemu odkazuje „tento propad“, neboť bezprostředně předtím je řeč o listopadu. Na ř. 9 použít „Srovnání v H3 zahrnují jedinou neoficiální zprávu“, aby to nevyznělo jako tvrzení o všech testech.

V závěru bych nahradil současné „ztrátu přinesla … jediná zpráva“ a „testy celé debaty“ tímto odstavcem.

> Sledování samotného hlasování Sněmovny by minulo největší odchylku výnosu ČEZ od vývoje trhu. Ta následovala už po červnové anketě a jako jediná záporná reakce v H1 zůstala statisticky významná i v rozhodující specifikaci po korekci. U říjnového návrhu záleží na tom, zda se do měřené změny zahrne i předchozí růst ceny a jak se zohlední zvýšená volatilita. U bank se statisticky významný pokles po korekci neprokázal, přesto se jednotlivé bankovní akcie kolem oznámení vyvíjely opačně. Výsledky tak ukazují, kdy došlo k mimořádnému přecenění. Jakou část pohybu způsobila samotná daň, z denních cen určit nelze.

Je-li verdikt k H2 a H3 výslovně v 6.1, není nutné ho znovu rozepisovat. Poslední větu o dalším výzkumu lze nahradit konkrétní otázkou „Vnitrodenní data by u E2 umožnila rozlišit pohyb před zveřejněním ministrova stanoviska a po něm.“ Časová posloupnost sama by stále nezaručila kauzální identifikaci.


<a id="pdf"></a>

## 7. Kontrola citací, čitelnosti a výsledného PDF

### 7.1 Co opravit u pramenů

V současném překladu je **58 různých citačních klíčů**. Každý se vyřešil v Biberu. Počet klíčů není počtem nezávislých studií. Zdroje jsem kontroloval na třech úrovních. U všech klíčů jsem propojil vysázené odkazy s bibliografií a dohledal odpovídající poznámku či společný záznam. U číselných srovnání jsem šel k příslušným tabulkám a pasážím dostupných studií. U časově citlivých výroků jsem výběrově znovu otevřel také dobové zdroje. Nebyl to nový nezávislý audit všech historických URL a všech DOI přes Crossref.

| Místo | Výsledek a konkrétní krok |
|---|---|
| 2.1, ř. 7–9 | Schwert a Binder jsou použiti k přiměřeným obecným tvrzením. Doplnit předpoklad „při ostatních podmínkách beze změny“. Výnos může zachytit také změnu diskontní sazby. [Marek a Benada, s. 346–347](../literatura/pdf/1467_attachment.pdf) podporují krátké zpoždění po záporných skocích. Nedokládají specifickou reakci na daň ani přesně optimální dvoudenní okno. |
| 2.3, ř. 21 a 6.2, ř. 17 | U konkrétního závěru o předběžných výrocích stačí Uvírová, s. 64. U Seeuwse s. 27 podpoří čísla, s. 18–19 definice. Zbytečně neopakovat jméno dvakrát ve dvou větách, např. `\textcite[s.~27]{seeuws2025}`. |
| 3.1, ř. 7–18 | Evidovat datum politického výroku zvlášť od první pražské seance. [E0a](../literatura/poznamky/ct_2022a.md) je 26. → 27. 6., [E0b](../literatura/poznamky/ct_2022b.md) 30. 7. → 1. 8., [E1](../literatura/poznamky/mf_2022.md) 6. 10. v 18:15 → 7. 10. [Hlasování E3](../literatura/poznamky/psp_2022b.md) proběhlo ve 13:05 dne 4. 11. Termíny v hlavní tabulce odpovídají pravidlu [závěrečné aukce](../literatura/poznamky/tomanek_2021.md). Čas 18:15 patří vydání tiskové zprávy MF, není důkazem, že trh o návrhu dříve nic nevěděl. |
| 3.1, ř. 22 a tab. 20 | [E2b](../literatura/poznamky/psp_2022c.md) správně označuje seanci po druhém čtení, nikoli samostatné hlasování o zamítnutí retroaktivity. [E4a](../literatura/poznamky/senat_2022.md) správně připadá na 25. 11. U [E4b](../literatura/poznamky/psp_2022.md) je doloženo datum podpisu, přesný čas zveřejnění vůči aukci chybí. Do poznámky tab. 20 doplnit „U E4b byl použit den podpisu, čas zveřejnění nebyl ověřen.“ |
| 3.2, ř. 31 | „Tři souběhy“ omezit na hlavní krátká okna. „V hlavních oknech vyznačuje † valnou hromadu ČEZ, druhou zprávu o retroaktivitě nebo výsledky bank.“ Delší okna a doplňkové řady mají další souběhy. Absence † znamená, že nebyla označena konkrétní souběžná zpráva. Nezaručuje izolovaný daňový šok. |
| 4.3–4.5 | [Gelbach et al.](../literatura/pdf/gelbach2013.pdf) skutečně popisují regresi s umělou proměnnou a test podle pořadí. Dobře je odděleno vlastní dvoudenní rozšíření. [Kolari a Pynnönen](../literatura/pdf/kolari2010.pdf) podporují výhradu k průřezové závislosti. Odkazy na [Holma](../literatura/poznamky/holm_1979.md) a [Bollersleva](../literatura/poznamky/bollerslev_1987.md) nevyžadují při obecném popisu metody další stranu. Nevymýšlet DOI z identifikátoru JSTOR. |
| 5.2, ř. 39 a 48 | V [ranním PDF Fio, s. 2](https://www.fio.cz/docs/zpravodajstvi/1-komentare/cz/273533_newsletter_221010.pdf#page=2) je opravdu dobový výklad pátečního obratu přes nepotvrzenou spekulaci. Ověřeno přímo v PDF. Zpřesnit „následující ranní přehled“ na „pondělní ranní přehled“. |
| 5.4, ř. 75 a příloha D, ř. 137 | Počty vydaných akcií souhlasí. [ČEZ, s. 16, soubor str. 20](https://www.cez.cz/webpublic/file/edee/ospol/fileexport/investori/vz-2022/skupina-cez-vyrocni-financni-zprava-2022-pdf.pdf#page=20) uvádí 537 989 759, [KB, s. 46](https://www.kb.cz/getmedia/3b902cff-3473-4b38-8716-762aa0af4819/Vyrocni-zprava-KB-2022.pdf#page=46) 190 049 260 a [Moneta, s. 100](https://static.dluhopisomat.cz/files/mmb_vyrocni_zprava_2022_a1f4f5f07c.pdf#page=100) 511 000 000. U Monety jsem četl archivní kopii, protože přímé PDF emitenta vrátilo 403. V [bibliografii, ř. 691–698](literatura.bib#L691) změnit obecný odkaz na [stránku emitenta přímo k roku 2022](https://investors.moneta.cz/financni-vysledky-za-rok-2022). V textu zůstává transparentní konvence počtu akcií ke konci roku. |
| Příloha D, ř. 127–129 | U `pse_px` je v bibliografii datová stránka, [poznámka k PX](../literatura/poznamky/pse_bez_roku.md) popisuje především konstrukci indexu. Doplnit i odkaz na [denní hodnoty PX](https://www.pse.cz/indexy/hodnoty-indexu) a druhý klíč. U Yahoo jsou ETF a kurz správně rozepsány ve společné poznámce. Živé zdroje se mohou měnit. Pro opakování výpočtu je podstatná archivovaná verze dat. |
| Bibliografie, ř. 208–227 | 2023a a 2023b u De Vito et al. jsou dvě verze stejné práce. Současné rozlišení je vzhledem ke stránkování obhajitelné. V 6.2 lze napsat „V přijatém rukopisu téže studie…“. Alternativou je citovat jednotně doloženou verzi. Nepřenášet s. 6 rukopisu k časopisecké verzi. U `devito2023rukopis` doplnit skutečné datum ověření URL podle projektové konvence, až bude odkaz znovu otevřen. |

Ve vysázeném seznamu je zřejmý rozdíl mezi články a webovými tituly. Autoři, rok za jménem a odlišení časopisu a ročníku fungují. Řazení „Ch“ za H odpovídá českému řazení nastavenému v preambuli. V textu se tiskne „et al.“. Při prvním výskytu institucí jsem nenašel zdvojené závorky. Po dopsání úvodu se první výskyt některých jmen může přesunout, proto znovu projít zkratky a přípony roků. U `\cite{psp2022b}` uvnitř společné závorky s E3 lze lépe napsat „Při hlasování Sněmovny o návrhu (E3) … `\parencite{psp2022b}`.“ Odpadne ruční interpunkce mezi kódem a zdrojem.

**Pozor na instrukce v repozitáři před dalším psaním.** [README, ř. 10](README.md#L10) stále označuje kapitoly 2 a 6 za prázdné a žádá odstranění mezikroku, který už v [hlavním dokumentu, ř. 123–130](main.tex#L123) není. V [příkladech na ř. 21–23](README.md#L21) jsou stránky 4 a 6 rukopisu omylem spárovány s klíčem časopiseckého článku. U obou konkrétních příkladů použít `devito2023rukopis`. Současný rukopis v 6.2 to dělá správně. Také [stav v osnově, ř. 7](../OSNOVA.md#L7) doplnit o napsanou šestou kapitolu.

### 7.2 Sazba po překladu

V čisté dočasné kopii jsem přeložil dokument příkazem `latexmk -pdf -interaction=nonstopmode -halt-on-error main.tex`. Proběhl Biber, nevznikly nevyřešené citace ani křížové odkazy, žádná přetečení nebo nedoplněné boxy. Text z `pdftotext -layout` se shodoval s textem uloženého PDF. Vizuálně jsem prošel všech 38 stran. Čísla níže jsou **vytištěná na stránce**. Pro pořadí v souboru PDF přičíst titulní stranu.

| Strana | Pozorování | Oprava po ustálení rozsahu |
|---|---|---|
| 1 | Nadpis úvodu přímo nad rešerší odpovídá prázdné kapitole. | V této fázi nic neladit ručním stránkováním. |
| 3–4 | Graf 1 vstupuje do věty o výsledcích KB a Erste. Nadpis 4 pak začíná pod dvouřádkovým dozvukem předchozí kapitoly. Poznámka pod grafem 1 je téměř další odstavec. | Zkrátit poznámku na „Svislice označují den nula podle oddílu 3.2. Ceny zohledňují dividendy.“ Odlišení hlavních a doplňkových událostí je již v grafu. Data E2b, E4a, E4b a zdroje přesunout k tab. 20. Informaci o obchodování bez nároku na dividendu zachovat u grafu. |
| 6 | Tabulka 2 je dobře umístěna a výklad na ni přímo navazuje. | Ponechat. V hlavičce je malé písmo, další sloupce nepřidávat. |
| 8–9 | Graf 2 a tabulka 3 se dobře doplňují. Popisek „únik“ je vzhledem ke zdroji příliš kategorický. V tab. 3 se snadno přehlédne rozdíl mezi p OLS a p GARCH-t. | Upravit popisek podle oddílu 3.3 tohoto posudku. V tab. 3 ponechat oba modely vedle sebe, zarovnání podle oken a tučné p-hodnoty. Do poznámky stačí „Tučně jsou p-hodnoty pod 0,05 po korekci v dané rodině a modelu.“ |
| 10–11 | Před grafem 3 končí stránka slovy „za čtvrtek a pátek činí“. Hodnota −0,58 % se objeví až pod grafem na další stránce. Nejslabší přelom práce. | Přesunout výsledek na začátek věty „Za čtvrtek a pátek činil CAR ČEZ jen −0,58 %.“ Graf zařadit až za celý odstavec. Při posledním překladu znovu ověřit, že výsledek zůstal pohromadě. |
| 12–13 | Tabulka 4 je přehledná. Následují tři rychlé přechody mezi interpretací v korunách, verdiktem 5.5 a citlivostí. | Odstranit samostatný souhrn 5.5. Tabulku 4 ponechat v hlavním textu. Čísla v korunách čtenáři vysvětlují ekonomický význam. |
| 14–16 | Graf 4 následuje až po odstavcích, které ho vysvětlují. Graf 5 je na následující stránce, delší část textu o placebech jej předbíhá. | Po krácení 5.6 zkusit umístit graf 4 hned za první větu o volatilitě a graf 5 za úvod k placebo dnům. U grafu 4 neoznačovat úsečky za přesné 95% intervaly GARCH-t. Současné „± 1,96 směrodatné chyby“ je správné. Ve stísněné verzi přesunout graf 5 do C. |
| 17–18 | Srovnání s oběma diplomovými pracemi se láme přes stránku uprostřed argumentu. | Rozdělit podle studované otázky. Začít celý oddíl českými výsledky. Volné místo na poslední stránce není důvodem prodlužovat závěr. |
| 19–23 | Bibliografie je dlouhá, odpovídá ale množství dobových zdrojů. | Ponechat. U Tománka je na začátku str. 23 osamocená URL. Přelomy bibliografie řešit až po stabilizaci citací. |
| 24–37 | V tab. 10 a 18 se při pokračování opakují záhlaví, čtenář však musí listovat zpět pro název právě rozečteného panelu. Sloupce s p v tab. 5, 7 a 10 se hůře čtou bez zvětšení. | Při příštím generování zopakovat na druhé straně i název panelu, zejména „Portfolio bank, okno [0,+1]“ u tab. 10 a „ČEZ − banky, okno [0]“ u tab. 18. U tab. 10 doplnit „Průběžný odhad ponechává konstantu a betu z OLS, parametry volatility a u LS i AR(1) se znovu odhadují do dne před oknem.“ Pod tab. 9 rozlišit denní předpověď σ a chybu celého CAR. |

U tab. 9 je poslední bod věcný. [Skript 06, ř. 245–253](../R/06_robustnost.R#L245) uvádí pro delší okno odmocninu z průměru předpovězených denních rozptylů. Návrh poznámky „σ označuje denní volatilitu. U vícedenního okna jde o odmocninu z průměrného denního rozptylu.“ Z čísla 3,77 % tedy nelze přímo vydělením dvoudenního CAR reprodukovat jeho p-hodnotu.

**Pořadí zásahů do sazby** bych držel jednoduché. Nejdřív dopsat a krátit. Poté přiblížit zdrojový blok grafu k odstavci, který na něj odkazuje. Teprve pokud graf uteče do dalšího oddílu, zvážit lokální `\FloatBarrier` s balíčkem `placeins`. Plošné `[H]` by při současné velikosti grafů přidalo nevyužité místo.


<a id="rozsah"></a>

## 8. Jak se vejít do rozsahu a zachovat přidanou hodnotu

[Osnova, ř. 28–40 a 316–346](../OSNOVA.md#L316) ještě pracuje s plánovanou šestou kapitolou a historickými délkami. Věty typu „až po dopsání kapitol 1 a 6“ aktualizovat na „po dopsání úvodu“. V hlavním textu jsem nenašel zbývající `% TODO`. Prázdný úvod je ovšem skutečný otevřený bod.

| Kapitola | Nyní, přibližně znaků | Slov na větu | Doporučený konečný rozpočet |
|---|---:|---:|---:|
| 1 Úvod a hypotézy | 0 | – | 2 200 |
| 2 Dosavadní poznatky | 3 497 | 15,5 | 3 300 |
| 3 Daň a časová osa | 2 874 | 19,1 | 2 750 |
| 4 Data a metodika | 5 607 | 16,8 | 5 500 |
| 5 Výsledky | 17 392 | 15,3 | 11 400 |
| 6 Diskuse a závěr | 3 802 | 15,7 | 3 300 |
| **Celkem** | **33 172** | | **28 450** |

**Rozpočet.** Při doplnění 2 200 znaků bez dalších změn by text dosáhl asi 35 372 znaků, tedy 19,65 normostrany. Pro limit 28 800 je třeba ubrat přibližně 6 572 znaků. Pokud by se krátila jen kapitola 5, zbylo by na ni asi 10 820. Navržené rozdělení škrtů mezi všechny kapitoly ponechává rezervu 350 znaků. Nejde o nový závazný limit.

**Postup měření.** V samostatné kopii jsem odstranil nadpisy včetně krátkých nadpisů odstavců, plovoucí objekty s titulky i poznámkami, komentáře a samostatné rovnice. Popisy proměnných, vzorce uvnitř vět, citace a odkazy zůstaly. Text jsem znovu vysázel do široké stránky bez dělení slov, odečetl pomocí `pdftotext`, sjednotil Unicode, ligatury a mezery, upravil první výskyt MF ČR a PSP ČR podle skutečného pořadí v práci. Počítal jsem znaky včetně mezer a slova obsahující písmeno nebo číslici. Při oddělování vět jsem ošetřil data a běžné zkratky. Výsledek je orientační kvůli sazbě matematiky, zkratek a citací. Pár desítek znaků proti dřívějším měřením nemá věcný význam.

**Čitelnost.** Průměry leží velmi blízko rozsahu doporučenému v [STYL.md](STYL.md). Problémem už není délka vět. Nejvíc zatěžuje čtenáře střídání modelu, okna a stavu korekce během jediné věty v 5.1 na ř. 35 a střídání zemí, délek oken a indexů v 6.2 na ř. 15. Tam pomůže vypustit část údajů a zachovat ve větě jediný předmět srovnání. Kapitola 3 je nejnáročnější kvůli datům, zkratkám a citacím. Samotné rozsekání souvětí by ji nezlepšilo.

### Praktický pořadník škrtů v kapitole 5

| Pořadí | Dnešní oddíl | Nyní | Cíl | Co ponechat |
|---:|---|---:|---:|---|
| 1 | Vstup a 5.5 | 868 | 0 samostatně | Vstup převezme 5.1, otázky vyhodnotí 6.1. |
| 2 | 5.6 Citlivost | 6 071 | 3 750 | Jeden odstavec o stabilitě běžného výnosu, jeden o GARCH a informacích, dva o placebech a síle, krátký závěr o kontrolních firmách. Do C či D technické podrobnosti. |
| 3 | 5.1 H1 | 4 754 | 3 100 | Červen, srpen a říjen jako tři různé případy. Stručně E2 a E3. Jeden samostatný odstavec pro banky. Výklad p = 1 ponechat jednou. |
| 4 | 5.3 H2 a H3 | 2 504 | 1 800 | U H2 nesoulad modelů, u H3 opačná znaménka i sdílený souběh. Technický rozklad LS do B. |
| 5 | 5.4 Koruny | 1 219 | 1 050 | Skutečná versus abnormální změna, odlišné váhy bank, nesčítat ztráty jako daň. |
| 6 | 5.2 E1 | 1 976 | 1 700 | Chronologie, čtvrtek v odhadu volatility, pondělní nejistota, KB proti Monetě. |
| | **Celkem** | **17 392** | **11 400** | **Úspora 5 992 znaků.** |

Přesun obrázku sám o sobě znaky neušetří. V hlavním textu bych přednostně ponechal tabulky 1–4 a grafy 1–4. Graf 5 bych přesunul do přílohy C pouze při problémech se stránkováním. Jeho hlavní sdělení o obráceném pořadí u bank musí být v textu. Další graf bych nepřidával.

<a id="uvod"></a>

## 9. Zadání pro kapitolu 1 a poslední čtení celé práce

**Pracovní první dvě věty**

> Když Poslanecká sněmovna schválila návrh daně z neočekávaných zisků, výnos akcií ČEZ se od vývoje předpovídaného tržním modelem téměř nelišil. O čtyři měsíce dříve, po zveřejnění ankety o možném zdanění energetiky, zaostal ČEZ za stejným modelem o dvanáct procent.

Takový začátek dává čtenáři důvod pokračovat. V úvodu se obejde bez kódů zpráv, p-hodnot, definic GARCH a výčtu kapitol. Odpověď je potřeba naznačit už na první straně. V závěru má být navíc vysvětleno, co se ukázalo při rozkladu října a co zůstává nerozlišitelné.

| Odstavec | Funkce a navržené znění jádra | Přibližně znaků |
|---|---|---:|
| 1 | Rozpor červen versus listopad, změny očekávaných toků akcionářům před hlasováním. Oporou je Schwert (1981). | 400 |
| 2 | „Jak se výnosy akcií ČEZ, Komerční banky a Monety kolem vybraných zpráv o české dani z neočekávaných zisků v roce 2022 odchylovaly od očekávání tržního modelu a jak se tyto odchylky lišily mezi firmami a fázemi projednávání?“ Doplnit, že předmětem je krátkodobé přecenění. | 400 |
| 3 | H1 očekává u dotčených titulů záporné odchylky po zprávách zvyšujících očekávanou zátěž. H2 očekává u ČEZ zápornější odchylku než u portfolia bank při oznámení návrhu a debatě o zpětném zdanění. H3 se průzkumně ptá, zda po předběžném vyjádření následovala zápornější reakce než po oficiálních krocích. Překvapivost se přímo neměří. | 750 |
| 4 | Přínos vůči Uvírové a Seeuwsovi. Jedna věta o výsledku po korekci a jedna o tom, proč říjnová evidence závisí na volbě okna a předpovědi volatility. | 650 |

Při formulaci H1 se držet výběru podle obsahu zprávy. E2b, u níž se očekával příznivý směr, do H1 nepatří. V H2 a H3 používat „zápornější“, protože se porovnávají rozdíly se znaménkem. Pracovní plán v `0712943` už obsahuje rozdělení firem a hlavní kontrasty. Přesná velikost rodin po zúžení oken, Holmova korekce a rozhodující role GARCH-t nejsou původní předregistrací. Současná otevřenost v 4.5 je přednost práce.

**Po dopsání úvodu bych udělal poslední čtení v tomto pořadí.**

1. Přečíst vedle sebe jen kapitolu 1 a poslední stránku 6. Každá výzkumná otázka musí mít odpověď se stejnou populací, oknem a mírou jistoty.
2. U každé věty s procentem označit mentálně veličinu, model, období a případnou korekci. U každé věty o příčině určit, zda jde o doloženou zprávu, výsledek odhadu, nebo možný ekonomický mechanismus.
3. Číst pouze první a poslední věty odstavců 2–6. Pokud první věta dalšího odstavce pouze zopakuje poslední předchozího, jednu odstranit. Zvlášť hlídat výrok o očekávaném hlasování, nízké síle u bank a výběru modelu.
4. Po zapracování zdrojů a škrtů obnovit číslování a znovu ověřit, že autor u konkrétní hodnoty odkazuje na správnou verzi článku. Teprve pak uzavřít rozsah a stránkové přelomy.

<a id="kontrola"></a>

## 10. Co přesně bylo přepočteno

Kontrolní výpočty proběhly mimo pracovní strom. Vycházejí z uložených datových výstupů, bez spuštění produkčního řetězce. Jde o nezávislou kontrolu návaznosti rukopisu na výpočty. Nebyly znovu staženy cenové řady ani od začátku odhadnuty parametry GARCH.

| Kontrola | Výsledek |
|---|---|
| Čísla ve výsledcích | Skript porovnal v pořadí výskytu 64 údajů v 5.1–5.5 a 32 v 5.6 s CSV, včetně znamének a zaokrouhlení. **96 ze 96 souhlasí.** Kódy, kalendářní údaje, konstanty v rovnicích, citace a čísla odkazů nejsou součástí tohoto počtu. |
| [Denní výnosy](../output/tables/ar_udalosti.csv) a [parametry](../output/tables/trzni_model_odhad.csv) | Pro 880 záznamů událost × řada × relativní den jsem zopakoval výpočet `R − α̂ − β̂ Rm`. U bank jsem zrekonstruoval výnos portfolia a ověřil rozdílovou řadu. Nejde o 880 nezávislých dnů. |
| [CAR a testy OLS](../output/tables/testy_car.csv) | U 480 oken jsem sečetl denní odchylky, přepočetl směrodatnou chybu jako `σ̂ √[N + N²/250 + (ΣRm − N × průměr Rm)²/Sxx]` a dvoustranné p z t-rozdělení s 248 stupni volnosti. `Sxx` je součet čtverců odchylek tržního výnosu od průměru v odhadovacím období. Hodnoty souhlasí. |
| [H3](../output/tables/testy_h3.csv) | U 16 kontrastů jsem porovnal dvě stejně dlouhá nepřekrývající se okna. Konstanta se v rozdílu vyruší. Rozptyl rozdílu je `σ̂²[2N + (ΣRm,E2 − ΣRm,druhé okno)²/Sxx]`. Čtverec standardizovaného rozdílu i p z F(1,248) souhlasí. |
| [GARCH-t](../output/tables/robustnost_garch_testy.csv) | U 42 jednodenních výsledků H1, H2 a kontrol jsem z [odhadnutých parametrů](../output/tables/robustnost_garch_odhad.csv) zopakoval výpočet inovace, včetně přenosu AR(1) u LS. Ze zveřejněné směrodatné chyby a stupňů volnosti jsem spočítal oboustranné p pomocí Studentova rozdělení normalizovaného na jednotkový rozptyl. Shoda. U vícedenních oken jsem ověřil návaznost výstupů a korekci, neopakoval jsem simulaci. |
| [Holm a alternativy](../output/tables/robustnost_car.csv) | Znovu jsem aplikoval Holmův postup odděleně podle rodiny a modelu. H1 má 40 testů, H2 čtyři, kontroly 40 a H3 16. Kontrolní varianta s bankovním ETF má menší rodiny. U standardní H1 má OLS po korekci sedm významných výsledků, pět záporných bez označeného souběhu. GARCH-t ponechá jednu podporu. |
| [Kapitalizace](../output/tables/ekonomicka_velikost.csv) | Pro 36 individuálních řádků jsem ověřil výchozí cenu krát počet akcií a přepočet `MV × exp(R_norm) × [exp(CAR) − 1]`. Dohledal jsem i rozdíl mezi skutečnou a abnormální změnou u E0a a poměr kapitalizací bank před E1. |
| [Placebo](../output/tables/robustnost_placebo_dny_detail.csv) a [volatilita](../output/tables/garch_volatilita_denni.csv) | Souhlasí počty, obrácené pořadí modelů u bank, sedm zářijových dnů i směr rozdílu předpovězených volatilit ve čtyřech a dvou dnech s rozdílným rozhodnutím. |

**Celkový verdikt.** Začít úvodem je nyní správný krok. Hlavní analytický přínos už v práci je. Nejvíc mu pomůže přesně rozlišit změnu očekávání od skutečně zaplacené daně, přiblížit české srovnání čtenáři a dát říjnovému případu více prostoru než opakovaným souhrnům testů.

