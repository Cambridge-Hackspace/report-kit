// Cambridge Hackspace report kit: the Typst library behind every printed
// report and PDF slide deck. The look follows the hackspace's own marks (the
// four circles: red saw, blue code, mustard plug, green spool) and the CS:S
// "workshop" design: dark steel plates, Archivo set narrow and heavy for
// display, JetBrains Mono for labels.
//
// Typst:  #import "hackspace.typ": *
//         #show: report.with(title: [...])     a printed report (US letter)
//         #show: slides.with(title: [...])     a 16:9 PDF deck, one slide per == heading
// Quarto: format: hackspace-typst / hackspace-slides-typst. This file is both
//         extensions' template; `make sync` copies it there, `make check`
//         fails if a copy drifts.
//
// Fonts ship in _extensions/hackspace/fonts. Compile with
//   --ignore-system-fonts --font-path _extensions/hackspace/fonts
// so a missing face fails instead of quietly falling back.
//
// House rules (many members are autistic or ADHD; these are not optional):
// nothing is tilted, everything sits on one grid, repeated pieces are
// identical, wear never touches letterforms, and nothing is random.

// ---------------------------------------------------------------- palette

// The four brand colors, measured from the logo (cambridgehackspace.com).
// On paper, gold and green are fills and marks only: as text on white they
// read at 2.3:1 and 2.5:1. Each has a `-text` partner that clears 4.5:1.
#let hs = (
  red: rgb("#C34E4B"),
  blue: rgb("#3D84AF"),
  gold: rgb("#D8A300"),
  green: rgb("#89B108"),
  red-text: rgb("#A23A37"),
  blue-text: rgb("#2F6A8E"),
  gold-text: rgb("#8A6A00"),
  green-text: rgb("#5A7505"),
  // On the dark plates red and blue are too dim for text (3.7:1, 4.2:1);
  // these lighter partners clear 4.5:1 there.
  red-light: rgb("#E58784"),
  blue-light: rgb("#7FB6D8"),
  // Workshop steel, from the CS:S look.
  ground: rgb("#161B20"),
  plate: rgb("#222A31"),
  plate-raised: rgb("#2A333B"),
  edge: rgb("#3B4751"),
  rivet: rgb("#56636E"),
  label: rgb("#101417"),
  // Paper.
  ink: rgb("#14191E"),
  muted: rgb("#56636E"),
  rule: rgb("#D3D9DD"),
  wash: rgb("#F1F3F4"),
)

// The two grounds a piece can sit on. Pieces read the current one, so the
// same `stat` or `panel` works in a printed report and on a dark slide.
#let schemes = (
  light: (
    ground: white, surface: hs.wash, edge: hs.rule, text: hs.ink, soft: hs.muted,
    strong: hs.ink, link: hs.blue-text,
    red: hs.red-text, blue: hs.blue-text, gold: hs.gold-text, green: hs.green-text,
    head-fill: hs.plate, head-text: white,
  ),
  dark: (
    ground: hs.ground, surface: hs.plate, edge: hs.edge, text: rgb("#E8ECEE"), soft: rgb("#A9B4BC"),
    strong: white, link: hs.blue-light,
    red: hs.red-light, blue: hs.blue-light, gold: hs.gold, green: hs.green,
    head-fill: hs.label, head-text: rgb("#E8ECEE"),
  ),
)
#let _scheme = state("hackspace-scheme", "light")
#let _c() = schemes.at(_scheme.get())

#let display-font = "Archivo 68"
#let body-font = "Archivo"
#let mono-font = "JetBrains Mono"

// ---------------------------------------------------------------- marks

// The four tool kinds, which double as the logo. Drawn on a 100-unit circle.
#let kinds = (
  wood: (color: hs.red, name: "Wood and metal"),
  code: (color: hs.blue, name: "Code"),
  elec: (color: hs.gold, name: "Electronics"),
  craft: (color: hs.green, name: "Craft and fibre"),
)
#let _art = (
  wood: "<circle cx='50' cy='50' r='50' fill='#C34E4B'/><g transform='rotate(36 50 50)' fill='#fff'><path fill-rule='evenodd' d='M16 35 H33 V65 H16 Q9 65 9 58 V42 Q9 35 16 35 Z M17 42 V51 Q17 55 21 55 H27 V42 Z'/><path d='M34 40 L86 47 L86.0 55.0 L81.6 61.4 L80.2 55.8 L75.8 62.2 L74.4 56.6 L70.1 62.9 L68.7 57.3 L64.3 63.7 L62.9 58.1 L58.5 64.5 L57.1 58.9 L52.7 65.3 L51.3 59.7 L46.9 66.1 L45.6 60.4 L41.2 66.8 L39.8 61.2 L35.4 67.6 L34 62 Z'/><circle cx='44' cy='48' r='2.2' fill='#C34E4B'/><circle cx='54' cy='49.5' r='2.2' fill='#C34E4B'/></g>",
  code: "<circle cx='50' cy='50' r='50' fill='#3D84AF'/><g fill='none' stroke='#fff' stroke-width='8' stroke-linejoin='miter'><path d='M40 31 L22 50 L40 69'/><path d='M60 31 L78 50 L60 69'/><path d='M56 24 L44 76' stroke-width='6'/></g>",
  elec: "<circle cx='50' cy='50' r='50' fill='#D8A300'/><g fill='#fff'><rect x='31' y='18' width='5' height='15' rx='1.5'/><rect x='45' y='18' width='5' height='15' rx='1.5'/><path d='M26 32 H55 V42 Q55 55 44 58 H37 Q26 55 26 42 Z'/><rect x='38' y='57' width='5' height='7'/></g><path d='M40.5 63 C40.5 84 58 86 60 72 C61.5 62 64 57 72 57' fill='none' stroke='#fff' stroke-width='3.5' stroke-linecap='round'/>",
  craft: "<circle cx='50' cy='50' r='50' fill='#89B108'/><g fill='#fff'><rect x='32' y='23' width='36' height='8' rx='3'/><rect x='39' y='30' width='22' height='40'/><rect x='32' y='69' width='36' height='8' rx='3'/></g><g stroke='#89B108' stroke-width='1.6' opacity='.7'><path d='M39 38 H61 M39 45 H61 M39 52 H61 M39 59 H61'/></g><path d='M28 84 L74 24' stroke='#89B108' stroke-width='7' stroke-linecap='round'/><path d='M28 84 L74 24' stroke='#fff' stroke-width='2.6' stroke-linecap='round'/><ellipse cx='70.5' cy='28.6' rx='1' ry='2.6' transform='rotate(37 70.5 28.6)' fill='#89B108'/>",
)
#let _svg(view, body) = bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='" + view + "'>" + body + "</svg>")

// One tool-kind mark, sized to the text by default: #kind-mark("wood")
#let kind-mark(kind, size: 1em) = {
  assert(kind in kinds, message: "kind-mark: unknown kind " + repr(kind) + "; use one of " + kinds.keys().join(", "))
  box(baseline: 18%, image(_svg("0 0 100 100", _art.at(kind)), format: "svg", height: size, alt: kinds.at(kind).name))
}

// The logo: the four marks on a two-by-two grid, as on the website.
#let logo(size: 3em) = image(
  _svg("0 0 208 208",
    "<g>" + _art.wood + "</g>"
    + "<g transform='translate(108 0)'>" + _art.code + "</g>"
    + "<g transform='translate(0 108)'>" + _art.elec + "</g>"
    + "<g transform='translate(108 108)'>" + _art.craft + "</g>"),
  format: "svg", height: size, alt: "Cambridge Hackspace")

// The four colors as a strip of identical segments, in the logo's order.
#let stripe(height: 4pt, gap: 3pt) = grid(
  columns: (1fr,) * 4, column-gutter: gap,
  ..(hs.red, hs.blue, hs.gold, hs.green).map(c => rect(width: 100%, height: height, fill: c)))

// ---------------------------------------------------------------- pieces

// Label-maker tape: white mono capitals on a black strip. #tape[Wood shop]
#let tape(body, fill: none) = context box(
  fill: if fill == none { hs.label } else { fill },
  inset: (x: 0.45em, y: 0.3em), outset: (y: 0.05em), radius: 1.5pt, baseline: 0.2em,
  text(font: mono-font, weight: "bold", size: 0.72em, tracking: 0.14em, fill: rgb("#E8ECEE"), upper(body)))

// A status pill. `status` covers the usual words; `tag` takes any label and
// one of the four brand colors by name (red, blue, gold, green).
#let tag(body, color) = context {
  let c = _c()
  assert(color in ("red", "blue", "gold", "green"), message: "tag: color must be red, blue, gold or green, not " + repr(color))
  let base = hs.at(color)
  box(
    inset: (x: 0.5em, y: 0.28em), radius: 1.5pt, baseline: 0.22em,
    fill: if _scheme.get() == "light" { base.lighten(84%) } else { base.transparentize(82%) },
    stroke: 0.6pt + base,
    text(font: mono-font, weight: "bold", size: 0.7em, tracking: 0.08em, fill: c.at(color), upper(body)))
}
#let statuses = (
  done: ("Done", "green"),
  active: ("In progress", "blue"),
  open: ("Open", "gold"),
  waiting: ("Waiting", "gold"),
  blocked: ("Blocked", "red"),
  overdue: ("Overdue", "red"),
)
#let status(kind, label: none) = {
  assert(kind in statuses, message: "status: unknown kind " + repr(kind) + "; use one of " + statuses.keys().join(", "))
  let (word, color) = statuses.at(kind)
  tag(if label == none { word } else { label }, color)
}

// A headline figure. Put several in a grid; they line up because they are
// identical. `kind` colors the top edge with that tool kind's color.
#let stat(value, caption, note: none, kind: none) = context {
  let c = _c()
  block(width: 100%, inset: (x: 0pt, top: 0.45em, bottom: 0.2em),
    stroke: (top: 2.5pt + if kind == none { c.text } else { kinds.at(kind).color }),
    stack(spacing: 0.5em,
      text(font: display-font, size: 2.5em, fill: c.strong, features: ("tnum",), top-edge: "cap-height", bottom-edge: "baseline", value),
      text(font: mono-font, weight: "bold", size: 0.72em, tracking: 0.1em, fill: c.text, upper(caption)),
      ..if note != none { (text(size: 0.82em, fill: c.soft, note),) },
    ))
}

// A boxed block titled with label-maker tape. `kind` adds that kind's mark.
#let panel(title: none, kind: none, body) = context {
  let c = _c()
  block(width: 100%, fill: c.surface, stroke: 0.6pt + c.edge, radius: 2pt, inset: 1em, breakable: false)[
    #if title != none or kind != none {
      if kind != none { kind-mark(kind, size: 1.15em); h(0.4em) }
      if title != none { tape(title) }
      v(0.25em)
    }
    #body
  ]
}

// A row of dated cards: key-dates(("Tue Jan 6", [Board meeting.]), ...)
#let key-dates(..items, height: auto) = context {
  let c = _c()
  let rows = items.pos()
  grid(columns: (1fr,) * rows.len(), column-gutter: 0.6em,
    ..rows.map(((when, what)) => block(width: 100%, height: height, inset: 0.7em,
      fill: c.surface, stroke: (top: 2pt + c.text, rest: 0.6pt + c.edge))[
      #text(font: mono-font, weight: "bold", size: 0.8em, fill: c.strong, upper(when))
      #v(-0.3em)
      #text(size: 0.9em, what)
    ]))
}

// An in-table bar. bar(12, 40) or bar(12, 40, kind: "elec").
#let bar(value, max, width: 1fr, kind: none) = context {
  let c = _c()
  let fill = if kind == none { c.text } else { kinds.at(kind).color }
  let frac = if max == 0 { 0 } else { calc.min(value / max, 1) }
  box(width: 100%, height: 0.75em, baseline: 0.05em, fill: c.surface,
    box(width: frac * 100%, height: 100%, fill: fill))
}

// A table with a header row: sheet((1.6in, 1fr), ("Tool", "Status"), [a], [b], ...)
#let sheet(columns, head, ..cells) = table(
  columns: columns,
  table.header(..head.map(h => [#h])),
  ..cells,
)

// ---------------------------------------------------------------- shared type

#let _type(size, body) = {
  set text(font: body-font, size: size, lang: "en", region: "us", hyphenate: false)
  set par(leading: 0.62em, spacing: 1.05em, justify: false)
  // List markers are drawn, not typed: Archivo has no ▪, and a glyph borrowed
  // from another font is a silent fallback.
  set list(indent: 0.2em, body-indent: 0.55em, spacing: 0.65em, marker: (
    box(width: 0.34em, height: 0.34em, baseline: -0.12em, fill: luma(50%)),
    box(width: 0.34em, height: 0.1em, baseline: -0.24em, fill: luma(50%)),
  ))
  set enum(indent: 0.2em, body-indent: 0.5em, spacing: 0.65em)
  show strong: set text(weight: "bold")
  show raw: set text(font: mono-font, size: 0.92em)
  body
}

#let _tables(body) = context {
  let c = _c()
  set table(
    stroke: (x, y) => (bottom: 0.5pt + c.edge),
    inset: (x: 0.55em, y: 0.5em),
    fill: (x, y) => if y == 0 { c.head-fill },
    align: left + horizon,
  )
  show table.cell.where(y: 0): set text(font: mono-font, weight: "bold", size: 0.72em, tracking: 0.1em, fill: c.head-text)
  show table.cell.where(y: 0): it => upper(it)
  show table: set text(features: ("tnum",))
  body
}

#let _footer(lead, size: 7pt) = context {
  let c = _c()
  set text(font: mono-font, size: size, tracking: 0.12em, fill: c.soft)
  grid(columns: (auto, 1fr, auto), align: (left + horizon, center, right + horizon), column-gutter: 1em,
    upper(lead), [],
    upper[#counter(page).display() / #counter(page).final().first()])
}

// ---------------------------------------------------------------- report

// A printed report on US letter. Every argument is optional; with no title
// there is no title plate, for documents that open on their own heading.
#let report(
  title: none,
  subtitle: none,
  kicker: none,       // the small label over the title: "Board report", "Safety notice"
  date: none,
  author: none,
  footer: none,       // replaces the footer text (default: the title)
  paper: "us-letter",
  margin: (x: 0.75in, top: 0.7in, bottom: 0.8in),
  size: 10pt,
  body,
) = {
  _scheme.update("light")
  set document(title: title) if title != none
  set page(paper: paper, margin: margin, fill: white,
    footer: _footer("Cambridge Hackspace" + if footer != none { [ · #footer] } else if title != none { [ · #title] } else { [] }))
  show: _type.with(size)
  set text(fill: hs.ink)
  show link: set text(fill: hs.blue-text)
  show raw.where(block: true): it => block(width: 100%, fill: hs.wash, inset: 0.8em, radius: 2pt, it)
  show quote.where(block: true): it => block(inset: (left: 1em, y: 0.2em), stroke: (left: 1.5pt + hs.ink), it.body)

  set heading(numbering: none)
  show heading: set block(sticky: true)
  show heading.where(level: 1): it => block(above: 1.6em, below: 0.75em)[
    #text(font: display-font, size: 1.75em, fill: hs.ink, tracking: 0.01em, upper({
      if it.numbering != none { counter(heading).display(it.numbering); h(0.45em) }
      it.body
    }))
    #v(-0.62em)
    #line(length: 100%, stroke: 0.8pt + hs.ink)
  ]
  show heading.where(level: 2): it => block(above: 1.35em, below: 0.6em,
    text(weight: "bold", size: 1.2em, {
      if it.numbering != none { counter(heading).display(it.numbering); h(0.4em) }
      it.body
    }))
  show heading.where(level: 3): it => block(above: 1.2em, below: 0.55em,
    text(font: mono-font, weight: "bold", size: 0.78em, tracking: 0.12em, fill: hs.muted, upper(it.body)))
  show: _tables

  if title != none {
    block(width: 100%, fill: hs.plate, radius: 2pt, inset: (x: 18pt, y: 16pt), below: 6pt)[
      #grid(columns: (auto, 1fr, auto), column-gutter: 16pt, align: (horizon, horizon, top),
        logo(size: 50pt),
        [
          #if kicker != none { text(font: mono-font, weight: "bold", size: 7.5pt, tracking: 0.16em, fill: rgb("#A9B4BC"), upper(kicker)); v(-0.2em) }
          #par(leading: 0.3em, text(font: display-font, size: 28pt, fill: white, upper(title)))
          #if subtitle != none { v(-0.1em); text(size: 11pt, fill: rgb("#C9D1D6"), subtitle) }
        ],
        if date != none or author != none {
          set align(right)
          set text(font: mono-font, size: 7.5pt, tracking: 0.1em, fill: rgb("#A9B4BC"))
          if date != none { upper(date) }
          if date != none and author != none { linebreak() }
          if author != none { upper(author) }
        },
      )
    ]
    stripe()
    v(0.8em)
  }
  body
}

// ---------------------------------------------------------------- slides

// A 16:9 deck as a PDF. Each level-2 heading starts a slide; a level-1
// heading makes a section slide. scheme: "dark" (the workshop) or "light"
// (for printing or a bright room).
#let slides(
  title: none,
  subtitle: none,
  kicker: none,
  date: none,
  author: none,
  footer: none,
  scheme: "dark",
  size: 20pt,
  body,
) = {
  assert(scheme in schemes, message: "slides: scheme must be dark or light, not " + repr(scheme))
  _scheme.update(scheme)
  let c = schemes.at(scheme)
  set document(title: title) if title != none
  set page(width: 13.333in, height: 7.5in, fill: c.ground,
    margin: (x: 0.7in, top: 0.6in, bottom: 0.75in),
    footer: context {
      if title != none and counter(page).get().first() == 1 { return }
      _footer("Cambridge Hackspace" + if footer != none { [ · #footer] } else if title != none { [ · #title] } else { [] }, size: 9pt)
    })
  show: _type.with(size)
  set text(fill: c.text)
  set list(spacing: 0.8em)
  show link: set text(fill: c.link)
  show raw.where(block: true): it => block(width: 100%, fill: c.surface, stroke: 0.6pt + c.edge, inset: 0.7em, radius: 2pt, text(size: 0.8em, it))
  show: _tables

  set heading(numbering: none)
  // Section slide: the title alone, low on the slide, over the stripe.
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    v(1fr)
    text(font: mono-font, weight: "bold", size: 0.6em, tracking: 0.16em, fill: c.soft, upper[Section])
    v(-0.2em)
    par(leading: 0.25em, text(font: display-font, size: 3.2em, fill: c.strong, upper(it.body)))
    v(0.3em)
    stripe(height: 6pt, gap: 5pt)
    v(0.6fr)
  }
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    block(below: 0.9em, par(leading: 0.25em,
      text(font: display-font, size: 1.9em, fill: c.strong, upper(it.body))))
  }
  show heading.where(level: 3): it => block(above: 1em, below: 0.5em,
    text(font: mono-font, weight: "bold", size: 0.7em, tracking: 0.14em, fill: c.soft, upper(it.body)))

  if title != none {
    grid(columns: (1fr, auto), align: (bottom, top),
      [], logo(size: 1.1in))
    v(1fr)
    if kicker != none { text(font: mono-font, weight: "bold", size: 0.65em, tracking: 0.16em, fill: c.soft, upper(kicker)); v(-0.1em) }
    par(leading: 0.22em, text(font: display-font, size: 3.6em, fill: c.strong, upper(title)))
    if subtitle != none { v(-0.2em); text(size: 1.1em, fill: c.soft, subtitle) }
    v(0.5em)
    stripe(height: 6pt, gap: 5pt)
    v(0.3em)
    if date != none or author != none {
      set text(font: mono-font, size: 0.6em, tracking: 0.12em, fill: c.soft)
      upper((author, date).filter(x => x != none).join[ · ])
    }
    v(0.4fr)
    pagebreak(weak: true)
  }
  body
}
