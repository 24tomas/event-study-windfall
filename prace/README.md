# Psaní a překlad práce

Z kořene projektu přejdi do složky `prace`. Překládej vždy [main.tex](main.tex), i když právě píšeš jednu kapitolu.

```sh
cd prace
latexmk -pdf main.tex
```

[Hlavní PDF](main.pdf) zatím obsahuje titulní stranu a nadpisy. Prázdný seznam literatury je záměrný. Po vložení první citace vybere Biber citované položky a přestane upozorňovat na prázdnou bibliografii. Při psaní můžeš odstranit dva dočasné řádky `\ifvystupy\else\clearpage\fi` v hlavním souboru, které oddělují bloky prázdných nadpisů.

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

U čísel, konkrétních tvrzení i doslovných citací přidej stranu. Když web nemá stránky, uveď dohledatelné místo, například `\parencite[část~181]{psp2022c}`. U abstraktu výslovně uveď, že je podkladem pouze abstrakt. Písmena za rokem určuje Biber podle citovaných prací. Koncovky klíčů v [literatura.bib](literatura.bib) nemusí odpovídat písmenům ve výsledném PDF.

## Tabulky a grafy

V [kapitolách](kapitoly/) a [přílohách](prilohy.tex) je připravené načítání přímo z výstupů R. U vybrané tabulky nebo grafu odstraň jen okolní dvojici `\ifvystupy` a `\fi`. Pro zapnutí všech plánovaných výstupů najednou vlož `\def\NahledVystupu{}` před `\documentclass`. Doplňkové elektronické přílohy zůstávají oddělené v bloku `\iffalse`.

V textu používej `tabulka~\ref{tab:tab2}` a `graf~\ref{graf:graf4}`. Číslo v názvu souboru je identifikátor ve skriptu R. Pořadí v práci určí LaTeX. Čtvrtý argument každého makra je místo pro zdroj a vysvětlivky. Při dopisování doplň odkazy na konkrétní prameny, jednotky a význam značek podle daného výstupu. Komentáře na začátku souborů z R se samy nevysázejí.

## Samostatné náhledy

Z adresáře `prace` lze znovu vytvořit [kontrolu APA](kontrola-apa.pdf) se všemi záznamy, případně náhled rozmístění výstupů bez zásahu do hlavního PDF.

```sh
latexmk -pdf -jobname=kontrola-apa -usepretex='\def\KontrolaCitaci{}' main.tex
latexmk -pdf -jobname=nahled-vystupu -usepretex='\def\NahledVystupu{}' main.tex
```
