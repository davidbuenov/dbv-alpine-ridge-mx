# =============================================================================
# UEFNBootcampVerseProject — Phase 3/3.5 persistence, upgrades, riders & medals
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Verse.org/Simulation }

# Persistent personal bests for a single procedural difficulty level (Time, Stunt & Medal tier).
# BestMedalTier: 0=None, 1=Bronze, 2=Silver, 3=Gold, 4=Platinum.
alpine_level_record<public> := struct<persistable>:
    Level<public>:int = 1
    BestTimeSec<public>:float = 0.0
    BestStuntScore<public>:int = 0
    Completions<public>:int = 0
    BestMedalTier<public>:int = 0

# Persistent player progression profile saved across sessions via player-keyed weak_map.
# Immutable by Verse <persistable> design: clone with updated fields on each change.
alpine_player_profile<public> := class<final><persistable>:
    Coins<public>:int = 180
    TotalStagesCleared<public>:int = 0
    HighestLevelCleared<public>:int = 0
    SpeedLevel<public>:int = 0
    TurboLevel<public>:int = 0
    ControlLevel<public>:int = 0
    TricksLevel<public>:int = 0
    SportBikeUnlocked<public>:logic = false
    SelectedBikeKind<public>:int = 0
    SelectedRiderIdx<public>:int = 5
    UseTeamUniform<public>:logic = false
    SeenTutorialMask<public>:int = 0
    LevelRecords<public>:[]alpine_level_record = array{}

# Module-scoped persistent storage keyed by player (survives rounds and sessions).
var AlpinePlayerProfiles<public>:weak_map(player, alpine_player_profile) = map{}

# Persistent per-player preferred Track Pack (Cup) index (0..3).
alpine_track_pack_pref<public> := struct<persistable>:
    PackIdx<public>:int = 0

var AlpineTrackPackPrefs<public>:weak_map(player, alpine_track_pack_pref) = map{}

GetPlayerTrackPackPref<public>(Player:player):int =
    if (Pref := AlpineTrackPackPrefs[Player]):
        if (Pref.PackIdx < 0) { 0 } else if (Pref.PackIdx > 3) { 3 } else { Pref.PackIdx }
    else:
        0

SavePlayerTrackPackPref<public>(Player:player, PackIdx:int):void =
    SafeIdx := if (PackIdx < 0) { 0 } else if (PackIdx > 3) { 3 } else { PackIdx }
    if (set AlpineTrackPackPrefs[Player] = alpine_track_pack_pref{PackIdx := SafeIdx}) {}

# Persistent per-player audio toggles (Music & SFX ON/OFF).
alpine_audio_pref<public> := struct<persistable>:
    MusicOn<public>:logic = true
    SfxOn<public>:logic = true

var AlpineAudioPrefs<public>:weak_map(player, alpine_audio_pref) = map{}

GetPlayerAudioPref<public>(Player:player):alpine_audio_pref =
    if (Pref := AlpineAudioPrefs[Player]):
        Pref
    else:
        alpine_audio_pref{}

SavePlayerAudioPref<public>(Player:player, MusicOn:logic, SfxOn:logic):void =
    if (set AlpineAudioPrefs[Player] = alpine_audio_pref{MusicOn := MusicOn, SfxOn := SfxOn}) {}

# The audio buttons go OFF -> MIN -> MED -> MAX -> OFF. Returns 0 for OFF.
GetNextVolumeLevel<public>(IsOn:logic, Level:int)<computes>:int =
    if (IsOn = false):
        1
    else if (Level >= 3):
        0
    else:
        Level + 1

GetVolumeName<public>(IsOn:logic, Level:int)<computes>:string =
    if (IsOn = false):
        "OFF"
    else if (Level = 1):
        "MIN"
    else if (Level = 3):
        "MAX"
    else:
        "MED"

# Persistent per-player HUD mode: 0 = Minimal, 1 = Normal (default), 2 = Full.
# It must be a class: the limit of 3 non-class persistent weak_maps is already used.
alpine_hud_pref<public> := class<final><persistable>:
    HudMode<public>:int = 1
    # Volume: 1 = MIN, 2 = MED (default), 3 = MAX. It is here because all 6 persistent maps allowed are in use.
    # OFF stays in alpine_audio_pref.
    MusicLevel<public>:int = 2
    SfxLevel<public>:int = 2

var AlpineHudPrefs<public>:weak_map(player, alpine_hud_pref) = map{}

GetPlayerHudMode<public>(Player:player):int =
    if (Pref := AlpineHudPrefs[Player], Pref.HudMode >= 0, Pref.HudMode <= 2):
        Pref.HudMode
    else:
        1

SavePlayerHudMode<public>(Player:player, HudMode:int):void =
    Levels := GetPlayerVolumeLevels(Player)
    if (set AlpineHudPrefs[Player] = alpine_hud_pref{HudMode := HudMode, MusicLevel := Levels(0), SfxLevel := Levels(1)}) {}

# (music, SFX), each one 1..3.
GetPlayerVolumeLevels<public>(Player:player):tuple(int, int) =
    if (Pref := AlpineHudPrefs[Player], Pref.MusicLevel >= 1, Pref.MusicLevel <= 3, Pref.SfxLevel >= 1, Pref.SfxLevel <= 3):
        (Pref.MusicLevel, Pref.SfxLevel)
    else:
        (2, 2)

SavePlayerVolumeLevels<public>(Player:player, MusicLevel:int, SfxLevel:int):void =
    HudMode := GetPlayerHudMode(Player)
    if (set AlpineHudPrefs[Player] = alpine_hud_pref{HudMode := HudMode, MusicLevel := MusicLevel, SfxLevel := SfxLevel}) {}

# --- SOUNDTRACK ALBUM & JUKEBOX (9 tracks: 4 free + 5 unlockable with coins) ---
# Separate persistable class weak_map keeps existing alpine_player_profile 100% compatible
# and satisfies Verse's limit of at most 3 non-class persistent weak_maps (code 3502).
MusicTrackCount<public>:int = 9

alpine_music_pref<public> := class<final><persistable>:
    SelectedTrackIdx<public>:int = 0
    UnlockedMask<public>:int = 0

var AlpineMusicPrefs<public>:weak_map(player, alpine_music_pref) = map{}

GetPlayerMusicPref<public>(Player:player):alpine_music_pref =
    if (Pref := AlpineMusicPrefs[Player]):
        SafeIdx := if (Pref.SelectedTrackIdx < 0) { 0 } else if (Pref.SelectedTrackIdx >= MusicTrackCount) { 0 } else { Pref.SelectedTrackIdx }
        alpine_music_pref{SelectedTrackIdx := SafeIdx, UnlockedMask := Pref.UnlockedMask}
    else:
        alpine_music_pref{}

SavePlayerMusicPref<public>(Player:player, SelectedTrackIdx:int, UnlockedMask:int):void =
    SafeIdx := if (SelectedTrackIdx < 0) { 0 } else if (SelectedTrackIdx >= MusicTrackCount) { 0 } else { SelectedTrackIdx }
    if (set AlpineMusicPrefs[Player] = alpine_music_pref{SelectedTrackIdx := SafeIdx, UnlockedMask := UnlockedMask}) {}

# Tracks 0..3 are free (3 Gemini OST tracks + classic Elec Altitude radio); tracks 4..8 unlock with coins.
GetMusicTrackCost<public>(TrackIdx:int)<computes>:int =
    if (TrackIdx <= 3):
        0
    else if (TrackIdx = 4):
        100
    else if (TrackIdx = 5):
        140
    else if (TrackIdx = 6):
        180
    else if (TrackIdx = 7):
        220
    else:
        280

GetMusicTrackUnlockBit<public>(TrackIdx:int)<computes>:int =
    if (TrackIdx = 4):
        1
    else if (TrackIdx = 5):
        2
    else if (TrackIdx = 6):
        4
    else if (TrackIdx = 7):
        8
    else if (TrackIdx = 8):
        16
    else:
        0

IsMusicTrackUnlocked<public>(Pref:alpine_music_pref, TrackIdx:int)<computes>:logic =
    if (TrackIdx <= 3):
        true
    else:
        HasSeenTutorialBit(Pref.UnlockedMask, GetMusicTrackUnlockBit(TrackIdx))

CountUnlockedMusicTracks<public>(Pref:alpine_music_pref)<computes>:int =
    B1 := if (HasSeenTutorialBit(Pref.UnlockedMask, 1)?) { 1 } else { 0 }
    B2 := if (HasSeenTutorialBit(Pref.UnlockedMask, 2)?) { 1 } else { 0 }
    B4 := if (HasSeenTutorialBit(Pref.UnlockedMask, 4)?) { 1 } else { 0 }
    B8 := if (HasSeenTutorialBit(Pref.UnlockedMask, 8)?) { 1 } else { 0 }
    B16 := if (HasSeenTutorialBit(Pref.UnlockedMask, 16)?) { 1 } else { 0 }
    4 + B1 + B2 + B4 + B8 + B16

# Maps catalog track index (0..8) to MusicTrackPlayers array index (0..7), or -1 for classic RadioMusic.
GetMusicTrackAudioDeviceIdx<public>(TrackIdx:int)<computes>:int =
    if (TrackIdx = 0):
        0
    else if (TrackIdx = 1):
        1
    else if (TrackIdx = 2):
        2
    else if (TrackIdx = 3):
        -1
    else if (TrackIdx = 4):
        3
    else if (TrackIdx = 5):
        4
    else if (TrackIdx = 6):
        5
    else if (TrackIdx = 7):
        6
    else:
        7

GetMusicTrackTitle<public>(TrackIdx:int)<computes>:string =
    if (TrackIdx = 0):
        "RIDGE LINE DRIVE"
    else if (TrackIdx = 1):
        "GLACIER CRUISER"
    else if (TrackIdx = 2):
        "SUBZERO DESCENT"
    else if (TrackIdx = 3):
        "ELEC ALTITUDE"
    else if (TrackIdx = 4):
        "BLACK ICE PURSUIT"
    else if (TrackIdx = 5):
        "MIDNIGHT SLALOM"
    else if (TrackIdx = 6):
        "MOONLIGHT DRIFT"
    else if (TrackIdx = 7):
        "MIDNIGHT ON THE RIDGE"
    else:
        "SUMMIT AT MIDNIGHT"

GetMusicTrackTag<public>(LangIdx:int, TrackIdx:int)<computes>:string =
    if (TrackIdx = 0):
        if (LangIdx = 1) { "ALPINE MX OST  ·  2:55  ·  FREE" } else { "ALPINE MX OST  ·  2:55  ·  GRATIS" }
    else if (TrackIdx = 1):
        if (LangIdx = 1) { "ALPINE MX OST  ·  2:58  ·  FREE" } else { "ALPINE MX OST  ·  2:58  ·  GRATIS" }
    else if (TrackIdx = 2):
        if (LangIdx = 1) { "ALPINE MX OST  ·  2:56  ·  FREE" } else { "ALPINE MX OST  ·  2:56  ·  GRATIS" }
    else if (TrackIdx = 3):
        if (LangIdx = 1) { "SOFT CLASSIC RADIO  ·  LOOP  ·  FREE" } else { "RADIO CLÁSICA SUAVE  ·  BUCLE  ·  GRATIS" }
    else if (TrackIdx = 4):
        if (LangIdx = 1) { "ALPINE MX OST  ·  2:50  ·  100 COINS" } else { "ALPINE MX OST  ·  2:50  ·  100 MONEDAS" }
    else if (TrackIdx = 5):
        if (LangIdx = 1) { "ALPINE MX OST  ·  2:53  ·  140 COINS" } else { "ALPINE MX OST  ·  2:53  ·  140 MONEDAS" }
    else if (TrackIdx = 6):
        if (LangIdx = 1) { "ALPINE MX OST  ·  2:58  ·  180 COINS" } else { "ALPINE MX OST  ·  2:58  ·  180 MONEDAS" }
    else if (TrackIdx = 7):
        if (LangIdx = 1) { "ALPINE MX OST  ·  3:02  ·  220 COINS" } else { "ALPINE MX OST  ·  3:02  ·  220 MONEDAS" }
    else:
        if (LangIdx = 1) { "ALPINE MX OST  ·  2:57  ·  280 COINS" } else { "ALPINE MX OST  ·  2:57  ·  280 MONEDAS" }

GetMusicTrackDesc<public>(LangIdx:int, TrackIdx:int)<computes>:string =
    if (TrackIdx = 0):
        if (LangIdx = 1):
            "The signature Alpine Ridge anthem: crisp riffs and high-altitude drive from the very first gate."
        else:
            "El himno oficial de Alpine Ridge: energía alpina y ritmo directo desde la parrilla de salida."
    else if (TrackIdx = 1):
        if (LangIdx = 1):
            "Smooth, wide-open synths made for carving fast curves across sunlit glaciers."
        else:
            "Sintetizadores amplios y fluidos ideales para enlazar curvas rápidas sobre el glaciar."
    else if (TrackIdx = 2):
        if (LangIdx = 1):
            "Adrenaline-packed downhill tempo built for giant Ski Jumping launches and turbo bursts."
        else:
            "Ritmo trepidante de descenso pensado para grandes saltos de Ski Jumping y descargas de nitro."
    else if (TrackIdx = 3):
        if (LangIdx = 1):
            "The original soft electronic ambient loop from Fortnite Creative. Relaxed and steady."
        else:
            "El bucle electrónico suave clásico de Fortnite Creative. Relajado, limpio y envolvente."
    else if (TrackIdx = 4):
        if (LangIdx = 1):
            "High-tension pulse for razor-sharp braking zones and hairpins on black ice."
        else:
            "Pulso de alta tensión para frenadas al límite y horquillas sobre hielo negro."
    else if (TrackIdx = 5):
        if (LangIdx = 1):
            "Tight nocturnal groove tailored for rhythmic whoops, slalom gates and technical trials."
        else:
            "Ritmo nocturno preciso para encadenar whoops, puertas de eslalon y zonas técnicas de trials."
    else if (TrackIdx = 6):
        if (LangIdx = 1):
            "Luminous night-ride synthwave with rolling basslines under the alpine moon."
        else:
            "Synthwave nocturno luminoso con líneas de bajo envolventes bajo la luna alpina."
    else if (TrackIdx = 7):
        if (LangIdx = 1):
            "Epic midnight mountain theme: soaring leads for conquering the toughest stages."
        else:
            "Tema épico de alta montaña a medianoche para conquistar las etapas más exigentes."
    else:
        if (LangIdx = 1):
            "The grand finale track of the album: pure championship atmosphere at the summit."
        else:
            "El gran cierre del disco: atmósfera pura de campeonato al coronar la cima."

# Curated Track Packs (Cups): each pack drives a distinct base seed under the hood
# without ever exposing technical "seed" concepts to players.
TrackPackCount<public>:int = 4

GetTrackPackBaseSeed<public>(PackIdx:int)<computes>:int =
    if (PackIdx = 1):
        314
    else if (PackIdx = 2):
        647
    else if (PackIdx = 3):
        972
    else:
        101

GetTrackPackCost<public>(PackIdx:int)<computes>:int =
    if (PackIdx = 1):
        180
    else if (PackIdx = 2):
        320
    else if (PackIdx = 3):
        480
    else:
        0

GetTrackPackUnlockBit<public>(PackIdx:int)<computes>:int =
    if (PackIdx = 1):
        32
    else if (PackIdx = 2):
        64
    else if (PackIdx = 3):
        128
    else:
        0

GetTrackPackUnlockStages<public>(PackIdx:int)<computes>:int =
    if (PackIdx = 1):
        3
    else if (PackIdx = 2):
        6
    else if (PackIdx = 3):
        10
    else:
        0

IsTrackPackUnlocked<public>(Profile:alpine_player_profile, PackIdx:int)<computes>:logic =
    if (PackIdx <= 0):
        true
    else if (Profile.TotalStagesCleared >= GetTrackPackUnlockStages(PackIdx)):
        true
    else:
        HasSeenTutorialBit(Profile.SeenTutorialMask, GetTrackPackUnlockBit(PackIdx))

GetTrackPackUnlockHint<public>(LangIdx:int, PackIdx:int, StagesCleared:int)<computes>:string =
    ReqStages := GetTrackPackUnlockStages(PackIdx)
    Cost := GetTrackPackCost(PackIdx)
    if (LangIdx = 1):
        "Clear {ReqStages} stages ({StagesCleared}/{ReqStages}) OR unlock now for {Cost} COINS"
    else:
        "Supera {ReqStages} etapas ({StagesCleared}/{ReqStages}) O desbloquéala ya por {Cost} MONEDAS"

GetTrackPackName<public>(LangIdx:int, PackIdx:int)<computes>:string =
    if (PackIdx = 1):
        if (LangIdx = 1) { "VERTIGO CUP" } else { "COPA VÉRTIGO" }
    else if (PackIdx = 2):
        if (LangIdx = 1) { "GLACIER PRO" } else { "COPA GLACIAR" }
    else if (PackIdx = 3):
        if (LangIdx = 1) { "EXTREME SUMMIT" } else { "COPA EXTREMA" }
    else:
        if (LangIdx = 1) { "CLASSIC CUP" } else { "COPA CLÁSICA" }

GetTrackPackShortLabel<public>(LangIdx:int, PackIdx:int)<computes>:string =
    if (PackIdx = 1):
        if (LangIdx = 1) { "VERTIGO" } else { "VÉRTIGO" }
    else if (PackIdx = 2):
        if (LangIdx = 1) { "GLACIER" } else { "GLACIAR" }
    else if (PackIdx = 3):
        if (LangIdx = 1) { "EXTREME" } else { "EXTREMA" }
    else:
        if (LangIdx = 1) { "CLASSIC" } else { "CLÁSICA" }

GetTrackPackDesc<public>(LangIdx:int, PackIdx:int)<computes>:string =
    if (PackIdx = 1):
        if (LangIdx = 1):
            "New layouts across all 9 modes · long leaps, S-bridges & fresh 2.5D obstacles"
        else:
            "Nuevos trazados en los 9 modos · saltos largos, puentes en S y retos 2.5D"
    else if (PackIdx = 2):
        if (LangIdx = 1):
            "Technical high-speed routes · linked chicanes, whoops & steep glacier drops"
        else:
            "Trazados técnicos rápidos · chicanes enlazadas, whoops y bajadas glaciares"
    else if (PackIdx = 3):
        if (LangIdx = 1):
            "Extreme summit layouts · bold obstacle sequences for veteran alpine riders"
        else:
            "Rutas extremas de alta montaña · combinaciones exigentes en todos los modos"
    else:
        if (LangIdx = 1):
            "Official championship layouts · included free for every game mode"
        else:
            "Trazados oficiales de campeonato · incluida gratis para todos los modos"

# Live session leaderboard entry supporting Best Times, Highest Stunt Scores, Faults & Medals per level.
level_leaderboard_entry<public> := struct:
    OwnerPlayer<public>:player
    TimeSec<public>:float = 0.0
    StuntScore<public>:int = 0
    BikeLabel<public>:string = "DIRT BIKE"
    RiderName<public>:string = "CYRUS"
    MedalTier<public>:int = 0
    FaultCount<public>:int = 0

# Result of one finished stage of the running cup (this session only, never saved).
cup_stage_result<public> := struct:
    Level<public>:int = 1
    TimeSec<public>:float = 0.0
    MedalTier<public>:int = 0
    StuntScore<public>:int = 0
    FaultCount<public>:int = 0
    Coins<public>:int = 0

# Medal times get shorter with each cup (3 / 6 / 10 %) and a little more with each level (0.5 %, up to level 9).
# Freestyle (CupIdx = TrackPackCount) uses the times of the first cup.
GetMedalTimeFactor<public>(CupIdx:int, StageLevel:int)<computes>:float =
    CupFactor := if (CupIdx = 1) { 0.97 } else if (CupIdx = 2) { 0.94 } else if (CupIdx = 3) { 0.90 } else { 1.0 }
    LevelSteps := if (StageLevel <= 1) { 0 } else if (StageLevel >= 9) { 8 } else { StageLevel - 1 }
    CupFactor - 0.005 * LevelSteps

# Evaluates stage medal tier (1=Bronze, 2=Silver, 3=Gold, 4=Platinum) from time + faults.
EvaluateStageMedal<public>(
    FinishTimeSec:float,
    ParTimeSec:float,
    FaultCount:int,
    IsTrials:logic
)<computes>:int =
    SafePar := if (ParTimeSec < 30.0) { 60.0 } else { ParTimeSec }
    # Trials is about riding clean: faults decide, and the time only separates Platinum from Gold.
    if (IsTrials?):
        if (FaultCount = 0 and FinishTimeSec <= SafePar):
            4
        else if (FaultCount = 0):
            3
        else if (FaultCount <= 2):
            2
        else:
            1
    else if (FaultCount = 0 and FinishTimeSec <= SafePar * 0.92):
        4
    else if (FaultCount <= 1 and FinishTimeSec <= SafePar * 1.12):
        3
    else if (FaultCount <= 3 and FinishTimeSec <= SafePar * 1.40):
        2
    else:
        1

# Human-readable Spanish medal label for HUD, Victory card & Records tab.
GetMedalName<public>(MedalTier:int)<computes>:string =
    if (MedalTier >= 4):
        "PLATINO"
    else if (MedalTier = 3):
        "ORO"
    else if (MedalTier = 2):
        "PLATA"
    else if (MedalTier = 1):
        "BRONCE"
    else:
        "SIN MEDALLA"

# English medal label (3.5.5 ES / EN).
GetMedalNameEn<public>(MedalTier:int)<computes>:string =
    if (MedalTier >= 4):
        "PLATINUM"
    else if (MedalTier = 3):
        "GOLD"
    else if (MedalTier = 2):
        "SILVER"
    else if (MedalTier = 1):
        "BRONZE"
    else:
        "NO MEDAL"

# Localized medal label (0=ES, 1=EN).
GetMedalNameLoc<public>(LangIdx:int, MedalTier:int)<computes>:string =
    if (LangIdx = 1) { GetMedalNameEn(MedalTier) } else { GetMedalName(MedalTier) }

# Short 3-char medal tag for compact leaderboard rows.
GetMedalTag<public>(MedalTier:int)<computes>:string =
    if (MedalTier >= 4):
        "PLA"
    else if (MedalTier = 3):
        "ORO"
    else if (MedalTier = 2):
        "PLT"
    else if (MedalTier = 1):
        "BRZ"
    else:
        "---"

# Coin bonus awarded for achieving each medal tier on stage finish.
GetMedalCoinBonus<public>(MedalTier:int)<computes>:int =
    if (MedalTier >= 4):
        120
    else if (MedalTier = 3):
        80
    else if (MedalTier = 2):
        45
    else if (MedalTier = 1):
        20
    else:
        0

# Returns the persisted profile for Player, initializing defaults on first join.
LoadOrCreateProfile<public>(Player:player):alpine_player_profile =
    if (Existing := AlpinePlayerProfiles[Player]):
        Existing
    else:
        DefaultProfile := alpine_player_profile{}
        if (set AlpinePlayerProfiles[Player] = DefaultProfile) {}
        DefaultProfile

# Saves an updated immutable profile snapshot back into the persistent weak_map.
SavePlayerProfile<public>(Player:player, Profile:alpine_player_profile):void =
    if (set AlpinePlayerProfiles[Player] = Profile) {}

# Clones a profile with modified fields.
CloneProfile<public>(
    Base:alpine_player_profile,
    NewCoins:int,
    NewStagesCleared:int,
    NewHighestLevel:int,
    NewSpeedLv:int,
    NewTurboLv:int,
    NewControlLv:int,
    NewTricksLv:int,
    NewSportUnlocked:logic,
    NewBikeKind:int,
    NewRiderIdx:int,
    NewUniform:logic,
    NewTutorialMask:int,
    NewRecords:[]alpine_level_record
)<transacts>:alpine_player_profile =
    alpine_player_profile{
        Coins := NewCoins,
        TotalStagesCleared := NewStagesCleared,
        HighestLevelCleared := NewHighestLevel,
        SpeedLevel := NewSpeedLv,
        TurboLevel := NewTurboLv,
        ControlLevel := NewControlLv,
        TricksLevel := NewTricksLv,
        SportBikeUnlocked := NewSportUnlocked,
        SelectedBikeKind := NewBikeKind,
        SelectedRiderIdx := NewRiderIdx,
        UseTeamUniform := NewUniform,
        SeenTutorialMask := NewTutorialMask,
        LevelRecords := NewRecords
    }

# Returns a profile copy with Coins incremented (clamped >= 0).
ProfileAddCoins<public>(Base:alpine_player_profile, DeltaCoins:int)<transacts>:alpine_player_profile =
    Raw := Base.Coins + DeltaCoins
    SafeCoins := if (Raw < 0) { 0 } else { Raw }
    CloneProfile(
        Base,
        SafeCoins,
        Base.TotalStagesCleared,
        Base.HighestLevelCleared,
        Base.SpeedLevel,
        Base.TurboLevel,
        Base.ControlLevel,
        Base.TricksLevel,
        Base.SportBikeUnlocked,
        Base.SelectedBikeKind,
        Base.SelectedRiderIdx,
        Base.UseTeamUniform,
        Base.SeenTutorialMask,
        Base.LevelRecords
    )

# Records are kept apart by cup and mode without changing the saved data: alpine_level_record.Level holds
# (cup + 1) * 100000 + mode * 1000 + level, where mode 0 = Arcade Mix and 1..9 = catalog index + 1.
# Values below MinRecordKey come from versions before 0.3.0 (all modes mixed): they are ignored and dropped.
MinRecordKey<public>:int = 100000

# Oldest records are dropped beyond this number so the saved profile never grows without limit.
MaxSavedRecords<public>:int = 250

MakeRecordKeyBase<public>(CupIdx:int, IsLocked:logic, ArchIdx:int)<computes>:int =
    ModeKey := if (IsLocked?) { ArchIdx + 1 } else { 0 }
    (CupIdx + 1) * MinRecordKey + ModeKey * 1000

# Updates (or appends) the player's persistent Best Time, Best Stunt Score & Best Medal of a stage.
ProfileRecordStageCompletion<public>(
    Base:alpine_player_profile,
    RecordKeyBase:int,
    StageLevel:int,
    FinishTimeSec:float,
    StuntScore:int,
    EarnedMedalTier:int,
    RewardCoins:int
)<transacts>:alpine_player_profile =
    RecordKey := RecordKeyBase + StageLevel
    var UpdatedRecords:[]alpine_level_record = array{}
    var Found:logic = false
    for (Rec : Base.LevelRecords, Rec.Level >= MinRecordKey):
        if (Rec.Level = RecordKey):
            set Found = true
            NewBestTime := if (Rec.BestTimeSec <= 0.0 or FinishTimeSec < Rec.BestTimeSec):
                FinishTimeSec
            else:
                Rec.BestTimeSec
            NewBestStunt := if (StuntScore > Rec.BestStuntScore):
                StuntScore
            else:
                Rec.BestStuntScore
            NewBestMedal := if (EarnedMedalTier > Rec.BestMedalTier):
                EarnedMedalTier
            else:
                Rec.BestMedalTier
            set UpdatedRecords += array{
                alpine_level_record{
                    Level := RecordKey,
                    BestTimeSec := NewBestTime,
                    BestStuntScore := NewBestStunt,
                    Completions := Rec.Completions + 1,
                    BestMedalTier := NewBestMedal
                }
            }
        else:
            set UpdatedRecords += array{Rec}

    if (Found = false):
        if (UpdatedRecords.Length >= MaxSavedRecords, Trimmed := UpdatedRecords.Slice[1]):
            set UpdatedRecords = Trimmed
        set UpdatedRecords += array{
            alpine_level_record{
                Level := RecordKey,
                BestTimeSec := FinishTimeSec,
                BestStuntScore := StuntScore,
                Completions := 1,
                BestMedalTier := EarnedMedalTier
            }
        }

    NewHighest := if (StageLevel > Base.HighestLevelCleared) { StageLevel } else { Base.HighestLevelCleared }
    AutoSportUnlock := if (Base.SportBikeUnlocked? or NewHighest >= 2) { true } else { false }
    SafeCoins := Base.Coins + RewardCoins

    CloneProfile(
        Base,
        SafeCoins,
        Base.TotalStagesCleared + 1,
        NewHighest,
        Base.SpeedLevel,
        Base.TurboLevel,
        Base.ControlLevel,
        Base.TricksLevel,
        AutoSportUnlock,
        Base.SelectedBikeKind,
        Base.SelectedRiderIdx,
        Base.UseTeamUniform,
        Base.SeenTutorialMask,
        UpdatedRecords
    )

# Reads the player's stored personal record for a record key: MakeRecordKeyBase(...) + level (if any).
FindLevelRecord<public>(Profile:alpine_player_profile, RecordKey:int)<transacts>:?alpine_level_record =
    var Result:?alpine_level_record = false
    for (Rec : Profile.LevelRecords):
        if (Rec.Level = RecordKey):
            set Result = option{Rec}
    Result

# Returns the highest level with a stored record in that cup and mode (0 if none).
FindHighestRecordedLevel<public>(Profile:alpine_player_profile, RecordKeyBase:int)<transacts>:int =
    var BestLv:int = 0
    for (Rec : Profile.LevelRecords):
        Lv := Rec.Level - RecordKeyBase
        if (Lv > BestLv and Lv < 1000):
            set BestLv = Lv
    BestLv

# Upgrade cost curve (Lv 0 -> 1, 1 -> 2, 2 -> 3). Returns 0 when already maxed (>= 3).
# StatKind: 0=Speed, 1=Turbo, 2=Control, 3=Tricks
GetUpgradeCost<public>(StatKind:int, CurrentLevel:int)<computes>:int =
    if (CurrentLevel >= 3):
        0
    else if (StatKind = 0):
        if (CurrentLevel = 0) { 100 } else if (CurrentLevel = 1) { 180 } else { 280 }
    else if (StatKind = 1):
        if (CurrentLevel = 0) { 100 } else if (CurrentLevel = 1) { 180 } else { 280 }
    else if (StatKind = 2):
        if (CurrentLevel = 0) { 90 } else if (CurrentLevel = 1) { 160 } else { 250 }
    else:
        if (CurrentLevel = 0) { 110 } else if (CurrentLevel = 1) { 190 } else { 290 }

# Coin unlock cost for the Sport Bike (also unlocked automatically upon clearing Level 2).
SportBikeUnlockCost<public>:int = 240

# Curated 6-Rider Fortnite Default Roster (3 Female: Ramirez, Emmy, Jo; 3 Male: Jonesy, Elias, Cyrus)
# matching the Paddock Character Devices & Disguise Devices 1-to-1!
GetRiderName<public>(RiderIdx:int)<computes>:string =
    if (RiderIdx = 0):
        "RAMIREZ"
    else if (RiderIdx = 1):
        "EMMY"
    else if (RiderIdx = 2):
        "JO"
    else if (RiderIdx = 3):
        "JONESY"
    else if (RiderIdx = 4):
        "ELIAS"
    else:
        "CYRUS"

# Short specialty summary shown in HUD & Garage UI.
GetRiderSpecialty<public>(RiderIdx:int)<computes>:string =
    if (RiderIdx = 0):
        "+12% puntos en Ski Jumping"
    else if (RiderIdx = 1):
        "-0.8s penalización al caer"
    else if (RiderIdx = 2):
        "+18% recarga de Turbo Nitro"
    else if (RiderIdx = 3):
        "+15% puntos en Acrobacias"
    else if (RiderIdx = 4):
        "+6% velocidad en Asfalto/GP"
    else:
        "+6% velocidad en Nieve/Tierra"

# English specialty summary (3.5.5 ES / EN).
GetRiderSpecialtyEn<public>(RiderIdx:int)<computes>:string =
    if (RiderIdx = 0):
        "+12% Ski Jumping points"
    else if (RiderIdx = 1):
        "-0.8s fall penalty"
    else if (RiderIdx = 2):
        "+18% Turbo Nitro recharge"
    else if (RiderIdx = 3):
        "+15% stunt points"
    else if (RiderIdx = 4):
        "+6% speed on Asphalt/GP"
    else:
        "+6% speed on Snow/Dirt"

# Short bike label for HUD and dual leaderboards.
GetBikeDisplayName<public>(BikeKind:int)<computes>:string =
    if (BikeKind = 1) { "SPORT BIKE" } else { "DIRT BIKE" }

# Computes passive cruising speed multiplier with Multiplayer Anti-Snowball Guardrail.
ComputePassiveSpeedMultiplier<public>(
    Profile:alpine_player_profile,
    SurfaceType:track_surface_type,
    IsMultiplayer:logic,
    IsCatchUpActive:logic
)<computes>:float =
    BaseBonus := IntToFloat(Profile.SpeedLevel) * 0.05

    TerrainBonus := if (Profile.SelectedRiderIdx = 4 and SurfaceType = track_surface_type.Asphalt):
        0.06
    else if (Profile.SelectedRiderIdx = 5 and (SurfaceType = track_surface_type.SnowTrack or SurfaceType = track_surface_type.Dirt)):
        0.06
    else:
        0.0

    Bonus := BaseBonus + TerrainBonus

    if (IsMultiplayer?):
        Capped := if (Bonus > 0.08) { 0.08 } else { Bonus }
        CatchUp := if (IsCatchUpActive?) { 0.04 } else { 0.0 }
        1.0 + Capped + CatchUp
    else:
        1.0 + Bonus

# Computes Turbo/Nitro burst speed multiplier with Multiplayer Anti-Snowball Guardrail.
ComputeTurboMultiplier<public>(
    Profile:alpine_player_profile,
    IsMultiplayer:logic
)<computes>:float =
    Raw := 1.32 + IntToFloat(Profile.TurboLevel) * 0.08 + IntToFloat(Profile.SpeedLevel) * 0.02
    if (IsMultiplayer?):
        if (Raw > 1.48) { 1.48 } else { Raw }
    else:
        ClampFloat(Raw, 1.30, 1.65)

# Top speed (km/h) the Turbo can push the bike to: 85 / 90 / 95 / 100 by Turbo level.
# Multiplayer keeps the anti-snowball guardrail: 90 at most.
ComputeTurboCapKmh<public>(Profile:alpine_player_profile, IsMultiplayer:logic)<computes>:int =
    # The Engine upgrade adds 2 km/h per level (a ridden bike ignores any other speed bonus).
    Raw := 85 + Profile.TurboLevel * 5 + Profile.SpeedLevel * 2
    MaxKmh := if (IsMultiplayer?) { 90 } else { 106 }
    if (Raw > MaxKmh) { MaxKmh } else { Raw }

# Computes Turbo/Nitro burst duration (seconds).
ComputeTurboDuration<public>(Profile:alpine_player_profile)<computes>:float =
    2.2 + IntToFloat(Profile.TurboLevel) * 0.4

# Computes Turbo/Nitro passive recharge rate (% per second) with Hairpin bonus & MP catch-up slipstream.
ComputeTurboRegenPerSec<public>(
    Profile:alpine_player_profile,
    IsMultiplayer:logic,
    IsCatchUpActive:logic
)<computes>:float =
    BaseRate := 4.5 + IntToFloat(Profile.TurboLevel) * 1.4
    RiderMult := if (Profile.SelectedRiderIdx = 2) { 1.18 } else { 1.0 }
    CatchUpMult := if (IsMultiplayer? and IsCatchUpActive?) { 1.35 } else { 1.0 }
    BaseRate * RiderMult * CatchUpMult

# Computes effective fall time penalty (seconds), reduced by Control upgrade & Control rider.
ComputeEffectiveFallPenalty<public>(
    BasePenaltySec:float,
    Profile:alpine_player_profile
)<computes>:float =
    ControlCut := IntToFloat(Profile.ControlLevel) * 0.45
    RiderCut := if (Profile.SelectedRiderIdx = 1) { 0.8 } else { 0.0 }
    ClampFloat(BasePenaltySec - ControlCut - RiderCut, 1.0, 5.0)

# Computes aerial stunt score multiplier from Tricks upgrade + Jade Racer specialty.
ComputeStuntScoreMultiplier<public>(Profile:alpine_player_profile)<computes>:float =
    Base := if (Profile.TricksLevel = 0):
        1.0
    else if (Profile.TricksLevel = 1):
        1.20
    else if (Profile.TricksLevel = 2):
        1.42
    else:
        1.65
    RiderMult := if (Profile.SelectedRiderIdx = 3) { 1.15 } else { 1.0 }
    Base * RiderMult

# Computes Ski Jump bonus multiplier (Burnoff specialty +12%).
ComputeSkiJumpBonusMultiplier<public>(Profile:alpine_player_profile)<computes>:float =
    if (Profile.SelectedRiderIdx = 0) { 1.12 } else { 1.0 }

# Returns number of unlocked aerial tricks based on TricksLevel (2 base + 1 per tier, max 5).
GetUnlockedTrickCount<public>(TricksLevel:int)<computes>:int =
    if (TricksLevel <= 0):
        2
    else if (TricksLevel = 1):
        3
    else if (TricksLevel = 2):
        4
    else:
        5

# Returns display name and base points for an aerial motocross trick index (0..4).
GetTrickInfo<public>(TrickIdx:int)<computes>:tuple(string, int) =
    if (TrickIdx = 0):
        ("WHIP ALPINO", 80)
    else if (TrickIdx = 1):
        ("NO-HANDER PRO", 105)
    else if (TrickIdx = 2):
        ("SUPERMAN SEAT GRAB", 155)
    else if (TrickIdx = 3):
        ("BACKFLIP GLACIAR", 225)
    else:
        ("TSUNAMI 360 EXTREMO", 320)

# Checks if a tutorial bit (1, 2, 4, 8, 16) has already been shown.
HasSeenTutorialBit<public>(Mask:int, BitValue:int)<computes>:logic =
    if (BitValue <= 0):
        true
    else if (Quot := Quotient[Mask, BitValue], Rem := Mod[Quot, 2], Rem = 1):
        true
    else:
        false

# Sets a tutorial bit in the bitmask cleanly (idempotent).
MarkTutorialBitSeen<public>(Mask:int, BitValue:int)<computes>:int =
    if (HasSeenTutorialBit(Mask, BitValue)?):
        Mask
    else:
        Mask + BitValue

# Upserts a player's best time into a sorted ascending leaderboard array (top 6 kept).
UpsertBestTimeEntry<public>(
    Entries:[]level_leaderboard_entry,
    NewEntry:level_leaderboard_entry
)<transacts>:[]level_leaderboard_entry =
    if (NewEntry.TimeSec <= 0.0):
        return Entries

    var Filtered:[]level_leaderboard_entry = array{}
    var BestTime:float = NewEntry.TimeSec
    var BestBike:string = NewEntry.BikeLabel
    var BestRider:string = NewEntry.RiderName
    var BestMedal:int = NewEntry.MedalTier
    var BestFaults:int = NewEntry.FaultCount
    for (E : Entries):
        if (E.OwnerPlayer = NewEntry.OwnerPlayer):
            if (E.TimeSec > 0.0 and E.TimeSec < BestTime):
                set BestTime = E.TimeSec
                set BestBike = E.BikeLabel
                set BestRider = E.RiderName
                set BestFaults = E.FaultCount
            if (E.MedalTier > BestMedal):
                set BestMedal = E.MedalTier
        else:
            set Filtered += array{E}

    Merged := level_leaderboard_entry{
        OwnerPlayer := NewEntry.OwnerPlayer,
        TimeSec := BestTime,
        StuntScore := NewEntry.StuntScore,
        BikeLabel := BestBike,
        RiderName := BestRider,
        MedalTier := BestMedal,
        FaultCount := BestFaults
    }

    var Sorted:[]level_leaderboard_entry = array{}
    var Inserted:logic = false
    for (E : Filtered):
        if (Inserted = false and Merged.TimeSec < E.TimeSec):
            set Sorted += array{Merged}
            set Inserted = true
        if (Sorted.Length < 6):
            set Sorted += array{E}
    if (Inserted = false and Sorted.Length < 6):
        set Sorted += array{Merged}
    Sorted

# Upserts a player's highest stunt/acrobatics score into a sorted descending leaderboard array (top 6 kept).
UpsertBestStuntEntry<public>(
    Entries:[]level_leaderboard_entry,
    NewEntry:level_leaderboard_entry
)<transacts>:[]level_leaderboard_entry =
    if (NewEntry.StuntScore <= 0):
        return Entries

    var Filtered:[]level_leaderboard_entry = array{}
    var BestScore:int = NewEntry.StuntScore
    var BestBike:string = NewEntry.BikeLabel
    var BestRider:string = NewEntry.RiderName
    var BestMedal:int = NewEntry.MedalTier
    for (E : Entries):
        if (E.OwnerPlayer = NewEntry.OwnerPlayer):
            if (E.StuntScore > BestScore):
                set BestScore = E.StuntScore
                set BestBike = E.BikeLabel
                set BestRider = E.RiderName
            if (E.MedalTier > BestMedal):
                set BestMedal = E.MedalTier
        else:
            set Filtered += array{E}

    Merged := level_leaderboard_entry{
        OwnerPlayer := NewEntry.OwnerPlayer,
        TimeSec := NewEntry.TimeSec,
        StuntScore := BestScore,
        BikeLabel := BestBike,
        RiderName := BestRider,
        MedalTier := BestMedal,
        FaultCount := NewEntry.FaultCount
    }

    var Sorted:[]level_leaderboard_entry = array{}
    var Inserted:logic = false
    for (E : Filtered):
        if (Inserted = false and Merged.StuntScore > E.StuntScore):
            set Sorted += array{Merged}
            set Inserted = true
        if (Sorted.Length < 6):
            set Sorted += array{E}
    if (Inserted = false and Sorted.Length < 6):
        set Sorted += array{Merged}
    Sorted
