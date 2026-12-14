# Podklady pro kapitolu 4 · Data a metodika

Pracovní poznámky k oddílům v [osnově](../OSNOVA.md). Název souboru pochází z původního číslování. Metodika je nyní v [kapitole 4](kapitoly/04_data_a_metodika.tex), výsledky včetně citlivosti v [kapitole 5](kapitoly/05_vysledky.tex). Zde jsou soustředěny definice, jejich zdůvodnění a časová posloupnost rozhodnutí. Citační klíče odpovídají [bibliografii](literatura.bib).

## 4.1–4.2 Data, očekávaný výnos a okna

- Tržní model OLS s konstantou a STOXX Europe 600. Na 250 seancích od 4. 5. 2021 do 29. 4. 2022 se odhadne vztah denního logaritmického výnosu k výnosu trhu. Vysvětlit, proč se parametry odhadují před prvními zprávami, a připomenout riziko změny vztahu mezi odhadem a událostí.
- AR je skutečný výnos po odečtení odhadnutého běžného výnosu, CAR je součet AR přes zvolené obchodní dny. U grafu 1 se sčítá od dne −5, u dvoudenního výsledku v hlavní tabulce až od dne 0. Změna výchozího kurzu mění ekonomickou otázku.
- Portfolio KB a Monety má na začátku každého dne stejné váhy. Nejdříve se zprůměrují jednoduché výnosy, pak se výnos portfolia převede na logaritmický. Pro H2 se odečte výnos portfolia od výnosu ČEZ. U OLS se stejnou maticí regresorů je odhad lineární, v samostatných modelech GARCH-t tato vlastnost obecně neplatí.
- U kapitalizace se pracuje se všemi vydanými akciemi k 31. 12. 2022 včetně vlastních a s neupravenou závěrečnou cenou před oknem. Použité počty dokládají `cez2023`, s. 20, `kb2023`, s. 46, a `moneta2023`, s. 100. V [06a](../R/06a_doplnky.R) odpovídá odhadované abnormální změně hodnota $MV_{-1}\exp(\widehat R_{\mathrm{norm}})(\exp(CAR_{\mathrm{OLS}})-1)$. Očekávaný výnos se sčítá přes stejné okno. Samostatně se počítá skutečná změna z rozdílu cen. Součet změn KB a Monety v korunách používá ekonomickou velikost firem.

## 4.3 Původní postup

- Oboustranný t-test nulového AR nebo CAR, 248 stupňů volnosti. `mackinlay1997`, s. 20–21, vysvětluje tržní model, chybu predikce a kovariance. Při délce okna $N$, délce odhadu $L$ a součtu čtverců odchylek trhu v odhadovacím okně $S_{xx}$ vychází při stálém rozptylu a nekorelovaných chybách
  $$\widehat{\mathrm{Var}}(CAR)=s^2\left[N+N^2/L+(\sum_{t\in W}R_{mt}-N\bar R_m)^2/S_{xx}\right].$$
  Konečný vzorec vychází ze společné kovariance předpovědí OLS. Uvést jako odvození a křížově ověřit s [05](../R/05_testy.R). Prostý součet jednotlivých rozptylů AR by opomněl sdílený odhad parametrů.
- U dummy regrese vysvětlit, proč při indikátoru jediného dne v tomto dni vyjde nulové reziduum. Pro H3 se používají F-testy lineárních kontrastů v OLS. K regresi `gelbach2013`, s. 508–509. Zdroji nepřipisovat zákaz HC/HAC.
- SQ porovnává výnos s empirickým rozdělením reziduí téže řady (`gelbach2013`, s. 518–519). Pro více dní se v [implementaci](../R/funkce.R) používají překrývající se součty stejné délky přes souvislé obchodní dny. Každý chvost zahrnuje shody a přičítá jednu k počtu i jmenovateli. Oboustranné p je dvojnásobek menšího chvostu, nejvýše jedna. Denní minimum je 2/251. Test SQ je doplňkový, bez Holmovy korekce. Například u E2 je p pro portfolio bank 0,032 a pro Monetu 0,040. Tvrzení, že u bank nikdy nezamítá, by bylo nesprávné.

## 4.4 Volatilita a informace dostupné ke dni předpovědi

- Směr odchylky a její velikost jsou dvě různé otázky. Breuschův–Paganův test se týká stálosti rozptylu, ARCH LM závislosti čtverců reziduí na jejich minulosti. Durbinův–Watsonův test u rozdílu zachytil autokorelaci prvního řádu. Samotný koeficient AR(1) po přidání GARCH-t už statisticky významný není (`robustnost_garch_odhad.csv`, řada LS, p = 0,107).
- V GARCH(1,1) se předpovídá $h_{t+1}=\omega+a\varepsilon_t^2+b h_t$ (`bollerslev1986`, s. 309). Standardizované Studentovo rozdělení inovací připouští častější extrémy při jednotkovém rozptylu (`bollerslev1987`, s. 542–543). U rozdílu se k vlastnímu odhadu konstanty a bety přidává AR(1). Od odchylky v dni $T+k$ se odečte $\rho^k u_T$, kde $T$ je poslední dostupný den. Směr přenosu a velikost předpovídané volatility mají odlišný vliv na výsledek.
- Parametry byly odhadnuty na stejných 250 seancích. Pro každou událost se pak aktualizuje stav volatility. U E1 je pro páteční oznámení rozhodující čtvrteční závěr (`t = −1`). Čtvrteční pohyb už byl znám. Předpověď do středy (`t = −2`) vynechá den úniku, varianta do `t = −6` vynechá ještě čtyři další seance. Pro měření celé sekvence od čtvrtka jsou poslední dostupná data středeční. Výsledky doplňkových oken v příloze B mají p bez korekce.
- Jednodenní předpověď z předchozího dne má analytické p. U delšího horizontu se v [06](../R/06_robustnost.R) simuluje 500 000 cest s průběžnou aktualizací rozptylu. Nejistota konstanty a bety je aproximována kovariancí OLS. Nejistota zbývajících parametrů se nezapočítává. Úsečky CAR ± 1,96 směrodatné chyby proto v grafu G2 o volatilitě nevymezují skutečné kvantily prediktivního rozdělení GARCH-t.
- Varianta *ex ante* používá dřívější dny mimo okna událostí. Při E0a je jich jen 13, proto je v grafu křížek. Varianta *ex post* využívá i pozdější data a slouží jen ke kontrole.

## 4.5 Rozhodování a vývoj plánu

| Rodina | Rozsah a pravidlo |
|---|---|
| H1 | Dvě okna pro čtyři řady u E1–E3, ČEZ u E0a a E0b a tři bankovní řady u E0c1 a E0c2. Celkem 40 testů. |
| H2 | Rozdíl ČEZ a portfolia bank u E1 a E2 ve dvou oknech, tedy čtyři testy. E3 vynechána pro souběh s bankovními výsledky. |
| H3 | E2 minus E1 a E2 minus E3 pro čtyři řady ve dvou oknech. Celkem 16 exploratorních F-testů. Záporný rozdíl odpovídá hypotéze. |
| Kontroly | Banky u letních energetických zpráv, VIG a Philip Morris ČR u sedmi událostí. Samostatných 40 testů. |

- Holmova korekce omezuje při platných dílčích testech pravděpodobnost alespoň jednoho chybného zamítnutí v rodině (`holm1979`, s. 65–67). Provádí se zvlášť pro každou rodinu a variantu modelu. Po seřazení p vzestupně je upravené $p_{(i)}^*=\min(1,\max_{j\le i}[(m-j+1)p_{(j)}])$. Při rozhodování se postup zastavuje u prvního nesplněného prahu. Upravené hodnoty lze spočítat pro všechna pořadí. V H1 je u ČEZ E0b [0] třetí (0,007224 × 38 ≈ 0,275) a E1 [0, +1] šestá (0,050952 × 35 > 1). Použít nezaokrouhlené hodnoty.
- H1 a H2 vyžadují po korekci oboustranné p pod 0,05 v GARCH-t, záporné znaménko a okno bez označeného souběhu. Označená okna zůstávají v rodině při korekci. U H3 je jen jedna neoficiální událost se souběhem. Zápornější výnos a větší absolutní změna jsou dvě odlišné alternativy.
- Plán `0712943` před výpočtem AR uváděl hypotézy, kombinace firem a událostí, čtyři okna [0], [0, +1], [−1, +1] a [−5, +5], jednostrannou H2 a GARCH jako kontrolu. Propady z léta již byly známé z médií. Po prvních výsledcích se rodiny zúžily na první dvě okna, byl přidán Holm, hlavní oboustranná H2 a rozhodující role GARCH-t po diagnostice a placebo testech. Korekce nepokrývá výběr modelu. Vyhnout se označení „předregistrace“.
- Dodatečné byly i E2b, posun E4a na 25. 11., okno [−1, 0], informační sada do středy a výklad třídenního okna jako sekvence od úniku. Samotné třídenní okno bylo plánované.

## Kontrola k oddílu 5.6.3

- Placebo dny od června do prosince 2022 leží mimo vybraná okna [−5, +5]. U jednodenního srovnání v odhadovacím okně je 249 dnů. OLS a SQ vynechávají testovaný den, parametry GARCH-t byly odhadnuty z celého okna. Binomické intervaly jsou orientační. Podíly zamítnutí mohou zahrnovat skutečné zprávy.
- U portfolia bank je $b$ blízké nule, ale $a+b$ je přibližně 0,563. Po malé inovaci se denní volatilita blíží $\sqrt{\omega}$, tedy 0,75 %. Spojení `robustnost_placebo_dny_detail.csv` s `garch_volatilita_denni.csv` podle řady BANKY a dne pro jednodenní testy mimo okna ukazuje čtyři zamítnutí jen v GARCH-t (8. 6., 8., 16. a 29. 9.) a dvě jen v OLS (13. a 22. 9.). Ve všech šesti případech zamítl test s nižší předpovědí volatility. Do rozdílů mohou vstupovat i odlišné střední hodnoty.
- U portfolia bank s $\nu=4{,}315$ vychází standardizovaná oboustranná 5% mez v R jako `qt(0.975, nu) * sqrt((nu - 2) / nu)`, tedy 1,976 oproti normální 1,960. Užší mez platí u samotné Monety (asi 1,80). Nezobecňovat na portfolio. Vstupy jsou v `robustnost_garch_odhad.csv`.
- Síla je pravděpodobnost zachytit daný skutečný efekt. Kritická velikost pohybu při prvním kroku Holma odpovídá nejpřísnější hranici. Není to velikost zajišťující 80% sílu ani skutečný práh pro každé pořadí. V příloze C jsou obě veličiny oddělené. Pro OLS je výnos trhu při výpočtu síly položen na odhadovací průměr.
