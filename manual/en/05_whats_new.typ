// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 5: What's New in v0.4.0
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(5, "What's New in Game Version v0.4.0", estado: "Done", modulos: ("v0.4.0", "Championship", "18 Languages", "Welcome", "Standings"))

#objetivo[
  Summarise what changes in *DBV Alpine Ridge MX* version *v0.4.0* compared with v0.3.0. The full per-change record lives in `CHANGELOG.md` at the project root.
]

== Multiplayer Championship

2 to 4 riders race each cup as a championship, with a common start and the same clock.

#tabla(
  (1.2fr, 0.6fr, 0.6fr, 0.6fr, 0.6fr, 1.6fr),
  [*Stage place*], [*1st*], [*2nd*], [*3rd*], [*4th*], [*Best stunts*],
  [*Points*], [10], [7], [5], [3], [+1],
)

- *Overall standings* after each stage and a *champion* at the end of the cup. Ties are decided by stages won, stages finished, total time and trick points.
- *Joining and leaving*: a newcomer to a running cup joins the current stage. A rider who leaves stays in the table as "(left)".
- *Trials camera, turbo and Sport Bike jump* work separately for each player.

== Voting for the Cup or Mode

With two or more players, the cup is chosen *by vote*, on arrival and after each cup.

- *Majority*: more than half of the riders must say yes.
- *No time limit*: the vote waits until there is an agreement. The proposer can *cancel* it.
- *If it cannot pass*, or it is cancelled, the Cups menu opens again for a new proposal.
- *There is no voting during a race*, and no vote when you play alone.

== New Result Tables

- *Overall standings*: a large borderless table with place, rider (and whether they move up or down), stage points, gap and total.
- *Stage podium*: place, rider, time, medal, faults and points.
- *Live timing tower*: in multiplayer, on the left, with each rider's gap in metres.

== Your First Game

- *Welcome screen* for players who have not cleared any stage yet: the logo, two bikes and the play button. The Sport Bike is on loan for that race; clearing level 2 unlocks it.
- *3D showroom*: a camera circles the bike you are choosing, on a podium among cliffs and pines.
- *Opening track*: the first solo race is a track of its own, about 760 m long, with a target time close to 60 s. It gives coins, but it belongs to no cup and keeps no record.
- *Trials introduction*: before the countdown, a card explains that balance matters more than speed there.

== 18 Languages

The game appears in the language each player has set in Fortnite, so there is nothing to choose in the island: Arabic, Chinese (Simplified and Traditional), English, French, German, Indonesian, Italian, Japanese, Korean, Polish, Brazilian Portuguese, Russian, Spanish (Spain and Latin America), Thai, Turkish and Vietnamese.

The translations were made with the help of AI and no native speaker has reviewed them.

== Sound and Scenery

- *Music volume per player*, with clearer steps between `MIN`, `MED` and `MAX`.
- *Mountains and giant pines* are always loaded: they no longer pop in during a race.
- *No minimap* on top of the menus.

== Fixed

- The first jump of the opening track no longer drops you under the ramp.
- There are no more steps between road slabs in sloped bends.
- At the start, the rider looks towards the road.
- If you fall beside the forest road, you go back to the checkpoint.
- The Trials camera is no longer removed from everyone when the first rider finishes.
- The bike chosen on the welcome screen is kept for the next stages.
- The records table displays correctly in every language.

== Previous Version in Short (v0.3.0)

v0.3.0 brought *Alpine Forest* as the ninth mode, cups with a beginning, an end and a summary, 12 Trials layouts with moving obstacles, six new track sections, giant Ski Jumping, three HUD modes, music and effects volume, the 5-second countdown and a more controllable bike.

Thanks to the beta testers of v0.3.0: Eduardo López Pérez, Iván Ayala Giráldez, David Bueno Carmona and Pablo Bueno Carmona.
