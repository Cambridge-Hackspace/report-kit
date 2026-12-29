# Cambridge Hackspace report kit

The hackspace's look for printed reports and slide decks, for
[Typst](https://typst.app) and [Quarto](https://quarto.org). One source file
can become a PDF report, a PDF deck, a browser deck and an editable PowerPoint
file, all in the same family.

The look comes from the hackspace's own marks and the CS:S "workshop" design:

| | |
|---|---|
| Marks | The logo's four circles: red saw `#C34E4B`, blue code `#3D84AF`, mustard plug `#D8A300`, green spool `#89B108`. They double as tool-kind markers: `wood`, `code`, `elec`, `craft`. |
| Display | **Archivo 68**: Archivo Black at 68% width, in capitals. |
| Text | **Archivo** |
| Labels and code | **JetBrains Mono**, in letter-spaced capitals for labels |
| Paper | White, ink `#14191E`, a dark steel title plate over the four-color stripe |
| Screens | Dark steel: ground `#161B20`, plates `#222A31`, edges `#3B4751` |

## What you can make

| What | Typst | Quarto format | Example |
|---|---|---|---|
| Printed report (US letter PDF) | `report()` | `hackspace-typst` | `examples/report.typ`, `examples/monthly-report.qmd` |
| Slide deck as a PDF (16:9) | `slides()` | `hackspace-slides-typst` | `examples/deck.typ`, `examples/members-meeting.qmd` |
| Slide deck in the browser | | `hackspace-revealjs` | `examples/members-meeting.qmd` |
| Editable PowerPoint deck | | `hackspace-pptx` | `examples/members-meeting.qmd` |

`members-meeting.qmd` renders to all three deck formats from one file.

## House rules

Many members are autistic or ADHD, and the kit is built for them:

- **Nothing is tilted, and everything sits on one grid.** Pieces in a row are
  identical: same size, same edges, same baselines.
- **Wear lives in surfaces, never in letterforms.** Type stays crisp.
- **Nothing is random.** The same source renders the same document.
- **Every number agrees with every other.** Reports read data; they don't
  retype it.
- **Gold and green are fills and marks, never text on white** (2.3:1 and 2.5:1
  contrast). Each brand color has a `-text` partner that clears 4.5:1 on paper,
  and red and blue have `-light` partners for the dark slides.
- **American English**, the website's.

## Use it from Quarto

`quarto add` can't fetch a private repo, so install from a clone:

```sh
gh repo clone Cambridge-Hackspace/report-kit /path/to/report-kit
sh /path/to/report-kit/tools/install.sh your-project
```

This copies both extensions into `your-project/_extensions/` and records the kit
commit in `_extensions/hackspace/KIT-VERSION`. Run it again to update.

```yaml
---
kicker: Monthly report          # the small label over the title
title: The space in December
subtitle: Members, tools and the year ahead
date: 2027-01-05
author: Board of directors
format: hackspace-typst         # or the deck formats, several at once:
# format:
#   hackspace-revealjs: default
#   hackspace-slides-typst: default
#   hackspace-pptx: default
---
```

Also: `footer` replaces the footer text, `papersize` changes the paper, and
`hackspace-scheme: light` gives a PDF deck a white ground for printing.

In decks, each `##` heading starts a slide and each `#` heading makes a section
slide.

### The pieces, in Markdown

Written once, rendered natively in every format. Markdown tables pick up the
kit's table style on their own.

```markdown
[]{.status .done}                   done, active, open, waiting, blocked, overdue
[Booked]{.status .open}             the same pill with your own word
[Spare]{.tag .blue}                 any word in red, blue, gold or green
[Wood shop]{.tape}                  label-maker tape
[]{.kind .wood}                     a tool-kind mark: wood, code, elec, craft

::: stats
::: {.stat value="84" caption="Members" note="6 joined, 2 left" kind="wood"}
:::
::: {.stat value="31" caption="Inductions" kind="code"}
:::
:::

::: {.panel title="The short version" kind="craft"}
- Membership grew for the fourth month running.
:::

::: panels                          panels side by side
::: {.panel title="Saturdays"}
Open at 9 a.m.
:::
::: {.panel title="Training"}
A second laser trainer.
:::
:::

::: key-dates
Sat Jan 10
: Laser induction.

Tue Jan 13
: Board meeting.
:::
```

A misspelled word (`.status .dnoe`, `kind="wod"`) stops the render with a
message naming it, rather than quietly printing the wrong thing. Use
`::: panels`, not Quarto's `layout-ncol`: PowerPoint has no renderer for
Quarto's layouts and drops their content.

## Use it from Typst

```typst
#import "hackspace.typ": *
#show: report.with(kicker: [Monthly report], title: [The space in December], date: [January 5, 2027])
```

```typst
#show: slides.with(title: [The year ahead], scheme: "dark")   // or "light"
```

Compile with the kit's fonts and no others, so a missing face fails instead of
quietly falling back:

```sh
typst compile --ignore-system-fonts --font-path _extensions/hackspace/fonts report.typ
```

| Piece | What it makes |
|---|---|
| `report(title:, subtitle:, kicker:, date:, author:, footer:, paper:, size:)` | A printed page: the title plate with the logo, the four-color stripe, a page-numbered footer, styled headings and tables. |
| `slides(title:, subtitle:, kicker:, date:, author:, footer:, scheme:, size:)` | A 16:9 deck. Title slide, section slides from `=`, a slide per `==`. |
| `stat(value, caption, note:, kind:)` | A headline figure. Put several in a `grid`. |
| `panel(title:, kind:)[...]` | A boxed block titled with tape. |
| `status(kind, label:)` / `tag(body, color)` | A status pill. |
| `tape[...]` | Label-maker tape. |
| `kind-mark(kind, size:)` / `logo(size:)` | A tool-kind mark; the four-circle logo. |
| `key-dates((date, text), ...)` | A row of dated cards. |
| `bar(value, max, kind:)` | An in-table bar. |
| `sheet(columns, head, ..cells)` | A table with a header row. |
| `stripe(height:, gap:)` | The four-color stripe. |
| `hs`, `schemes`, `kinds` | The palette, the two grounds and the four kinds, for anything custom. |

Pieces read the ground they sit on, so the same `stat` works on paper and on a
dark slide.

## PowerPoint

`hackspace-pptx` uses `_extensions/hackspace/reference.pptx`: pandoc's own
layouts with the kit's theme colors (the four brand colors are accents 1 to 4),
fonts, and capital, left-set titles. Install the fonts from
`_extensions/hackspace/fonts/` on any machine that edits the deck; without them
PowerPoint substitutes its own.

## Working on the kit

```sh
make check      # everything below, and every example in every format
make generate   # after changing hackspace.typ, the SCSS or the PowerPoint builder
make examples   # render the examples into out/
tests/mutate.sh # break each guarded thing and confirm make check notices
```

`make check` needs `typst`, `quarto`, and a Python with the packages in
`tests/requirements.txt`; with [uv](https://docs.astral.sh/uv/) that's
automatic. CI runs it on every push, once with the pinned Typst and once with
the Typst inside Quarto.

- **`hackspace.typ` is the source.** Both Quarto extensions carry a copy as
  `typst-template.typ`, because Quarto inlines its template; `make sync` copies
  it and `make check` fails if a copy drifts.
- **Colors live in four files:** `hackspace.typ`, `hackspace.scss`,
  `tools/build-reference-pptx.py`, and the words and kinds in `hackspace.lua`.
  `tests/agree.py` reads each one and fails when they disagree.
- **Generated files:** `fonts.scss` (the faces as WOFF2 data URIs, so decks load
  nothing from the internet), `marks.scss` (the logo and marks, read from
  `hackspace.typ`) and `reference.pptx`. `make check` rebuilds each and compares.
- **Fonts:** `make fonts` re-fetches them from pinned, checksummed upstream
  files and re-cuts Archivo 68. The output is byte-for-byte reproducible.
- Name a Quarto example differently from every Typst one: Quarto writes
  `<name>.typ` beside `<name>.qmd` and deletes it afterwards.

## Fonts and license

Archivo and JetBrains Mono are under the SIL Open Font License 1.1; the license
texts sit beside the fonts. Archivo 68 is a static instance of Archivo's variable
font (width 68, weight 900); Archivo's license declares no Reserved Font Name,
so the renamed cut is allowed.

The kit's code and docs are licensed as described in [LICENSE](LICENSE). The
hackspace's logo and marks are excluded from that grant.

## Known limits

- **The marks are redrawn.** The four-circle logo and the kind marks are vector
  redrawings of the website's PNG icons. Swap in official vectors if they exist.
- **PowerPoint gets the theme, not the workshop look:** colors, fonts and title
  style, but a white ground, and pieces arrive as plain text.
- **Quarto callouts** draw their icons with Font Awesome, which Quarto fetches
  as a Typst package the first time it renders one.
