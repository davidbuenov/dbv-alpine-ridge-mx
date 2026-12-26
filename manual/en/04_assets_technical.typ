// =============================================================================
// DBV Alpine Ridge MX — Official Game Guide (EN) · Chapter 4: Technical & Asset Log
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(4, "Technical Reference: Verse Modules, Devices & Assets", estado: "Done", modulos: ("Verse", "Scene Graph", "PBR", "Devices", "Lore"))

#objetivo[
  Be the technical reference of *v0.4.0*: the ten Verse modules, the saved data, the Creative devices of `MotocrossAlpino`, the lessons learned with UEFN 44.10, the materials and the assets.
]

== Verse Modules (`/UEFNBootcampVerseProject/AlpineMX/`)

The ten modules compile without errors and hang from the `AlpineTrackGenerator` entity, at `(0, 0, 0)`:

#tabla(
  (auto, 1fr),
  [*Module*], [*What it does*],
  [`spline_math.verse`], [Track maths: 9 archetypes and their layouts, new sections, Trials, Ski Jumping, Grand Prix and Forest profiles, reference time (Par), difficulty and width by cup, safe zones and co-driver calls.],
  [`track_generator_component.verse`], [Builds and removes the track: aligned slabs, logs, loop, moving obstacles, surfaces, arches, forks and `SM_Gorila_Kaiju` at the finish.],
  [`race_manager_component.verse`], [Runs the game: countdown, checkpoints, falls, turbo, tricks, Ski Jumping, cups and their summary, bike changes, audio, effects and multiplayer.],
  [`progression_state.verse`], [Saved data and rules: coins, upgrades, medals, cups, records by cup and mode, music, volume, HUD, riders and tricks.],
  [`race_hud.verse`], [Race HUD with its three modes, messages, victory card, cup summary and text translation.],
  [`garage_ui.verse`], [In-race menu with five tabs: mode, cups, garage, riders and records.],
  [`front_end_ui.verse`], [Title screen, mode, cup and music galleries, welcome screen, help and credits. Contains `GameVersion`.],
  [`championship.verse`], [Multiplayer championship points, order of the overall standings and vote card.],
  [`standings_ui.verse`], [Result tables: overall standings, stage podium and timing tower.],
  [`loc_text.verse`], [All the translatable texts of the game.],
)

== Saved Data

UEFN allows *6 persistent variables per island*, and the game uses all six:

#tabla(
  (1.6fr, 2.6fr),
  [*Variable*], [*Content*],
  [`AlpinePlayerProfiles`], [Coins, upgrades, bike, rider and progress.],
  [`AlpineTrackPackPrefs`], [Selected cup.],
  [`AlpineAudioPrefs`], [Music and effects on or off.],
  [`AlpineHudPrefs`], [HUD mode, and music and effects volume.],
  [`AlpineMusicPrefs`], [Selected song and unlocked songs.],
  [`AlpineLanguagePrefs`], [Language chosen in earlier versions. Since v0.4.0 Fortnite sets the language, but the variable is kept for compatibility.],
)

#atencion[
  Published data only accepts compatible changes. Do not change `alpine_player_profile` in an incompatible way: players from v0.2.0 would lose their progress. Any new preference goes inside a class that already exists.
]

== Creative Devices (`MotocrossAlpino`)

#tabla(
  (1.7fr, 2.8fr),
  [*Devices*], [*What they are for*],
  [Audio], [8 songs, the radio and 5 effects (the last two with one device per volume), plus 2 `audio_mixer_device`s for the music.],
  [5 `vfx_spawner_device` and 3 auras], [Fireworks, confetti, sparkles, dust and snow; Nitro, snow and trick auras.],
  [`Alpine_VehicleBooster` and `Alpine_SportJumpBooster`], [Impulse pads that move under the bike for the turbo and the jump.],
  [`input_trigger_device`], [Turbo, tricks, menu and HUD. Others block the native inventory and marker.],
  [`Dirt Bike` and `Sport Bike` spawners], [Bikes on the start platform.],
  [6 `character_device` and 6 `disguise_device`], [Riders at the start and the real character swap.],
  [`Alpine_TrialsCamSequence`], [Side camera of Trials 2.5D.],
  [`Alpine_MapController` and 5 indicators], [Minimap, checkpoints and finish.],
  [`Alpine_HUDController` and `Alpine_RaceManager`], [Hide the native Fortnite HUD.],
  [`GrandPrixPool` (26 `creative_prop`)], [Asphalt blocks of `ALPINE GRAND PRIX`, hidden in the other modes.],
)

== Lessons from UEFN 44.10

#tabla(
  (1.7fr, 3fr),
  [*Topic*], [*Verified rule*],
  [Coordinates], [LUF (`/Verse.org/SpatialMath`) for 3D logic; `/UnrealEngine.com/Temporary/SpatialMath` only for the interface.],
  [Bike speed], [A ridden bike ignores `movement_modulator_device`. The turbo works with an impulse pad.],
  [Volume], [Verse does not change the volume of an audio device. An `audio_mixer_device` lowers it per player, but does not reach the sound of the Fortnite radio.],
  [Sounds per player], [`Can Be Heard By = Instigator Only` and no spatialization.],
  [Loop], [`MakeShortestRotationBetween`; never unsigned `ArcCos`.],
  [Bike change], [Take the rider off the old bike before seating them on the new one, a moment later.],
  [Props controlled by Verse], [`bIsSpatiallyLoaded = false`.],
  [Textures], [Power-of-two size. The posters use `StretchToPowerOfTwo`.],
  [Saving], [Only once, at the end of each task.],
)

== Materials (`AlpineMX/Materials/`)

#tabla(
  (2fr, 2.4fr),
  [*Material*], [*Use*],
  [`MI_Alpine_Dirt`, `SnowTrack`, `Asphalt`, `Gravel`], [Track surfaces, instances of `M_Alpine_Base`.],
  [`M_Alpine_WoodPlanks`], [Bridges, village exit and logs.],
  [`MI_Alpine_Support`, `Ramp`, `SnowValley`], [Piers, ramps and valley snow.],
  [`MI_Alpine_Origin`, `Finish`, `CheckpointCleared`], [Arch lights: blue for pending and emerald for cleared.],
  [`M_Alpine_ArchBanner` and its `MI_Arch_*`], [Start, checkpoint and finish banners.],
  [`MI_Arch_TrussMetal`], [Arch structure and Trials beam.],
)

== Levels and Assets

#tabla(
  (1.4fr, 3fr),
  [*Asset*], [*Notes*],
  [`MotocrossAlpino`], [The only level of the game.],
  [`MyBox`], [1 m cube with collision, the base of slabs, logs, piers and arches.],
  [`SM_Gorila_Kaiju`], [Gorilla at the finish, generated with Tripo and reduced to 29,715 triangles.],
  [PCG forest], [About 3900 snowy pines of several sizes.],
  [Village, tunnel and props], [Fortnite assets: cabins, `Ice House Hut B`, tyres, streetlights, flags and waterfall.],
  [`T_Mode_*` and `T_Cup_*`], [Mode and cup posters.],
  [`SW_Music_*`], [Eight original songs generated with Gemini.],
  [`T_WinnerTrophy`], [Trophy of the victory card.],
)

== Building this Manual

The manual exists in Spanish and English, with a player and a developer edition. The four PDFs are created in `dist/`:

```powershell
.\build.ps1 -Lang es
.\build.ps1 -Lang en
```
