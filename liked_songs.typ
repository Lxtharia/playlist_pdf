#import "@preview/prequery:0.1.0"

// ========== CONFIG ============

#let all_data = json("liked_songs_compact.json")
#let DEFAULT_THUMBNAIL = image("./default_thumb.png")
#let THUMBNAIL_FOLDER = "./_thumbs"

// ==============================

// Strange file check magickery
#import "@preview/based:0.2.0": base64
#let context-function = (context { }).func()
#let unique-string(path) = base64.encode(path)

#let maybe-image(path, default: [\u{1F5BC} Not found], ..args) = context {
  let path-label = label(unique-string(path))
  let first-time = query(context-function).len() == 0
  let used-path = query(path-label).len() > 0
  if first-time or used-path [#image(path, ..args)#path-label] else { default }
}

// Don't load the images with #prequery.image() to prevent compiler errors
// #prequery.fallback.update(true)
#let thumb( url, default: [\u{1F5BC}], ..args,) = prequery.prequery(
 (url: url, path: args.pos().at(0)),
 <web-resource>,
 maybe-image.with(default: default, ..args),
 fallback: default,
)


/// Actual code

#set text(size: 10pt)
#set page(margin: (10pt), header-ascent: 0pt)

#let filter_by_letter(data, letter) = {
  let filtered = ()
  let reg = regex("((^"+letter+".*)|(- "+letter+".*))")
  for datum in data {
    if lower(datum.title).match(reg) != none {
      filtered.push(datum)
    }
  }
  return filtered
}

#let data = all_data
#if "letter" in sys.inputs.keys() {
  let letter = sys.inputs.at("letter")
  data = filter_by_letter(all_data, letter)
  align(center)[
    #heading()[Songs I like that start with '#text(size: 1.2em, fill: blue, upper(letter))' (#data.len())]
      #h(1em)
  ]
}

#let data_row(datum) = {
  (
    // datum.id,
    table.cell(inset: 0pt,
      link(
        "https://youtube.com/watch?v=" + datum.id,
        thumb(datum.thumbnail, default: DEFAULT_THUMBNAIL, THUMBNAIL_FOLDER + "/"+datum.id+".jpg",)
      ),
    ),
    datum.title,
    [#datum.artists.join("\n")]
  )
}

#table(
  stroke: none,
  rows: (auto, 4em),
  fill: (x, y) =>
    if x == 0 and y != 0 { black }
    else if calc.odd(y) { luma(240) }
    else { white },
  columns: 3,
  row-gutter: 0pt,
  align: (center,left,left),
  table.header([Thumbnail], [Title], [Artist]),
  ..for d in data.slice(0, ) { data_row(d) }
)
