# quarto-tufte-slides

[English](README.md) | **Italiano**

Slide per [Quarto](https://quarto.org) nello stile dei libri di Edward R. Tufte: una colonna di testo, un margine per note e fonti, titoli che sono frasi. Da un solo file `.qmd` si ottengono **tre risultati**: le slide in **PDF** (con Typst), le stesse slide in **HTML** (con reveal.js) e una **dispensa** da dare al pubblico.

![Alcune slide di esempio](images/preview-it.png)

Tufte non ha mai proposto un formato di slide: le criticava, e consigliava dispense su carta. Questo template è un'interpretazione del suo stile, ed è per questo che produce anche la dispensa.

## Funzioni

- **Note nel margine**, numerate o no: `[testo]{.note}`
- **Blocchi nel margine** per piccole figure, tabelle e testo: `::: {.note}`
- **Blocchi larghi** su testo e margine: `::: {.wideblock}`
- **Citazioni nel margine**, da un file BibTeX
- **Note del relatore** che nella dispensa diventano il testo
- Pause nell'HTML e un controllo per le slide troppo piene
- La sintassi di [tufte-template](https://github.com/domenicovistocco/tufte-template), per articoli e libri
- Il carattere ET Book è incluso

## Installazione

Per creare una nuova presentazione dal template:

```bash
quarto use template domenicovistocco/quarto-tufte-slides
```

oppure, per aggiungere i formati a un progetto esistente:

```bash
quarto add domenicovistocco/quarto-tufte-slides
```

Serve Quarto 1.9 o successivo.

## Uso

```markdown
---
title: "La mia presentazione"
author: "Maria Rossi"
lang: it
format:
  tufte-slides-typst: default
  tufte-slides-revealjs: default
---

## Un titolo che dice che cosa mostra la slide

Un testo.[Una nota numerata nel margine.]{.note}

::: {.notes}
Quello che dico a voce: nascosto nella slide, stampato nella dispensa.
:::
```

```bash
quarto render lezione.qmd --to tufte-slides-typst -M handout:true -o lezione-dispensa.pdf
quarto render lezione.qmd --to tufte-slides-typst
quarto render lezione.qmd --to tufte-slides-revealjs
```

Compila la dispensa per prima: entrambi i PDF nascono come `lezione.pdf`, e la dispensa viene poi rinominata.

`template.qmd` (inglese) e `template-it.qmd` (italiano) sono esempi completi, una breve lezione di regressione quantile sui dati di Engel.

| | Slide, PDF | Slide, HTML | Dispensa |
|---|---|---|---|
| Italiano | [slide.pdf](examples/slide.pdf) | [pagina web](https://domenicovistocco.github.io/quarto-tufte-slides/examples/slide.html) | [dispensa.pdf](examples/dispensa.pdf) |
| Inglese | [slides.pdf](examples/slides.pdf) | [pagina web](https://domenicovistocco.github.io/quarto-tufte-slides/examples/slides.html) | [handout.pdf](examples/handout.pdf) |

![La dispensa](images/handout-it.png)

## Documentazione

[GUIDA.md](GUIDA.md) spiega impaginazione, note, figure, citazioni, dispensa e tutte le opzioni.

## Crediti

- Lo stile segue i libri di [Edward R. Tufte](https://www.edwardtufte.com).
- Carattere: [ET Book](https://github.com/edwardtufte/et-book) (MIT); la licenza è nella cartella `fonts` dell'estensione.
- Dati dell'esempio: E. Engel (1857), distribuiti con il pacchetto R [quantreg](https://cran.r-project.org/package=quantreg) e con [statsmodels](https://www.statsmodels.org).

Scritto da Domenico Vistocco con Claude (Anthropic). Licenza MIT: vedi [LICENSE](LICENSE).
