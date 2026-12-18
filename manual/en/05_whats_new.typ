// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 5: What's New in v0.2.0
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(5, "What's New in Game Version v0.2.0", estado: "Done", modulos: ("v0.2.0", "Cups & Galleries", "Alpine Dark Glass", "Soundtrack", "Controls & Camera"))

#objetivo[
  Summarise all gameplay, UI, audio, and stability improvements added in *DBV Alpine Ridge MX* version *v0.2.0* after the v0.1.0 baseline (15 December 2026). The full per-change record lives in `CHANGELOG.md` at the project root; every completed milestone is checked in to Lore as a restore point.
]

== Title Screen, Cups, Illustrated Galleries, Soundtrack & Visible Version

- *Visible version number (`v0.2.0`)* — the single `GameVersion` constant in `front_end_ui.verse` displays the active version in the bottom-left corner of the Title Screen, in the *CREDITS* panel subtitle, and on the cover and running header of every page in this manual.
- *Illustrated Game Modes gallery (9 cards)* — "GAME MODES" opens a widescreen carousel (`640 × 310 px`) of stylized 16:9 posters (`T_Mode_ArcadeMix` .. `T_Mode_WhoopsCanyon`) with a two-line description, bike and difficulty tags, `< >` arrows, dot indicators, and one-click "▶ PLAY THIS MODE".
- *4 curated Cups + Freestyle Shuffle* — new visual "CUPS" gallery on the title screen (`T_Cup_Classic`, `T_Cup_Vertigo`, `T_Cup_Glacier`, `T_Cup_Extreme`) plus a dedicated *CUPS* tab in the in-race menu: *Classic Cup* (free), *Vertigo Cup* (3 stages or 180 coins), *Glacier Pro* (6 stages or 320 coins), and *Extreme Summit* (10 stages or 480 coins), plus free *NEW LAYOUT* shuffling with genuine procedural variation across all 8 archetypes.
- *Original 8-track Soundtrack & Credits* — title-screen soundtrack gallery featuring 8 original tracks generated with Gemini plus the classic ambient track *Elec Altitude*, direct music/SFX toggles, and a Discover-compliant *CREDITS* panel.

== "Alpine Dark Glass" In-Race Menu & Clear Economy

The in-race modal (`garage_ui.verse`) was rebuilt around a centered `968 px` frame with uniform `button_quiet` tabs and a `3 px` gold active underline, symmetric `Fill × Fill` grids, a single highlighted "▶ BACK TO THE RACE" CTA, rock-solid gamepad/mouse navigation (persistent root canvas + `SetFocus` with no outside click-catcher trap), *RESPAWN AT CP*, and a top personal-best & medals summary card in *RECORDS*.

#tabla(
  (1.25fr, 2.35fr),
  [*Element*], [*What the player sees*],
  [Coin badge], [Big gold "● 640 COINS" in the in-race menu header.],
  [Upgrade button], ["UPGRADE · 100" when you can pay, "NEED 40 MORE" when you cannot, "MAX" at level 3/3.],
  [Level pips], [●●○ next to each upgrade name.],
  [Sport Bike], [Shows the coins still missing to unlock it (or unlocks free on Level 2 completion).],
  [How to earn coins], [Checkpoint +40 · Tricks +30..150 · Medal +20 / +45 / +80 / +120.],
)

At the finish arch, the victory card breaks down coins earned from checkpoints, tricks, stage clear, and medal bonus, shows the updated wallet balance, and hints at the cheapest next upgrade.

== Riding Tuning, Clean Controls & Trials 2.5D Camera

- *Tuned Turbo Nitro* — now triggered exclusively by #kbd("Q") (PC) or #kbd("B / ○") (gamepad), removing accidental firing on #kbd("RT / R2") throttle. `Alpine_VehicleBooster` is tuned to `1500` Forward Impulse (`ResetDelay = 0.4 s`, `1.4 s` pulse interval, `2100–2200 cm/s` speed cap) for strong, controllable boosts.
- *Sport Bike jump & bike-state sync* — `Alpine_SportJumpBooster` tuned to `1750` Forward / `950` Upward Impulse (`ResetDelay = 0.4 s`) for a smooth forward jump parabola with zero mid-air stall, keeping `ActiveRidingBikeKind` strictly synced to the bike actually ridden.
- *Reliable dismount recovery* — stepping off the bike mid-race ("NO BIKE!") runs `EnsurePlayerMountedOnBike` with a `3.5 s` anti-loop cooldown to return the rider mounted at the last checkpoint. In *Alpine Trials 2.5D*, a fixed `1150 cm` valley floor prevents false fall respawns on steep descents.
- *Guaranteed Trials 2.5D camera restore* — `LS_TrialsSideCam` was trimmed 10 frames before sequence end with `ForceRestoreState` on `Alpine_TrialsCamSequence` plus unconditional `ForceStopTrialsSideCamera` cleanup on finish, restart, mode switch, and return to Title Screen so the side camera never locks after Level 3.
- *Blocked native gamepad buttons & clean HUD* — #kbd("D-Pad ↑") (Inventory/Resources) and #kbd("D-Pad ←") (Place Marker/Waypoint) are blocked during gameplay via `Alpine_BlockInventoryInput` and `Alpine_BlockMarkerInput`; native vehicle health/shield/damage bars stay hidden via `Alpine_HUDController`.

== Alpine Trials Pine Logs & Full ES / EN Localization

- *Alpine Trials 2.5D balance logs* — 34 Fortnite Dojo pillars (`Trials_Log_01..34`, 57 × 57 × 384 cm) are laid in pairs as real pine logs along the Catmull-Rom deck curve (tops 6 cm above the slab). Floating `Trials_Stair_01..04` props are hidden to keep Trials bridges crisp.
- *Spanish and English everywhere* — the title-screen language flags drive the Title Screen, Mode/Cups/Soundtrack galleries, in-race menu, HUD, unlock tutorials, and co-driver callouts.
