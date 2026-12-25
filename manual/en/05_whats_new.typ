// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 5: What's New in v0.3.0
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(5, "What's New in Game Version v0.3.0", estado: "Done", modulos: ("v0.3.0", "Alpine Forest", "Cups", "Trials", "Volume & HUD"))

#objetivo[
  Summarise what changes in *DBV Alpine Ridge MX* version *v0.3.0* compared with v0.2.0. The full per-change record lives in `CHANGELOG.md` at the project root.
]

== Alpine Forest: the Ninth Mode

The path leaves the village, goes down to the valley floor and crosses a forest at ground level, with about 3900 snowy pines of several sizes, log cabins, bridges and jumps.

- *Four variants on the same path*: classic, treetop walkway, hills and jump after jump.
- *Four checkpoints*, like every other mode.
- *Leaving the path has a limit*: more than 2.2 s off the path takes the bike back to the last checkpoint. If you fall into a gap or under the road, you are back after 0.8 s.
- *It also closes every cup*: it is stage 9 of Arcade Mix.

== Cups with a Beginning and an End

#tabla(
  (1.2fr, 1.2fr, 1.1fr, 1.3fr),
  [*Cup*], [*Starting difficulty*], [*Road width*], [*Medal times*],
  [Classic Cup], [Normal], [Normal], [Normal],
  [Vertigo Cup], [1 level ahead], [3% narrower], [3% shorter],
  [Glacier Pro], [2 levels ahead], [6% narrower], [6% shorter],
  [Extreme Summit], [3 levels ahead], [10% narrower], [10% shorter],
)

- *Nine stages and a summary*: after stage 9, a card shows the time, medal, points and faults of each stage, plus the totals. Then the Cups menu opens. Freestyle also ends after nine stages; single modes go on without end.
- *Each level is a little tighter*: medal times drop another 0.5% per level, up to level 9.
- *Trials and Grand Prix keep their width*, because they use fixed-size pieces.
- *Records by cup and mode*: each combination keeps its own times, stunts and medals. Records start from zero because the tracks have changed; coins, upgrades, bikes, riders and cups are kept.

== Alpine Trials: 12 Layouts and Medals by Faults

- *Moving obstacles*: lifts, seesaws that tip past the middle, moving islands and spinning logs.
- *12 layouts*: four new ones and eight older ones, four of them with a moving obstacle. Twelve levels in a row in Trials mode visit them all.
- *Medals by faults*: Platinum with 0 faults within the time, Gold with 0 faults, Silver with 2 at most, and Bronze for finishing.
- *Brake assist*: hold the trick button (#kbd("Right Click") / #kbd("L2")) with the bike on the ground to stop quickly.

== More Track and Bigger Jumps

- *Six new sections*: banked spiral, two-level jump, ice tunnel, broken bridge, rock slalom and giant seesaw.
- *More layouts*: Ridge, Glacier, Pass, Bridges and Whoops have six each, and none repeats until you have seen them all.
- *Giant Ski Jumping*: the final jump starts from an 85 m tower, with six different stages such as Spiral Tower, Double Ski Jump and Long Flight.

== HUD, Volume and Menus

#tabla(
  (1.15fr, 2.45fr),
  [*New feature*], [*How it works*],
  [Three HUD modes], [Minimal (time and turbo), Normal (default) and Full. Change it with #kbd("D-Pad ↑") or the inventory key, or in the in-race menu.],
  [Music and effects volume], [Each press of the button goes through `OFF`, `MIN`, `MED` and `MAX`. `MED` is the default.],
  [5-second countdown], [At the start of every stage or mode. "Restart stage" is still immediate.],
  [Gamepad menus], [The focus stays on the button you just pressed, and buttons line up in two columns.],
  [Separate key hints], [Keyboard and gamepad are shown on different lines.],
)

The HUD and volume choices are saved per player.

== A More Controllable Bike

- *Progressive Turbo*: it pushes little by little from the real speed up to a cap of 85, 90, 95 or 100 km/h by Turbo level. If you are already at the cap, it spends no charge.
- *Engine upgrade with a real effect*: it adds 2 km/h per level to the Turbo cap.
- *Clean respawn*: one single teleport and an exit at about 35 km/h, with no back-and-forth.
- *Tricks depend on the flight*: a bump no longer gives a trick, and harder ones need more air time. Only a jump that lands on the track, on the bike, scores.
- *Bike change*: the bike you leave goes back to its place and is no longer in the way at the start.

== Credits

Thanks to the beta testers of this version: Eduardo López Pérez, Iván Ayala Giráldez, David Bueno Carmona and Pablo Bueno Carmona.

== Previous Version in Short (v0.2.0)

v0.2.0 brought the four cups and Freestyle, the illustrated mode and cup galleries, the original eight-track soundtrack, the redesigned in-race menu, the coin breakdown at the finish, and the whole game in Spanish and English.
