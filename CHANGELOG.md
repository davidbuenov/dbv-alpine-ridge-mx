# Changelog — DBV Alpine Ridge MX

All notable changes to the island, one section per version (newest first).
Each completed task is checked in to Lore (UEFN revision control) as a restore point.

## [0.2.0] — in progress

> Status 2026-12-18: all items below compile cleanly (`BuildAll = []`); pending final playtest verification, PDF rebuild and Lore check-in.
> Still to do for 0.2.0: playtest verification, optional `T_Cup_Freestyle` poster, rebuild the EN / ES manual PDFs, memory calc & Lore check-in.

### Added
- **Visible Game Version (`v0.2.0`) in Title Screen, Credits & Manual:** centralized `GameVersion<public>:string = "0.2.0"`
  in `front_end_ui.verse`, displayed subtly in the bottom-left corner of the Title Screen and in the Credits panel subtitle,
  plus surfaced on the cover and running page header of the bilingual Typst manual (`main.typ` / `styles.typ`, Guide `v0.6.1`).
- **Blocked Distracting Native Gamepad Inputs (D-Pad Up / D-Pad Left):** added `Alpine_BlockInventoryInput`
  (`Custom 14 — Toggle Inventory`) and `Alpine_BlockMarkerInput` (`Custom 13 — Place Marker`) under `Gameplay/Phase3`
  (`bIsSpatiallyLoaded = false`, `Consume Input = true`, `Show On HUD = false`) so pressing D-Pad Up or D-Pad Left in-race
  no longer opens the native Fortnite Inventory/Resources screen or drops a Ping/Waypoint marker.
- **Illustrated Mode & Cups Galleries (5.3 + Pre-publish UI polish):** generated, imported, and saved 13 stylized 16:9
  Fortnite-alpine posters under `/UEFNBootcampVerseProject/AlpineMX/Textures/` (`T_Mode_ArcadeMix` .. `T_Mode_WhoopsCanyon`
  for all 9 Game Modes + `T_Cup_Classic`, `T_Cup_Vertigo`, `T_Cup_Glacier`, `T_Cup_Extreme` for the 4 Cups). Wired the
  9 mode posters into the Title Screen **GAME MODES** carousel (`640×310` full-bleed artwork with crisp bottom title scrim
  and counter pill) and built a matching visual **CUPS** carousel (`ViewIdx = 3`, 4 Cups + Freestyle Shuffle) with racing-game
  locked overlays (`🔒 CUP LOCKED`), status pills, and direct unlock/equip actions.
- **Dual Cup Unlock Progression:** Cups now unlock automatically for free as players clear stages (`0 / 3 / 6 / 10` total
  stages cleared) **or** early with coins (`180 / 320 / 480`), fully backward-compatible with `<persistable>` profiles.
- **Personal Best Times & Medals Summary (`RECORDS` tab):** added a top summary card in `garage_ui.verse` listing total
  stages cleared, medal counts (`PLA · GOLD · SLV · BRZ`), and every cleared level's best time & medal at a glance; opening
  `RECORDS` now smart-selects the player's highest recorded level when the active stage has no record yet.
- **Track Packs (Cups) & Instant New Layouts:** added 4 curated Track Packs (`CLASSIC CUP` free, `VERTIGO CUP` 180 coins,
  `GLACIER PRO` 320 coins, `EXTREME SUMMIT` 480 coins — persisted via high bits `32/64/128` of `SeenTutorialMask` and
  `AlpineTrackPackPrefs`), a dedicated **CUPS (`COPAS`)** tab in the in-race menu plus the visual **CUPS (`COPAS`)** gallery
  on the title screen, and a free `NEW LAYOUT` (`NUEVO TRAZADO`) shuffle; expanded `GenerateAlpineTrackWithMode` so seeds
  genuinely vary sector order, curves, elevation, jumps, and obstacle blueprints across all 8 archetypes (including 8
  pool-safe layouts for Alpine Trials 2.5D and 4 pool-safe layouts for Grand Prix), and replaced technical `SEED` text
  in the HUD with the active Cup/Freestyle label.
- **Trials logs (3.5.6):** 34 Fortnite Dojo pillars (`Trials_Log_01..34`) are laid in pairs as real pine logs along
  every balance-log span of Alpine Trials stages, following the track curve (tops 6 cm above the deck). Hidden on other
  archetypes.
- **Garage economy clarity (5.4):** big gold coin badge in the menu header; upgrade buttons read
  "UPGRADE · 100" / "NEED 40 MORE" / "MAX"; level pips (●●○); Sport Bike shows the coins still missing;
  new "How to earn coins" card (checkpoint +40, tricks +30..150, medals +20/+45/+80/+120).
- **End-of-stage coin breakdown (5.5):** the victory card lists Checkpoints / Tricks / Stage / Medal coins and
  the total, the new wallet balance and a hint for the cheapest next upgrade ("You can upgrade Turbo now" or
  "40 more coins to upgrade Engine"), in ES / EN.
- **Mode gallery (5.2):** "GAME MODES" on the title screen opens a carousel with one big card per mode
  (Arcade Mix + 8 stage styles): illustrated poster, name, 2-line description, bike / difficulty tags, < > arrows (wrap
  around), dot indicators and "▶ PLAY THIS MODE".
### Changed
- **Title Screen side menu & ES/EN polish (`front_end_ui.verse`):** unified all side-menu buttons and `ES / EN` language
  buttons to consistent `button_quiet` controls with crisp `3 px` gold active underlines (eliminating oversized `button_loud`
  mismatches and button overlap between `HOW TO PLAY` and `EXIT`), increased vertical spacing (`10 px`) with a subtle divider
  before utility actions, renamed `CUPS & PACKS` → `CUPS`, added active Cup status to the Wallet & Hero cards, and clarified
  PC vs. Gamepad controls in `HOW TO PLAY`.
- **In-race menu visual overhaul ("Alpine Dark Glass"):** rebuilt `player_garage_modal` (`garage_ui.verse`) with a
  fixed `968 px` centered frame, 2-column header with gold coin pill, uniform `button_quiet` navigation bar with a 3 px
  luminous active-tab underline (eliminating oversized `button_loud` height jumps across tabs/grids — reserving
  `button_loud` exclusively for the single primary CTA `▶ BACK TO THE RACE`), true `Fill x Fill` 50/50 symmetric grids
  with 1 px borders + 4 px category color accent strips (`MODE` 2×4, `RIDERS` 2×3, `GARAGE` 2-bike fleet, `RECORDS`
  2-column top-accent boards), left-aligned typography on every card, renamed `CP (+1)` → `RESPAWN AT CP` (`RECOLOCAR EN CP`),
  and structured dividers/footer.
- **Full ES / EN (3.5.5):** the language chosen with the flags on the title screen now drives the whole in-race
  menu (modes, garage, riders, records, cups), the HUD (timer, faults, progress, Nitro, combos, ski-jump meter, victory
  card), every toast and unlock tutorial, and the co-driver callouts (translated at display time). Still in
  Spanish only: stage/surface names, trick names and the ski-jump quality label.
- **Manual v0.6.1 (4.2, text only):** displays Game `v0.2.0` + Guide `v0.6.1` on the cover and every page header,
  updates Chapter 5 ("What's New in Game Version v0.2.0") in EN and ES with Cups, illustrated galleries, Soundtrack,
  Alpine Dark Glass, Trials 2.5D camera fix, and blocked native D-Pad controls, and syncs Chapter 2 Nitro keys & medal payouts.
  The PDFs still have to be rebuilt with `build.ps1`.
### Fixed
- **Alpine Trials 2.5D camera stuck after finishing Level 3:** removed duplicate `MovieSceneCameraCutSection_0` from
  `LS_TrialsSideCam` and trimmed `MovieSceneCameraCutSection_1` (`RestoreState`) 10 frames before sequence end (`0..17990`),
  set `finishCompletionStateOverride = "ForceRestoreState"` on `Alpine_TrialsCamSequence`, and added unconditional
  `ForceStopTrialsSideCamera` cleanup with a `TrialsCamGen` generation guard in `race_manager_component.verse` across
  stage finish, level transition, mode switch, quick restart, checkpoint respawn, Title Screen return, and simulation end.
- **False fall respawn at 86% in Alpine Trials 2.5D:** replaced the checkpoint-relative `ActiveCpPose(0).Up - 560.0` fall
  threshold (which falsely triggered `HandleFallRespawn` on solid descending track sections dropping >5.6 m below CP 4, such
  as the `AddTrialsSawtoothStairDrop` + `AddTrialsTechnicalRollers` valley in `TrialsVariant = 3` / `Seed = 163`) with a
  clean fixed valley floor at `1150 cm` (well above the snowy terrain and >3.3 m below the lowest possible Trials deck at `1480 cm`).
- **Outdated Nitro control hint:** updated the Level 2 Sport Bike unlock tutorial in `race_manager_component.verse` from
  `[CLICK IZQ]` / `[LEFT CLICK]` to `[Q / B·○]`, and fixed English medal names in the `RECORDS` tab via `GetMedalNameLoc`.
- **Jump speed stall & bike-type desync (2.5D and all modes):** fixed two interacting causes that made jumping brake the
  bike mid-air: (1) `HandleGarageBikeAction` previously overwrote `ActiveRidingBikeKind` to `1` (Sport Bike) even when
  buying/selecting the Sport Bike mid-stage while still physically riding the Dirt Bike, causing `OnJumpInputPressed` to
  fire `Alpine_SportJumpBooster` under the Dirt Bike; `ActiveRidingBikeKind` now stays synced to the bike actually ridden
  and `AssignPreferredBikeIfAtOrigin` cleanly swaps bikes on stage restart / mode switch / next stage; (2) tuned
  `Alpine_SportJumpBooster` from `Forward Impulse = 280` / `Upward Impulse = 1250` / `ResetDelay = 0.0` to
  `Forward Impulse = 1750` / `Upward Impulse = 950` / `ResetDelay = 0.4` (and `PushBikeWithPad` dwell `0.10 s`) so
  jumping on the Sport Bike carries natural forward momentum in a clean parabola instead of braking to ~10 km/h.
- **Native bottom-left HUD hidden (5.8):** set `ShowHealth`, `ShowHealthNumbers`, `ShowShields`, `ShowShieldNumbers`,
  and `ShowVehicleDamageStatsUI` to `HideElement` on `Alpine_HUDController` and reinforced `HideNativeVitalsHud`
  on vehicle entry so the `1 000 000` vehicle health / shield / health bars no longer appear.
- **Turbo trigger & speed control:** disabled `Alpine_TurboInput` (`Fire` = `RT`/`R2`, which fired Nitro when
  accelerating on gamepad) so Turbo only activates via `B` (Xbox) / `○` (PS) / `Q` (PC); lowered
  `Alpine_VehicleBooster` Forward Impulse (`3600` → `1500`) with `ResetDelay = 0.4 s`, `TurboPulseIntervalSec = 1.4 s`,
  and a `2100–2200 cm/s` forward speed cap so impulses never stack out of control.
- **Mid-track dismount recovery with bike:** tracked each player's mounted `vehicle_spawner_device` (`LastBikeSpawner`)
  and replaced the blind 0.18 s respawn with `EnsurePlayerMountedOnBike` (mount existing live bike → respawn +
  `SpawnedEvent.Await` + retry `AssignDriver` → Origin proximity fallback), plus a `3.5 s` anti-loop cooldown so
  returning to a checkpoint always puts the rider back ON their bike without jumping loops.
- **Garage / Title UI gamepad navigation & cursor stability:** removed the full-screen `OutsideCloseBtn` click-catcher
  that trapped Slate gamepad focus on slot 0; kept a single persistent root `canvas` in `player_garage_modal` and
  `player_title_screen` (swapping only inner card slots on refresh + setting explicit `PlayerUI.SetFocus`) and
  reordered Title ↔ Garage transitions so `ui_input_mode.All` never drops `1 → 0 → 1` (eliminating cursor re-centering
  and screen flicker on upgrades), and removed `Flash.Pickup` during modal upgrades.
- **Alpine Trials 2.5D floating stairs removed:** hid `Trials_Stair_01..04` cleanly in `SyncTrialsProps` so Trials 2.5D
  bridges remain crisp without isolated Dojo stairs beside the deck.
- Manual medal table now matches the game: Bronze +20, Silver +45, Gold +80, Platinum +120 coins
  (it said +25 / +55 / +100 / +160).

## [0.1.0] — 2026-12-15 — Baseline

First playable build, before the publish-ready polish pass.

### Game
- Point-to-point alpine motocross on procedural splines `(Seed, DifficultyLevel)`, ~90 s stages, Origin to Destination.
- 8 stage archetypes, including Ski Jumping, Alpine Grand Prix and Alpine Trials 2.5D (cinematic side camera, 360° vertical loop).
- Arcade Mix progression or pick a single archetype from the mode selector.
- Faults counter and Bronze / Silver / Gold / Platinum medals per stage, with coin bonuses.
- Garage: Speed, Turbo, Control and Tricks upgrades, unlockable Sport Bike, 6 riders (Disguise Device).
- Dual per-level leaderboards: best times and highest stunt scores.
- Audio and VFX suite: radio music, 5 SFX, 5 particle effects, 3 rider auras.
- Title screen with one-click PLAY (Arcade Mix), How to play, Exit, coin wallet and ES / EN language flags.
- Native vehicle / health / shield bars hidden; "FAULTS · PLATINUM PACE" bar on the HUD.
- Branded truss arches (START, CP 01–04, FINISH) with the author's own art (no Epic logos).

### Fixed in this version
- Getting off the bike mid-race: after 1.5 s the rider is put back on a bike at the last checkpoint ("NO BIKE!").
- Turbo now really pushes the bike: an impulse pad is moved under the bike every 0.9 s while the Turbo lasts.
- Sport Bike jump: an upward impulse pad is moved under the bike when jumping on the ground.
- In-race menu: big highlighted "▶ BACK TO THE RACE" button at the bottom and click outside the panel to close
  (the old corner "CLOSE" looked like one more tab).
