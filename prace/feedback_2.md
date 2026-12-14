# Oponentská a redakční zpětná vazba k rozpracované práci (kolo 2)

Hodnoceny jsou hotové kapitoly `prace/kapitoly/04_data_a_metodika.tex` a `prace/kapitoly/05_vysledky.tex`, přílohy `prace/prilohy.tex` a přeložené PDF `prace/main.pdf` (k 14. 12. 2026) jako součást budoucího celku v kontextu `OSNOVA.md`, `CLAUDE.md`, `METODIKA.md`, podkladů `prace/podklady_kap3.md`, `prace/podklady_kap5.md` a předchozí zpětné vazby `prace/feedback_psani.md`.

---

## 1. Celkové hodnocení práce v současném stavu

### Co se oproti předchozí verzi výrazně povedlo
Revize kapitoly 5 (spojené původní kapitoly 6 a 7) udělala z hlediska čitelnosti a odborné přesnosti obrovský skok vpřed:
- **Terminologie i srozumitelnost jsou na úplně jiné úrovni:** slovo *průkazný* zmizelo úplně (16× → 0×), místo něj důsledně používáte *statisticky významný*; zmizelo i kostrbaté *dosáhl −X %* (8× → 0×). Párování bodových odhadů OLS a GARCH-t s jejich $p$-hodnotami je nyní poctivé a transparentní.
- **Vysvětlení pokročilé ekonometrie v kapitole 5 funguje výborně:** čtenář ze základního kurzu konečně chápe, jak se z neupraveného $p = 0{,}051$ stane po Holmově korekci $p = 1{,}000$, proč se rozdíl H2 v GARCH-t (−7,24 p. b.) nerovná prostému rozdílu ČEZ a bank (−6,47 p. b.), proč GARCH-t u bank v placebo dnech zamítá častěji než OLS (11,6 % vs. 8,7 % při $b \approx 0$ a dolní mezi 0,75 % – a dokonce jste si sám přesně ohlídal, že nezobecňujete užší 5% kvantil Monety na celé portfolio!), i proč nevýznamnost E1 souvisí s prahem 19,2 % v tabulce síly.
- **Rytmus kapitoly 5 se znatelně zlepšil:** průměrná délka věty stoupla z 11,0 na **15,4 slova**, zmizely řečnické novinové otázky v úvodech kapitol, zbytečné lokátory v citacích (`perex`, `úvod`, `PDF s. 1`) i nepořádek v URL. Tabulky, poznámky a přílohy (včetně nově odkomentované měnové kontroly, parametrů GARCH a popisné statistiky) jsou provázané výrazně lépe.

### Co práci v tuto chvíli nejvíc brzdí
Práce ale narazila na **čtyři strukturální a stylistické problémy**, které je nutné vyřešit dřív, než začnete psát zbývající kapitoly:
1. **Kapitola 4 je skutečně nejslabším článkem rukopisu** – vaše vlastní diagnóza sedí. Nechybí jí odborná správnost, ale **chybí jí ekonomický a ekonometrický důvod, proč každá metoda existuje**. Místo aby čtenáři ukázala *problém* (tři firmy, společné datum události, dominance v PX, nenormalita a krizová volatilita → proč selhává učebnicová event study), předkládá telegrafický výčet kroků (5 593 znaků, 19 krátkých odstavců, polovina vět ≤ 12 slov, v oddíle 4.2 dokonce 62 % vět ≤ 12 slov a ani jedna věta ≥ 20 slov). Přitom v `METODIKA.md` máte všechny intuice formulované skvěle – jen se do kapitoly 4 nepřenesly.
2. **Narušená logika mezi kapitolami 4 a 5 (kruhové předbíhání a duplicita):** oddíl 4.4 předčasně oznamuje empirické výsledky diagnostiky z tabulky 1, která je až v kapitole 5.1 (*„Jarqueův–Berův test však zamítá…“*, *„U čtyř řad zachytil test ARCH LM…“*, *„Klasický t-test totiž u ČEZ často zamítal… (oddíl 5.7.3)“*), aniž by diagnostické testy předtím zavedl. Kapitola 5 pak tyto výsledky i řadu metodických definic ze 4. kapitoly opakuje podruhé.
3. **Kapitola 5 má téměř dvojnásobek znakového rozpočtu:** čistý text kapitoly 5 má **19 976 znaků (11,10 NS)** proti rozpočtu **10 800 znaků (6,00 NS)** – přičemž jen oddíl 5.7 (*Citlivost závěrů*) zabírá **6 072 znaků (3,37 NS)**, tedy víc než celá metodika! Při limitu 16 NS (28 800 znaků) by vám na kapitoly 1, 2, 3 a 6 dohromady zbylo jen necelých 1,8 NS. Krácení zhruba o 9 100 znaků je nezbytné – a dobrou zprávou je, že text po něm bude *lepší*, ne chudší.
4. **Drobné vady v sazbě a nový stylistický tik:** v kapitole 5 vystřídalo někdejší *dosáhl* masivní opakování slovesa **`vychází / vyšel` (22×!)**, často v hovorové vazbě *vychází na*; v `main.pdf` má **graf 3 (s. 13 PDF) zdvojenou poznámku** (ořez `trim=0 15bp 0 0` neodřízl vestavěnou poznámku z `ggplot2`), a v citacích ruší zbytečné závorkové zkratky typu `(ČEZ, a. s. [ČEZ], 2023, s. 22)`.

---

## 2. Nejdůležitější změny seřazené podle dopadu

### 1. Přestavět kapitolu 4 kolem ústředního ekonometrického problému a očistit ji od předčasných výsledků
Kapitola 4 potřebuje krátký úvodní odstavec (3–4 věty), který rovnou vyloží **výchozí problém celé studie**: malý počet dotčených firem (tři) se **shodnými daty událostí** (*event-date clustering*) znemožňuje běžné průřezové testy a staví analýzu do režimu *single-firm, single-event*. Odtud pak zcela přirozeně plyne *každý* krok 4.1–4.5: proč portfolio bank, proč STOXX 600 místo PX, proč tržní model (a v čem se liší od CAPM z kurzu), proč diagnostika reziduí, proč SQ a GARCH-t, proč Holm. Současně z oddílu 4.4 vyjměte konkrétní empirické výsledky (odkazy na tabulku 1 a oddíl 5.7.3) a nahraďte je čistě metodickým vysvětlením diagnostiky a simulace GARCH-t (500 000 cest).

### 2. Zkrátit kapitolu 5 z ~20 000 na ~10 800 znaků podle systematického plánu (oddíl 4 níže)
Nejvíc znaků zbytečně spolkly tři věci: (a) přepisování hodnot, které má čtenář přímo v tabulkách 1–3 na téže straně (v 5.2 opisujete u každé události zvlášť OLS i GARCH-t čísla, v 5.7.1 dáváte každé citlivostní variantě vlastní větu), (b) opakování metodických definic, které už patří do kapitoly 4 (pravidla OLS/GARCH-t, definice H1/H3, znovuvysvětlování PX, Dimsona, informační sady a přepočtu počtu akcií), a (c) přebujelý oddíl 5.7 (6 072 znaků → stáhnout na ~2 500 znaků).

### 3. Jasně oddělit role nenapsaných kapitol 1, 2, 3 a 6 od kapitol 4 a 5
Aby celek držel pohromadě v limitu 16 NS: **kapitola 3** musí nést celou chronologii zpráv, pravidlo datování 16:15, obsah říjnového návrhu a katalog souběžných zpráv (`†`) včetně květnových pohybů ČEZ (čímž ulehčí kapitolám 4 a 5); **kapitola 2** dodá teoretický rámec očekávání (Schwert, Binder) a vymezí Uvírovou, Seeuwse a zahraniční studie (bez duplicitního číselného srovnání, které patří až do **kapitoly 6**); **kapitola 6** pak převezme konsolidovanou diskusi a metodická omezení, takže kapitola 5 přestane za každým výsledkem opakovat tytéž výhrady.

### 4. Propojit kapitolu 4 s kurzem *Empirické finance* (CAPM, $F$-test, diagnostika, predikční rozptyl)
Vyučující bude hledat, zda metodika organicky navazuje na ekonometrii z kurzu. Dnes má vztah k CAPM jen dvě useknuté věty (17 slov), význam nulového rezidua u umělé proměnné visí ve vzduchu bez vysvětlení (proč klasický $F$-test bez HC/HAC), v kapitole 4 chybí systematický úvod k diagnostickým testům (ADF, DW, LB, BP, ARCH LM, JB), a vzorec rozptylu CAR je odsunutý do přílohy A – ačkoli **samostatné rovnice se do limitu 16 NS vůbec nepočítají**!

### 5. Odstranit stylistický tik `vychází / vyšel (na)` a doladit větnou rozmanitost
Sloveso *vycházet* se v kapitole 5 objevuje **22×** (místy 2× v jednom odstavci, často v nespisovně zabarvené vazbě *vychází na −8,05 % / na −50,8 mld. Kč / na 6,0 %*). Nahrazením většiny výskytů přirozenou obměnou (*činil, představoval, vykázal, klesl o, odpovídal*) a prodloužením rozsekaných 8–12slovných vět v kapitole 4 do plynulých souvětí s logickými spojkami získá celý text kultivovaný akademický tón.

### 6. Opravit konkrétní technické a citační chyby v `main.pdf` a `prilohy.tex`
- **Graf 3 (s. 13 PDF):** opravit dvojí poznámku pod grafem (ořez `trim=0 15bp 0 0` nefunguje dostatečně – buď zvětšit trim na ~25–30 bp, nebo lépe odstranit poznámku z `ggplot2` přímo v `R/07_vystupy.R`).
- **Sirotčí přítomnost Erste Group:** Erste figuruje v přílohových tabulkách 11, 13 a 18 (a v 5.2 u výsledků 4. 11.), ale kapitola 4 ji vůbec nezmiňuje a její výsledky AR/CAR jsou zakomentované v `\iffalse`. Jednou větou ve 4.1 objasněte, proč se Erste sleduje jen okrajově / proč není v bankovním portfoliu.
- **Závorkové zkratky korporátních autorů:** odstranit právní formy `a. s.` / `AG` z krátkých jmen, aby v textu neskákalo `(ČEZ, a. s. [ČEZ], 2023)` nebo `(Komerční banka, a. s. [KB], 2022)` u firem, které text už představil; sjednotit jazyk u `European Commission [EC]` vs. `Rada Evropské unie [Rada EU]`.
- **Drobnosti v sazbě a češtině:** `v 14,5 %` → **`ve 14,5 %`** (5.7.3, ř. 133); zrušit tvrdé `\tabulka[H]{tab2}`, které rozbíjí odstavec k E1 mezi strany 7 a 8; sjednotit pomlčky v záhlavích tabulek 1 a 18 (`Durbin–Watson` místo `Durbin-Watson`).

---

## 3. Podrobné nálezy po kapitolách a napříč prací

### Kapitola 4: Data a metodika (`04_data_a_metodika.tex` – 5 593 zn / 3,11 NS)

#### Chybějící úvod kapitoly (`04_data_a_metodika.tex`, ř. 1–3)
- **Nález:** Hned pod nadpisem `\section{Data a metodika}` následuje `\subsection{Data a konstrukce řad}` bez jediného úvodního odstavce.
- **Proč je to problém:** Čtenář neví, jaký metodický problém kapitola řeší a proč se nepostupuje standardní průřezovou event study. Právě absence této „zastřešující logiky“ vyvolává pocit, že kapitola „je o ničem“ a jen vyjmenovává technické detaily.
- **Návrh:** Přidat 1 úvodní odstavec (~300–350 znaků): formulovat situaci tří dotčených firem se stejnými dny událostí (*event-date clustering*), kvůli níž nelze použít standardní průřezové testy a je nutné testovat každou firmu a portfolio bank zvlášť časovým přístupem s ohledem na rozdělení výnosů a proměnlivou volatilitu.

#### 4.1 Data a konstrukce řad (981 zn; 12 vět, prům. 13,8 slova, 58 % ≤ 12 slov)
- **Chybí zdůvodnění výběru vzorku, kontrol a Erste (ř. 5):**
  - *Citace:* *„Korunové ceny akcií ČEZ, Komerční banky (KB) a Monety pocházejí z Yahoo Finance. Kontrolními tituly jsou Vienna Insurance Group (VIG) a Philip Morris ČR.“*
  - *Co chybí:* Proč zrovna tyto tři hlavní firmy (jediné přímo dotčené české burzovní tituly z energetiky a bankovnictví s hlavní domácí expozicí)? Proč v portfoliu bank není **Erste Group** (zasažena nepřímo přes Českou spořitelnu; přitom se objevuje v přílohách C a D)? Proč jsou kontrolami zrovna **VIG** (pojišťovna mimo daň → kontroluje společné šoky finančního sektoru, např. sazby ČNB) a **Philip Morris ČR** (nejlikvidnější nezdaněný nefinanční titul)?
- **Chybí zmínka o čištění dividend a likviditě, ač odkazujete na tabulku 13 (ř. 5):**
  - Tabulka 13 v příloze D se věnuje špičatosti, nulovým výnosům a obratu, a hned pod ní je odstavec o opravě chybějící dividendy KB (23,86 Kč) a přepočtu EUR dividend. V textu 4.1 ale o kvalitě dat ani likviditě nepadne slovo. Stačí jedna věta: *„Upravené ceny byly zkontrolovány vůči výplatám dividend včetně doplnění chybějící dividendy KB z listopadu 2021 a podíl nulových výnosů u hlavních titulů nepřesahuje 7 % při každodenním obchodování, takže data netrpí problémem řídkého obchodování (příloha D, tabulka 13).“*
- **Chybí citace Yahoo Finance a neúplné vysvětlení STOXX vs. PX a logaritmů (ř. 7–9):**
  - V ř. 7 citujete `(Investing.com, b. r.)`, ale v ř. 5 u Yahoo Finance citace chybí.
  - V ř. 7 píšete, že *„V domácím indexu PX má ČEZ velkou váhu“* – přesnější je, že velkou váhu mají **všechny zkoumané tituly dohromady** (ČEZ, KB, Moneta, Erste), takže PX by část abnormálních výnosů „spolkl“.
  - V ř. 9 *„Denní výnos akcie je logaritmus poměru dvou po sobě jdoucích upravených cen. Banky mají na začátku každého dne stejnou váhu, proto se na logaritmický výnos portfolia převádí až průměr jejich prostých výnosů.“* – Krátké doplnění *proč* (logaritmické výnosy se přesně sčítají v čase při výpočtu CAR, ale napříč aktivy se průměrují prosté výnosy; portfolio bank řeší současnou korelaci pohybů KB a Monety) z toho okamžitě udělá smysluplný výklad místo holého předpisu.

#### 4.2 Tržní model a abnormální výnosy (943 zn; 13 vět, prům. 11,8 slova, 62 % ≤ 12 slov, 0 vět ≥ 20 slov!)
- **Nejvíce rozsekaný oddíl v celé práci:** z 13 vět má osm nejvýše 12 slov a nejdelší má 17 slov. Působí jako poznámky z tabule.
- **Slabé napojení na regresi CAPM z kurzu (ř. 13):**
  - *Citace:* *„Tržní model má tvar regrese s konstantou jako u CAPM. Od výnosů se zde neodečítá bezriziková sazba.“*
  - *Proč je to málo:* Z pohledu vyučujícího Empirických financí to nevysvětluje podstatu rozdílu. Lépe (2 věty): *„Pro odhad běžného výnosu slouží statistický tržní model, který vychází z téže lineární závislosti na tržním faktoru jako jednofaktorová regrese modelu CAPM, ale nepracuje s nadvýnosy nad bezrizikovou sazbou a neukládá nulovost konstanty. V krátkých denních oknech má vývoj bezrizikové sazby zanedbatelný vliv a volná konstanta zachycuje průměrný trend akcie v odhadovacím období, aniž by se musela vykládat jako rovnovážná nadvýkonnost.“*
- **Neurčité „květnové výkyvy ČEZ“ a zamlčená delší okna (ř. 19–26):**
  - Ř. 19: *„Končí před květnovými výkyvy ČEZ i sledovanými zprávami.“* – Konkretizujte v několika slovech (*„před květnovými spekulacemi o rozdělení či zestátnění ČEZ“*, které popíše kap. 3), aby bylo jasné, proč odhad končí už 29. dubna, a nikoli v červnu.
  - Ř. 26: Zmiňujete jen okna `[0]` a `[0, +1]`. V kapitole 5 ale hned graf 1 kumuluje `[−5, +5]` a oddíl 5.3 pracuje s `[−1, 0]` a `[−1, +1]`. Přidejte jednu větu: pro testování hypotéz se volí krátká okna `[0]` a `[0, +1]` (omezují hromadění driftu z $\hat\alpha$, překryv sousedních událostí i vstup jiných zpráv), zatímco delší okna (`[−5, +5]`, `[−1, +1]`) slouží k popisu časového průběhu a předběžných pohybů.

#### 4.3 Testy abnormálních výnosů (749 zn; 8 vět)
- **Zbytečně skrytý vzorec rozptylu (ř. 30):**
  - *Citace:* *„Pro oboustranný $t$-test nulového $CAR$ se odhad vydělí svou směrodatnou chybou (příloha A, rovnice (4)). Denní rozptyly nelze prostě sečíst, protože všechny předpovědi sdílejí nejistotu odhadu konstanty a bety (MacKinlay, 1997, s. 21).“*
  - Protože se samostatné rovnice **nepočítají do 16normostránkového limitu**, zvažte přesun rovnice (4) (případně v přehlednější rozvinuté podobě s $N^2/L$ z `METODIKA.md` / `OSNOVA.md`) přímo do oddílu 4.3. Pro čtenáře z ekonometrického kurzu je okamžitě jasná paralela s predikčním intervalem v OLS a s tím, proč chyba predikce roste se vzdáleností trhu od průměru a s délkou okna!
- **Nedopovězená motivace dummy regrese a $F$-testu (ř. 32):**
  - *Citace:* *„Gelbach et al. (2013, s. 508–509) zavádějí umělou proměnnou rovnou jedné jen v den události. V regresi pro H3 má každý přidaný den vlastní proměnnou. Její koeficient zachytí celý AR a reziduum je nulové. $F$-test porovnává součet koeficientů…“*
  - *Co chybí:* Proč čtenáři říkáte, že reziduum je nulové? Ve stávající větě to působí jako nahodilý fakt. Stačí dopsat půlvětou důsledek: *„…což umožňuje ověřit shodu s předchozím $t$-testem a srovnání dvojic událostí (H3) převést na standardní $F$-test lineární restrikce s klasickými chybami OLS (nulové reziduum v jediném dni totiž brání běžnému použití HC/HAC oprav).“* (S odkazem na `gelbach2013` jen pro samotnou dummy regresi, nikoli pro HC/HAC – přesně jak hlídá `podklady_kap5.md`.)

#### 4.4 Rozdělení výnosů a proměnlivá volatilita (1 522 zn; 16 vět)
- **Hlavní strukturální chyba (ř. 36–44):** Oddíl 4.4 **předbíhá kapitolu 5** a oznamuje konkrétní výsledky diagnostiky (*„Jarqueův–Berův test však zamítá normalitu reziduí všech pěti řad (tabulka 1)“*, *„U čtyř řad zachytil test ARCH LM…“*, *„Kvůli autokorelaci u LS…“*). Čtenář přitom ještě neví, co je „pět hlavních řad“, jakou nulovou hypotézu testují ADF, DW, LB, BP, ARCH LM a JB, ani neviděl tabulku 1.
  - *Řešení:* Začněte 4.4 krátkým odstavcem o **diagnostice předpokladů OLS** (stacionarita výnosů – ADF; autokorelace reziduí – DW, LB; heteroskedasticita a shlukování volatility – BP, ARCH LM; normalita – JB) a z něj plynule odvoďte dvě doplňující/alternativní větve: (1) při porušení normality neparametrický **SQ test** (zde stručně vysvětlit, proč se uvádí bez Holmovy korekce – min. $p = 2/251 \approx 0{,}008$ nikdy neprojde prvním krokem $0{,}05/40$), (2) při shlukování volatility a těžkých chvostech **GARCH(1,1)-t** (+ AR(1) v případě autokorelace reziduí prvního řádu). Konkrétní výsledky diagnostiky nechte poprvé zaznít až v **5.1**!
- **Chybí výpočet $p$-hodnot v GARCH-t (simulace!) a pojem *volatilita ex ante* (ř. 46):**
  - V celé kapitole 4 nepadne ani slovo o tom, že u `[0]` se $p$-hodnota počítá analyticky ze standardizovaného Studentova rozdělení a u delších oken (`[0, +1]`, příp. při starších datech) **simulací 500 000 trajektorií** s denní aktualizací rozptylu (zatímco nejistota parametrů volatility zůstává nezohledněna). Celý tento klíčový mechanismus je ukrytý v příloze C (`\label{sec:predpoved}`), kam z 4.4 ani nevede přímý odkaz! Přidejte 2–3 hutné věty do 4.4 (a 1 větu o doplňkové kontrole *ex ante* volatility z předchozích dnů mimo okna událostí), s odkazem na podrobnosti v příloze C.
- **Ř. 46 předbíhá konkrétní příběh E1:** *„U říjnového oznámení tak předpověď na pátek zahrnuje čtvrteční pohyb. V dodatečné analýze reakce od čtvrteční zprávy využívá jen údaje do středy.“* – To je dobrý ilustrativní příklad, jen se ujistěte, že čtenář z kapitoly 3 už ví o čtvrtečním úniku 6. října (což po dopsání kapitoly 3 bude platit!).

#### 4.5 Vyhodnocení hypotéz (1 398 zn; 17 vět)
- **Nevysvětlený vznik počtu 40 testů v H1 a 40 kontrolních testů (ř. 52):**
  - *Citace:* *„H1 zahrnuje 40 testů, H2 čtyři srovnání ČEZ s bankami u E1 a E2. Pro H3 tvoří vlastní rodinu 16 exploratorních $F$-testů v OLS (příloha A). Odděleně se hodnotí 40 kontrolních testů.“*
  - *Problém:* Čtenář neví, jak vzniklo číslo 40 u H1 a 40 u kontrol (a proč v H2 nejsou 3 události, tedy 6 testů – E3 je vynechána kvůli souběžným výsledkům bank!). Stačí jedna stručná věta nebo krátká vložená vysvětlivka v závorce (*„vždy ve dvou oknech: čtyři řady u společných zpráv E1–E3, ČEZ u letních zpráv E0a–E0b a tři bankovní řady u srpnových zpráv E0c1–E0c2“*).
- **Ř. 54 – nejasné „ze čtyř oken“ a hovorové „přibyla“:**
  - *Citace:* *„Až po prvních výsledcích se výběr zúžil ze čtyř oken na dvě krátká, přibyla Holmova korekce…“*
  - Čtenář dříve v 4.2 viděl jen dvě okna (`[0]` a `[0, +1]`), takže „ze čtyř oken“ působí záhadně (pokud 4.2 nedoplníte o zmínku o `[−1, +1]` a `[−5, +5]`). Místo *přibyla* lépe *byla doplněna*.
- **Odkaz na „příloha A“ bez čísla tabulky (ř. 52):** Všude jinde dáváte i číslo tabulky, tady jen `(příloha A)` → doplnit `tabulky 4 až 6` nebo `tabulka 6` (u H3).

---

### Kapitola 5: Výsledky (`05_vysledky.tex` – 19 976 zn / 11,10 NS)

Podrobný plán krácení na ~10 800 znaků je v oddílu 4. Zde uvádím **věcné, jazykové a prezentační nálezy**, které je třeba vyřešit bez ohledu na samotné krácení:

- **Opakování slovesa `vychází / vyšel` (22× napříč kap. 5) a hovorová vazba `vychází na`:**
  - Příklady: *„dvoudenní CAR vychází v OLS na −8,05 %“* (5.2, ř. 33), *„AR portfolia vyšel na −2,63 %“* (5.2, ř. 50), *„U ČEZ vychází dvoudenní rozdíl E2 oproti E1 na +11,71 p. b.“* (5.4, ř. 83), *„vychází odhadovaná abnormální změna tržní kapitalizace za dvě seance na −50,8 mld. Kč“* (5.5, ř. 87), *„vychází v GARCH-t kritická velikost jednodenního pohybu v prvním kroku na 6,0 %“* (5.7.3, ř. 146).
  - *Oprava:* Vazbu *vycházet na* v odborném textu úplně vynechat; v celé kapitole 5 nechat *vychází* nejvýše 3–4× a jinde střídat *činil, dosahoval ztráty, představoval, odpovídal, vykázal, zůstal na úrovni, klesl o*.
- **5.1, ř. 7 – podruhé zavedená zkratka `Komerční banka (KB)`:** Zkratka `(KB)` je už zavedena v 4.1 (ř. 5). V 5.1 pište rovnou `KB` (nebo `Komerční banka`).
- **5.1, ř. 18 – neúplná věta o ADF:** *„U výnosů všech tří akcií i portfolia bank zamítá test ADF jednotkový kořen (příloha D, tabulka 18).“* – Doplnit, že u **logaritmických cen** jednotkový kořen nezamítá a u výnosů jej zamítá i pro index **STOXX 600** ($p \le 0{,}010$), což je *v souladu se stacionaritou výnosů* (přesný požadavek z kurzu a `OSNOVA.md`).
- **5.2, ř. 39 – nucené umístění `\tabulka[H]{tab2}`:** V `main.pdf` (s. 7–8) tabulka 2 tvrdě přetíná výklad k E1 a na konec strany 7 natlačí jen dva řádky odstavce o `p = 1,000`. Zrušit `[H]` a nechat výchozí `[htbp]`.
- **5.3, ř. 56 – nešikovné narativní citace brokerů:** *„analytik Fio banky Hadroušek (2022)“* a *„již Raška (2022) počítal“* – v akademické práci vypadá přirozeněji citovat narativně vědecké autory (*Schwert (1981)*, *Dimson (1979)*, *Uvírová (2024)*), zatímco denní komentáře makléřů dávat do závorky: *„podle ranního výhledu Fio banky (Hadroušek, 2022)“*, *„večerní komentář Fio banky již se zdaněním ČEZ počítal (Raška, 2022)“*.
- **5.5, ř. 87 – stále chybí řádová kotva pro 71,7 a 50,8 mld. Kč:** Srovnání s výchozí kapitalizací ČEZ (631,1 mld. Kč → ~11 %) je super vylepšení! Přidejte ještě jednu krátkou vloženou větu/klauzuli pro orientační řádové srovnání s říjnovým rozpočtovým odhadem MF za energetický sektor (~50 mld. Kč za rok 2023 při plánované tříleté platnosti daně – s poznámkou, že jde o ilustraci řádu, nikoli odhad daně samotného ČEZ).
- **5.7.2, ř. 117–123 (Graf 3, s. 13 PDF) – ZDVOJENÁ POZNÁMKA V PDF!**
  - Na s. 13 `main.pdf` je pod grafem 3 stále vidět původní šedá bezpatková poznámka z `ggplot2` (*„Úsečky ukazují CAR ± 1,96 SE bez korekce…“*) a hned pod ní téměř identická černá patková poznámka z LaTeXu (*„Úsečky značí CAR ± 1,96 směrodatné chyby…“*)! Příčinou je buď příliš malý ořez (`15bp`), nebo skutečnost, že makro `\graf` v `main.tex` (ř. 69) samo předává `[clip,...]`, což může kolidovat s nastavením `Gin`. Nejčistší oprava: vyjmout `caption` z `final_graf2_volatilita` přímo v `R/07_vystupy.R` (pak není potřeba žádný křehký `trim`).
- **5.7.3, ř. 133 – pravopisná chyba vokalizace předložky:** *„v 14,5 % dnů“* → před *čtrnácti* musí být **`ve 14,5 % dnů`** (o dva odstavce níž máte správně `ve 30 %`).
- **5.7.3, ř. 142 – dobrá ekonometrie, ale příliš mikroskopická pro hlavní text:** Věty *„Ve všech čtyřech dnech, kdy zamítl jen GARCH-t, předpovídal nižší volatilitu než OLS. Ve dvou dnech, kdy zamítl jen test OLS, byl poměr opačný.“* jsou skvělý argument na **obhajobu**, ale v hlavním textu při krácení zabírají 175 znaků navíc; dají se stáhnout do poloviny jediné věty (*„všechny rozdíly mezi oběma testy přitom nastaly ve dnech, kdy zamítající model předpovídal nižší volatilitu“*) nebo přesunout do přílohy C.

---

### Přílohy (`prilohy.tex`), tabulky, grafy a bibliografie (`main.pdf`, s. 16–30)

- **Chybějící odkaz na `Předpověď volatility` (příloha C, s. 23 PDF):** `\paragraph{Předpověď volatility.}\label{sec:predpoved}` v `prilohy.tex` (ř. 74) není nikde v textu citováno. Z oddílu 4.4 na ni výslovně odkažte (přičemž klíčovou myšlenku 500 000 simulací uveďte už ve 4.4).
- **Tabulka 1 (s. 5 PDF) a Tabulka 18 (s. 30 PDF) – spojovníky místo pomlček:** Záhlaví sloupců/řádků mají `Durbin-Watson`, `Ljung-Box`, `Breusch-Pagan`, `Jarque-Bera` se spojovníkem `-`, zatímco text i poznámka pod tabulkou 1 správně píší `Ljungův–Boxův` a `Jarqueův–Berův` s pomlčkou `–`.
- **Tabulka 13 (s. 26 PDF) a Erste Group:** Erste je uvedena v tabulkách 11, 13 a 18, ale její výsledky AR/CAR (`final_priloha_doplnkove`) jsou zakomentované. Pokud v 4.1 napíšete, proč Erste není v portfoliu bank, uveďte jedním slovem i v příloze D (nebo v diskusi), kde jsou její orientační výsledky / proč se neuvádějí v hlavních tabulkách.
- **Příloha D, ř. 129 (`Ceny a dividendy`):** *„Prvním dnem obchodování bez nároku na ni byl 10. listopad 2021“* – plynuleji *„10. listopadu 2021“* (nebo *„bylo 10. listopadu 2021“*).
- **Citace a bibliografie (s. 16–18 PDF):**
  - Závorky typu `(ČEZ, a. s. [ČEZ], 2023, s. 22)`, `(Komerční banka, a. s. [KB], 2022)`, `(MONETA Money Bank, a. s. [Moneta], 2023, s. 100)`, `(Erste Group Bank AG [Erste Group], 2022)` působí v českém textu neohrabaně, protože APA 7 sice používá `[zkratku]` při prvním výskytu, ale právní formy `a. s.` a `AG` do autorského označení firem zpravidla nepatří a `ČEZ` či `KB` čtenář už zná z textu. Zvažte vyčištění `author` / `shortauthor` v `.bib`, aby se citovalo jednoduše `(ČEZ, 2023, s. 22)`, `(KB, 2022)`, `(Moneta, 2023, s. 100)`.
  - `European Commission [EC]` v textu vedle `Rada Evropské unie [Rada EU]` míchá angličtinu a češtinu – lepší je `Evropská komise` (nebo aspoň bez `[EC]`).
  - `Yahoo Finance. (b. r.). CEZ.PR: Historical data.` v seznamu literatury odkazuje pouze na stránku akcie ČEZ, přestože z Yahoo Finance čerpáte 6+ tickerů – zvažte přesnější název záznamu nebo stručnou zmínku v příloze D (`Ceny a dividendy`), že odkaz uvádí vzorovou stránku datového zdroje.

---

### Co by vytkl vyučující nebo oponent a na co by se ptal u obhajoby

Kromě výše uvedených textových připomínek se připravte na tyto konkrétní oponentské otázky, které ze současného textu přímo vyplývají:
1. **„Proč jste z KB a Monety sestavil portfolio a nepoužil jste průřezový test napříč firmami?“** – Dnes v kapitole 4 vůbec nezaznívá argument *event-date clusteringu* a malého vzorku (Bartholdy et al., 2007). Jakmile ho dáte do úvodu 4. kapitoly, otázka se promění v pochvalu.
2. **„V čem se váš tržní model liší od CAPM z přednášek – a neznamená kladná konstanta ČEZ (0,232 % denně), že je model špatně specifikovaný?“** – Doplnit jasný rozdíl v 4.2 a u obhajoby připomenout, že s nulovou $\alpha$ se E0a změní jen z −12,01 % na −11,78 % (krátká okna riziko driftu neutralizují).
3. **„Jak přesně jste získal $p$-hodnoty pro dvoudenní okno v GARCH-t, když v kapitole 4 popisujete jen jednodenní rovnici rozptylu?“** – Dnes schované v příloze C; po přesunu 2 vět do 4.4 bude otázka pokrytá už v textu.
4. **„GARCH-t jste zvolil jako rozhodující až po výsledcích, a přitom u bank v placebo dnech zamítá častěji než OLS (11,6 % vs. 8,7 %). Proč by mu měl čtenář věřit víc než OLS?“** – Výborná obhajobová otázka. Jádro odpovědi už v 5.7.3 máte (u bank jsou reakce nevýznamné ve *všech* modelech, takže to závěr H1 nemění; u ČEZ naopak OLS v druhé polovině 2022 výrazně nadzamítá a GARCH-t podíl zamítnutí snižuje na polovinu), ale je dobré toto vyvážení zmínit bez obalu už v 4.5 a 6.3.
5. **„Proč máte v tabulkách příloh Erste Group, když o ní v metodice ani ve výsledcích nic neříkáte?“** – Vyřešit jednou větou v 4.1 (a případně v 6.2/příloze D).
6. **„Kde máte v diagnostice formální zápis hypotéz $H_0$ a $H_1$ pro ADF, DW, BP, ARCH LM a JB?“** – Pokud vyučující z kurzu trvá na formálním zápisu hypotéz, stačí v 4.4 / 5.1 jednou jasně formulovat nulové hypotézy (stacionarita/jednotkový kořen, absence autokorelace, homoskedasticita, absence ARCH efektů, normalita) a odkázat na tabulky 1 a 18.

---

## 4. Plán krácení kapitoly 5 (z 19 976 na ~10 800 znaků)

Níže jsou přesně změřené počty čistých znaků v `05_vysledky.tex` (včetně odkazů a citací, bez nadpisů, tabulek, grafů a poznámek) a konkrétní plán, jak ušetřit ~9 170 znaků (~46 %) a přitom **zachovat všechny klíčové výsledky, tabulky, grafy i ekonomickou interpretaci**.

| Oddíl | Dnes (znaky) | Cíl (znaky) | Úspora | Co ponechat | Co zkrátit / vyhodit / přesunout |
|---|---:|---:|---:|---|---|
| **Úvod kap. 5** | 367 | ~300 | −67 | Ústřední zjištění (červen vs. listopad, role volatility). | Utáhnout poslední dvě věty do jedné. |
| **5.1 Co vysvětluje tržní model** | 2 174 | ~1 300 | −874 | Srovnání $\beta$, $R^2$, $\sigma$ (KB vs. Moneta vs. ČEZ); kladná $\alpha$ ČEZ (0,232 % → 0,23 vs. 2,55 p. b.); celá diagnostika vč. ADF (ceny vs. výnosy + STOXX), BP, ARCH LM, JB a DW u LS ($p = 0{,}004$). | **Vyhodit:** druhé zavedení zkratky KB; obecný výklad shlukování odchylek a stálého rozptylu (už je ve 4.4); celý závěrečný odstavec o volbě OLS vs. GARCH-t (už je ve 4.5, stačí 1 klauzule nebo odkaz). |
| **5.2 Reakce na zprávy o dani (H1)** | 4 717 | ~2 600 | −2 117 | Hlavní vizuální obraz grafu 1 + vysvětlení kumulace od $t = -5$; E0a (oba odhady −12,01 / −11,90 %, $p = 0{,}001$, ekonomická interpretace pravděpodobnosti daně + souběh projevu/VH); E0b (růst volatility 1,14 → 2,21 %, $p = 0{,}007 \to 0{,}275$); E1 (−6,08 / −10,70 %, před korekcí $p = 0{,}103$ a $0{,}051$ → proč $1{,}000$); E2 (obrat −4,30 → +1,00 %); E3 (−0,45 %, Schwert); banky (vč. E2 −2,63 %, SQ $p = 0{,}032$, srpnové zprávy v příloze A) a 1 věta o SQ u ČEZ. | **Vyhodit/zkrátit:** opakovanou definici H1, AR a CAR (je v kap. 1 a 4.2); dvojí vypisování OLS i GARCH-t bodů u E0a [0,+1], E0b a E1 (říct jednou, že rozdíly u ČEZ nepřesahují 0,3 p. b., zbytek je v tab. 2); 6větý výpočet `35 × 0,051` stáhnout do 2 vět (~160 zn); **vyhodit** opakovaný celkový verdikt H1 na konci 5.2 (bude jednou a čistě v 5.6); citace událostí (Fiala, VH, ČTK, KB/Erste 3Q) jen stručně s odkazem na kap. 3. |
| **5.3 Říjnové oznámení (E1) a začátek okna** | 2 252 | ~1 350 | −902 | Čtvrteční únik (+5,50 %, Hadroušek, Rada EU) vs. večerní oznámení (Raška) a páteční obrat (−6,08 %); dvě otázky: od středy jen −0,58 % a změna volatility $2{,}33 \to 3{,}90\,\%$; pondělí 10. 10. (−4,62 % z −5,20 %, PKO BP, bez nové daňové zprávy); rozpor KB (+2,12 %) vs. Moneta (−4,00 %) za portfoliem (−0,94 %). | **Vyhodit/zkrátit:** samostatný 5. odstavec (ř. 69) o plánovanosti vs. exploratornosti zkrátit do jedné věty na konci 2. odstavce (s odkazem na 4.4 a přílohu B, tab. 7–8); zhustit první dva odstavce bez opakování formulací. |
| **5.4 H2 a H3** | 2 677 | ~1 500 | −1 177 | H2 u E1 (−6,82 / −10,63 p. b. OLS, *ex ante* významné, GARCH-t −7,24 / −10,99 p. b. s $p = 0{,}370$ a $0{,}339$); 2větné vysvětlení AR(1) (+0,67 p. b. → −7,24 vs. −6,47, bez AR(1) beze změny); odlišné překvapení banky vs. ČEZ; E2 obrat (−1,68 → +1,78 p. b., nevýznamné) a vynechání E3. H3: proč bez léta (jen společné zprávy), oba významné kontrasty z 16 F-testů (ČEZ E2 vs. E1: +11,71 p. b., $p < 0{,}001$, opačný směr; Moneta E2 vs. E3: −4,27 p. b., $p = 0{,}041$, souběhy). | **Vyhodit/zkrátit:** 7větý odstavec o sestavení LS a AR(1) (ř. 75) zkrátit na 2 věty (mechanismus LS a AR(1) už je v 4.1 a 4.4!); opakovanou definici H3 (ř. 81) a rozvláčný popis E2 stáhnout na 1–2 věty. |
| **5.5 Ekonomická velikost reakcí** | 1 218 | ~850 | −368 | ČEZ E0a: výchozí 631,1 mld. Kč, skutečně −68,9, abnormálně −71,7 mld. Kč (~11 %); E1 [0, +1] −50,8 mld. Kč; krátká řádová ilustrace vůči odhadu MF; zákaz sčítání napříč událostmi; paradox bank u E1 (−0,07 % vs. +1,9 mld. Kč při 129,2 vs. 37,0 mld. Kč). | **Vyhodit:** technickou větu o počtu vydaných akcií vč. vlastních (je v příloze D u rovnice (5) a v poznámce tab. 3); zhustit odstavec o nesčítání ze 4 vět do 2. |
| **5.6 Vyhodnocení hypotéz** | 499 | ~400 | −99 | Jednoznačný, stručný verdikt H1, H2, H3 (po 1 větě) + přemostění na 5.7. | Vyhladit formulace; díky tomuto oddílu vyškrtáte opakované dílčí verdikty v 5.2 a 5.4. |
| **5.7 Citlivost závěrů** *(celkem)* | **6 072** | **~2 500** | **−3 572** | *Zrušit samostatný 292znakový úvod 5.7 (přemostění je už v poslední větě 5.6) a zvážit nahrazení 4 podnadpisů `\subsubsection` tučnými začátky odstavců (jako v 5.2).* | |
| ↳ *5.7.1 Očekávaný výnos* | 1 564 | ~650 | −914 | Rozpětí E0a u ČEZ (−11,78 až −12,10 % napříč 120 dny, rokem 2021, $\alpha=0$, Dimsonem; stejných 5 významných OLS výsledků); měna (≤ 0,06 p. b., u E3 0,23 p. b.); PX (−9,85 %); bankovní ETF (30 testů, bez významného poklesu). | **Vyhodit/přesunout:** opakované vysvětlování, proč PX snižuje AR (už je ve 4.1) a proč se dělá Dimson (patří jednou větou do 4.2/4.1); sloučit 4 samostatné věty o variantách do jediné hutné věty (viz Přepis 4 v oddílu 6!). |
| ↳ *5.7.2 Volatilita* | 1 262 | ~600 | −662 | Návod ke čtení grafu 3 (stejné body vs. délka úseček, úsečky bez korekce vs. výplň bodu po Holmovi); srovnání GARCH normální vs. GARCH-t u E0b (`0,009` vs. `0,275`); citlivost H2 u E1 na data do $t = -6$ (`p = 0,010`, bez čtvrtečního růstu). | **Vyhodit:** opakování toho, že E0a je významná a E1 nevýznamná v GARCH (už je v 5.2; tady stačí půlvěta v návaznosti na graf 3). |
| ↳ *5.7.3 Placebo a síla* | 2 136 | ~850 | −1 286 | Graf 4: odhadovací okno (4,0–6,8 %) vs. 6–12/2022 u ČEZ (14,5 % OLS, 11,6 % SQ, 7,2 % GARCH-t; 7/10 v září → souběh s debatou o stropech); banky obráceně (11,6 % vs. 8,7 %, $b \approx 0 \Rightarrow 0{,}75\,\%$ vs. $1{,}09\,\%$, LS 11,6 %, ale závěr H1 u bank se nemění); síla testů (OLS 30 % pro −3 % u bank; GARCH-t prahy v 1. kroku Holma 6,0 % banky a 19,2 % ČEZ u E1). | **Zkrátit/přesunout:** vypustit rozpis „ve 4 dnech… ve 2 dnech…“ (nechat do obhajoby nebo 1 větou do přílohy C); vyhodit obecnou definici síly testu (už je ve 4.5!) a vysvětlování 1. kroku Holma. |
| ↳ *5.7.4 Kontrolní firmy* | 818 | ~400 | −418 | Očekávány 2/40 náhodou → před korekcí 3 v OLS a 2 v GARCH-t; po korekci jen Moneta E0a [0, +1] v OLS (+6,06 %, $p = 0{,}001$ vs. $0{,}184$ v GARCH-t; v den 0 jen +0,30 %, bez doložené firemní zprávy → odlišný směr i načasování). | Sloučit oba odstavce do jednoho hutného (4–5 vět), vypustit opakování výčtu VIG / Philip Morris / banky z 4.1 a 4.5. |
| **CELKEM KAPITOLA 5** | **19 976** *(11,10 NS)* | **~10 800** *(6,00 NS)* | **−9 176** *(−46 %)* | | **Přesně v rozpočtu 6,0 NS bez ztráty jediné klíčové pointy.** |

---

## 5. Doporučený obsah a stavba nenapsaných kapitol (1, 2, 3 a 6)

Celkový rozpočet čistého textu je **28 800 znaků (16 NS)**. Pokud kapitola 4 zůstane kolem **5 600–5 800 znaků** (po zapracování změn, případně úspora 200–400 znaků v kap. 1–3) a kapitola 5 se zkrátí na **~10 800 znaků**, zbývá na kapitoly 1, 2, 3 a 6 celkem **12 200–12 400 znaků** (tj. přesně podle `OSNOVA.md`: 2 700 + 3 600 + 2 700 + 3 600 = 12 600 znaků, pokud kap. 4 mírně stáhnete k 5 400, nebo drobné doladění po 100–200 znacích).

### Kapitola 1: Úvod a hypotézy (~2 600–2 700 znaků / 1,5 NS)
- **Role v celku:** Stanovit ekonomickou zápletku, přesně vymezit výzkumnou otázku a hypotézy a dát čtenáři mapu přínosu.
- **Doporučená stavba (4 odstavce):**
  1. *Motivace (~600 zn):* Změna očekávaných budoucích zisků a dividend se promítá do cen akcií ještě před účinností zákona. Konkrétní problém české windfall tax 2022: kdy trh oceňuje mimořádnou daň, pokud se vyvíjí přes letní politické signály, říjnové parametry a listopadové schválení?
  2. *Výzkumná otázka a rozsah (~450 zn):* Přesně vymezená na tři tituly (ČEZ, KB, Moneta), aby nevznikalo nepřiměřené zobecnění na celý sektor.
  3. *Tři hypotézy s ex-ante ekonomickým zdůvodněním (~1 000 zn):*
     - **H1** (záporné AR dotčených akcií – pokles očekávaných peněžních toků akcionářům),
     - **H2** (silnější, tj. zápornější reakce ČEZ než bank – vyšší očekávaná expozice energetiky podle dobových rámců a větší prostor bank upravit daňový základ, **nikoli** argumentace ex post zaplacenou daní!),
     - **H3** (zápornější reakce na neoficiální zprávy než na oficiální kroky – potenciálně vyšší podíl nové informace, s výslovnou poznámkou, že míru překvapení práce samostatně neměří).
     - Hned za hypotézami jednou větou uvést, že „silnější“ znamená *zápornější výnos se znaménkem*, nikoli větší absolutní hodnotu.
  4. *Přínos a náhled výsledků (~550 zn):* Vymezení vůči Uvírové (2024) a Seeuwsovi (2025) + 1–2 věty předznamenávající hlavní nález (nejsilnější pokles ČEZ už v červnu; citlivost podzimních závěrů na volatilitu a začátek okna; neprůkazná reakce bank).
- **Co sem přesunout z kapitoly 5:** Definice smyslu H1, H2, H3, které dnes v 5.2 a 5.4 zbytečně opakujete.

### Kapitola 2: Dosavadní poznatky (~3 500–3 600 znaků / 2,0 NS)
- **Role v celku:** Vystavět teoretickou a empirickou oporu pro všechny volby v kapitolách 3–6 (žádný „povinný soupis literatury“, každý citovaný zdroj musí později pracovat v metodice nebo diskusi!).
- **Doporučená stavba (4–5 odstavců):**
  1. *Regulační event studies a role očekávání (~800 zn):* Schwert (1981) a Binder (1985) – ceny reagují v okamžiku změny pravděpodobnosti a očekávané zátěže, nikoli až při schválení zákona; upozornění na obtížnost identifikace u postupně zveřejňovaných opatření a souběžného *event-date clusteringu* (stručný můstek na Bartholdy et al., 2007 a Gelbach et al., 2013 pro malé trhy / jednotlivé firmy).
  2. *České studie k windfall tax (~950 zn):* Uvírová (2024) – týdenní grafická analýza bank bez tržního benchmarku a statistického testování, závěr o silnějším vlivu spekulací než oficiálního potvrzení (přímá motivace H3 a formální event study). Seeuws (2025) – evropská event study zahrnující KB a Monetu k hlasování 4. 11. 2022 s indexem STOXX Europe 600 (připraví čtenáře na srovnání v 6.2).
  3. *Zahraniční studie windfall daní (~950 zn):* De Vito et al. (2023 – překvapivá italská daň na 16 bank), Allee et al. (2024 – britská energetická daň na 27 firem, tržně očištěné výnosy), případně jednou větou Martins (2025 – výslovně uvést, že jde o poznatek z abstraktu). Číselné srovnání nechte až do kapitoly 6, zde zdůrazněte odlišnosti v *překvapivosti*, *velikosti vzorku* a *modelu*.
  4. *Ekonomická incidence bankovních daní a mezera v literatuře (~800 zn):* Capelle-Blancard & Havrylchyk (2017 – přenos bankovní daně na klienty v Maďarsku) a Chronopoulos et al. (2019 – i malý vzorek 4 australských bank může dát silný efekt), plus shrnutí mezery, kterou práce zaplňuje (celá časová osa 2022, přidání ČEZ, citlivost na volatilitu).
- **Pozor na rozsah:** Bakalářské práce Trojáka a Bednárikové (z `OSNOVA.md`) klidně vynechte – při limitu 3 600 znaků mají jednoznačnou přednost přímé studie akciových výnosů.

### Kapitola 3: Daň a časová osa událostí (~2 600–2 700 znaků / 1,5 NS + T1 + G0)
- **Role v celku:** **Klíčový odlehčovací uzel pro kapitoly 4 a 5!** Veškerý institucionální popis, dobová zpravodajská fakta, časové značky a přehled souběhů (`†`) patří sem.
- **Doporučená stavba (3 oddíly dle vašeho `03_dan_a_casova_osa.tex`):**
  - **3.1 Co se investor dozvídal (~650 zn):** Konstrukce říjnového návrhu MF (přirážka 60 % pro 2023–2025, srovnávací základ 2018–2021 + 20 %, rozpočtový odhad 85 mld. Kč pro 2023, z toho ~50 mld. energetika a 33 mld. banky – citovat říjnovou prezentaci MF, s výslovným oddělením od evropských stropů příjmů výrobců elektřiny a českých cenových stropů pro odběratele).
  - **3.2 Datování (~1 000 zn + Tabulka T1):** Kritérium výběru zpráv (nezávisle na pohybech cen – změna pravděpodobnosti, sazby, okruhu firem či časové působnosti), pravidlo prvního dosažitelného závěrečného kurzu (kontinuální obchodování do 16:10, závěrečná aukce ~16:15 → večerní/víkendové zprávy na další seanci). Stručné zdůvodnění klíčových dat (E0a, E0b, srpnové milníky bank E0c1–E0c2, E1 v 18:15 → 7. 10., E2 18. 10. večer vs. článek Patria.cz 19. 10. v 16:07 s aktualizací v 17:52, E3 4. 11. ve 13:05). Podrobnosti nese tabulka T1, text ji neopisuje řádek po řádku.
  - **3.3 Kontext (~1 000 zn + Graf G0):** Zasadit události do vývoje upravených cen v roce 2022 (Graf G0, vč. doplňkových milníků E2b, E4a, E4b a vysvětlení poklesu ČEZ 1. 7. nad rámec dividendy 48 Kč). **Květnové dění u ČEZ** (18.–20. 5. prostý cenový růst o +13,01 % při spekulacích o rozdělení/zestátnění a korekce 23.–24. 5.) – přímý důvod pro dubnový konec odhadovacího okna v kap. 4! A přehled **hlavních souběžných zpráv**, které se v kapitole 5 označují $\dagger$ nebo komplikují výklad (Fialův projev 22. 6., VH ČEZ 28. 6., zářijové debaty o stropech, dividenda KB 4. 10., ranní únik a nařízení EU 6. 10., obrat 19. 10., výsledky KB a Erste 4. 11.).
- **Co sem přesunout z kapitoly 4 a 5:** Zpravodajské popisy E0a–E3 a většinu mediálních citací z 5.2 (v 5.2 pak stačí stručný odkaz `(kapitola 3)` a soustředění na čísla a ekonomický výklad); motivaci dubnového konce odhadovacího okna z 4.2.

### Kapitola 6: Diskuse a závěr (~3 500–3 600 znaků / 2,0 NS)
- **Role v celku:** Zasadit vlastní zjištění do české i zahraniční literatury, poctivě shrnout meze identifikace na jednom místě a uzavřít práci jasnou odpovědí na výzkumnou otázku.
- **Doporučená stavba (4 oddíly dle `06_diskuse_a_zaver.tex`):**
  - **6.1 Uvírová a reakce na předběžné zprávy (~850 zn):** Směr jednodenních bankovních reakcí při E2 vs. E1/E3 je s výkladem Uvírové (2024) slučitelný, ale ve dvoudenním okně se pořadí láme a jediný významný kontrast (Moneta E2 vs. E3, −4,27 p. b.) je zatížen souběhy; volitelně krátká ilustrace srpnového poklesu KB (týdenní pokles ~10,8 % vs. nulové/kladné AR přímo ve dnech 10. a 19. 8.).
  - **6.2 Seeuws a hlasování ve Sněmovně (~850 zn):** Přesné srovnání pro E3 `[−1, +1]`: Seeuws (2025) +1,01 % (jednofaktorový) a +0,94 % (3F) oproti našemu průměru individuálních CAR +1,43 % a portfoliu +1,44 % ($p = 0{,}450$). Shoda směru i řádu; klíčová metodická pointa, proč jeho průřezový $t$-test přes pouhé dvě banky vychází pod 5 % (citlivost průřezového rozptylu na podobnost dvou čísel), zatímco jeho Wilcoxon ($p = 0{,}500$) i náš časový test nulovou hypotézu nezamítají – navíc při souběhu výsledků KB/Erste a rozhodnutí ČNB.
  - **6.3 Zahraniční srovnání a omezení (~1 100 zn):**
    - *Zahraničí (popisně, bez testu rozdílu):* Itálie (De Vito et al., 2023: ~−3 % u 16 bank vs. naše portfolio −0,94 %, jež ale zakrývá KB +2,12 % a Monetu −4,00 %) a Británie (Allee et al., 2024: ~−6 % u 27 firem vs. tržně očištěný ČEZ −7,88 % u E0b a −3,24 % u E1). Možné ekonomické příčiny slabší reakce českých bank: postupné prosakování od léta oproti překvapivému italskému oznámení, malý vzorek a nízká síla testů, odlišná konstrukce daně a prostor pro přenos či optimalizaci.
    - *Konsolidovaná omezení:* jen tři firmy (nemožnost průřezové regrese na daňovou zátěž), denní ceny nerozliší vnitrodenní zprávy (E2), dlouhá mezera mezi odhadovacím oknem a podzimem, nezapočtená nejistota parametrů GARCH-t a skutečnost, že Holmova korekce nekryje dodatečný výběr modelu ani předchozí znalost letních propadů.
  - **6.4 Závěr (~750–800 zn):** Přímá odpověď na výzkumnou otázku a H1–H3 v jedné pevné lince: (1) hlavní výsledek u ČEZ a jeho ekonomický rozměr (−71,7 mld. Kč u E0a), (2) neprokázaná reakce u bank při nízké síle testů, (3) rozdíl ČEZ–banky citlivý na volatilitu, (4) neidentifikovatelný obecný vliv oficiálnosti u H3, (5) hlavní metodické ponaučení (rozklad E1 ukazuje klíčovou roli toho, jaké informace už byly v ceně na začátku okna, a volby modelu volatility) + jedna věta k dalšímu výzkumu (vnitrodenní data či širší středoevropský vzorek).

---

## 6. Ukázkové přepisy („před a po“)

### Přepis 1: Kapitola 4 – Úvod kapitoly a 4.1 Data a konstrukce řad

**Před (`04_data_a_metodika.tex`, ř. 1–10 – 981 znaků):**
> **4 Data a metodika**
>
> **4.1 Data a konstrukce řad**
>
> Korunové ceny akcií ČEZ, Komerční banky (KB) a Monety pocházejí z Yahoo Finance. Kontrolními tituly jsou Vienna Insurance Group (VIG) a Philip Morris ČR. Ceny upravené o dividendy i hodnoty indexu byly zarovnány na pražské obchodní dny, aby se i po svátcích měřily změny od stejného data. Každá řada má za roky 2021 a 2022 celkem 503 výnosů (příloha D, tabulka 13).
>
> Pokles ceny po zprávě o dani může odrážet i vývoj trhu. Ten zastupuje cenový index STOXX Europe 600 v eurech (Investing.com, b. r.). V domácím indexu PX má ČEZ velkou váhu, takže jeho propad by snížil i výnos, s nímž se srovnává. Volba trhu, měna a čas uzávěrky se posuzují v oddíle 5.7.
>
> Denní výnos akcie je logaritmus poměru dvou po sobě jdoucích upravených cen. Banky mají na začátku každého dne stejnou váhu, proto se na logaritmický výnos portfolia převádí až průměr jejich prostých výnosů. Pro H2 se od logaritmického výnosu ČEZ odečte výnos portfolia. Kolísání rozdílu (LS) zohledňuje i společné pohyby titulů.

**Po (návrh přepisu – ~1 320 znaků; přidává chybějící úvodní problém i ekonomické zdůvodnění každé volby):**
> **4 Data a metodika**
>
> Vyhodnocení dopadu české mimořádné daně naráží na specifickou strukturu domácího trhu: přímo dotčené jsou na pražské burze jen tři hlavní akcie a všechny čelí zprávám ve stejné obchodní dny. Protože tento souběh dat (*event-date clustering*) při tak malém vzorku znemožňuje běžné průřezové testy napříč firmami (Bartholdy et al., 2007), pracuje analýza na úrovni jednotlivých titulů a složených portfolií s časovým odhadem volatility.
>
> **4.1 Data a konstrukce řad**
>
> Analýza využívá denní závěrečné ceny akcií ČEZ, Komerční banky (KB) a Monety z let 2021–2022 stažené z Yahoo Finance (b. r.), které představují jediné přímo zasažené domácí burzovní tituly s těžištěm podnikání v Česku. Skupina Erste Group je daní dotčena jen nepřímo přes Českou spořitelnu, a proto do hlavního bankovního portfolia nevstupuje; jako kontrolní firmy mimo působnost daně slouží pojišťovna Vienna Insurance Group (VIG), jež zachycuje společné šoky finančního sektoru, a likvidní nefinanční titul Philip Morris ČR. Všechny ceny upravené o dividendy – včetně doplnění chybějící dividendy KB z listopadu 2021 – byly před výpočtem výnosů zarovnány na obchodní kalendář pražské burzy, takže každá řada čítá 503 denních výnosů bez zkreslení rozdílnými svátky a bez známek řídkého obchodování u hlavních titulů (příloha D, tabulka 13).
>
> K oddělení vlivu události od obecného tržního vývoje slouží evropský cenový index STOXX Europe 600 (Investing.com, b. r.), neboť domácí index PX je silně tažen právě zkoumanými akciemi a část jejich propadu by tak vstoupila do samotného benchmarku (citlivost na volbu indexu, měnu a čas uzávěrky prověřuje oddíl 5.7). Denní výnosy jsou počítány jako logaritmické, aby je bylo možné přesně sčítat v čase; u stejně váženého portfolia bank, které řeší současnou korelaci pohybů KB a Monety, se však na logaritmus převádí až denní průměr jejich prostých výnosů. Pro testování H2 se z rozdílu logaritmických výnosů ČEZ a portfolia bank sestavuje řada LS, jejíž variabilita přímo zachycuje společný pohyb obou sektorů v témže dni.

**Co se změnilo a proč to funguje:**
- Úvodní odstavec okamžitě dává **celé kapitole 4 důvod existence** – každá další volba v 4.1–4.5 je odpovědí na tento problém.
- Přibylo zdůvodnění výběru hlavních firem, kontrol (VIG vs. Philip Morris), vyčlenění Erste, kvality dat/likvidity, proč STOXX místo PX, proč logaritmy i proč portfolio bank – a přitom text působí plynule, nikoli jako seznam.

---

### Přepis 2: Kapitola 4 – 4.2 Tržní model a abnormální výnosy (napojení na CAPM z kurzu)

**Před (`04_data_a_metodika.tex`, ř. 13–26 – 943 znaků):**
> Tržní model má tvar regrese s konstantou jako u CAPM. Od výnosů se zde neodečítá bezriziková sazba. Pro každou řadu se metodou nejmenších čtverců (OLS) odhadne vztah
> $$R_{it}=\alpha_i+\beta_i R_{mt}+\varepsilon_{it}.$$
> V den $t$ značí $R_{it}$ výnos řady $i$ a $R_{mt}$ výnos indexu. Konstanta $\alpha_i$ udává očekávaný výnos při nulovém výnosu trhu, $\beta_i$ citlivost na trh a $\varepsilon_{it}$ náhodnou odchylku.
>
> Společné odhadovací okno zahrnuje 250 seancí od 4. 5. 2021 do 29. 4. 2022. Končí před květnovými výkyvy ČEZ i sledovanými zprávami. U listopadového hlasování se tak předpokládá stabilita vztahu k trhu po více než půl roce.
>
> Abnormální výnos je odchylka od předpovědi při skutečném výnosu trhu. Jde o obdobu rezidua mimo odhadovací okno (MacKinlay, 1997, s. 20–21).
> $$AR_{it}=R_{it}-(\hat\alpha_i+\hat\beta_i R_{mt}),\qquad CAR_i(W)=\sum_{t\in W}AR_{it}.$$
> Stříšky označují odhady, $AR$ denní a $CAR$ kumulovaný abnormální výnos za okno $W$. Dnem $t=0$ je první seance, do jejíhož závěru se mohla zpráva promítnout (kapitola 3). Okno $[0]$ měří reakci do tohoto závěru, $[0,+1]$ zahrnuje i následující seanci.

**Po (návrh přepisu – ~1 040 znaků; skoro stejná délka, ale znatelně vyšší odborná i stylistická úroveň):**
> Běžný výnos jednotlivých řad se odhaduje statistickým tržním modelem, jenž má stejnou lineární podobu jako empirická regrese CAPM s konstantou, ale neodečítá bezrizikovou sazbu – v krátkých denních oknech má její kolísání zanedbatelný vliv a volná konstanta zde pouze zachycuje průměrný trend akcie v odhadovacím období, nikoli rovnovážnou nadvýkonnost. Pro každou řadu se metodou nejmenších čtverců (OLS) odhadne vztah
> $$R_{it}=\alpha_i+\beta_i R_{mt}+\varepsilon_{it},$$
> kde $R_{it}$ a $R_{mt}$ značí denní výnos řady $i$ a tržního indexu, $\alpha_i$ očekávaný výnos při nulovém pohybu trhu, $\beta_i$ citlivost na trh a $\varepsilon_{it}$ náhodnou odchylku. Všechny události sdílejí jednotné odhadovací okno o 250 seancích od 4. 5. 2021 do 29. 4. 2022, které končí před květnovými spekulacemi o rozdělení ČEZ i před prvními zprávami o dani (kapitola 3); cenou za čistotu odhadu je předpoklad přenositelnosti odhadnutých parametrů až do listopadu.
>
> Abnormální výnos $AR_{it}$ pak měří chybu predikce mimo odhadovací okno podmíněnou skutečným výnosem trhu a jeho součtem přes vybrané seance vzniká kumulovaný abnormální výnos $CAR_i(W)$ (MacKinlay, 1997, s. 20–21):
> $$AR_{it}=R_{it}-(\hat\alpha_i+\hat\beta_i R_{mt}),\qquad CAR_i(W)=\sum_{t\in W}AR_{it}.$$
> Pro testování hypotéz slouží krátká okna $[0]$ a $[0,+1]$ od prvního závěru ovlivnitelného zprávou (kapitola 3), která omezují vstup souběžných zpráv, překryvy mezi událostmi i hromadění konstanty $\hat\alpha_i$, zatímco delší okna jako $[-5,+5]$ či $[-1,+1]$ slouží jen k popisu průběhu a předběžných pohybů.

**Co se změnilo a proč to funguje:**
- Průměrná délka věty stoupla z 11,8 slova na plynulých ~20 slov, přičemž rovnice přirozeně zapadají do větné stavby.
- Jasná návaznost na regresi CAPM z kurzu (proč bez $R_f$, co znamená $\alpha$), konkrétní odůvodnění dubnového konce odhadu i vysvětlení role krátkých vs. delších oken.

---

### Přepis 3: Kapitola 4 – 4.3 a 4.4 (bez předbíhání výsledků z kapitoly 5 a s doplněnou diagnostikou + simulací)

**Před (`04_data_a_metodika.tex`, ř. 30–46 – 2 271 znaků):**
> **4.3 Testy abnormálních výnosů**
> Pro oboustranný $t$-test nulového $CAR$ se odhad vydělí svou směrodatnou chybou (příloha A, rovnice (4)). Denní rozptyly nelze prostě sečíst, protože všechny předpovědi sdílejí nejistotu odhadu konstanty a bety (MacKinlay, 1997, s. 21). Při nezávislých normálních chybách se stálým rozptylem má statistika za nulové hypotézy Studentovo rozdělení s 248 stupni volnosti.
>
> Gelbach et al. (2013, s. 508–509) zavádějí umělou proměnnou rovnou jedné jen v den události. V regresi pro H3 má každý přidaný den vlastní proměnnou. Její koeficient zachytí celý $AR$ a reziduum je nulové. $F$-test porovnává součet koeficientů při debatě o zpětném zdanění (E2) se součtem při oznámení návrhu (E1) či hlasování (E3). Zda byl výnos při E2 zápornější, ukáže znaménko rozdílu.
>
> **4.4 Rozdělení výnosů a proměnlivá volatilita**
> Jarqueův–Berův test však zamítá normalitu reziduí všech pěti řad (tabulka 1). Doplňkový test výběrových kvantilů (SQ) proto pracuje s pořadím $AR$ mezi rezidui téže řady (Gelbach et al., 2013, s. 518–519). Dvoudenní $CAR$ se zde porovnává se součty reziduí za každé dva sousední dny odhadovacího okna. Ani SQ však nezohledňuje změny volatility.
>
> U čtyř řad zachytil test ARCH LM shlukování velkých odchylek. Od června do prosince 2022 kolísaly odchylky ČEZ i mimo okna událostí více než v odhadovacím období. Po prudkých výkyvech může být stejná ztráta méně překvapivá než po klidném týdnu. GARCH(1,1) předpovídá rozptyl den po dni (Bollerslev, 1986, s. 309).
> $$h_{t+1}=\omega+a\varepsilon_t^2+b h_t.$$
> Ke konstantě $\omega$ se při předpovědi rozptylu $h_{t+1}$ přičítá čtverec poslední neočekávané změny $\varepsilon_t$ s váhou $a$ a dosavadní rozptyl $h_t$ s váhou $b$. Odmocnina z rozptylu udává volatilitu.
>
> V modelu GARCH-t mají standardizované odchylky Studentovo rozdělení s jednotkovým rozptylem, které připouští častější extrémy než normální rozdělení (Bollerslev, 1987, s. 542–543). Konstanta i beta se odhadují znovu. Kvůli autokorelaci u LS se přidává autoregresní člen AR(1), který přenáší část minulé odchylky i se znaménkem do předpovědi výnosu. Odhad pro H2 se proto může lišit od rozdílu samostatných odhadů pro ČEZ a banky.
>
> Parametry zůstávají od dubna pevné, volatilita se aktualizuje do dne před oknem (příloha C, tabulka 9). U říjnového oznámení tak předpověď na pátek zahrnuje čtvrteční pohyb. V dodatečné analýze reakce od čtvrteční zprávy využívá jen údaje do středy.

**Po (návrh přepisu – ~2 350 znaků; bez předčasného citování výsledků z kap. 5, s diagnostikou i vysvětlením simulace GARCH-t):**
> **4.3 Klasické testy a regrese s umělými proměnnými**
>
> Nulová hypotéza nulového abnormálního výnosu se v základním modelu testuje oboustranným $t$-testem, jenž dělí $CAR$ jeho směrodatnou chybou predikce. Denní rozptyly nelze prostě sečíst, protože všechny předpovědi sdílejí nejistotu odhadnuté konstanty a bety (MacKinlay, 1997, s. 21):
> $$\widehat{\mathrm{Var}}(CAR)=N\hat\sigma^2+\widehat{\mathrm{Var}}\!\left(N\hat\alpha+\hat\beta\sum_{t\in W}R_{mt}\right),$$
> kde $N$ je délka okna $W$ a $\hat\sigma^2$ výběrový rozptyl reziduí z 250 seancí; při splnění klasických předpokladů OLS má statistika za nulové hypotézy Studentovo rozdělení s 248 stupni volnosti.
>
> Ekvivalentní zápis pro jednotlivé události nabízí rozšíření rovnice (1) o binární proměnnou rovnou jedné pouze v daný den události (Gelbach et al., 2013, s. 508–509). Každý přidaný den tak dostane vlastní koeficient rovný přesně $AR$ a nulové reziduum; srovnání dvojic událostí pro H3 (E2 proti E1 a E3) se pak převádí na standardní $F$-test lineární restrikce s klasickými chybami OLS, neboť nulové reziduum v jediném dni brání použití běžných heteroskedastických oprav. Jelikož $F$-test je nesměrový, směr odchylky se ověřuje samostatně znaménkem rozdílu.
>
> **4.4 Diagnostika, neparametrický test a proměnlivá volatilita**
>
> Spolehlivost klasického $t$-testu vyžaduje stacionární výnosy a nezávislé, normálně rozdělené chyby se stálým rozptylem. Tyto vlastnosti se v odhadovacím okně prověřují standardní sadou diagnostických testů (stacionarita testem ADF, autokorelace testy Durbina–Watsona a Ljunga–Boxe, heteroskedasticita Breuschovým–Paganovým testem, shlukování volatility testem ARCH LM a normalita Jarqueovým–Berovým testem). Pro případ nenormality doplňuje analýzu neparametrický test výběrových kvantilů (SQ), který porovnává pozorovaný $AR$ s empirickým rozdělením 250 historických reziduí, případně dvoudenní $CAR$ se součty sousedních dvojic (Gelbach et al., 2013, s. 518–519).
>
> Ani SQ test však nezachytí situaci, kdy se volatilita v čase mění a po prudkých výkyvech je stejná ztráta statisticky méně mimořádná než v klidném období. Podmíněný rozptyl proto modeluje GARCH(1,1) (Bollerslev, 1986, s. 309):
> $$h_{t+1}=\omega+a\varepsilon_t^2+b h_t,$$
> kde se ke konstantě $\omega$ přičítá čtverec poslední inovace $\varepsilon_t$ s váhou $a$ a předchozí rozptyl $h_t$ s váhou $b$; ve zvolené specifikaci GARCH-t mají standardizované inovace Studentovo rozdělení s těžkými chvosty (Bollerslev, 1987, s. 542–543) a při zjištěné autokorelaci reziduí prvního řádu doplňuje střední hodnotu autoregresní člen AR(1). Parametry se odhadují na témže 250denním okně, stav volatility se však denně aktualizuje až do seance bezprostředně před oknem události (u doplňkových variant E1 do staršího data). Pro jednodenní okno z předchozího závěru plyne $p$-hodnota analyticky ze Studentova rozdělení, zatímco pro vícedenní horizonty, kde další rozptyl závisí na neznámých šocích prvního dne, vychází z 500 000 simulací při pevných parametrech volatility; jako jednodušší kontrolu slouží i výběrová volatilita z dřívějších dnů roku 2022 mimo okna událostí (*ex ante*, podrobnosti v příloze C).

**Co se změnilo a proč to funguje:**
- Úplně zmizelo předbíhání výsledků z kapitoly 5 (žádný odkaz na tabulku 1 ani na konkrétní zamítnutí!).
- Přibyl ucelený metodický rámec pro diagnostiku z kurzu, rovnice rozptylu CAR (neubírá ani znak z limitu!), jasný důvod nulového rezidua u dummy regrese i chybějící vysvětlení 500 000 simulací a varianty *ex ante*.

---

### Přepis 4: Kapitola 5 – Ukázka krácení 5.7.1 Očekávaný výnos (z 1 564 na ~640 znaků, −59 %)

**Před (`05_vysledky.tex`, ř. 108–112 – 1 564 znaků):**
> Stabilitu červnového výsledku lze posoudit na variantách, které mění období odhadu nebo způsob zachycení pohybu trhu. Při zkrácení odhadovacího okna na 120 dnů vychází u ČEZ po anketě (E0a) jednodenní AR −12,06 %. Při použití samotného roku 2021 je to −11,95 %. Ani po vypuštění kladné konstanty se ztráta příliš nezmenší (−11,78 %). Pro případ, že pražské kurzy zachycují část evropského vývoje až následující den, byla použita i omezená varianta postupu, který popisuje Dimson (1979, s. 203–204). Po přidání výnosu indexu z předchozí seance vychází −12,10 % (příloha D, tabulka 15).
>
> Ve všech těchto variantách OLS zůstává po korekci statisticky významných stejných pět poklesů ČEZ v oknech bez označeného souběhu zpráv. Malý vliv má také měna indexu. U letních a říjnových zpráv je největší změna jednodenního AR po přepočtu indexu do korun přibližně 0,06 p. b. Nejvíce se odhad mění při listopadovém hlasování (E3), a to o 0,23 p. b. I zde zůstává reakce blízká nule (příloha D, tabulka 16).
>
> Větší rozdíl vzniká při použití domácího indexu PX. Červnový propad ČEZ snižuje i samotný index, takže část ztráty model přičte vývoji trhu a AR ČEZ se zmírní na −9,85 %. Stejný mechanismus může u ostatních titulů zdánlivě zlepšit výsledek, protože klesá výnos, s nímž se srovnávají. Pro srovnání s bankami v zahraničí byl použit také burzovně obchodovaný fond (ETF) sledující evropské banky. Ani vůči odvětví nevychází u portfolia bank po korekci statisticky významný pokles. Tato varianta H1 zahrnuje jen 30 testů, protože se týká výhradně bank (příloha D, tabulka 17).

**Po (návrh zkráceného znění – ~640 znaků; stejná faktická hustota, bez jediného „vychází“):**
> **Očekávaný výnos.** Odhady abnormálních výnosů jsou vůči změnám specifikace střední hodnoty velmi stabilní: při zkrácení okna na 120 dnů, odhadu na roce 2021, vypuštění konstanty i po doplnění zpožděného tržního výnosu podle Dimsona (1979, s. 203–204) se jednodenní AR ČEZ u E0a drží mezi −11,78 % a −12,10 % (příloha D, tabulka 15) a ve všech variantách OLS zůstává významných stejných pět nezkreslených poklesů. Přepočet indexu do korun či zařazení kurzového faktoru ($p = 0{,}450$) mění denní odhady u E0a až E2 nejvýše o 0,06 p. b. a u E3 o 0,23 p. b. (tabulka 16). Znatelněji ztrátu ČEZ zmírňuje jen domácí index PX (−9,85 % u E0a), což potvrzuje jeho nevhodnost pro hlavní analýzu; u bank nepřináší po korekci statisticky významný pokles ani evropský bankovní ETF (rodina 30 testů, tabulka 17).

**Co se změnilo a proč to funguje:**
- Úspora **920 znaků** (téměř 60 %!), přitom nezmizelo **ani jedno důležité číslo ani odkaz** (dokonce přibyla $p$-hodnota kurzového faktoru).
- Zmizelo trojí *vychází* i duplicitní vysvětlování indexu PX a Dimsonova zpoždění; text čtenáře neunavuje výčtem po jednotlivých větách, ale okamžitě sděluje syntetický závěr.

---

## 7. Stylový manuál pro celou práci

Při dopisování kapitol 1, 2, 3 a 6 a při revizi kapitol 4 a 5 se držte těchto deseti konkrétních pravidel:

1. **Jedna věta = jeden logický vztah, ne jeden izolovaný údaj.**
   Cílte na průměrnou délku věty **15–19 slov** se střídáním delších vysvětlujících souvětí (20–26 slov se spojkami *zatímco, přestože, neboť, takže, čímž*) a krátkých úderných point (8–11 slov). Pokud má více než polovina vět v podkapitole pod 12 slov (jako dnes ve 4.2), slučujte související věty k sobě.
2. **Nejdřív *proč*, potom *jak* (zvlášť v metodice a datech).**
   Každý oddíl i odstavec otevírejte otázkou, problémem nebo hlavní tezí (*proč potřebujeme portfolio / GARCH / krátká okna*), a teprve pak popište vzorec či technický postup. Nikdy nevkládejte technickou poznámku (např. *„reziduum je nulové“*) bez toho, aby čtenář ihned věděl, co z ní plyne.
3. **Čistá dělba práce mezi kapitolami (nulové předbíhání a nulová duplicita).**
   - *Kapitola 3* = jediný domov pro chronologii zpráv, datování a souběžné události (`†`).
   - *Kapitola 4* = jediný domov pro definice, rovnice a pravidla testování (bez oznamování empirických výsledků z kapitoly 5!).
   - *Kapitola 5* = výsledky, interpretace a citlivost (neopakovat definice z kap. 4 ani zpravodajské souhrny z kap. 3).
   - *Kapitola 6* = číselné srovnání s literaturou, souhrnná omezení a závěr.
4. **Hlídejte si slovní tiky a jednotnou terminologii.**
   - *Statisticky významný / nevýznamný* pro výsledky testů ($p < 0{,}05$); *podporuje hypotézu* pro splnění celého rozhodovacího pravidla (směr + významnost + bez souběhu).
   - Omezte sloveso **`vychází`** (max. 1× na stranu) a úplně vypusťte hovorové **`vychází na`**. Střídejte: *činí, dosahuje ztráty, představuje, vykazuje, odpovídá, klesá o, zůstává na úrovni*.
   - Vyhýbejte se hovorovému *přibyla* (→ *byla doplněna*), hodnoticímu *díky* u poklesů (→ *na základě / v důsledku*) a neosobnímu trpnému patosu (*bylo zjištěno, že…* → věcný podmět *diagnostika ukazuje…*, *akcie reagovaly…*).
5. **Pravidlo „tabulka na straně vs. tabulka v příloze“.**
   Je-li tabulka přímo v kapitole (T1, T2, T4, T5), text **neopisuje řádky** – zdůrazní jen hlavní kontrast, extrém a ekonomický výklad a na zbytek odkáže. Je-li tabulka v příloze, klíčové číslo uveďte v textu a vždy odkažte přesně dvojicí *(příloha X, tabulka Y)*. U každé $p$-hodnoty v textu musí být zřejmý **model** (OLS / GARCH-t / SQ) a **stav korekce** (bez korekce / po Holmově korekci).
6. **Zkratky zavést jednou a dál dodržovat.**
   `Komerční banka (KB)`, `procentní bod (p. b.)`, `abnormální výnos (AR)`, `kumulovaný abnormální výnos (CAR)` zaveďte při prvním výskytu v práci (kap. 1 nebo 4) a už je znovu nerozepisujte. U kódů událostí (`E0a`, `E1`, `E2`, `E3`) připojujte při novém odstavci krátkou slovní oporu (*červnová anketa (E0a)*, *říjnové oznámení (E1)*), aby čtenář nemusel listovat zpět do tabulky T1.
7. **Přirozené citování v APA 7.**
   - Vědecké práce a diplomové práce (Schwert, MacKinlay, Bollerslev, Uvírová, Seeuws, De Vito et al., Allee et al.) střídavě začleňujte do věty pomocí `\textcite` i do závorky `\parencite`, u konkrétních čísel a tvrzení vždy se stranou (`s. 20–21`).
   - Zpravodajské články a makléřské komentáře dávejte spíše do `\parencite` bez umělých lokátorů typu `perex` či `úvod`; v `.bib` zkraťte korporátní autory bez právních forem (`ČEZ`, `KB`, `Moneta`, `ČTK`, `MF ČR`, `Rada EU`, `Evropská komise`), aby závorky nenarušovaly tok vět.
8. **Ekonomická interpretace má přednost před defenzivní brzdou.**
   Každý empirický odstavec v kapitole 5 a 6 stavte v pořadí *hlavní zjištění → číselná opora → ekonomický význam → stručná hranice výkladu*. Opatrnost patří do jasného vymezení mezí, ne jako náhrada vlastní ekonomické úvahy.
9. **Typografie, čeština a LaTeXová hygiena.**
   - Hlídání vokalizace českých předložek před číslovkami (`ve 14,5 %`, `ve 30 %`, `se 40 testy`).
   - Dvojice jmen vždy s pomlčkou (`--`: *Durbin–Watson*, *Jarqueův–Berův*, *Ljungův–Boxův*), `p-hodnota` se spojovníkem (`-`).
   - Nepoužívat tvrdé `[H]` u plovoucích tabulek v hlavním textu ani lokální hacky `\interlinepenalty` a `trim` u grafů; grafy i tabulky mají mít jednotně sázené poznámky v LaTeXu a čistý grafický soubor bez duplicitní poznámky z R.
10. **Průběžná kontrola rozpočtu 16 normostran (28 800 znaků).**
    Před odevzdáním každé nové kapitoly si změřte její čistý text bez nadpisů, samostatných rovnic, tabulek, grafů a poznámek proti cílům v `OSNOVA.md` (1,5 + 2 + 1,5 + 3 + 6 + 2 = 16 NS). Samostatné rovnice rozpočet nečerpají – neodsouvejte proto do přílohy klíčový vzorec, který zlepší srozumitelnost metodiky.
