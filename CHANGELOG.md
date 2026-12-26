# Changelog — DBV Alpine Ridge MX

All notable changes to the island, one section per version (newest first).
Each completed task is checked in to Lore (UEFN revision control) as a restore point.

## [0.4.0] — 2026-12-26

> Compiles cleanly; played solo and in a first two-player test (2026-12-26). Items marked "not checked one by one",
> "not playtested yet" or "not ridden yet" were not confirmed separately. The test mode of the welcome screen is off; `zz_welcome_test.verse` is still in the project.
> Guide v0.8.0 documents this version.

### Changed after the two-player test (2026-12-26)
- The vote has no time limit and the proposer can cancel it; if it cannot pass, the Cups menu opens again.
- With two or more players, the cup is chosen by vote at the start and after a cup.
- Overall standings and stage podium as large borderless tables, and a live timing tower on the left during the race.
- Fixed: the Trials side camera was removed from everybody when the first rider finished.
- Fixed: the bike chosen on the welcome screen was not kept for the next stages.
- Per-player music volume with audio mixers, with clearer steps between MIN, MED and MAX; 16 unused players removed.

### Added
- **18 languages (not checked one by one):** every player sees the island in the language of their own Fortnite, so the
  language flags are gone. All 589 texts have a translation in `Content/Localization/*.po`, checked for variables, line
  breaks and numbers; no native speaker has reviewed them. The native language of the project is now English.
- **Multiplayer championship (T07-T10, not checked one by one):** stage points 10, 7, 5 and 3, plus 1 for the best
  stunts; overall standings after each stage and a champion at the end of the cup. All riders start together on the same
  clock, newcomers join the current stage, and a rider who leaves stays in the standings as "(left)".
- **Vote to change cup or mode (T09):** more than half of the riders must say yes; no time limit (see above). Not during
  a race; alone there is no vote.
- **Trials side camera, turbo and Sport Bike jump per player (T11, not checked one by one).**
- **Welcome screen (T05, seen in game on 2026-12-26):** players with no cleared stages see only the logo, a choice of two
  bikes and PLAY. The Sport Bike is on loan for that race; at the finish a card says that clearing level 2 unlocks it. The
  full menu opens after the first race. In a session with more players, the newcomer joins the current stage.
- **Minimap hidden in the full-screen menus (not playtested yet):** it comes back when the race view returns.
- **Camera trip between the two bikes (not playtested yet):** choosing the other bike moves the camera to it instead of
  cutting. One camera per player slot (`Alpine_Showroom_*_1..4`, `LS_Showroom_1..4`), carried by a hidden prop. The Sport
  Bike shown is the white one with stickers, also the one of the first player at the Origin.
- **Bike showroom (seen in game on 2026-12-26; now slower, one turn in 50 s):** behind the welcome screen, a camera circles the real bike the player is choosing,
  on a podium among cliffs and pines behind the Origin. The texts, with three ratings per bike, stay on the left.
- **Showcase track (T06, not playtested yet):** the first solo race is a new track of about 760 m, with a target time near
  60 s: easy jump leaving the village, half of the forest, a climb above the treetops and a big ski jump to finish. It
  gives coins but belongs to no cup and keeps no record.
- **Trials intro card (T04):** before the countdown, a card presents Trials as a special mode where balance matters more
  than speed. The full text shows once per player, and in solo the countdown waits 4 s for it; after that it is shorter.
  In multiplayer it says that the camera is the usual one.

### Fixed
- **First jump of the showcase track (not ridden yet):** riders often fell under the ramp. The landing is now straight and
  13 m wide, and the bend starts after it. Three trees were moved away from it.
- **Steps between road slabs in bends (not ridden yet):** in a bend going up or down, the outer edge had gaps of about
  50 cm and steps of about 12 cm. Those stretches now use shorter slabs with more overlap, on every track except Trials.
- **Veering off at the start (view direction checked in game, not ridden yet):** the rider is turned towards the road,
  looking level, before getting on the bike.
- **Rescue beside the road (not playtested yet):** a rider who falls next to the forest road, below it, goes back to the
  checkpoint after 0.8 s.
- **Minimap back in the menu (not playtested yet):** hiding it is repeated for a few seconds after the menu opens.
- **View stuck on the showroom bike after PLAY (fix not playtested yet):** the showroom sequences now end like the Trials
  one: camera cut in `RestoreState` ending 10 frames before the sequence, no loop, `GoToEndAndStop` before `Stop`.
- **Flicker at the edge of the Origin (fix not playtested yet):** the Origin pad and the snow terrace had a side on the same
  plane; the terrace is now 20 cm further in.
- **Records table in other languages:** auto localization translated the variable names of the rows (`{Rank}` became
  `{Rang}` in French) and broke them in 17 languages. They now use short names (`{N1}`), which it keeps.

### Changed
- **Music volume with audio mixers (T12, checked by ear):** `Alpine_MusicMixer_MIN` and `_MED` lower the music only
  for the players registered in them; MAX uses none. The 16 old `_MIN` / `_MAX` song players were removed; the radio and
  the effects keep theirs.
- **The language is no longer chosen in the island (replaces T03):** it follows Fortnite, also for existing profiles.
- **Mountains always loaded (T02):** the 9 peaks and 8 cliffs of `AlpineWorld/Peaks` are no longer spatially loaded, so they
  do not pop in during a race.
- **Giant pines always loaded (not playtested yet):** the same for the 26 `AlpinePine_Route_*` (80-110 m tall) and the two
  big ones at the Origin. Memory still to be measured again.

## [0.3.0] — 2026-12-24 — published

> Compiles cleanly; partly playtested. Includes everything from the internal 0.2.1 milestone.
> Still to test: the items marked "not playtested yet" or "in testing", multiplayer, and a profile saved in 0.2.0.

### Added
- **Bilingual manual for 0.3.0 (Guide v0.7.0):** chapters 0 to 5 and the diagrams updated in Spanish and English, and the
  four PDFs (Player and Developer editions) built in `dbv-unreal-ai/docs/manual/dist/`.
- **Three HUD modes (0.3.0, T09):** Minimal (time and turbo), Normal (default; plus faults, progress, position and short
  co-driver calls; keys only before the start line) and Full. Changed with Toggle Inventory (D-Pad Up) or in the in-race
  menu, and saved per player.
- **5-second start countdown** on every new stage or mode: the rider waits at the Origin with locked controls and gets on
  the bike on the last second. RESTART STAGE stays immediate. It also says that bike and rider can still be changed.
- **A bike picked at the paddock is saved** as the selected bike (before, it only lasted one stage).
- **Moving Trials obstacles (0.3.0, T11, in testing):** lifts, seesaws that tip past the middle, moving islands and
  off-axis spinning logs. Four new layouts mix them with the 360° loop, beams and logs, and four of the eight older
  layouts gain one moving obstacle. In Trials mode, 12 levels in a row now visit all 12 layouts (before, 4 of 8 per cup),
  so every cup has different Trials stages than in 0.2.0.
- **Six new track sections (0.3.0, T12-T13, in testing):** banked spiral, two-level jump, ice tunnel, broken bridge, rock
  slalom and giant seesaw. Ridge, Glacier, Pass, Bridges and Whoops get two new layouts each (six in total), with no section
  twice in a row, and every mode visits all its layouts before repeating one. Cup stages are no longer the same as in 0.2.0.
- **Trials brake assist (in testing):** holding the trick button (L2 / LT / right click) on the ground stops the bike quickly.
- **Alpine Forest, ninth mode (0.3.0, T14-T18, not playtested yet):** the road leaves the village, goes down to the valley
  floor and crosses a forest at ground level: 1494 trees, bushes and rocks placed in the level, 25 log cabins (12 before the
  forest, 13 along the finish straight), two bridges, three jumps, rollers and four checkpoints. Four
  variants on the same path: classic, treetop walkway, hills and jump after jump. Leaving the path or falling off the walkway
  for more than 2.2 s returns the rider to the checkpoint. It is also the ninth stage of Arcade Mix. Own poster
  (`T_Mode_AlpineForest`).
- **Cup summary (0.3.0, not playtested yet):** Arcade Mix ends after its nine stages instead of going on with level 10. A
  card shows time, medal, points and faults of each stage plus the totals, and then the Cups menu opens with stage 1
  ready. Freestyle also ends after nine stages; single modes go on without end.
- **Music and SFX volume (0.3.0, not playtested yet):** the two audio buttons go OFF, MIN, MED and MAX, saved per player.
  MED is the default and about twice as loud as the music before; MIN is the old volume. Every sound has one device per
  volume, because Verse cannot change the volume of a device.
- **Beta testers in the credits.**
### Changed
- **`GameVersion` is now `0.3.0`** (title screen and credits). The title card and the Arcade Mix start message say 9 stages.
- **Forest poster texture** (`T_Mode_AlpineForest`) uses a power-of-two size, like the other posters.
- **Harder tracks in each cup (0.3.0, not playtested yet):** Vertigo, Glacier and Extreme start as if they were 1, 2 and 3
  levels ahead of the Classic Cup (narrower road, bigger curves and jumps), and their road is also 3 / 6 / 10 % narrower
  (not in Trials or Grand Prix). Layouts do not change. Limits checked for 12 levels of every cup and mode.
- **Dense forest (0.3.0, not playtested yet):** a PCG forest of about 3900 snowy pines of several sizes, with giants behind,
  covers about 60 % of the Alpine Forest route. It thins out at both ends, towards the village and the finish.
- **Shorter medal times by cup and level (0.3.0, not playtested yet):** Vertigo -3 %, Glacier -6 % and Extreme -10 %, plus
  0.5 % less per level up to level 9. Applies to every mode; the start message and the HUD show the new times.
- **Giant Ski Jumping (0.3.0, in testing):** the final jump starts from an 85 m tower, with a steep chute, a 45-48 m gap and a
  steep landing hill (about 90 m of flight by calculation). The first jump has a 28 m gap. The chute guarantees the takeoff
  speed. Six different stages: The Long Climb, Spiral Tower, Double Ski Jump, Long Flight (60 m gap), Bridges in the Sky,
  and Slalom and Double Spiral. The name shows at the start.
- **Pine in the middle of the road:** a big pine stood at the end of the valley, before the finish of the longest stages.
- **Music at the start (in testing):** the saved song waits for the player's character before it starts, and starts again the
  first time the player leaves the menu, because a song started while loading was silent.
- **English flag:** the language selector shows the real Union Flag (`T_Flag_UK`); the old one looked like Iceland's.
- **Longer village exit (0.3.0):** the start straight is 16 m longer in the 3D modes and Ski Jumping, so the banked spiral no
  longer crosses the last cabins of the village street.
- **Records by cup and mode, starting from zero (0.3.0):** each cup and mode keeps its own times, stunts and medals (before,
  level 3 of every mode shared one record). Records from 0.2.0 are not kept, because their tracks no longer exist. Coins,
  upgrades, bikes, riders and cups stay.
- **Trials medals go by faults (0.3.0, T10):** Platinum = 0 faults within the target time, Gold = 0 faults, Silver = up to 2,
  Bronze = finish. The HUD shows the medal still within reach.
- **Menu navigation:** every menu keeps the focus on the button just pressed, and going back returns to the button that
  opened the panel (before, it always jumped to PLAY or to the tab). Gallery arrows sit in the same row as PLAY and BACK,
  and CREDITS moved from the corner into the side list.
- **In-race menu laid out for the gamepad:** buttons fill the whole width of their card and line up in two equal columns
  (modes, cups, garage, riders, records). BACK TO THE RACE sits right below the content, above the footer shortcuts.
  When the gamepad skips a row, the menu moves the focus back to it. The focused button turns white.
- **Progressive Turbo:** small pushes from the bike's real speed up to a cap of 85 / 90 / 95 / 100 km/h by Turbo level
  (90 at most in multiplayer), without the hidden 2.4x pad multiplier. No charge is spent when already at the cap.
- **Sport Bike jump** always keeps the current speed (before, a slow or stopped bike was thrown forward at 63 km/h)
  and also works when stopped.
- **Tricks depend on the flight (player feedback):** a bump no longer gives a trick, and harder tricks need more air time
  as well as the Stunt kit level.
- **Key hints split by device:** keyboard and gamepad on separate lines. "[B / Q] TURBO" was read as B on the keyboard,
  which opens the menu.
### Fixed
- **Alpine Forest jumps (0.3.0, not playtested yet):** the gap opened after the crest of the ramp and the bike dived under
  the landing. It now opens at the crest and is shorter. Whoever falls into a gap or gets under the road returns to the
  checkpoint after 0.8 s, with a fault (before, there was no way out).
- **Old bike left in the middle of the start after changing bikes (not playtested yet):** a bike without a rider goes back
  to its spawner when another one is picked and at the start of every stage.
- **Broken symbols in menus and key hints:** the check mark showed as "�"; it, the padlock and the PlayStation cross now
  use plain text or a character every font has.
- **Falls and respawns scored as tricks or big flights (player feedback):** a jump only scores when the bike lands upright
  on the track and holds it for a moment; the drop after a respawn never counts.
- **Respawn back-and-forth and launched exit:** one single teleport and a controlled exit at about 35 km/h
  (almost still at the Origin) instead of 3-6 teleports that kept the fall speed.
- **Misleading "BIKE EQUIPPED" message mid-race:** it now says the bike changes on the next stage or with RESTART STAGE.
- **Garage bike change did nothing while riding:** the rider is taken off the old bike before being seated on the new one.
- **Endless points by jumping on foot (reported by players):** tricks, air time and ski jumps only score on a bike;
  leaving the bike in mid-air loses the pending combo.
- **Bike launched at 1,000-1,600 km/h when a stage started (player video):** each respawn kept that speed, so whole
  stages were "cleared" in the air. A bike above 252 km/h is now swapped for a new one at the last checkpoint, with no
  fault, and nothing scores at that speed.
- **Bike running away without its rider when a stage changed with a new bike selected:** the old bike goes back to its
  spawner and the rider mounts the new one a moment later, instead of changing seats in the same tick.
- **Points by repeating the same jump after a fall:** a landing only scores further along the track than the last scored one.
- **Checkpoints and finish counted while falling below the track:** they now require riding a bike at deck height.
- **Points while falling off the track:** the combo is lost as soon as the bike leaves the track, and a ski jump only scores
  with the wheels on the hill (before, falling past its height was enough).
- **Engine upgrade had no effect on the bike:** it now raises the turbo top speed by 2 km/h per level (106 km/h at most, 90 in
  multiplayer). Pad pushes at normal speed were tried and switched off (`EnginePushEnabled`): they left a yellow trail.
### Removed
- **Old `Carrera` level** (first urban prototype), its actors and its HLOD layer. Nothing in the island used them.
### Known issues
- **Rider speed perks still have no effect on the bike** (same as 0.2.0).

## [0.2.0] — December 2026 — published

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
