// Quarto front matter -> slides() in hackspace.typ. Each ## heading starts a
// slide and each # heading makes a section slide. hackspace-scheme: dark
// (default) or light.
#show: doc => slides(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(kicker)$
  kicker: [$kicker$],
$endif$
$if(date)$
  date: [$date$],
$endif$
$if(by-author)$
  author: [$for(by-author)$$it.name.literal$$sep$, $endfor$],
$endif$
$if(footer)$
  footer: [$footer$],
$endif$
$if(hackspace-scheme)$
  scheme: "$hackspace-scheme$",
$endif$
  doc,
)
