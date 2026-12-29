// A members' meeting deck in plain Typst: a 16:9 PDF. Sample content.
// Render (from the repo root): make examples
// Add `scheme: "light"` to slides.with(...) for a deck to print.
#import "../hackspace.typ": *

#show: slides.with(
  kicker: [Members' meeting],
  title: [The year ahead],
  subtitle: [What we built in 2026 and what comes next],
  date: [January 13, 2027],
  author: [Cambridge Hackspace board],
)

= 2026 in review

== What we built

#grid(
  columns: (1fr,) * 4,
  column-gutter: 0.8em,
  stat("84", [Members], kind: "wood"),
  stat("31", [Inductions], kind: "code"),
  stat("212", [Visits in Dec], kind: "elec"),
  stat("9", [Workshops], kind: "craft"),
)

#v(0.6em)

- A rebuilt wood shop, with dust extraction on every tool.
- Card sign-in at the front door.
- Monthly workshops, three of them open to the public.

== The tools

#sheet(
  (3.4in, auto, 1fr),
  ("Tool", "Status", "Next"),
  [#kind-mark("wood") Laser cutter], status("done"), [Second trainer],
  [#kind-mark("elec") 3D printers], status("active"), [Hot end on order],
  [#kind-mark("code") Members' server], status("blocked"), [New switch],
)

= What comes next

== Three proposals

#grid(
  columns: (1fr,) * 3,
  column-gutter: 0.8em,
  panel(title: [Saturdays], kind: "wood")[Open at 9 a.m. until March, as a trial.],
  panel(title: [Training], kind: "code")[A second laser trainer to halve the wait.],
  panel(title: [Craft corner], kind: "craft")[A permanent home for the sewing machines.],
)

== Dates

#key-dates(
  ("Sat Jan 10", [Laser induction.]),
  ("Tue Jan 13", [Board meeting.]),
  ("Sat Jan 24", [Intro to soldering.]),
)

#v(1fr)
#text(size: 0.7em, fill: luma(150))[Sample data: every figure in this deck is invented to show the layout.]
