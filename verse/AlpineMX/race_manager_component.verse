# =============================================================================
# UEFNBootcampVerseProject — Scene Graph race loop, Trials 2.5D, Medals & Modes
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Verse.org }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/SpatialMath }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/UI }
using { /Fortnite.com/Vehicles }

# Verse tags for Visual Effect Powerup devices (spatially loaded by UEFN; resolved at runtime to keep Map Check clean).
alpine_vfx_nitro_aura_tag<public> := class(tag){}
alpine_vfx_snow_aura_tag<public> := class(tag){}
alpine_vfx_trick_flash_tag<public> := class(tag){}
# Showroom of the welcome screen: one Cinematic Sequence device and one hidden prop carrying its camera per player slot.
alpine_showroom_cam_tag<public> := class(tag){}
alpine_showroom_anchor_tag<public> := class(tag){}

# Binds a 3D Paddock Character Device interaction cleanly to a rider index (0..5).
rider_showcase_binder := class:
    Manager:race_manager_component
    RiderIdx:int

    OnInteracted(Agent:agent):void =
        if (P := player[Agent]):
            Manager.SelectRiderFromPaddock(P, RiderIdx)

# Binds a vehicle spawner enter event so dismount recovery restores the exact bike spawner the player rode.
bike_spawner_binder := class:
    Manager:race_manager_component
    Spawner:vehicle_spawner_device
    BikeKind:int

    OnEntered(Agent:agent):void =
        Manager.HandleEnteredBikeSpawner(Agent, Spawner, BikeKind)

# Mutable per-player stage telemetry, Turbo Nitro, aerial stunt combos, Trials camera & respawn.
player_race_state := class:
    OwnerPlayer<public>:player
    Hud<public>:player_race_hud
    Garage<public>:player_garage_modal
    Title<public>:player_title_screen
    var Profile<public>:alpine_player_profile
    var HasStarted<public>:logic = false
    var StartSimTime<public>:float = 0.0
    var PenaltySeconds<public>:float = 0.0
    var FallCount<public>:int = 0
    var HighestCheckpoint<public>:int = 0
    var Finished<public>:logic = false
    var FinishTime<public>:float = 0.0
    var StageMedalTier<public>:int = 0
    var ProgressFraction<public>:float = 0.0
    var BestStageTime<public>:float = 0.0
    var LastRespawnTime<public>:float = -100.0
    var ConsecutiveQuickFalls<public>:int = 0
    var IsStabilizing<public>:logic = false
    var LastPulseTarget<public>:int = -1

    # Phase 3.5 Trials 2.5D camera, loop ride & initial mode selector flags
    var HasTrialsCameraActive<public>:logic = false
    var TrialsCamGen<public>:int = 0
    var IsOpeningGarage<public>:logic = false
    var HasOpenedStartModeMenu<public>:logic = false
    # Phase 5: the Settings modal was opened from the title screen, so closing it returns there.
    var ReturnToTitleOnClose<public>:logic = false
    # True while the character is frozen in stasis so controls only respond to the front-end menu.
    var IsCharInStasis<public>:logic = false
    var NeedsStasisReapply<public>:logic = false
    var LastLoopBoostTime<public>:float = -10.0
    var LastLoopRideEndTime<public>:float = -10.0
    var IsInVerticalLoop<public>:logic = false
    var ActiveLoopCenterF<public>:float = 0.0
    var ActiveLoopCenterU<public>:float = 0.0
    var PrevForwardCm<public>:float = 0.0
    var ForwardSpeedCmPerSec<public>:float = 0.0
    # Real smoothed speed in any direction (ForwardSpeedCmPerSec only sees the world forward axis).
    var RealSpeedCmPerSec<public>:float = 0.0
    var PrevSpeedPos<public>:vector3 = vector3{}
    # Start countdown: the rider waits on foot with locked controls. A new RunId cancels an older countdown.
    var IsCountdown<public>:logic = false
    var CountdownRunId<public>:int = 0
    # Consecutive ticks above MaxSaneBikeSpeedMps (a physics glitch launched the bike).
    var RunawayTicks<public>:int = 0
    # Furthest landing that already gave stunt points: repeating a jump behind it gives nothing.
    var LastScoredLandingF<public>:float = 0.0
    # Increases on every Turbo press so an older push loop stops by itself.
    var TurboRunId<public>:int = 0
    var LastSnowAuraTime<public>:float = -10.0

    # Ski Jumping flight distance & clean landing scoring state
    var IsInSkiJumpFlight<public>:logic = false
    var ActiveSkiJumpIdx<public>:int = 0
    var ActiveSkiJumpLabel<public>:string = ""
    var JumpTakeoffPos<public>:vector3 = vector3{}
    var JumpTakeoffTime<public>:float = 0.0
    var LastScoredSkiJumpIdx<public>:int = 0
    var BestSkiJumpMeters<public>:int = 0
    var TotalJumpScore<public>:int = 0

    # Phase 3 Rechargeable Turbo / Nitro & Passive Speed boost state
    var TurboChargePct<public>:float = 100.0
    var IsTurboActive<public>:logic = false
    var TurboEndTime<public>:float = 0.0
    var TurboDrainPerSec<public>:float = 30.0
    var LastTurboPulseTime<public>:float = -10.0
    var LastSportJumpTime<public>:float = -10.0
    var IsTrialsBraking<public>:logic = false
    var LastPassiveSpeedApplyTime<public>:float = -10.0
    var ActiveRidingBikeKind<public>:int = 0
    # Exact vehicle spawner the rider most recently mounted (used for reliable mid-track dismount recovery).
    var LastBikeSpawner<public>:?vehicle_spawner_device = false
    # Simulation time when the rider was first seen on foot mid-race (-1.0 = riding).
    var DismountedSince<public>:float = -1.0
    # Forest mode: simulation time when the rider left the path (-1.0 = on the path).
    var OffRouteSince<public>:float = -1.0
    # Forest mode: simulation time when the rider got under the road or into a jump gap (-1.0 = not there).
    var UnderRoadSince<public>:float = -1.0

    # Phase 3 Aerial Stunts & Acrobatics Combo state
    var IsAirborne<public>:logic = false
    var AirStartTime<public>:float = 0.0
    # First moment on the ground after a jump (-1.0 = not landing): the landing must hold before it scores.
    var LandingSince<public>:float = -1.0
    var PendingComboCount<public>:int = 0
    var PendingComboPoints<public>:int = 0
    var LastTrickName<public>:string = ""
    var LastTrickTime<public>:float = -10.0
    var NextTrickCycleIdx<public>:int = 0
    var TotalStuntScore<public>:int = 0

    # Phase 5.5: coins earned during the current stage, split for the victory summary.
    var StageRunCoins<public>:int = 0
    var StageCheckpointCoins<public>:int = 0
    # Finished stages of the running cup, for its final summary. Emptied when a cup or mode starts.
    var CupResults<public>:[]cup_stage_result = array{}

    # Per-player persistent audio preferences (Music & SFX ON/OFF) & soundtrack state.
    var MusicOn<public>:logic = true
    var SfxOn<public>:logic = true
    var MusicLevel<public>:int = 2
    var SfxLevel<public>:int = 2
    var MusicPref<public>:alpine_music_pref = alpine_music_pref{}
    var ActivePlayingTrackIdx<public>:int = -1
    # The first song can get lost while the client is still loading: it starts again on the first exit from the menu,
    # unless the player already chose a song or used the music button.
    var IsFirstSongConfirmed<public>:logic = false
    # Stable 0..3 multiplayer grid & vehicle spawner slot assigned on join.
    var SlotIndex<public>:int = 0
    # Bike chosen on the welcome screen for the first race (0 = Dirt, 1 = Sport on loan, -1 = the one of the profile).
    var WelcomeBikeKind<public>:int = -1
    # Showroom camera of the welcome screen. A new RunId stops the older movement loop.
    var IsShowroomOn<public>:logic = false
    var ShowroomRunId<public>:int = 0
    # The impulse pad of this player's slot is pushing: only one push at a time.
    var IsBoosterBusy<public>:logic = false
    # Cup this player chose in the menu. It is theirs alone until a race starts with it.
    var PickedPackIdx<public>:int = 0
    var PickedShuffle<public>:logic = false
    # Card of the vote in progress.
    var VoteCard<public>:?vote_card = false

    # The loan lasts one race: call it before ResetForNewStage, which forgets whether the race had started.
    EndWelcomeLoanIfRaced<public>():void =
        if (HasStarted?, WelcomeBikeKind >= 0):
            set WelcomeBikeKind = -1
            set LastBikeSpawner = false

    ResetForNewStage<public>():void =
        set StageRunCoins = 0
        set StageCheckpointCoins = 0
        set HasStarted = false
        set StartSimTime = 0.0
        set PenaltySeconds = 0.0
        set FallCount = 0
        set HighestCheckpoint = 0
        set Finished = false
        set FinishTime = 0.0
        set StageMedalTier = 0
        set ProgressFraction = 0.0
        set LastRespawnTime = -100.0
        set ConsecutiveQuickFalls = 0
        set IsStabilizing = false
        set LastPulseTarget = -1
        set IsInSkiJumpFlight = false
        set ActiveSkiJumpIdx = 0
        set ActiveSkiJumpLabel = ""
        set LastScoredSkiJumpIdx = 0
        set BestSkiJumpMeters = 0
        set TotalJumpScore = 0
        set TurboChargePct = 100.0
        set IsTurboActive = false
        set TurboEndTime = 0.0
        set LastTurboPulseTime = -10.0
        set LastSportJumpTime = -10.0
        set LastPassiveSpeedApplyTime = -10.0
        set DismountedSince = -1.0
        set LastLoopBoostTime = -10.0
        set LastLoopRideEndTime = -10.0
        set IsOpeningGarage = false
        set IsInVerticalLoop = false
        set ActiveLoopCenterF = 0.0
        set ActiveLoopCenterU = 0.0
        set PrevForwardCm = 0.0
        set ForwardSpeedCmPerSec = 0.0
        set RealSpeedCmPerSec = 0.0
        set IsCountdown = false
        set CountdownRunId += 1
        set RunawayTicks = 0
        set LastScoredLandingF = 0.0
        set LastSnowAuraTime = -10.0
        set IsAirborne = false
        set AirStartTime = 0.0
        set LandingSince = -1.0
        set PendingComboCount = 0
        set PendingComboPoints = 0
        set LastTrickName = ""
        set TotalStuntScore = 0
        Hud.HideVictorySummary()
        Hud.UpdateCoDriverCallout(false, 0, "", "", 0)
        Hud.UpdateSkiJumpMeter(false, "", 0, 0)
        Hud.UpdateTrickCombo(false, 0, Raw(""), 0)

# Manages point-to-point Alpine MX racing across all 9 archetypes (including AlpineTrials 2.5D),
# global Faults & Bronze/Silver/Gold/Platinum Medals, Start-of-Game Mode Selector (Arcade Mix vs
# Archetype Pick), Turbo/Nitro, upgrades, stunts, 6-rider paddock & dual per-level leaderboards.
race_manager_component<public> := class<final_super>(component, garage_ui_delegate, title_screen_delegate):

    # Phase 5.7: End Game device used by the title screen EXIT button (solo sessions only).
    @editable
    var ExitGameDevice<public>:?end_game_device = false

    # Official numbered Race Checkpoints V2 (01..04) kept parked while custom truss arches render.
    @editable
    var RaceCheckpoints<public>:[]race_checkpoint_device = array{}

    # Map Indicator devices (01..04) relocated dynamically to mark checkpoints on the native minimap.
    @editable
    var CheckpointMapIndicators<public>:[]map_indicator_device = array{}

    # Golden META Map Indicator device relocated dynamically to the Summit Finish Arch.
    @editable
    var FinishMapIndicator<public>:?map_indicator_device = false

    # Pooled official Fortnite Racetrack Gallery road props shown/teleported on AlpineGrandPrix stages.
    @editable
    var GrandPrixStraights<public>:[]creative_prop = array{}

    @editable
    var GrandPrixBridges<public>:[]creative_prop = array{}

    @editable
    var GrandPrixSLeft<public>:[]creative_prop = array{}

    @editable
    var GrandPrixSRight<public>:[]creative_prop = array{}

    @editable
    var GrandPrixRamps<public>:[]creative_prop = array{}

    @editable
    var GrandPrixLandings<public>:[]creative_prop = array{}

    @editable
    var GrandPrixFinish<public>:?creative_prop = false

    # --- PHASE 3 / 3.5 DEVICES ---

    # Legacy Fixed Angle Camera (kept optional; Fortnite vehicles override Fixed Angle Camera devices).
    @editable
    var TrialsCamera<public>:?gameplay_camera_fixed_angle_device = false

    # One side camera per player slot (0..3): the sequence that shows it (it overrides the vehicle camera) and the
    # hidden prop that carries it, moved smoothly along the 2.5D rail in Verse. Both lists in the same order.
    @editable
    var TrialsCamSequences<public>:[]cinematic_sequence_device = array{}

    @editable
    var TrialsCamAnchors<public>:[]creative_prop = array{}

    # Hidden Movement Modulator driving on-foot / passive speed upgrades.
    @editable
    var TurboModulator<public>:?movement_modulator_device = false

    # Impulse pads that push a bike (Apply Impulse=True), one per player slot (0..3).
    @editable
    var VehicleBoosters<public>:[]movement_modulator_device = array{}

    # Upward impulse pads (Non-Characters=True) that make the Sport Bike jump, one per player slot (0..3).
    @editable
    var SportJumpBoosters<public>:[]movement_modulator_device = array{}

    # AlpineTrials dressing (Phase 3.5.6): Fortnite Dojo pillars (57x57x384 cm, bottom pivot) laid in pairs
    # as real pine logs over every BalanceLog span. Must NOT be spatially loaded.
    @editable
    var TrialsLogProps<public>:[]creative_prop = array{}

    # AlpineTrials scenery: Fortnite Dojo half-stairs placed behind each step-up (far side from the camera).
    @editable
    var TrialsStairProps<public>:[]creative_prop = array{}

    # Speed (cm/s) added by each Turbo push, about 5 pushes per second, until the Turbo cap is reached.
    @editable
    var TurboStepCmPerSec<public>:float = 140.0

    # Speed (cm/s) of the bike right after a checkpoint respawn: 970 = 35 km/h.
    @editable
    var RespawnExitSpeedCm<public>:float = 970.0

    # Speed (cm/s) of the bike when it is placed on the Origin pad (almost still).
    OriginExitSpeedCm<private>:float = 120.0

    # Seconds a rider may stay off the bike mid-race before being put back on one at the last checkpoint.
    @editable
    var DismountGraceSec<public>:float = 1.5

    # Where each boost pad waits between pushes (LUF cm, under the Origin Pad, as placed in the level).
    VehicleBoosterParkLeft<private>:float = 400.0
    SportJumpBoosterParkLeft<private>:float = 900.0
    # The pads of every next player slot wait this far behind.
    BoosterParkStepCm<private>:float = 300.0
    BoosterParkUp<private>:float = 1200.0

    # Input Trigger (Fire / Left Click / R2) firing Rechargeable Turbo Nitro.
    @editable
    var TurboInput<public>:?input_trigger_device = false

    # Input Trigger (Custom 11 Swap Quickbar = B on Xbox / Circle on PS / Q on PC) firing Turbo Nitro on all bikes!
    @editable
    var GamepadTurboInput<public>:?input_trigger_device = false

    # Input Trigger (Standard Jump = A on Xbox / Cross on PS / Space on PC, Consume=False) giving Sport Bike a jump.
    @editable
    var JumpInput<public>:?input_trigger_device = false

    # Input Trigger (Target / Right Click / L2) chaining Aerial Motocross Tricks mid-air.
    @editable
    var TrickInput<public>:?input_trigger_device = false

    # Input Trigger (Emote / B / D-Pad Down) toggling the Mode Selector, Garage, Riders & Records UI.
    @editable
    var GarageInput<public>:?input_trigger_device = false

    # Input Trigger (Custom 14 Toggle Inventory = D-Pad Up) cycling the HUD mode: Minimal, Normal, Full.
    @editable
    var HudModeInput<public>:?input_trigger_device = false

    # Origin Pad Dirt Bike Spawners (default motocross fleet).
    @editable
    var DirtBikeSpawners<public>:[]vehicle_spawner_dirtbike_device = array{}

    # Origin Pad Sport Bike Spawners (unlockable high-speed asphalt motorcycle).
    @editable
    var SportBikeSpawners<public>:[]vehicle_spawner_sportbike_device = array{}

    # 6 Curated Default Fortnite Rider Showcase Character Devices on Origin Pad (Ramirez, Emmy, Jo, Jonesy, Elias, Cyrus).
    @editable
    var RiderShowcases<public>:[]character_device = array{}

    # 6 Dedicated Disguise Devices (index 0..5) transforming the player's actual character model when picking a rider!
    @editable
    var RiderDisguises<public>:[]disguise_device = array{}

    # Fallback Disguise Device kept for backward compatibility.
    @editable
    var TeamUniformDisguise<public>:?disguise_device = false

    # --- PHASE 4.1 AUDIO & VFX POLISH ---

    # Island-wide alpine motorsport looping background radio (Track 3: Elec Altitude).
    @editable
    var RadioMusic<public>:?radio_device = false

    # 8 Album Soundtrack looping Audio Players (Instigator Only, non-spatialized, ordered 0..7):
    # 0=Ridge Line Drive, 1=Glacier Cruiser, 2=Subzero Descent, 3=Black Ice Pursuit,
    # 4=Midnight Slalom, 5=Moonlight Drift, 6=Midnight on the Ridge, 7=Summit at Midnight.
    @editable
    var MusicTrackPlayers<public>:[]audio_player_device = array{}

    # Volume of the songs: they sound at MAX, and each mixer turns them down only for its registered players.
    # 0 = MIN, 1 = MED.
    @editable
    var MusicMixers<public>:[]audio_mixer_device = array{}

    # The radio plays a sound of Fortnite that no mixer can reach, so MIN and MAX have their own radio (above, MED).
    @editable
    var RadioMusicMin<public>:?radio_device = false
    @editable
    var RadioMusicMax<public>:?radio_device = false

    # Per-player arcade SFX players (Instigator Only, non-spatialized for crisp zero-drop clarity), one list per volume.
    # Order: 0 = checkpoint, 1 = nitro, 2 = trick landing, 3 = fault, 4 = victory.
    @editable
    var SfxPlayersMin<public>:[]audio_player_device = array{}
    @editable
    var SfxPlayersMed<public>:[]audio_player_device = array{}
    @editable
    var SfxPlayersMax<public>:[]audio_player_device = array{}

    CheckpointSfx<private>:int = 0
    NitroSfx<private>:int = 1
    TrickLandingSfx<private>:int = 2
    FaultSfx<private>:int = 3
    VictorySfx<private>:int = 4

    # Dynamic world VFX spawners (Finish fireworks/confetti, Checkpoint sparkles, Landing dust, Ambient Snow).
    @editable
    var FinishFireworksVfx<public>:?vfx_spawner_device = false

    @editable
    var FinishConfettiVfx<public>:?vfx_spawner_device = false

    @editable
    var CheckpointBurstVfx<public>:?vfx_spawner_device = false

    @editable
    var LandingBurstVfx<public>:?vfx_spawner_device = false

    @editable
    var AmbientSnowVfx<public>:?vfx_spawner_device = false

    # Attached rider aura powerups (Orange-Gold Nitro Spark Aura, Frost-Cyan Snow Glow, Gold Trick Flash).
    # Resolved at runtime via Verse tags (Device_Powerup_VisualEffect_V2 is spatially loaded by UEFN).
    var<private> ResolvedNitroAuraVfx:?visual_effect_powerup_device = false
    var<private> ResolvedSnowAuraVfx:?visual_effect_powerup_device = false
    var<private> ResolvedTrickFlashVfx:?visual_effect_powerup_device = false

    # Dropping below this world Up height (cm) triggers instant checkpoint respawn.
    @editable
    var FallThresholdUp<public>:float = 850.0

    # Forest mode: farthest distance from the path and seconds allowed beyond it before returning to the checkpoint.
    ForestMaxOffRouteCm<private>:float = 1500.0
    ForestOffRouteGraceSec<private>:float = 2.2
    # Forest mode: seconds allowed under the road or in a jump gap (closed by the snow banks: there is no way out).
    ForestUnderRoadGraceSec<private>:float = 0.8

    # Base time penalty (seconds) added on each fault respawn (reduced by Control upgrade & Control rider).
    @editable
    var FallPenaltySeconds<public>:float = 3.0

    # Horizontal capture radius (cm) for passing through a checkpoint or finish arch.
    @editable
    var CheckpointCaptureRadiusCm<public>:float = 1050.0

    # Low vertical clearance (cm) above the flat checkpoint safe zone when respawning a bike.
    @editable
    var RespawnHeightOffsetCm<public>:float = 55.0

    # Seconds the Summit Victory summary stays on screen before auto-generating DifficultyLevel + 1.
    @editable
    var VictoryCelebrationSeconds<public>:int = 6

    # Deterministic seed increment applied when advancing to each new procedural stage.
    @editable
    var SeedStepPerLevel<public>:int = 17

    # Polling cadence (seconds) for HUD updates, arch detection, turbo, stunts, and fall recovery.
    @editable
    var PollIntervalSeconds<public>:float = 0.1

    # Time in the air needed for the first trick, and between two tricks of a combo.
    MinTrickAirSec<private>:float = 0.35
    TrickSpacingSec<private>:float = 0.5
    # The bike must stay upright on the track this long after a jump to score it.
    LandingHoldSec<private>:float = 0.3

    # Seconds the cup summary stays on screen before the Cups menu opens.
    @editable
    var CupSummarySeconds<public>:int = 20

    # Seconds counted down before every new stage.
    @editable
    var StartCountdownSeconds<public>:int = 5

    # No legal ride gets near this speed (252 km/h): above it the bike was launched by a physics glitch.
    MaxSaneBikeSpeedMps<private>:float = 70.0
    # A bike without a rider further than this from its spawner was left behind (the start is 440 cm ahead of them).
    StrayBikeDistanceCm<private>:float = 250.0
    # Normal top speed of a bike without upgrades (km/h); the Engine upgrade raises it.
    BaseTopSpeedKmh<private>:float = 68.0
    # Off: the pad has no option to hide its effect, so these pushes left a yellow trail at normal speed.
    EnginePushEnabled<private>:logic = false

    var<private> PlayerStates:[player]player_race_state = map{}
    var<private> LevelTimeBoards:[int][]level_leaderboard_entry = map{}
    var<private> LevelStuntBoards:[int][]level_leaderboard_entry = map{}
    var<private> ActiveSubscriptions:[]cancelable = array{}
    var<private> StageTransitionActive:logic = false
    var<private> StagePodiumLocked:logic = false
    var<private> ModeSwitchActive:logic = false
    var<private> IsRaceActive:logic = false
    # Multiplayer: moment when the clock of the running stage starts for everybody (-1.0 = each rider has their own).
    var<private> StageStartTime:float = -1.0
    # Points of the running cup, one entry per player who has been in it.
    var<private> CupEntries:[]cup_rider_entry = array{}
    # Player with the best stunts of the stage that has just ended.
    var<private> BestStuntsRider:?player = false
    var<private> IsVoteActive:logic = false
    # With more players, at the start and after a cup every pick goes to a vote: nobody starts before they agree.
    var<private> IsCupChoicePending:logic = false
    # Seconds to go back to the start and look around before the countdown numbers.
    StartSettleSec<private>:float = 2.0
    # The first player who leaves the menu waits this long for the others.
    MenuWaitSec<private>:float = 10.0
    # Seconds the others have to finish after the first rider does.
    FinishCutoffSeconds<private>:int = 30
    StagePodiumSeconds<private>:int = 8
    OverallSeconds<private>:int = 8
    var<private> LastSyncedTrackSig:int = -1
    var<private> ActiveStageLevel:int = 1
    var<private> ActiveSurfaceType:track_surface_type = track_surface_type.Dirt
    var<private> ActiveArchetype:track_archetype = track_archetype.AlpineRidge
    var<private> IsArchetypeLocked:logic = false
    var<private> LockedArchetype:track_archetype = track_archetype.AlpineRidge
    var<private> ActivePackIdx:int = 0
    # Cup and mode of the running stage inside every record key. Set when a stage is built, because browsing
    # cups in the menu changes ActivePackIdx before the track does.
    var<private> RecordKeyBase:int = MinRecordKey
    var<private> IsCustomShuffleActive:logic = false
    var<private> CustomShuffleCounter:int = 0
    var<private> CustomShuffleSeed:int = 101
    var<private> LastSnowVfxMoveTime:float = -10.0
    # By player slot.
    var<private> ShowroomCams:[int]cinematic_sequence_device = map{}
    var<private> ShowroomAnchors:[int]creative_prop = map{}
    # Centre of the two podiums in the level (LUF cm): Dirt on the left, Sport on the right.
    ShowroomForwardCm<private>:float = -3500.0
    ShowroomSideCm<private>:float = 700.0
    ShowroomUpCm<private>:float = 1600.0
    ShowroomTurnSec<private>:float = 50.0

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        set PlayerStates = map{}
        set LevelTimeBoards = map{}
        set LevelStuntBoards = map{}
        set ActiveSubscriptions = array{}
        set StageTransitionActive = false
        set StagePodiumLocked = false
        set ModeSwitchActive = false
        set IsRaceActive = true
        set StageStartTime = -1.0
        set CupEntries = array{}
        set BestStuntsRider = false
        set IsVoteActive = false
        set LastSyncedTrackSig = -1
        set ActiveStageLevel = 1
        set ActiveSurfaceType = track_surface_type.Dirt
        set ActiveArchetype = track_archetype.AlpineRidge
        set IsArchetypeLocked = false
        set LockedArchetype = track_archetype.AlpineRidge
        set ActivePackIdx = 0
        set RecordKeyBase = MinRecordKey
        set IsCustomShuffleActive = false
        set CustomShuffleCounter = 0
        set CustomShuffleSeed = 101
        set LastSnowVfxMoveTime = -10.0
        set ResolvedNitroAuraVfx = false
        set ResolvedSnowAuraVfx = false
        set ResolvedTrickFlashVfx = false

        # NOTE: Do NOT subscribe to TurboInput (Standard Action: Fire = RT/R2 on gamepad),
        # because RT/R2 is the bike throttle and fired Nitro automatically while accelerating.
        # Only GamepadTurboInput (Custom 11 Swap Quickbar = B on Xbox / Circle on PS / Q on PC) triggers Turbo!
        if (GTIn := GamepadTurboInput?):
            set ActiveSubscriptions += array{GTIn.PressedEvent.Subscribe(OnTurboInputPressed)}
        if (JIn := JumpInput?):
            set ActiveSubscriptions += array{JIn.PressedEvent.Subscribe(OnJumpInputPressed)}
        if (TrkIn := TrickInput?):
            set ActiveSubscriptions += array{TrkIn.PressedEvent.Subscribe(OnTrickInputPressed)}
        if (GarIn := GarageInput?):
            set ActiveSubscriptions += array{GarIn.PressedEvent.Subscribe(OnGarageInputPressed)}
        if (HudIn := HudModeInput?):
            set ActiveSubscriptions += array{HudIn.PressedEvent.Subscribe(OnHudModeInputPressed)}

        for (Idx -> CharDev : RiderShowcases):
            Binder := rider_showcase_binder{Manager := Self, RiderIdx := Idx}
            set ActiveSubscriptions += array{CharDev.InteractedWithEvent.Subscribe(Binder.OnInteracted)}

        for (Sp : DirtBikeSpawners):
            DirtBinder := bike_spawner_binder{Manager := Self, Spawner := Sp, BikeKind := 0}
            set ActiveSubscriptions += array{Sp.AgentEntersVehicleEvent.Subscribe(DirtBinder.OnEntered)}
            set ActiveSubscriptions += array{Sp.AgentExitsVehicleEvent.Subscribe(OnExitedBike)}
        for (Sp : SportBikeSpawners):
            SportBinder := bike_spawner_binder{Manager := Self, Spawner := Sp, BikeKind := 1}
            set ActiveSubscriptions += array{Sp.AgentEntersVehicleEvent.Subscribe(SportBinder.OnEntered)}
            set ActiveSubscriptions += array{Sp.AgentExitsVehicleEvent.Subscribe(OnExitedBike)}

        ResolveVfxPowerups()

    ResolveVfxPowerups<private>():void =
        if (not ResolvedNitroAuraVfx?):
            for (Obj : Entity.FindCreativeObjectsWithTag(alpine_vfx_nitro_aura_tag)):
                if (Dev := visual_effect_powerup_device[Obj]):
                    set ResolvedNitroAuraVfx = option{Dev}
        if (not ResolvedSnowAuraVfx?):
            for (Obj : Entity.FindCreativeObjectsWithTag(alpine_vfx_snow_aura_tag)):
                if (Dev := visual_effect_powerup_device[Obj]):
                    set ResolvedSnowAuraVfx = option{Dev}
        if (not ResolvedTrickFlashVfx?):
            for (Obj : Entity.FindCreativeObjectsWithTag(alpine_vfx_trick_flash_tag)):
                if (Dev := visual_effect_powerup_device[Obj]):
                    set ResolvedTrickFlashVfx = option{Dev}

    ResolveShowroomCameras<private>():void =
        # In the level, slot 0 waits at X = -200 and every next one 100 cm behind. Read before any of them moves.
        for (Obj : Entity.FindCreativeObjectsWithTag(alpine_showroom_cam_tag)):
            if (Dev := cinematic_sequence_device[Obj], Slot := Round[(-200.0 - Dev.GetTransform().Translation.X) / 100.0]):
                if (set ShowroomCams[Slot] = Dev) {}
        for (Obj : Entity.FindCreativeObjectsWithTag(alpine_showroom_anchor_tag)):
            if (Prop := creative_prop[Obj], Slot := Round[(-200.0 - Prop.GetTransform().Translation.X) / 100.0]):
                if (set ShowroomAnchors[Slot] = Prop) {}
                Prop.Hide()

    # While the welcome screen is open, the player sees the chosen bike with the camera circling it.
    SetShowroomOn<private>(Player:player, State:player_race_state, IsOn:logic):void =
        if (State.IsShowroomOn <> IsOn, Cam := ShowroomCams[State.SlotIndex], Anchor := ShowroomAnchors[State.SlotIndex]):
            set State.IsShowroomOn = IsOn
            set State.ShowroomRunId += 1
            if (IsOn?):
                spawn { RunShowroomCamAsync(Player, State, Cam, Anchor, State.ShowroomRunId) }
            else:
                # Same close as the Trials camera: Stop alone leaves the view on the bike.
                Cam.GoToEndAndStop(Player)
                Cam.Stop(Player)

    SyncShowroomCamForPlayer<private>(Player:player, State:player_race_state):void =
        SetShowroomOn(Player, State, if (State.Title.IsOpen?, State.Title.CurrentView = WelcomeViewIdx) { true } else { false })

    # Place of the camera prop. SideShare: 1.0 = Dirt podium, -1.0 = Sport podium.
    MakeShowroomPose<private>(SideShare:float, YawRad:float)<reads>:transform =
        transform{
            Translation := vector3{Forward := ShowroomForwardCm, Left := ShowroomSideCm * SideShare, Up := ShowroomUpCm},
            Rotation := MakeFlatYawRotation(YawRad),
            Scale := vector3{Forward := 1.0, Left := 1.0, Up := 1.0}
        }

    # The camera hangs from the prop: turning the prop circles the bike, and moving it travels to the other bike.
    RunShowroomCamAsync<private>(Player:player, State:player_race_state, Cam:cinematic_sequence_device, Anchor:creative_prop, RunId:int)<suspends>:void =
        TurnRadPerSec := 2.0 * PiFloat / ShowroomTurnSec
        # Under half a turn per move, or the prop would take the short way back.
        MaxStepSec := ShowroomTurnSec * 0.4
        var ShownBike:int = State.Title.WelcomeBikeIdx
        var Side:float = if (ShownBike = 1) { -1.0 } else { 1.0 }
        var Yaw:float = -0.7
        if (Anchor.TeleportTo[MakeShowroomPose(Side, Yaw)]) {}
        Sleep(0.1)
        if (State.ShowroomRunId <> RunId):
            return
        Cam.Play(Player)
        loop:
            if (State.ShowroomRunId <> RunId or not IsRaceActive? or not Player.IsActive[]):
                break
            WantedBike := State.Title.WelcomeBikeIdx
            if (WantedBike <> ShownBike):
                # Slow, fast, slow.
                set ShownBike = WantedBike
                NewSide := if (WantedBike = 1) { -1.0 } else { 1.0 }
                Anchor.MoveTo(MakeShowroomPose(Side + (NewSide - Side) * 0.16, Yaw - 0.10), 0.35)
                Anchor.MoveTo(MakeShowroomPose(Side + (NewSide - Side) * 0.84, Yaw - 0.40), 0.65)
                Anchor.MoveTo(MakeShowroomPose(NewSide, Yaw - 0.50), 0.35)
                set Side = NewSide
                set Yaw -= 0.50
                Sleep(0.0)
            else:
                StepStart := GetSimulationElapsedTime()
                race:
                    block:
                        Anchor.MoveTo(MakeShowroomPose(Side, Yaw - TurnRadPerSec * MaxStepSec), MaxStepSec)
                        Sleep(0.0)
                    loop:
                        Sleep(0.05)
                        if (State.ShowroomRunId <> RunId or State.Title.WelcomeBikeIdx <> ShownBike):
                            break
                set Yaw -= TurnRadPerSec * Min(GetSimulationElapsedTime() - StepStart, MaxStepSec)

    OnSimulate<override>()<suspends>:void =
        HideAllGrandPrixProps()
        for (Anchor : TrialsCamAnchors):
            set Anchor.CanBeDamaged = false
            Anchor.Hide()
        if (CamDev := TrialsCamera?):
            CamDev.RemoveFromAll()
        for (Radio : GetMusicRadios()):
            Radio.Play()
        Sleep(0.4)
        ResolveVfxPowerups()
        ResolveShowroomCameras()
        if (LeavePlayspace := Entity.GetPlayspaceForEntity[]):
            set ActiveSubscriptions += array{LeavePlayspace.PlayerRemovedEvent().Subscribe(OnPlayerRemoved)}
        loop:
            if (not IsRaceActive?):
                break
            if:
                Playspace := Entity.GetPlayspaceForEntity[]
                TrackGen := Entity.GetComponent[track_generator_component]
            then:
                Players := Playspace.GetPlayers()
                TrackData := TrackGen.GetTrackData()
                set ActiveStageLevel = TrackData.DifficultyLevel
                set ActiveSurfaceType = TrackData.SurfaceType
                set ActiveArchetype = TrackData.Archetype
                IsTrialsStage := if (TrackData.Archetype = track_archetype.AlpineTrials) { true } else { false }

                EnsurePlayerHuds(Players, TrackData)
                # Outside the check below: the first track is built while the welcome screen is open.
                for (P : Players, State := PlayerStates[P]):
                    SyncShowroomCamForPlayer(P, State)

                if (TrackGen.GetIsRebuilding() = false and TrackData.ControlPoints.Length >= 4):
                    NowTime := GetSimulationElapsedTime()
                    ArchSig := GetArchetypeIndex(TrackData.Archetype)
                    TrackSig := TrackData.Seed * 10000 + TrackData.DifficultyLevel * 10 + ArchSig

                    if (LastSyncedTrackSig <> TrackSig):
                        SyncStageDevices(TrackData)
                        set LastSyncedTrackSig = TrackSig

                    IsMultiplayer := if (Players.Length > 1) { true } else { false }
                    LeaderProgress := ComputeLeaderProgress(Players)

                    for (P : Players):
                        if (State := PlayerStates[P]):
                            SyncMenuControlLockForPlayer(P, State)
                            if (ShouldLockPlayerControls(State)?):
                                if (State.HasTrialsCameraActive?):
                                    DeactivateTrialsSideCamera(P, State)
                            else:
                                SyncTrialsCameraForPlayer(P, State, IsTrialsStage)
                                RefreshPlayerObjectivePulse(P, State, TrackData)
                                IsCatchUp := ComputeIsCatchUpActive(State, LeaderProgress, IsMultiplayer)
                                UpdatePlayerRaceTick(P, State, TrackData, TrackGen, Playspace, NowTime, IsMultiplayer, IsCatchUp)

                    TotalCount := Players.Length
                    TotalCps := TrackData.Checkpoints.Length
                    for (P : Players):
                        if (State := PlayerStates[P]):
                            Rank := ComputePlayerRank(P, State, Players)
                            DisplayTime := ComputeDisplayTime(State, NowTime)
                            IsCatchUp := ComputeIsCatchUpActive(State, LeaderProgress, IsMultiplayer)
                            ModeLabel := if (IsArchetypeLocked?) { Tr(State.Hud.Lang, "MODO ARQUETIPO", "ARCHETYPE MODE") } else { Raw("ARCADE MIX") }
                            State.Hud.UpdateTelemetry(
                                TrackData.DifficultyLevel,
                                GetActivePackHudLabel(State.Hud.Lang),
                                TrackData.ArchetypeName,
                                TrackData.SurfaceName,
                                ModeLabel,
                                IsTrialsStage,
                                DisplayTime,
                                GetStageTargetSec(TrackData),
                                if (State.HasStarted? or DisplayTime > 0.0) { true } else { false },
                                State.Finished,
                                State.FallCount,
                                State.PenaltySeconds,
                                State.ProgressFraction,
                                State.HighestCheckpoint,
                                TotalCps,
                                Rank,
                                TotalCount,
                                State.BestStageTime
                            )
                            TowerLines := if (IsMultiplayer?) { BuildTowerLines(P, Players, TrackData.FinishPosition.Forward) } else { array{} }
                            State.Hud.UpdateTower(TowerLines)
                            State.Hud.UpdatePhase3Telemetry(
                                GetRiderName(State.Profile.SelectedRiderIdx),
                                GetBikeDisplayName(State.ActiveRidingBikeKind),
                                State.Profile.Coins,
                                State.TotalStuntScore,
                                State.TurboChargePct,
                                State.IsTurboActive,
                                IsMultiplayer,
                                IsCatchUp
                            )

            Sleep(PollIntervalSeconds)

    # Live timing tower: the leader shows the route percentage, the others the metres behind, and who has
    # finished shows the time.
    BuildTowerLines<private>(Viewer:player, Players:[]player, FinishForwardCm:float):[]table_line =
        Ordered := SortStageRiders(Players)
        LeaderFraction := if (Leader := Ordered[0], LeaderState := PlayerStates[Leader]) { LeaderState.ProgressFraction } else { 0.0 }
        RouteMetres := (FinishForwardCm - 800.0) / 100.0
        for (Idx -> P : Ordered, State := PlayerStates[P]):
            Behind := if (Metres := Floor[(LeaderFraction - State.ProgressFraction) * RouteMetres]) { Metres } else { 0 }
            Pct := if (Value := Floor[State.ProgressFraction * 100.0]) { Value } else { 0 }
            GapText := if (State.Finished?) { FormatRaceTime(State.FinishTime) } else if (Idx = 0) { "{Pct}%" } else { "+{Behind} m" }
            table_line:
                Cells := array{Raw("{Idx + 1}"), F_NameTag(P, Raw("")), Raw(GapText)}
                IsViewer := if (P = Viewer) { true } else { false }

    OnEndSimulation<override>():void =
        set IsRaceActive = false
        set StageTransitionActive = false
        set StagePodiumLocked = false
        set ModeSwitchActive = false
        if (CamDev := TrialsCamera?):
            CamDev.RemoveFromAll()
        for (Radio : GetMusicRadios()):
            Radio.Stop()
        for (TrackDev : MusicTrackPlayers):
            TrackDev.Stop()
        if (Fw := FinishFireworksVfx?):
            Fw.Disable()
        if (Conf := FinishConfettiVfx?):
            Conf.Disable()
        if (CpVfx := CheckpointBurstVfx?):
            CpVfx.Disable()
        if (LandVfx := LandingBurstVfx?):
            LandVfx.Disable()
        if (SnowVfx := AmbientSnowVfx?):
            SnowVfx.Disable()
        for (Sub : ActiveSubscriptions):
            Sub.Cancel()
        set ActiveSubscriptions = array{}
        for (P -> State : PlayerStates):
            SetShowroomOn(P, State, false)
            set State.TrialsCamGen += 1
            set State.HasTrialsCameraActive = false
            if (Seq := TrialsCamSequences[State.SlotIndex]):
                Seq.GoToEndAndStop(P)
                Seq.Stop(P)
            set State.IsOpeningGarage = false
            set State.IsInVerticalLoop = false
            if (Aura := ResolvedNitroAuraVfx?):
                Aura.Clear(P)
            if (SAura := ResolvedSnowAuraVfx?):
                SAura.Clear(P)
            if (Flash := ResolvedTrickFlashVfx?):
                Flash.Clear(P)
            UnlockPlayerFromMenu(P, State)
            State.Title.Close()
            State.Garage.Close()
            State.Hud.Dispose()
        set PlayerStates = map{}
        (super:)OnEndSimulation()

    # =========================================================================
    # PHASE 3.5 TRIALS 2.5D SIDE CAMERA RIG (OVERRIDES VEHICLE CAMERA CLEANLY!)
    # =========================================================================

    IsPlayerRidingVehicle<private>(Player:player)<transacts>:logic =
        if (Char := Player.GetFortCharacter[], Bike := Char.GetVehicle[]):
            true
        else:
            false

    ActivateTrialsSideCamera<private>(Player:player, State:player_race_state):void =
        if (Seq := TrialsCamSequences[State.SlotIndex], Anchor := TrialsCamAnchors[State.SlotIndex]):
            if (Char := Player.GetFortCharacter[]):
                RawPos := Char.GetTransform().Translation
                StartPos := vector3{
                    Forward := RawPos.X,
                    Left := -RawPos.Y * 0.25,
                    Up := RawPos.Z
                }
                StartXform := transform{
                    Translation := StartPos,
                    Rotation := MakeFlatYawRotation(0.0),
                    Scale := vector3{Forward := 1.0, Left := 1.0, Up := 1.0}
                }
                if (Anchor.TeleportTo[StartXform]) {}
            set State.TrialsCamGen += 1
            ActiveGen := State.TrialsCamGen
            set State.HasTrialsCameraActive = true
            Seq.Play(Player)
            spawn { RunTrialsSideCameraFollowLoop(Player, State, ActiveGen) }

    DeactivateTrialsSideCamera<private>(Player:player, State:player_race_state):void =
        if (State.HasTrialsCameraActive?):
            ForceStopTrialsSideCamera(Player, State)

    # Unconditionally stops the Trials 2.5D cinematic sequence and restores the player's gameplay camera,
    # even if HasTrialsCameraActive was already cleared (recovers Restart Stage, Respawn & stage switches).
    ForceStopTrialsSideCamera<private>(Player:player, State:player_race_state):void =
        set State.TrialsCamGen += 1
        set State.HasTrialsCameraActive = false
        if (Seq := TrialsCamSequences[State.SlotIndex]):
            Seq.GoToEndAndStop(Player)
            Seq.Stop(Player)
        if (CamDev := TrialsCamera?):
            CamDev.RemoveFrom(Player)

    SyncTrialsCameraForPlayer<private>(Player:player, State:player_race_state, IsTrialsStage:logic):void =
        # Keep normal free 3rd-person camera while ON FOOT, on the Origin Pad (Forward < 650),
        # after crossing Finish, during stage/mode transitions, or while opening/using UI menus!
        # Once rolling out onto the AlpineTrials 2.5D course on a bike, play the side camera of the player's slot.
        var PastOriginPad:logic = false
        if (Char := Player.GetFortCharacter[]):
            if (Char.GetTransform().Translation.X >= 650.0):
                set PastOriginPad = true
        ShouldActivate := if (
            IsTrialsStage? and
            State.Finished = false and
            # Not StageTransitionActive: it starts with the first finisher, and the others are still racing.
            StagePodiumLocked = false and
            ModeSwitchActive = false and
            (IsPlayerRidingVehicle(Player)? or State.IsInVerticalLoop?) and
            (PastOriginPad? or State.IsInVerticalLoop?) and
            State.Garage.IsOpen = false and
            State.IsOpeningGarage = false
        ) { true } else { false }
        if (ShouldActivate?):
            if (State.HasTrialsCameraActive = false):
                ActivateTrialsSideCamera(Player, State)
        else:
            if (State.HasTrialsCameraActive?):
                ForceStopTrialsSideCamera(Player, State)

    RunTrialsSideCameraFollowLoop<private>(Player:player, State:player_race_state, CamGen:int)<suspends>:void =
        IdentityRot := MakeFlatYawRotation(0.0)
        UnitScale := vector3{Forward := 1.0, Left := 1.0, Up := 1.0}
        var HasInit:logic = false
        var LastSampleF:float = 360.0
        var LastSampleL:float = 0.0
        var LastSampleU:float = 1565.0
        var LastSampleTime:float = GetSimulationElapsedTime()
        var SmoothVelF:float = 0.0
        var SmoothVelU:float = 0.0
        var SmoothUp:float = 1565.0
        StepSleepSec := 0.066
        MoveHorizonSec := 0.28
        loop:
            if (not IsRaceActive? or State.HasTrialsCameraActive = false or State.TrialsCamGen <> CamGen):
                break
            if (Anchor := TrialsCamAnchors[State.SlotIndex], Char := Player.GetFortCharacter[]):
                NowT := GetSimulationElapsedTime()
                RawPos := Char.GetTransform().Translation
                CurF := RawPos.X
                CurL := -RawPos.Y * 0.22
                CurU := RawPos.Z

                if (HasInit = false):
                    set HasInit = true
                    set LastSampleF = CurF
                    set LastSampleL = CurL
                    set LastSampleU = CurU
                    set SmoothUp = CurU
                    set LastSampleTime = NowT
                    InitXform := transform{
                        Translation := vector3{Forward := CurF, Left := CurL, Up := CurU},
                        Rotation := IdentityRot,
                        Scale := UnitScale
                    }
                    if (Anchor.TeleportTo[InitXform]) {}
                    Sleep(StepSleepSec)
                else:
                    Dt := NowT - LastSampleTime
                    StepDist := Sqrt((CurF - LastSampleF) * (CurF - LastSampleF) + (CurU - LastSampleU) * (CurU - LastSampleU))
                    set LastSampleTime = NowT

                    if (State.IsInVerticalLoop?):
                        # Smoothly frame the entire 360-degree vertical loop while spinning!
                        set SmoothVelF = 0.0
                        set SmoothVelU = 0.0
                        set SmoothUp = State.ActiveLoopCenterU
                        set LastSampleF = CurF
                        set LastSampleL = CurL
                        set LastSampleU = CurU
                        LoopXform := transform{
                            Translation := vector3{
                                Forward := State.ActiveLoopCenterF - 140.0,
                                Left := 0.0,
                                Up := State.ActiveLoopCenterU
                            },
                            Rotation := IdentityRot,
                            Scale := UnitScale
                        }
                        race:
                            block:
                                Anchor.MoveTo(LoopXform, 0.34)
                                Sleep(StepSleepSec)
                            block:
                                Sleep(StepSleepSec)
                    else if (StepDist > 850.0):
                        # Instant snap on checkpoint/stage respawn so camera never sweeps across the map
                        set SmoothVelF = 0.0
                        set SmoothVelU = 0.0
                        set SmoothUp = CurU
                        set LastSampleF = CurF
                        set LastSampleL = CurL
                        set LastSampleU = CurU
                        SnapXform := transform{
                            Translation := vector3{Forward := CurF, Left := CurL, Up := CurU},
                            Rotation := IdentityRot,
                            Scale := UnitScale
                        }
                        if (Anchor.TeleportTo[SnapXform]) {}
                        Sleep(StepSleepSec)
                    else:
                        if (Dt > 0.015):
                            InstVelF := ClampFloat((CurF - LastSampleF) / Dt, -2500.0, 4200.0)
                            InstVelU := ClampFloat((CurU - LastSampleU) / Dt, -1800.0, 2200.0)
                            set SmoothVelF = SmoothVelF * 0.55 + InstVelF * 0.45
                            set SmoothVelU = SmoothVelU * 0.70 + InstVelU * 0.30
                        set SmoothUp = SmoothUp * 0.65 + CurU * 0.35
                        set LastSampleF = CurF
                        set LastSampleL = CurL
                        set LastSampleU = CurU

                        # Predict position over MoveHorizonSec and interrupt at StepSleepSec so MoveTo
                        # glides continuously at the bike's velocity without ever stopping at endpoints!
                        PredPos := vector3{
                            Forward := CurF + SmoothVelF * MoveHorizonSec,
                            Left := CurL,
                            Up := SmoothUp + SmoothVelU * 0.14
                        }
                        PredXform := transform{
                            Translation := PredPos,
                            Rotation := IdentityRot,
                            Scale := UnitScale
                        }
                        race:
                            block:
                                Anchor.MoveTo(PredXform, MoveHorizonSec)
                                Sleep(StepSleepSec)
                            block:
                                Sleep(StepSleepSec)
            else:
                Sleep(StepSleepSec)

    ReassertTrialsCameraOnVehicleEnter<private>(Player:player, State:player_race_state):void =
        if (
            ActiveArchetype = track_archetype.AlpineTrials and
            State.Finished = false and
            StagePodiumLocked = false and
            ModeSwitchActive = false and
            State.Garage.IsOpen = false and
            State.IsOpeningGarage = false
        ):
            if (Char := Player.GetFortCharacter[], Char.GetTransform().Translation.X >= 650.0):
                if (State.HasTrialsCameraActive = false):
                    ActivateTrialsSideCamera(Player, State)

    OnExitedBike<private>(Agent:agent):void =
        if (P := player[Agent], State := PlayerStates[P]):
            if (State.IsInVerticalLoop = false):
                DeactivateTrialsSideCamera(P, State)

    # =========================================================================
    # PHASE 3 / 3.5 INPUT & INTERACTION HANDLERS (TURBO, TRICKS, GARAGE, RIDERS)
    # =========================================================================

    HandleEnteredBikeSpawner<public>(Agent:agent, Spawner:vehicle_spawner_device, BikeKind:int):void =
        if (P := player[Agent], State := PlayerStates[P]):
            if (ShouldLockPlayerControls(State)?):
                LockPlayerForMenu(P, State, true)
                return
            set State.ActiveRidingBikeKind = BikeKind
            set State.LastBikeSpawner = option{Spawner}
            set State.DismountedSince = -1.0
            # Changing bikes by hand leaves the first one standing at the start: send it back to its place.
            if (State.HasStarted = false and State.IsStabilizing = false):
                spawn { SendStrayBikesHomeAsync() }
            # A bike picked by hand at the paddock becomes the selected bike, like the riders do.
            # Automatic mounts (IsStabilizing) and the locked Sport Bike trial do not change the choice.
            Prof := State.Profile
            CanSaveBike := if (BikeKind = 0 or Prof.SportBikeUnlocked?) { true } else { false }
            # Automatic mounts use the welcome bike, so only a different one replaces it.
            if (State.HasStarted = false and State.IsStabilizing = false and BikeKind <> State.WelcomeBikeKind):
                set State.WelcomeBikeKind = -1
            if (CanSaveBike? and State.HasStarted = false and State.IsStabilizing = false and Prof.SelectedBikeKind <> BikeKind):
                PickedProf := CloneProfile(
                    Prof,
                    Prof.Coins,
                    Prof.TotalStagesCleared,
                    Prof.HighestLevelCleared,
                    Prof.SpeedLevel,
                    Prof.TurboLevel,
                    Prof.ControlLevel,
                    Prof.TricksLevel,
                    Prof.SportBikeUnlocked,
                    BikeKind,
                    Prof.SelectedRiderIdx,
                    Prof.UseTeamUniform,
                    Prof.SeenTutorialMask,
                    Prof.LevelRecords
                )
                set State.Profile = PickedProf
                SavePlayerProfile(P, PickedProf)
                State.Hud.ShowToast(
                    F_BikeEquipped(GetBikeDisplayName(BikeKind)),
                    Tr(State.Hud.Lang, "Tu moto preferida queda guardada para las siguientes etapas.", "Your favourite bike is saved for the next stages."),
                    1,
                    2.2
                )
            HideNativeVitalsHud(P)
            ReassertTrialsCameraOnVehicleEnter(P, State)
            if (BikeKind = 1 and State.Profile.SportBikeUnlocked = false):
                State.Hud.ShowToast(
                    Tr(State.Hud.Lang, "¡PRUEBA SPORT BIKE!", "TRY THE SPORT BIKE!"),
                    Tr(State.Hud.Lang, "Salto: [ESPACIO] · mando [A / ×]   —   Turbo: [Q] · mando [B / ○]", "Jump: [SPACE] · gamepad [A / ×]   —   Turbo: [Q] · gamepad [B / ○]"),
                    0,
                    3.2
                )

    OnTurboInputPressed<private>(Agent:agent):void =
        if (P := player[Agent], State := PlayerStates[P]):
            if (ShouldLockPlayerControls(State)? or State.Garage.IsOpen? or State.Title.IsOpen? or State.Finished? or (State.IsStabilizing? and State.IsInVerticalLoop = false)):
                return
            if (IsPlayerRidingVehicle(P) = false and State.IsInVerticalLoop = false):
                return
            if (State.IsTurboActive?):
                return
            if (State.TurboChargePct < 25.0):
                State.Hud.ShowToast(
                    Tr(State.Hud.Lang, "NITRO INSUFICIENTE (<25%)", "NOT ENOUGH NITRO (<25%)"),
                    Tr(State.Hud.Lang, "Cruza checkpoints o realiza acrobacias [CLICK DER / L2] para recargar", "Cross checkpoints or do stunts [RIGHT CLICK / L2] to recharge"),
                    0,
                    1.6
                )
                return

            IsMultiplayer := GetIsMultiplayerNow()
            CapKmh := ComputeTurboCapKmh(State.Profile, IsMultiplayer)
            CapCm := IntToFloat(CapKmh) * 27.78
            # Already at the Turbo cap: do not waste charge on a push that cannot help.
            if (State.IsInVerticalLoop = false and State.RealSpeedCmPerSec >= CapCm):
                State.Hud.ShowToast(
                    Tr(State.Hud.Lang, "YA VAS A TOPE", "ALREADY AT TOP SPEED"),
                    Tr(State.Hud.Lang, "Guarda el turbo para cuando pierdas velocidad", "Save the turbo for when you lose speed"),
                    0,
                    1.4
                )
                return
            TurboDur := ComputeTurboDuration(State.Profile)
            NowTime := GetSimulationElapsedTime()

            ChargeFrac := ClampFloat(State.TurboChargePct / 100.0, 0.25, 1.0)
            ActualDur := ClampFloat(TurboDur * ChargeFrac, 1.2, 4.0)

            set State.IsTurboActive = true
            set State.TurboEndTime = NowTime + ActualDur
            set State.TurboDrainPerSec = State.TurboChargePct / ActualDur
            set State.LastTurboPulseTime = NowTime

            if (Booster := VehicleBoosters[State.SlotIndex]):
                spawn { RunTurboPushAsync(P, State, Booster, CapCm) }

            PlaySfxForPlayer(P, NitroSfx)
            if (Aura := ResolvedNitroAuraVfx?):
                Aura.Pickup(P)

            State.Hud.ShowToast(
                F_TurboGo(CapKmh),
                F_NitroLevel(State.Profile.TurboLevel),
                3,
                1.6
            )

    # Gives the Sport Bike (which has no native jump in Fortnite) a real upward hop on A / Cross / Space!
    # Dirt Bike keeps its 100% native chargeable jump untouched (JumpInput has Consume Input = False).
    OnJumpInputPressed<private>(Agent:agent):void =
        if (P := player[Agent], State := PlayerStates[P]):
            if (ShouldLockPlayerControls(State)? or State.Garage.IsOpen? or State.Title.IsOpen? or State.Finished? or State.IsStabilizing? or State.IsInVerticalLoop?):
                return
            if (State.ActiveRidingBikeKind <> 1):
                return
            NowTime := GetSimulationElapsedTime()
            if (NowTime - State.LastSportJumpTime < 0.72):
                return
            if:
                Char := P.GetFortCharacter[]
                Bike := Char.GetVehicle[]
                JumpDev := SportJumpBoosters[State.SlotIndex]
            then:
                IsGrounded := if (Bike.IsOnGround[] or not Bike.IsInAir[]) { true } else { false }
                if (IsGrounded?):
                    set State.LastSportJumpTime = NowTime
                    set State.IsAirborne = true
                    set State.AirStartTime = NowTime
                    # Activate(P) only launches the seated character; the pad must touch the bike itself.
                    # The pad replaces the bike speed: jump at the speed the bike already rides. A high minimum
                    # threw a slow bike off the short Trials islands.
                    JumpForward := if (State.RealSpeedCmPerSec > 300.0) { State.RealSpeedCmPerSec } else { 300.0 }
                    set JumpDev.Speed = false
                    set JumpDev.Impulse = option{movement_modulator_impulse{
                        Impulse := vector3{Forward := JumpForward, Left := 0.0, Up := 950.0},
                        ShouldApplyUpwardImpulseToProps := true,
                        ShouldUseInstigatorForward := false
                    }}
                    set JumpDev.ResetDelay = 0.0
                    spawn { RunSportJumpAsync(JumpDev, Bike, State.SlotIndex, JumpForward * 0.05) }

    # A stopped or slow bike often misses the pad, so the push is repeated (up to 3 times) until it takes off.
    RunSportJumpAsync<private>(Pad:movement_modulator_device, Bike:fort_vehicle, SlotIdx:int, LeadCm:float)<suspends>:void =
        StartUp := Bike.GetGlobalTransform().Translation.Up
        var Tries:int = 0
        loop:
            set Tries += 1
            # Slow bikes: right under the bike first (measured: 60 cm ahead always missed). Fast ones: ahead first.
            IsSlow := if (LeadCm < 60.0) { true } else { false }
            IsFirst := if (Tries = 1) { true } else { false }
            TryLead := if (IsSlow = IsFirst) { 0.0 } else { LeadCm }
            PushBikeWithPad(Pad, Bike, SportJumpBoosterParkLeft, SlotIdx, TryLead)
            RiseCm := Bike.GetGlobalTransform().Translation.Up - StartUp
            HasJumped := if (Bike.IsInAir[]) { true } else if (RiseCm > 20.0) { true } else { false }
            if (HasJumped? or Tries >= 3):
                break
            Sleep(0.05)

    # Clears a jump in progress and its pending tricks, so a fall or a respawn never scores as a flight.
    ResetAirState<private>(State:player_race_state):void =
        if (State.IsAirborne? or State.PendingComboCount > 0):
            State.Hud.UpdateTrickCombo(false, 0, Raw(""), 0)
        set State.IsAirborne = false
        set State.LandingSince = -1.0
        set State.PendingComboCount = 0
        set State.PendingComboPoints = 0
        set State.LastTrickName = ""
        if (State.IsInSkiJumpFlight?):
            set State.IsInSkiJumpFlight = false
            State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)

    ShowTricksLost<private>(State:player_race_state):void =
        State.Hud.ShowToast(
            Tr(State.Hud.Lang, "TRUCOS PERDIDOS", "TRICKS LOST"),
            Tr(State.Hud.Lang, "Aterriza de pie y dentro de la pista para puntuar", "Land upright and on the track to score"),
            2,
            1.8
        )

    # True when the position is over the main or the alternative route, not beside or below it.
    IsOverTrack<private>(Pos:vector3, TrackData:generated_track_data)<reads>:logic =
        for (Route : array{TrackData.ControlPoints, TrackData.ForkControlPoints}):
            for (Idx -> A : Route, B := Route[Idx + 1]):
                # Distance to the closest point of the span, so it also works where the road turns back (spiral).
                SpanF := B.Position.Forward - A.Position.Forward
                SpanL := B.Position.Left - A.Position.Left
                SpanSq := SpanF * SpanF + SpanL * SpanL
                if (SpanSq > 1.0):
                    Frac := ClampFloat(((Pos.Forward - A.Position.Forward) * SpanF + (Pos.Left - A.Position.Left) * SpanL) / SpanSq, 0.0, 1.0)
                    OffF := Pos.Forward - LerpFloat(A.Position.Forward, B.Position.Forward, Frac)
                    OffL := Pos.Left - LerpFloat(A.Position.Left, B.Position.Left, Frac)
                    DeckHeight := LerpFloat(A.Position.Up, B.Position.Up, Frac)
                    MaxOff := A.WidthCm * 0.5 + 250.0
                    if (OffF * OffF + OffL * OffL <= MaxOff * MaxOff, Pos.Up >= DeckHeight - 200.0):
                        return true
        false

    # Trials brake assist: while the trick button (L2 / LT / right click) is held on the ground, slows the bike
    # quickly. The native brake is too soft for short islands and has no setting in Verse.
    RunTrialsBrakeAsync<private>(Agent:agent, Player:player, State:player_race_state, BrakeButton:input_trigger_device, Pad:movement_modulator_device)<suspends>:void =
        set State.IsTrialsBraking = true
        loop:
            if (State.IsTurboActive? or State.IsStabilizing? or State.IsInVerticalLoop? or State.Finished? or State.Garage.IsOpen?):
                break
            if (not BrakeButton.IsHeld[Agent]):
                break
            if (Char := Player.GetFortCharacter[], Bike := Char.GetVehicle[]):
                StartPos := Bike.GetGlobalTransform().Translation
                StartTime := GetSimulationElapsedTime()
                Sleep(0.06)
                Elapsed := GetSimulationElapsedTime() - StartTime
                NowXform := Bike.GetGlobalTransform()
                Ahead := NowXform.Rotation.GetForwardAxis()
                # Signed speed: a bike already going backwards must not be pushed forward.
                MovedCm := (NowXform.Translation.Forward - StartPos.Forward) * Ahead.Forward + (NowXform.Translation.Left - StartPos.Left) * Ahead.Left + (NowXform.Translation.Up - StartPos.Up) * Ahead.Up
                SpeedCm := if (Elapsed > 0.02) { MovedCm / Elapsed } else { 0.0 }
                CanBrake := if (SpeedCm > 300.0, SpeedCm < 6000.0, State.IsBoosterBusy = false, not Bike.IsInAir[]) { true } else { false }
                if (CanBrake?):
                    set State.IsBoosterBusy = true
                    ConfigureSpeedPad(Pad, SpeedCm * 0.55)
                    PushBikeWithPad(Pad, Bike, VehicleBoosterParkLeft, State.SlotIndex, SpeedCm * 0.05)
                    set State.IsBoosterBusy = false
            else:
                break
        set State.IsTrialsBraking = false

    OnTrickInputPressed<private>(Agent:agent):void =
        if (P := player[Agent], State := PlayerStates[P]):
            if (ShouldLockPlayerControls(State)? or State.Garage.IsOpen? or State.Title.IsOpen? or State.Finished? or State.IsStabilizing?):
                return
            if:
                State.IsTrialsBraking = false
                BrakeTrackGen := Entity.GetComponent[track_generator_component]
                BrakeTrackGen.GetTrackData().Archetype = track_archetype.AlpineTrials
                BrakeInput := TrickInput?
                BrakePad := VehicleBoosters[State.SlotIndex]
            then:
                spawn { RunTrialsBrakeAsync(Agent, P, State, BrakeInput, BrakePad) }
            NowTime := GetSimulationElapsedTime()
            if (NowTime - State.LastTrickTime < TrickSpacingSec):
                return
            # Tricks only count on a bike (jumping on foot used to give endless points).
            if (IsPlayerRidingVehicle(P) = false):
                return

            var CanPerformTrick:logic = if (State.IsAirborne? or State.IsInSkiJumpFlight?) { true } else { false }
            if (CanPerformTrick = false):
                if (Char := P.GetFortCharacter[], Bike := Char.GetVehicle[], Bike.IsInAir[]):
                    set CanPerformTrick = true

            if (CanPerformTrick = false):
                return

            if (State.IsAirborne = false):
                set State.IsAirborne = true
                set State.AirStartTime = NowTime

            # A bump is not a jump, a drop right after a respawn is not either, and falling off the track gives nothing.
            AirSec := NowTime - State.AirStartTime
            if (State.LandingSince >= 0.0 or AirSec < MinTrickAirSec or State.AirStartTime - State.LastRespawnTime < 1.0):
                return
            if (TrackGen := Entity.GetComponent[track_generator_component], Char := P.GetFortCharacter[], Bike := Char.GetVehicle[]):
                if (IsOverTrack(Bike.GetGlobalTransform().Translation, TrackGen.GetTrackData()) = false):
                    return

            # The trick depends on the flight: harder ones need more time in the air (and the Stunt kit).
            AirTier := if (AirSec < 0.8) { 0 } else if (AirSec < 1.3) { 1 } else if (AirSec < 1.8) { 2 } else if (AirSec < 2.4) { 3 } else { 4 }
            MaxUnlockedIdx := GetUnlockedTrickCount(State.Profile.TricksLevel) - 1
            TrickIdx := if (AirTier > MaxUnlockedIdx) { MaxUnlockedIdx } else { AirTier }
            set State.LastTrickTime = NowTime

            TrickData := GetTrickInfo(TrickIdx)
            TrickName := TrickData(0)
            BasePts := TrickData(1)

            set State.PendingComboCount += 1
            ComboBonus := 1.0 + IntToFloat(State.PendingComboCount - 1) * 0.35
            StuntMult := ComputeStuntScoreMultiplier(State.Profile)
            EarnedPts := if (Pts := Floor[IntToFloat(BasePts) * StuntMult * ComboBonus]) { Pts } else { BasePts }

            set State.PendingComboPoints += EarnedPts
            set State.LastTrickName = TrickName
            State.Hud.UpdateTrickCombo(true, State.PendingComboCount, FindText(TrickName),State.PendingComboPoints)

    OnGarageInputPressed<private>(Agent:agent):void =
        if (P := player[Agent], State := PlayerStates[P]):
            if (ShouldLockPlayerControls(State)?):
                # While the front-end Title Screen (or submenus opened from it) is active,
                # ignore gameplay toggle inputs so only the menu UI responds.
                return
            else if (State.Garage.IsOpen?):
                HandleGarageClose(P)
            else:
                if (State.IsAirborne? or State.IsInSkiJumpFlight? or State.IsOpeningGarage?):
                    return
                if (State.HasTrialsCameraActive?):
                    DeactivateTrialsSideCamera(P, State)
                    set State.IsOpeningGarage = true
                    TargetBoardLv := if (State.Garage.CurrentTab = 2) { ResolveInitialRecordsLevel(State.Profile, ActiveStageLevel) } else { ActiveStageLevel }
                    spawn { OpenGarageAfterCameraStopAsync(P, State, State.Garage.CurrentTab, TargetBoardLv) }
                else:
                    TargetBoardLv := if (State.Garage.CurrentTab = 2) { ResolveInitialRecordsLevel(State.Profile, ActiveStageLevel) } else { ActiveStageLevel }
                    OpenGarageForPlayer(P, State, State.Garage.CurrentTab, TargetBoardLv)

    # Lets Fortnite finish restoring PlayerController input from CinematicSequence.Stop before adding
    # a ui_input_mode.All modal widget so the mouse cursor is never hidden while the menu is open.
    OpenGarageAfterCameraStopAsync<private>(
        Player:player,
        State:player_race_state,
        TabIdx:int,
        BoardLevel:int
    )<suspends>:void =
        Sleep(0.16)
        set State.IsOpeningGarage = false
        if (IsRaceActive? and ShouldLockPlayerControls(State) = false and State.Garage.IsOpen = false and State.Finished = false):
            OpenGarageForPlayer(Player, State, TabIdx, BoardLevel)

    SelectRiderFromPaddock<public>(Player:player, RiderIdx:int):void =
        if (State := PlayerStates[Player], ShouldLockPlayerControls(State)?):
            return
        HandleGarageRiderPick(Player, RiderIdx)

    # =========================================================================
    # MODE SELECTOR & GARAGE UI DELEGATE IMPLEMENTATION
    # =========================================================================

    # Computes the deterministic base seed for the currently active Track Pack or Freestyle Shuffle.
    ComputeStartSeedForCurrentPack<private>(ArchIdx:int, LockArch:logic)<reads>:int =
        BasePackSeed := if (IsCustomShuffleActive?):
            CustomShuffleSeed
        else:
            GetTrackPackBaseSeed(ActivePackIdx)
        if (LockArch?):
            BasePackSeed + ArchIdx * 31
        else:
            BasePackSeed

    # Cup of the running stage (TrackPackCount = Freestyle), whatever cup the menu is showing.
    GetRunningCupIdx<private>()<reads>:int =
        if (Q := Quotient[RecordKeyBase, MinRecordKey]) { Q - 1 } else { 0 }

    GetRunningCupLabel<private>(LangIdx:int):message =
        CupIdx := GetRunningCupIdx()
        if (CupIdx >= TrackPackCount) { Tr(LangIdx, "CIRCUITO LIBRE", "FREESTYLE") } else { GetTrackPackName(CupIdx) }

    # Target time that decides the medals: the time of the track, shortened by cup and level.
    GetStageTargetSec<private>(TrackData:generated_track_data)<reads>:float =
        TrackData.StageParTimeSec * GetMedalTimeFactor(GetRunningCupIdx(), TrackData.DifficultyLevel)

    # A cup (Arcade Mix) ends after its nine styles. A single mode goes on without end.
    IsCupFinalLevel<private>(StageLevel:int)<reads>:logic =
        if (IsArchetypeLocked = false and StageLevel >= ArchetypeCount) { true } else { false }

    # Human-friendly cup/pack label for HUD & Garage header (never mentions "seed").
    GetActivePackHudLabel<private>(LangIdx:int):message =
        if (IsCustomShuffleActive?):
            F_FreestyleNumber(CustomShuffleCounter)
        else:
            GetTrackPackName(ActivePackIdx)

    # "Arcade Mix · Copa ..." label of the records now in use (cup and mode of the running stage).
    GetRecordScopeLabel<private>(LangIdx:int):message =
        ModeLabel := if (IsArchetypeLocked?) { FindText(GetArchetypeCatalogName(GetArchetypeIndex(LockedArchetype))) } else { Raw("ARCADE MIX") }
        JoinDot(ModeLabel, GetRunningCupLabel(LangIdx))

    # Picks a level that actually has a personal record when first opening the Records tab,
    # while still letting the player browse any level freely with < NV / NV >.
    ResolveInitialRecordsLevel<private>(Profile:alpine_player_profile, FallbackLevel:int)<transacts>:int =
        if (FindLevelRecord(Profile, RecordKeyBase + FallbackLevel)?):
            FallbackLevel
        else:
            BestRecLv := FindHighestRecordedLevel(Profile, RecordKeyBase)
            if (BestRecLv > 0) { BestRecLv } else { FallbackLevel }

    HandleGarageTabSwitch<override>(Player:player, NewTabIdx:int, BoardLevel:int):void =
        if (State := PlayerStates[Player]):
            TargetBoardLv := if (NewTabIdx = 2 and State.Garage.CurrentTab <> 2):
                ResolveInitialRecordsLevel(State.Profile, BoardLevel)
            else:
                BoardLevel
            OpenGarageForPlayer(Player, State, NewTabIdx, TargetBoardLv)

    # Short notice that is also seen over a menu, where the notices of the HUD are hidden.
    ShowNotice<private>(Player:player, State:player_race_state, Title:message, Detail:message):void =
        if (State.Title.IsOpen? or State.Garage.IsOpen?):
            spawn { ShowNoticeCardAsync(Player, Title, Detail) }
        else:
            State.Hud.ShowToast(Title, Detail, 2, 3.2)

    ShowNoticeCardAsync<private>(Player:player, Title:message, Detail:message)<suspends>:void =
        Card := vote_card{OwnerPlayer := Player, Title := Title, Detail := Detail}
        set Card.Choice = 0
        Card.Show()
        Sleep(3.2)
        Card.Close()

    # True while a stage is being raced: the track cannot change until its results are on screen.
    IsStageRunning<private>()<transacts>:logic =
        if (StagePodiumLocked?):
            false
        else if (StageStartTime >= 0.0 or StageTransitionActive?):
            true
        else:
            for (P -> St : PlayerStates):
                if (St.HasStarted? and St.Finished = false):
                    return true
            false

    # True when the cup this player has chosen in the menu is the one being raced.
    IsPickRunning<private>(State:player_race_state)<reads>:logic =
        if (State.PickedShuffle <> IsCustomShuffleActive):
            false
        else if (IsCustomShuffleActive? or State.PickedPackIdx = ActivePackIdx):
            true
        else:
            false

    GetTrackChangeLabel<private>(Change:track_change):message =
        CupLabel := if (Change.IsShuffle?) { H_Freestyle } else { GetTrackPackName(Change.PackIdx) }
        ModeLabel := if (Change.LockMode?) { FindText(GetArchetypeCatalogName(Change.ArchIdx)) } else { T_ArcadeMix }
        JoinDot(ModeLabel, CupLabel)

    # Change of cup, mode or tracks: at once when playing alone, and with a vote when there are more players.
    RequestTrackChange<private>(Player:player, State:player_race_state, Change:track_change):void =
        if (ModeSwitchActive?):
            return
        if (GetIsMultiplayerNow() = false):
            if (StageTransitionActive = false):
                ApplyTrackChange(Change)
        else if (IsVoteActive?):
            ShowNotice(Player, State, V_VoteBusy, V_VoteBusyD)
        else if (IsStageRunning()?):
            ShowNotice(Player, State, H_InProgress, V_VoteWait)
        else:
            spawn { RunTrackVoteAsync(Player, Change) }

    ApplyTrackChange<private>(Change:track_change):void =
        if:
            Playspace := Entity.GetPlayspaceForEntity[]
            TrackGen := Entity.GetComponent[track_generator_component]
        then:
            set IsCupChoicePending = false
            set ActivePackIdx = Change.PackIdx
            set IsCustomShuffleActive = Change.IsShuffle
            if (Change.IsNewShuffle?):
                set CustomShuffleCounter += 1
                # Deterministic yet lively step so every click creates a genuinely new layout across all archetypes.
                NowMs := if (T := Floor[GetSimulationElapsedTime() * 10.0]) { T } else { 0 }
                Step := 53 + CustomShuffleCounter * 139 + (if (M := Mod[Abs(NowMs), 29]) { M } else { 0 })
                set CustomShuffleSeed = 211 + Step
            for (P -> St : PlayerStates):
                set St.PickedPackIdx = ActivePackIdx
                set St.PickedShuffle = IsCustomShuffleActive
                # After a vote everybody goes to the new track, except who is still choosing the first bike.
                if (St.Title.IsOpen? and St.Title.CurrentView <> WelcomeViewIdx):
                    CloseTitleForPlayer(St)
            NewSeed := ComputeStartSeedForCurrentPack(Change.ArchIdx, Change.LockMode) + (Change.StageLevel - 1) * SeedStepPerLevel
            set ModeSwitchActive = true
            spawn { SwitchStageModeAsync(TrackGen, Playspace, NewSeed, Change.StageLevel, Change.LockMode, GetArchetypeFromIndex(Change.ArchIdx)) }

    # Passes with more than half of the players. There is no time limit: it ends when it passes, when it cannot pass
    # any more, when the proposer cancels it or leaves. Who leaves the island stops counting.
    RunTrackVoteAsync<private>(Proposer:player, Change:track_change)<suspends>:void =
        set IsVoteActive = true
        VoteTitle := F_VoteTitle(Proposer, GetTrackChangeLabel(Change))
        for (P -> St : PlayerStates):
            Card := vote_card{OwnerPlayer := P, Title := VoteTitle, Detail := V_VoteLoses}
            if (P = Proposer):
                set Card.Choice = 1
                set Card.IsProposer = true
            set St.VoteCard = option{Card}
            Card.Show()
        var HasPassed:logic = false
        loop:
            var VoterCount:int = 0
            var YesCount:int = 0
            var PendingCount:int = 0
            for (P -> St : PlayerStates, Card := St.VoteCard?):
                set VoterCount += 1
                if (Card.Choice = 1):
                    set YesCount += 1
                else if (Card.Choice < 0):
                    set PendingCount += 1
            NeededCount := if (Half := Quotient[VoterCount, 2]) { Half + 1 } else { 1 }
            for (P -> St : PlayerStates, Card := St.VoteCard?):
                Card.UpdateStatus(YesCount, NeededCount)
            var IsCancelled:logic = true
            if (ProposerState := PlayerStates[Proposer], ProposerCard := ProposerState.VoteCard?, ProposerCard.IsCancelled = false):
                set IsCancelled = false
            if (IsCancelled?):
                break
            if (VoterCount > 0 and YesCount >= NeededCount):
                set HasPassed = true
                break
            if (YesCount + PendingCount < NeededCount or not IsRaceActive? or ModeSwitchActive?):
                break
            Sleep(0.3)

        for (P -> St : PlayerStates, Card := St.VoteCard?):
            Card.Close()
            set St.VoteCard = false
        # The next stage can be half built: two builds at the same time would mix their pieces.
        if (HasPassed?, TrackGen := Entity.GetComponent[track_generator_component]):
            loop:
                if (TrackGen.GetIsRebuilding() = false or not IsRaceActive?):
                    break
                Sleep(0.1)
        if (not IsRaceActive? or ModeSwitchActive?):
            set IsVoteActive = false
            return
        if (HasPassed?):
            ApplyTrackChange(Change)
        set IsVoteActive = false
        for (P -> St : PlayerStates):
            if (HasPassed?):
                St.Hud.ShowToast(V_VotePassed, GetTrackChangeLabel(Change), 1, 3.0)
            else:
                ShowNotice(P, St, V_VoteFailed, V_VoteChooseAgain)
                # Back to the Cups menu to make a new choice, except who is still choosing the first bike.
                if (St.Title.IsOpen?, St.Title.CurrentView = WelcomeViewIdx):
                    # The buttons of the vote took the focus of the menu.
                    OpenTitleForPlayer(P, St, WelcomeViewIdx)
                else:
                    OpenTitleForPlayer(P, St, CupsViewIdx)

    HandleModeSelectArcadeMix<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            CloseGarageForPlayer(State)
            if (ModeSwitchActive? or (StageTransitionActive? and GetIsMultiplayerNow() = false)):
                return
            TargetSeed := ComputeStartSeedForCurrentPack(0, false)
            if:
                TrackGen := Entity.GetComponent[track_generator_component]
            then:
                CurData := TrackGen.GetTrackData()
                if (IsArchetypeLocked = false and ActiveStageLevel = 1 and State.HasStarted = false and CurData.Seed = TargetSeed and IsPickRunning(State)?):
                    AssignPreferredBikeIfAtOrigin(Player, State)
                    State.Hud.ShowToast(
                        Tr(State.Hud.Lang, "ARCADE MIX ACTIVO  ·  NIVEL 1", "ARCADE MIX ON  ·  LEVEL 1"),
                        Tr(State.Hud.Lang, "Sube a la moto y cruza SALIDA para iniciar la copa (9 etapas)", "Get on the bike and cross START to begin the cup (9 stages)"),
                        1,
                        3.2
                    )
                    return
                RequestTrackChange(Player, State, track_change{PackIdx := State.PickedPackIdx, IsShuffle := State.PickedShuffle})

    HandleModeSelectArchetype<override>(Player:player, ArchIdx:int):void =
        if (State := PlayerStates[Player]):
            CloseGarageForPlayer(State)
            RequestTrackChange(Player, State, track_change{PackIdx := State.PickedPackIdx, IsShuffle := State.PickedShuffle, LockMode := true, ArchIdx := ArchIdx})

    HandleGarageSelectPack<override>(Player:player, PackIdx:int):void =
        if (State := PlayerStates[Player]):
            SafePack := if (PackIdx < 0) { 0 } else if (PackIdx >= TrackPackCount) { TrackPackCount - 1 } else { PackIdx }
            L := State.Hud.Lang
            Prof := State.Profile
            if (IsTrackPackUnlocked(Prof, SafePack) = false):
                Cost := GetTrackPackCost(SafePack)
                if (Prof.Coins < Cost):
                    Need := Cost - Prof.Coins
                    ReqStages := GetTrackPackUnlockStages(SafePack)
                    State.Hud.ShowToast(
                        Tr(L, "COPA BLOQUEADA", "CUP LOCKED"),
                        F_NeedOrStages(Need, ReqStages),
                        2,
                        3.0
                    )
                    return
                UnlockBit := GetTrackPackUnlockBit(SafePack)
                NewMask := MarkTutorialBitSeen(Prof.SeenTutorialMask, UnlockBit)
                UpdatedProf := CloneProfile(
                    Prof,
                    Prof.Coins - Cost,
                    Prof.TotalStagesCleared,
                    Prof.HighestLevelCleared,
                    Prof.SpeedLevel,
                    Prof.TurboLevel,
                    Prof.ControlLevel,
                    Prof.TricksLevel,
                    Prof.SportBikeUnlocked,
                    Prof.SelectedBikeKind,
                    Prof.SelectedRiderIdx,
                    Prof.UseTeamUniform,
                    NewMask,
                    Prof.LevelRecords
                )
                set State.Profile = UpdatedProf
                SavePlayerProfile(Player, UpdatedProf)
                PlaySfxForPlayer(Player, TrickLandingSfx)

            set State.PickedPackIdx = SafePack
            set State.PickedShuffle = false
            SavePlayerTrackPackPref(Player, SafePack)
            CloseGarageForPlayer(State)
            IsSolo := if (GetIsMultiplayerNow()?) { false } else { true }
            if (ModeSwitchActive? or (StageTransitionActive? and IsSolo?)):
                return
            # Alone, the new cup goes on at the same level. With more players it is a new championship.
            RequestTrackChange(
                Player,
                State,
                track_change{
                    PackIdx := SafePack,
                    LockMode := IsArchetypeLocked,
                    ArchIdx := GetArchetypeIndex(ActiveArchetype),
                    StageLevel := if (IsSolo?) { ActiveStageLevel } else { 1 }
                }
            )
            if (IsSolo?):
                State.Hud.ShowToast(
                    GetTrackPackName(SafePack),
                    Tr(L, "¡Nuevos circuitos cargados para todos los modos!", "Fresh track layouts loaded for every mode!"),
                    1,
                    3.0
                )

    HandleGarageShuffleTracks<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            L := State.Hud.Lang
            PlaySfxForPlayer(Player, TrickLandingSfx)
            CloseGarageForPlayer(State)
            IsSolo := if (GetIsMultiplayerNow()?) { false } else { true }
            if (ModeSwitchActive? or (StageTransitionActive? and IsSolo?)):
                return
            RequestTrackChange(
                Player,
                State,
                track_change{
                    PackIdx := State.PickedPackIdx,
                    IsShuffle := true,
                    IsNewShuffle := true,
                    LockMode := IsArchetypeLocked,
                    ArchIdx := GetArchetypeIndex(ActiveArchetype),
                    StageLevel := if (IsSolo?) { ActiveStageLevel } else { 1 }
                }
            )
            if (IsSolo?):
                State.Hud.ShowToast(
                    GetActivePackHudLabel(L),
                    Tr(L, "¡Escenario regenerado con nuevos obstáculos y curvas!", "Stage rebuilt with fresh obstacles and curves!"),
                    1,
                    3.0
                )

    HandleQuickRespawnCheckpoint<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            CloseGarageForPlayer(State)
            if (State.Finished? or State.IsCountdown? or StageTransitionActive? or ModeSwitchActive?):
                return
            if:
                TrackGen := Entity.GetComponent[track_generator_component]
                Char := Player.GetFortCharacter[]
            then:
                set State.IsInVerticalLoop = false
                TrackData := TrackGen.GetTrackData()
                if (TrackData.Archetype <> track_archetype.AlpineTrials):
                    ForceStopTrialsSideCamera(Player, State)
                NowTime := GetSimulationElapsedTime()
                HandleFallRespawn(Player, Char, State, TrackData, NowTime, false)

    HandleQuickRestartStage<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            CloseGarageForPlayer(State)
            if (StageTransitionActive? or ModeSwitchActive?):
                return
            if:
                TrackGen := Entity.GetComponent[track_generator_component]
                Char := Player.GetFortCharacter[]
            then:
                TrackData := TrackGen.GetTrackData()
                ForceStopTrialsSideCamera(Player, State)
                State.ResetForNewStage()
                AssignPreferredBikeIfAtOrigin(Player, State)
                if (GetIsMultiplayerNow() = false):
                    TrackGen.ResetAllCheckpointVisuals()
                RefreshPlayerObjectivePulse(Player, State, TrackData)
                # Clear launch straight ahead of origin bike spawners (max.x = 460) and before Start Arch (x = 1080).
                OriginPos := vector3{Forward := 640.0, Left := ComputeOriginSlotLeft(State.SlotIndex), Up := 1595.0}
                OriginRot := MakeHorizontalDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0})
                set State.IsStabilizing = true
                spawn { StabilizeRespawnPose(Player, Char, State, OriginPos, OriginRot, OriginExitSpeedCm, true, true) }
                State.Hud.ShowToast(
                    Tr(State.Hud.Lang, "ETAPA REINICIADA  ·  0 FALLOS", "STAGE RESTARTED  ·  0 FAULTS"),
                    if (StageStartTime >= 0.0) { V_ClockGoesOn } else { Tr(State.Hud.Lang, "Cronómetro a cero · ¡a por la Medalla Platino!", "Timer reset · go for the Platinum Medal!") },
                    1,
                    2.6
                )

    SwitchStageModeAsync<private>(
        TrackGen:track_generator_component,
        Playspace:fort_playspace,
        NewSeed:int,
        TargetLevel:int,
        LockMode:logic,
        ChosenArch:track_archetype
    )<suspends>:void =
        set IsArchetypeLocked = LockMode
        # Another cup or mode, or the same one from the start, is another championship.
        set CupEntries = array{}
        set LockedArchetype = ChosenArch
        RecordCupIdx := if (IsCustomShuffleActive?) { TrackPackCount } else { ActivePackIdx }
        IsShowcase := if (NewSeed = ShowcaseTrackSeed) { true } else { false }
        # The showcase track belongs to no cup or mode: keys below MinRecordKey are never listed.
        set RecordKeyBase = if (IsShowcase?) { 0 } else { MakeRecordKeyBase(RecordCupIdx, LockMode, GetArchetypeIndex(ChosenArch)) }

        for (P -> St : PlayerStates):
            ForceStopTrialsSideCamera(P, St)
            CloseGarageForPlayer(St)
            LoadArchName := if (IsShowcase?) { T_WelcomeRide } else { FindText(GetArchetypeCatalogName(GetArchetypeIndex(ChosenArch))) }
            St.Hud.ShowToast(
                Tr(St.Hud.Lang, "CONSTRUYENDO PISTA...", "BUILDING TRACK..."),
                if (LockMode?) { F_Loading(LoadArchName) } else { F_LoadingMix(TargetLevel) },
                0,
                2.4
            )

        TrackGen.RebuildTrackWithMode(NewSeed, TargetLevel, LockMode, ChosenArch, GetRunningCupIdx())
        NewTrack := TrackGen.GetTrackData()
        set ActiveStageLevel = NewTrack.DifficultyLevel
        set ActiveSurfaceType = NewTrack.SurfaceType
        set ActiveArchetype = NewTrack.Archetype
        SyncStageDevices(NewTrack)
        ArchSig := GetArchetypeIndex(NewTrack.Archetype)
        set LastSyncedTrackSig = NewTrack.Seed * 10000 + NewTrack.DifficultyLevel * 10 + ArchSig

        IsTrialsNow := if (NewTrack.Archetype = track_archetype.AlpineTrials) { true } else { false }
        Players := Playspace.GetPlayers()
        SendStrayBikesHome()
        PrepareStageStart(Players)
        var SlotIdx:int = 0
        for (P : Players):
            if (State := PlayerStates[P]):
                ForceStopTrialsSideCamera(P, State)
                State.EndWelcomeLoanIfRaced()
                State.ResetForNewStage()
                set State.CupResults = array{}
                if (Rec := FindLevelRecord(State.Profile, RecordKeyBase + TargetLevel)?):
                    set State.BestStageTime = Rec.BestTimeSec
                else:
                    set State.BestStageTime = 0.0
                RefreshPlayerObjectivePulse(P, State, NewTrack)
                if (IsTrialsNow?):
                    TrialsSub := Tr(State.Hud.Lang, "Sube a la moto y avanza por la SALIDA para activar la cámara 2.5D · 0 fallos = Oro", "Get on the bike and ride through START to switch to the 2.5D camera · 0 faults = Gold")
                    State.Hud.ShowToast(
                        Tr(State.Hud.Lang, "TRIALS ALPINO 2.5D", "ALPINE TRIALS 2.5D"),
                        TrialsSub,
                        3,
                        4.6
                    )
                else:
                    State.Hud.ShowToast(
                        F_ArchLevel(FindText(NewTrack.ArchetypeName), TargetLevel),
                        F_SurfaceGo(FindText(NewTrack.SurfaceName)),
                        1,
                        3.6
                    )
            if (Char := P.GetFortCharacter[]):
                GridSlot := if (StSlot := PlayerStates[P]) { StSlot.SlotIndex } else { SlotIdx }
                LeftOffset := ComputeOriginSlotLeft(GridSlot)
                OriginPos := vector3{Forward := 640.0, Left := LeftOffset, Up := 1595.0}
                OriginRot := MakeHorizontalDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0})
                if (State := PlayerStates[P]):
                    if (ShouldLockPlayerControls(State) = false):
                        spawn { RunStartCountdownAsync(P, State, OriginPos, OriginRot) }
                else:
                    TryTeleportBikeOrChar(Char, OriginPos, OriginRot)
            set SlotIdx += 1

        set ModeSwitchActive = false

    HandleGarageUpgrade<override>(Player:player, StatKind:int):void =
        if (State := PlayerStates[Player]):
            Prof := State.Profile
            CurLv := if (StatKind = 0):
                Prof.SpeedLevel
            else if (StatKind = 1):
                Prof.TurboLevel
            else if (StatKind = 2):
                Prof.ControlLevel
            else:
                Prof.TricksLevel

            Cost := GetUpgradeCost(StatKind, CurLv)
            if (CurLv >= 3 or Cost <= 0):
                State.Hud.ShowToast(Tr(State.Hud.Lang, "MEJORA AL MÁXIMO", "UPGRADE MAXED"), Tr(State.Hud.Lang, "Esta característica ya está en Nivel 3/3.", "This stat is already at level 3/3."), 0, 2.0)
                return
            if (Prof.Coins < Cost):
                Need := Cost - Prof.Coins
                State.Hud.ShowToast(Tr(State.Hud.Lang, "MONEDAS INSUFICIENTES", "NOT ENOUGH COINS"), F_NeedEarn(Need), 2, 2.2)
                return

            NewSpeed := if (StatKind = 0) { Prof.SpeedLevel + 1 } else { Prof.SpeedLevel }
            NewTurbo := if (StatKind = 1) { Prof.TurboLevel + 1 } else { Prof.TurboLevel }
            NewControl := if (StatKind = 2) { Prof.ControlLevel + 1 } else { Prof.ControlLevel }
            NewTricks := if (StatKind = 3) { Prof.TricksLevel + 1 } else { Prof.TricksLevel }

            TutBit := if (StatKind = 0) { 1 } else if (StatKind = 1) { 2 } else if (StatKind = 2) { 4 } else { 8 }
            NewMask := MarkTutorialBitSeen(Prof.SeenTutorialMask, TutBit)

            UpdatedProf := CloneProfile(
                Prof,
                Prof.Coins - Cost,
                Prof.TotalStagesCleared,
                Prof.HighestLevelCleared,
                NewSpeed,
                NewTurbo,
                NewControl,
                NewTricks,
                Prof.SportBikeUnlocked,
                Prof.SelectedBikeKind,
                Prof.SelectedRiderIdx,
                Prof.UseTeamUniform,
                NewMask,
                Prof.LevelRecords
            )
            set State.Profile = UpdatedProf
            SavePlayerProfile(Player, UpdatedProf)
            PlaySfxForPlayer(Player, TrickLandingSfx)

            L := State.Hud.Lang
            if (StatKind = 0):
                State.Hud.ShowUnlockTutorial(
                    F_Engine(NewSpeed),
                    F_TurboTop(NewSpeed * 2),
                    Tr(L, "En Multijugador se aplica equilibrio competitivo para carreras justas.", "In multiplayer a balance cap keeps races fair."),
                    4.2
                )
            else if (StatKind = 1):
                State.Hud.ShowUnlockTutorial(
                    F_Nitro(NewTurbo),
                    Tr(L, "PULSA [Q] · MANDO [B / ○] CON 25% O MÁS DE CARGA", "PRESS [Q] · GAMEPAD [B / ○] WITH 25% CHARGE OR MORE"),
                    Tr(L, "Se recarga al conducir, cruzar arcos (+28%) y aterrizar acrobacias.", "Recharges while riding, through gates (+28%) and by landing stunts."),
                    4.4
                )
            else if (StatKind = 2):
                State.Hud.ShowUnlockTutorial(
                    F_Control(NewControl),
                    Tr(L, "PENALIZACIÓN POR FALLO REDUCIDA Y RECUPERACIÓN ULTRARRÁPIDA", "SMALLER FAULT PENALTY AND ULTRA-FAST RECOVERY"),
                    Tr(L, "Tus reapariciones en checkpoints se estabilizan más rápido.", "Your checkpoint respawns stabilise faster."),
                    4.2
                )
            else:
                NewTrickInfo := GetTrickInfo(NewTricks + 1)
                State.Hud.ShowUnlockTutorial(
                    F_NewStunt(FindText(NewTrickInfo(0))),
                    Tr(L, "PULSA [CLICK DER / L2] EN EL AIRE PARA ENCADENAR COMBOS", "PRESS [RIGHT CLICK / L2] IN THE AIR TO CHAIN COMBOS"),
                    Tr(L, "Aterriza limpio para multiplicar puntos, monedas y recargar Turbo.", "Land clean to multiply points and coins and recharge Turbo."),
                    4.6
                )

            set State.Garage.NextFocusUpgradeIdx = StatKind
            OpenGarageForPlayer(Player, State, 0, State.Garage.ViewingLevel)

    HandleGarageBikeAction<override>(Player:player, BikeKind:int):void =
        if (State := PlayerStates[Player]):
            Prof := State.Profile
            if (BikeKind = 1 and Prof.SportBikeUnlocked = false):
                if (Prof.Coins < SportBikeUnlockCost):
                    Need := SportBikeUnlockCost - Prof.Coins
                    State.Hud.ShowToast(
                        Tr(State.Hud.Lang, "SPORT BIKE BLOQUEADA", "SPORT BIKE LOCKED"),
                        F_NeedOrLevelTwo(Need),
                        2,
                        2.6
                    )
                    return

                NewMask := MarkTutorialBitSeen(Prof.SeenTutorialMask, 16)
                UnlockedProf := CloneProfile(
                    Prof,
                    Prof.Coins - SportBikeUnlockCost,
                    Prof.TotalStagesCleared,
                    Prof.HighestLevelCleared,
                    Prof.SpeedLevel,
                    Prof.TurboLevel,
                    Prof.ControlLevel,
                    Prof.TricksLevel,
                    true,
                    1,
                    Prof.SelectedRiderIdx,
                    Prof.UseTeamUniform,
                    NewMask,
                    Prof.LevelRecords
                )
                set State.Profile = UnlockedProf
                # A bike chosen in the garage replaces the one of the welcome screen.
                set State.WelcomeBikeKind = -1
                if (IsPlayerRidingVehicle(Player) = false):
                    set State.ActiveRidingBikeKind = 1
                SavePlayerProfile(Player, UnlockedProf)
                if (State.ReturnToTitleOnClose?):
                    OpenGarageForPlayer(Player, State, 0, State.Garage.ViewingLevel)
                else:
                    CloseGarageForPlayer(State)
                    AssignPreferredBikeIfAtOrigin(Player, State)
                    if (State.HasStarted = false and ShouldLockPlayerControls(State) = false):
                        spawn { FinishBikeSwapAsync(Player, State) }
                    State.Hud.ShowUnlockTutorial(
                        Tr(State.Hud.Lang, "¡SPORT BIKE DESBLOQUEADA Y EQUIPADA!", "SPORT BIKE UNLOCKED AND EQUIPPED!"),
                        Tr(State.Hud.Lang, "SALTO: [ESPACIO] · MANDO [A / ×]   —   TURBO: [Q] · MANDO [B / ○]", "JUMP: [SPACE] · GAMEPAD [A / ×]   —   TURBO: [Q] · GAMEPAD [B / ○]"),
                        Tr(State.Hud.Lang, "Velocidad extrema en Asfalto y Grand Prix Alpino. Cambia de moto en el menú: [B] · mando [↓].", "Extreme speed on Asphalt and Alpine Grand Prix. Switch bikes in the menu: [B] · gamepad [↓]."),
                        5.0
                    )
                return

            UpdatedProf := CloneProfile(
                Prof,
                Prof.Coins,
                Prof.TotalStagesCleared,
                Prof.HighestLevelCleared,
                Prof.SpeedLevel,
                Prof.TurboLevel,
                Prof.ControlLevel,
                Prof.TricksLevel,
                Prof.SportBikeUnlocked,
                BikeKind,
                Prof.SelectedRiderIdx,
                Prof.UseTeamUniform,
                Prof.SeenTutorialMask,
                Prof.LevelRecords
            )
            set State.Profile = UpdatedProf
            set State.WelcomeBikeKind = -1
            if (IsPlayerRidingVehicle(Player) = false):
                set State.ActiveRidingBikeKind = BikeKind
            SavePlayerProfile(Player, UpdatedProf)
            AssignPreferredBikeIfAtOrigin(Player, State)
            if (State.HasStarted = false and ShouldLockPlayerControls(State) = false):
                spawn { FinishBikeSwapAsync(Player, State) }
            if (State.HasStarted? and State.ActiveRidingBikeKind <> BikeKind):
                # Mid-race the bike under the rider does not change: say when it will.
                State.Hud.ShowToast(
                    F_BikeNext(GetBikeDisplayName(BikeKind)),
                    Tr(State.Hud.Lang, "¿La quieres ya? Pulsa REINICIAR ETAPA en este menú.", "Want it now? Press RESTART STAGE in this menu."),
                    0,
                    3.6
                )
            else:
                State.Hud.ShowToast(
                    F_BikeEquipped(GetBikeDisplayName(BikeKind)),
                    Tr(State.Hud.Lang, "Tu moto preferida queda guardada para las siguientes etapas.", "Your favourite bike is saved for the next stages."),
                    1,
                    2.2
                )
            OpenGarageForPlayer(Player, State, 0, State.Garage.ViewingLevel)

    HandleGarageRiderPick<override>(Player:player, RiderIdx:int):void =
        if (State := PlayerStates[Player]):
            SafeIdx := if (RiderIdx < 0) { 0 } else if (RiderIdx > 5) { 5 } else { RiderIdx }
            Prof := State.Profile
            UpdatedProf := CloneProfile(
                Prof,
                Prof.Coins,
                Prof.TotalStagesCleared,
                Prof.HighestLevelCleared,
                Prof.SpeedLevel,
                Prof.TurboLevel,
                Prof.ControlLevel,
                Prof.TricksLevel,
                Prof.SportBikeUnlocked,
                Prof.SelectedBikeKind,
                SafeIdx,
                true,
                Prof.SeenTutorialMask,
                Prof.LevelRecords
            )
            set State.Profile = UpdatedProf
            SavePlayerProfile(Player, UpdatedProf)

            if (Showcase := RiderShowcases[SafeIdx]):
                Showcase.PlayEmote()

            # Immediately swap the player's actual visible character model to the chosen rider's Disguise!
            ApplyRiderDisguise(Player, SafeIdx, true)

            State.Hud.ShowToast(
                F_RiderEquipped(GetRiderName(SafeIdx)),
                F_Specialty(GetRiderSpecialty(SafeIdx)),
                1,
                2.8
            )
            if (State.Garage.IsOpen?):
                OpenGarageForPlayer(Player, State, 1, State.Garage.ViewingLevel)

    HandleGarageUniformToggle<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            Prof := State.Profile
            NextUniform := if (Prof.UseTeamUniform?) { false } else { true }
            UpdatedProf := CloneProfile(
                Prof,
                Prof.Coins,
                Prof.TotalStagesCleared,
                Prof.HighestLevelCleared,
                Prof.SpeedLevel,
                Prof.TurboLevel,
                Prof.ControlLevel,
                Prof.TricksLevel,
                Prof.SportBikeUnlocked,
                Prof.SelectedBikeKind,
                Prof.SelectedRiderIdx,
                NextUniform,
                Prof.SeenTutorialMask,
                Prof.LevelRecords
            )
            set State.Profile = UpdatedProf
            SavePlayerProfile(Player, UpdatedProf)
            ApplyRiderDisguise(Player, Prof.SelectedRiderIdx, NextUniform)
            OpenGarageForPlayer(Player, State, 1, State.Garage.ViewingLevel)

    # =========================================================================
    # PHASE 5 TITLE SCREEN DELEGATE (Play Arcade Mix, menu shortcuts, ES/EN, Exit)
    # =========================================================================

    # True while the player is in the front-end Title Screen flow (startup lock, Title Screen,
    # or Garage/Riders/Records opened from the Title Screen). Controls must only answer to the menu.
    ShouldLockPlayerControls<private>(State:player_race_state)<reads>:logic =
        if (State.IsCountdown? or State.Title.IsOpen? or State.HasOpenedStartModeMenu = false or (State.Garage.IsOpen? and State.ReturnToTitleOnClose?)):
            true
        else:
            false

    # Dismounts the player from any motorcycle (when requested) and freezes character movement,
    # turning, falling and emotes via PutInStasis so gameplay cannot run behind the menu.
    LockPlayerForMenu<private>(Player:player, State:player_race_state, ForceDismount:logic):void =
        if (Char := Player.GetFortCharacter[]):
            var DidDismount:logic = false
            if (ForceDismount?, Bike := Char.GetVehicle[]):
                if (Bike.RemoveAgent[Player]):
                    set DidDismount = true
            Char.PutInStasis(stasis_args{
                AllowTurning := false,
                AllowFalling := State.IsCountdown, # lands on the deck after the teleport to the Origin
                AllowEmotes := false
            })
            set State.IsCharInStasis = true
            set State.NeedsStasisReapply = DidDismount

    # Restores normal character/vehicle controls cleanly once the front-end menu closes.
    UnlockPlayerFromMenu<private>(Player:player, State:player_race_state):void =
        if (State.IsCharInStasis? or State.NeedsStasisReapply?):
            if (Char := Player.GetFortCharacter[]):
                Char.ReleaseFromStasis()
            set State.IsCharInStasis = false
            set State.NeedsStasisReapply = false

    # Per-tick safety guard: guarantees a locked player stays off bikes and in stasis (even across
    # late spawn or vehicle exit transitions), and releases stasis immediately once unlocked.
    SyncMenuControlLockForPlayer<private>(Player:player, State:player_race_state):void =
        if (ShouldLockPlayerControls(State)?):
            if (Char := Player.GetFortCharacter[]):
                if (Char.GetVehicle[]):
                    LockPlayerForMenu(Player, State, true)
                else if (State.IsCharInStasis = false or State.NeedsStasisReapply?):
                    LockPlayerForMenu(Player, State, false)
        else if (State.IsCharInStasis? or State.NeedsStasisReapply?):
            UnlockPlayerFromMenu(Player, State)

    # Turns a rider on foot towards the road, looking level. The bike keeps the view the rider had when getting on,
    # and with the view up or to one side it veers off as soon as the throttle opens.
    FaceRoadAtOrigin<private>(Player:player, State:player_race_state):void =
        if (Char := Player.GetFortCharacter[], not Char.GetVehicle[]):
            StartPos := vector3{Forward := 640.0, Left := ComputeOriginSlotLeft(State.SlotIndex), Up := 1595.0}
            StartRot := MakeHorizontalDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0})
            if (Char.TeleportTo[StartPos, StartRot]) {}

    # After ReleaseFromStasis: turns the rider towards the road and gets them on the bike. The second try is for a
    # vehicle entry that was still waiting for the release to settle.
    MountPreferredBikeAfterUnlockAsync<private>(Player:player, State:player_race_state)<suspends>:void =
        Sleep(0.08)
        for (Try := 0..2):
            if (IsRaceActive? and ShouldLockPlayerControls(State) = false and State.HasStarted = false and IsPlayerRidingVehicle(Player) = false):
                FaceRoadAtOrigin(Player, State)
                Sleep(0.1)
                AssignPreferredBikeIfAtOrigin(Player, State)
                Sleep(0.25)
        if (Char := Player.GetFortCharacter[], not Char.GetVehicle[], IsRaceActive? and ShouldLockPlayerControls(State) = false and State.HasStarted = false and State.IsStabilizing = false):
            set State.IsStabilizing = true
            _Mounted := EnsurePlayerMountedOnBike(Player, Char, State, false)
            set State.IsStabilizing = false
        if (Char := Player.GetFortCharacter[]):
            ZzPrintView(Char)

    OpenTitleForPlayer<private>(Player:player, State:player_race_state, ViewIdx:int):void =
        set State.ReturnToTitleOnClose = false
        set State.IsTurboActive = false
        ForceStopTrialsSideCamera(Player, State)
        LockPlayerForMenu(Player, State, true)
        IsSolo := if (GetIsMultiplayerNow()?) { false } else { true }
        Lang := GetPlayerLanguage(Player)
        set State.Title.MusicOn = State.MusicOn
        set State.Title.SfxOn = State.SfxOn
        State.Hud.SetHudVisible(false)
        SetMinimapVisible(Player, false)
        PickLabel := if (State.PickedShuffle?) { F_FreestyleNumber(CustomShuffleCounter) } else { GetTrackPackName(State.PickedPackIdx) }
        State.Title.Open(State.Profile, Lang, IsSolo, ViewIdx, State.PickedPackIdx, State.PickedShuffle, PickLabel, State.MusicPref)
        State.Garage.Close()

    CloseTitleForPlayer<private>(State:player_race_state):void =
        State.Title.Close()
        UnlockPlayerFromMenu(State.OwnerPlayer, State)
        State.Hud.SetHudVisible(true)
        SetMinimapVisible(State.OwnerPlayer, true)
        if (State.IsFirstSongConfirmed = false):
            set State.IsFirstSongConfirmed = true
            set State.ActivePlayingTrackIdx = -1
            SyncMusicForPlayer(State.OwnerPlayer, State.MusicOn)

    # With more players, PLAY joins the stage being raced. Only another cup needs a vote.
    HandleTitlePlayArcade<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            if (IsVoteActive?):
                ShowNotice(Player, State, V_VoteBusy, V_VoteBusyD)
                return
            if (GetIsMultiplayerNow()?):
                if (IsCupChoicePending = false, IsPickRunning(State)?):
                    JoinRunningCup(Player, State)
                else:
                    RequestTrackChange(Player, State, track_change{PackIdx := State.PickedPackIdx, IsShuffle := State.PickedShuffle})
                return
            CloseTitleForPlayer(State)
            if (ModeSwitchActive? or StageTransitionActive?):
                return
            set IsCupChoicePending = false
            set ActivePackIdx = State.PickedPackIdx
            set IsCustomShuffleActive = State.PickedShuffle
            TargetSeed := ComputeStartSeedForCurrentPack(0, false)
            AlreadyMatchingSeed := if (TrackGen := Entity.GetComponent[track_generator_component], TrackGen.GetTrackData().Seed = TargetSeed) { true } else { false }
            if (IsArchetypeLocked = false and ActiveStageLevel = 1 and State.HasStarted = false and AlreadyMatchingSeed?):
                # Already on Arcade Mix stage 1 for this Track Pack: seat the player on their bike straight away.
                spawn { MountPreferredBikeAfterUnlockAsync(Player, State) }
                Lang := GetPlayerLanguage(Player)
                State.Hud.ShowToast(
                    JoinDot(Raw("ARCADE MIX"), GetActivePackHudLabel(Lang)),
                    Tr(Lang, "¡Acelera y cruza la SALIDA!", "Throttle up and cross the START!"),
                    1,
                    3.0
                )
            else:
                HandleModeSelectArcadeMix(Player)

    # Leaves the menu and goes to the stage of the others, which already counts for the points of this player.
    JoinRunningCup<private>(Player:player, State:player_race_state):void =
        CloseTitleForPlayer(State)
        IsUnderWay := if (CupEntries.Length > 0 or IsStageRunning()?) { true } else { false }
        if (ModeSwitchActive = false and StageTransitionActive = false):
            SeatRiderFromMenu(Player, State)
        if (IsUnderWay?):
            State.Hud.ShowToast(V_Joined, V_JoinedD, 1, 3.0)

    # True while the player is in a full-screen menu and not at the start or on the track.
    IsInFrontMenu<private>(State:player_race_state)<reads>:logic =
        if (State.Title.IsOpen? or State.HasOpenedStartModeMenu = false or (State.Garage.IsOpen? and State.ReturnToTitleOnClose?)):
            true
        else:
            false

    GetRiderStartTime<private>(NowTime:float)<reads>:float =
        if (StageStartTime >= 0.0) { StageStartTime } else { NowTime }

    # After the menu: straight to the bike when alone, and to the common start with more players.
    SeatRiderFromMenu<private>(Player:player, State:player_race_state):void =
        if (GetIsMultiplayerNow()? or StageStartTime >= 0.0):
            JoinCommonStart(Player, State)
        else:
            spawn { MountPreferredBikeAfterUnlockAsync(Player, State) }

    # Everybody starts at once. The first one to leave the menu waits a little for the others, and who comes when
    # the clock is already running starts right away.
    JoinCommonStart<private>(Player:player, State:player_race_state):void =
        NowTime := GetSimulationElapsedTime()
        var IsAnyoneInMenu:logic = false
        var EarliestStart:float = -1.0
        for (P -> St : PlayerStates):
            if (P <> Player, IsInFrontMenu(St)?):
                set IsAnyoneInMenu = true
            if (St.HasStarted?):
                if (EarliestStart < 0.0 or St.StartSimTime < EarliestStart):
                    set EarliestStart = St.StartSimTime
        ShortStart := NowTime + StartSettleSec + IntToFloat(StartCountdownSeconds)
        if (StageStartTime < 0.0):
            if (EarliestStart >= 0.0):
                set StageStartTime = EarliestStart
            else if (IsAnyoneInMenu?):
                set StageStartTime = NowTime + MenuWaitSec
            else:
                set StageStartTime = ShortStart
        else if (IsAnyoneInMenu = false and StageStartTime > ShortStart):
            set StageStartTime = ShortStart
        if (StageStartTime > NowTime + 1.0):
            StartCountdownAtOrigin(Player, State)
            # A rider who was waiting alone on the bike starts with the others.
            for (P -> St : PlayerStates):
                if (P <> Player, St.HasStarted = false, ShouldLockPlayerControls(St) = false):
                    StartCountdownAtOrigin(P, St)
        else:
            # The countdown left over from the end of a cup must not hold this rider.
            set State.CountdownRunId += 1
            set State.IsCountdown = false
            set State.IsStabilizing = false
            spawn { MountPreferredBikeAfterUnlockAsync(Player, State) }

    StartCountdownAtOrigin<private>(Player:player, State:player_race_state):void =
        OriginPos := vector3{Forward := 640.0, Left := ComputeOriginSlotLeft(State.SlotIndex), Up := 1595.0}
        OriginRot := MakeHorizontalDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0})
        spawn { RunStartCountdownAsync(Player, State, OriginPos, OriginRot) }

    # A new stage is ready: with more players, its clock starts for everybody at the same time.
    PrepareStageStart<private>(Players:[]player):void =
        set StageStartTime = -1.0
        if (Players.Length > 1):
            for (P : Players, State := PlayerStates[P]):
                if (IsInFrontMenu(State) = false):
                    set StageStartTime = GetSimulationElapsedTime() + StartSettleSec + IntToFloat(StartCountdownSeconds)

    # The player has left the island: free the place and stop everything that was running for them.
    OnPlayerRemoved<private>(Player:player):void =
        if (State := PlayerStates[Player]):
            set State.CountdownRunId += 1
            set State.TurboRunId += 1
            set State.TrialsCamGen += 1
            set State.ShowroomRunId += 1
            set State.IsTurboActive = false
            set State.HasTrialsCameraActive = false
            State.Title.Close()
            State.Garage.Close()
            if (Card := State.VoteCard?):
                Card.Close()
            State.Hud.Dispose()
            var OtherStates:[player]player_race_state = map{}
            for (P -> St : PlayerStates):
                if (P <> Player):
                    if (set OtherStates[P] = St) {}
            set PlayerStates = OtherStates
            for (Entry : CupEntries, Entry.Rider = Player):
                set Entry.HasLeft = true
            for (P -> St : PlayerStates):
                St.Hud.ShowToast(F_LeftGame(Player), Raw(""), 0, 2.4)
            SendStrayBikesHome()

    # Welcome screen: straight to the bike. It never changes the track, so a newcomer joins the race of the others.
    HandleWelcomePlay<override>(Player:player, BikeKind:int):void =
        if (State := PlayerStates[Player]):
            if (IsVoteActive?):
                ShowNotice(Player, State, V_VoteBusy, V_VoteBusyD)
                return
            set State.WelcomeBikeKind = BikeKind
            # The choice stays for the next stages. The Sport Bike on loan is not saved.
            Prof := State.Profile
            CanSaveBike := if (BikeKind = 0 or Prof.SportBikeUnlocked?) { true } else { false }
            if (CanSaveBike? and Prof.SelectedBikeKind <> BikeKind):
                ChosenProf := CloneProfile(
                    Prof,
                    Prof.Coins,
                    Prof.TotalStagesCleared,
                    Prof.HighestLevelCleared,
                    Prof.SpeedLevel,
                    Prof.TurboLevel,
                    Prof.ControlLevel,
                    Prof.TricksLevel,
                    Prof.SportBikeUnlocked,
                    BikeKind,
                    Prof.SelectedRiderIdx,
                    Prof.UseTeamUniform,
                    Prof.SeenTutorialMask,
                    Prof.LevelRecords
                )
                set State.Profile = ChosenProf
                SavePlayerProfile(Player, ChosenProf)
            CloseTitleForPlayer(State)
            SetShowroomOn(Player, State, false)
            L := State.Hud.Lang
            # With more players and nothing raced yet, the cup is chosen first. Alone, the opening track comes first.
            if (GetIsMultiplayerNow()?, ModeSwitchActive = false, CupEntries.Length = 0, IsStageRunning() = false):
                set IsCupChoicePending = true
                OpenTitleForPlayer(Player, State, CupsViewIdx)
            else if (ModeSwitchActive?):
                # The countdown of SwitchStageModeAsync puts the rider on the bike as soon as the track is ready.
                State.Hud.ShowToast(
                    Tr(L, "PREPARANDO LA PISTA...", "GETTING THE TRACK READY..."),
                    Tr(L, "Empiezas en unos segundos", "You start in a few seconds"),
                    0,
                    3.0
                )
            else if (StageTransitionActive = false):
                SeatRiderFromMenu(Player, State)
                State.Hud.ShowToast(
                    Tr(L, "¡A CORRER!", "LET'S RIDE!"),
                    Tr(L, "¡Acelera y cruza la SALIDA!", "Throttle up and cross the START!"),
                    1,
                    3.0
                )

    # Builds the showcase track behind the welcome screen, so it is ready when the player presses PLAY.
    PrepareShowcaseAsync<private>()<suspends>:void =
        if (ModeSwitchActive? or StageTransitionActive? or GetIsMultiplayerNow()?):
            return
        if:
            Playspace := Entity.GetPlayspaceForEntity[]
            TrackGen := Entity.GetComponent[track_generator_component]
        then:
            set ModeSwitchActive = true
            # Two builds at the same time would mix their pieces: wait for the one of the session start.
            var WaitedSec:float = 0.0
            loop:
                IsReady := if (TrackGen.GetIsRebuilding() = false and TrackGen.GetTrackData().ControlPoints.Length >= 4) { true } else { false }
                if (IsReady? or WaitedSec >= 20.0 or not IsRaceActive?):
                    break
                Sleep(0.1)
                set WaitedSec += 0.1
            if (IsRaceActive?):
                SwitchStageModeAsync(TrackGen, Playspace, ShowcaseTrackSeed, 1, true, track_archetype.AlpineForest)
            else:
                set ModeSwitchActive = false

    # Phase 5.2/5.3 gallery: card 0 = Arcade Mix, cards 1..9 = archetype catalog index 0..8.
    HandleTitlePlayMode<override>(Player:player, CardIdx:int):void =
        if (State := PlayerStates[Player]):
            if (GetIsMultiplayerNow() = false):
                if (CardIdx <= 0):
                    HandleTitlePlayArcade(Player)
                else:
                    CloseTitleForPlayer(State)
                    HandleModeSelectArchetype(Player, CardIdx - 1)
            else:
                # The menu stays open during the vote.
                ArchIdx := CardIdx - 1
                IsSameMode := if (CardIdx <= 0):
                    if (IsArchetypeLocked = false) { true } else { false }
                else if (IsArchetypeLocked? and GetArchetypeIndex(LockedArchetype) = ArchIdx):
                    true
                else:
                    false
                if (IsSameMode? and IsPickRunning(State)?):
                    HandleTitlePlayArcade(Player)
                else if (CardIdx <= 0):
                    RequestTrackChange(Player, State, track_change{PackIdx := State.PickedPackIdx, IsShuffle := State.PickedShuffle})
                else:
                    RequestTrackChange(Player, State, track_change{PackIdx := State.PickedPackIdx, IsShuffle := State.PickedShuffle, LockMode := true, ArchIdx := ArchIdx})

    # Visual Cups gallery: unlocks via coins (or uses already-unlocked Cup) and either stays on the card or launches directly.
    HandleTitleSelectPack<override>(Player:player, PackIdx:int, PlayAfter:logic):void =
        if (State := PlayerStates[Player]):
            SafePack := if (PackIdx < 0) { 0 } else if (PackIdx >= TrackPackCount) { TrackPackCount - 1 } else { PackIdx }
            L := GetPlayerLanguage(Player)
            Prof := State.Profile
            if (IsTrackPackUnlocked(Prof, SafePack) = false):
                Cost := GetTrackPackCost(SafePack)
                if (Prof.Coins < Cost):
                    Need := Cost - Prof.Coins
                    ReqStages := GetTrackPackUnlockStages(SafePack)
                    State.Hud.ShowToast(
                        Tr(L, "COPA BLOQUEADA", "CUP LOCKED"),
                        F_NeedOrStages(Need, ReqStages),
                        2,
                        3.0
                    )
                    return
                UnlockBit := GetTrackPackUnlockBit(SafePack)
                NewMask := MarkTutorialBitSeen(Prof.SeenTutorialMask, UnlockBit)
                UpdatedProf := CloneProfile(
                    Prof,
                    Prof.Coins - Cost,
                    Prof.TotalStagesCleared,
                    Prof.HighestLevelCleared,
                    Prof.SpeedLevel,
                    Prof.TurboLevel,
                    Prof.ControlLevel,
                    Prof.TricksLevel,
                    Prof.SportBikeUnlocked,
                    Prof.SelectedBikeKind,
                    Prof.SelectedRiderIdx,
                    Prof.UseTeamUniform,
                    NewMask,
                    Prof.LevelRecords
                )
                set State.Profile = UpdatedProf
                SavePlayerProfile(Player, UpdatedProf)
                set State.PickedPackIdx = SafePack
                set State.PickedShuffle = false
                SavePlayerTrackPackPref(Player, SafePack)
                PlaySfxForPlayer(Player, TrickLandingSfx)
                OpenTitleForPlayer(Player, State, 3)
                return

            set State.PickedPackIdx = SafePack
            set State.PickedShuffle = false
            SavePlayerTrackPackPref(Player, SafePack)
            PlaySfxForPlayer(Player, TrickLandingSfx)
            if (PlayAfter?):
                HandleTitlePlayArcade(Player)
            else:
                OpenTitleForPlayer(Player, State, 3)

    # Cups gallery Freestyle card: closes title screen and generates a fresh random track layout immediately.
    HandleTitleShuffleTracks<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            # With more players the menu stays open during the vote.
            if (GetIsMultiplayerNow() = false):
                CloseTitleForPlayer(State)
            HandleGarageShuffleTracks(Player)

    HandleTitleOpenMenu<override>(Player:player, TabIdx:int):void =
        if (State := PlayerStates[Player]):
            set State.ReturnToTitleOnClose = true
            TargetBoardLv := if (TabIdx = 2) { ResolveInitialRecordsLevel(State.Profile, ActiveStageLevel) } else { ActiveStageLevel }
            OpenGarageForPlayer(Player, State, TabIdx, TargetBoardLv)
            State.Title.Close()

    # The radios of the three volumes that are connected.
    GetMusicRadios<private>()<reads>:[]radio_device =
        for (MaybeRadio : array{RadioMusicMin, RadioMusic, RadioMusicMax}, Radio := MaybeRadio?) { Radio }

    StopAllMusicForPlayer<private>(Player:player):void =
        for (Radio : GetMusicRadios()):
            Radio.Unregister(Player)
        for (TrackDev : MusicTrackPlayers):
            TrackDev.Stop(Player)

    # Leaves the player only in the mixer of their music volume (none for MAX).
    ApplyMusicVolume<private>(Player:player, MusicLevel:int):void =
        for (MixerIdx -> Mixer : MusicMixers):
            Mixer.Unregister(Player)
            if (MixerIdx = MusicLevel - 1):
                Mixer.Register(Player)

    SyncMusicForPlayer<private>(Player:player, EnableMusic:logic):void =
        if (State := PlayerStates[Player]):
            if (EnableMusic = false):
                StopAllMusicForPlayer(Player)
                set State.ActivePlayingTrackIdx = -1
                return
            RawIdx := State.MusicPref.SelectedTrackIdx
            TargetIdx := if (IsMusicTrackUnlocked(State.MusicPref, RawIdx)?) { RawIdx } else { 0 }
            if (State.ActivePlayingTrackIdx = TargetIdx):
                return
            StopAllMusicForPlayer(Player)
            DevIdx := GetMusicTrackAudioDeviceIdx(TargetIdx)
            LevelRadio := if (State.MusicLevel = 1) { RadioMusicMin } else if (State.MusicLevel = 3) { RadioMusicMax } else { RadioMusic }
            ApplyMusicVolume(Player, State.MusicLevel)
            if (DevIdx = -1):
                if (Radio := LevelRadio?):
                    Radio.Register(Player)
                    Radio.Play()
            else if (TrackDev := MusicTrackPlayers[DevIdx]):
                TrackDev.Play(Player)
            set State.ActivePlayingTrackIdx = TargetIdx

    # The players' songs sound at their character, so a song started before the character exists is silent.
    StartMusicWhenReadyAsync<private>(Player:player)<suspends>:void =
        var IsReady:logic = false
        var WaitedSec:float = 0.0
        loop:
            if (IsReady? or WaitedSec >= 30.0 or not IsRaceActive?):
                break
            if (Char := Player.GetFortCharacter[], Char.IsActive[]):
                set IsReady = true
            else:
                Sleep(0.25)
                set WaitedSec += 0.25
        Sleep(1.0)
        if (IsRaceActive?, State := PlayerStates[Player], State.ActivePlayingTrackIdx = -1):
            SyncMusicForPlayer(Player, State.MusicOn)

    HandleTitleSelectMusic<override>(Player:player, TrackIdx:int):void =
        if (State := PlayerStates[Player]):
            SafeIdx := if (TrackIdx < 0) { 0 } else if (TrackIdx >= MusicTrackCount) { MusicTrackCount - 1 } else { TrackIdx }
            L := GetPlayerLanguage(Player)
            CurPref := State.MusicPref
            var NextMask:int = CurPref.UnlockedMask
            if (IsMusicTrackUnlocked(CurPref, SafeIdx) = false):
                Cost := GetMusicTrackCost(SafeIdx)
                if (State.Profile.Coins < Cost):
                    Need := Cost - State.Profile.Coins
                    State.Hud.ShowToast(
                        Tr(L, "CANCIÓN BLOQUEADA", "TRACK LOCKED"),
                        F_NeedSong(Need),
                        2,
                        3.0
                    )
                    return
                UpdatedProf := ProfileAddCoins(State.Profile, -Cost)
                set State.Profile = UpdatedProf
                SavePlayerProfile(Player, UpdatedProf)
                set NextMask = MarkTutorialBitSeen(CurPref.UnlockedMask, GetMusicTrackUnlockBit(SafeIdx))
                PlaySfxForPlayer(Player, TrickLandingSfx)

            NewPref := alpine_music_pref{SelectedTrackIdx := SafeIdx, UnlockedMask := NextMask}
            set State.MusicPref = NewPref
            SavePlayerMusicPref(Player, SafeIdx, NextMask)
            set State.MusicOn = true
            set State.Title.MusicOn = true
            set State.Garage.MusicOn = true
            SavePlayerAudioPref(Player, true, State.SfxOn)
            set State.ActivePlayingTrackIdx = -1
            set State.IsFirstSongConfirmed = true
            SyncMusicForPlayer(Player, true)
            OpenTitleForPlayer(Player, State, 4)

    PlaySfxForPlayer<private>(Player:player, SfxIdx:int):void =
        if (State := PlayerStates[Player], State.SfxOn?):
            LevelPlayers := if (State.SfxLevel = 1) { SfxPlayersMin } else if (State.SfxLevel = 3) { SfxPlayersMax } else { SfxPlayersMed }
            if (Sfx := LevelPlayers[SfxIdx]):
                Sfx.Play(Player)

    # OFF -> MIN -> MED -> MAX -> OFF. A song goes on at its new volume; each volume of the radio is another device.
    ToggleMusicForPlayer<private>(Player:player, State:player_race_state):void =
        WasOn := State.MusicOn
        NewLevel := GetNextVolumeLevel(State.MusicOn, State.MusicLevel)
        NewVal := if (NewLevel > 0) { true } else { false }
        if (NewLevel > 0):
            set State.MusicLevel = NewLevel
            set State.Title.MusicLevel = NewLevel
            set State.Garage.MusicLevel = NewLevel
            SavePlayerVolumeLevels(Player, State.MusicLevel, State.SfxLevel)
        set State.MusicOn = NewVal
        set State.Title.MusicOn = NewVal
        set State.Garage.MusicOn = NewVal
        SavePlayerAudioPref(Player, State.MusicOn, State.SfxOn)
        set State.IsFirstSongConfirmed = true
        if (WasOn? and NewVal? and GetMusicTrackAudioDeviceIdx(State.ActivePlayingTrackIdx) >= 0):
            ApplyMusicVolume(Player, State.MusicLevel)
        else:
            set State.ActivePlayingTrackIdx = -1
            SyncMusicForPlayer(Player, NewVal)

    ToggleSfxForPlayer<private>(Player:player, State:player_race_state):void =
        NewLevel := GetNextVolumeLevel(State.SfxOn, State.SfxLevel)
        NewVal := if (NewLevel > 0) { true } else { false }
        if (NewLevel > 0):
            set State.SfxLevel = NewLevel
            set State.Title.SfxLevel = NewLevel
            set State.Garage.SfxLevel = NewLevel
            SavePlayerVolumeLevels(Player, State.MusicLevel, State.SfxLevel)
        set State.SfxOn = NewVal
        set State.Title.SfxOn = NewVal
        set State.Garage.SfxOn = NewVal
        SavePlayerAudioPref(Player, State.MusicOn, State.SfxOn)
        if (NewVal?):
            PlaySfxForPlayer(Player, TrickLandingSfx)

    HandleTitleToggleMusic<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            ToggleMusicForPlayer(Player, State)
            OpenTitleForPlayer(Player, State, State.Title.CurrentView)

    HandleTitleToggleSfx<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            ToggleSfxForPlayer(Player, State)
            OpenTitleForPlayer(Player, State, State.Title.CurrentView)

    HandleGarageToggleMusic<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            ToggleMusicForPlayer(Player, State)
            OpenGarageForPlayer(Player, State, State.Garage.CurrentTab, State.Garage.ViewingLevel)

    HandleGarageToggleSfx<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            ToggleSfxForPlayer(Player, State)
            OpenGarageForPlayer(Player, State, State.Garage.CurrentTab, State.Garage.ViewingLevel)

    # Minimal -> Normal -> Full -> Minimal, saved per player.
    CycleHudMode<private>(Player:player, State:player_race_state):void =
        CurrentMode := GetPlayerHudMode(Player)
        NewMode := if (CurrentMode >= 2) { 0 } else { CurrentMode + 1 }
        SavePlayerHudMode(Player, NewMode)
        State.Hud.SetHudMode(NewMode)

    HandleGarageCycleHud<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            CycleHudMode(Player, State)
            OpenGarageForPlayer(Player, State, State.Garage.CurrentTab, State.Garage.ViewingLevel)

    OnHudModeInputPressed<private>(Agent:agent):void =
        if (P := player[Agent], State := PlayerStates[P]):
            if (State.Garage.IsOpen? or State.Title.IsOpen?):
                return
            CycleHudMode(P, State)
            ModeName := GetHudModeName(State.Hud.Lang, GetPlayerHudMode(P))
            State.Hud.ShowToast(
                F_Hud(ModeName),
                Tr(State.Hud.Lang, "También se cambia en el menú", "You can also change it in the menu"),
                0,
                1.4
            )

    HandleTitleExit<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            Lang := GetPlayerLanguage(Player)
            if (GetIsMultiplayerNow()?):
                State.Hud.ShowToast(
                    Tr(Lang, "SALIR", "EXIT"),
                    Tr(Lang, "Usa ESC / Opciones > Abandonar para salir sin cerrar la partida del resto", "Use ESC / Options > Leave to quit without ending the game for others"),
                    0,
                    4.5
                )
            else if (ExitDev := ExitGameDevice?):
                CloseTitleForPlayer(State)
                ExitDev.Activate(Player)
            else:
                State.Hud.ShowToast(
                    Tr(Lang, "SALIR", "EXIT"),
                    Tr(Lang, "Usa ESC / Opciones > Abandonar", "Use ESC / Options > Leave"),
                    0,
                    4.0
                )

    HandleGarageClose<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            if (State.ReturnToTitleOnClose?):
                OpenTitleForPlayer(Player, State, 0)
            else:
                CloseGarageForPlayer(State)

    # INICIO button of the in-race Settings modal: back to the title screen.
    HandleGarageGoHome<override>(Player:player):void =
        if (State := PlayerStates[Player]):
            ForceStopTrialsSideCamera(Player, State)
            OpenTitleForPlayer(Player, State, 0)

    # Phase 5.8: hides Fortnite's native health / shield bars (bottom-left) for this player.
    # Vehicle health (1,000,000 bar) is also hidden via Alpine_HUDController (ShowVehicleDamageStatsUI=HideElement).
    HideNativeVitalsHud<private>(Player:player):void =
        if (Playspace := Entity.GetPlayspaceForEntity[]):
            Playspace.GetHUDController().HideElementsForPlayer(
                Player,
                array{
                    creative_hud_identifier_health{},
                    creative_hud_identifier_health_numbers{},
                    creative_hud_identifier_shields{},
                    creative_hud_identifier_shileds{},
                    creative_hud_identifier_shield_numbers{}
                }
            )

    # The minimap and the player counter would cover the full-screen menus.
    SetMinimapVisible<private>(Player:player, IsVisible:logic):void =
        if (Playspace := Entity.GetPlayspaceForEntity[]):
            Elements := array{creative_hud_identifier_minimap{}, creative_hud_identifier_map_prompts{}, creative_hud_identifier_player_count{}}
            if (IsVisible?):
                Playspace.GetHUDController().ResetElementsForPlayer(Player, Elements)
            else:
                Playspace.GetHUDController().HideElementsForPlayer(Player, Elements)

    # The client can still be loading its HUD when the first menu opens, and then it loses the order to hide the minimap.
    RepeatMinimapHideAsync<private>(Player:player, State:player_race_state)<suspends>:void =
        for (Try := 1..6):
            Sleep(1.0)
            if (State.Title.IsOpen?, Player.IsActive[]):
                SetMinimapVisible(Player, true)
                SetMinimapVisible(Player, false)

    CloseGarageForPlayer<private>(State:player_race_state):void =
        set State.ReturnToTitleOnClose = false
        State.Garage.Close()
        if (State.Title.IsOpen = false):
            UnlockPlayerFromMenu(State.OwnerPlayer, State)
            State.Hud.SetHudVisible(true)
            SetMinimapVisible(State.OwnerPlayer, true)

    OpenGarageForPlayer<private>(
        Player:player,
        State:player_race_state,
        TabIdx:int,
        BoardLevel:int
    ):void =
        TimeBoard := if (TB := LevelTimeBoards[RecordKeyBase + BoardLevel]) { TB } else { array{} }
        StuntBoard := if (SB := LevelStuntBoards[RecordKeyBase + BoardLevel]) { SB } else { array{} }
        IsMultiplayer := GetIsMultiplayerNow()
        ActiveArchIdx := GetArchetypeIndex(ActiveArchetype)
        State.Hud.SetHudVisible(false)
        set State.Garage.Lang = GetPlayerLanguage(Player)
        set State.Garage.MusicOn = State.MusicOn
        set State.Garage.SfxOn = State.SfxOn
        set State.Garage.HudMode = GetPlayerHudMode(Player)
        set State.Garage.RecordKeyBase = RecordKeyBase
        set State.Garage.RecordScopeLabel = GetRecordScopeLabel(State.Garage.Lang)
        State.Garage.OpenOrRefresh(
            State.Profile,
            TabIdx,
            BoardLevel,
            TimeBoard,
            StuntBoard,
            IsMultiplayer,
            IsArchetypeLocked,
            ActiveArchIdx,
            ActivePackIdx,
            IsCustomShuffleActive,
            GetActivePackHudLabel(State.Garage.Lang)
        )

    ApplyRiderDisguise<private>(Player:player, RiderIdx:int, EnableDisguise:logic):void =
        if (EnableDisguise?):
            if (RiderDisg := RiderDisguises[RiderIdx]):
                RiderDisg.ApplyDisguise(Player)
            else if (FallbackDisg := TeamUniformDisguise?):
                FallbackDisg.ApplyDisguise(Player)
        else:
            if (FirstDisg := RiderDisguises[0]):
                FirstDisg.RemoveAnyDisguise(Player)
            else if (FallbackDisg := TeamUniformDisguise?):
                FallbackDisg.RemoveAnyDisguise(Player)

    GetBikeSlotIndex<private>(SlotIndex:int, PoolLength:int)<reads>:int =
        if (PoolLength <= 0):
            0
        else if (Safe := Mod[SlotIndex, PoolLength]):
            if (Safe < 0) { 0 } else { Safe }
        else:
            0

    AllocatePlayerSlotIndex<private>(ActivePlayers:[]player):int =
        for (CandSlot := 0..3):
            var IsUsed:logic = false
            for (Other : ActivePlayers):
                if (St := PlayerStates[Other], St.SlotIndex = CandSlot):
                    set IsUsed = true
            if (IsUsed = false):
                return CandSlot
        if (Fallback := Mod[PlayerStates.Length, 4]) { Fallback } else { 0 }

    AssignPreferredBikeIfAtOrigin<private>(Player:player, State:player_race_state):void =
        if (State.HasStarted? or ShouldLockPlayerControls(State)?):
            return
        DesiredKind := if (State.WelcomeBikeKind >= 0):
            State.WelcomeBikeKind
        else if (State.Profile.SelectedBikeKind = 1 and State.Profile.SportBikeUnlocked?):
            1
        else:
            0
        if (IsPlayerRidingVehicle(Player)? and State.ActiveRidingBikeKind = DesiredKind):
            return
        # AssignDriver does nothing for a rider already seated on another bike: get off first.
        if (IsPlayerRidingVehicle(Player)?):
            ParkRiddenBike(Player)
            # Changing seats in the same tick leaves the rider and the bike out of sync, so the caller mounts
            # the new bike a moment later (StabilizeRespawnPose or FinishBikeSwapAsync).
            NewPool := if (DesiredKind = 1) { SportBikeSpawners } else { DirtBikeSpawners }
            if (NewSp := NewPool[GetBikeSlotIndex(State.SlotIndex, NewPool.Length)]):
                set State.LastBikeSpawner = option{NewSp}
            return
        if (DesiredKind = 1):
            SportIdx := GetBikeSlotIndex(State.SlotIndex, SportBikeSpawners.Length)
            if (Sp := SportBikeSpawners[SportIdx]):
                set State.LastBikeSpawner = option{Sp}
                Sp.AssignDriver(Player)
        else:
            DirtIdx := GetBikeSlotIndex(State.SlotIndex, DirtBikeSpawners.Length)
            if (Sp := DirtBikeSpawners[DirtIdx]):
                set State.LastBikeSpawner = option{Sp}
                Sp.AssignDriver(Player)

    # Takes the rider off the bike and sends it back to its spawner: with the throttle held it would
    # run away without a rider.
    ParkRiddenBike<private>(Player:player):void =
        if (Char := Player.GetFortCharacter[], OldBike := Char.GetVehicle[]):
            if (OldBike.RemoveAgent[Player]) {}
            for (OldSp : SportBikeSpawners, V := OldSp.Vehicle?, V = OldBike):
                OldSp.RespawnVehicle()
            for (OldSp : DirtBikeSpawners, V := OldSp.Vehicle?, V = OldBike):
                OldSp.RespawnVehicle()

    # Sends back to its spawner every bike left without a rider away from it. Ridden bikes are not touched.
    SendStrayBikesHome<private>():void =
        for (Sp : SportBikeSpawners):
            SendBikeHomeIfStray(Sp)
        for (Sp : DirtBikeSpawners):
            SendBikeHomeIfStray(Sp)

    SendBikeHomeIfStray<private>(Sp:vehicle_spawner_device):void =
        if:
            Bike := Sp.Vehicle?
            Bike.GetOccupants().Length = 0
            HomePos := Sp.GetTransform().Translation
            BikePos := Bike.GetTransform().Translation
            OffX := BikePos.X - HomePos.X
            OffY := BikePos.Y - HomePos.Y
            OffX * OffX + OffY * OffY > StrayBikeDistanceCm * StrayBikeDistanceCm
        then:
            Sp.RespawnVehicle()

    # Waits a moment so the rider already counts as seated on the new bike.
    SendStrayBikesHomeAsync<private>()<suspends>:void =
        Sleep(0.6)
        if (IsRaceActive? and StageTransitionActive = false and ModeSwitchActive = false):
            SendStrayBikesHome()

    # Trials stages only: card that presents Trials as a special mode. The full text shows once per player and the
    # short one after that. Returns the seconds the countdown must wait: only the first time, and never in
    # multiplayer, so that everybody starts together.
    ShowTrialsIntro<private>(Player:player, State:player_race_state):float =
        # With the title screen open the HUD is hidden and nobody would read the card.
        if (ActiveArchetype <> track_archetype.AlpineTrials or State.Title.IsOpen?):
            return 0.0
        L := State.Hud.Lang
        IsMulti := GetIsMultiplayerNow()
        IsFirstTime := if (HasSeenTutorialBit(State.Profile.SeenTutorialMask, TrialsIntroTutorialBit)?) { false } else { true }
        CameraLine := Tr(L, "Se juega de lado: la cámara cambia al cruzar la SALIDA.", "You play from the side: the camera changes when you cross the START.")
        Detail := if (IsFirstTime?):
            F_TakeSlow(CameraLine)
        else:
            CameraLine
        ExtraWaitSec := if (IsFirstTime? and IsMulti = false) { 4.0 } else { 0.0 }
        State.Hud.ShowUnlockTutorial(
            Tr(L, "MODO ESPECIAL: TRIALS", "SPECIAL MODE: TRIALS"),
            Tr(L, "AQUÍ GANA EL EQUILIBRIO, NO LA VELOCIDAD", "BALANCE WINS HERE, NOT SPEED"),
            Detail,
            ExtraWaitSec + 4.5
        )
        if (IsFirstTime?):
            Prof := State.Profile
            UpdatedProf := CloneProfile(
                Prof,
                Prof.Coins,
                Prof.TotalStagesCleared,
                Prof.HighestLevelCleared,
                Prof.SpeedLevel,
                Prof.TurboLevel,
                Prof.ControlLevel,
                Prof.TricksLevel,
                Prof.SportBikeUnlocked,
                Prof.SelectedBikeKind,
                Prof.SelectedRiderIdx,
                Prof.UseTeamUniform,
                MarkTutorialBitSeen(Prof.SeenTutorialMask, TrialsIntroTutorialBit),
                Prof.LevelRecords
            )
            set State.Profile = UpdatedProf
            SavePlayerProfile(Player, UpdatedProf)
        ExtraWaitSec

    # Calm start of a new stage: the rider waits on foot at the Origin with locked controls, reads the stage
    # name, sees the countdown and gets on the bike on the last second.
    RunStartCountdownAsync<private>(Player:player, State:player_race_state, OriginPos:vector3, OriginRot:rotation)<suspends>:void =
        set State.CountdownRunId += 1
        MyRun := State.CountdownRunId
        set State.IsCountdown = true
        set State.IsStabilizing = true
        ParkRiddenBike(Player)
        LockPlayerForMenu(Player, State, false)
        # Two teleports: the second one corrects a rider who kept sliding after getting off at full speed.
        for (Step := 0..1):
            Sleep(0.25)
            if (State.CountdownRunId = MyRun, Char := Player.GetFortCharacter[]):
                if (Char.TeleportTo[OriginPos, OriginRot]) {}
        Sleep(1.4)
        if (State.CountdownRunId = MyRun):
            Sleep(ShowTrialsIntro(Player, State))

        # With more players everybody counts down to the same moment. The last second is for getting on the bike.
        IsCommonStart := if (StageStartTime >= 0.0) { true } else { false }
        loop:
            SecondsToStart := StageStartTime - GetSimulationElapsedTime()
            if (IsCommonStart = false or IsRaceActive = false or State.CountdownRunId <> MyRun or StageStartTime < 0.0 or SecondsToStart <= 1.0):
                break
            ShownSec := if (Whole := Ceil[SecondsToStart]) { Whole } else { 1 }
            State.Hud.ShowToast(Raw("{ShownSec}"), V_StartTogether, 3, 1.2)
            Sleep(Max(SecondsToStart - IntToFloat(ShownSec - 1), 0.05))

        var Remaining:int = if (IsCommonStart?) { 0 } else { StartCountdownSeconds }
        loop:
            if (IsRaceActive = false or State.CountdownRunId <> MyRun or Remaining <= 0):
                break
            State.Hud.ShowToast(
                Raw("{Remaining}"),
                Tr(State.Hud.Lang, "¿Otra moto o piloto? Tras el ¡YA!, bájate y ve atrás: el crono espera", "Another bike or rider? After GO!, get off and walk back: the clock waits"),
                3,
                1.2
            )
            if (Remaining = 1):
                break
            Sleep(1.0)
            set Remaining -= 1

        # Cancelled by a restart or another mode: the newer flow owns the flags now.
        if (IsRaceActive = false or State.CountdownRunId <> MyRun):
            return
        set State.IsCountdown = false
        if (ShouldLockPlayerControls(State)?):
            # The title screen was opened meanwhile: it seats the rider when it closes.
            set State.IsStabilizing = false
            return
        UnlockPlayerFromMenu(Player, State)
        # The player may have moved the view while waiting.
        FaceRoadAtOrigin(Player, State)
        Sleep(0.1)
        if (State.CountdownRunId = MyRun, Char := Player.GetFortCharacter[]):
            AssignPreferredBikeIfAtOrigin(Player, State)
            StabilizeRespawnPose(Player, Char, State, OriginPos, OriginRot, OriginExitSpeedCm, true, true)
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "¡YA!", "GO!"),
                if (IsCommonStart?) { V_ClockRuns } else { Tr(State.Hud.Lang, "Cruza la SALIDA para iniciar el crono", "Cross the START to start the clock") },
                1,
                1.6
            )
            PlaySfxForPlayer(Player, CheckpointSfx)
        else if (State.CountdownRunId = MyRun):
            set State.IsStabilizing = false

    # Garage bike change on the Origin pad: makes sure the rider ends up seated on the new bike.
    FinishBikeSwapAsync<private>(Player:player, State:player_race_state)<suspends>:void =
        Sleep(0.3)
        if (Char := Player.GetFortCharacter[], not Char.GetVehicle[]):
            set State.IsStabilizing = true
            _Mounted := EnsurePlayerMountedOnBike(Player, Char, State, false)
            set State.IsStabilizing = false

    GetIsMultiplayerNow<private>()<transacts>:logic =
        if (Playspace := Entity.GetPlayspaceForEntity[]):
            if (Playspace.GetPlayers().Length > 1) { true } else { false }
        else:
            false

    # =========================================================================
    # GRAND PRIX MODULAR BLOCKS & STAGE DEVICE SYNC
    # =========================================================================

    HideAllGrandPrixProps<private>():void =
        for (P : GrandPrixStraights):
            set P.CanBeDamaged = false
            P.Hide()
        for (P : GrandPrixBridges):
            set P.CanBeDamaged = false
            P.Hide()
        for (P : GrandPrixSLeft):
            set P.CanBeDamaged = false
            P.Hide()
        for (P : GrandPrixSRight):
            set P.CanBeDamaged = false
            P.Hide()
        for (P : GrandPrixRamps):
            set P.CanBeDamaged = false
            P.Hide()
        for (P : GrandPrixLandings):
            set P.CanBeDamaged = false
            P.Hide()
        if (FinProp := GrandPrixFinish?):
            set FinProp.CanBeDamaged = false
            FinProp.Hide()

    SyncGrandPrixRoad<private>(TrackData:generated_track_data):void =
        HideAllGrandPrixProps()
        if (TrackData.Archetype <> track_archetype.AlpineGrandPrix or TrackData.ModularRoadPieces.Length = 0):
            return

        var StraightIdx:int = 0
        var BridgeIdx:int = 0
        var SLeftIdx:int = 0
        var SRightIdx:int = 0
        var RampIdx:int = 0
        var LandingIdx:int = 0

        for (Piece : TrackData.ModularRoadPieces):
            PieceXform := transform{
                Translation := Piece.Position,
                Rotation := MakeFlatYawRotation(Piece.YawRad),
                Scale := vector3{Forward := Piece.ScaleVal, Left := Piece.ScaleVal, Up := Piece.ScaleVal}
            }
            case (Piece.Kind):
                modular_road_piece_kind.Straight4x1 =>
                    if (Prop := GrandPrixStraights[StraightIdx]):
                        if (Prop.TeleportTo[PieceXform]) {}
                        Prop.Show()
                        set StraightIdx += 1
                modular_road_piece_kind.Bridge4x1 =>
                    if (Prop := GrandPrixBridges[BridgeIdx]):
                        if (Prop.TeleportTo[PieceXform]) {}
                        Prop.Show()
                        set BridgeIdx += 1
                modular_road_piece_kind.SLeft =>
                    if (Prop := GrandPrixSLeft[SLeftIdx]):
                        if (Prop.TeleportTo[PieceXform]) {}
                        Prop.Show()
                        set SLeftIdx += 1
                modular_road_piece_kind.SRight =>
                    if (Prop := GrandPrixSRight[SRightIdx]):
                        if (Prop.TeleportTo[PieceXform]) {}
                        Prop.Show()
                        set SRightIdx += 1
                modular_road_piece_kind.RampUp =>
                    if (Prop := GrandPrixRamps[RampIdx]):
                        if (Prop.TeleportTo[PieceXform]) {}
                        Prop.Show()
                        set RampIdx += 1
                modular_road_piece_kind.RampLanding =>
                    if (Prop := GrandPrixLandings[LandingIdx]):
                        if (Prop.TeleportTo[PieceXform]) {}
                        Prop.Show()
                        set LandingIdx += 1
                modular_road_piece_kind.Finishline1x1 =>
                    if (FinProp := GrandPrixFinish?):
                        if (FinProp.TeleportTo[PieceXform]) {}
                        FinProp.Show()

    HideAllTrialsProps<private>():void =
        for (P : TrialsLogProps):
            set P.CanBeDamaged = false
            P.Hide()
        for (P : TrialsStairProps):
            set P.CanBeDamaged = false
            P.Hide()

    # Lays the Dojo pillar pool as twin pine logs along the same Catmull-Rom curve the BalanceLog slabs use
    # (spline points are the slab TOP), log tops 6 cm above the deck; then dresses step-ups with half-stairs.
    SyncTrialsProps<private>(TrackData:generated_track_data):void =
        HideAllTrialsProps()
        if (TrackData.Archetype <> track_archetype.AlpineTrials):
            return
        Points := TrackData.ControlPoints
        if (Points.Length < 4):
            return

        PillarLen := 384.0
        PillarRadius := 28.7
        LogLift := 6.0
        PairOffset := 29.0
        LayRot := MakeShortestRotationBetween(
            vector3{Forward := 0.0, Left := 0.0, Up := 1.0},
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0}
        )
        var LogIdx:int = 0

        for (SpanIdx := 1..Points.Length - 3):
            if:
                P0 := Points[SpanIdx - 1]
                P1 := Points[SpanIdx]
                P2 := Points[SpanIdx + 1]
                P3 := Points[SpanIdx + 2]
            then:
                if (P1.Zone = track_zone_type.BalanceLog):
                    SpanDist := VectorDistance(P1.Position, P2.Position)
                    RawCount := if (F := Floor[SpanDist / (PillarLen - 4.0)]) { F + 1 } else { 1 }
                    for (K := 0..RawCount - 1):
                        T0 := IntToFloat(K) / IntToFloat(RawCount)
                        T1 := IntToFloat(K + 1) / IntToFloat(RawCount)
                        PosA := EvaluateCatmullRom(P0.Position, P1.Position, P2.Position, P3.Position, T0)
                        PosB := EvaluateCatmullRom(P0.Position, P1.Position, P2.Position, P3.Position, T1)
                        Chord := vector3{
                            Forward := PosB.Forward - PosA.Forward,
                            Left := PosB.Left - PosA.Left,
                            Up := PosB.Up - PosA.Up
                        }
                        ChordLen := VectorLength(Chord)
                        if (ChordLen > 20.0):
                            ChordRot := MakeDirectionRotation(Chord, 0.0)
                            DeckUp := GetRotatedUp(ChordRot)
                            DeckLeft := GetRotatedLeft(ChordRot)
                            Dir := vector3{
                                Forward := Chord.Forward / ChordLen,
                                Left := Chord.Left / ChordLen,
                                Up := Chord.Up / ChordLen
                            }
                            Depth := PillarRadius - LogLift
                            LenScale := (ChordLen + 4.0) / PillarLen
                            for (Side := 0..1):
                                SideSign := if (Side = 0) { 1.0 } else { -1.0 }
                                Pivot := vector3{
                                    Forward := PosA.Forward - Dir.Forward * 2.0 - DeckUp.Forward * Depth + DeckLeft.Forward * PairOffset * SideSign,
                                    Left := PosA.Left - Dir.Left * 2.0 - DeckUp.Left * Depth + DeckLeft.Left * PairOffset * SideSign,
                                    Up := PosA.Up - Dir.Up * 2.0 - DeckUp.Up * Depth + DeckLeft.Up * PairOffset * SideSign
                                }
                                if (LogProp := TrialsLogProps[LogIdx]):
                                    LogXform := transform{
                                        Translation := Pivot,
                                        Rotation := LayRot * ChordRot,
                                        Scale := vector3{Forward := 1.0, Left := 1.0, Up := LenScale}
                                    }
                                    if (LogProp.TeleportTo[LogXform]) {}
                                    LogProp.Show()
                                    set LogIdx += 1
        # Keep TrialsStairProps hidden (already hidden by HideAllTrialsProps above):
        # elevated 2.5D motocross bridges look much cleaner without floating Dojo stairs beside ramps.

    SyncStageDevices<private>(TrackData:generated_track_data):void =
        SyncGrandPrixRoad(TrackData)
        SyncTrialsProps(TrackData)

        ArchScale := vector3{Forward := 0.86, Left := 0.86, Up := 0.86}
        UnitScale := vector3{Forward := 1.0, Left := 1.0, Up := 1.0}

        for (Idx -> Cp : TrackData.Checkpoints):
            if (CpDev := RaceCheckpoints[Idx]):
                CpDev.Disable()
                ParkedXform := transform{
                    Translation := vector3{Forward := 0.0, Left := 0.0, Up := -5000.0},
                    Rotation := MakeFlatYawRotation(0.0),
                    Scale := ArchScale
                }
                if (CpDev.TeleportTo[ParkedXform]) {}

            if (IndDev := CheckpointMapIndicators[Idx]):
                IndXform := transform{
                    Translation := Cp.Position,
                    Rotation := MakeFlatYawRotation(0.0),
                    Scale := UnitScale
                }
                if (IndDev.TeleportTo[IndXform]) {}
                IndDev.Enable()

        if (FinInd := FinishMapIndicator?):
            FinXform := transform{
                Translation := TrackData.FinishPosition,
                Rotation := MakeFlatYawRotation(0.0),
                Scale := UnitScale
            }
            if (FinInd.TeleportTo[FinXform]) {}
            FinInd.Enable()

        # Phase 4.1: Park Finish fireworks & confetti above the Summit Finish Arch and sync snow ambiance.
        if (Fw := FinishFireworksVfx?):
            Fw.Disable()
            FwXform := transform{
                Translation := vector3{
                    Forward := TrackData.FinishPosition.Forward,
                    Left := TrackData.FinishPosition.Left,
                    Up := TrackData.FinishPosition.Up + 240.0
                },
                Rotation := MakeFlatYawRotation(0.0),
                Scale := vector3{Forward := 1.4, Left := 1.4, Up := 1.4}
            }
            if (Fw.TeleportTo[FwXform]) {}

        if (Conf := FinishConfettiVfx?):
            Conf.Disable()
            ConfXform := transform{
                Translation := vector3{
                    Forward := TrackData.FinishPosition.Forward,
                    Left := TrackData.FinishPosition.Left,
                    Up := TrackData.FinishPosition.Up + 320.0
                },
                Rotation := MakeFlatYawRotation(0.0),
                Scale := vector3{Forward := 1.4, Left := 1.4, Up := 1.4}
            }
            if (Conf.TeleportTo[ConfXform]) {}

        if (CpVfx := CheckpointBurstVfx?):
            CpVfx.Disable()
        if (LandVfx := LandingBurstVfx?):
            LandVfx.Disable()

        if (SnowVfx := AmbientSnowVfx?):
            IsSnowyStage := if (TrackData.SurfaceType = track_surface_type.SnowTrack or TrackData.Archetype = track_archetype.GlacierDescent or TrackData.Archetype = track_archetype.SkiJumping or TrackData.Archetype = track_archetype.AlpineForest) { true } else { false }
            if (IsSnowyStage?):
                SnowXform := transform{
                    Translation := vector3{Forward := 1200.0, Left := 0.0, Up := 1850.0},
                    Rotation := MakeFlatYawRotation(0.0),
                    Scale := vector3{Forward := 3.0, Left := 3.0, Up := 2.0}
                }
                if (SnowVfx.TeleportTo[SnowXform]) {}
                SnowVfx.Enable()
            else:
                SnowVfx.Disable()

    RefreshPlayerObjectivePulse<private>(
        Player:player,
        State:player_race_state,
        TrackData:generated_track_data
    ):void =
        if (State.LastPulseTarget = 0):
            return
        set State.LastPulseTarget = 0

        for (Ind : CheckpointMapIndicators):
            Ind.DeactivateObjectivePulse(Player)
        if (FinInd := FinishMapIndicator?):
            FinInd.DeactivateObjectivePulse(Player)

    # =========================================================================
    # PLAYER INITIALIZATION, START MODE PICKER & LEADERBOARD SEEDING
    # =========================================================================

    EnsurePlayerHuds<private>(
        Players:[]player,
        TrackData:generated_track_data
    ):void =
        for (P : Players):
            HasEntry := if (Existing := PlayerStates[P]) { true } else { false }
            if (HasEntry = false):
                MaybeHud := CreatePlayerRaceHud(P)
                if (NewHud := MaybeHud?):
                    EnsurePlayerLanguage(P)
                    set NewHud.Lang = GetPlayerLanguage(P)
                    NewHud.SetHudMode(GetPlayerHudMode(P))
                    LoadedProfile := LoadOrCreateProfile(P)
                    AudioPref := GetPlayerAudioPref(P)
                    VolumeLevels := GetPlayerVolumeLevels(P)
                    LoadedMusicPref := GetPlayerMusicPref(P)
                    NewGarage := player_garage_modal{
                        OwnerPlayer := P,
                        Delegate := Self,
                        MusicOn := AudioPref.MusicOn,
                        SfxOn := AudioPref.SfxOn,
                        MusicLevel := VolumeLevels(0),
                        SfxLevel := VolumeLevels(1)
                    }
                    NewTitle := player_title_screen{
                        OwnerPlayer := P,
                        Delegate := Self,
                        MusicOn := AudioPref.MusicOn,
                        SfxOn := AudioPref.SfxOn,
                        MusicLevel := VolumeLevels(0),
                        SfxLevel := VolumeLevels(1)
                    }
                    BestForCurLv := if (Rec := FindLevelRecord(LoadedProfile, RecordKeyBase + TrackData.DifficultyLevel)?):
                        Rec.BestTimeSec
                    else:
                        0.0
                    AssignedSlot := AllocatePlayerSlotIndex(Players)
                    NewState := player_race_state{
                        OwnerPlayer := P,
                        Hud := NewHud,
                        Garage := NewGarage,
                        Title := NewTitle,
                        Profile := LoadedProfile,
                        BestStageTime := BestForCurLv,
                        ActiveRidingBikeKind := LoadedProfile.SelectedBikeKind,
                        MusicOn := AudioPref.MusicOn,
                        SfxOn := AudioPref.SfxOn,
                        MusicLevel := VolumeLevels(0),
                        SfxLevel := VolumeLevels(1),
                        MusicPref := LoadedMusicPref,
                        SlotIndex := AssignedSlot
                    }
                    if (set PlayerStates[P] = NewState) {}
                    if (PlayerStates.Length = 1 and IsCustomShuffleActive = false):
                        SavedPack := GetPlayerTrackPackPref(P)
                        if (SavedPack > 0 and IsTrackPackUnlocked(LoadedProfile, SavedPack)?):
                            set ActivePackIdx = SavedPack
                    # Who joins later starts with the cup of the others.
                    set NewState.PickedPackIdx = ActivePackIdx
                    set NewState.PickedShuffle = IsCustomShuffleActive
                    SeedSessionBoardsFromProfile(P, LoadedProfile)
                    ApplyRiderDisguise(P, LoadedProfile.SelectedRiderIdx, LoadedProfile.UseTeamUniform)
                    HideNativeVitalsHud(P)
                    NewHud.SetHudVisible(false)
                    SetMinimapVisible(P, false)
                    LockPlayerForMenu(P, NewState, true)
                    spawn { OpenStartModeSelectorDelayed(P) }

    # Keeps the player frozen during the brief spawn settle window, then opens the full-screen Title Screen
    # so they can never walk onto a bike or start riding behind the main menu.
    OpenStartModeSelectorDelayed<private>(Player:player)<suspends>:void =
        Sleep(0.6)
        if (not IsRaceActive?):
            return
        if (State := PlayerStates[Player]):
            if (State.HasOpenedStartModeMenu = false):
                set State.HasOpenedStartModeMenu = true
                # Start the player's selected album track as soon as the character is ready.
                spawn { StartMusicWhenReadyAsync(Player) }
                spawn { RepeatMinimapHideAsync(Player, State) }
                if (State.Profile.TotalStagesCleared = 0 or ZzForceWelcome?):
                    # New player: only logo, language, bike and PLAY. The full menu comes after the first race.
                    OpenTitleForPlayer(Player, State, WelcomeViewIdx)
                    if (ZzPreviewCards?):
                        spawn { ZzPreviewCardsAsync(Player, State) }
                    if (ZzAutoPlay?):
                        spawn { ZzPressButtonsAsync(State.Title) }
                    PrepareShowcaseAsync()
                else if (GetIsMultiplayerNow()?, CupEntries.Length = 0, IsStageRunning() = false):
                    # With more players and nothing raced yet, the cup is chosen first.
                    set IsCupChoicePending = true
                    OpenTitleForPlayer(Player, State, CupsViewIdx)
                else:
                    # Phase 5.1: spectacular title screen with one-click Arcade Mix.
                    OpenTitleForPlayer(Player, State, 0)

    # TEST ONLY: delete it with zz_welcome_test.verse.
    ZzPreviewCardsAsync<private>(Player:player, State:player_race_state)<suspends>:void =
        Sleep(14.0)
        Print("ZZ PLAY")
        State.Title.HandleAction(15, 0)
        Sleep(12.0)
        set State.Finished = true
        set State.FinishTime = 83.4
        set State.TotalStuntScore = 420
        AwardStagePoints(array{Player}, false)
        First := cup_rider_entry{Rider := Player}
        set First.Points = 27
        set First.PrevRank = 3
        Gone := cup_rider_entry{Rider := Player}
        set Gone.Points = 5
        set Gone.PrevRank = 1
        set Gone.HasLeft = true
        Print("ZZ STAGE TABLE")
        StageTable := BuildMultiplayerStageStandings(Player, State.Hud.Lang, array{Player}, true)
        State.Hud.ShowStageTimeoutSummary(3, "ALPINE RIDGE", 80, 1, 420, option{StageTable},BuildNextStageLabel(State.Hud.Lang, 4), 8)
        Sleep(12.0)
        set CupEntries += array{First, Gone}
        Print("ZZ OVERALL TABLE")
        State.Hud.ShowOverallCard(V_Overall, F_AfterStage(GetRunningCupLabel(State.Hud.Lang), 3, ArchetypeCount), BuildOverallTable(Player), F_NextUp(BuildNextStageLabel(State.Hud.Lang, 4), 8))
        Sleep(12.0)
        Print("ZZ CHAMPION")
        State.Hud.ShowOverallCard(F_CupComplete(GetRunningCupLabel(State.Hud.Lang)), F_Champion(Player), BuildOverallTable(Player), F_CupMenu(12))
        Sleep(12.0)
        State.Hud.HideVictorySummary()
        Print("ZZ VOTE")
        Card := vote_card{OwnerPlayer := Player, Title := F_VoteTitle(Player, GetTrackChangeLabel(track_change{PackIdx := 1, LockMode := true, ArchIdx := 2})), Detail := V_VoteLoses}
        Card.Show()
        Card.UpdateStatus(1, 2)
        Sleep(12.0)
        Card.Close()
        set CupEntries = array{}
        set State.Finished = false
        Print("ZZ END")

    SeedSessionBoardsFromProfile<private>(Player:player, Profile:alpine_player_profile):void =
        BikeStr := GetBikeDisplayName(Profile.SelectedBikeKind)
        RiderStr := GetRiderName(Profile.SelectedRiderIdx)
        for (Rec : Profile.LevelRecords, Rec.Level >= MinRecordKey):
            Entry := level_leaderboard_entry{
                OwnerPlayer := Player,
                TimeSec := Rec.BestTimeSec,
                StuntScore := Rec.BestStuntScore,
                BikeLabel := BikeStr,
                RiderName := RiderStr,
                MedalTier := Rec.BestMedalTier,
                FaultCount := 0
            }
            if (Rec.BestTimeSec > 0.0):
                CurTimes := if (T := LevelTimeBoards[Rec.Level]) { T } else { array{} }
                if (set LevelTimeBoards[Rec.Level] = UpsertBestTimeEntry(CurTimes, Entry)) {}
            if (Rec.BestStuntScore > 0):
                CurStunts := if (S := LevelStuntBoards[Rec.Level]) { S } else { array{} }
                if (set LevelStuntBoards[Rec.Level] = UpsertBestStuntEntry(CurStunts, Entry)) {}

    # =========================================================================
    # CORE PER-TICK RACE, TURBO, STUNT COMBO, MEDALS & SKI JUMPING LOOP
    # =========================================================================

    UpdatePlayerRaceTick<private>(
        Player:player,
        State:player_race_state,
        TrackData:generated_track_data,
        TrackGen:track_generator_component,
        Playspace:fort_playspace,
        NowTime:float,
        IsMultiplayer:logic,
        IsCatchUpActive:logic
    ):void =
        if (Char := Player.GetFortCharacter[]):
            RawPos := Char.GetTransform().Translation
            PlayerPos := vector3{
                Forward := RawPos.X,
                Left := -RawPos.Y,
                Up := RawPos.Z
            }

            DeltaF := PlayerPos.Forward - State.PrevForwardCm
            if (PollIntervalSeconds > 0.01):
                set State.ForwardSpeedCmPerSec = DeltaF / PollIntervalSeconds
            set State.PrevForwardCm = PlayerPos.Forward

            # Real 3D speed; a step over 15 m in one tick is a teleport, not movement.
            StepCm := VectorDistance(State.PrevSpeedPos, PlayerPos)
            set State.PrevSpeedPos = PlayerPos
            if (StepCm > 1500.0):
                set State.RealSpeedCmPerSec = 0.0
            else if (PollIntervalSeconds > 0.01):
                set State.RealSpeedCmPerSec = State.RealSpeedCmPerSec * 0.5 + (StepCm / PollIntervalSeconds) * 0.5

            # Launched bike: no arches, points or finish at that speed; bring the rider back on a fresh bike.
            IsRunaway := if (Bike := Char.GetVehicle[], Bike.Speed > MaxSaneBikeSpeedMps, State.IsInVerticalLoop = false) { true } else { false }
            if (IsRunaway? and State.IsStabilizing = false and State.Finished = false and StagePodiumLocked = false and ModeSwitchActive = false):
                set State.RunawayTicks += 1
                if (State.RunawayTicks >= 2):
                    set State.RunawayTicks = 0
                    RescueRunawayBike(Player, Char, State, TrackData)
                return
            set State.RunawayTicks = 0

            UpdateTurboAndPassiveSpeed(Player, State, TrackData.SurfaceType, NowTime, IsMultiplayer, IsCatchUpActive)
            UpdateAirborneStuntTracking(Player, Char, PlayerPos, State, NowTime)
            UpdateCoDriverForPlayer(PlayerPos, State, TrackData)
            UpdateSkiJumpTracking(Player, PlayerPos, State, TrackData, NowTime)
            UpdateLoopBoostTracking(Player, Char, PlayerPos, State, TrackData, NowTime)
            UpdateSnowRidingVfx(Player, PlayerPos, State, TrackData, NowTime)

            # 1. Start the clock only when the mounted rider rolls past the Origin Start Gantry.
            if (State.HasStarted = false and PlayerPos.Forward >= 1080.0 and PlayerPos.Up >= FallThresholdUp and Char.GetVehicle[]):
                if (State.Garage.IsOpen?):
                    State.Garage.Close()
                set State.HasStarted = true
                set State.StartSimTime = GetRiderStartTime(NowTime)
                PlaySfxForPlayer(Player, CheckpointSfx)
                PlatinumSec := if (TrackData.Archetype = track_archetype.AlpineTrials) { GetStageTargetSec(TrackData) } else { GetStageTargetSec(TrackData) * 0.92 }
                State.Hud.ShowToast(
                    F_Go(FindText(TrackData.ArchetypeName)),
                    F_LevelInfo(TrackData.DifficultyLevel, FindText(TrackData.SurfaceName), FormatRaceTime(PlatinumSec)),
                    0,
                    2.4
                )

            # 2. Update Origin -> Summit route progress percentage.
            RouteSpan := TrackData.FinishPosition.Forward - 800.0
            if (RouteSpan > 100.0):
                RawFrac := (PlayerPos.Forward - 800.0) / RouteSpan
                Clamped := ClampFloat(RawFrac, 0.0, 1.0)
                if (State.Finished?):
                    set State.ProgressFraction = 1.0
                else:
                    set State.ProgressFraction = Clamped

            # Arches only count on a bike, at deck height and not while being put back on the track.
            CanCrossArch := if (State.IsStabilizing = false and IsPlayerRidingVehicle(Player) = true) { true } else { false }

            # 3. Check forward checkpoint arch captures (+40 Coins & +28% Turbo Nitro!).
            for (Cp : TrackData.Checkpoints):
                if (Cp.Index > State.HighestCheckpoint):
                    HorizDist := HorizontalDistanceCm(PlayerPos, Cp.Position)
                    if (CanCrossArch? and HorizDist <= CheckpointCaptureRadiusCm and PlayerPos.Up >= Cp.Position.Up - 80.0):
                        set State.HighestCheckpoint = Cp.Index
                        set State.ConsecutiveQuickFalls = 0
                        TrackGen.SetCheckpointClearedVisual(Cp.Index, true)

                        CpCoins := 40 + TrackData.DifficultyLevel * 5
                        GrantCoinsToPlayer(Player, State, CpCoins)
                        set State.StageCheckpointCoins += CpCoins
                        AddTurboCharge(State, 28.0)

                        PlaySfxForPlayer(Player, CheckpointSfx)
                        if (Flash := ResolvedTrickFlashVfx?):
                            Flash.Pickup(Player)
                        if (CpVfx := CheckpointBurstVfx?):
                            CpBurstXform := transform{
                                Translation := vector3{
                                    Forward := Cp.Position.Forward,
                                    Left := Cp.Position.Left,
                                    Up := Cp.Position.Up + 190.0
                                },
                                Rotation := MakeFlatYawRotation(0.0),
                                Scale := vector3{Forward := 1.2, Left := 1.2, Up := 1.2}
                            }
                            if (CpVfx.TeleportTo[CpBurstXform]) {}
                            CpVfx.Restart()

                        SplitTime := ComputeDisplayTime(State, NowTime)
                        State.Hud.ShowToast(
                            F_Checkpoint(Cp.Index),
                            F_Split(FormatRaceTime(SplitTime), State.FallCount, CpCoins),
                            1,
                            2.2
                        )

            # 4. Check Summit Finish Arch arrival (Medals + dual leaderboards + coin payout).
            if (State.Finished = false and StagePodiumLocked = false and TrackData.TotalLengthCm > 1000.0):
                FinishDist := HorizontalDistanceCm(PlayerPos, TrackData.FinishPosition)
                if (CanCrossArch? and FinishDist <= CheckpointCaptureRadiusCm + 280.0 and PlayerPos.Up >= TrackData.FinishPosition.Up - 80.0):
                    if (State.HasStarted = false):
                        set State.HasStarted = true
                        set State.StartSimTime = GetRiderStartTime(NowTime)
                    if (State.PendingComboPoints > 0):
                        set State.TotalStuntScore += State.PendingComboPoints
                        set State.PendingComboCount = 0
                        set State.PendingComboPoints = 0
                        State.Hud.UpdateTrickCombo(false, 0, Raw(""), 0)

                    PlaySfxForPlayer(Player, VictorySfx)
                    if (Flash := ResolvedTrickFlashVfx?):
                        Flash.Pickup(Player)
                    if (Fw := FinishFireworksVfx?):
                        Fw.Restart()
                    if (Conf := FinishConfettiVfx?):
                        Conf.Restart()

                    FinalSec := (NowTime - State.StartSimTime) + State.PenaltySeconds
                    set State.Finished = true
                    ForceStopTrialsSideCamera(Player, State)
                    set State.FinishTime = FinalSec
                    set State.ProgressFraction = 1.0
                    set State.IsInSkiJumpFlight = false
                    set State.IsAirborne = false
                    State.Hud.UpdateCoDriverCallout(false, 0, "", "", 0)
                    State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)
                    if (State.BestStageTime <= 0.0 or FinalSec < State.BestStageTime):
                        set State.BestStageTime = FinalSec

                    # Evaluate global Stage Medal (Bronze / Silver / Gold / Platinum) from Time + Faults!
                    IsTrialsStage := if (TrackData.Archetype = track_archetype.AlpineTrials) { true } else { false }
                    EarnedMedal := EvaluateStageMedal(FinalSec, GetStageTargetSec(TrackData), State.FallCount, IsTrialsStage)
                    set State.StageMedalTier = EarnedMedal
                    MedalBonus := GetMedalCoinBonus(EarnedMedal)
                    StuntCoinBonus := if (SC := Floor[IntToFloat(State.TotalStuntScore) * 0.05]) { SC } else { 0 }
                    StageCoins := 160 + TrackData.DifficultyLevel * 30 + MedalBonus + StuntCoinBonus

                    KeptResults := for (Res : State.CupResults, Res.Level <> TrackData.DifficultyLevel) { Res }
                    set State.CupResults = KeptResults + array{
                        cup_stage_result{
                            Level := TrackData.DifficultyLevel,
                            TimeSec := FinalSec,
                            MedalTier := EarnedMedal,
                            StuntScore := State.TotalStuntScore,
                            FaultCount := State.FallCount,
                            Coins := StageCoins
                        }
                    }

                    HadSportBefore := State.Profile.SportBikeUnlocked
                    UpdatedProf := ProfileRecordStageCompletion(
                        State.Profile,
                        RecordKeyBase,
                        TrackData.DifficultyLevel,
                        FinalSec,
                        State.TotalStuntScore,
                        EarnedMedal,
                        StageCoins
                    )
                    set State.Profile = UpdatedProf
                    SavePlayerProfile(Player, UpdatedProf)

                    BoardRanks := UpdateDualLeaderboards(
                        Player,
                        RecordKeyBase + TrackData.DifficultyLevel,
                        FinalSec,
                        State.TotalStuntScore,
                        GetBikeDisplayName(State.ActiveRidingBikeKind),
                        GetRiderName(UpdatedProf.SelectedRiderIdx),
                        EarnedMedal,
                        State.FallCount
                    )

                    if (HadSportBefore = false and UpdatedProf.SportBikeUnlocked?):
                        State.Hud.ShowUnlockTutorial(
                            Tr(State.Hud.Lang, "¡SPORT BIKE DESBLOQUEADA POR COMPLETAR NIVEL 2!", "SPORT BIKE UNLOCKED FOR CLEARING LEVEL 2!"),
                            Tr(State.Hud.Lang, "EQUÍPALA EN EL GARAJE: [B] · MANDO [↓]", "EQUIP IT IN THE GARAGE: [B] · GAMEPAD [↓]"),
                            Tr(State.Hud.Lang, "Máxima punta en asfalto y salto propio con [ESPACIO] · mando [A / ×].", "Top asphalt speed and its own jump with [SPACE] · gamepad [A / ×]."),
                            5.2
                        )
                    else if (State.WelcomeBikeKind = 1 and (UpdatedProf.SportBikeUnlocked = false or ZzForceWelcome?)):
                        State.Hud.ShowUnlockTutorial(
                            Tr(State.Hud.Lang, "LA SPORT BIKE ERA PRESTADA", "THE SPORT BIKE WAS ON LOAN"),
                            Tr(State.Hud.Lang, "SUPERA EL NIVEL 2 Y SERÁ TUYA", "CLEAR LEVEL 2 AND IT IS YOURS"),
                            Tr(State.Hud.Lang, "Hasta entonces corres con la Dirt Bike.", "Until then you ride the Dirt Bike."),
                            5.2
                        )

                    NextLevel := TrackData.DifficultyLevel + 1
                    NextStageLabel := BuildNextStageLabel(State.Hud.Lang, NextLevel)
                    SafeCountdown := if (VictoryCelebrationSeconds < 3) { 3 } else { VictoryCelebrationSeconds }
                    CoinBreakdown := BuildCoinBreakdown(
                        GetPlayerLanguage(Player),
                        State,
                        StageCoins - MedalBonus - StuntCoinBonus,
                        StuntCoinBonus,
                        MedalBonus,
                        StageCoins
                    )
                    ActivePlayers := Playspace.GetPlayers()
                    IsMultiFinish := if (ActivePlayers.Length > 1) { true } else { false }
                    StageStandings := BuildMultiplayerStageStandings(Player, State.Hud.Lang, ActivePlayers, false)
                    MyStandings:?stage_standings = if (IsMultiFinish?) { option{StageStandings} } else { false }
                    State.Hud.ShowVictorySummary(
                        TrackData.DifficultyLevel,
                        TrackData.ArchetypeName,
                        FinalSec,
                        State.FallCount,
                        State.PenaltySeconds,
                        EarnedMedal,
                        MedalBonus,
                        State.BestSkiJumpMeters,
                        State.TotalStuntScore,
                        StageCoins,
                        BoardRanks(0),
                        BoardRanks(1),
                        NextStageLabel,
                        SafeCountdown,
                        CoinBreakdown,
                        MyStandings
                    )
                    # Immediately refresh the live podium on any riders who already finished!
                    if (IsMultiFinish?):
                        for (OtherP : ActivePlayers):
                            if (OtherP <> Player, OtherState := PlayerStates[OtherP], OtherState.Finished?):
                                OtherStandings := BuildMultiplayerStageStandings(OtherP, OtherState.Hud.Lang, ActivePlayers, false)
                                OtherState.Hud.UpdateVictoryStandings(option{OtherStandings})

                    if (StageTransitionActive = false and ModeSwitchActive = false):
                        set StageTransitionActive = true
                        spawn { RunNextLevelTransition(TrackGen, Playspace, TrackData.Seed, TrackData.DifficultyLevel, TrackData.ArchetypeName) }

            # 5. Detect valley/track fall (fixed floor above the snowy valley; Trials decks never drop below 1480 cm).
            DynamicFallUp := if (TrackData.Archetype = track_archetype.AlpineTrials and State.HasStarted?):
                if (1150.0 > FallThresholdUp) { 1150.0 } else { FallThresholdUp }
            else if (IsOnForestFloor(PlayerPos, TrackData)?):
                # The forest path runs on the valley floor: there a fall is leaving the path, not losing height.
                -300.0
            else:
                FallThresholdUp
            IsLostInForest := UpdateForestOffRoute(PlayerPos, State, TrackData, NowTime)

            if (StagePodiumLocked = false and State.Finished = false and ModeSwitchActive = false and State.IsStabilizing = false and State.IsInVerticalLoop = false and (PlayerPos.Up < DynamicFallUp or IsLostInForest?)):
                if (State.IsInSkiJumpFlight?):
                    set State.IsInSkiJumpFlight = false
                    State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)
                if (State.PendingComboCount > 0):
                    set State.PendingComboCount = 0
                    set State.PendingComboPoints = 0
                    set State.IsAirborne = false
                    State.Hud.UpdateTrickCombo(false, 0, Raw(""), 0)
                HandleFallRespawn(Player, Char, State, TrackData, NowTime, false)
            else:
                UpdateDismountRecovery(Player, Char, PlayerPos, State, TrackData, NowTime)

    # Forest mode: warns a rider who leaves the path and returns true when they stay away too long.
    UpdateForestOffRoute<private>(PlayerPos:vector3, State:player_race_state, TrackData:generated_track_data, NowTime:float):logic =
        IsUnderRoad := if (
            IsOnForestFloor(PlayerPos, TrackData)?,
            State.HasStarted?,
            State.Finished = false,
            State.IsStabilizing = false,
            IsUnderForestRoad(PlayerPos, TrackData)?
        ) { true } else { false }
        if (IsUnderRoad = false):
            set State.UnderRoadSince = -1.0
        else if (State.UnderRoadSince < 0.0):
            set State.UnderRoadSince = NowTime
        else if (NowTime - State.UnderRoadSince >= ForestUnderRoadGraceSec):
            set State.UnderRoadSince = -1.0
            set State.OffRouteSince = -1.0
            return true

        IsAway := if (
            IsOnForestFloor(PlayerPos, TrackData)?,
            State.HasStarted?,
            State.Finished = false,
            State.IsStabilizing = false,
            IsNearRoute(PlayerPos, TrackData, ForestMaxOffRouteCm) = false
        ) { true } else { false }
        if (IsAway = false):
            set State.OffRouteSince = -1.0
            return false
        if (State.OffRouteSince < 0.0):
            set State.OffRouteSince = NowTime
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "¡FUERA DEL CAMINO!", "OFF THE PATH!"),
                Tr(State.Hud.Lang, "Vuelve al camino o regresarás al checkpoint", "Get back to the path or you return to the checkpoint"),
                2,
                1.6
            )
            return false
        if (NowTime - State.OffRouteSince < ForestOffRouteGraceSec):
            return false
        set State.OffRouteSince = -1.0
        true

    # Part of a stage where the path runs on the valley floor. The second half of the showcase track is a high road.
    IsOnForestFloor<private>(Pos:vector3, TrackData:generated_track_data)<reads>:logic =
        if (TrackData.Archetype = track_archetype.AlpineForest and Pos.Forward > 10800.0 and (TrackData.IsShowcase = false or Pos.Forward < ShowcaseForestEndCm)):
            true
        else:
            false

    # True when the rider is below the road surface: under a deck, down in a jump gap, or on the ground beside a high road.
    IsUnderForestRoad<private>(Pos:vector3, TrackData:generated_track_data)<reads>:logic =
        Points := TrackData.ControlPoints
        for (
            Idx -> P1 : Points,
            P0 := Points[Idx - 1],
            P2 := Points[Idx + 1],
            P3 := Points[Idx + 2],
            P1.Position.Forward <= Pos.Forward,
            Pos.Forward < P2.Position.Forward
        ):
            SpanF := P2.Position.Forward - P1.Position.Forward
            GuessT := (Pos.Forward - P1.Position.Forward) / SpanF
            # The curve does not advance evenly: correct the first guess once.
            GuessPos := EvaluateCatmullRom(P0.Position, P1.Position, P2.Position, P3.Position, GuessT)
            RoadT := ClampFloat(GuessT + (Pos.Forward - GuessPos.Forward) / SpanF, 0.0, 1.0)
            RoadPos := EvaluateCatmullRom(P0.Position, P1.Position, P2.Position, P3.Position, RoadT)
            HalfWidth := LerpFloat(P1.WidthCm, P2.WidthCm, RoadT) * 0.5 - 40.0
            SideCm := Abs(Pos.Left - RoadPos.Left)
            if (SideCm < HalfWidth, Pos.Up < RoadPos.Up - 60.0):
                return true
            # Beside the road: a snow bank goes down to the ground (see BuildForestBankEntities) and can be ridden back
            # up; under it, or beside a high stretch without banks, there is no way out.
            BankRunCm := Max(RoadPos.Up * 3.0, 900.0)
            SideFloorUp := if (P1.Zone = track_zone_type.Forest):
                RoadPos.Up * (1.0 - (SideCm - HalfWidth) / BankRunCm) - 150.0
            else:
                RoadPos.Up - 400.0
            SideReachCm := if (P1.Zone = track_zone_type.Forest) { BankRunCm } else { ForestMaxOffRouteCm }
            if (SideCm >= HalfWidth, SideCm < HalfWidth + SideReachCm, Pos.Up < SideFloorUp):
                return true
        false

    # True when the horizontal distance to the main route is at most MaxOffCm. Riding on the ground under a high
    # walkway does not count: whoever falls from it goes back to the checkpoint.
    IsNearRoute<private>(Pos:vector3, TrackData:generated_track_data, MaxOffCm:float)<reads>:logic =
        for (Idx -> A : TrackData.ControlPoints, B := TrackData.ControlPoints[Idx + 1]):
            SpanF := B.Position.Forward - A.Position.Forward
            SpanL := B.Position.Left - A.Position.Left
            SpanSq := SpanF * SpanF + SpanL * SpanL
            if (SpanSq > 1.0):
                Frac := ClampFloat(((Pos.Forward - A.Position.Forward) * SpanF + (Pos.Left - A.Position.Left) * SpanL) / SpanSq, 0.0, 1.0)
                OffF := Pos.Forward - LerpFloat(A.Position.Forward, B.Position.Forward, Frac)
                OffL := Pos.Left - LerpFloat(A.Position.Left, B.Position.Left, Frac)
                DeckUp := LerpFloat(A.Position.Up, B.Position.Up, Frac)
                IsUnderWalkway := if (A.Zone = track_zone_type.WoodDeck, DeckUp > Pos.Up + 400.0) { true } else { false }
                if (IsUnderWalkway = false, OffF * OffF + OffL * OffL <= MaxOffCm * MaxOffCm):
                    return true
        false

    # A rider on foot mid-race (got off the bike, or respawned after an elimination) cannot finish:
    # after a short grace time put them back ON their bike at their last checkpoint.
    # Anything before Forward < 1120.0 is the Paddock Safe Zone (free dismounting to switch character/bike!).
    UpdateDismountRecovery<private>(
        Player:player,
        Char:fort_character,
        PlayerPos:vector3,
        State:player_race_state,
        TrackData:generated_track_data,
        NowTime:float
    ):void =
        if (PlayerPos.Forward < 1120.0):
            set State.DismountedSince = -1.0
            return
        IsRacing := if (
            State.HasStarted? and State.Finished = false and
            StagePodiumLocked = false and ModeSwitchActive = false and
            State.IsStabilizing = false and State.IsInVerticalLoop = false and
            State.Garage.IsOpen = false and State.Title.IsOpen = false and State.IsOpeningGarage = false
        ) { true } else { false }
        if (IsRacing = false or not Char.IsActive[] or Char.GetVehicle[]):
            set State.DismountedSince = -1.0
            return
        # Cooldown after a respawn prevents any rapid checkpoint-jumping loop.
        if (NowTime - State.LastRespawnTime < 3.5):
            set State.DismountedSince = -1.0
            return
        if (State.DismountedSince < 0.0):
            set State.DismountedSince = NowTime
            Lang := GetPlayerLanguage(Player)
            State.Hud.ShowToast(
                Tr(Lang, "¡SIN MOTO!", "NO BIKE!"),
                Tr(Lang, "Volviendo con tu moto al último checkpoint…", "Returning with your bike to the last checkpoint…"),
                2,
                1.6
            )
            return
        if (NowTime - State.DismountedSince >= DismountGraceSec):
            set State.DismountedSince = -1.0
            HandleFallRespawn(Player, Char, State, TrackData, NowTime, true)

    # Fires a real physical vehicle impulse on the loop approach and runs a silky 360° centripetal rail ride
    # when the rider hits the vertical loop base with momentum (since Fortnite Dirt Bikes lack native sticky wheels!).
    UpdateLoopBoostTracking<private>(
        Player:player,
        Char:fort_character,
        PlayerPos:vector3,
        State:player_race_state,
        TrackData:generated_track_data,
        NowTime:float
    ):void =
        if (TrackData.VerticalLoops.Length = 0 or State.Finished? or State.IsStabilizing? or State.IsInVerticalLoop?):
            return
        for (LoopData : TrackData.VerticalLoops):
            # 1. Approach runway callout (NO free auto-boost! Rider must build speed & fire Nitro!)
            if (PlayerPos.Forward >= LoopData.BoostStartF and PlayerPos.Forward < LoopData.CenterForward - 220.0):
                if (NowTime - State.LastLoopBoostTime >= 5.0):
                    set State.LastLoopBoostTime = NowTime
                    State.Hud.ShowToast(
                        Tr(State.Hud.Lang, "⚡ LOOPING VERTICAL 360°", "⚡ 360° VERTICAL LOOP"),
                        Tr(State.Hud.Lang, "¡Acelera a fondo y activa NITRO al entrar para dar la vuelta!", "Full throttle and fire NITRO on entry to make it round!"),
                        2,
                        2.6
                    )
                    return

            # 2. Loop base capture: requires REAL entry speed (+ Nitro for guaranteed apex clearance)!
            if (NowTime - State.LastLoopRideEndTime >= 2.2):
                InLoopFwd := if (PlayerPos.Forward >= LoopData.CenterForward - 210.0 and PlayerPos.Forward <= LoopData.CenterForward + 240.0) { true } else { false }
                InLoopUp := if (Abs(PlayerPos.Up - LoopData.BaseUp) <= 280.0) { true } else { false }
                InLoopLeft := if (Abs(PlayerPos.Left - LoopData.EntryLeftCm) <= 290.0) { true } else { false }
                if (InLoopFwd? and InLoopUp? and InLoopLeft?):
                    if (Bike := Char.GetVehicle[]):
                        EntrySpeed := State.ForwardSpeedCmPerSec
                        if (EntrySpeed >= 520.0):
                            set State.IsInVerticalLoop = true
                            set State.IsStabilizing = true
                            set State.ActiveLoopCenterF = LoopData.CenterForward
                            set State.ActiveLoopCenterU = LoopData.BaseUp + LoopData.RadiusCm * 0.68
                            spawn { RunVerticalLoopRide(Player, Char, State, LoopData, EntrySpeed) }
                            return
                        else if (NowTime - State.LastLoopBoostTime >= 2.2):
                            set State.LastLoopBoostTime = NowTime
                            State.Hud.ShowToast(
                                Tr(State.Hud.Lang, "¡MÁS VELOCIDAD PARA EL LOOP!", "MORE SPEED FOR THE LOOP!"),
                                Tr(State.Hud.Lang, "Coge carrerilla en la recta y activa NITRO al entrar en el 360°", "Build speed on the straight and fire NITRO entering the 360°"),
                                2,
                                2.4
                            )
                            return

    # Builds a sign-exact, gimbal-lock-free 360-degree pitch rotation around the Left axis for Theta in [0, 2*Pi].
    BuildVerticalLoopRotation<private>(Theta:float)<transacts>:rotation =
        HalfPi := 1.5707963
        QuarterRot := MakeShortestRotationBetween(
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            vector3{Forward := 0.0, Left := 0.0, Up := 1.0}
        )
        var Rem:float = ClampFloat(Theta, 0.0, 6.2831853)
        var CurRot:rotation = MakeFlatYawRotation(0.0)
        for (Step := 0..3):
            if (Rem >= HalfPi):
                set CurRot = CurRot * QuarterRot
                set Rem -= HalfPi
        if (Rem > 0.001):
            RemRot := MakeShortestRotationBetween(
                vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
                vector3{Forward := Cos(Rem), Left := 0.0, Up := Sin(Rem)}
            )
            set CurRot = CurRot * RemRot
        CurRot

    # Skill-based 360° vertical helical loop:
    # - Requires high entry speed (>= 1320 cm/s) OR medium speed (>= 880 cm/s) + player-activated Nitro.
    # - Mid-climb save window: entering at >= 650 cm/s and firing Nitro before ~115° powers over the apex!
    # - Insufficient momentum stalls partway up the wall and slides cleanly back down onto the approach ramp.
    RunVerticalLoopRide<private>(
        Player:player,
        Char:fort_character,
        State:player_race_state,
        LoopData:trials_loop_data,
        EntrySpeed:float
    )<suspends>:void =
        R := LoopData.RadiusCm
        RideR := R - 72.0
        CenterF := LoopData.CenterForward
        CenterU := LoopData.BaseUp + R
        TwoPi := 6.2831853

        var HasFullMomentum:logic = if (EntrySpeed >= 1320.0 or (EntrySpeed >= 880.0 and State.IsTurboActive?)) { true } else { false }
        StallAngle := ClampFloat(1.05 + ((EntrySpeed - 520.0) / 720.0) * 1.15, 1.05, 2.20)
        SpeedScale := ClampFloat(EntrySpeed / 1350.0, 0.72, 1.35)
        TotalDuration := 1.24 / SpeedScale

        if (HasFullMomentum?):
            PlaySfxForPlayer(Player, NitroSfx)
            if (Aura := ResolvedNitroAuraVfx?):
                Aura.Pickup(Player)
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "🌀 ¡LOOPING VERTICAL 360°!", "🌀 360° VERTICAL LOOP!"),
                Tr(State.Hud.Lang, "¡Velocidad óptima! Fuerza centrípeta al máximo", "Perfect speed! Maximum centripetal force"),
                3,
                1.8
            )
        else:
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "⚡ ¡SUBIENDO EL LOOPING!", "⚡ CLIMBING THE LOOP!"),
                Tr(State.Hud.Lang, "¡Activa NITRO ahora para coronar la vuelta!", "Fire NITRO now to make it over the top!"),
                2,
                1.4
            )

        StartTime := GetSimulationElapsedTime()
        var CompletedLoop:logic = false
        var PeakTheta:float = 0.0

        loop:
            if (not IsRaceActive?):
                break
            Elapsed := GetSimulationElapsedTime() - StartTime
            Frac := ClampFloat(Elapsed / TotalDuration, 0.0, 1.0)
            Theta := Frac * TwoPi

            # Mid-climb Nitro save window before passing ~115 degrees!
            if (HasFullMomentum = false and EntrySpeed >= 650.0 and State.IsTurboActive? and Theta <= 2.05):
                set HasFullMomentum = true
                PlaySfxForPlayer(Player, NitroSfx)
                if (Aura := ResolvedNitroAuraVfx?):
                    Aura.Pickup(Player)
                State.Hud.ShowToast(
                    Tr(State.Hud.Lang, "🔥 ¡NITRO AL LÍMITE!", "🔥 NITRO AT THE LIMIT!"),
                    Tr(State.Hud.Lang, "¡Impulso salvado en plena subida del 360°!", "Momentum saved halfway up the 360°!"),
                    3,
                    1.6
                )

            if (HasFullMomentum = false and Theta >= StallAngle):
                set PeakTheta = StallAngle
                break

            set PeakTheta = Theta
            BikePos := vector3{
                Forward := CenterF + RideR * Sin(Theta),
                Left := LerpFloat(LoopData.EntryLeftCm, LoopData.ExitLeftCm, Frac),
                Up := CenterU - RideR * Cos(Theta)
            }
            BikeRot := BuildVerticalLoopRotation(Theta)

            if (Bike := Char.GetVehicle[]):
                if (Bike.TeleportTo[BikePos, BikeRot]) {}
            else:
                if (Char.TeleportTo[BikePos, MakeFlatYawRotation(0.0)]) {}

            if (Frac >= 1.0):
                set CompletedLoop = true
                break
            Sleep(0.0)

        if (CompletedLoop? and IsRaceActive?):
            # Clean upright exit settle + real forward physics launch!
            ExitPos := vector3{
                Forward := CenterF + 260.0,
                Left := LoopData.ExitLeftCm,
                Up := LoopData.BaseUp + 58.0
            }
            ExitRot := MakeFlatYawRotation(0.0)
            for (SettleIdx := 0..1):
                if (Bike := Char.GetVehicle[]):
                    if (Bike.TeleportTo[ExitPos, ExitRot]) {}
                else:
                    if (Char.TeleportTo[ExitPos, ExitRot]) {}
                Sleep(0.0)

            if (Booster := VehicleBoosters[State.SlotIndex], ExitBike := Char.GetVehicle[]):
                # Loop exit launch: 2100 cm/s = 76 km/h.
                spawn { PushBikeToSpeed(State, Booster, ExitBike, 2100.0) }
            PlaySfxForPlayer(Player, TrickLandingSfx)
            if (Flash := ResolvedTrickFlashVfx?):
                Flash.Pickup(Player)
            set State.TotalStuntScore += 350
            GrantCoinsToPlayer(Player, State, 60)
            AddTurboCharge(State, 50.0)
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "🔥 ¡LOOPING 360° SUPERADO!", "🔥 360° LOOP CLEARED!"),
                Tr(State.Hud.Lang, "+350 PTS ACROBACIA  ·  +60 MON  ·  +50% NITRO  ·  ¡A FONDO!", "+350 STUNT PTS  ·  +60 COINS  ·  +50% NITRO  ·  FLAT OUT!"),
                3,
                3.0
            )
            set State.PrevForwardCm = ExitPos.Forward
        else if (IsRaceActive?):
            # Stall! Brief hang at peak angle, then roll backwards smoothly down onto the approach ramp.
            PlaySfxForPlayer(Player, FaultSfx)
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "⚠️ ¡SIN IMPULSO EN EL LOOPING!", "⚠️ NO MOMENTUM IN THE LOOP!"),
                Tr(State.Hud.Lang, "Retrocede en la recta, acelera a fondo y activa NITRO al subir", "Back up on the straight, go full throttle and fire NITRO on the climb"),
                1,
                2.8
            )
            Sleep(0.12)
            RollBackDuration := 0.55
            RollStart := GetSimulationElapsedTime()
            loop:
                if (not IsRaceActive?):
                    break
                RElapsed := GetSimulationElapsedTime() - RollStart
                RFrac := ClampFloat(RElapsed / RollBackDuration, 0.0, 1.0)
                BackTheta := PeakTheta * (1.0 - RFrac)
                BackLoopFrac := BackTheta / TwoPi
                BackPos := vector3{
                    Forward := CenterF + RideR * Sin(BackTheta),
                    Left := LerpFloat(LoopData.EntryLeftCm, LoopData.ExitLeftCm, BackLoopFrac),
                    Up := CenterU - RideR * Cos(BackTheta)
                }
                BackRot := BuildVerticalLoopRotation(BackTheta)
                if (Bike := Char.GetVehicle[]):
                    if (Bike.TeleportTo[BackPos, BackRot]) {}
                else:
                    if (Char.TeleportTo[BackPos, MakeFlatYawRotation(0.0)]) {}
                if (RFrac >= 1.0):
                    break
                Sleep(0.0)

            RecoverPos := vector3{
                Forward := CenterF - 420.0,
                Left := LoopData.EntryLeftCm,
                Up := LoopData.BaseUp + 58.0
            }
            RecoverRot := MakeFlatYawRotation(0.0)
            for (RecIdx := 0..1):
                if (Bike := Char.GetVehicle[]):
                    if (Bike.TeleportTo[RecoverPos, RecoverRot]) {}
                else:
                    if (Char.TeleportTo[RecoverPos, RecoverRot]) {}
                Sleep(0.0)
            set State.PrevForwardCm = RecoverPos.Forward

        set State.LastLoopRideEndTime = GetSimulationElapsedTime()
        set State.IsInVerticalLoop = false
        set State.IsStabilizing = false

    # Pulses an icy frost glow while riding on SnowTrack surfaces and keeps snowfall centered near the rider.
    UpdateSnowRidingVfx<private>(
        Player:player,
        PlayerPos:vector3,
        State:player_race_state,
        TrackData:generated_track_data,
        NowTime:float
    ):void =
        IsSnowyStage := if (TrackData.SurfaceType = track_surface_type.SnowTrack or TrackData.Archetype = track_archetype.GlacierDescent or TrackData.Archetype = track_archetype.SkiJumping or TrackData.Archetype = track_archetype.AlpineForest) { true } else { false }
        if (IsSnowyStage? and NowTime - LastSnowVfxMoveTime >= 2.6):
            set LastSnowVfxMoveTime = NowTime
            if (SnowVfx := AmbientSnowVfx?):
                SnowXform := transform{
                    Translation := vector3{
                        Forward := PlayerPos.Forward + 800.0,
                        Left := PlayerPos.Left,
                        Up := PlayerPos.Up + 420.0
                    },
                    Rotation := MakeFlatYawRotation(0.0),
                    Scale := vector3{Forward := 3.0, Left := 3.0, Up := 2.0}
                }
                if (SnowVfx.TeleportTo[SnowXform]) {}

        if (TrackData.SurfaceType = track_surface_type.SnowTrack and State.HasStarted? and State.Finished = false and State.IsTurboActive = false and State.IsAirborne = false and State.IsStabilizing = false):
            if (NowTime - State.LastSnowAuraTime >= 2.2):
                set State.LastSnowAuraTime = NowTime
                if (SAura := ResolvedSnowAuraVfx?):
                    SAura.Pickup(Player)

    BuildNextStageLabel<private>(Lang:int, NextLevel:int):message =
        # RecordKeyBase 0 = showcase track: the full menu comes after it.
        if (RecordKeyBase = 0):
            Tr(Lang, "menú principal", "main menu")
        else if (IsArchetypeLocked?):
            F_ArchLv(FindText(GetArchetypeCatalogName(GetArchetypeIndex(LockedArchetype))), NextLevel)
        else if (NextLevel > ArchetypeCount):
            Tr(Lang, "resumen de la copa", "cup summary")
        else:
            NextTheme := ResolveStageTheme(101, NextLevel)
            F_LevelArch(NextLevel, FindText(NextTheme(1)))

    UpdateTurboAndPassiveSpeed<private>(
        Player:player,
        State:player_race_state,
        SurfaceType:track_surface_type,
        NowTime:float,
        IsMultiplayer:logic,
        IsCatchUpActive:logic
    ):void =
        if (State.IsTurboActive?):
            if (NowTime >= State.TurboEndTime):
                set State.IsTurboActive = false
                set State.TurboChargePct = 0.0
            else:
                # The thrust itself runs in RunTurboPushAsync.
                set State.TurboChargePct = ClampFloat(State.TurboChargePct - State.TurboDrainPerSec * PollIntervalSeconds, 0.0, 100.0)
            return

        RegenRate := ComputeTurboRegenPerSec(State.Profile, IsMultiplayer, IsCatchUpActive)
        set State.TurboChargePct = ClampFloat(State.TurboChargePct + RegenRate * PollIntervalSeconds, 0.0, 100.0)

        if (EnginePushEnabled? and State.HasStarted? and State.Finished = false and State.IsStabilizing = false):
            # Engine upgrade: ApplyMovementSpeed does not affect a ridden bike, so use soft pad pushes.
            # They only start near the normal top speed, so braking and cornering stay untouched.
            PassiveMult := ComputePassiveSpeedMultiplier(State.Profile, SurfaceType, IsMultiplayer, IsCatchUpActive)
            if (PassiveMult > 1.005 and NowTime - State.LastPassiveSpeedApplyTime >= 0.4 and State.IsInVerticalLoop = false and State.IsBoosterBusy = false):
                if (Char := Player.GetFortCharacter[], Bike := Char.GetVehicle[], Pad := VehicleBoosters[State.SlotIndex],Bike.IsOnGround[]):
                    SpeedCm := Bike.Speed * 100.0
                    TopCm := BaseTopSpeedKmh * PassiveMult * 27.78
                    IsSteady := if (SpeedCm >= State.RealSpeedCmPerSec - 60.0) { true } else { false }
                    if (IsSteady? and SpeedCm >= (BaseTopSpeedKmh - 6.0) * 27.78 and SpeedCm < TopCm - 10.0):
                        set State.LastPassiveSpeedApplyTime = NowTime
                        spawn { PushBikeToSpeed(State, Pad, Bike, ClampFloat(SpeedCm + 60.0, 0.0, TopCm)) }

    UpdateAirborneStuntTracking<private>(
        Player:player,
        Char:fort_character,
        PlayerPos:vector3,
        State:player_race_state,
        NowTime:float
    ):void =
        if (State.Finished? or State.IsStabilizing? or State.HasStarted = false):
            return

        var InAirNow:logic = false
        var OnGroundNow:logic = false
        if (Bike := Char.GetVehicle[]):
            if (Bike.IsInAir[]):
                set InAirNow = true
            if (Bike.IsOnGround[]):
                set OnGroundNow = true
        else:
            # On foot: no air points, and leaving the bike in mid-air loses the pending combo.
            if (State.IsAirborne? or State.PendingComboPoints > 0):
                State.Hud.UpdateTrickCombo(false, 0, Raw(""), 0)
            ResetAirState(State)
            return

        if (State.IsAirborne = false and InAirNow?):
            set State.IsAirborne = true
            set State.AirStartTime = NowTime
            set State.LandingSince = -1.0
            return

        # A bounce during the landing check continues the same jump.
        if (State.IsAirborne? and InAirNow? and OnGroundNow = false):
            set State.LandingSince = -1.0
            # Falling off the track loses the combo right away, not only when it hits the ground.
            if (State.PendingComboCount > 0, FallTrack := Entity.GetComponent[track_generator_component]):
                if (IsOverTrack(PlayerPos, FallTrack.GetTrackData()) = false):
                    ShowTricksLost(State)
                    ResetAirState(State)
            return

        if (State.IsAirborne? and OnGroundNow?):
            if (State.LandingSince < 0.0):
                set State.LandingSince = NowTime
                return
            if (NowTime - State.LandingSince < LandingHoldSec):
                return
            AirDur := State.LandingSince - State.AirStartTime

            # Drops right after a respawn never score.
            if (State.AirStartTime - State.LastRespawnTime < 1.0):
                ResetAirState(State)
                return
            # Falling off the track or crashing upside down loses the tricks of that jump.
            IsUpright := if (LandBike := Char.GetVehicle[], LandBike.GetGlobalTransform().Rotation.GetUpAxis().Up > 0.5) { true } else { false }
            IsOnRoute := if (TrackGen := Entity.GetComponent[track_generator_component]) { IsOverTrack(PlayerPos, TrackGen.GetTrackData()) } else { true }
            if (IsUpright = false or IsOnRoute = false):
                if (State.PendingComboCount > 0):
                    ShowTricksLost(State)
                ResetAirState(State)
                return

            set State.IsAirborne = false
            set State.LandingSince = -1.0
            State.Hud.UpdateTrickCombo(false, 0, Raw(""), 0)

            var BankedPoints:int = State.PendingComboPoints
            var BankedCount:int = State.PendingComboCount
            LastName := State.LastTrickName
            set State.PendingComboCount = 0
            set State.PendingComboPoints = 0
            set State.LastTrickName = ""

            # A jump already scored gives nothing when repeated after a fall.
            if (PlayerPos.Forward <= State.LastScoredLandingF + 200.0):
                if (BankedCount > 0):
                    State.Hud.ShowToast(
                        Tr(State.Hud.Lang, "SALTO YA PUNTUADO", "JUMP ALREADY SCORED"),
                        Tr(State.Hud.Lang, "Avanza por la pista para sumar más puntos", "Move on along the track to score more points"),
                        0,
                        1.6
                    )
                return

            if (AirDur >= 0.55):
                StuntMult := ComputeStuntScoreMultiplier(State.Profile)
                AutoAirPts := if (AP := Floor[AirDur * 90.0 * StuntMult]) { AP } else { 55 }
                set BankedPoints += AutoAirPts

            if (BankedPoints > 0):
                set State.LastScoredLandingF = PlayerPos.Forward
                set State.TotalStuntScore += BankedPoints
                CoinGain := if (CG := Floor[IntToFloat(BankedPoints) * 0.12]) { ClampInt(CG, 15, 140) } else { 20 }
                NitroGain := ClampFloat(16.0 + IntToFloat(BankedCount) * 8.0 + AirDur * 6.0, 16.0, 44.0)
                GrantCoinsToPlayer(Player, State, CoinGain)
                AddTurboCharge(State, NitroGain)
                NitroInt := if (NI := Floor[NitroGain]) { NI } else { 20 }

                PlaySfxForPlayer(Player, TrickLandingSfx)
                if (Flash := ResolvedTrickFlashVfx?):
                    Flash.Pickup(Player)
                if (LandVfx := LandingBurstVfx?):
                    LandXform := transform{
                        Translation := vector3{
                            Forward := PlayerPos.Forward,
                            Left := PlayerPos.Left,
                            Up := PlayerPos.Up + 40.0
                        },
                        Rotation := MakeFlatYawRotation(0.0),
                        Scale := vector3{Forward := 1.25, Left := 1.25, Up := 1.25}
                    }
                    if (LandVfx.TeleportTo[LandXform]) {}
                    LandVfx.Restart()

                if (BankedCount > 0):
                    State.Hud.ShowToast(
                        F_ComboLanded(BankedCount, FindText(LastName)),
                        F_Gain(BankedPoints, CoinGain, NitroInt),
                        3,
                        2.6
                    )
                else:
                    AirTenths := if (AT := Floor[AirDur * 10.0]) { AT } else { 6 }
                    WholeS := if (W := Quotient[AirTenths, 10]) { W } else { 0 }
                    RemT := if (R := Mod[AirTenths, 10]) { R } else { 0 }
                    State.Hud.ShowToast(
                        F_BigFlight("{WholeS}.{RemT}"),
                        F_Gain(BankedPoints, CoinGain, NitroInt),
                        3,
                        2.2
                    )

    # Phase 5.5: "Checkpoints +X · Tricks +Y · Stage +Z · Medal +M = +T" / wallet total / next affordable upgrade.
    # Call AFTER the stage reward was added to State.Profile (the wallet line shows the new total).
    BuildCoinBreakdown<private>(
        Lang:int,
        State:player_race_state,
        StageBaseCoins:int,
        StuntBonusCoins:int,
        MedalBonusCoins:int,
        StageRewardCoins:int
    ):message =
        CpCoins := State.StageCheckpointCoins
        TrickCoins := (State.StageRunCoins - CpCoins) + StuntBonusCoins
        Total := State.StageRunCoins + StageRewardCoins
        Prof := State.Profile
        Line1 := F_CoinLine(CpCoins, TrickCoins, StageBaseCoins, MedalBonusCoins, Total)

        # Cheapest upgrade that is not maxed yet.
        var BestCost:int = 0
        var BestName:message = Raw("")
        Levels := array{Prof.SpeedLevel, Prof.TurboLevel, Prof.ControlLevel, Prof.TricksLevel}
        Names := array{Tr(Lang, "Motor", "Engine"), Raw("Turbo"), Tr(Lang, "Control", "Control"), Tr(Lang, "Kit acrobático", "Stunt kit")}
        for (Kind -> Lv : Levels, Lv < 3):
            Cost := GetUpgradeCost(Kind, Lv)
            if (Cost > 0 and (BestCost = 0 or Cost < BestCost)):
                set BestCost = Cost
                set BestName = if (N := Names[Kind]) { N } else { Raw("") }
        Hint := if (BestCost = 0):
            Tr(Lang, "¡Garaje al máximo!", "Garage fully upgraded!")
        else if (Prof.Coins >= BestCost):
            F_CanUpgrade(BestName, BestCost)
        else:
            Need := BestCost - Prof.Coins
            F_NeedUpgrade(Need, BestName)
        JoinLine(Line1, F_Wallet(Prof.Coins, Hint))

    GrantCoinsToPlayer<private>(Player:player, State:player_race_state, DeltaCoins:int):void =
        if (DeltaCoins = 0):
            return
        Updated := ProfileAddCoins(State.Profile, DeltaCoins)
        set State.Profile = Updated
        if (DeltaCoins > 0):
            set State.StageRunCoins += DeltaCoins
        SavePlayerProfile(Player, Updated)

    AddTurboCharge<private>(State:player_race_state, DeltaPct:float):void =
        if (State.IsTurboActive = false):
            set State.TurboChargePct = ClampFloat(State.TurboChargePct + DeltaPct, 0.0, 100.0)

    UpdateDualLeaderboards<private>(
        Player:player,
        RecordKey:int,
        FinishTimeSec:float,
        StuntScore:int,
        BikeLabel:string,
        RiderName:string,
        MedalTier:int,
        FaultCount:int
    ):tuple(int, int) =
        Entry := level_leaderboard_entry{
            OwnerPlayer := Player,
            TimeSec := FinishTimeSec,
            StuntScore := StuntScore,
            BikeLabel := BikeLabel,
            RiderName := RiderName,
            MedalTier := MedalTier,
            FaultCount := FaultCount
        }
        CurTimes := if (T := LevelTimeBoards[RecordKey]) { T } else { array{} }
        NewTimes := UpsertBestTimeEntry(CurTimes, Entry)
        if (set LevelTimeBoards[RecordKey] = NewTimes) {}

        CurStunts := if (S := LevelStuntBoards[RecordKey]) { S } else { array{} }
        NewStunts := UpsertBestStuntEntry(CurStunts, Entry)
        if (set LevelStuntBoards[RecordKey] = NewStunts) {}

        var TimeRank:int = 1
        for (Idx -> E : NewTimes):
            if (E.OwnerPlayer = Player):
                set TimeRank = Idx + 1

        var StuntRank:int = 1
        for (Idx -> E : NewStunts):
            if (E.OwnerPlayer = Player):
                set StuntRank = Idx + 1
        (TimeRank, StuntRank)

    ComputeLeaderProgress<private>(Players:[]player)<transacts>:float =
        var BestProg:float = 0.0
        for (P : Players):
            if (St := PlayerStates[P]):
                if (St.ProgressFraction > BestProg):
                    set BestProg = St.ProgressFraction
        BestProg

    ComputeIsCatchUpActive<private>(
        State:player_race_state,
        LeaderProgress:float,
        IsMultiplayer:logic
    )<reads>:logic =
        if (IsMultiplayer? and State.HasStarted? and State.Finished = false and (LeaderProgress - State.ProgressFraction) >= 0.08):
            true
        else:
            false

    ClampInt<private>(Val:int, MinV:int, MaxV:int)<computes>:int =
        if (Val < MinV) { MinV } else if (Val > MaxV) { MaxV } else { Val }

    UpdateSkiJumpTracking<private>(
        Player:player,
        PlayerPos:vector3,
        State:player_race_state,
        TrackData:generated_track_data,
        NowTime:float
    ):void =
        if (TrackData.SkiJumpZones.Length = 0 or State.Finished? or State.IsStabilizing?):
            return
        # Ski jumps only score on a bike.
        if (IsPlayerRidingVehicle(Player) = false):
            if (State.IsInSkiJumpFlight?):
                set State.IsInSkiJumpFlight = false
                State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)
            return

        if (State.IsInSkiJumpFlight = false):
            for (Zone : TrackData.SkiJumpZones):
                if (Zone.Index > State.LastScoredSkiJumpIdx):
                    RelF := PlayerPos.Forward - Zone.TakeoffPos.Forward
                    LatErr := Abs(PlayerPos.Left - Zone.CenterLeftCm)
                    # The chute guarantees the takeoff speed: small pushes, like the turbo, and none to a stopped bike.
                    if (Zone.AssistSpeedCm > 0.0 and PlayerPos.Forward >= Zone.AssistStartF and RelF <= -350.0 and LatErr <= 450.0 and State.IsBoosterBusy = false):
                        if (PlayerPos.Up >= Zone.TakeoffPos.Up - 250.0, Char := Player.GetFortCharacter[], Bike := Char.GetVehicle[], Pad := VehicleBoosters[State.SlotIndex],Bike.IsOnGround[]):
                            ChuteSpeedCm := Bike.Speed * 100.0
                            if (ChuteSpeedCm > 400.0 and ChuteSpeedCm < Zone.AssistSpeedCm - 20.0 and State.ForwardSpeedCmPerSec > 300.0):
                                spawn { PushBikeToSpeed(State, Pad, Bike, ClampFloat(ChuteSpeedCm + 350.0, 0.0, Zone.AssistSpeedCm)) }
                    if (RelF >= -150.0 and RelF <= 900.0 and LatErr <= 750.0 and PlayerPos.Up >= Zone.TakeoffPos.Up - 160.0):
                        set State.IsInSkiJumpFlight = true
                        set State.ActiveSkiJumpIdx = Zone.Index
                        set State.ActiveSkiJumpLabel = Zone.Label
                        set State.JumpTakeoffPos = Zone.TakeoffPos
                        set State.JumpTakeoffTime = NowTime
                        State.Hud.UpdateSkiJumpMeter(true, Zone.Label, 0, 0)
            return

        FlightMetersFloat := HorizontalDistanceCm(State.JumpTakeoffPos, PlayerPos) / 100.0
        FlightMetersInt := if (M := Floor[FlightMetersFloat]) { M } else { 0 }
        AirtimeSec := NowTime - State.JumpTakeoffTime
        AirtimeTenths := if (T := Floor[AirtimeSec * 10.0]) { T } else { 0 }
        State.Hud.UpdateSkiJumpMeter(true, State.ActiveSkiJumpLabel, FlightMetersInt, AirtimeTenths)

        for (Zone : TrackData.SkiJumpZones):
            if (Zone.Index = State.ActiveSkiJumpIdx):
                if (PlayerPos.Forward >= Zone.LandingStartF and AirtimeSec >= 0.35):
                    # A real landing: wheels on the ground and inside the hill. The hill is curved, so its height is not checked.
                    IsOnHill := if (Char := Player.GetFortCharacter[], Bike := Char.GetVehicle[], Bike.IsOnGround[], Abs(PlayerPos.Left - Zone.CenterLeftCm) <= 1050.0) { true } else { false }

                    if (PlayerPos.Up < Zone.LandingEndUp - 180.0):
                        # Fell below the hill: the flight ends without points.
                        set State.IsInSkiJumpFlight = false
                        State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)
                    else if (IsOnHill?):
                        set State.IsInSkiJumpFlight = false
                        set State.LastScoredSkiJumpIdx = Zone.Index
                        State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)

                        SafeMeters := if (FlightMetersInt < 10) { 10 } else { FlightMetersInt }
                        LatOffset := Abs(PlayerPos.Left - Zone.CenterLeftCm)
                        var QualityText:message = T_LandOk
                        var Mult:float = 1.0
                        if (LatOffset <= 240.0):
                            set QualityText = T_LandPerfect
                            set Mult = 1.5
                        else if (LatOffset <= 480.0):
                            set QualityText = T_LandGood
                            set Mult = 1.2

                        BurnoffMult := ComputeSkiJumpBonusMultiplier(State.Profile)
                        Points := if (P := Floor[IntToFloat(SafeMeters) * 25.0 * Mult * BurnoffMult]) { P } else { SafeMeters * 25 }
                        set State.TotalJumpScore += Points
                        set State.TotalStuntScore += Points
                        if (SafeMeters > State.BestSkiJumpMeters):
                            set State.BestSkiJumpMeters = SafeMeters

                        JumpCoins := ClampInt(if (JC := Floor[IntToFloat(Points) * 0.06]) { JC } else { 40 }, 30, 150)
                        GrantCoinsToPlayer(Player, State, JumpCoins)
                        AddTurboCharge(State, 40.0)

                        PlaySfxForPlayer(Player, TrickLandingSfx)
                        if (Flash := ResolvedTrickFlashVfx?):
                            Flash.Pickup(Player)
                        if (LandVfx := LandingBurstVfx?):
                            SkiLandXform := transform{
                                Translation := vector3{
                                    Forward := PlayerPos.Forward,
                                    Left := PlayerPos.Left,
                                    Up := PlayerPos.Up + 50.0
                                },
                                Rotation := MakeFlatYawRotation(0.0),
                                Scale := vector3{Forward := 1.5, Left := 1.5, Up := 1.5}
                            }
                            if (LandVfx.TeleportTo[SkiLandXform]) {}
                            LandVfx.Restart()

                        State.Hud.ShowToast(
                            F_SkiJump(SafeMeters),
                            F_JumpGain(QualityText, Points, JumpCoins),
                            3,
                            3.6
                        )
                    else if (PlayerPos.Forward > Zone.LandingEndF):
                        set State.IsInSkiJumpFlight = false
                        set State.LastScoredSkiJumpIdx = Zone.Index
                        State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)

    UpdateCoDriverForPlayer<private>(
        PlayerPos:vector3,
        State:player_race_state,
        TrackData:generated_track_data
    ):void =
        if (State.Finished? or State.HasStarted = false):
            State.Hud.UpdateCoDriverCallout(false, 0, "", "", 0)
            return

        var BestDistCm:float = 999999.0
        var FoundCallout:logic = false
        var BestKind:track_callout_kind = track_callout_kind.None
        var BestLabel:string = ""
        var BestDetail:string = ""

        for (Callout : TrackData.Callouts):
            AheadCm := Callout.ForwardCm - PlayerPos.Forward
            if (AheadCm >= 1200.0 and AheadCm <= 18500.0 and AheadCm < BestDistCm):
                set BestDistCm = AheadCm
                set FoundCallout = true
                set BestKind = Callout.Kind
                set BestLabel = Callout.Label
                set BestDetail = Callout.Detail

        if (FoundCallout?):
            DistMeters := if (M := Floor[BestDistCm / 100.0]) { M } else { 50 }
            StyleKind := MapCalloutStyle(BestKind)
            State.Hud.UpdateCoDriverCallout(true, StyleKind, BestLabel, BestDetail, DistMeters)
        else:
            State.Hud.UpdateCoDriverCallout(false, 0, "", "", 0)

    MapCalloutStyle<private>(Kind:track_callout_kind)<computes>:int =
        case (Kind):
            track_callout_kind.BigJump => 1
            track_callout_kind.StepUp => 1
            track_callout_kind.StepDown => 1
            track_callout_kind.NarrowBridge => 2
            track_callout_kind.Whoops => 3
            track_callout_kind.Hairpin => 4
            track_callout_kind.Fork => 5
            track_callout_kind.Finish => 6
            track_callout_kind.SkiJump => 7
            track_callout_kind.TrialsObstacle => 8
            _ => 0

    HandleFallRespawn<private>(
        Player:player,
        Char:fort_character,
        State:player_race_state,
        TrackData:generated_track_data,
        NowTime:float,
        IsDismountRecovery:logic
    ):void =
        IsQuickRepeat := if (IsDismountRecovery = false and NowTime - State.LastRespawnTime < 3.0) { true } else { false }
        var TargetCpIdx:int = State.HighestCheckpoint
        var ForwardNudgeCm:float = 0.0
        var ApplyPenalty:logic = true

        if (IsQuickRepeat?):
            set State.ConsecutiveQuickFalls += 1
            set ApplyPenalty = false
            if (State.ConsecutiveQuickFalls >= 2):
                set TargetCpIdx = if (State.HighestCheckpoint > 0) { State.HighestCheckpoint - 1 } else { 0 }
                set State.HighestCheckpoint = TargetCpIdx
                set State.ConsecutiveQuickFalls = 0
                set State.LastPulseTarget = -1
            else:
                set ForwardNudgeCm = 300.0
        else:
            set State.ConsecutiveQuickFalls = 0

        set State.LastRespawnTime = NowTime
        set State.IsStabilizing = true
        set State.IsTurboActive = false

        RespawnTarget := ResolveCheckpointPose(TargetCpIdx, TrackData)
        SafeDir := NormalizeOrForward(vector3{
            Forward := RespawnTarget(1).Forward,
            Left := RespawnTarget(1).Left,
            Up := 0.0
        })
        SafeHeight := ClampFloat(RespawnHeightOffsetCm, 35.0, 90.0)
        TargetPos := vector3{
            Forward := RespawnTarget(0).Forward + SafeDir.Forward * ForwardNudgeCm,
            Left := RespawnTarget(0).Left + SafeDir.Left * ForwardNudgeCm,
            Up := RespawnTarget(0).Up + SafeHeight
        }
        TargetRot := MakeHorizontalDirectionRotation(SafeDir)

        if (ApplyPenalty? and State.HasStarted? and State.Finished = false):
            EffPenalty := ComputeEffectiveFallPenalty(FallPenaltySeconds, State.Profile)
            set State.FallCount += 1
            set State.PenaltySeconds += EffPenalty
            PlaySfxForPlayer(Player, FaultSfx)
            if (Aura := ResolvedNitroAuraVfx?):
                Aura.Clear(Player)
            if (SAura := ResolvedSnowAuraVfx?):
                SAura.Clear(Player)
            PenTenths := if (PT := Floor[EffPenalty * 10.0]) { PT } else { 30 }
            PenWhole := if (PW := Quotient[PenTenths, 10]) { PW } else { 3 }
            PenDec := if (PD := Mod[PenTenths, 10]) { PD } else { 0 }
            DestLabel := if (TargetCpIdx > 0) { F_CheckpointName(TargetCpIdx) } else { T_Start }
            State.Hud.ShowToast(
                F_Fault(State.FallCount, "{PenWhole}.{PenDec}"),
                F_BackOnTrack(DestLabel),
                2,
                2.0
            )
        else if (IsQuickRepeat?):
            DestLabel := if (TargetCpIdx > 0) { F_CheckpointName(TargetCpIdx) } else { T_Start }
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "RECUPERACIÓN SEGURA ANTIBUCLE", "SAFE ANTI-LOOP RECOVERY"),
                F_NoExtraFault(DestLabel),
                0,
                2.0
            )
        else:
            State.Hud.ShowToast(
                Tr(State.Hud.Lang, "RECOLOCADO EN SALIDA", "BACK AT THE START"),
                Tr(State.Hud.Lang, "Cruza el arco SALIDA para iniciar el cronómetro", "Cross the START gate to start the clock"),
                0,
                1.8
            )

        AllowBikeRespawn := if (TargetCpIdx = 0 or IsQuickRepeat?) { true } else { false }
        # EnsureMountedOnRestart = true: a rider who got off the bike (or respawned on foot) gets a bike back.
        ExitSpeedCm := if (TargetCpIdx = 0) { OriginExitSpeedCm } else { RespawnExitSpeedCm }
        spawn { StabilizeRespawnPose(Player, Char, State, TargetPos, TargetRot, ExitSpeedCm, AllowBikeRespawn, true) }

    # A physics glitch launched the bike (seen at 1,600 km/h, clearing a whole stage in 3.5 s): put the rider
    # back at the last checkpoint with no fault. StabilizeRespawnPose swaps the launched bike for a new one.
    RescueRunawayBike<private>(Player:player, Char:fort_character, State:player_race_state, TrackData:generated_track_data):void =
        set State.IsStabilizing = true
        set State.IsTurboActive = false
        set State.IsAirborne = false
        set State.PendingComboCount = 0
        set State.PendingComboPoints = 0
        set State.LastTrickName = ""
        State.Hud.UpdateTrickCombo(false, 0, Raw(""), 0)
        set State.IsInSkiJumpFlight = false
        State.Hud.UpdateSkiJumpMeter(false, "", 0, 0)
        CpPose := ResolveCheckpointPose(State.HighestCheckpoint, TrackData)
        SafeDir := NormalizeOrForward(vector3{Forward := CpPose(1).Forward, Left := CpPose(1).Left, Up := 0.0})
        TargetPos := vector3{
            Forward := CpPose(0).Forward,
            Left := CpPose(0).Left,
            Up := CpPose(0).Up + ClampFloat(RespawnHeightOffsetCm, 35.0, 90.0)
        }
        ExitSpeedCm := if (State.HighestCheckpoint = 0) { OriginExitSpeedCm } else { RespawnExitSpeedCm }
        State.Hud.ShowToast(
            Tr(State.Hud.Lang, "MOTO RECUPERADA", "BIKE RECOVERED"),
            Tr(State.Hud.Lang, "La moto salió disparada · sin fallo", "The bike was launched · no fault"),
            0,
            2.0
        )
        spawn { StabilizeRespawnPose(Player, Char, State, TargetPos, MakeHorizontalDirectionRotation(SafeDir), ExitSpeedCm, true, true) }

    # Attempts collision-free teleport of the player's active vehicle (or on-foot character)
    # trying progressive height and horizontal clearance offsets if the exact pose is blocked.
    TryTeleportBikeOrChar<private>(
        Char:fort_character,
        BasePos:vector3,
        TargetRot:rotation
    ):logic =
        if (Bike := Char.GetVehicle[]):
            Offsets := array{
                vector3{Forward := 0.0, Left := 0.0, Up := 0.0},
                vector3{Forward := 0.0, Left := 0.0, Up := 110.0},
                vector3{Forward := 0.0, Left := 0.0, Up := 220.0},
                vector3{Forward := 160.0, Left := 0.0, Up := 140.0},
                vector3{Forward := -160.0, Left := 0.0, Up := 140.0},
                vector3{Forward := 0.0, Left := 160.0, Up := 140.0},
                vector3{Forward := 0.0, Left := -160.0, Up := 140.0}
            }
            for (Off : Offsets):
                Cand := vector3{
                    Forward := BasePos.Forward + Off.Forward,
                    Left := BasePos.Left + Off.Left,
                    Up := BasePos.Up + Off.Up
                }
                if (Bike.TeleportTo[Cand, TargetRot]):
                    return true
            return false

        FootOffsets := array{
            vector3{Forward := 0.0, Left := 0.0, Up := 0.0},
            vector3{Forward := 0.0, Left := 0.0, Up := 110.0}
        }
        for (Off : FootOffsets):
            Cand := vector3{
                Forward := BasePos.Forward + Off.Forward,
                Left := BasePos.Left + Off.Left,
                Up := BasePos.Up + Off.Up
            }
            if (Char.TeleportTo[Cand, TargetRot]):
                return true
        false

    # movement_modulator_device.Activate(Player) only launches the CHARACTER, and a seated rider
    # ignores it, so the bike never sped up. A modulator does push a VEHICLE that touches its pad:
    # move the pad under the bike, aligned with it, let it fire, then park it again.
    # LeadCm places the pad ahead of the bike so a fast bike does not leave it behind.
    PushBikeWithPad<private>(Pad:movement_modulator_device, Bike:fort_vehicle, ParkLeft:float, SlotIdx:int, LeadCm:float)<suspends>:void =
        BikeXform := Bike.GetGlobalTransform()
        Lead := BikeXform.Rotation.GetForwardAxis() * LeadCm
        MovePadUnder(Pad, BikeXform.Translation + Lead, BikeXform.Rotation)
        Sleep(0.10)
        ParkPad(Pad, ParkLeft, SlotIdx)

    # Sets the bike speed (cm/s) along its own forward direction. The pad REPLACES the speed, so callers
    # must pass a target at or above the current speed unless they want to brake.
    PushBikeToSpeed<private>(State:player_race_state, Pad:movement_modulator_device, Bike:fort_vehicle, SpeedCm:float)<suspends>:void =
        if (State.IsBoosterBusy?):
            Sleep(0.05)
            return
        set State.IsBoosterBusy = true
        ConfigureSpeedPad(Pad, SpeedCm)
        PushBikeWithPad(Pad, Bike, VehicleBoosterParkLeft, State.SlotIndex, SpeedCm * 0.05)
        set State.IsBoosterBusy = false

    ConfigureSpeedPad<private>(Pad:movement_modulator_device, SpeedCm:float):void =
        set Pad.Speed = false
        set Pad.ResetDelay = 0.0
        set Pad.Impulse = option{movement_modulator_impulse{
            Impulse := vector3{Forward := SpeedCm, Left := 0.0, Up := 0.0},
            ShouldApplyUpwardImpulseToProps := false,
            ShouldUseInstigatorForward := false
        }}

    # Progressive Turbo: small pushes from the real speed up to CapCm, only on the ground.
    # A push that misses the bike costs nothing: the next one starts again from the measured speed.
    RunTurboPushAsync<private>(Player:player, State:player_race_state, Pad:movement_modulator_device, CapCm:float)<suspends>:void =
        set State.TurboRunId += 1
        MyRun := State.TurboRunId
        var SpeedCm:float = State.RealSpeedCmPerSec
        loop:
            if (IsRaceActive = false or State.IsTurboActive = false or State.TurboRunId <> MyRun):
                break
            if (Char := Player.GetFortCharacter[], Bike := Char.GetVehicle[]):
                StartTime := GetSimulationElapsedTime()
                StartPos := Bike.GetGlobalTransform().Translation
                CanPush := if (State.IsInVerticalLoop = false, State.IsStabilizing = false, SpeedCm < CapCm, not Bike.IsInAir[]) { true } else { false }
                if (CanPush?):
                    PushBikeToSpeed(State, Pad, Bike, ClampFloat(SpeedCm + TurboStepCmPerSec, 0.0, CapCm))
                else:
                    Sleep(0.10)
                Sleep(0.08)
                Elapsed := GetSimulationElapsedTime() - StartTime
                MovedCm := VectorDistance(StartPos, Bike.GetGlobalTransform().Translation)
                if (Elapsed > 0.02 and MovedCm < 1500.0):
                    set SpeedCm = MovedCm / Elapsed
                else:
                    set SpeedCm = State.RealSpeedCmPerSec
            else:
                Sleep(0.10)

    MovePadUnder<private>(Pad:movement_modulator_device, Pos:vector3, Rot:rotation):void =
        PadXform := transform{
            Translation := vector3{Forward := Pos.Forward, Left := Pos.Left, Up := Pos.Up - 10.0},
            Rotation := Rot,
            Scale := vector3{Forward := 1.0, Left := 1.0, Up := 1.0}
        }
        if (Pad.TeleportTo[PadXform]) {}

    ParkPad<private>(Pad:movement_modulator_device, ParkLeft:float, SlotIdx:int):void =
        ParkXform := transform{
            Translation := vector3{Forward := -BoosterParkStepCm * IntToFloat(SlotIdx),Left := ParkLeft, Up := BoosterParkUp},
            Rotation := MakeFlatYawRotation(0.0),
            Scale := vector3{Forward := 1.0, Left := 1.0, Up := 1.0}
        }
        if (Pad.TeleportTo[ParkXform]) {}

    ResolveTargetBikeSpawner<private>(State:player_race_state)<reads>:?vehicle_spawner_device =
        if (LastSp := State.LastBikeSpawner?):
            return option{LastSp}
        UseSport := if (
            (State.ActiveRidingBikeKind = 1 or State.Profile.SelectedBikeKind = 1) and
            State.Profile.SportBikeUnlocked?
        ) { true } else { false }
        if (UseSport?):
            SportIdx := GetBikeSlotIndex(State.SlotIndex, SportBikeSpawners.Length)
            if (Sp := SportBikeSpawners[SportIdx]):
                return option{Sp}
        DirtIdx := GetBikeSlotIndex(State.SlotIndex, DirtBikeSpawners.Length)
        if (Sp := DirtBikeSpawners[DirtIdx]):
            return option{Sp}
        false

    TryAssignDriverWithRetry<private>(
        Player:player,
        Char:fort_character,
        Spawner:vehicle_spawner_device,
        MaxAttempts:int,
        StepSleep:float
    )<suspends>:logic =
        for (Attempt := 0..MaxAttempts - 1):
            if (not IsRaceActive?):
                return false
            if (Char.GetVehicle[]):
                return true
            Spawner.AssignDriver(Player)
            Sleep(StepSleep)
            if (Char.GetVehicle[]):
                return true
        false

    # Guarantees the player is seated on a live bike before teleporting to the checkpoint:
    # 1) First mounts the existing live bike directly (instant, zero respawn delay).
    # 2) If unavailable/forced, respawns the vehicle, awaits SpawnedEvent, and retries AssignDriver.
    # 3) If distance from Origin Pad blocked AssignDriver, hops the character beside the spawner
    #    briefly to mount, then StabilizeRespawnPose teleports the mounted bike straight to the checkpoint!
    EnsurePlayerMountedOnBike<private>(
        Player:player,
        Char:fort_character,
        State:player_race_state,
        ForceRespawn:logic
    )<suspends>:logic =
        if (ForceRespawn = false and Char.GetVehicle[]):
            return true

        MaybeSpawner := ResolveTargetBikeSpawner(State)
        if (Sp := MaybeSpawner?):
            if (ForceRespawn = false):
                MountedExisting := TryAssignDriverWithRetry(Player, Char, Sp, 3, 0.12)
                if (MountedExisting?):
                    return true

            Sp.RespawnVehicle()
            race:
                block:
                    _Spawned := Sp.SpawnedEvent.Await()
                    Sleep(0.0)
                block:
                    Sleep(1.2)
            Sleep(0.22)
            MountedFresh := TryAssignDriverWithRetry(Player, Char, Sp, 5, 0.18)
            if (MountedFresh?):
                return true

            # Distance fallback: move character beside Origin spawners briefly to mount cleanly.
            OriginMountPos := vector3{Forward := 200.0, Left := 0.0, Up := 1595.0}
            OriginMountRot := MakeHorizontalDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0})
            if (Char.TeleportTo[OriginMountPos, OriginMountRot]) {}
            Sleep(0.15)
            MountedNear := TryAssignDriverWithRetry(Player, Char, Sp, 5, 0.18)
            if (MountedNear?):
                return true

        # Last-resort fallback to this player's dedicated DirtBike slot if another spawner was busy/blocked.
        FallbackIdx := GetBikeSlotIndex(State.SlotIndex, DirtBikeSpawners.Length)
        if (FallbackSp := DirtBikeSpawners[FallbackIdx]):
            FallbackSp.RespawnVehicle()
            race:
                block:
                    _FallbackSpawned := FallbackSp.SpawnedEvent.Await()
                    Sleep(0.0)
                block:
                    Sleep(1.2)
            Sleep(0.22)
            set State.ActiveRidingBikeKind = 0
            set State.LastBikeSpawner = option{FallbackSp}
            return TryAssignDriverWithRetry(Player, Char, FallbackSp, 5, 0.18)
        false

    StabilizeRespawnPose<private>(
        Player:player,
        Char:fort_character,
        State:player_race_state,
        TargetPos:vector3,
        TargetRot:rotation,
        ExitSpeedCm:float,
        AllowVehicleRespawn:logic,
        EnsureMountedOnRestart:logic
    )<suspends>:void =
        var DidVehicleRecovery:logic = false
        ResetAirState(State)

        # If restarting/recovering while dismounted, guarantee the player is mounted on a bike BEFORE teleporting!
        if (EnsureMountedOnRestart?):
            if (not Char.GetVehicle[]):
                # Let the dismount (and a track just rebuilt) settle before mounting again.
                Sleep(0.3)
                Mounted := EnsurePlayerMountedOnBike(Player, Char, State, false)
                if (Mounted?):
                    set DidVehicleRecovery = true
                Sleep(0.10)

        # TeleportTo keeps the momentum and the pad cannot catch a launched bike: change it for a new one.
        if (LaunchedBike := Char.GetVehicle[], LaunchedBike.Speed > MaxSaneBikeSpeedMps):
            _Replaced := EnsurePlayerMountedOnBike(Player, Char, State, true)
            set DidVehicleRecovery = true
            Sleep(0.10)

        if (not IsRaceActive?):
            set State.IsStabilizing = false
            return

        # ONE visible teleport. TeleportTo keeps the fall speed, so the speed pad waits at the target
        # and replaces it with ExitSpeedCm as soon as the bike arrives.
        var WaitTries:int = 0
        loop:
            if (State.IsBoosterBusy = false or WaitTries >= 6):
                break
            set WaitTries += 1
            Sleep(0.05)
        set State.IsBoosterBusy = true
        if (Pad := VehicleBoosters[State.SlotIndex]):
            ConfigureSpeedPad(Pad, ExitSpeedCm)
            MovePadUnder(Pad, TargetPos, TargetRot)

        Moved := TryTeleportBikeOrChar(Char, TargetPos, TargetRot)
        if (Moved = false and AllowVehicleRespawn? and DidVehicleRecovery = false):
            # Bike is wedged/blocked so TeleportTo failed: respawn a fresh vehicle, mount & teleport!
            _Recovered := EnsurePlayerMountedOnBike(Player, Char, State, true)
            Sleep(0.10)
            TryTeleportBikeOrChar(Char, TargetPos, TargetRot)

        # If the bike still moves too fast the pad missed it: brake it again without moving it back.
        var BrakeTries:int = 0
        loop:
            if (Bike := Char.GetVehicle[], Pad := VehicleBoosters[State.SlotIndex], BrakeTries < 4):
                StartPos := Bike.GetGlobalTransform().Translation
                StartTime := GetSimulationElapsedTime()
                Sleep(0.10)
                Elapsed := GetSimulationElapsedTime() - StartTime
                MovedCm := VectorDistance(StartPos, Bike.GetGlobalTransform().Translation)
                if (Elapsed > 0.02 and MovedCm / Elapsed <= ExitSpeedCm * 1.4 + 200.0):
                    break
                set BrakeTries += 1
                ParkPad(Pad, VehicleBoosterParkLeft, State.SlotIndex)
                Sleep(0.05)
                PushBikeWithPad(Pad, Bike, VehicleBoosterParkLeft, State.SlotIndex, 60.0)
            else:
                break
        if (Pad := VehicleBoosters[State.SlotIndex]):
            ParkPad(Pad, VehicleBoosterParkLeft, State.SlotIndex)
        set State.IsBoosterBusy = false
        # Launched by the teleport itself: last resort, a new bike at the target.
        if (WildBike := Char.GetVehicle[], WildBike.Speed > MaxSaneBikeSpeedMps):
            _Swapped := EnsurePlayerMountedOnBike(Player, Char, State, true)
            Sleep(0.10)
            TryTeleportBikeOrChar(Char, TargetPos, TargetRot)
        set State.RealSpeedCmPerSec = ExitSpeedCm
        set State.PrevForwardCm = TargetPos.Forward
        set State.LastRespawnTime = GetSimulationElapsedTime()
        set State.DismountedSince = -1.0
        set State.IsStabilizing = false

    RunNextLevelTransition<private>(
        TrackGen:track_generator_component,
        Playspace:fort_playspace,
        CompletedSeed:int,
        CompletedLevel:int,
        CompletedArchetypeName:string
    )<suspends>:void =
        NextLevel := CompletedLevel + 1
        NextSeed := CompletedSeed + SeedStepPerLevel
        IsMultiWait := if (Playspace.GetPlayers().Length > 1) { true } else { false }
        # The showcase track belongs to no cup, so it gives no points.
        IsShowcaseStage := TrackGen.GetTrackData().IsShowcase

        if (IsMultiWait?):
            # Phase 1: give unfinished riders some time to cross Finish while refreshing live rival progress!
            var WaitRem:int = FinishCutoffSeconds
            loop:
                if (not IsRaceActive? or ModeSwitchActive? or WaitRem <= 0):
                    break
                CurPlayers := Playspace.GetPlayers()
                var AllFinished:logic = true
                for (ActiveP : CurPlayers):
                    # Nobody waits for a player who is in the menu.
                    if (ActiveSt := PlayerStates[ActiveP], ActiveSt.Finished = false, IsInFrontMenu(ActiveSt) = false):
                        set AllFinished = false
                if (AllFinished?):
                    break
                for (P : CurPlayers):
                    if (State := PlayerStates[P]):
                        if (State.Finished?):
                            LiveStandings := BuildMultiplayerStageStandings(P, State.Hud.Lang, CurPlayers, false)
                            State.Hud.UpdateVictoryStandings(option{LiveStandings})
                            State.Hud.UpdateVictoryWaitingRivals(WaitRem)
                        else:
                            PlayerNextLabel := BuildNextStageLabel(State.Hud.Lang, NextLevel)
                            State.Hud.ShowToast(
                                F_FinishWait(WaitRem),
                                F_FinalPodium(PlayerNextLabel),
                                0,
                                1.1
                            )
                Sleep(1.0)
                set WaitRem -= 1

            if (not IsRaceActive? or ModeSwitchActive?):
                set StagePodiumLocked = false
                set StageTransitionActive = false
                return

            # Phase 2: lock stage results, show full multiplayer podium to EVERY rider (including DNF),
            # and hold a full 8-second reading window so even the last finisher can compare all times & scores!
            set StagePodiumLocked = true
            FinalPlayers := Playspace.GetPlayers()
            AwardStagePoints(FinalPlayers, IsShowcaseStage)
            PodiumSeconds := StagePodiumSeconds
            for (P : FinalPlayers):
                if (State := PlayerStates[P]):
                    FinalStandings := BuildMultiplayerStageStandings(P, State.Hud.Lang, FinalPlayers, true)
                    PlayerNextLabel := BuildNextStageLabel(State.Hud.Lang, NextLevel)
                    if (State.Finished?):
                        State.Hud.UpdateVictoryStandings(option{FinalStandings})
                        State.Hud.UpdateVictoryCountdown(PlayerNextLabel, PodiumSeconds)
                    else:
                        ProgPct := if (Pct := Floor[State.ProgressFraction * 100.0]) { Pct } else { 0 }
                        State.Hud.ShowStageTimeoutSummary(
                            CompletedLevel,
                            CompletedArchetypeName,
                            ProgPct,
                            State.FallCount,
                            State.TotalStuntScore,
                            option{FinalStandings},
                            PlayerNextLabel,
                            PodiumSeconds
                        )

            var PodiumRem:int = PodiumSeconds
            loop:
                if (not IsRaceActive? or ModeSwitchActive? or PodiumRem <= 0):
                    break
                for (P -> State : PlayerStates):
                    PlayerNextLabel := BuildNextStageLabel(State.Hud.Lang, NextLevel)
                    State.Hud.UpdateVictoryCountdown(PlayerNextLabel, PodiumRem)
                Sleep(1.0)
                # The next stage waits for the end of a vote.
                if (IsVoteActive = false):
                    set PodiumRem -= 1
        else:
            AwardStagePoints(Playspace.GetPlayers(), IsShowcaseStage)
            TotalWait := if (VictoryCelebrationSeconds < 3) { 3 } else { VictoryCelebrationSeconds }
            var Remaining:int = TotalWait
            loop:
                if (not IsRaceActive? or ModeSwitchActive? or Remaining <= 0):
                    break
                for (P -> State : PlayerStates):
                    PlayerNextLabel := BuildNextStageLabel(State.Hud.Lang, NextLevel)
                    if (State.Finished?):
                        State.Hud.UpdateVictoryCountdown(PlayerNextLabel, Remaining)
                Sleep(1.0)
                set Remaining -= 1

        # The overall standings come after the result of the stage. The ones of the last stage are in FinishCupAsync.
        if (CupEntries.Length > 1 and IsShowcaseStage = false and IsCupFinalLevel(CompletedLevel) = false):
            set StagePodiumLocked = true
            var OverallRem:int = OverallSeconds
            for (P -> State : PlayerStates):
                Subhead := if (IsArchetypeLocked?) { F_AfterLevel(GetRunningCupLabel(State.Hud.Lang), CompletedLevel) } else { F_AfterStage(GetRunningCupLabel(State.Hud.Lang), CompletedLevel, ArchetypeCount) }
                State.Hud.ShowOverallCard(V_Overall, Subhead, BuildOverallTable(P), F_NextUp(BuildNextStageLabel(State.Hud.Lang, NextLevel), OverallRem))
            loop:
                if (not IsRaceActive? or ModeSwitchActive? or OverallRem <= 0):
                    break
                for (P -> State : PlayerStates):
                    State.Hud.UpdateVictoryCountdown(BuildNextStageLabel(State.Hud.Lang, NextLevel), OverallRem)
                Sleep(1.0)
                if (IsVoteActive = false):
                    set OverallRem -= 1

        if (not IsRaceActive? or ModeSwitchActive?):
            set StagePodiumLocked = false
            set StageTransitionActive = false
            return

        if (IsShowcaseStage?):
            set StagePodiumLocked = true
            set IsCupChoicePending = GetIsMultiplayerNow()
            ReturnToMenuAsync(TrackGen, Playspace, CupsViewIdx)
            return

        if (IsCupFinalLevel(CompletedLevel)?):
            FinishCupAsync(TrackGen, Playspace)
            return

        for (P -> State : PlayerStates):
            ForceStopTrialsSideCamera(P, State)
            if (State.Finished? or StagePodiumLocked?):
                PlayerNextLabel := BuildNextStageLabel(State.Hud.Lang, NextLevel)
                State.Hud.UpdateVictoryCountdown(PlayerNextLabel, 0)

        TrackGen.RebuildTrackWithMode(NextSeed, NextLevel, IsArchetypeLocked, LockedArchetype, GetRunningCupIdx())
        # A vote asked for during the build decides whether this stage is raced.
        loop:
            if (IsVoteActive = false or not IsRaceActive?):
                break
            Sleep(0.2)
        if (not IsRaceActive? or ModeSwitchActive?):
            set StagePodiumLocked = false
            set StageTransitionActive = false
            return
        NewTrack := TrackGen.GetTrackData()
        set ActiveStageLevel = NewTrack.DifficultyLevel
        set ActiveSurfaceType = NewTrack.SurfaceType
        set ActiveArchetype = NewTrack.Archetype
        SyncStageDevices(NewTrack)
        ArchSig := GetArchetypeIndex(NewTrack.Archetype)
        set LastSyncedTrackSig = NewTrack.Seed * 10000 + NewTrack.DifficultyLevel * 10 + ArchSig

        IsTrialsNow := if (NewTrack.Archetype = track_archetype.AlpineTrials) { true } else { false }
        Players := Playspace.GetPlayers()
        SendStrayBikesHome()
        PrepareStageStart(Players)
        var SlotIdx:int = 0
        for (P : Players):
            if (State := PlayerStates[P]):
                ForceStopTrialsSideCamera(P, State)
                State.EndWelcomeLoanIfRaced()
                State.ResetForNewStage()
                if (Rec := FindLevelRecord(State.Profile, RecordKeyBase + NextLevel)?):
                    set State.BestStageTime = Rec.BestTimeSec
                else:
                    set State.BestStageTime = 0.0
                RefreshPlayerObjectivePulse(P, State, NewTrack)
                if (IsTrialsNow?):
                    TrialsNextSub := Tr(State.Hud.Lang, "Cámara lateral 78° · ¡0 fallos y rapidez para Medalla Platino!", "78° side camera · 0 faults and speed for the Platinum Medal!")
                    State.Hud.ShowToast(
                        F_LevelHead(NextLevel, T_Trials),
                        TrialsNextSub,
                        3,
                        4.2
                    )
                else:
                    State.Hud.ShowToast(
                        F_LevelHead(NextLevel, FindText(NewTrack.ArchetypeName)),
                        F_SurfaceReady(FindText(NewTrack.SurfaceName)),
                        0,
                        3.8
                    )
            if (Char := P.GetFortCharacter[]):
                GridSlot := if (StSlot := PlayerStates[P]) { StSlot.SlotIndex } else { SlotIdx }
                LeftOffset := ComputeOriginSlotLeft(GridSlot)
                OriginPos := vector3{Forward := 640.0, Left := LeftOffset, Up := 1595.0}
                OriginRot := MakeHorizontalDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0})
                if (State := PlayerStates[P]):
                    if (ShouldLockPlayerControls(State) = false):
                        spawn { RunStartCountdownAsync(P, State, OriginPos, OriginRot) }
                else:
                    TryTeleportBikeOrChar(Char, OriginPos, OriginRot)
            set SlotIdx += 1

        set StagePodiumLocked = false
        set StageTransitionActive = false

    # End of a cup: shows every rider the summary of the nine stages, then takes everyone back to the start with
    # stage 1 ready and the Cups menu open, to play it again or pick another cup.
    FinishCupAsync<private>(TrackGen:track_generator_component, Playspace:fort_playspace)<suspends>:void =
        set StagePodiumLocked = true
        TotalSec := if (CupSummarySeconds < 5) { 5 } else { CupSummarySeconds }
        for (P -> State : PlayerStates):
            ForceStopTrialsSideCamera(P, State)

        # First the champion and the overall standings, and then the own results of each rider.
        Finalists := SortCupEntries(CupEntries)
        if (Finalists.Length > 1, Winner := Finalists[0]):
            var ChampionRem:int = OverallSeconds + 4
            for (P -> State : PlayerStates):
                PlaySfxForPlayer(P, VictorySfx)
                State.Hud.ShowOverallCard(F_CupComplete(GetRunningCupLabel(State.Hud.Lang)), F_Champion(Winner.Rider), BuildOverallTable(P), F_CupMenu(ChampionRem))
            loop:
                if (not IsRaceActive? or ModeSwitchActive? or ChampionRem <= 0):
                    break
                for (P -> State : PlayerStates):
                    State.Hud.UpdateCardCountdown(F_CupMenu(ChampionRem))
                Sleep(1.0)
                if (IsVoteActive = false):
                    set ChampionRem -= 1

        for (P -> State : PlayerStates):
            State.Hud.ShowCupSummary(GetRunningCupLabel(State.Hud.Lang), State.CupResults, TotalSec)

        var Remaining:int = TotalSec
        loop:
            # Nobody is reading any more once every rider has opened the main menu.
            var IsAnyoneReading:logic = false
            for (P : Playspace.GetPlayers()):
                if (State := PlayerStates[P], State.Title.IsOpen = false):
                    set IsAnyoneReading = true
                    State.Hud.UpdateCupSummaryCountdown(Remaining)
            if (IsRaceActive = false or ModeSwitchActive? or (IsVoteActive = false and (IsAnyoneReading = false or Remaining <= 0))):
                break
            Sleep(1.0)
            if (IsVoteActive = false):
                set Remaining -= 1

        # A vote has already taken everybody to another track.
        if (ModeSwitchActive?):
            set StagePodiumLocked = false
            set StageTransitionActive = false
        else:
            set IsCupChoicePending = GetIsMultiplayerNow()
            ReturnToMenuAsync(TrackGen, Playspace, CupsViewIdx)

    # Takes everyone back to the start with stage 1 of the cup ready and the main menu open on that view.
    ReturnToMenuAsync<private>(TrackGen:track_generator_component, Playspace:fort_playspace, ViewIdx:int)<suspends>:void =
        if (IsRaceActive?):
            set ModeSwitchActive = true
            SwitchStageModeAsync(TrackGen, Playspace, ComputeStartSeedForCurrentPack(0, false), 1, false, track_archetype.AlpineRidge)
            # The clock waits until somebody leaves the menu.
            set StageStartTime = -1.0
            for (P : Playspace.GetPlayers()):
                if (State := PlayerStates[P], State.HasOpenedStartModeMenu?):
                    # The countdown takes the rider to the Origin; with the menu open it leaves the start to the menu.
                    if (State.IsCountdown = false):
                        OriginPos := vector3{Forward := 640.0, Left := ComputeOriginSlotLeft(State.SlotIndex), Up := 1595.0}
                        OriginRot := MakeHorizontalDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0})
                        spawn { RunStartCountdownAsync(P, State, OriginPos, OriginRot) }
                    if (State.Title.IsOpen = false):
                        OpenTitleForPlayer(P, State, ViewIdx)
        set StagePodiumLocked = false
        set StageTransitionActive = false

    IsBetterStageStanding<private>(A:player_race_state, B:player_race_state)<reads>:logic =
        if (A.Finished? and B.Finished = false):
            true
        else if (A.Finished = false and B.Finished?):
            false
        else if (A.Finished? and B.Finished?):
            if (A.FinishTime < B.FinishTime):
                true
            else if (A.FinishTime > B.FinishTime):
                false
            else if (A.TotalStuntScore > B.TotalStuntScore):
                true
            else:
                false
        else:
            if (A.ProgressFraction > B.ProgressFraction):
                true
            else if (A.ProgressFraction < B.ProgressFraction):
                false
            else if (A.TotalStuntScore > B.TotalStuntScore):
                true
            else:
                false

    BuildMultiplayerStageStandings<private>(
        ViewerPlayer:player,
        Lang:int,
        ActivePlayers:[]player,
        IsFinalCutoff:logic
    ):stage_standings =
        var Lines:[]table_line = array{}
        for (P : SortStageRiders(ActivePlayers)):
            if (St := PlayerStates[P]):
                ProgPct := if (Pct := Floor[St.ProgressFraction * 100.0]) { Pct } else { 0 }
                TimeCell := if (St.Finished?):
                    Raw(FormatRaceTime(St.FinishTime))
                else if (IsFinalCutoff?):
                    F_Dnf(ProgPct)
                else:
                    F_OnTrack(ProgPct)
                MedalCell := if (St.Finished?) { GetMedalName(St.StageMedalTier) } else { Raw("—") }
                # The points are only given when the stage is over for everybody.
                var PointsCell:string = "—"
                if (IsFinalCutoff?):
                    for (Entry : CupEntries, Entry.Rider = P):
                        set PointsCell = "+{Entry.LastPoints}"
                Line := table_line:
                    Cells := array{Raw("{Lines.Length + 1}"), F_NameTag(P, Raw("")), TimeCell, MedalCell, Raw("{St.FallCount}"), Raw(PointsCell)}
                    IsViewer := if (P = ViewerPlayer) { true } else { false }
                set Lines += array{Line}
        var Footer:message = Raw("")
        if (IsFinalCutoff?, StuntsRider := BestStuntsRider?):
            set Footer = F_BestStunts(StuntsRider, BestStuntsPoints)
        stage_standings{Lines := Lines, Footer := Footer}

    # Riders of the stage from first to last.
    SortStageRiders<private>(Riders:[]player)<transacts>:[]player =
        var Sorted:[]player = array{}
        for (P : Riders, St := PlayerStates[P]):
            var Before:[]player = array{}
            var After:[]player = array{}
            for (Other : Sorted, OtherSt := PlayerStates[Other]):
                if (IsBetterStageStanding(St, OtherSt)?):
                    set After += array{Other}
                else:
                    set Before += array{Other}
            set Sorted = Before + array{P} + After
        Sorted

    # End of a stage: 10, 7, 5 and 3 points for the riders who finished, and one more for the best stunts among them.
    AwardStagePoints<private>(Riders:[]player, IsShowcaseStage:logic):void =
        set BestStuntsRider = false
        if (IsShowcaseStage?):
            return
        for (Idx -> Entry : SortCupEntries(CupEntries)):
            set Entry.PrevRank = Idx + 1
            set Entry.LastPoints = 0
        for (P : Riders, St := PlayerStates[P]):
            IsKnown := if (Entry := FindCupEntry[P]) { true } else { false }
            if (IsKnown = false):
                set CupEntries += array{cup_rider_entry{Rider := P}}

        Ordered := SortStageRiders(Riders)
        var BestStunts:int = 0
        for (P : Ordered, St := PlayerStates[P], St.Finished?, St.TotalStuntScore > BestStunts):
            set BestStunts = St.TotalStuntScore
            set BestStuntsRider = option{P}
        for (Idx -> P : Ordered):
            if (St := PlayerStates[P], St.Finished?, Entry := FindCupEntry[P]):
                StuntsPoint := if (BestStuntsRider? = P) { BestStuntsPoints } else { 0 }
                set Entry.LastPoints = GetPlacePoints(Idx + 1) + StuntsPoint
                set Entry.Points += Entry.LastPoints
                set Entry.StagesFinished += 1
                set Entry.TotalSec += St.FinishTime
                set Entry.StuntPoints += St.TotalStuntScore
                if (Idx = 0):
                    set Entry.StageWins += 1

    FindCupEntry<private>(Rider:player)<decides><transacts>:cup_rider_entry =
        var Found:?cup_rider_entry = false
        for (Entry : CupEntries, Entry.Rider = Rider):
            set Found = option{Entry}
        Found?

    # Overall standings: points, gap to the leader and places won or lost in the last stage.
    BuildOverallTable<private>(Viewer:player):[]table_line =
        Sorted := SortCupEntries(CupEntries)
        LeaderPoints := if (Leader := Sorted[0]) { Leader.Points } else { 0 }
        for (Idx -> Entry : Sorted):
            Place := Idx + 1
            # Next to the name: who has left, or the places won or lost in the last stage.
            NameTag := if (Entry.HasLeft?):
                V_Left
            else if (Entry.PrevRank > Place):
                Raw("  ▲{Entry.PrevRank - Place}")
            else if (Entry.PrevRank > 0 and Entry.PrevRank < Place):
                Raw("  ▼{Place - Entry.PrevRank}")
            else:
                Raw("")
            GapPoints := LeaderPoints - Entry.Points
            StageCell := if (Entry.LastPoints > 0) { "+{Entry.LastPoints}" } else { "—" }
            GapCell := if (GapPoints > 0) { "-{GapPoints}" } else { "—" }
            table_line:
                Cells := array{Raw("{Place}"), F_NameTag(Entry.Rider, NameTag), Raw(StageCell), Raw(GapCell), Raw("{Entry.Points}")}
                IsViewer := if (Entry.Rider = Viewer) { true } else { false }

    ComputeOriginSlotLeft<private>(SlotIdx:int)<reads>:float =
        if (SlotIdx = 0):
            0.0
        else:
            Ring := if (R := Floor[((SlotIdx + 1) * 1.0) / 2.0]) { R } else { 1 }
            IsOdd := if (M := Mod[SlotIdx, 2], M = 1) { true } else { false }
            Sign := if (IsOdd?) { 1.0 } else { -1.0 }
            ClampFloat(Sign * IntToFloat(Ring) * 240.0, -560.0, 560.0)

    ComputeDisplayTime<private>(State:player_race_state, NowTime:float)<reads>:float =
        if (State.Finished?):
            State.FinishTime
        else if (State.HasStarted?):
            Max(NowTime - State.StartSimTime, 0.0) + State.PenaltySeconds
        else if (StageStartTime >= 0.0 and IsInFrontMenu(State) = false):
            Max(NowTime - StageStartTime, 0.0) + State.PenaltySeconds
        else:
            0.0

    ComputePlayerRank<private>(
        TargetPlayer:player,
        TargetState:player_race_state,
        Players:[]player
    )<transacts>:int =
        var BetterCount:int = 0
        for (Other : Players):
            if (Other <> TargetPlayer):
                if (OtherState := PlayerStates[Other]):
                    if (OtherState.Finished?):
                        if (TargetState.Finished = false):
                            set BetterCount += 1
                        else if (OtherState.FinishTime < TargetState.FinishTime):
                            set BetterCount += 1
                    else if (TargetState.Finished = false):
                        if (OtherState.ProgressFraction > TargetState.ProgressFraction):
                            set BetterCount += 1
        BetterCount + 1

    ResolveCheckpointPose<private>(CpIndex:int, TrackData:generated_track_data)<reads>:tuple(vector3, vector3) =
        if (CpIndex > 0):
            for (Cp : TrackData.Checkpoints):
                if (Cp.Index = CpIndex):
                    return (Cp.Position, Cp.ForwardDir)
        (vector3{Forward := 640.0, Left := 0.0, Up := 1500.0}, vector3{Forward := 1.0, Left := 0.0, Up := 0.0})

    HorizontalDistanceCm<private>(A:vector3, B:vector3)<reads>:float =
        DF := B.Forward - A.Forward
        DL := B.Left - A.Left
        Sqrt(DF * DF + DL * DL)
