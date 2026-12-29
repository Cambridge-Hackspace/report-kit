// A monthly report in plain Typst. Sample content, not real figures.
// Render (from the repo root): make examples
#import "../hackspace.typ": *

#show: report.with(
  kicker: [Monthly report],
  title: [The space in December],
  subtitle: [Members, tools and the year ahead],
  date: [January 5, 2027],
  author: [Board of directors],
)

#grid(
  columns: (1fr,) * 4,
  column-gutter: 14pt,
  stat("84", [Members], note: [6 joined, 2 left], kind: "wood"),
  stat("31", [Inductions], note: [laser and bandsaw lead], kind: "code"),
  stat("212", [Visits], note: [card sign-ins], kind: "elec"),
  stat("9", [Workshops], note: [3 open to the public], kind: "craft"),
)

#v(0.4em)

#panel(title: [The short version])[
  - Membership grew for the fourth month running.
  - The laser tube was replaced; the laser is back in service.
  - Two decisions need a board vote at the January meeting.
]

= Tools

#sheet(
  (1.5in, auto, 1fr, 1.1in),
  ("Tool", "Status", "Note", "Use (hours)"),
  [#kind-mark("wood") Bandsaw], status("done"), [Blade and guides replaced.], bar(38, 60, kind: "wood"),
  [#kind-mark("wood") Laser cutter], status("done"), [New tube; recalibrated.], bar(60, 60, kind: "wood"),
  [#kind-mark("elec") 3D printers], status("active"), [One of three waiting on a hot end.], bar(44, 60, kind: "elec"),
  [#kind-mark("craft") Sewing machines], status("open"), [Servicing booked for January.], bar(12, 60, kind: "craft"),
  [#kind-mark("code") Members' server], status("blocked"), [Waiting on the new switch.], bar(0, 60, kind: "code"),
)

= Coming up

#key-dates(
  ("Tue Jan 6", [Project night, open to everyone.]),
  ("Sat Jan 10", [Laser induction, four places.]),
  ("Tue Jan 13", [Board meeting.]),
  ("Sat Jan 24", [Intro to soldering.]),
)

= Decisions for the board

== Extended hours on weekends

Members have asked for the space to open at 9 a.m. on Saturdays. Two keyholders
have offered to cover the first month; the vote is whether to try it until March.

== A second laser induction trainer

One trainer runs every laser induction, and the waiting list is five weeks long.
The proposal is to train a second member, at no cost beyond their time.

=== Sample data

Every figure in this report is invented to show the layout.
