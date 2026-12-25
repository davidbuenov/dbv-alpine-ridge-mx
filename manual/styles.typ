// =============================================================================
// Alpine Ridge MX — Official Game Guide & Technical Manual (Typst Design System)
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Adapted from DBV Unreal AI Manual Styles · https://github.com/davidbuenov/dbv-unreal-ai
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================

// Default preview settings in DBV Typst Editor (override via --input lang=es / version=player)
#let lang-previo = "en"
#let version-previa = "dev"

#let lang-doc = sys.inputs.at("lang", default: lang-previo)
#let version-doc = sys.inputs.at("version", default: version-previa)
#let es-dev = version-doc == "dev"

// ---------- Editorial Palette (DBV Unreal AI style) ----------
#let azul = rgb("#163A5F")        // Slate navy (titles, structural rules)
#let acento = rgb("#2563EB")      // Electric blue (links, buttons, badges)
#let teal = rgb("#0F766E")        // Teal (tips, technical specs, flows)
#let verde = rgb("#15803D")       // Green (verification, done milestones)
#let naranja = rgb("#C2410C")     // Orange (design decisions, gameplay mechanics)
#let morado = rgb("#6D28D9")      // Purple (procedural math, AI/asset prompts, dev notes)
#let rojo = rgb("#B91C1C")        // Red (UEFN constraints, critical warnings)
#let gris = rgb("#475569")        // Slate gray (subtitles, metadata)
#let gris-claro = rgb("#CBD5E1")  // Subtle borders
#let superficie = rgb("#F8FAFC")  // Clean card surface

// ---------- i18n UI Strings (EN / ES) ----------
#let ui-strings = (
  en: (
    chapter-prefix: "Chapter",
    objective: "Chapter goal",
    concept: "Key concept",
    decision: "Design decision",
    technical: "Technical specification",
    tip: "Practical tip",
    warning: "UEFN constraint / Watch out",
    evidence: "Verification criteria",
    deepen: "Go deeper",
    dev-note: "Developer & architecture note",
    prompt: "Asset / AI generation prompt",
    figure: "Figure",
    screenshot: "Screenshot",
    edition-player: "GAME GUIDE & PLAYER HANDBOOK",
    edition-dev: "GAME DESIGN & TECHNICAL GUIDE · DEVELOPER EDITION",
    toc-title: "Table of contents",
    footer-brand: "DBV Alpine Ridge MX (UEFN 44) · Official Game Guide",
    game-version-label: "Game",
    version-label: "Guide",
    license-line: "UEFNBootcampVerseProject · Built with DBV Unreal AI & Scene Graph / Verse",
    lang-status: "Languages: EN (active) · ES (bilingual edition)",
  ),
  es: (
    chapter-prefix: "Capítulo",
    objective: "Objetivo del capítulo",
    concept: "Concepto clave",
    decision: "Decisión de diseño",
    technical: "Especificación técnica",
    tip: "Recomendación práctica",
    warning: "Restricción de UEFN / Atención",
    evidence: "Criterios de verificación",
    deepen: "Para profundizar",
    dev-note: "Nota de desarrollo y arquitectura",
    prompt: "Prompt de generación de assets / IA",
    figure: "Figura",
    screenshot: "Captura",
    edition-player: "GUÍA DEL JUEGO Y MANUAL DEL JUGADOR",
    edition-dev: "GUÍA DE DISEÑO Y TÉCNICA · EDICIÓN DESARROLLO",
    toc-title: "Índice de contenidos",
    footer-brand: "DBV Alpine Ridge MX (UEFN 44) · Guía Oficial del Juego",
    game-version-label: "Juego",
    version-label: "Guía",
    license-line: "UEFNBootcampVerseProject · Creado con DBV Unreal AI y Scene Graph / Verse",
    lang-status: "Idiomas: ES (activo) · EN (edición bilingüe)",
  ),
)

#let tr(key) = ui-strings.at(lang-doc, default: ui-strings.en).at(key, default: key)

// ---------- Inline Badges & Controls ----------
#let etiqueta(texto, color) = box(
  fill: color.lighten(86%),
  stroke: 0.6pt + color.lighten(25%),
  inset: (x: 5pt, y: 2.2pt),
  radius: 3pt,
  baseline: 2pt,
)[#text(size: 7.5pt, fill: color.darken(22%), weight: "bold")[#texto]]

#let etiqueta-estado(s) = {
  let c = if s == "Done" or s == "Implementado" or s == "Completado" { verde } else if s == "In Progress" or s == "En curso" { acento } else { naranja }
  etiqueta(s, c)
}

#let etiqueta-ue(v) = etiqueta(v, azul)
#let etiqueta-modulo(v) = etiqueta(v, teal)

#let kbd(tecla) = box(
  fill: rgb("#F1F5F9"),
  stroke: (top: 0.6pt + rgb("#94A3B8"), left: 0.6pt + rgb("#94A3B8"), right: 0.6pt + rgb("#94A3B8"), bottom: 1.5pt + rgb("#64748B")),
  inset: (x: 4.5pt, y: 1.8pt),
  radius: 3pt,
  baseline: 1.5pt,
)[#text(font: ("Cascadia Code", "Consolas"), size: 8.2pt, weight: "bold", fill: rgb("#1E293B"))[#tecla]]

#let boton(texto) = box(
  fill: rgb("#EFF6FF"),
  stroke: 0.6pt + rgb("#93C5FD"),
  inset: (x: 4.5pt, y: 1.8pt),
  radius: 3pt,
  baseline: 1.5pt,
)[#text(size: 8.5pt, weight: "semibold", fill: azul)[#texto]]

#let menu(..pasos) = {
  let items = pasos.pos()
  for (i, p) in items.enumerate() {
    if i > 0 [ #text(fill: gris)[▸] ]
    text(weight: "semibold", fill: rgb("#1E293B"))[#p]
  }
}

// ---------- Semantic Callout Boxes ----------
#let caja(titulo, color, cuerpo, insignia: none, breakable: true) = block(
  width: 100%,
  breakable: breakable,
  inset: (x: 11pt, y: 9pt),
  radius: 4pt,
  fill: color.lighten(92%),
  stroke: (
    left: 3.5pt + color,
    top: 0.4pt + color.lighten(70%),
    right: 0.4pt + color.lighten(70%),
    bottom: 0.4pt + color.lighten(70%),
  ),
  above: 0.9em,
  below: 0.9em,
)[
  #block(sticky: true, below: 0.35em)[
    #grid(
      columns: (1fr, auto),
      align: horizon,
      text(weight: "bold", fill: color.darken(18%), size: 8.8pt, tracking: 0.3pt)[#upper(titulo)],
      if insignia != none { etiqueta(insignia, color) } else { none },
    )
  ]
  #cuerpo
]

#let objetivo(cuerpo) = caja(tr("objective"), azul, cuerpo, breakable: false)
#let concepto(titulo, cuerpo) = caja(tr("concept") + ": " + titulo, azul, cuerpo)
#let decision(titulo, cuerpo, id: none) = caja(tr("decision") + ": " + titulo, naranja, cuerpo, insignia: id)
#let tecnico(titulo, cuerpo) = caja(tr("technical") + ": " + titulo, teal, cuerpo)
#let consejo(cuerpo) = caja(tr("tip"), teal, cuerpo, breakable: false)
#let atencion(cuerpo) = caja(tr("warning"), rojo, cuerpo, breakable: false)
#let evidencia(cuerpo) = caja(tr("evidence"), verde, cuerpo, breakable: false)
#let profundiza(cuerpo) = caja(tr("deepen"), gris, cuerpo)

#let prompt(titulo: none, cuerpo) = block(
  width: 100%,
  breakable: false,
  inset: (x: 12pt, y: 9pt),
  radius: 5pt,
  fill: rgb("#F5F3FF"),
  stroke: (left: 3.5pt + morado, top: 0.5pt + rgb("#DDD6FE"), right: 0.5pt + rgb("#DDD6FE"), bottom: 0.5pt + rgb("#DDD6FE")),
  above: 0.85em,
  below: 0.85em,
)[
  #text(weight: "bold", fill: morado, size: 8.5pt, tracking: 0.3pt)[
    ✦ #upper(if titulo != none { titulo } else { tr("prompt") })
  ]
  #v(0.35em)
  #set text(size: 9.6pt, fill: rgb("#1E1B4B"))
  #set par(justify: false)
  #cuerpo
]

#let nota-dev(titulo: none, cuerpo) = if es-dev {
  let heading-text = if titulo != none { tr("dev-note") + " · " + titulo } else { tr("dev-note") }
  caja(heading-text, morado, cuerpo)
} else {
  none
}

// ---------- Grid Summary Cards ----------
#let tarjeta(titulo, color: azul, cuerpo) = block(
  width: 100%,
  breakable: false,
  inset: 9pt,
  radius: 5pt,
  fill: superficie,
  stroke: (top: 2.5pt + color, left: 0.5pt + gris-claro, right: 0.5pt + gris-claro, bottom: 0.5pt + gris-claro),
)[
  #text(weight: "bold", fill: color, size: 9.8pt)[#titulo]
  #v(0.25em)
  #set text(size: 9.2pt)
  #cuerpo
]

// ---------- Styled Tables ----------
#let tabla(cols, ..celdas) = block(above: 0.7em, below: 0.9em)[
  #set text(size: 9.1pt)
  #set par(justify: false)
  #table(
    columns: cols,
    inset: (x: 7pt, y: 6pt),
    stroke: 0.5pt + gris-claro,
    fill: (x, y) => if y == 0 { azul.lighten(86%) } else if calc.odd(y) { white } else { rgb("#F8FAFC") },
    align: left + horizon,
    // A real header repeats on every page and is never left alone at the bottom of one.
    table.header(..celdas.pos().slice(0, cols.len())),
    ..celdas.pos().slice(cols.len()),
  )
]

// ---------- Figures & Screenshots ----------
#let figura(ruta, pie, ancho: 96%) = figure(
  block(
    inset: 6pt,
    radius: 5pt,
    fill: white,
    stroke: 0.5pt + gris-claro,
    image("images/" + ruta, width: ancho),
  ),
  caption: text(size: 8.8pt, fill: gris)[#pie],
  supplement: [#tr("figure")],
)

#let captura(ruta, pie, ancho: 92%) = figure(
  block(
    stroke: 0.8pt + rgb("#94A3B8"),
    radius: 5pt,
    clip: true,
    image("images/" + ruta, width: ancho),
  ),
  caption: text(size: 8.8pt, fill: gris)[#pie],
  supplement: [#tr("screenshot")],
)

// ---------- Chapter Header ----------
#let tema(numero, titulo, estado: none, modulos: (), version-ue: "UEFN 44.10") = {
  pagebreak(weak: true)
  let marca = if numero == none {
    titulo
  } else {
    tr("chapter-prefix") + " " + str(numero) + " · " + titulo
  }
  heading(level: 1)[#marca]
  let meta-items = ()
  if estado != none { meta-items.push(etiqueta-estado(estado)) }
  if version-ue != none { meta-items.push(etiqueta-ue(version-ue)) }
  for m in modulos { meta-items.push(etiqueta-modulo(m)) }
  if meta-items.len() > 0 {
    block(above: 0pt, below: 0.7em)[
      #for (i, item) in meta-items.enumerate() {
        if i > 0 { h(4pt) }
        item
      }
    ]
  }
}

// ---------- Modern Cover Page ----------
#let portada(titulo, subtitulo, juego-version, guia-version, fecha, autores, tarjetas: (), hero: none) = {
  set page(margin: (x: 2.0cm, top: 1.4cm, bottom: 1.5cm), header: none, footer: none)
  rect(width: 100%, height: 6pt, fill: azul, radius: 3pt)
  v(0.8cm)

  etiqueta(tr("game-version-label") + " " + juego-version + " · " + tr("version-label") + " " + guia-version + " · " + fecha, acento)
  v(0.25cm)
  text(size: 30pt, weight: "bold", fill: azul, tracking: -0.5pt)[#titulo]

  v(0.35cm)
  text(size: 13pt, fill: gris, weight: "regular")[#subtitulo]

  v(0.55cm)
  if es-dev {
    block(fill: morado.lighten(90%), stroke: 1.1pt + morado, inset: (x: 10pt, y: 5pt), radius: 4pt)[
      #text(size: 9.2pt, weight: "bold", fill: morado)[#tr("edition-dev")]
    ]
  } else {
    block(fill: azul.lighten(90%), stroke: 1pt + azul, inset: (x: 10pt, y: 5pt), radius: 4pt)[
      #text(size: 9.2pt, weight: "bold", fill: azul)[#tr("edition-player")]
    ]
  }

  if tarjetas.len() > 0 {
    v(0.7cm)
    grid(
      columns: (1fr, 1fr),
      gutter: 8pt,
      ..tarjetas,
    )
  }

  if hero != none {
    v(0.65cm)
    align(center)[
      #block(
        stroke: 0.8pt + rgb("#94A3B8"),
        radius: 6pt,
        clip: true,
        image("images/" + hero, width: 88%),
      )
    ]
  }

  v(1fr)
  line(length: 100%, stroke: 0.6pt + gris-claro)
  v(0.25cm)
  grid(
    columns: (1fr, auto),
    align: bottom,
    [
      #text(size: 10pt, weight: "bold", fill: azul)[#autores]
      #linebreak()
      #text(size: 8.6pt, fill: gris)[#tr("license-line")]
    ],
    align(right)[
      #text(size: 8.6pt, fill: acento)[UEFN 44.10 · Verse & Scene Graph]
      #linebreak()
      #text(size: 8.4pt, fill: gris)[#tr("lang-status")]
    ],
  )
}

// ---------- Global Document Rule ----------
#let manual(titulo: "", autor: "", juego-version: "v0.3.0", guia-version: "v0.7.0", doc) = {
  set document(title: titulo, author: autor)
  set page(
    paper: "a4",
    margin: (x: 2.1cm, top: 2.4cm, bottom: 2.2cm),
    header: context {
      if counter(page).get().first() > 1 [
        #grid(
          columns: (1fr, auto),
          align: horizon,
          text(size: 8.2pt, fill: gris, weight: "semibold")[#titulo],
          text(size: 8.0pt, fill: if es-dev { morado } else { gris })[
            #if es-dev [Dev Edition · ] #tr("game-version-label") #juego-version · #tr("version-label") #guia-version
          ],
        )
        #v(-0.4em)
        #line(length: 100%, stroke: 0.4pt + gris-claro)
      ]
    },
    footer: context {
      if counter(page).get().first() > 1 [
        #line(length: 100%, stroke: 0.4pt + gris-claro)
        #v(-0.4em)
        #grid(
          columns: (1fr, auto),
          align: horizon,
          text(size: 8.0pt, fill: gris)[#tr("footer-brand")],
          text(size: 8.5pt, weight: "bold", fill: azul)[#counter(page).display("1 / 1", both: true)],
        )
      ]
    },
  )

  set text(
    font: ("Segoe UI", "Arial"),
    size: 10pt,
    lang: lang-doc,
    fill: rgb("#1E293B"),
  )
  set par(justify: true, leading: 0.66em, spacing: 0.85em)
  set heading(numbering: none)

  show heading.where(level: 1): it => block(above: 0pt, below: 0.7em, sticky: true)[
    #text(size: 19pt, weight: "bold", fill: azul)[#it.body]
    #v(2pt)
    #line(length: 100%, stroke: 1.6pt + azul)
  ]
  show heading.where(level: 2): it => block(above: 1.25em, below: 0.55em, sticky: true)[
    #text(size: 13pt, weight: "bold", fill: azul)[#it.body]
  ]
  show heading.where(level: 3): it => block(above: 0.95em, below: 0.4em, sticky: true)[
    #text(size: 10.8pt, weight: "bold", fill: teal)[#it.body]
  ]

  show raw.where(block: false): it => box(
    fill: rgb("#F1F5F9"),
    stroke: 0.4pt + rgb("#E2E8F0"),
    inset: (x: 3.5pt, y: 1.2pt),
    radius: 2.5pt,
    baseline: 1pt,
  )[#text(font: ("Cascadia Code", "Consolas"), size: 8.7pt, fill: rgb("#0F172A"))[#it]]

  show raw.where(block: true): it => block(
    width: 100%,
    breakable: true,
    fill: rgb("#0F172A"),
    inset: (x: 10pt, y: 8pt),
    radius: 4pt,
    above: 0.65em,
    below: 0.8em,
  )[#text(font: ("Cascadia Code", "Consolas"), size: 8.4pt, fill: rgb("#E2E8F0"))[#it]]

  set list(indent: 0.7em, body-indent: 0.5em, marker: text(fill: acento, weight: "bold")[▪])
  set enum(indent: 0.7em, body-indent: 0.5em)
  show link: set text(fill: acento)

  doc
}
