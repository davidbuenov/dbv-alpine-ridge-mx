// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide & Technical Manual (Main Typst Entry)
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================

#import "styles.typ": *

#let juego-version = "v0.3.0"
#let guia-version = "v0.7.0"
#let es-es = lang-doc == "es"
#let fecha-edicion = if es-es { "Diciembre 2026" } else { "December 2026" }
#let autores = "David Bueno Vallejo & David Bueno Carmona"

#let doc-titulo = if es-es {
  "DBV Alpine Ridge MX — Guía Oficial del Juego y Manual Técnico"
} else {
  "DBV Alpine Ridge MX — Official Game Guide & Technical Manual"
}

#show: manual.with(
  titulo: doc-titulo,
  autor: autores,
  juego-version: juego-version,
  guia-version: guia-version,
)

#if es-es {
  portada(
    "DBV Alpine Ridge MX",
    "Motocross Alpino Procedural en UEFN 44.10: 9 Modos (incl. Bosque Alpino y Trials 2.5D con Looping 360°), 4 Copas de 9 Etapas, Fallos y Medallas, Turbo Nitro, 6 Pilotos y Banda Sonora Original",
    juego-version,
    guia-version,
    fecha-edicion,
    autores,
    tarjetas: (
      tarjeta("9 Modos, con Bosque Alpino", color: azul)[
        Aldea alpina y túnel de hielo, `BOSQUE ALPINO` con unos 3900 pinos, `SKI JUMPING ALPINO` con torre de 85 m, `GRAND PRIX ALPINO` y `TRIALS ALPINO 2.5D` con 12 trazados y obstáculos móviles.
      ],
      tarjeta("Copas, Resumen Final & Medallas", color: naranja)[
        4 Copas de 9 etapas, cada una más difícil, + *Circuito Libre*. Resumen con tiempos, medallas y puntos al terminar, y récords por copa y modo. Todo en español e inglés.
      ],
      tarjeta("Mejoras, Trucos & 6 Pilotos en Vivo", color: morado)[
        4 mejoras, `Dirt Bike` y `Sport Bike`, Turbo Nitro progresivo (`[Q]` / `[B·○]`), 5 acrobacias que dependen del tiempo en el aire, 6 pilotos con cambio real de personaje y equilibrio Multijugador.
      ],
      tarjeta("Banda Sonora, Volumen y HUD", color: teal)[
        Álbum original de 8 pistas + *Elec Altitude*, volumen de música y efectos (`OFF` / `MIN` / `MED` / `MAX`), tres modos de HUD, minimapa y Doble Clasificación.
      ],
    ),
    hero: "architecture_hybrid.svg",
  )
} else {
  portada(
    "DBV Alpine Ridge MX",
    "Procedural Point-to-Point Alpine Motocross in UEFN 44.10: 9 Modes (incl. Alpine Forest and Trials 2.5D with a 360° Loop), 4 Cups of 9 Stages, Faults & Medals, Turbo Nitro, 6 Riders & Original Soundtrack",
    juego-version,
    guia-version,
    fecha-edicion,
    autores,
    tarjetas: (
      tarjeta("9 Modes, with Alpine Forest", color: azul)[
        Alpine village and ice tunnel, `ALPINE FOREST` with about 3900 pines, `ALPINE SKI JUMPING` with an 85 m tower, `ALPINE GRAND PRIX` and `ALPINE TRIALS 2.5D` with 12 layouts and moving obstacles.
      ],
      tarjeta("Cups, Final Summary & Medals", color: naranja)[
        4 Cups of 9 stages, each one harder, + *Freestyle*. A summary with times, medals and points at the end, and records by cup and mode. Everything in Spanish and English.
      ],
      tarjeta("Upgrades, Tricks & 6 Live Riders", color: morado)[
        4 upgrades, `Dirt Bike` and `Sport Bike`, progressive Turbo Nitro (`[Q]` / `[B·○]`), 5 tricks that depend on air time, 6 riders with a real character swap, and Multiplayer balance.
      ],
      tarjeta("Soundtrack, Volume & HUD", color: teal)[
        Original 8-track album + *Elec Altitude*, music and effects volume (`OFF` / `MIN` / `MED` / `MAX`), three HUD modes, minimap and Dual Leaderboards.
      ],
    ),
    hero: "architecture_hybrid.svg",
  )
}

#pagebreak()

// Styled Table of Contents
#block(below: 0.65em)[
  #text(size: 17pt, weight: "bold", fill: azul)[#tr("toc-title")]
  #v(2pt)
  #line(length: 100%, stroke: 1.5pt + azul)
]
#{
  set text(size: 9.0pt)
  set par(leading: 0.48em, spacing: 0.35em)
  show outline.entry.where(level: 1): it => {
    v(0.32em, weak: true)
    strong(text(fill: azul, it))
  }
  outline(title: none, depth: 2, indent: 1.1em)
}

// Bilingual Chapters (EN / ES controlled via --input lang=en or --input lang=es)
#if es-es {
  include "es/00_overview.typ"
  include "es/01_spline_procedural.typ"
  include "es/02_bike_upgrades.typ"
  include "es/03_difficulty_levels.typ"
  include "es/04_assets_technical.typ"
  include "es/05_whats_new.typ"
} else {
  include "en/00_overview.typ"
  include "en/01_spline_procedural.typ"
  include "en/02_bike_upgrades.typ"
  include "en/03_difficulty_levels.typ"
  include "en/04_assets_technical.typ"
  include "en/05_whats_new.typ"
}
