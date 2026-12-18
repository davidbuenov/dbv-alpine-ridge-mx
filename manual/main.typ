// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide & Technical Manual (Main Typst Entry)
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================

#import "styles.typ": *

#let juego-version = "v0.2.0"
#let guia-version = "v0.6.1"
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
    "Motocross Alpino Procedural en UEFN 44.10: 8 Arquetipos (incl. Trials Alpino 2.5D con Looping 360°), 4 Copas y Galerías Ilustradas, Fallos y Medallas, Turbo Nitro, 6 Pilotos en Vivo y Banda Sonora Original",
    juego-version,
    guia-version,
    fecha-edicion,
    autores,
    tarjetas: (
      tarjeta("8 Arquetipos & Trials Alpino 2.5D", color: azul)[
        Nivel `MotocrossAlpino` con aldea alpina, túnel `Ice House Hut B`, `SKI JUMPING ALPINO`, `GRAND PRIX ALPINO` (26 bloques modulares) y **`TRIALS ALPINO 2.5D`** (cámara lateral 78°, troncos de pino, looping 360° y viga I de acero).
      ],
      tarjeta("Copas, Galerías Ilustradas & Medallas", color: naranja)[
        4 Copas desbloqueables + *Freestyle Shuffle*, 13 pósteres ilustrados 16:9 en portada, `FALLOS` y Medallas (`Bronce`, `Plata`, `Oro`, `Platino`), menú *Alpine Dark Glass* (`[B]` / `[↓]`) y bilingüe ES/EN completo.
      ],
      tarjeta("Mejoras, Trucos & 6 Pilotos en Vivo", color: morado)[
        Economía persistente `weak_map` (4 ejes de mejora, `Dirt Bike` + `Sport Bike`), Turbo Nitro calibrado (`[Q]` / `[B·○]`), 5 acrobacias encadenadas, 6 pilotos con cambio real (`6× disguise_device`) y guardrails Multijugador.
      ],
      tarjeta("Banda Sonora, Audio/VFX y Récords", color: teal)[
        Álbum original de 8 pistas + *Elec Altitude* con selector en portada, 14 dispositivos Audio/VFX (`Gameplay/Phase4`), controles nativos bloqueados, minimapa, Créditos con versión (`v0.2.0`) y Doble Clasificación por nivel.
      ],
    ),
    hero: "architecture_hybrid.svg",
  )
} else {
  portada(
    "DBV Alpine Ridge MX",
    "Procedural Point-to-Point Alpine Motocross in UEFN 44.10: 8 Stage Archetypes (incl. AlpineTrials 2.5D with 360° Loop), 4 Cups & Illustrated Galleries, Faults & Medals, Live 6-Rider Swaps & Original Soundtrack",
    juego-version,
    guia-version,
    fecha-edicion,
    autores,
    tarjetas: (
      tarjeta("8 Archetypes & AlpineTrials 2.5D", color: azul)[
        High-mountain level `MotocrossAlpino` featuring the Alpine Village + `Ice House Hut B` tunnel, `SKI JUMPING ALPINO`, `GRAND PRIX ALPINO` (26 pooled blocks), and **`TRIALS ALPINO 2.5D`** (78° side camera, pine balance logs, 360° loop & steel I-beam).
      ],
      tarjeta("Cups, Illustrated Galleries & Medals", color: naranja)[
        4 unlockable Cups + *Freestyle Shuffle*, 13 illustrated 16:9 posters on the title screen, global `FALLOS` & Medals (`Bronze`–`Platinum`), *Alpine Dark Glass* in-race menu (`[B]` / `[↓]`), and full ES/EN localization.
      ],
      tarjeta("Upgrades, Tricks & 6 Live Riders", color: morado)[
        Persistent `weak_map` economy (4 upgrade axes, `Dirt Bike` + `Sport Bike`), tuned Turbo Nitro (`[Q]` / `[B·○]`), 5 chained aerial tricks, 6 specialized riders with live character swaps (`6× disguise_device`), and Multiplayer guardrails.
      ],
      tarjeta("Soundtrack, Audio/VFX & Records", color: teal)[
        Original 8-track album + *Elec Altitude* with title-screen music gallery, 14 Audio/VFX devices (`Gameplay/Phase4`), blocked native D-Pad distractions, minimap, versioned Credits (`v0.2.0`), and Dual per-level Leaderboards.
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
