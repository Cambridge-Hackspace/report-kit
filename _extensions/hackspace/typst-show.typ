// Quarto front matter -> report() in hackspace.typ. title, subtitle, date and
// author are Quarto's own keys; kicker (the label over the title) and footer
// (replaces the footer text) are the kit's.
#show: doc => report(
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
$if(papersize)$
  paper: "$papersize$",
$endif$
  doc,
)
