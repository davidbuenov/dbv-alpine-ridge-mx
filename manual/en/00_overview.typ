// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 0: Game Vision & Pillars
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(0, "Game Vision & Design Pillars", estado: "Done", modulos: ("Design", "Architecture", "v0.4.0"))

#objetivo[
  Explain what *DBV Alpine Ridge MX* is, what version *v0.4.0* offers, and how the project has grown since its first phase.
]

== What is DBV Alpine Ridge MX?

*DBV Alpine Ridge MX* is a *point-to-point alpine motocross* game for Fortnite, for 1 to 4 players. There are no laps: you leave the alpine village, cross the ice tunnel and race to the finish arch on a track generated from a seed and a difficulty level.

Each stage takes about *90 seconds*, and there are *nine modes*:

+ *Speed and jumps*: Alpine Ridge, Glacier Descent, Mountain Pass, Sky Bridges, Whoops Canyon, Ski Jumping and asphalt Grand Prix.
+ *Precision*: *Alpine Trials 2.5D*, with a side camera, logs, a 360° loop and obstacles that move.
+ *Nature*: *Alpine Forest*, a ground-level path among about 3900 snowy pines.

*Arcade Mix* links all nine into one cup and ends with a summary of times, medals and points. You can also play a single mode and keep going up in level without a limit.

#captura("shot_01_origin_valley.png", [The alpine valley seen from the start platform: the village street, pines, cabins and the frozen waterfall.])

#figura("architecture_hybrid.svg", [Game architecture in v0.4.0: alpine world and forest in `MotocrossAlpino`, ten Verse modules and the essential Creative devices.])

== Design Pillars

#tabla(
  (1.2fr, 3fr),
  [*Pillar*], [*How it is met*],
  [From start to finish], [Stages of about 90 s with a start, four checkpoints and a finish. Faults and time decide the medal: Bronze, Silver, Gold or Platinum.],
  [Nine modes and four cups], [Each cup has nine stages and is harder than the one before. Freestyle creates new layouts for free.],
  [Reasons to come back], [Records by cup and mode, coins, four upgrades, two bikes, six riders, five tricks and songs to unlock.],
  [An interface to your taste], [Three HUD modes, music and effects volume, keyboard or gamepad, and 18 languages, following the one you use in Fortnite.],
  [Close races], [In multiplayer the Turbo has the same cap for everyone, and riders who fall behind recharge faster. Each cup is a points championship.],
)

== Project History

#tabla(
  (0.85fr, 3.2fr),
  [*Milestone*], [*What it brought*],
  [Phases 0–1], [Idea, title, the `MotocrossAlpino` level and a step-free track engine.],
  [Phase 2], [Materials, alpine valley, checkpoints, HUD, village, ice tunnel, arches, minimap, Ski Jumping and Grand Prix.],
  [Phase 3], [Saved progression, garage, turbo, tricks, six riders, leaderboards, Trials 2.5D and medals.],
  [Phase 4], [Sound, visual effects and the bilingual manual.],
  [v0.1.0], [First complete playable version (15 December 2026).],
  [v0.2.0], [Cups, illustrated galleries, original soundtrack, redesigned menu and two languages.],
  [v0.3.0], [Alpine Forest, cup summary, 12 Trials layouts, six new sections, three HUD modes, volume and a more controllable bike.],
  [v0.4.0], [Multiplayer championship with voting, 18 languages, welcome screen, opening track and new result tables.],
)

#nota-dev(titulo: "Active level and revision control")[
  The whole game lives in `/UEFNBootcampVerseProject/MotocrossAlpino`. The urban prototype `Carrera` was removed in v0.3.0. The project uses `Lore` for revision control, and the level is saved once at the end of each task.
]
