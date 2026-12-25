// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 3: Progression, HUD & Audio/VFX
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(3, "Stage Loop, HUD, Audio/VFX & Difficulty", estado: "Done", modulos: ("HUD", "Native Minimap", "Audio/VFX", "Difficulty", "Cups"))

#objetivo[
  Describe a stage from start to finish, the three HUD modes, sound and effects, and how difficulty grows by level and by cup.
]

== A Stage, Step by Step

+ *Choose*: On the title screen, "PLAY" starts Arcade Mix with the active cup. "GAME MODES" and "CUPS" let you pick something else.
+ *Get ready*: Every stage starts with a 5-second countdown. You can still change bike and rider.
+ *Start*: The clock starts when you cross the `SALIDA` arch, at the end of the start platform.
+ *Ride*: Clear the four checkpoints (`40 + 5 × Level` Coins and `+28%` Nitro each), chain tricks (#kbd("Right Click") / #kbd("L2")) and use Nitro (#kbd("Q") / #kbd("B / ○")).
+ *Fall*: A fall adds `+1 FAULT` and a penalty of about 3 s, and takes you back to the last checkpoint on the bike, at about 35 km/h. The Control upgrade reduces the penalty. In Alpine Forest, leaving the path for more than 2.2 s counts too.
+ *Finish*: Arches only count if you are on the bike and at track height. When you cross `META` you see your medal, time, coins and place in the records.
+ *Go on*: In a cup you move to the next stage. After the ninth, the *cup summary* appears and the Cups menu opens. In a single mode you go up in level without end.

== Three HUD Modes

Change them with #kbd("D-Pad ↑") or the inventory key, or in the in-race menu. The choice is saved.

#tabla(
  (0.8fr, 3fr),
  [*Mode*], [*What it shows*],
  [Minimal], [Only the time and the turbo.],
  [Normal], [The above plus faults and medal within reach, progress to the finish, position and short co-driver calls. Keys only appear before the start line.],
  [Full], [All the information: rider, bike, coins, trick points and control hints.],
)

The top-right corner stays free for the *minimap*, with the four checkpoints and the finish.

#figura("hud_radar_codriver.svg", [Full HUD diagram (Spanish interface): time, faults and medal on the left; progress, co-driver and combo in the centre; Turbo Nitro at the bottom and minimap on the right.])

== Sound and Effects

The *music* and *SFX* buttons, on the title screen and in the in-race menu, go through `OFF`, `MIN`, `MED` and `MAX`. `MED` is the starting value, and the choice is saved per player.

#tabla(
  (1.3fr, 2.9fr),
  [*Element*], [*When it plays or appears*],
  [Soundtrack], [Eight original songs and *Elec Altitude*. The first four tracks are free; the rest unlock with coins.],
  [Sound effects], [Checkpoint, Nitro, trick landing, fault and victory.],
  [Finish], [Fireworks and confetti over the arch.],
  [Checkpoints and landings], [Sparkles on the arch and dust where you land.],
  [Snow], [Snowfall ahead of the rider on snowy stages.],
  [Rider], [Orange sparks with Nitro, a frosty glow on snow and a gold flash when you earn something.],
)

#nota-dev(titulo: "One device per volume")[
  Verse cannot change the volume of an audio device, so each sound has three, one per volume: 8 songs, the radio and 5 effects add up to *42 audio devices*. The original ones are `MED`, and the copies end in `_MIN` and `_MAX`. `race_manager_component.verse` picks the one each player hears. The 5 `vfx_spawner_device`s and the 3 auras are still in `Gameplay/Phase4`.
]

== How Difficulty Grows

Difficulty rises with the level up to level 6 (`LevelFactor`, from `0.0` to `1.0`) in the Classic Cup:

- *Road*: from `9.0 m` to `6.9 m` wide. *Bridges*: from `5.0 m` to `3.2 m`.
- *Curves*: from `13 m` to `32 m` of side swing, with more banking.
- *Jumps*: ramps from `2.6 m` to `4.9 m` and longer gaps.

The other cups start 1, 2 and 3 levels ahead, with a narrower road and stricter medals (chapter 5).

#tabla(
  (0.5fr, 1.5fr, 2.2fr),
  [*Stage*], [*Mode and surface*], [*Main challenge*],
  [*1*], [`ALPINE RIDGE` (dirt)], [Wide road, big jump, hairpin, bridge and whoops.],
  [*2*], [`ALPINE SKI JUMPING` (snow)], [Giant ramps and an 85 m tower. Distance and landing score points. Finishing it *unlocks the Sport Bike for free*.],
  [*3*], [`ALPINE TRIALS 2.5D` (wood and steel)], [Side camera, logs, loop and moving obstacles. What matters is making no faults.],
  [*4*], [`ALPINE GRAND PRIX` (asphalt)], [Chicanes, bridges and ramps at top speed.],
  [*5*], [`GLACIER DESCENT` (snow)], [Fast descent, chained jumps and a fork with a shortcut.],
  [*6*], [`MOUNTAIN PASS` (asphalt)], [Banked hairpins and technical climbs.],
  [*7*], [`SKY BRIDGES` (gravel and cedar)], [Narrow bridges over the valley.],
  [*8*], [`WHOOPS CANYON` (snow or dirt)], [Wave after wave that asks for throttle rhythm.],
  [*9*], [`ALPINE FOREST` (dirt path)], [Staying on the path among trees, bridges and jumps.],
)

#consejo[
  If you want Platinum, ride without faults first and improve the time later: a single fault already rules it out.
]
