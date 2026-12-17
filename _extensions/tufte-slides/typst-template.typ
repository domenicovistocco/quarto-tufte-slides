// tufte-slides: the same measures as the HTML version (1280 x 720 px = 960 x 540 pt)
#let ts-handout = "$handout$" == "true"
#let serif = ("ETBembo", "Libertinus Serif")
#let ink = rgb("#111111")
#let soft = rgb("#333333")
#let paper = rgb("$if(paper-color)$$paper-color$$else$#fffff8$endif$".replace("\\", ""))
// check-overflow: true marks in red the slides that do not fit
#let ts-check = "$check-overflow$" == "true"

#let g = if ts-handout { (left: 2cm, text: 11.6cm, gap: 0.7cm, note: 4.9cm, right: 1.8cm) } else {
  (left: 52.5pt, text: 570pt, gap: 33.75pt, note: 251.25pt, right: 52.5pt) }
#let wide = g.text + g.gap + g.note
#let note-size = if ts-handout { 8.3pt } else { $if(note-size)$$note-size$$else$20$endif$ * 0.75pt }

#let ts-row(main, margin) = grid(columns: (g.text, g.note), column-gutter: g.gap, main,
  { set text(size: note-size, fill: soft)
    set par(leading: 0.52em, spacing: 0.95em)
    margin })
#let ts-wide(body) = block(width: wide, body)

// a title on two lines is split evenly, as text-wrap: balance does in HTML
#let balanced(max, body) = layout(_ => {
  let h(w) = measure(block(width: w, body)).height
  let (full, w) = (h(max), max)
  while w > max * 0.4 and h(w - 10pt) <= full { w -= 10pt }
  block(width: w, body)
})

#let ts-slide(heading-text, body) = if ts-handout {
  block(width: wide, above: 2.1em, below: 0.85em, sticky: true, heading(level: 2, heading-text))
  body
} else {
  pagebreak(weak: true)
  if ts-check {
    context {
      let end = query(selector(<ts-end>).after(here()))
      if end.len() > 0 and end.first().location().page() > here().page() {
        place(top + left, dx: -g.left, dy: -36pt,
          block(fill: rgb("#a00000"), inset: 6pt, text(fill: white, size: 12pt)[This slide does not fit]))
      }
    }
  }
  block(above: 0pt, below: 27pt, balanced(800pt, heading(level: 2, heading-text)))
  body
  if ts-check [#metadata("end")<ts-end>]
}
#let ts-section(body) = if ts-handout {
  block(width: wide, above: 2.6em, below: 1em, sticky: true, heading(level: 1, body))
} else {
  pagebreak(weak: true); v(157pt); block(width: wide, heading(level: 1, body))
}

#let tufte-slides(title: none, subtitle: none, who: (), lang: "en", doc) = {
  set document(title: title)
  set text(font: serif, size: if ts-handout { 10.8pt } else { 21pt }, lang: lang.split("-").first(),
    fill: ink, number-type: "old-style", hyphenate: false)
  set par(leading: 0.56em, spacing: if ts-handout { 0.85em } else { 0.98em }, justify: false)
  let number = context {
    let n = counter(page).get().first()
    if n > 1 { align(right, text(size: if ts-handout { 8.5pt } else { 12.75pt }, fill: luma(119), str(n))) }
  }
  if ts-handout { set page(paper: "a4", margin: (left: g.left, right: 21cm - g.left - g.text, top: 2cm, bottom: 1.9cm)) }
  set page(..if ts-handout {
      (paper: "a4", margin: (left: g.left, right: 21cm - g.left - g.text, top: 2cm, bottom: 1.9cm), footer: block(width: wide, number))
    } else {
      (width: 960pt, height: 540pt, fill: paper, margin: (left: g.left, right: 960pt - g.left - g.text, top: 36pt, bottom: 20pt),
       footer: place(bottom, dy: -14pt, block(width: wide, number)), footer-descent: 0pt)
    })
  set list(marker: [–], indent: 0pt, body-indent: 0.55em)
  set heading(numbering: none)
  show heading: set text(weight: 400, style: "italic")
  show heading.where(level: 1): set text(size: if ts-handout { 17pt } else { 42pt })
  show heading.where(level: 2): it => { set par(leading: 0.42em); text(size: if ts-handout { 14pt } else { 30pt }, it.body) }
  show link: underline.with(offset: 0.14em, stroke: 0.5pt)
  show super: set text(number-type: "lining")
  show quote: it => text(style: "italic", size: 1.14em, it.body)
  show figure: it => { set align(left); it.body; if it.caption != none { v(-0.4em); text(size: note-size, fill: soft, it.caption.body) } }
  set table(stroke: none, inset: (x: 0pt, y: if ts-handout { 2.6pt } else { 5.2pt }), column-gutter: if ts-handout { 1.2em } else { 1.4em })
  show table: it => block(stroke: (top: 1pt + ink, bottom: 1pt + ink), inset: (y: 2pt), it)
  show table.cell.where(y: 0): set text(style: "italic", weight: 400)
  show table.cell: set text(size: 0.9em)
  show raw: set text(font: "DejaVu Sans Mono", size: if ts-handout { 8pt } else { 14.25pt }, number-type: "lining")
  show raw.where(block: true): set par(leading: 0.62em)
  show raw.where(block: true): set block(fill: none, inset: 0pt)

  if ts-handout {
    block(width: wide, below: 0.5em, text(size: 24pt, style: "italic", title))
    if subtitle != none { block(width: wide, below: 0.9em, text(size: 12.5pt, subtitle)) }
    block(width: wide, below: 2em, text(size: 9.5pt, fill: soft, who.join([ · ])))
  } else {
    v(112pt)
    block(width: 750pt, below: 20pt, { set par(leading: 0.35em); text(size: 54pt, style: "italic", title) })
    if subtitle != none { block(width: 675pt, below: 52pt, text(size: 25.5pt, subtitle)) } else { v(36pt) }
    set text(size: 18.75pt, fill: soft)
    who.join(linebreak())
  }
  doc
}
