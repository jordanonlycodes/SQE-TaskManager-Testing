#let navy = rgb("203954")
#let graphite = rgb("303b46")
#let accent = rgb("4e7b82")
#let pale = rgb("eef2f5")
#let base = "https://github.com/jordanonlycodes/SQE-TaskManager-Testing/blob/b11a776570d5f80af8cd9613484c3a5d5551bb7a/"
#let repo(path, title: none) = link(base + path, text(if title == none {path} else {title}))
#let tbl(caption, headers, rows, widths: auto, size: 8.6pt) = {
  figure(
    table(columns: widths, align: left + top, inset: 5pt, stroke: (bottom: .35pt + rgb("cbd4dd")),
      fill: (x,y) => if y == 0 {navy} else if calc.rem(y,2)==0 {pale} else {white},
      table.header(..headers.map(h => text(fill:white, weight:"bold", size:size, h))),
      ..rows.flatten().map(c => text(size:size,c))
    ), kind: table, supplement: [Table], caption: caption,
  )
}
#let note(body) = block(width:100%,fill:pale,inset:9pt,stroke:(left:2pt+accent))[#text(size:9pt,body)]
#let source(path) = block(above:3pt,below:3pt)[#text(size:8pt,fill:accent)[Source: #repo(path)]]
#let photo(file, caption, width:100%) = figure(image("assets/"+file,width:width),caption:caption)
#let section(title) = {pagebreak(weak:true); heading(level:1,title)}
