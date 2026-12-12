# Jak rozumět vlastní event study

**Studijní průvodce k práci o ČEZ, KB, Monetě a dani z neočekávaných zisků**

V pátek 7. října 2022 vychází u ČEZ abnormální výnos **−6,08 %** v klasickém tržním modelu a **−6,06 %** v modelu GARCH-t. První model dává před korekcí p přibližně 0,00000135, druhý **0,103**. Jak mohou dvě skoro stejná čísla vést k tak odlišným závěrům?

Zkus si nejdřív představit, že víš jen dvě věci. V klidném období se akcie po očištění o trh běžně odchyluje asi o 1,2 % denně. Po mimořádném čtvrtku očekáváš v pátek odchylky řádově 3,9 %. Šestiprocentní propad je v prvním případě asi pět běžných odchylek, ve druhém asi jedna a půl. Odtud se odvíjí většina ekonometrie v práci.

**Jak s průvodcem pracovat.** Napoprvé si projdi postup od cen po závěry. U příkladů si zakryj výsledek a před výpočtem odhadni alespoň znaménko. Podruhé si otevři R a zkus [čtyři cvičení](#cvičení-v-r). Při psaní máš vedle toho [osnovu práce](OSNOVA.md).

| Když chceš pochopit… | Začni zde |
|---|---|
| Co přesně měříš a jak volíš datum | [Výzkumná otázka](#co-vlastně-měřím) · [Čas](#který-den-patří-ke-zprávě) |
| Jak se z ceny stane odhad reakce | [Data](#od-cen-k-výnosům) · [OLS](#jak-odhadnu-obvyklý-výnos) · [Výpočet ČEZ](#červnový-propad-čez-krok-za-krokem) |
| Jak se z odchylky stane p-hodnota | [Klasický test](#jak-velký-pohyb-je-neobvyklý) · [Diagnostika](#co-zjišťuji-z-reziduí) · [SQ a volatilita](#s-čím-mohu-pohyb-porovnat) |
| Jak funguje GARCH a simulace | [GARCH-t](#jak-se-mění-volatilita) · [Říjnový příklad](#říjnová-předpověď-krok-za-krokem) |
| Jak vyhodnocuješ H1 až H3 | [Regrese a kontrasty](#jak-porovnám-firmy-a-události) · [Holm](#proč-upravuji-p-hodnoty) · [Síla a placebo](#co-dokáže-test-odhalit) |
| Co dokážeš z výsledků obhájit | [Citlivost](#co-se-stane-když-změním-předpoklad) · [Závěry](#jak-odpovím-na-výzkumnou-otázku) · [Samostatné úlohy](#zkus-si-to-vysvětlit-nahlas) |

## Co vlastně měřím

Představ si dvě verze stejného pondělí. V obou se stejným způsobem vyvíjí evropský trh. V jedné se investoři o víkendu dozvěděli o možnosti zavést sektorovou daň, v druhé tato zpráva nepřišla. Rozdíl mezi závěrečnými cenami ČEZ by nás zajímal nejvíc. Pozorujeme jen první verzi. Druhou musíme odhadnout.

**Event study** k tomu používá historický vztah mezi výnosy firmy a trhu. V den události dosadíš do tohoto vztahu skutečný pohyb trhu. Rozdíl mezi výnosem akcie a odhadem se nazývá **abnormální výnos** (abnormal return, AR). Slovo „abnormální“ tu znamená odchylku od konkrétního modelu. I v úplně obyčejný den zpravidla vyjde nějaké nenulové AR.

Při interpretaci postupuj ve třech krocích.

1. **Velikost.** O kolik se akcie odchýlila od obvyklého vztahu k trhu? To spočítáš z výnosů.
2. **Průkaznost.** Jak často by podobně velká odchylka vznikala i bez mimořádného vlivu události? K tomu potřebuješ model běžného kolísání.
3. **Příčina.** Co ještě se mohlo v téže době promítnout do ceny? Tady potřebuješ časovou osu, zprávy o firmě a ekonomický úsudek. Samotné malé p mezi příčinami nerozliší.

### Proč může cena reagovat dřív než zákon

Cena akcie odráží očekávání o budoucích peněžních tocích a riziku. Představ si čistě ilustrativní výpočet. Současná hodnota možné budoucí zátěže akcionářů je 100 Kč na akcii. Pokud trh přiřazoval zavedení daně pravděpodobnost 20 % a po zprávě 70 %, očekávaná zátěž vzrostla z 20 na 70 Kč. Při jinak stejných podmínkách by cena klesla o 50 Kč. Když se potom pravděpodobnost přijetí posune z 98 na 100 %, stejný výpočet dává jen 2 Kč.

Tak může být první politická debata spojena s výrazným pohybem a schválení zákona s malým. Z uvedených pravděpodobností žádnou v datech přímo neměříš. U skutečné zprávy mohou investoři zároveň přehodnotit sazbu, základ daně, délku platnosti, ceny elektřiny i riziko dalších zásahů.

### Proč máš tři hypotézy

| Ekonomická otázka | Co v datech porovnáváš | Očekávaný směr |
|---|---|---|
| H1. Reagovaly dotčené tituly záporně? | Výnos jedné řady oproti její modelové hodnotě | AR nebo CAR pod nulou |
| H2. Zasáhla zpráva silněji ČEZ než banky? | ČEZ minus stejně vážené portfolio bank ve stejném okně | Záporný rozdíl |
| H3. Měla neoficiální zpráva silnější dopad? | U stejné řady reakce na E2 minus reakce na E1, případně na E3 | Záporný rozdíl |

„Silnější“ jsi v H2 a H3 převedl na **zápornější**. Příklad ukazuje, proč to musíš vyslovit. Pohyb +8 % má větší absolutní hodnotu než −4 %, ale je kladný. Pokud bys chtěl zkoumat velikost překvapení v obou směrech, musel bys testovat jinou veličinu.

U H2 je motivací možnost rozdílné expozice firem vůči dani. Pro procentní reakci je důležitá **změna očekávané zátěže vzhledem k hodnotě firmy**. Z dobových odhadů za celý energetický a bankovní sektor samotných pořadí tří akcií neodvodíš. U H3 je „oficiálnost“ jen nepřímá pomůcka k úvaze o tom, kolik nové informace trh dostal.

## Který den patří ke zprávě

Řada cen obsahuje jeden závěrečný kurz za obchodní den. Výnos označený pátečním datem měří změnu **od čtvrtečního závěru do pátečního závěru**. Za $t=0$ proto bereš první obchodní den, jehož závěrečný kurz už mohl novou informaci zachytit. U pražských akcií pracuješ s dobou stanovení kurzu v závěrečné aukci kolem 16:15. Zprávu po stanovení kurzu přiřadíš další seanci.

| Kód | První sledovaný závěr v roce 2022 | Proč záleží na datování |
|---|---|---|
| E0a | Pondělí 27. 6. | Nedělní debata o sektorové dani pro energetiku. V úterý následuje valná hromada ČEZ. |
| E0b | Pondělí 1. 8. | Sobotní výrok premiéra o mimořádné platbě energetických firem. Konkrétní konstrukce byla stále otevřená. |
| E1 | Pátek 7. 10. | Večerní oznámení parametrů 6. 10. přišlo po závěru. Čtvrteční cena už mohla reagovat na předběžnou zprávu. |
| E2 | Středa 19. 10. | Po večerní zprávě o možném zdanění roku 2022 přišel ještě před středeční aukcí obrat. V jedné denní změně jsou obě informace. |
| E3 | Pátek 4. 11. | Sněmovna hlasovala během obchodování. Interpretaci u bank komplikují výsledky KB a Erste. |

Další srpnové zprávy **E0c1 a E0c2** se týkají i bank, proto vstupují do jejich testů H1. E2b, E4a a E4b doplňují průběh legislativy. Přehled včetně konkrétních zdrojů najdeš v [časové ose v osnově](OSNOVA.md#3-daň-a-časová-osa) a v [nastavení událostí](R/00_nastaveni.R#L120).

### Tři různá období

Představ si, že se 6. října po závěru burzy chystáš vyhodnotit páteční pohyb. Z dubna máš koeficienty přímky, ze čtvrtka odhad pátečního rizika a v pátek po uzávěrce doplníš skutečné výnosy firmy a indexu. Každé z těchto dat plní jinou funkci.

- **Odhadovací okno** má 250 obchodních dní od 4. 5. 2021 do 29. 4. 2022. Z nich se model učí obvyklý vztah k trhu. Jeden společný odhad dává všem událostem stejný základ. Končí před výraznými květnovými pohyby ČEZ a pozdějšími zprávami o dani. Čím dál je podzim, tím důležitější je otázka, zda historický vztah stále platí.
- **Okno události** říká, které výnosy sečteš. [0] zachytí první dostupný závěr, [0,+1] připustí pomalejší reakci. Za delší okno zaplatíš větším kolísáním součtu a vyšší šancí na další zprávy. Dny se počítají podle obchodního kalendáře. U E1 je +1 pondělí 10. 10.
- **Informační sada pro volatilitu** končí dnem, do kterého smí model sledovat skutečné šoky před předpovědí. Parametry mohou pocházet z dubna a stav volatility přitom může využívat říjnová data. Tento rozdíl vysvětluje výsledek E1.

Okno [−5,−1] pomáhá hledat dřívější pohyby. Samotný růst před událostí nestačí k závěru, že došlo k úniku. Okno [−5,+5] má 11 seancí a hodí se k popisu vývoje. Dlouhá okna sousedních zpráv se mohou překrývat. Tatáž denní změna pak vstoupí do více součtů.

**Jak číst příznak `zkresleno`.** Skript pro danou řadu a konkrétní okno hledá firemní, daňové a makroekonomické zprávy. U ČEZ je E0a [0] bez příznaku, zatímco [0,+1] zahrnuje valnou hromadu. Oba testy v rodině zůstávají. U druhého omezuje souběh výklad. Hodnota `FALSE` znamená, že v seznamu nebyl nalezen souběh. Seznam může být neúplný. [Pravidla v R](R/funkce.R#L74) · [Překryvy oken](output/tables/car_prekryv_oken.csv)

## Od cen k výnosům

### Proč se nejdřív zabývám dividendami a kalendářem

V den, od něhož se akcie obchoduje bez práva na dividendu, se její cena může mechanicky snížit. Původní akcionář má vedle akcie nárok na výplatu. Pouhé porovnání burzovních cen by mohlo takový den chybně označit za špatnou zprávu a zvýšit odhad běžné volatility.

**Příklad KB z 10. 11. 2021.** Cena klesla z 955 na 937,50 Kč. V datech chyběla dividenda 23,86 Kč. Podle způsobu zpětné úpravy v projektu dostaneš pro tento den dva různé logaritmické výnosy.

$$
\ln(937{,}50/955)=-1{,}85\,\%,\qquad
\ln\!\left(\frac{937{,}50}{955-23{,}86}\right)=+0{,}68\,\%.
$$

Oprava obrátí znaménko. Událost leží v odhadovacím okně, takže přes odhad modelu může ovlivnit i výsledky roku 2022. U Erste a VIG se navíc přepočítávají dividendy z EUR do Kč posledním dostupným kurzem před ex-dnem. V létě má kurz z Yahoo v surových datech kvůli časovému posunu datum o den dřív. Skript nejdřív srovnává datum, potom vybírá kurz. [Oprava cen](R/02_cisteni.R#L27) · [Kontrola KB](output/tables/kontrola_dividendy.csv) · [Kurz](R/funkce.R#L177)

Představ si dále český svátek v úterý. Praha poskytne pondělní a středeční závěr, evropský trh i úterní. Jestliže spočítáš evropský středeční výnos od úterý, chybí ti část pohybu, kterou česká akcie zaznamená celou ve středu. Proto nejprve vybereš **ceny ke stejným pražským obchodním dnům** a teprve poté počítáš změny. V rámci dne zůstává rozdíl časů uzávěrek.

### Proč logaritmy

Prostý výnos z upravené ceny $P^*$ je $r_t=P^*_t/P^*_{t-1}-1$. Logaritmický výnos je $R_t=\ln(1+r_t)$. V čase se logaritmy sčítají, protože se při násobení cenových poměrů vykrátí mezilehlá cena.

$$
\ln(P^*_1/P^*_0)+\ln(P^*_2/P^*_1)=\ln(P^*_2/P^*_0).
$$

Při růstu ze 100 na 110 a návratu na 100 jsou prosté výnosy +10 % a −9,09 %. Jejich součet zavádí. Logaritmické výnosy +9,53 % a −9,53 % dají nulu. **Zpátky na prostou změnu** přecházíš přes $\exp(R)-1$, v R přes `expm1(R)`. Ve sloupcích AR a CAR v analytických CSV odpovídá 0,01 logaritmickému výnosu 1 %. Ve finálních tabulkách už je hodnota vynásobená stem.

### Proč se u bank postupuje jinak než při sčítání dní

Na začátku dne přidělíš polovinu hodnoty KB a polovinu Monetě. Na konci dne se sečtou hodnoty obou částí. Teprve z výsledku vezmeš logaritmus.

$$
R_{B,t}=\ln\!\left(\frac{\exp(R_{KB,t})+\exp(R_{M,t})}{2}\right),
\qquad R_{LS,t}=R_{\text{ČEZ},t}-R_{B,t}.
$$

Zkus případ, kdy jedna banka vzroste o 10 % a druhá klesne o 10 %. Z počátečních 50 + 50 vznikne 55 + 45. Výnos portfolia je nulový. Průměr dvou logaritmických výnosů by vyšel přibližně −0,50 %. V projektu obnovuješ stejné váhy každý den. LS vyjadřuje relativní vývoj ČEZ vůči bankám. K interpretaci jako realizovaný výnos obchodní strategie bys potřeboval určit kapitál, financování a náklady.

Řady `BANKY` a `LS` vznikly ze tří stejných titulů. Když trh zasáhne společná zpráva, jejich pohyby spolu souvisejí. Portfolio tě nechá odhadnout kolísání souhrnné pozice v čase, přičemž korelace bank je už ve výnosech zahrnutá. Erste uvádíš zvlášť kvůli expozici celé zahraniční skupiny přes Českou spořitelnu. [Konstrukce řad](R/02_cisteni.R#L216)

## Jak odhadnu obvyklý výnos

Pro každou řadu proložíš 250 bodů přímkou. Na vodorovné ose si představ výnos STOXX Europe 600, na svislé výnos firmy. V konkrétní den se firma může nacházet nad přímkou nebo pod ní.

$$
R_{i,t}=\alpha_i+\beta_i R_{m,t}+\varepsilon_{i,t}.
$$

**Metoda nejmenších čtverců (OLS)** hledá přímku, u které je nejmenší součet čtverců svislých odchylek. Umocnění zabrání vzájemnému vyrušení kladných a záporných chyb. Velké odchylky dostávají vysokou váhu. Při jednom tržním faktoru můžeš výsledek napsat i bez funkce `lm()`.

$$
\hat\beta_i=\frac{\sum_t(R_{m,t}-\bar R_m)(R_{i,t}-\bar R_i)}
{\sum_t(R_{m,t}-\bar R_m)^2},\qquad
\hat\alpha_i=\bar R_i-\hat\beta_i\bar R_m.
$$

Čitatel měří společný pohyb. Jmenovatel ho přepočte na jednotku pohybu trhu. Stříška znamená odhad z dat, čárka nad písmenem průměr. Konstantu dopočítáš tak, aby přímka prošla bodem obou průměrů.

| Číslo pro ČEZ | Jak ho vysvětlit vlastními slovy |
|---|---|
| $\hat\beta=0{,}4308$ | Při výnosu trhu o 1 procentní bod vyšším připisuje model ČEZ v průměru o 0,43 bodu vyšší výnos. |
| $\hat\alpha=0{,}2317\,\%$ denně | Když se trh nepohne, přímka i tak předpovídá mírný růst. V odhadovacím období ČEZ rostl. Přenos stejného tempa do podzimu je předpoklad. |
| $R^2=0{,}118$ | Pohyb trhu v tomto modelu vysvětluje asi 11,8 % výběrové variability výnosu ČEZ. Zbývá velký prostor pro další vlivy. |
| $\hat\sigma=1{,}223\,\%$ | Typická velikost kolísání kolem přímky, měřená směrodatnou odchylkou reziduí. Odhad bere v úvahu dva odhadnuté koeficienty. |

**Proč zrovna STOXX?** V PX mají sledované firmy velkou váhu. Když ČEZ stáhne dolů i index, část jeho vlastního poklesu by se objevila v předpovědi obvyklého výnosu. Široký evropský index tento problém omezuje. Hůř ovšem zachycuje čistě české šoky. Zdrojem je Investing.com, protože v řadě Yahoo pro STOXX chyběl mimo jiné 1. 8. 2022. Akcie používají dividendově upravené ceny v Kč, hlavní benchmark je evropský cenový index v EUR. Dopad výběru trhu a měny proto zkoumáš zvlášť.

**Jak souvisí model s CAPM?** Společným prvkem je citlivost na trh. Zde empiricky odhaduješ přímku z denních výnosů s volnou konstantou. CAPM formuluje rovnovážný vztah pro očekávané výnosy nad bezrizikovou sazbou. Kladná konstanta v této práci sama nedokládá trvalou nadvýkonnost ani schopnost investora překonávat trh.

**Co musíš předpokládat?** Pro smysluplnou předpověď potřebuješ, aby byl běžný vztah k trhu přenositelný do okna události a aby při daném tržním výnosu běžná chyba neměla systematicky kladnou či zápornou střední hodnotu. Pokud v krizovém období firma začne reagovat na zcela jiný faktor, může se jeho vliv objevit v AR. Změna modelu volatility tento problém ve střední hodnotě sama neodstraní.

[Odhad v R](R/funkce.R#L20) · [Koeficienty v plné přesnosti](output/tables/trzni_model_odhad.csv) · [MacKinlay (1997), oddíly 4 a 5](https://www.bu.edu/econ/files/2011/01/MacKinlay-1996-Event-Studies-in-Economics-and-Finance.pdf#page=7)

## Červnový propad ČEZ krok za krokem

V odhadovacím okně říkáš odchylkám od proložené přímky **rezidua**. Když už odhadnutou přímku použiješ na nový den mimo vzorek, odchylka je **chyba predikce**. V okně události jí říkáš AR. Očekávaný výnos tu podmiňuješ skutečným tržním výnosem daného dne. Předchozí večer bys ještě přesný výnos STOXX neznal.

$$
AR_t=R_t-(\hat\alpha+\hat\beta R_{m,t}),\qquad CAR[a,b]=\sum_{t=a}^{b}AR_t.
$$

### Spočítej si pondělí 27. června

| Krok | Dosazení | Výsledek |
|---|---|---:|
| 1. Skutečná změna ceny | $1\,045/1\,173-1$ | −10,91 % |
| 2. Logaritmický výnos akcie | $\ln(1\,045/1\,173)$ | −11,5548 % |
| 3. Logaritmický výnos STOXX | Z denních dat | +0,5217 % |
| 4. Obvyklý výnos podle OLS | $0{,}2317+0{,}4308\times0{,}5217$ v procentech | +0,4565 % |
| 5. O kolik se ČEZ odchýlil | $-11{,}5548-0{,}4565$ v procentech | **−12,01 %** |
| 6. Relativní změna vůči modelové ceně | $\exp(-0{,}120112)-1$ | −11,32 % |

Počítej z plné přesnosti a zaokrouhli až výsledek. Abnormální výnos vychází zápornější než skutečný logaritmický výnos, protože model při růstu STOXX očekával kladný výnos. V úterý činilo AR +3,9621 %, takže **CAR [0,+1] = −8,05 %**. Jednodenní a dvoudenní výsledek sdílejí pondělní pohyb.

**Jak to uvidíš v grafu.** Křivka v grafu 1 začíná kumulovat už v −5. U ČEZ je na E0a v bodě 0 přibližně −14,53 %. Pro získání pondělního AR odečti výšku v −1. Pro CAR [0,+1] odečti výšku v −1 od výšky v +1. [Graf 1](output/figures/final_graf1_car.pdf) · [Denní řádky](output/tables/ar_udalosti.csv)

### Proč se v korunách objevují dva různé poklesy

- **Skutečná změna kapitalizace** je $(1\,045-1\,173)\times537\,989\,759$, tedy **−68,9 mld. Kč**. Vychází z neupravených cen a počtu vydaných akcií.
- **Modelová cena** po pondělním pohybu trhu je $1\,173\times\exp(0{,}004565)\approx1\,178{,}37$ Kč. Skutečná cena byla asi o 133,37 Kč nižší. Po vynásobení počtem akcií vyjde **abnormální změna −71,7 mld. Kč**.

Pro celé okno je to stejný postup. Označ počáteční kapitalizaci $MV_{-1}$ a součet obvyklých logaritmických výnosů $\widehat R_W$. Pak modelová hodnota na konci je $MV_{-1}\exp(\widehat R_W)$. Vynásob ji výrazem $\exp(CAR)-1$. Tím získáš rozdíl skutečné a modelové hodnoty. U vybraných oken kód kontroluje, že přepočtu nepřekáží ex-dividend den.

Částka závisí na odhadu modelového vývoje. Porovnávat ji přímo se zaplacenou daní by vyžadovalo znát, co už investoři čekali, kolik let bude opatření platit a co dalšího cenu změnilo. U bank se v korunách sčítají změny obou kapitalizací. V procentech pracuješ s denními váhami 50/50. Proto může v E1 [0,+1] vyjít součet abnormálních změn kapitalizací **+1,9 mld. Kč** a CAR portfolia **−0,07 %**. [Výpočet v 06a](R/06a_doplnky.R#L22) · [Tabulka v Kč](output/tables/ekonomicka_velikost.csv)

## Jak velký pohyb je neobvyklý

### Co znamená testovat jediný den

Představ si stejný tržní výnos v mnoha hypotetických dnech bez mimořádného vlivu dané události. V každém dni by měla firma vlastní zprávy a běžný náhodný pohyb. Z těchto pohybů by vzniklo **rozdělení výsledků za platnosti nulové hypotézy**. V práci ho několika způsoby odhaduješ.

- **Nulová hypotéza** $H_0$ říká, že dodatečný systematický efekt v okně je nulový. I pak můžeš pozorovat velký záporný výnos.
- **Oboustranná alternativa** připouští efekt v obou směrech. Po testu se zvlášť díváš, zda znaménko odpovídá ekonomické hypotéze. Označení H1 v práci patří první ekonomické hypotéze, proto pro statistickou alternativu používej třeba $H_A$.
- **p-hodnota** měří, jak často by test za platnosti $H_0$ a předpokladů modelu dal stejně extrémní nebo extrémnější statistiku. Hodnota 0,103 tedy popisuje přibližně 10,3 % takových modelových případů. Pravděpodobnost pravdivosti $H_0$ z ní nevyčteš.
- **Hladina významnosti** 5 % je hranice pro rozhodování. Při správně nastaveném jednotlivém testu omezuje četnost falešných zamítnutí pravdivé nulové hypotézy v opakovaných výběrech. V rodině testů ji používáš až s příslušnou korekcí.

Jak můžeš testovat jedno pondělí? Z jednoho pozorování se o běžném rozptylu téměř nic nedozvíš. Odhadneš ho z minulých 250 seancí. Přesvědčivost testu tak stojí na tom, zda je minulost dobrým měřítkem pro vybraný den.

### Proč ve jmenovateli není jen historická volatilita

**Rozptyl** měří průměrnou čtvercovou odchylku od střední hodnoty. Jeho odmocnina, **směrodatná odchylka**, se vrací k původním jednotkám. Když se denní volatilita zvedne z 1 % na 2 %, rozptyl se zvětší čtyřikrát. Proto ve vzorcích sčítáš příspěvky k rozptylu a odmocňuješ až na konci.

Směrodatná odchylka reziduí $\hat\sigma$ odhaduje kolísání okolo přímky. Směrodatná chyba predikce $SE$ zahrnuje i to, že jsme přímku odhadli z omezeného vzorku. Čím dál je dnešní trh od svého historického průměru, tím víc záleží na tom, jak přesně známe sklon přímky.

Označ $L=250$ počet pozorování pro odhad, $W$ testované okno, $N$ počet jeho dní a $S_{xx}=\sum_{\text{odhad}}(R_{m,t}-\bar R_m)^2$. Klasický tržní model používá

$$
SE(CAR)^2=\hat\sigma^2
\left[
N+\frac{N^2}{L}+
\frac{\left(\sum_{t\in W}(R_{m,t}-\bar R_m)\right)^2}{S_{xx}}
\right].
$$

| Člen v závorce | Odkud pochází |
|---|---|
| $N$ | Součet rozptylů nových denních šoků. V klasickém modelu mají stejný rozptyl a jsou vzájemně nezávislé. |
| $N^2/L$ | Nejistota výšky přímky při průměrném tržním výnosu. Stejná chyba se přičte každý den. |
| Poslední zlomek | Nejistota sklonu. Rozhoduje součet odchylek trhu od průměru, který se umocní až po sečtení. |

**Proč druhá mocnina?** Představ si, že model obvyklý výnos každý den přecení o tentýž náhodný kousek $d$. Ve dvou dnech je chyba $2d$ a její rozptyl $4\,\mathrm{Var}(d)$. Proto nelze jen sečíst dva samostatné rozptyly predikce. U sklonu se naopak mohou chyby částečně vyrušit, když je trh první den nad průměrem a druhý den o stejnou část pod ním.

Pro jednodenní výsledek dosadíš $N=1$. Klasická statistika $t=CAR/SE(CAR)$ má při nulovém efektu, správné stabilní přímce a nezávislých normálních chybách se stejným rozptylem Studentovo rozdělení s $250-2=248$ stupni volnosti. Dva stupně připadly na odhad konstanty a sklonu. V R získáš oboustranné p jako `2 * pt(-abs(t_stat), df = 248)`.

| ČEZ | CAR podle OLS | SE | t | p před korekcí |
|---|---:|---:|---:|---:|
| E0a [0] | −12,01 % | 1,226 % | −9,80 | < 0,001 |
| E0a [0,+1] | −8,05 % | 1,737 % | −4,63 | < 0,001 |
| E1 [0] | −6,08 % | 1,228 % | −4,95 | < 0,001 |

Zkus porovnat jmenovatele prvního a třetího řádku. Jsou téměř stejné, ačkoli červen a říjen mohly být velmi odlišné. Drobné rozdíly pocházejí z polohy tržního výnosu vůči průměru. **Klasický test přenáší stejný odhad běžné volatility do obou měsíců.** [Odvození v 05](R/05_testy.R#L63) · [Výsledky](output/tables/testy_car.csv) · [MacKinlay (1997), rovnice 8 a navazující diskuse](https://www.bu.edu/econ/files/2011/01/MacKinlay-1996-Event-Studies-in-Economics-and-Finance.pdf#page=9)

## Co zjišťuji z reziduí

Vezmi 250 historických reziduí. Ptej se postupně, zda lze předvídat **jejich směr**, zda lze předvídat **jejich velikost** a jak často nastávají **extrémy**. První dvě otázky mohou mít úplně jiné odpovědi. V sérii +5 %, −6 %, −4 %, +7 % se znaménka mění, přitom všechny čtyři dny jsou neklidné.

### Nejdřív vlastnosti časové řady

U **stacionární řady** v běžném slabém smyslu jsou střední hodnota a rozptyl v čase stabilní a kovariance závisí na vzdálenosti pozorování. Úroveň ceny si může dlouho pamatovat minulý šok, zatímco denní změny mohou dál kolísat kolem podobné hodnoty. Regrese dvou nezávislých trendujících cen by mohla ukazovat zdánlivou souvislost.

**Rozšířený Dickeyův–Fullerův test (ADF)** zkoumá jednotkový kořen. V jednoduchém příkladu $y_t=y_{t-1}+e_t$ se do dnešní úrovně přenese celý včerejší šok. V pomocné regresi změny $y$ na zpožděnou úroveň odpovídá jednotkovému kořeni nulový koeficient u této úrovně. Další zpožděné změny zachycují krátkodobou závislost. Projekt používá konstantu, trend a šest zpoždění. ADF má vlastní kritické hodnoty.

U ČEZ má test logaritmu ceny p = 0,208. Jednotkový kořen nezamítáš. U výnosu je p ≤ 0,010 a zamítáš ho ve prospěch stacionarity kolem deterministické složky. To je v souladu s logaritmickou cenou integrovanou řádu jedna, značenou $I(1)$, jejíž první diference je stacionární. Hranice 0,010 souvisí s tabulkou používanou funkcí `adf.test()`. Z ADF nelze odvodit nezávislost výnosů ani stálou volatilitu den po dni.

### Potom chyby tržního modelu

Čti každý řádek jako otázku o historickém modelu. Hranice pro orientační diagnostiku je 0,05. Tyto p-hodnoty vypovídají o vlastnostech časové řady ještě před hlavními událostmi.

| Test a nulová hypotéza | Jakou odchylku hledá | ČEZ | Co z toho plyne |
|---|---|---:|---|
| Durbinův–Watsonův. Autokorelace prvního řádu je nulová. | Mají sousední rezidua tendenci držet nebo střídat znaménko? Statistika kolem 2 odpovídá malé korelaci. | 0,270 | U ČEZ první řád neprokazuješ. U LS je p = 0,004, proto prověřuješ AR(1). |
| Ljungův–Boxův. Autokorelace na zpožděních 1 až 10 jsou společně nulové. | Pomáhá některé z posledních deseti reziduí popsat dnešní? | 0,426 | U ČEZ společnou závislost neprokazuješ. U LS vychází 0,197. Společný test může mít menší sílu pro jediné konkrétní zpoždění. |
| Breuschův–Paganův, studentizovaná verze. Rozptyl je konstantní. | Mění se velikost čtverců reziduí s tržním výnosem? | 0,023 | Model se stejnou přesností pro všechny tržní pohyby je sporný. |
| Whiteův. Rozptyl je konstantní. | Pomocná regrese navíc obsahuje druhou mocninu trhu. Velký růst i pokles mohou být spojené s větší chybou. | 0,034 | I širší specifikace ukazuje heteroskedasticitu. |
| ARCH LM. Pět koeficientů u minulých čtverců chyb je společně nulových. | Přicházejí velké šoky ve skupinách? | < 0,001 | Velikost nedávných šoků pomáhá předvídat rozptyl. To přímo motivuje GARCH. |
| Jarqueův–Berův. Rezidua mají normální rozdělení. | Odchyluje se šikmost od nuly nebo špičatost od tří? | < 0,001 | Normální aproximace extrémů může selhávat. Ověřuješ empirické kvantily a Studentovy inovace. |

**Proč se testy nedublují?** Breusch–Pagan a White se dívají na vztah k trhu, ARCH LM hledá závislost na minulých šocích. U Monety vychází postupně 0,042, 0,062 a 0,716. Každý test míří na jinou formu proměnlivosti. Ani zamítnutí normality samo neurčuje správné náhradní rozdělení.

**Co se stane s OLS?** Při správné střední hodnotě a příslušné exogenitě může odhad přímky pořád dávat smysl. Potíž je s obvyklým výpočtem nejistoty a s pravděpodobnostmi v krajích rozdělení. I s 250 dny pro odhad testuješ často jediný nový šok. Velký historický vzorek sám nezajistí, že se tento šok bude chovat normálně.

[Diagnostika v 03](R/03_model_diag.R#L74) · [Všechny nulové hypotézy a výsledky](output/tables/diagnostika_trzni_model.csv) · [Přehled podle firem](output/tables/final_priloha_diagnostika.csv)

## S čím mohu pohyb porovnat

### SQ test využívá pořadí výsledku v historii

Pokud nechceš předem předepisovat tvar rozdělení, můžeš se zeptat, kolikrát se v minulosti objevila aspoň tak záporná odchylka. Pro jednodenní AR je referencí 250 reziduí. Pro dvoudenní CAR vezmeš dvojice po sobě jdoucích reziduí, tedy 1+2, 2+3 až 249+250. Dostaneš 249 součtů. U referenční řady s mezerami se sčítají jen skutečně navazující seance PSE.

Označ pozorovaný výsledek $c$, počet historických hodnot $n$ a jejich jednotlivé hodnoty $x_j$. Implementace připočte samotnou událost do každého chvostu.

$$
p_L=\frac{1+\#\{j:x_j\le c\}}{n+1},\qquad
p_U=\frac{1+\#\{j:x_j\ge c\}}{n+1},\qquad
p_{SQ}=\min(1,2\min(p_L,p_U)).
$$

U ČEZ byly **E0a [0] i E1 [0]** pod všemi 250 rezidui. Obě p-hodnoty jsou $2/251=0{,}00797$. SQ umí říct, že obě pozorování leží úplně na kraji. Kolik procentních bodů je dělí od historického minima, se do pořadí už nepromítne.

- Na 5% hladině je u 250 hodnot dolní mez šestá nejmenší hodnota. Pod ní zbývá nejvýše pět stejně nízkých či nižších pozorování a $2(5+1)/251<0{,}05$. Při rovnosti s šestou hodnotou už vychází nejméně $2(6+1)/251>0{,}05$. Proto kód používá přímé pořadí a ostrou hranici.
- Minimum 0,00797 je větší než první hranice Holmovy korekce pro 40 testů, tedy 0,00125. SQ má v H1 úlohu **doplňkové kontroly bez korekce**. Jeho souhlas s klasickým testem vychází ze stejných dat.
- SQ potřebuje srovnatelnou historii. Pokud se na podzim typická volatilita zdvojnásobila, může být i extrém z pohledu jara celkem běžný. Překrývající se dvoudenní součty navíc sdílejí pozorování. Empirická kalibrace je přibližná.

**Proč nezdůrazňovat další pořadový test?** Corradův přístup s Wilcoxonovou kalibrací v 05 hodnotí pořadí jednotlivých dnů. U jedné seance bez shod vyjde totéž jako SQ. U E0a [0,+1] se velmi nízké a velmi vysoké pořadí téměř vyruší a pořadový test dává p = 0,996. SQ hodnotí jejich součet −8,05 % a dává 0,008. Každý z nich uchovává jinou informaci.

[Gelbach, Helland a Klick (2013)](https://www.law.upenn.edu/live/files/8895-15aler495pdf) · [Přesná pravidla v projektu](R/funkce.R#L112) · [Pořadový test v 05](R/05_testy.R#L121)

### Jak se projeví výměna odhadu volatility

Ponech obvyklý výnos podle OLS a změň odhad běžné velikosti chyby. Získáš přímou kontrolu toho, kolik významnosti pochází ze zvoleného srovnávacího období.

| ČEZ, E1 [0] | Odkud pochází odhad volatility | Denní volatilita | p před korekcí | p po Holmovi v H1 |
|---|---|---:|---:|---:|
| Klasický t-test | 250 dní do dubna 2022 | 1,22 % | 0,00000135 | 0,000050 |
| `p_t_vol`, ex post | 69 dnů od června do prosince mimo sledovaná okna | 1,99 % | 0,00334 | 0,124 |
| `p_t_vol_ex_ante` | 48 takových dnů do 29. 9. | 2,26 % | 0,01015 | 0,365 |
| GARCH-t | Stav aktualizovaný včetně závěru 6. 10. | 3,90 % | 0,10287 | 1,000 |

První tři řádky používají stejné AR −6,08 %. V posledním řádku model znovu odhaduje i přímku, takže má vlastní AR −6,06 %. Denní volatilita v tabulce ještě nezahrnuje příspěvek z nejistoty odhadu přímky.

**Proč ex ante končí už 29. září?** Skript 05 vyřadí celá okna [−5,+5] všech sledovaných událostí a u ex ante použije pouze data před $t=0$. Do 6. října tak nepostoupí. U GARCH je účelem naopak průběžně sledovat poslední dostupné šoky. Oba výpočty používají minulost, každý jiným způsobem.

Ex post zahrnuje i budoucí dny a popisuje citlivost na volatilitu z celého období. U obou variant s výběrovou směrodatnou odchylkou AR je t-test přibližný. Kód používá počet vybraných dnů minus jeden jako stupně volnosti. U E0a zbývá pro ex ante jen 13 dní, pod pracovní hranicí 20. SQ na těchto 13 dnech by měl nejmenší možné p rovné $2/14=0{,}143$. Zde by ani libovolně prudký pokles nedokázal překonat 5% hranici.

[Odhad ex ante po událostech](output/tables/testy_volatilita_ex_ante.csv) · [Výpočet v 05](R/05_testy.R#L146) · [Srovnání v plné přesnosti](output/tables/zavery_hypotez.csv)

## Jak se mění volatilita

### Odděl směr od velikosti chyby

Zkus předpovědět, co se stane po velkém kladném šoku. Cena může druhý den růst nebo klesat. Současně může být rozumné očekávat větší pohyb než po několika klidných dnech. V modelu proto zvlášť popisuješ předvídatelnou část výnosu a zvlášť kolísání kolem ní.

$$
\begin{aligned}
R_t &= \alpha+\beta R_{m,t}+u_t,\\
u_t &= \rho u_{t-1}+\varepsilon_t,\\
\varepsilon_t &= \sqrt{h_t}\,z_t,\\
h_t &= \omega+a\varepsilon_{t-1}^2+b h_{t-1}.
\end{aligned}
$$

Čti rovnice shora dolů. Odečtením přímky dostaneš $u_t$. U rozdílové řady LS odečteš ještě předvídatelné pokračování poslední odchylky. Zbytek $\varepsilon_t$ je nový šok, **inovace**. Vydělením její předpokládanou směrodatnou odchylkou $\sqrt{h_t}$ získáš standardizovaný šok $z_t$. Poslední rovnice říká, odkud se dnešní podmíněný rozptyl $h_t$ vzal.

| Symbol | Význam | Odhad pro ČEZ |
|---|---|---:|
| $\omega$ | Základ přidávaný do rozptylu při každé aktualizaci | 0,00003046 |
| $a$ | Váha včerejšího šoku umocněného na druhou | 0,3953 |
| $b$ | Váha včerejšího odhadu rozptylu | 0,4493 |
| $a+b$ | Jak dlouho v očekávání přetrvává odchylka rozptylu od dlouhodobé úrovně | 0,8446 |
| $\nu$ | Stupně volnosti Studentova rozdělení inovací | 5,30 |

Čísla (1,1) označují jedno zpoždění čtverce inovace a jedno zpoždění rozptylu. Čtverec dává stejně velkému růstu a propadu stejný vliv na příští volatilitu. Za podmínek tohoto modelu s $a+b<1$ je dlouhodobá směrodatná odchylka inovací $\sqrt{\omega/(1-a-b)}$. U ČEZ je asi 1,40 %. Předpověď na určitý den se od ní může značně lišit.

**Jak spolu souvisejí stacionarita a změny volatility?** Dlouhodobá variabilita může být stabilní, zatímco odhad variability zítřka závisí na dnešních informacích. Rozlišuješ nepodmíněný rozptyl celé řady a rozptyl podmíněný historií. Proto si výsledky ADF a ARCH LM vzájemně neodporují.

### Tři výrazy, které se snadno zamění

1. **AR v event study** znamená abnormální výnos. **AR(1)** znamená autoregresi prvního řádu. V hlavní variantě má $\rho$ volný pouze LS. Při včerejší odchylce +5 % a $\rho=0{,}103$ by model do dneška přenesl asi +0,52 bodu. U ostatních řad je $\rho=0$. Odhad 0,103 má v GARCH-t p = 0,107. Zařazení motivovala autokorelace původních reziduí LS.
2. **t-test OLS** používá 248 stupňů volnosti, protože odhaduješ rozptyl z konečného vzorku. **Studentovo rozdělení v GARCH-t** popisuje tvar samotných šoků. Jeho $\nu$ odhaduješ z dat. Menší $\nu$ umožňuje těžší chvosty. Při stejné směrodatné odchylce nemusí p stoupnout pro každou velikost pohybu.
3. **$\alpha$ v přímce** je konstanta. **Hladina $\alpha$** je zvolená hranice 0,05. Výstup `alpha1` balíčku `rugarch` označuje ještě třetí veličinu, váhu $a$ u minulého šoku. Obdobně `beta1` znamená $b$ v rovnici rozptylu, zatímco tržní koeficient je `mxreg1`.

### Jak se parametry dostanou do modelu

**Maximální věrohodnost** vybírá parametry, pro které model připisuje pozorované posloupnosti nejvyšší společnou hustotu. Při příliš malé předpovězené volatilitě jsou velké realizované pohyby krajně překvapivé. Při příliš vysoké volatilitě zase model rozptýlí pravděpodobnost příliš široce i v klidných dnech. Optimalizace hledá kompromis pro všechny dny. Proto se mohou oproti OLS změnit i koeficienty přímky. U ČEZ vychází denní konstanta 0,149 % a sklon 0,382.

- **Čtyři starty** snižují riziko, že optimalizace skončí u horšího lokálního maxima. Bereš nejvyšší dosaženou věrohodnost z konvergujících odhadů. U ČEZ se všechna čtyři řešení prakticky shodla, u KB, Monety a portfolia bank došla do nejlepšího řešení dvě.
- **BIC** odměňuje větší věrohodnost a penalizuje počet parametrů. Při porovnání modelů na stejných pozorováních preferuješ menší hodnotu. Studentova varianta měla nižší BIC u šesti z osmi řad v odhadovacím okně. U tří bankovních řad vyšlo $b$ prakticky nulové. Jednodušší ARCH(1) dává velmi blízké výsledky. U Monety navíc původní ARCH LM nezamítl, takže důvod pro složitější dynamiku je slabší.
- **Kontrola po odhadu.** Pokud model zachytil předvídatelnou dynamiku, v $z_t$ a $z_t^2$ by mělo zbývat málo autokorelace. U ČEZ vychází Ljungův–Boxův test s deseti zpožděními p = 0,181 a 0,950. Vysoké p ponechává prostor pro jiné problémy, třeba chybně zachycené krajní hodnoty.

[Odhad a filtrace v 06](R/06_robustnost.R#L140) · [Parametry a diagnostika](output/tables/robustnost_garch_odhad.csv) · [Kontrola ARCH(1)](output/tables/robustnost_arch1.csv) · [Bollerslev (1986)](https://scholars.duke.edu/publication/651658) · [Studentovy inovace (1987)](https://doi.org/10.2307/1925546)

## Říjnová předpověď krok za krokem

Ve středu 5. října večer máš z předchozího vývoje předpověď čtvrtečního rozptylu $h_{\text{čt}}=0{,}00060547$. Jeho odmocnina je **2,46 %**. Ve čtvrtek se ČEZ po očištění o trh podle přímky GARCH odchýlí o **+5,55 %**. Nyní můžeš pro pátek porovnat dvě předpovědi.

**Když znáš čtvrteční výsledek**, do rovnice pro pátek vložíš skutečný čtvrteční šok. Ve výpočtu používej desetinné výnosy.

$$
h_{\text{pá}}=0{,}00003046+0{,}3953(0{,}05551)^2
+0{,}4493(0{,}00060547)\approx0{,}001521.
$$

Odmocnina dává **3,90 %**. I kdyby měl čtvrteční šok opačné znaménko, druhá mocnina by dala stejnou předpověď.

**Když se zastavíš ve středu**, velikost čtvrtečního šoku ještě neznáš. Pro výpočet očekávaného pátečního rozptylu použiješ fakt, že očekávaná hodnota čtverce čtvrteční inovace je právě čtvrteční rozptyl. Dostaneš

$$
E_{\text{st}}(h_{\text{pá}})=0{,}00003046+
(0{,}3953+0{,}4493)\,0{,}00060547\approx0{,}000542.
$$

Odmocnina dává **2,33 %**. Při výpočtu p je důležité, že z pohledu středy má čtvrtek stále mnoho možných průběhů. Proto kód u této varianty simuluje i jednodenní páteční výsledek.

### Dvě různé otázky a jedna kontrola

| Co měřím u ČEZ | Okno | Poslední známý závěr pro volatilitu | OLS | GARCH-t | p GARCH-t bez korekce |
|---|---|---|---:|---:|---:|
| Dodatečná reakce po večerním oznámení | [0] | čtvrtek 6. 10. | −6,08 % | −6,06 % | 0,103 |
| Reakce od čtvrteční předběžné zprávy do pátku | [−1,0] | středa 5. 10. | −0,58 % | −0,51 % | 0,842 |
| Citlivost samotného pátku na starší informace | [0] | středa 5. 10. | −6,08 % | −6,06 % | 0,022 |

Při přechodu z prvního na druhý řádek **měníš i to, které výnosy sčítáš**. Porovnáním prvního a třetího řádku izoluješ vliv změny informační sady na test stejného pátku u ČEZ. Hodnota 0,022 patří dodatečné variantě bez Holmovy korekce. Pro první řádek v hlavní rodině H1 je p po korekci 1,000.

Na [grafu rozkladu E1](output/figures/final_graf4_rozklad_e1.pdf) uvidíš OLS. Čtvrtečních +5,50 % a pátečních −6,08 % se skoro vyrovná. Pondělí přidává −4,62 %, takže třídenní CAR je −5,20 %. Pro pondělí 10. 10. nemáš doloženou novou zprávu o dani. Do výsledku okna pohyb zahrneš, jeho příčinu ponecháš otevřenou. [Podklady pro všechny varianty E1](output/tables/robustnost_e1_dve_otazky.csv)

![Abnormální výnosy ČEZ a bank po jednotlivých dnech a v součtu od 6. do 10. října](output/figures/final_graf4_rozklad_e1.png)

**Zkus přečíst graf.** Zakryj pravý sloupec a sečti první dva sloupce pro ČEZ a potom pro LS. U LS dostaneš přibližně −0,45 bodu. Odkrytý třídenní výsledek −4,26 bodu proto z velké části vysvětluje pondělní rozdíl −3,81 bodu. V pravém sloupci porovnej i KB a Monetu s jejich portfoliem. Zaokrouhlení jednotlivých dnů může v součtu způsobit rozdíl jedné setiny.

### Proč je někdy p ze vzorce a jindy ze simulace

Pro předpověď jediného následujícího dne už znáš $h_{T+1}$. Obyčejná Studentova veličina $T_\nu$ má při $\nu>2$ rozptyl $\nu/(\nu-2)$. Aby $\sqrt h$ skutečně znamenalo směrodatnou odchylku, používáš

$$
z=T_\nu\sqrt{(\nu-2)/\nu}.
$$

Při výpočtu p v R provedeš opačný převod. Pro pátek vyjde $-0{,}060597/0{,}039012=-1{,}553$. Po přepočtu na běžnou Studentovu škálu s $\nu=5{,}297$ získáš oboustranné p **0,1029**. Číslo 0,039012 je SE včetně příspěvku nejistoty přímky. Samotná předpověď volatility činí 0,038994.

Pro **[0,+1] z pohledu čtvrtečního závěru** ještě neznáš páteční šok, který určí pondělní rozptyl. Představ si dvě možné cesty. Na první je pátek klidný a pondělí začíná s relativně nízkou předpovědí volatility. Na druhé přijde prudký páteční pohyb a pondělní rozdělení se rozšíří. Kdybys do všech cest dosadil skutečný páteční pohyb, podmínil bys test části okna výsledkem, který právě testuješ.

**Simulace v 06** postupuje takto.

1. Začni stavem volatility známým před oknem. Pro jednu cestu vylosuj standardizovaný šok a vynásob ho předpovězenou směrodatnou odchylkou.
2. Pomocí vylosovaného šoku aktualizuj rozptyl pro další seanci. U LS přenes i předvídatelnou část minulé odchylky přes $\rho$.
3. Sečti odchylky za dny testovaného okna. Při starší informační sadě simuluj i mezilehlé seance, které ovlivňují další vývoj, do součtu však patří jen vybrané dny.
4. Přidej aproximaci nejistoty přímky. Zopakuj celý postup pro 500 000 cest. Při $k$ cestách, kde absolutní hodnota simulovaného CAR dosáhla alespoň pozorované hodnoty, vyjde $p=(k+1)/500\,001$.

U ČEZ E1 [0,+1] vychází CAR GARCH-t −10,62 %, SE 5,33 % a simulované p **0,05095** před korekcí. Poměr je přibližně −1,99. Pouhé srovnání s hranicí ±1,96 by vedlo k jinému závěru. V [grafu 2](output/figures/final_graf2_volatilita.pdf) proto čti úsečky jako orientační rozpětí odhadu ±1,96 SE. Výplň bodu vychází z příslušného testu po Holmovi.

**Která nejistota zbývá?** Náhodnost simulace dává u tohoto p chybu Monte Carlo zhruba 0,00031. Pevný seed 20221007 umožňuje výpočet opakovat. Nejistotu odhadu $\alpha,\beta$ kód aproximuje z kovarianční matice OLS. V simulaci ji přidá jako normální šum, v jednodenním vzorci zvětší rozptyl. Parametry volatility, tvaru rozdělení a autoregrese drží pevné. Další simulované cesty zpřesňují výpočet p za daných parametrů. K zachycení nejistoty parametrů bys je musel také opakovaně odhadovat.

[Simulace a výpočet p](R/06_robustnost.R#L194) · [Řádky včetně SE a chyby Monte Carlo](output/tables/robustnost_garch_testy.csv) · [Kontrola jednodenní simulace](output/tables/robustnost_garch_kontrola_simulace.csv)

![Porovnání CAR ČEZ a přesnosti odhadů při čtyřech způsobech modelování volatility](output/figures/final_graf2_volatilita.png)

**Vrať se k úvodní otázce.** Ve sloupci E1 nahoře sleduj body OLS a GARCH-t. Vodorovná poloha je téměř stejná, délka úseček se výrazně liší. Podívej se i na E0b. Úsečka u GARCH-t končí vlevo od nuly, ale bod je prázdný. Před korekcí vychází p = 0,007 a po ní 0,275. Křížek u E0a upozorňuje na pouhých 13 dní pro odhad ex ante.

## Jak porovnám firmy a události

### Proč se stejný AR dá získat regresí

Přidej k historickým datům jeden nový den a proměnnou $D_t$, která má v něm hodnotu 1 a jinde 0.

$$
R_t=\alpha+\beta R_{m,t}+\gamma D_t+e_t.
$$

Přímka předpovídá 27. června +0,4565 %, skutečnost je −11,5548 %. Koeficient $\hat\gamma$ může přesně dorovnat mezeru −12,0112 %. Jeho změna neovlivní žádný jiný den, protože tam je $D_t=0$. Při nejmenších čtvercích proto tento den skončí s nulovým reziduem a o sklonu a konstantě rozhodnou původní pozorování.

V 05 přidáváš každý unikátní den ze všech oken [−5,+5] s vlastní umělou proměnnou. Každý její koeficient je denní AR. Jejich součtem získáš CAR. Stejná regrese umožňuje testovat, zda se libovolný součet nebo rozdíl koeficientů rovná nule.

**Proč zde nepoužít běžné robustní chyby HC nebo HAC?** Představ si pokus odhadnout velikost náhodného šoku v jediném speciálním dni z jeho regresního rezidua. Reziduum je konstrukcí přesně nula a páka pozorování je jedna. Běžné robustní odhady založené na reziduích mohou vynechat hlavní příspěvek k nejistotě nebo narazit na dělení nulou. Přidání zpožděných součinů v HAC chybějící informaci nenahradí. V klasické regresi proto vycházíš ze společného rozptylu odhadnutého z historie. Pro H1 a H2 navíc stavíš samostatný model podmíněného rozptylu.

**F-test** vyhodnocuje lineární omezení. Pro jedno omezení je $F=t^2$. V příkladu E0a [0] je $(-9{,}8003)^2\approx96{,}05$. Oboustranný t-test a F-test tu dávají stejnou p-hodnotu. Druhá mocnina odstranila znaménko, takže směr musíš vyčíst z koeficientu. [Regrese v 05](R/05_testy.R#L81) · [Gelbach, Helland a Klick, s. 508–509](https://www.law.upenn.edu/live/files/8895-15aler495pdf#page=14)

### H2 porovnává firmy ve stejný den

Představ si, že ČEZ vyjde významně a banky těsně nad hranicí. Dokážeš z toho odvodit, že rozdíl mezi nimi je významný? Chybí ti nejistota **rozdílu**. Pro dvě náhodné veličiny $A,B$ platí

$$
\mathrm{Var}(A-B)=\mathrm{Var}(A)+\mathrm{Var}(B)-2\,\mathrm{Cov}(A,B).
$$

Když se obě strany obvykle pohybují spolu, může být jejich rozdíl poměrně stabilní. Při opačných pohybech může být naopak velmi proměnlivý. Vytvořením LS ještě před odhadem modelu zachováš tento vztah. Společný šok se zcela odečte jen tehdy, působí-li na obě strany stejně.

**E1 [0] v OLS.** ČEZ má AR −6,08449 %, banky +0,73338 %. Rozdíl je −6,81787 procentního bodu. Když použiješ stejné dny a stejné regresory, vyjde totéž z přímého OLS odhadu pro LS, protože OLS je lineární v závislé proměnné. U GARCH-t má LS vlastní parametry a AR(1). Dostaneš −7,24 bodu. Tento údaj vezmi přímo z řady LS.

V H2 testuješ E1 a E2. E3 do plánu této rodiny nepatří. Proto je H2 věcně užší než otázka, zda byl ČEZ citlivější na celou debatu od června do listopadu. [Výsledky H2](output/tables/final_priloha_h2.csv)

### H3 porovnává stejnou firmu v různé dny

Pro ČEZ a dvoudenní okno E2 proti E1 testuješ jedinou restrikci

$$
H_0\colon (\gamma_{E2,0}+\gamma_{E2,+1})-
(\gamma_{E1,0}+\gamma_{E1,+1})=0.
$$

V R dáváš oběma dnům E2 váhu +1 a oběma dnům E1 váhu −1. F-test využije kovarianční matici všech příslušných koeficientů. Po korekci v rodině 16 klasických kontrastů vyjdou dva významné.

| Kontrast | Odhad a p po Holmovi | Ekonomický výklad |
|---|---|---|
| ČEZ, E2 minus E1, [0,+1] | +11,71 bodu, p < 0,001 | E2 má CAR +1,00 %, E1 −10,70 %. Zápornější byla oficiální E1. Znaménko jde proti H3. |
| Moneta, E2 minus E3, [0] | −4,27 bodu, p = 0,041 | Směr odpovídá H3. U E2 je obrat stanoviska vlády a u E3 souběh výsledků bank. Rozdíl připouští několik vysvětlení. |

Počítej rozdíly z nezaokrouhlených hodnot. Orientační změna rozptylu na ex post posune příslušná upravená p na 0,072 a 0,384. Ještě podstatnější je, že **všech 16 kontrastů sdílí tutéž E2**. V H3 tak máš jediného zástupce neoficiální zprávy, navíc s odlišným obsahem. Pro oddělení účinku samotné oficiálnosti bys potřeboval více obsahově srovnatelných zpráv. Vnitrodenní ceny by pomohly oddělit dvě fáze E2. [Konstrukce H3](R/05_testy.R#L318) · [Výsledky H3](output/tables/testy_h3.csv)

## Proč upravuji p-hodnoty

Představ si 40 nezávislých testů, u kterých jsou všechny nulové hypotézy pravdivé a každý zamítá omylem přesně v 5 % případů. Pravděpodobnost alespoň jednoho falešného nálezu by byla $1-0{,}95^{40}\approx87\,\%$. V práci se testy vzájemně překrývají, takže 87 % je ilustrace. Třeba [0] je součástí [0,+1] a výsledky bank vstupují do jejich portfolia.

**Holmova metoda** při platných vstupních p-hodnotách omezuje pravděpodobnost alespoň jednoho falešného zamítnutí v dané rodině na zvolenou hladinu i při závislých testech. V každé specifikaci vyhodnocuješ tyto rodiny samostatně.

| Rodina | Jak počet odvodíš | Počet |
|---|---|---:|
| H1 | 4 řady × E1 až E3, k tomu ČEZ × E0a a E0b a 3 bankovní řady × E0c1 a E0c2. Vše ve 2 oknech. | 40 |
| H2 | LS × 2 události × 2 okna | 4 |
| H3 | 4 řady × 2 kontrasty × 2 okna | 16 |
| Kontrolní | 3 bankovní řady × 2 letní zprávy a 2 kontrolní firmy × 7 událostí. Vše ve 2 oknech. | 40 |

**Jak to provedeš ručně.** Seřaď původní p od nejmenšího. První porovnej s $0{,}05/m$, druhé s $0{,}05/(m-1)$ a tak dále. Jakmile nějaké neprojde, skončíš. Při výpočtu upravených p násobíš po řadě čísly $m,m-1,\dots,1$, bereš průběžné maximum a výsledek omezíš shora jedničkou.

| První tři testy H1 podle GARCH-t | Původní p | Násobení | Upravené p |
|---|---:|---:|---:|
| ČEZ E0a [0] | 0,00002919 | × 40 | **0,00117** |
| ČEZ E0a [0,+1] | 0,002046 | × 39 | 0,07979 |
| ČEZ E0b [0] | 0,007224 | × 38 | 0,27452 |

U druhého řádku se rozhodování zastaví. Třetí ukazuje, proč ani původní p kolem 0,007 nestačí. K čemu je průběžné maximum? U posledních dvou výsledků H2 vyjdou součiny $2\times0{,}22926=0{,}45852$ a $1\times0{,}28031=0{,}28031$. Poslední p nesmí po úpravě klesnout pod výsledek předchozího kroku. Obě upravené hodnoty tedy vycházejí přibližně 0,459.

Upravuj vždy celou rodinu, včetně výsledků s příznakem souběhu. Ve zkrácené tabulce 2 chybí 12 srpnových kombinací H1, které do korekce vstupují. Příznak a znaménko posuzuješ až při výkladu. Holm chrání před vícenásobným testováním uvnitř určené rodiny. Pokud ze stejných dat vybíráš model, hranice oken nebo události, tento dodatečný výběr korekce nepokrývá.

[Rozpis rodin](R/00_nastaveni.R#L239) · [Holm (1979) a funkce p.adjust v R](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/p.adjust.html) · [Úplná H1](output/tables/final_priloha_h1.csv)

## Co dokáže test odhalit

### Chyba prvního a druhého druhu

Při **chybě prvního druhu** označíš za průkazný efekt, který je ve skutečnosti nulový. Při **chybě druhého druhu** přehlédneš skutečný efekt. Síla testu je pravděpodobnost, že při dané velikosti skutečného efektu nulovou hypotézu zamítneš. Přísnější hranice obvykle sníží počet falešných zamítnutí i schopnost odhalit skutečný efekt.

Představ si mnoho opakování jednodenního testu portfolia bank. Skutečný systematický vliv by vždy činil −3 %, pokaždé by se k němu přidal jiný běžný výkyv. Někdy propad zesílí, jindy jej zakryje. V OLS při tržním výnosu na historickém průměru vychází tento příklad následovně.

| Veličina | Hodnota | Jak ji číst |
|---|---:|---|
| Hranice pro jeden test bez korekce | 2,15 % | Přibližná absolutní velikost pozorovaného AR potřebná k zamítnutí |
| Hranice při prvním kroku Holma v H1 | 3,57 % | Přísnější práh při hladině 0,05/40 |
| Síla pro skutečný efekt −3 % při této hranici | 30,48 % | Přibližně 30 ze 100 takových pokusů by vedlo k zamítnutí |
| Efekt potřebný pro 80% sílu | 4,49 % | Velikost skutečného efektu, při které by se zamítalo přibližně v 80 ze 100 pokusů |

**Práh** se týká pozorovaného výsledku, **síla** pravděpodobnosti jeho překročení při určitém skutečném efektu. Výpočet v 06a používá pro OLS necentrální t-rozdělení, tedy rozdělení testové statistiky při posunu střední hodnoty. U GARCH-t posouvá standardizované Studentovo rozdělení podle předpovědi pro danou událost. U portfolia bank a E1 [0] vyjde práh prvního kroku 6,00 % a síla pro −3 % jen 0,88 %. Výpočet se vztahuje k této pevné hranici. V dalších krocích Holma se může hranice uvolnit podle ostatních výsledků. [Síla testů](output/tables/final_priloha_sila_testu.csv) · [Výpočet v 06a](R/06a_doplnky.R#L93)

### Placebo dny a kontrolní firmy zkoumají různé věci

**Stejná firma v jiné dny.** Jak často by stejný postup označil pohyb za mimořádný mimo vybrané události? Pro červen až prosinec je k dispozici 69 jednotlivých dnů mimo všechna okna [−5,+5]. U ČEZ klasický t-test zamítá bez korekce v 10 dnech ze 69 (14,5 %), GARCH-t v 5 dnech (7,2 %). Sedm klasických zamítnutí připadá na září. I tehdy přicházely zprávy o energetice. Kdybys těchto sedm pozorování po zhlédnutí výsledků vyřadil, zlepšil bys test výběrem vzorku.

- Pro porovnání s odhadem ex ante jsou potřeba dny s aspoň 20 předchozími použitelnými seancemi. Na společných **49 dnech** u ČEZ zamítá OLS v 18,4 %, SQ ve 14,3 %, ex ante ve 2,0 % a GARCH-t v 10,2 %. Nízká četnost může souviset i s nízkou silou.
- U LS a bankovního portfolia na všech 69 dnech GARCH-t zamítá v 11,6 %. Nedá se tedy tvrdit, že je dokonale kalibrovaný pro všechny řady. Binomické intervaly v [grafu 3](output/figures/final_graf3_placebo.pdf) jsou orientační kvůli možné závislosti dnů a překrývání vícedenních oken.
- V původním odhadovacím období OLS při každém placebo testu vynechává právě zkoušené dny z odhadu. U GARCH jsou parametry odhadnuté z celého období včetně těchto dnů. Pro posouzení přenositelnosti na podzim má proto větší význam část mimo odhadovací vzorek.

**Jiná firma ve stejný den.** VIG a Philip Morris ČR slouží ke kontrole šoků, které mohly zasáhnout i další tituly. U letních zpráv o energetice kontroluješ také banky. VIG zachytí část společných vlivů ve finančním sektoru, má však menší pražský obrat. U kontrolní rodiny dává OLS 3 ze 40 významných výsledků před korekcí a jeden po ní. GARCH-t dává dva před a žádný po korekci. U kontrol, kde očekáváš málo nálezů, je fér uvést obě četnosti. Samotné nezamítnutí na přísnější hranici je slabým důkazem pro nulový efekt.

[Četnosti](output/tables/final_priloha_placebo.csv) · [Stejné dny pro všechny metody](output/tables/final_priloha_placebo_stejne_dny.csv) · [Kontrolní firmy](output/tables/final_priloha_kontrolni.csv)

## Co se stane, když změním předpoklad

Při čtení citlivostní analýzy se vždy ptej, **co se ve výpočtu změnilo**. Změna benchmarku posouvá předpověď obvyklého výnosu. Změna volatility především mění přesnost, se kterou reakci posuzuješ. Při společném odhadu GARCH se mohou posunout obě veličiny.

| Pochybnost | Co jsi zkusil a co ses dozvěděl |
|---|---|
| Přenáším do podzimu mimořádný růst ČEZ? | Při nulové konstantě odhaduješ sklon znovu. AR u E0a [0] vychází −11,78 % místo −12,01 %. V jedenáctidenním okně samotná původní konstanta přidává do očekávaného výnosu asi 2,55 bodu. |
| Je odhad příliš starý? | U E0a [0] dává posledních 120 dní do stejného dubnového závěru −12,06 % a rok 2021 dává −11,95 %. Změna délky prověřuje citlivost na složení historie. Odstup od dubna do podzimu přetrvává. |
| Jak moc záleží na trhu? | PX vede u E0a [0] k −9,85 %. Pro banky používáš také evropské bankovní ETF, které může zachytit sektorový šok. V této variantě má H1 pouze 30 testů, takže se mění i Holmova korekce. |
| Nezachycuji kurz a rozdílné časy závěrů? | U ČEZ E1 [0] dává přepočet STOXX do Kč −6,14 % místo −6,08 %. Další varianta přidává kurz jako faktor. V regresi pro CAR zkoušíš i včerejší trh, protože část evropských pohybů může do Prahy dojít později. Zítřejší trh patří jen do diagnostiky Dimsonových bet. |
| Rozhoduje tvar rozdělení? | U ČEZ E0b [0] vychází s normálními inovacemi upravené p = 0,009 a se Studentovými 0,275. Obě varianty mají vlastní odhad parametrů. Průkaznost srpnového pohybu je citlivá na specifikaci. |
| Záleží na posledním známém dni? | U LS pro E1 [0] s informacemi do −6 vychází upravené p = 0,010, s informacemi do −1 vychází 0,370. První varianta vynechá celých pět seancí. U průběžného odhadu navíc znovu odhaduješ parametry volatility na dosavadních AR z OLS. |
| Dokázal bych chybu v kódu odhalit jiným postupem? | Balíček EventStudy v 06b reprodukuje bodové odhady OLS. Malý rozdíl v p mizí po doplnění chyby predikce. U jeho GARCH se liší rozdělení i použitá volatilita, takže zde ověřuješ omezenou část výpočtu. |

[Varianty ČEZ](output/tables/final_priloha_robustnost_cez.csv) · [Měna](output/tables/final_priloha_mena.csv) · [Dimson](output/tables/final_priloha_dimson.csv) · [Varianty GARCH](output/tables/final_priloha_garch_varianty.csv) · [Kontrola EventStudy](output/tables/final_priloha_eventstudy.csv)

## Jak odpovím na výzkumnou otázku

### Jak vzniklo pravidlo pro závěr

Před výpočty AR byly v [plánu z commitu 0712943](https://github.com/24tomas/event-study-windfall/blob/071294331aeec215726cf380723d28f43e312e47/CLAUDE.md) hypotézy, kombinace firem a událostí, čtyři okna a GARCH jako kontrola. Směr H2 měl původně jednostranný test. Letní pohyby byly známé z médií. Po prvních výsledcích přibylo omezení hlavních rodin na dvě krátká okna, Holmova korekce, hlavní oboustranný test H2 a rozhodující úloha GARCH-t. Dodatečný byl také výklad sekvence u E1 včetně okna [−1,0] a informací do −2.

Takto můžeš rozhodnutí vysvětlit vlastními slovy.

> Původně jsem vycházel z klasického tržního modelu. Diagnostika ukázala, že se velké chyby v čase shlukují. U ČEZ jsem navíc viděl častá zamítnutí i mimo vybraná okna. Proto při posouzení statistické průkaznosti H1 a H2 přikládám největší váhu předpovědi volatility z GARCH-t podle informací dostupných před oknem. Toto rozhodnutí jsem přijal až po prvních výsledcích. Uvádím proto také původní odhady a ukazuji, kdy volba modelu mění závěr.

V [tabulce závěrů](output/tables/zavery_hypotez.csv) najdi řadu, událost a okno. Pro H1 a H2 nejdřív řekni velikost podle `CAR_OLS` a `CAR_GARCH`. Potom ověř tři věci u stejného řádku.

1. Je `p_GARCH_holm` pod 0,05?
2. Má `CAR_GARCH` očekávané záporné znaménko?
3. Je `zkresleno` rovno `FALSE`?

Při trojím „ano“ vyjde `podporuje_hypotezu = TRUE`. Vedlejší sloupec `podporovala_OLS` vyžaduje upravené p z klasického testu pod 0,05, SQ bez korekce pod 0,05, správný směr a okno bez označeného souběhu. H3 má [vlastní tabulku kontrastů](output/tables/final_priloha_h3.csv) a klasickou kovarianční matici. Závěry jsou citlivé na předpoklady o rozptylu.

### Co bych u obhajoby skutečně řekl

- **H1 má částečnou podporu.** Ze 40 kombinací vychází v OLS po Holmovi sedm významně. Po zohlednění SQ, směru a souběhů zbývá pět. V rozhodujícím GARCH-t všem podmínkám vyhovuje ČEZ 27. června v [0]. Časová souvislost s debatou o dani je zřetelná. Z denních cen nelze určit, kolik přesně připadá na samotnou daň.
- **H2 v rozhodující specifikaci nepotvrzuji.** U E1 je první den rozdíl −6,82 bodu podle OLS a −7,24 podle GARCH-t. Upravené p je u GARCH-t 0,370, u klasického modelu pod 0,001 a u volatility ex ante 0,036. V širším okně [−1,+1] navíc výsledek portfolia −0,94 % skrývá opačné reakce KB +2,12 % a Monety −4,00 %. Tyto tři hodnoty patří k jinému oknu než jednodenní test H2.
- **H3 zůstává otevřená.** Umím popsat rozdíly mezi konkrétními událostmi. Všechna srovnání však zahrnují smíšený informační obsah E2. Samostatnou roli oficiálnosti nelze spolehlivě oddělit.

## Cvičení v R

Spouštěj čtyři bloky postupně v jedné relaci z kořene projektu. Stačí základní instalace R a soubory v repozitáři. Výpočty probíhají v paměti. Před spuštěním každého bloku si zkus výsledek předpovědět.

### 1. Obnov přímku a jednodenní test ČEZ

Co očekáváš při růstu evropského trhu o půl procenta? Zkus odhadnout obvyklý výnos ještě před spuštěním `predict()`.

```r
vynosy <- read.csv("data/clean/vynosy.csv", colClasses = c(datum = "Date"))
odhad <- tail(subset(vynosy, datum <= as.Date("2022-04-29")), 250)
den_udalosti <- subset(vynosy, datum == as.Date("2022-06-27"))
model <- lm(CEZ ~ STOXX, data = odhad)
stopifnot(nobs(model) == 250)

predikce <- predict(model, newdata = den_udalosti, se.fit = TRUE)
ar <- unname(den_udalosti$CEZ - predikce$fit)
# se.fit měří nejistotu polohy přímky. Přidám rozptyl nového šoku.
se <- unname(sqrt(predikce$se.fit^2 + sigma(model)^2))
t_stat <- ar / se
p_ols <- 2 * pt(-abs(t_stat), df = df.residual(model))
print(coef(model))
print(c(AR_pct = 100 * ar, SE_pct = 100 * se, t = t_stat, p = p_ols))
```

Čekej AR −12,0112 %, SE 1,2256 %, t přibližně −9,80. Zkus v konzoli porovnat `predikce$se.fit` a `se`. První číslo by jako jmenovatel testu extrémně přecenilo přesnost.

### 2. Získej stejnou odchylku regresí a spočítej SQ

Kolik zbude z odchylky 27. června po přidání jeho vlastní proměnné? A kde leží původní AR mezi rezidui z odhadu?

```r
vzorek <- rbind(odhad, den_udalosti)
vzorek$udalost <- as.integer(vzorek$datum == as.Date("2022-06-27"))
regrese <- lm(CEZ ~ STOXX + udalost, data = vzorek)
print(coef(summary(regrese))["udalost", ])
print(tail(residuals(regrese), 1))

historie <- residuals(model)
levy <- (1 + sum(historie <= ar)) / (length(historie) + 1)
pravy <- (1 + sum(historie >= ar)) / (length(historie) + 1)
p_sq <- min(1, 2 * min(levy, pravy))
print(c(p_SQ = p_sq, sesta_nejmensi_pct = 100 * sort(unname(historie))[6]))
stopifnot(abs(coef(regrese)[["udalost"]] - ar) < 1e-10)
```

Koeficient události je −0,120112, reziduum u tohoto dne je prakticky nula a p SQ je 0,00797. Pro další pokus porovnej s historií umělý šok −20 %. Při stejném pořadí vyjde stejné p SQ.

### 3. Zrekonstruuj páteční volatilitu a p v říjnu

Vezmi již odhadnuté parametry ČEZ. Smyčka postupuje v čase přes obchodní dny. Pro předpověď rozptylu daného dne čte vždy jen předchozí šok. Pak zkus, co by vyšlo, kdybys čtvrteční šok ještě neznal.

Ve výpočtu nejistoty přímky je $x=(1,R_m)'$ dvojice vah pro konstantu a sklon. Matice $V$ z funkce `vcov(model)` obsahuje odhadnuté rozptyly obou koeficientů a jejich kovarianci. Zápis $x'Vx$ je krátký způsob, jak spočítat $V_{11}+2R_m V_{12}+R_m^2 V_{22}$. V R znamená `t(x)` transpozici, `%*%` maticové násobení a `drop()` zde převede matici o jediném prvku na číslo.

```r
parametry <- read.csv("output/tables/robustnost_garch_odhad.csv")
g <- subset(parametry, model == "CEZ")
d <- subset(vynosy, datum >= min(odhad$datum) & datum <= as.Date("2022-10-07"))
sok <- d$CEZ - g$alfa - g$beta * d$STOXX
h <- numeric(nrow(d))
h[1] <- mean(sok[seq_len(nobs(model))]^2)
for (i in 2:nrow(d)) {
  h[i] <- g$omega + g$a * sok[i - 1]^2 + g$b * h[i - 1]
}

patek <- nrow(d)
h_ze_stredy <- g$omega + (g$a + g$b) * h[patek - 1]
x <- c(1, d$STOXX[patek])
var_primky <- drop(t(x) %*% vcov(model) %*% x)
z <- sok[patek] / sqrt(h[patek] + var_primky)
p_garch <- 2 * pt(-abs(z) * sqrt(g$nu / (g$nu - 2)), df = g$nu)
print(c(ze_stredy_pct = 100 * sqrt(h_ze_stredy),
        ze_ctvrtka_pct = 100 * sqrt(h[patek]), p = p_garch))
```

Pro pátek vyjde 2,33 % ze středy, 3,90 % ze čtvrtka a p ze čtvrtka 0,10287. Zkus si vysvětlit, proč se ve výpočtu rozptylu na pátek nikde nepoužívá `sok[patek]`, zatímco do čitatele testu patří.

### 4. Projdi celou rodinu H1 a ověř rozhodnutí

Před otevřením tabulky odhadni, na kterém řádku se Holm zastaví. Potom změň ve výběru rodinu na `"H2"`. V H2 uvidíš i smysl průběžného maxima.

```r
zavery <- read.csv("output/tables/zavery_hypotez.csv")
rodina <- subset(zavery, rodina == "H1")
rodina <- rodina[order(rodina$p_GARCH), ]
m <- nrow(rodina)
rodina$rucne <- pmin(1, cummax(rodina$p_GARCH * rev(seq_len(m))))
rodina$podpora <- with(rodina, rucne < 0.05 & CAR_GARCH < 0 & !zkresleno)
stopifnot(max(abs(rodina$rucne - p.adjust(rodina$p_GARCH, "holm"))) < 1e-10,
          max(abs(rodina$rucne - rodina$p_GARCH_holm)) < 1e-10,
          all(rodina$podpora == rodina$podporuje_hypotezu))
print(head(rodina[c("udalost", "rada", "okno", "p_GARCH", "rucne", "podpora")]))
```

V H1 má první řádek `TRUE`, v H2 nevyhoví žádný. Kdyby ses nejdříve omezil na ČEZ a až potom volal `p.adjust()`, odpovídal bys na otázku s menší rodinou.

## Zkus si to vysvětlit nahlas

Nejdřív odpověz jednou větou bez vzorců. Potom rozbal řešení a přidej konkrétní číslo z práce.

<details>
<summary>Akcie klesla o 2 %. Může mít kladný abnormální výnos?</summary>

Ano. Když model při silném propadu trhu očekával pokles o 4 %, akcie dopadla lépe. Při obou údajích v logaritmických procentech vychází AR +2 %.

</details>

<details>
<summary>Proč po 250 dnech odhadu pořád záleží na rozdělení jediného šoku?</summary>

Více historických dat zpřesňuje přímku. Nový den má stále vlastní náhodný pohyb. Při jednodenním okně nemůžeš spoléhat na to, že se extrémy zprůměrují přes mnoho nových nezávislých dnů.

</details>

<details>
<summary>Může mít výnos malou autokorelaci a přesto předvídatelnou volatilitu?</summary>

Ano. Znaménko dnešního šoku může být těžké předvídat, zatímco jeho čtverec závisí na minulých čtvercích. U ČEZ má Durbinův–Watsonův test p = 0,270 a ARCH LM p pod 0,001.

</details>

<details>
<summary>Proč se změnilo říjnové p z 0,103 na 0,022, když AR zůstalo stejné?</summary>

Podruhé odhaduji páteční riziko už ze středy. Tím vynechávám velký čtvrteční šok z pozorované historie a čtvrtek simuluji. Pořád měřím jen pátek. Pokud do výsledku zahrnu i čtvrtek, dostanu jiný CAR a p = 0,842.

</details>

<details>
<summary>Jak je možné, že u ČEZ vyšlo významných 11,71 bodu a přesto H3 nepodporuji?</summary>

Test odhalil rozdíl. Kladné znaménko E2 minus E1 ukazuje zápornější reakci na oficiální E1. H3 čekala opačné pořadí. Navíc při E2 trh dostal dvě protichůdné informace.

</details>

<details>
<summary>Co bys potřeboval k tvrzení, že u bank byla reakce zanedbatelná?</summary>

Musel bych ekonomicky zdůvodnit, jak velký pohyb ještě považuji za zanedbatelný, a přesvědčivě vyloučit větší efekty, například vhodným testem ekvivalence. V práci testuji nulový efekt a síla pro menší pohyby je omezená. Proto říkám, že se mi zápornou reakci bank nepodařilo prokázat.

</details>

### Ověř si celý postup bez nápovědy

Nakresli na papír přímku trhu a firmy, vyznač skutečný bod ČEZ 27. června a popiš svislou vzdálenost od přímky. Potom přidej dvě různě široká pásma pro klidný a neklidný den. Na stejném obrázku vysvětli, co mění odhad AR, co mění jeho průkaznost a jakou informaci musíš hledat v dobových zprávách. Nakonec si otevři [hlavní tabulku](output/tables/final_tab2_hlavni_vysledky.csv) a zkus takto vyložit libovolný řádek vlastními slovy.
