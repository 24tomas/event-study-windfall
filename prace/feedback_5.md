# Zpětná vazba po revizi citací (kolo 5)

Tento posudek hodnotí rukopis v revizi po commitu `c727fdc` (*Opravy citací podle auditu*) a po drobných přímých redakčních úpravách zdokumentovaných v `prace/zmeny_antigravity.md`. Zahrnuje nezávislou kontrolu všech citací proti původním dokumentům (Část A), posouzení pokroku a přetrvávajících slabin napříč prací (Část B), návrhy větších změn s ukázkami „před a po“ (Část C) a přesné zadání toho, co musí nést dosud nenapsané kapitoly 1 a 6 (Část D).

---

## Část A: Kontrola oprav z auditu a re-audit všech citací

### 1. Souhrn re-auditu

Po commitu `c727fdc` bylo znovu ověřeno všech **82 explicitních výskytů citací** v kapitolách 2–5 a v aktivní části příloh (`prilohy.tex`), představujících **57 unikátních klíčů** v `prace/literatura.bib` (nárůst z 68 výskytů / 51 klíčů v kole 4 díky doplnění citací chybějících datových zdrojů, událostí a parametrů):

- **Přímo ověřeno proti původnímu dokumentu:** **73 výskytů** (49 unikátních zdrojů — včetně nově přidaného publikovaného PDF `capelle-blancard2017.pdf` a 7 nově stažených živých URL: `tomanek2021`, `fio2022g`, `fiodividendy_bez_roku`, `pse_px`, `yahoo_exv1`, `yahoo_exsa`, `yahoo_eurczk`; u `moneta2023` byla výroční zpráva ověřena v lokálním PDF, nové URL `investors.moneta.cz/financni-vysledky` vrátilo HTTP 403).
- **Nelze přímo otevřít (paywall / WAF / SSL):** **9 výskytů** (6 unikátních zdrojů: `patria2022` 3× kvůli SSL chybě serveru, `rada2022b` 2× kvůli AWS WAF na EUR-Lex, `investing_bez_roku` 1× kvůli Cloudflare 403, `bollerslev1986`, `bollerslev1987`, `holm1979` po 1× bez lokálního PDF — ověřeno sekundárně/bibliograficky; `martins2025` má plný text za paywallem, ale citovaný veřejný abstrakt byl otevřen přímo).

**Výsledek kontroly oprav z `c727fdc`:**

| Původní nález z `audit_citaci.md` | Stav po `c727fdc` | Poznámka |
|---|---|---|
| `cez2023` `s. 20` → `s. 16` (`05:75`, `prilohy:137`) | **Vyřešeno** | Na obou místech správně tištěná s. 16. |
| Autoři `fio2022` (M. Chudoba) a `fio2022e` (L. Král) | **Vyřešeno** | Správně v `.bib` i v sazbě APA 7; v `05:48` jsme upravili text z „přehled Fio banky“ na „přehled trhu“, aby neladil špatně s `(Chudoba, 2022)`. |
| `patria2022` (`Patria.cz` vs. `Redakce Patria.cz`) | **Vyřešeno** | V `.bib` i v seznamu pod P jako `Patria.cz`. |
| Potlačené rozepisování zkratek (`main.tex:22`) | **Vyřešeno** | `biblatex-apa` nyní při první citaci korektně rozepisuje ČTK, MF ČR, PSP ČR, KB a Monetu; jednorázové instituce (BCPP, Rada EU, Senát PČR, Erste Group) se tisknou plným názvem. |
| `Schwert` zařazený až za `Senát` + velké `Čl.` | **Vyřešeno** | `sortname = {Scwert, G. William}` a formát `eid` opravily obě vady (`čl. 111670`). |
| `capelleblancard2017` (verze 2013 vs. 2017, s. 3, hypotéky) | **Vyřešeno** | V `literatura/pdf/` je nově uložen skutečný publikovaný článek `capelle-blancard2017.pdf` (*Review of Finance*, 2017, 21(3), 1023–1046). Závěr v `02:15` přesně odpovídá odd. 5 (s. 1041). |
| `gelbach2013` smíchaný s vlastní úvahou (`04:37`, `04:50`) | **Vyřešeno** | Citace nyní čistě odděleny před vlastní poznámkou o nulovém reziduu a dvoudenním CAR v SQ. |
| `ctk2022a` (19. 8.), `mf2022` vs. `mf2022b`, `rada2022b` | **Vyřešeno** | Věcně přesné; `mf2022` má `titleaddon` o aktualizaci 13. 12. 2022 a zmizela z věty o ČEZ (`03:9`); `mf2022b` rozdělena na `s. 4` a `s. 5`; `rada2022b` má Úřední věstník EU. |
| `pse2020` (chyběl náhodný konec aukce) → `tomanek2021` | **Vyřešeno** | Nově staženo a ověřeno: Tománek (31. 12. 2021, Fio) výslovně uvádí závěrečnou aukci 16:10–16:15 s randomizací (od 30. 11. 2020). |
| Graf 1 (`18.–20. 5.` a ex-date ČEZ `1. 7.`) | **Vyřešeno** | Nově staženo a ověřeno: `fio2022g` (19. 5. 2022, s. 1–2) hlásí včerejší (18. 5.) růst ČEZ +8 % po zprávě o dělení; `fiodividendy_bez_roku` potvrzuje `ČEZ 48,00 CZK`, `ex-date BCPP 01.07.2022`. |
| Chybějící datové zdroje (`PX`, `EXV1.DE`, `EXSA.DE`, `EURCZK=X`, obecný `Yahoo Finance`) | **Vyřešeno** | Všechny 4 nové URL ověřeny (HTTP 200), `urldate` sjednocen na skutečný den stažení `2026-12-11`, tickery zapsány v `prilohy.tex:127–129`. |
| `seeuws2025` (chybějící s. 12 a citace u výsledku), `marek2020`, `binder1985`, `schwert1981` v kap. 5, `senat2022` | **Vyřešeno** | `seeuws2025` má nyní obecné vymezení bez strany a konkrétní výsledek s `[s.~27]`; `senat2022` má `[s.~33]`; zbytek v souladu s novým pravidlem 7. |
| **NOVÁ CHYBA v `c727fdc`: `02:13` `\parencite[s.~412]{chronopoulos2019}`** | **Opraveno přímo v části B** | Lokální PDF je nestránkovaný obtah (`xxx–xxx`), na str. 1 (abstrakt = s. 412) navíc „čtyři banky“ vůbec nestojí. Opraveno na `[tab.~\mbox{1--2}]` (kde stojí 4 dotčené banky i CAAR −5,7 % / −5,2 %). |
| **Vlastní výpočet `5 až 7 %` v `02:17` neoznačený jako vlastní** | **Opraveno přímo v části B** | Doplněno *„podle vlastního přepočtu“*, aby bylo zřejmé, že z `raska2022` pochází jen 25–34 mld. Kč. |
| **Anachronismus a nadhodnocení `uvirova2024` v `02:17`** | **Otevřeno (viz níže a Část C)** | Vyžaduje zásah do argumentace H2, proto neprovedeno přímo v části B. |
| **`03:29` chybějící `hadrousek2022` vedle `rada2022b`** | **Drobnost** | `hadrousek2022` je citován už na ř. 9 téže kapitoly; v `03:29` je proto únosné, byť dvojcitace by byla formálně úplnější. |
| **Neoficiální URL v `.bib`: `seeuws2025` (Google Drive) a `komise2022a` (irské zastoupení EK)** | **Nevyřešeno v `c727fdc`** | Nadále doporučuji ověřit repozitář Ghent University (`lib.ugent.be`) a hlavní Press Corner EK. |

### 2. Kontrola pravidla 7 ve `STYL.md` (čísla stran) a jeho skrytá slabina

V rukopisu po `c727fdc` (a po opravě `chronopoulos2019` na `tab. 1–2`) nese lokátor **15 z 82 citací** — a všech 15 nyní formálně odpovídá pravidlu 7:
- Konkrétní čísla a parametry: `chronopoulos2019` (`tab. 1–2`, 4 banky a ~5 %), `allee2024` (`s. 2–3`, 27 firem a 6–7 %), `seeuws2025` (`s. 27`, kladný výsledek $t$-testu v tab. 5.5), `mf2022b` (`s. 4` parametry a rozsah odvětví 2×; `s. 5` rozdělení 85 / 50 / 33 mld. Kč), `senat2022` (`s. 33`, hlasování č. 5 a konec schůze 17:48), `mackinlay1997` (`s. 21`, konkrétní rozklad rozptylu CAR), `cez2023` (`s. 16`), `kb2023` (`s. 46`), `moneta2023` (`s. 100`, každá 2×).
- Právní předpis: `rada2022b` (`čl. 6 a 14`).
- Všech ostatních 67 výskytů jsou obecné metody/závěry nebo webové zprávy bez strany (u jednostránkového PDF `kb2021` je vynechání `s. 1` v pořádku).

**Nezávislá výhrada k samotnému pravidlu 7 (`STYL.md`):**
Pravidlo 7 obsahuje větu *„Z článku, od kterého máme jen rukopis nebo abstrakt, se cituje obecné zjištění bez strany.“* Formálně to uklidilo nepěkné poznámky `rukopis, s. 2–7` a `abstrakt` z textu, **věcně a z hlediska akademické poctivosti APA 7 to však problém jen zakrývá** ve dvou případech:
1. **`martins2025` (`02:15`):** Plný text článku z roku 2025 jste stále nečetl (máte jen veřejný abstrakt na Springeru). Odebráním slova `abstrakt` z citace v textu zmizela transparentnost, takže čtenář i oponent nabudou dojmu, že jste pracoval s celým článkem. Přes knihovnu VŠE (SpringerLink) lze PDF pravděpodobně stáhnout — a pokud ne, zvažte, zda `martins2025` vůbec potřebujete (stejnou italskou událost už kvalitně pokrývají De Vito et al., 2023).
2. **`devito2023` (`02:13`) a `chronopoulos2019` (`02:13`):** U obou máte v `literatura/pdf/` jen přijatý rukopis / korekturní obtah (`xxx–xxx`), v seznamu literatury ale uvádíte publikovaná vydání Elsevieru (*Economics Letters* 233; *Finance Research Letters* 28). Obojí je dostupné přes ScienceDirect (VŠE má přístup); před odevzdáním doporučuji stáhnout finální PDF (stejně skvěle, jako jste to udělal u `capelle-blancard2017.pdf`!) a ověřit shodu tabulek 1–2 u Chronopoulose i závěrů u De Vita et al.

### 3. Podrobný rozbor dvou speciálně označených míst v kapitole 2 (`02:17`)

#### A) Věta o snižování základu daně bank osvobozenými výnosy státních dluhopisů (`uvirova2024`)

Současné znění (`02:17`):
> *„Banky však mohly základ daně snižovat osvobozenými výnosy státních dluhopisů (Uvírová, 2024), zatímco na výrobce elektřiny mířil i evropský strop příjmů (kapitola 3). H2 proto u ČEZ předpokládá zápornější reakci.“*

Přímá kontrola proti `literatura/pdf/zaverecna_prace-2.pdf` (tištěné s. 67–71, odd. 3.5.6 a tab. 7) odhaluje **dva závažné problémy**:

1. **Anachronismus (look-ahead bias) v motivaci hypotézy H2.** Věta stojí uvnitř *ex ante* zdůvodnění hypotézy H2, která předpovídá reakce akcií v **říjnu 2022**. Uvírová (2024, obhájena v lednu 2024) však popisuje taktiku bank **zpětně** na základě roku 2023 (*„Vzhledem k tomu, že windfall tax byla uvalena na bankovní sektor až s příchodem roku 2023, banky tak měly čas si rozmyslet…“*, s. 67; *„Banky zvýšily objemy držených státních dluhopisů…“*, s. 68; opírá se o publikaci ČNB z roku **2023**). Nepředkládá žádný důkaz, že investoři na burze již v říjnu 2022 s takovým snížením základu daně počítali. Dokonce i vaše vlastní `OSNOVA.md` (ř. 73) před tím výslovně varovala: *„Uvažované možnosti bank snížit daňovou povinnost na s. 67–69 využij jako možné vysvětlení rozdílů mezi firmami. Pro tvrzení o očekáváních v roce 2022 potřebuješ dobové prameny.“* Tato pojistka byla při psaní kapitoly 2 porušena.
2. **Přecenění důkazní síly zdroje a daňověprávní zjednodušení.** Tabulka 7 u Uvírové (s. 69, *„Modelový příklad vlivu státních dluhopisů“*) je pouhá **ilustrativní modelová kalkulace** postavená na datech Erste Group za rok 2022, nikoli empirický důkaz skutečného výnosu daně — sama autorka na s. 71 přiznává, že finální výsledky odvodu za rok 2023 v době psaní ještě nebyly zveřejněny. Navíc český zákon o daních z příjmů sice osvobozuje úrokové výnosy ze státních dluhopisů členských států EU/EHP, ale současně neumožňuje odečíst náklady přímo související s osvobozenými příjmy; v praxi k nízkému výnosu bankovní WFT v roce 2023 přispěl vedle dluhopisů i růst úrokových nákladů na vklady a pokles čistých úrokových marží oproti mimořádnému roku 2022.

**Doporučení:** Odkaz na Uvírovou (2024) a mechanismus státních dluhopisů **přesunout do kapitoly 6 (Diskuse)** jako možné *ex post* vysvětlení, proč byla reakce bank slabá, anebo v kapitole 2 formulovat H2 poctivě na základě rozdílů znatelných již v roce 2022 (viz přepis v Části C).

#### B) Výpočet „5 až 7 % tržní hodnoty ČEZ“ (`02:17`)

- **Numerické ověření:** Komentář `raska2022` (6. 10. 2022, 22:43) odhaduje WFT ČEZ za rok 2023 na **25 až 34 mld. Kč** (procento tržní hodnoty neuvádí). Podle `output/tables/ekonomicka_velikost.csv` činila tržní kapitalizace ČEZ před E1 ke dni 6. 10. 2022 **501,68 mld. Kč** (ke dni 5. 10. před únikem **475,04 mld. Kč**). Podíl tedy činí $25/501{,}68 = 4{,}98\,\%$ až $34/501{,}68 = 6{,}78\,\%$ (vůči 5. 10. pak $5{,}26\,\%$ až $7{,}16\,\%$) — **rozpětí 5 až 7 % matematicky sedí**.
- **Označení vlastního výpočtu:** Před mojí úpravou stálo `\parencite{raska2022}, tedy asi s 5 až 7 %…`, což čtenář snadno připsal Fio bance. V části B jsem proto doplnil **„podle vlastního přepočtu 5 až 7 % tehdejší tržní hodnoty“**.
- **Důležitá ekonomická poznámka (pro kap. 2 nebo 6 a k obhajobě):** Odhad 25–34 mld. Kč se týkal **pouze jediného roku (2023)**, zatímco daň byla představena na **tři roky (2023–2025)**. Podíl 5–7 % je proto **spodní hranicí** celkové tříleté zátěže (pokud by investoři čekali kladný odvod i v letech 2024–2025, současná hodnota zátěže by byla vyšší — což mimo jiné vysvětluje, proč už červnový jednodenní propad ČEZ činil 11 % kapitalizace!). Na obhajobě se na rozdíl mezi jednoletým odhadem 5–7 % a tříletou daní může vyučující zeptat — vyplatí se to jednou frází zmínit („jen za první rok platnosti daně“).

---

## Část B: Otevřená zpětná vazba na práci jako celek

### Co se od 4. kola výrazně zlepšilo

1. **Citační a bibliografická disciplína skočila o třídu výš.** Oprava strany u ČEZ, doplnění jmenovitých autorů reportů, korektní APA 7 rozepisování korporátních zkratek bez manuálního potlačování, abecední zařazení Schwerta, stažení publikovaného `capelle-blancard2017.pdf` i doložení všech datových zdrojů (včetně PX, EXV1.DE, EXSA.DE, EUR/CZK) udělaly ze seznamu literatury reprezentativní část práce.
2. **Kapitoly 3 a 4 už tvoří pevný, věcný páteřní text.** Po odstranění duplicit, nepřesností u srpnových zpráv a smíchaných citací u Gelbacha et al. (2013) působí obě kapitoly disciplinovaně, čitelně a metodicky ukotveně.
3. **Sazba a vizuální hygiena:** `main.pdf` se překládá s nulou chyb, nulou varování a nulou přetečení; zbytečná poloprázdná strana před kapitolou 4 zmizela.

### Co práci dál brzdí (nezávislý pohled na text, osnovu i stylový manuál)

1. **Křehké zdůvodnění H2 v `02:17` (viz výše):** Kombinace jednoletého odhadu pro ČEZ, přiznané absence odhadu pro banky a retrospektivní diplomky Uvírové (2024) z roku 2024 působí jako *post hoc* hledání důvodů pro H2. Pokud na obhajobě oponent otevře `zaverecna_prace-2.pdf` na s. 67–71, anachronismus okamžitě odhalí. Navíc věta *„Srovnatelný odhad pro KB a Monetu chybí“* zní trochu bezradně — v říjnu 2022 přitom MF odhadovalo 33 mld. Kč za **všech šest velkých bank dohromady**, zatímco u ČEZ šlo o dominantní část z 50 mld. Kč za energetiku, k čemuž přistupoval evropský cenový strop na výrobce elektřiny. Sám tento strukturní rozdíl (plus zmínka, že u bank existují účetní a bilanční možnosti řízení základu daně obecně, bez anachronického přisuzování Uvírové do roku 2022) obstojí lépe.
2. **Napětí kolem H3 napříč prací:** Kapitola 2 (`02:23`) staví H3 ambiciózně jako hlavní přemostění mezi Uvírovou a Seeuwsem (*„Obě zjištění vedou k H3, podle níž neoficiální zprávy vyvolaly zápornější reakci než oficiální kroky“*). V kapitole 5 (`05:64–66`) ale čtenář zjistí, že formální rodina H3 zahrnuje **pouze jedinou neoficiální událost (E2)**, která je navíc celá znehodnocená obratem vlády v tentýž den, takže ze 16 $F$-testů vlastně nejde vyvodit nic obecného! Tuhle disproporci musí vyvážit už **kapitola 1** (předem otevřeně říct, že formální kontrast H3 je exploratorní a opírá se o jedinou společnou neoficiální zprávu E2, zatímco u ČEZ lze popisně srovnávat i červnovou/srpnovou debatu s listopadovým hlasováním) a **kapitola 6** (čestně uzavřít, proč design neumožnil H3 plně rozhodnout).
3. **Asymetrie modelu GARCH-t v placebo testech je klíčová otázka k obhajobě:** V kapitole 4 (`04:66`) píšete, že se GARCH-t stal rozhodujícím modelem *„po diagnostice a placebo testech“*. V kapitole 5 (`05:121–123`) ale férově přiznáváte, že u portfolia bank (kvůli $b \approx 0$) a u rozdílové řady LS má GARCH-t **vyšší** podíl falešných zamítnutí v placebo dnech (`11,6 %`) než klasický OLS (`8,7 %` u bank)! To je naprosto legitimní empirický nález, ale bez explicitního vyhodnocení v kapitole 6 si oponent okamžitě rýpne: *„Proč jste povýšil GARCH-t na rozhodující model i pro H2 (řada LS), když u ní placebo testy kalibraci nezlepšily?“* Odpověď (že u LS roste volatilita právě kvůli ČEZ, u E1 skočil čtvrteční spread, zatímco u bank závěr H1 na volbě modelu nezávisí) patří výrazně do kapitoly 6.
4. **Kapitola 2 je rytmicky nejtrhanější a místy zůstává nedořečená:**
   - Průměrná délka věty je v kap. 2 jen ~15 slov (zhruba třetina vět pod 12 slov oproti 12–20 % v kap. 3–5). Řada vět má stejnou konstrukci „tvrzení. krátká brzda.“ (*„Ani ony však nemusí nést celý náklad.“*, *„Na českou daň ze zisku nelze tento výsledek přenést přímo.“*, *„Srovnatelný odhad pro KB a Monetu chybí.“*).
   - Zejména poslední věta v `02:15` (*„Na českou daň ze zisku nelze tento výsledek přenést přímo.“*) visí ve vzduchu — čtenář neví **proč**. Přitom přímo ve vašem nově staženém PDF `capelle-blancard2017.pdf` (příloha A, s. 1043) autoři explicitně dokazují, že daň z **aktiv/úvěrů** přímo zvyšuje mezní náklady úvěrování, zatímco daň ze **zisku** v jejich modelu optimální úrokovou sazbu nemění! Stačí přidat jedinou krátkou větu nebo vedlejší větu a z prázdného varování se stane silný ekonomický argument.
5. **Tříštění citací `Yahoo Finance (b. r.-a)` až `(b. r.-d)` v hlavním textu:** V `04:7` stojí `(Yahoo Finance, b. r.-b)` a v `05:95` `(Yahoo Finance, b. r.-c)`. Formálně to odpovídá APA 7, čtenářsky to ale působí neohrabaně (čtenář v textu netuší, proč jsou ceny akcií `b. r.-b` a ETF `b. r.-c`, když `b. r.-a` je kurz EUR/CZK zmíněný až v příloze D). Není to chyba — pokud vám to nevadí, můžete to nechat; elegantnější alternativa do finální revize by byla sloučit všechny čtyři řady pod jediný obecný záznam `Yahoo Finance (b. r.)` a v příloze D uvést tabulkový nebo textový seznam všech devíti tickerů (`CEZ.PR` … `EXV1.DE`, `EXSA.DE`, `EURCZK=X`).
6. **Chybějící zavedení zkratky `KB` před `04:3` (dočasné, ale pohlídat!):** Kapitoly 2 a 3 používají `KB` bez rozepsání (spoléhají na kapitolu 1), zatímco `04:3` pak znovu píše `Komerční banku (KB)`. Jakmile napíšete kapitolu 1 a zavedete tam `Komerční banka (KB)` a `MONETA Money Bank (Moneta)`, **nezapomeňte v `04:3` zkrátit `Komerční banku (KB)` na `KB`**, jinak porušíte pravidlo 6 ze `STYL.md`.
7. **Závěrečné krácení kapitoly 5 (~17 240 znaků → cíl ~11 200 znaků podle `OSNOVA.md`):**
   - Rozpočet `OSNOVA.md` (celkem 28 800 znaků = 16 NS) dává smysl, ale po napsání kapitol 1 a 6 bude potřeba z kapitoly 5 ubrat kolem **6 000 znaků** (~35 %).
   - Nezávislé doporučení, *co* pak krátit přednostně, aby neutrpěla ekonomická interpretace:
     - `05:27` (celý odstavec vysvětlující násobení $35 \times 0{,}051 > 1$ u Holmovy korekce — ~500 znaků): zkrátit na jednu větu, zbytek patří do definice Holma v kap. 4 nebo do poznámky přílohy A.
     - `05:58` (rozklad rozdílu −6,47 vs. −7,24 p. b. přes AR(1) o 0,67 p. b. — ~450 znaků): technický detail, stačí jedna věta s odkazem na přílohu C.
     - `05:14–35` (oddíl 5.1): neopisovat u každé události souběžně čísla OLS i GARCH-t pro obě okna, když jsou všechna přímo v tabulce 2 na téže straně (pravidlo 5 `STYL.md`!). Tady leží nejčistších **1 800–2 200 znaků** bez ztráty jediné myšlenky.
     - `05:83` (celý oddíl 5.5 Vyhodnocení hypotéz — ~650 znaků): v krátké 16stránkové práci je mezishrnutí před oddílem 5.6 a před kapitolou 6 částečně redundantní; lze buď zrušit a rozpustit do závěrečného odstavce 5.3 / úvodu 6, nebo zkrátit na 3 věty.
     - `05:91–131` (oddíl 5.6 Citlivost): zkrátit výčet jednotlivých procentních hodnot u robustnosti OLS (`05:91–93`), mechanický popis grafu 2 (`05:104`) a detailní výčet 4 vs. 2 dnů u bank v `05:121` — dalších **1 800–2 200 znaků** úspory při zachování všech závěrů o síle testu a placebo dnech.

---

## Část C: Návrhy větších změn (neprovedené přímo) s ukázkami „před a po“

Následující zásahy mění argumentaci nebo stavbu odstavců, proto jsem je v části B neprovedl přímo a předkládám je ke schválení.

### 1. Přepis `02:17`: Očištění motivace H2 od anachronismu (`uvirova2024`) a zpřesnění jednoletého odhadu ČEZ

**Problém:** Připisuje rok 2022 poznatkům z diplomové práce z roku 2024 a zamlčuje, že 25–34 mld. Kč u ČEZ byl jen jednoletý (2023) odhad z tříleté daně.

**Před (`02:17`, po mé drobné úpravě z části B):**
> Pro H2 je podstatná zátěž vůči hodnotě firmy, ne celkový výnos daně z odvětví. U ČEZ počítal první odhad Fio banky s odvodem 25 až 34 mld. Kč ze zisku roku 2023 (Raška, 2022), podle vlastního přepočtu 5 až 7 % tehdejší tržní hodnoty. Srovnatelný odhad pro KB a Monetu chybí. Banky však mohly základ daně snižovat osvobozenými výnosy státních dluhopisů (Uvírová, 2024), zatímco na výrobce elektřiny mířil i evropský strop příjmů (kapitola 3). H2 proto u ČEZ předpokládá zápornější reakci.

**Po (návrh — bez look-ahead bias, přesnější ekonomická logika, téměř stejný rozsah):**
> Pro H2 je podstatná očekávaná zátěž vůči hodnotě firmy, nikoli celkový výnos daně z odvětví. U ČEZ počítal první odhad Fio banky jen za rok 2023 s odvodem 25 až 34 mld. Kč (Raška, 2022), podle vlastního přepočtu 5 až 7 % tehdejší tržní hodnoty, a to při plánované tříleté platnosti daně. Ačkoli srovnatelný dobový odhad pro jednotlivé banky chybí, odhadovaných 33 mld. Kč za bankovnictví se dělilo mezi šest velkých bank a evropský strop příjmů mířil navíc pouze na výrobce elektřiny (kapitola 3). H2 proto u ČEZ předpokládá zápornější reakci než u portfolia bank.

*(Pozn.: Odkaz na Uvírovou (2024) ohledně osvobozených výnosů státních dluhopisů se pak čistě a bez anachronismu uplatní v kapitole 6 jako ex post dokreslení skutečného vývoje v roce 2023.)*

### 2. Přepis `02:15`: Doplnění důvodu, proč daň ze zisku nelze ztotožnit s maďarskou daní z aktiv

**Problém:** Poslední věta *„Na českou daň ze zisku nelze tento výsledek přenést přímo.“* nechává čtenáře hádat proč, přestože důvod stojí přímo v `capelle-blancard2017.pdf` (s. 1043).

**Před (`02:15`, po mé úpravě z části B):**
> Reakce se přitom liší podle toho, koho daň skutečně zatíží. Po oznámení ve Španělsku a Itálii klesaly z bank eurozóny výrazněji ty přímo dotčené (Martins, 2025). Ani ony však nemusí nést celý náklad. V Maďarsku velké banky kvůli dani z aktiv zdražily domácnostem již běžící hypotéky, sazby nových ani firemních úvěrů však nezvýšily (Capelle-Blancard & Havrylchyk, 2017). Na českou daň ze zisku nelze tento výsledek přenést přímo.

**Po (návrh — spojení dvou krátkých vět a doplnění ekonomického důvodu z téhož zdroje):**
> Reakce se přitom liší podle toho, koho daň skutečně zatíží. Po oznámení ve Španělsku a Itálii klesaly z bank eurozóny výrazněji ty přímo dotčené (Martins, 2025), ani ony však nemusí nést celý náklad. V Maďarsku velké banky přenesly daň z aktiv na domácnosti s již běžícími hypotékami, zatímco sazby nových ani firemních úvěrů nezvýšily; autoři však upozorňují, že daň ze zisku na rozdíl od daně z úvěrů optimální sazby přímo nemění (Capelle-Blancard & Havrylchyk, 2017). Na českou daň z neočekávaných zisků proto nelze tento přenos vztáhnout přímo.

### 3. Přepis `02:23`: Realističtější nastavení očekávání u H3 už v kapitole 2

**Problém:** Současné znění slibuje obecné srovnání neoficiálních a oficiálních kroků bez upozornění, že v roce 2022 jde o malý počet událostí (což pak v 5.3 působí jako náhlé vystřízlivění).

**Před (`02:23`):**
> Obě zjištění vedou k H3, podle níž neoficiální zprávy vyvolaly zápornější reakci než oficiální kroky. Tato práce proto spojuje průběh celé debaty s formálním testováním vůči trhu. Ke KB a Monetě přidává ČEZ, sleduje zprávy od června do listopadu 2022 a zkoumá, nakolik závěry závisí na odhadu volatility.

**Po (návrh):**
> Rozpor mezi popisným obrazem celé debaty a slabou reakcí v den hlasování vede k exploratorní hypotéze H3, podle níž neoficiální zprávy vyvolaly zápornější reakci než pozdější oficiální kroky. Tato práce proto spojuje časovou osu debaty od června do listopadu 2022 s formálním testováním vůči trhu, ke KB a Monetě přidává ČEZ a zkoumá, nakolik závěry závisí na odhadu volatility.

---

## Část D: Co musí obsahovat nenapsané kapitoly 1 a 6, aby celek fungoval

### Kapitola 1: Úvod a hypotézy (cíl cca 2 200 znaků)

Kapitola 1 má v současném rukopisu **čtyři povinné úkoly**, na které se kapitoly 2–5 již spoléhají:

1. **Zavést všechny klíčové názvy a zkratky firem hned napoprvé:**
   - Poprvé plným názvem uvést **ČEZ**, **Komerční banka (KB)** a **MONETA Money Bank (Moneta)** (kapitoly 2 a 3 již `KB` a `Moneta` používají bez rozepsání!).
   - *Následná povinná kontrola po dopsání kap. 1:* V `04:3` změnit `Komerční banku (KB)` na prosté `KB`, aby se zkratka nezaváděla podruhé.
2. **Ekonomická motivace bez přebírání chronologie z kapitoly 3:**
   - Položit ústřední otázku finanční ekonomie: *Jak a kdy trh oceňuje mimořádnou daň, která nevznikne přes noc, ale prochází půlroční politickou debatou od prvních výroků přes podzimní návrh až po parlamentní schválení?*
   - Výzkumnou otázku z `OSNOVA.md` zformulovat přesně na zkoumané tři tituly (ČEZ, KB, Moneta), aby neslibovala celý sektor.
3. **Zřetelné znění hypotéz H1–H3 a vymezení pojmů „silnější“ a „exploratorní“:**
   - H1–H3 napsat ekonomicky (bez statistické významnosti v samotné formulaci hypotézy), ale **hned za výčtem jednou větou upřesnit**: (a) že „silnější reakce“ u H2 a H3 znamená **zápornější** abnormální výnos (směrové rozdíly, nikoli absolutní hodnoty); (b) že H3 je pro malý počet společných událostí **exploratorní** a překvapivost zpráv se samostatně neměří.
   - Zkontrolovat soulad s kapitolou 2: zdůvodnění H2 v úvodu nechat čistě v obecné rovině rozdílné očekávané zátěže firem (bez anachronického odkazu na dluhopisovou taktiku bank z roku 2023).
4. **Stručný přínos a jedno-dvouvěté předznamenání hlavního nálezu a stavby práce:**
   - Přínos vůči Uvírové (2024) a Seeuwsovi (2025) uvést v jedné větě (podrobnosti zůstanou v kap. 2.3).
   - Hlavní nález předznamenat střízlivě: největší statisticky průkazný propad ČEZ přišel už po červnové anketě, zatímco říjnové oznámení a rozdíl vůči bankám jsou silně citlivé na předchozí volatilitu a u bank se zápornou reakci prokázat nepodařilo.
   - Na závěr 1–2 věty o struktuře kapitol 2–6 (není nutné dlouhé „v kapitole 2 děláme…“, stačí plynulá věta).

### Kapitola 6: Diskuse a závěr (cíl cca 3 500 znaků)

Kapitola 6 nesmí být jen zkráceným přepisem kapitoly 5. Musí uzavřít pět konkrétních linií, které kapitoly 2–5 otevřely a nechaly k vyhodnocení právě sem:

1. **Přímé číselné srovnání s literaturou (závazek ze `STYL.md` a `OSNOVA.md`):**
   - **Seeuws (2025):** Srovnat jeho `[-1, +1]` kolem 4. 11. 2022 (`+1,01 %` v CAPM, významné v $t$-testu, nevýznamné ve Wilcoxonovi) s vaším výsledkem u portfolia bank kolem E3 (kladný, po korekci nevýznamný — navíc ukázat, že Seeuws nezohledňuje souběžné výsledky KB a Erste ze 4. 11.!). To je pro oponenta mimořádně silný bod přínosu vaší práce.
   - **Uvírová (2024):** Zhodnotit její kvalitativní závěr o silnějším dopadu předběžných výroků: u ČEZ v červnu a srpnu jej vaše formální event study potvrzuje (červnový propad −12 % oproti nulové reakci při hlasování E3), u bank však po očištění o trh a korekci zůstává neprokázaný.
   - **Zahraniční studie (De Vito et al., 2023; Chronopoulos et al., 2019; Allee et al., 2024):** Porovnat řádovou velikost ztrát — červnový a říjnový pokles ČEZ (−12 % a dvoudenních −10,7 %) převyšuje britský energetický průměr (−6 až −7 %) i australské/italské banky (~−5 % / ~−3 %), zatímco české banky nereagovaly průkazně ani takto. Vysvětlit klíčový rozdíl: v Austrálii, Británii i Itálii šlo o **překvapivé jednorázové oznámení**, zatímco v ČR probíhala půlroční debata (Schwert, 1981; Binder, 1985), během níž se daň promítala postupně.
2. **Ekonomický výklad slabé reakce bank a rozdílu oproti ČEZ (správný domov pro Uvírovou 2024):**
   - Spojit tři rovnocenné důvody, proč u KB a Monety nebyl pokles průkazný: (a) **nízká síla testu** po Holmově korekci (3% pokles odhalí OLS jen ve ~30 % případů — nevýznamnost tedy nedokazuje nulový dopad); (b) **kompenzace protichůdných pohybů** KB a Monety v portfoliu (zvlášť při E1) a postupné započítávání daně už od léta; (c) **odlišná ekonomická a bilanční expozice** oproti ČEZ (evropský cenový strop mířil jen na výrobce elektřiny; u bank lze zde — *ex post* a se zřetelným časovým odlišením! — doplnit poznatek Uvírové, 2024, o možnostech snižovat základ daně v roce 2023 osvobozenými výnosy státních dluhopisů a nižší skutečné zátěži bank než původní vládní odhad).
3. **Poctivé vyrovnání se s metodickými omezeními (obrana před otázkami u obhajoby):**
   - **Post-hoc volby a rozhodovací pravidlo:** Znovu stručně přiznat, že zúžení oken, Holmova korekce a povýšení GARCH-t na rozhodující model vznikly po prvních výsledcích a placebo testech; právě proto jsou v práci systematicky uvedeny vedle sebe OLS, SQ, *ex ante* i GARCH-t.
   - **Placebo asymetrie GARCH-t:** Aktivně adresovat, že GARCH-t zhruba na polovinu srazil falešná zamítnutí u ČEZ (`14,5 % → 7,2 %`), ale u bank a LS je mírně zvýšil (`11,6 %` kvůli $b \approx 0$), a vysvětlit, proč to hlavní závěry nemění (u bank je H1 nevýznamná v každém modelu; u LS v E1 jde o reálný čtvrteční šok ČEZ, nikoli o selhání odhadu).
   - **Omezení časové vzdálenosti a vzorku:** Půlroční mezera od konce odhadovacího okna (29. 4. 2022), malý počet firem (`N = 3`) a nemožnost oddělit vliv souběžných zpráv v denních datech (zejména obrat vlády u E2, který brání obecnému zhodnocení H3, a výsledky bank u E3).
4. **Jasné, neuhýbavé závěrečné odpovědi na výzkumnou otázku a H1–H3:**
   - **H1:** částečně podpořena — jediný přesvědčivý případ v rozhodující specifikaci je jednodenní propad ČEZ po červnové anketě (−12,01 % OLS / −11,90 % GARCH-t, přibližně −71,7 mld. Kč abnormální změny kapitalizace); u bank zůstává neprokázána.
   - **H2:** v rozhodující specifikaci bez podpory — říjnový rozdíl je ekonomicky velký (−6,82 až −10,63 p. b. OLS), ale v GARCH-t po čtvrtečním výkyvu ČEZ není statisticky významný.
   - **H3:** nelze obecně rozhodnout — jediná společná neoficiální zpráva (E2) je znehodnocena obratem vlády; popisný kontrast červnového propadu ČEZ vůči nulové listopadové reakci však odpovídá teorii postupného promítání očekávání.
5. **Krátký výhled (1–2 věty, bez klišé):** Např. využití vnitrodenních (intraday) dat pro oddělení souběžných zpráv z téhož dne (6. 10., 19. 10., 4. 11.) nebo širší srovnání evropských energetických a bankovních titulů v panelovém designu.

---

## Kontrolní seznam před závěrečnou revizí (po dopsání kap. 1 a 6)

1. Přepsat `02:17` (H2 bez anachronismu z `uvirova2024`) a doplnit 1 větu o dani ze zisku v `02:15` (Capelle-Blancard & Havrylchyk, 2017).
2. V `04:3` po zavedení `Komerční banka (KB)` v kapitole 1 zkrátit `Komerční banku (KB)` na `KB`.
3. Přes knihovnu VŠE ověřit finální publikovaná PDF `devito2023`, `chronopoulos2019` (a `martins2025`, případně ho vypustit), nahradit Google Drive URL u `seeuws2025` a irské zrcadlo u `komise2022a` a ručně archivovat `patria2022` (čas aktualizace 17:52).
4. Zkrátit kapitolu 5 na zbývající rozpočet do 28 800 znaků čistého textu (16 NS) podle výše uvedených priorit bez ztráty ekonomické interpretace.
