# Guida a quarto-tufte-slides

[English](GUIDE.md) | **Italiano**

## Slide

| Markdown | Risultato |
|---|---|
| `## Titolo` | una nuova slide |
| `# Titolo` | una slide con il titolo di una sezione |

Una slide misura 1280 × 720: una colonna di testo di 760 e un margine di 335. PDF e HTML usano le stesse misure.

Un titolo funziona meglio se è una frase che dice che cosa mostra la slide. I titoli lunghi si dividono in due righe di lunghezza simile.

## Il margine

```markdown
Un testo.[Una nota numerata.]{.note}

Un testo.[Una nota senza numero.]{.note .unnumbered}

::: {.note}
Un blocco nel margine: testo, una tabella, una piccola figura.

![Didascalia](figura.svg){width=100%}
:::
```

Le note si dispongono dall'alto del margine, nell'ordine in cui sono scritte. Sono più piccole del testo: una o due note brevi per slide si leggono anche da lontano, il resto va nella dispensa.

## Blocchi larghi

```markdown
::: {.wideblock}
![](figura-larga.svg){width=100%}
:::
```

Il blocco occupa testo e margine. Quello che segue torna sulle due colonne.

## Figure

Le figure con `width=100%` riempiono la loro colonna. Con queste misure il testo della figura mantiene la sua dimensione:

| Dove | Pixel | Pollici, per R e Python |
|---|---|---|
| Colonna di testo | 760 × 470 | 7.9 × 4.9 (predefinito) |
| Blocco largo | 1140 × 400 | 11.9 × 4.2 |
| Margine | 335 × 190 | 3.5 × 2 |

Lo sfondo è avorio: rendi trasparente quello delle figure. `figures/figures.py` disegna quelle dell'esempio.

## Citazioni

Con `bibliography: references.bib` nell'intestazione, `@chiave` e `[@chiave]` compaiono nel testo e il riferimento va nel margine, una volta per slide. Con `citation-location: document` non ci va. Per mostrare l'elenco completo, crea una slide con:

```markdown
## Riferimenti

::: {#refs}
:::
```

## Pause

Nell'HTML una riga con `. . .` ferma la slide: quello che segue nella colonna di testo compare al tasto successivo. Il PDF e la dispensa la ignorano.

## Note del relatore e dispensa

```markdown
::: {.notes}
Quello che dico a voce.
:::
```

Nelle slide sono nascoste; nell'HTML premi `S` per la vista del relatore. Nella dispensa diventano il testo, sotto le figure.

| Blocco | Slide | Dispensa |
|---|---|---|
| `::: {.notes}` | nascosto | sì |
| `::: {.handout-only}` | no | sì |
| `::: {.slides-only}` | sì | no |

La dispensa è un documento A4, che si ottiene con `handout: true`:

```bash
quarto render lezione.qmd --to tufte-slides-typst -M handout:true -o lezione-dispensa.pdf
```

Compilala prima delle slide: il comando scrive `lezione.pdf` e poi lo rinomina.

## Opzioni

| Opzione | Significato |
|---|---|
| `paper-color` | sfondo delle slide, predefinito `"#fffff8"`; `"#ffffff"` per il bianco |
| `note-size` | dimensione delle note nel margine, predefinita `20` (il testo è 28) |
| `citation-location` | `margin` (predefinito) o `document` |
| `handout` | `true` per la dispensa (PDF) |
| `check-overflow` | `true` per segnare in rosso le slide che non ci stanno (PDF) |

Si scrivono nell'intestazione, oppure nel comando:

```bash
quarto render lezione.qmd --to tufte-slides-typst -M check-overflow:true
```

Valgono anche le opzioni di [reveal.js in Quarto](https://quarto.org/docs/reference/formats/presentations/revealjs.html), sotto `tufte-slides-revealjs`. Per avere un unico file HTML da portare con sé, usa `embed-resources: true`.

## Problemi

| Sintomo | Che cosa fare |
|---|---|
| Una slide continua su una seconda pagina del PDF | accorciala o sposta il testo nelle note; `check-overflow: true` trova queste slide |
| `lezione.pdf` scompare | compila prima la dispensa, poi le slide |
| L'HTML perde lo stile quando lo sposti | sposta anche la cartella `lezione_files`, oppure usa `embed-resources: true` |
| Due colonne | usa [`layout-ncol`](https://quarto.org/docs/authoring/figures.html#figure-panels); `.columns` funziona solo nell'HTML |
