// The light slide scheme, every piece once. Compiled by tests/check.sh.
#import "../../hackspace.typ": *
#show: slides.with(title: [Light scheme], scheme: "light")

== Pieces

#grid(columns: (1fr,) * 2, column-gutter: 1em,
  stat("12", [Stat], note: [note], kind: "elec"),
  panel(title: [Panel], kind: "craft")[#status("done") #tag([Tag], "blue") #tape[Tape] #kind-mark("code")],
)

#key-dates(("Mon", [One.]), ("Tue", [Two.]))

#sheet((1fr, 1fr), ("A", "B"), [x], bar(3, 4))

- one
  - two

`code`
