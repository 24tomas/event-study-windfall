# Psaní a překlad práce

Z kořene projektu přejdi do složky `prace`. Překládej vždy [main.tex](main.tex), i když právě píšeš jednu kapitolu.

```sh
cd prace
latexmk -pdf main.tex
```

[Hlavní PDF](main.pdf) obsahuje [kapitolu 3](kapitoly/03_dan_a_casova_osa.tex), [kapitolu 4](kapitoly/04_data_a_metodika.tex), [výsledky včetně citlivosti](kapitoly/05_vysledky.tex), citovanou literaturu a přílohy. Kapitoly 1, 2 a 6 mají zatím jen nadpisy. Až budou první kapitoly napsané, odstraň z hlavního souboru dočasné oddělení prázdných nadpisů příkazem `\ifvystupy\else\clearpage\fi`. [Osnova](../OSNOVA.md) uvádí rozpočty znaků i návaznost kapitol.

## Citování

V [přehledu pramenů](../literatura/poznamky/prehled.md) otevři poznámku, zkontroluj verzi textu a převezmi klíč i stranu. Stránky níže se vztahují k [rukopisu De Vito et al.](../literatura/poznamky/devito_2023.md).

```tex
% Autor ve větě a odkaz v závorce
\textcite{devito2023} se zabývají italskými bankami.
Italský případ zkoumá i další studie \parencite{devito2023}.

% Konkrétní tvrzení včetně strany
\textcite[s.~6]{devito2023} uvádějí CAR kolem $-3\,\%$.
Odhadovací okno má 260 obchodních dnů \parencite[s.~4]{devito2023}.
```

U parafráze se uvádí autor a rok. U doslovné citace nebo konkrétního údaje či tvrzení z delšího textu přidej příslušnou stranu. Webové zprávy bez stránek parafrázuj bez lokátoru. U abstraktu výslovně uveď, že je podkladem pouze abstrakt. Písmena za rokem určuje Biber podle citovaných prací. Koncovky klíčů v [literatura.bib](literatura.bib) nemusí odpovídat písmenům ve výsledném PDF.

## Tabulky a grafy

V [kapitolách](kapitoly/) a [přílohách](prilohy.tex) je připravené načítání přímo z výstupů R. U vybrané tabulky nebo grafu odstraň jen okolní dvojici `\ifvystupy` a `\fi`. Pro zapnutí všech plánovaných výstupů najednou vlož `\def\NahledVystupu{}` před `\documentclass`. Doplňkové elektronické přílohy zůstávají oddělené v bloku `\iffalse`.

V textu používej `tabulka~\ref{tab:tab2}` a `graf~\ref{graf:graf4}`. Číslo v názvu souboru je identifikátor ve skriptu R. Pořadí v práci určí LaTeX. Čtvrtý argument každého makra je místo pro zdroj a vysvětlivky. Při dopisování doplň odkazy na konkrétní prameny, jednotky a význam značek podle daného výstupu. Komentáře na začátku souborů z R se samy nevysázejí.

## Samostatné náhledy

Z adresáře `prace` lze znovu vytvořit [kontrolu APA](kontrola-apa.pdf) se všemi záznamy, případně náhled rozmístění výstupů bez zásahu do hlavního PDF.

```sh
latexmk -pdf -jobname=kontrola-apa -usepretex='\def\KontrolaCitaci{}' main.tex
latexmk -pdf -jobname=nahled-vystupu -usepretex='\def\NahledVystupu{}' main.tex
```
