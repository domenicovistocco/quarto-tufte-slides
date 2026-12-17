# Guide to quarto-tufte-slides

**English** | [Italiano](GUIDA.md)

## Slides

| Markdown | Result |
|---|---|
| `## Title` | a new slide |
| `# Title` | a slide with the title of a section |

A slide is 1280 × 720: a text column of 760, a margin of 335. The PDF and the HTML use the same measures.

A title works best as a sentence that states what the slide shows. Long titles are split evenly over two lines.

## The margin

```markdown
Some text.[A numbered note.]{.note}

Some text.[A note without a number.]{.note .unnumbered}

::: {.note}
A block in the margin: text, a table, a small figure.

![Caption](figure.svg){width=100%}
:::
```

Notes are stacked from the top of the margin, in the order in which they are written. They are smaller than the text: one or two short notes per slide can be read from a distance, the rest belongs in the handout.

## Wide blocks

```markdown
::: {.wideblock}
![](wide-figure.svg){width=100%}
:::
```

The block spans text and margin. What follows goes back to the two columns.

## Figures

Figures with `width=100%` fill their column. These sizes keep the text of the figure at its natural size:

| Where | Pixels | Inches, for R and Python |
|---|---|---|
| Text column | 760 × 470 | 7.9 × 4.9 (default) |
| Wide block | 1140 × 400 | 11.9 × 4.2 |
| Margin | 335 × 190 | 3.5 × 2 |

The background is ivory: make the background of the figures transparent. `figures/figures.py` draws those of the example.

## Citations

With `bibliography: references.bib` in the header, `@key` and `[@key]` are written in the text and the reference goes in the margin, once per slide. With `citation-location: document` it does not. To show the whole list, make a slide with:

```markdown
## References

::: {#refs}
:::
```

## Pauses

In HTML a line with `. . .` stops the slide: what follows in the text column appears at the next key press. The PDF and the handout ignore it.

## Speaker notes and handout

```markdown
::: {.notes}
What I say aloud.
:::
```

On the slides they are hidden; in HTML press `S` for the presenter view. In the handout they become the running text, under the figures.

| Block | Slides | Handout |
|---|---|---|
| `::: {.notes}` | hidden | yes |
| `::: {.handout-only}` | no | yes |
| `::: {.slides-only}` | yes | no |

The handout is an A4 document, made with `handout: true`:

```bash
quarto render talk.qmd --to tufte-slides-typst -M handout:true -o talk-handout.pdf
```

Make it before the slides: the command writes `talk.pdf` and then renames it.

## Options

| Option | Meaning |
|---|---|
| `paper-color` | background of the slides, default `"#fffff8"`; `"#ffffff"` for white |
| `note-size` | size of the margin notes, default `20` (the text is 28) |
| `citation-location` | `margin` (default) or `document` |
| `handout` | `true` for the handout (PDF) |
| `check-overflow` | `true` to mark in red the slides that do not fit (PDF) |

They go in the header, or on the command line:

```bash
quarto render talk.qmd --to tufte-slides-typst -M check-overflow:true
```

The usual options of [reveal.js in Quarto](https://quarto.org/docs/reference/formats/presentations/revealjs.html) also work, under `tufte-slides-revealjs`. For a single HTML file to carry around, use `embed-resources: true`.

## Problems

| Symptom | What to do |
|---|---|
| A slide continues on a second page of the PDF | shorten it, or move text to the notes; `check-overflow: true` finds these slides |
| `talk.pdf` disappears | render the handout first, then the slides |
| The HTML loses its style when moved | move the `talk_files` folder too, or use `embed-resources: true` |
| Two columns | use [`layout-ncol`](https://quarto.org/docs/authoring/figures.html#figure-panels); `.columns` works in HTML only |
