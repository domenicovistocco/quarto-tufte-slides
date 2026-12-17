#show: tufte-slides.with(
  title: [$title$],
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
  who: ($for(author)$[$author$],$endfor$$if(institute)$[$for(institute)$$institute$$sep$, $endfor$],$endif$$if(date)$[$date$],$endif$),
$if(lang)$
  lang: "$lang$",
$endif$
)
