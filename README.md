# quarto-tufte-slides

**English** | [Italiano](README.it.md)

Slides for [Quarto](https://quarto.org) in the style of Edward R. Tufte's books: a column of text, a margin for notes and sources, titles that are sentences. One `.qmd` file gives **three outputs**: slides in **PDF** (with Typst), the same slides in **HTML** (with reveal.js), and a **handout** to give to the audience.

![Some of the example slides](images/preview.png)

Tufte never proposed a format for slides: he criticized them, and recommended paper handouts. This template is an interpretation of his style, and that is why it also makes the handout.

## Features

- **Margin notes**, numbered or not: `[text]{.note}`
- **Margin blocks** for small figures, tables and text: `::: {.note}`
- **Wide blocks** across text and margin: `::: {.wideblock}`
- **Citations in the margin**, from a BibTeX file
- **Speaker notes** that become the running text of the handout
- Pauses in HTML, and a check for slides that are too full
- The syntax of [tufte-template](https://github.com/domenicovistocco/tufte-template), for articles and books
- The ET Book typeface is included

## Installation

To start a new presentation from the template:

```bash
quarto use template domenicovistocco/quarto-tufte-slides
```

or, to add the formats to an existing project:

```bash
quarto add domenicovistocco/quarto-tufte-slides
```

You need Quarto 1.9 or later.

## Usage

```markdown
---
title: "My talk"
author: "Jane Doe"
format:
  tufte-slides-typst: default
  tufte-slides-revealjs: default
---

## A title that says what the slide shows

Some text.[A numbered note in the margin.]{.note}

::: {.notes}
What I say aloud: hidden on the slide, printed in the handout.
:::
```

```bash
quarto render talk.qmd --to tufte-slides-typst -M handout:true -o talk-handout.pdf
quarto render talk.qmd --to tufte-slides-typst
quarto render talk.qmd --to tufte-slides-revealjs
```

Keep the handout first: both PDF files are born as `talk.pdf`, and the handout is then renamed.

`template.qmd` (English) and `template-it.qmd` (Italian) are complete examples, a short talk on quantile regression with Engel's data.

| | Slides, PDF | Slides, HTML | Handout |
|---|---|---|---|
| English | [slides.pdf](examples/slides.pdf) | [web page](https://domenicovistocco.github.io/quarto-tufte-slides/examples/slides.html) | [handout.pdf](examples/handout.pdf) |
| Italian | [slide.pdf](examples/slide.pdf) | [web page](https://domenicovistocco.github.io/quarto-tufte-slides/examples/slide.html) | [dispensa.pdf](examples/dispensa.pdf) |

![The handout](images/handout.png)

## Documentation

[GUIDE.md](GUIDE.md) covers layout, notes, figures, citations, the handout and all the options.

## Credits

- The style follows the books of [Edward R. Tufte](https://www.edwardtufte.com).
- Typeface: [ET Book](https://github.com/edwardtufte/et-book) (MIT); its license is in the `fonts` folder of the extension.
- Data of the example: E. Engel (1857), as distributed with the R package [quantreg](https://cran.r-project.org/package=quantreg) and with [statsmodels](https://www.statsmodels.org).

Written by Domenico Vistocco with Claude (Anthropic). MIT license: see [LICENSE](LICENSE).
