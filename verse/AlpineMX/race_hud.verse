# =============================================================================
# UEFNBootcampVerseProject — Alpine MX live race HUD, faults, medals & stunts
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }
using { /davidbuenov@fortnite.com/UEFNBootcampVerseProject/Dia4 }

GetHudModeName<public>(Lang:int, HudMode:int):message =
    if (HudMode = 0):
        Tr(Lang, "MÍNIMO", "MINIMAL")
    else if (HudMode = 1):
        Raw("NORMAL")
    else:
        Tr(Lang, "COMPLETO", "FULL")

# Formats seconds as MM:SS.d (e.g., 01:14.3) safely without failing.
FormatRaceTime<public>(RawSeconds:float)<reads>:string =
    SafeSec := if (RawSeconds < 0.0) { 0.0 } else { RawSeconds }
    TenthsTotal := if (T := Floor[SafeSec * 10.0]) { T } else { 0 }
    WholeSecs := if (W := Floor[SafeSec]) { W } else { 0 }
    Minutes := if (M := Floor[(WholeSecs * 1.0) / 60.0]) { M } else { 0 }
    RemSecs := if (R := Mod[WholeSecs, 60]) { R } else { 0 }
    Tenths := if (D := Mod[TenthsTotal, 10]) { D } else { 0 }
    MinStr := if (Minutes < 10) { "0{Minutes}" } else { "{Minutes}" }
    SecStr := if (RemSecs < 10) { "0{RemSecs}" } else { "{RemSecs}" }
    "{MinStr}:{SecStr}.{Tenths}"

# Per-player non-blocking HUD showing telemetry, global Faults & Medal pace, progress bar,
# co-driver callouts, Ski Jumping flight meter, Turbo Nitro gauge, aerial stunt combos,
# animated unlock tutorial banners, split toasts, and Medal Summit Victory summary.
# Leaves the Top-Right corner completely clear for Fortnite's native Alpine minimap!
player_race_hud := class:
    OwnerPlayer<public>:player
    RootCanvas<public>:canvas
    # 0 = ES, 1 = EN (kept in sync with AlpineLanguagePrefs by race_manager_component).
    var Lang<public>:int = 0

    # Top-left telemetry card widgets
    StageMetaText:text_block
    ArchetypeSubText:text_block
    TimerText:text_block
    PenaltyText:text_block

    # Mid-left rank / best card widgets
    RankTitleText:text_block
    RankSubText:text_block

    # Mid-left rider, bike, coins & stunt score card
    ProfileLineText:text_block
    StuntLineText:text_block

    # Top-center Origin -> Summit progress bar widgets
    ProgressLabelText:text_block
    ProgressFillBar:color_block

    # Top-center Co-Driver anticipation strip
    CoDriverCard:overlay
    CoDriverAccent:color_block
    CoDriverTitleText:text_block
    CoDriverSubText:text_block

    # Live Ski Jumping airborne flight distance meter
    SkiJumpCard:overlay
    SkiJumpTitleText:text_block
    SkiJumpMetricText:text_block

    # Bottom-center Phase 3 Rechargeable Turbo/Nitro gauge
    TurboBorder:color_block
    TurboLabelText:text_block
    TurboFillBar:color_block
    TurboHintText:text_block

    # Live Aerial Stunt Combo pill (visible while chaining aerial tricks)
    TrickComboCard:overlay
    TrickComboTitleText:text_block
    TrickComboDetailText:text_block

    # Animated Unlock Tutorial banner
    TutorialCard:overlay
    TutorialAccentBar:color_block
    TutorialHeadlineText:text_block
    TutorialControlText:text_block
    TutorialSubText:text_block

    # Center transient split / penalty / ski-jump landing toast banner
    ToastCard:overlay
    ToastBorder:color_block
    ToastAccent:color_block
    ToastMainText:text_block
    ToastSubText:text_block

    # Center Summit Victory summary card with Medal display & Multiplayer Stage Podium
    VictoryCard:overlay
    VictoryBorder:color_block
    VictoryBg:color_block
    VictoryTrophy:texture_block
    VictoryHeadlineText:text_block
    VictoryMedalText:text_block
    VictoryStatsText:text_block
    VictoryRecordsText:text_block
    VictoryStandingsText:text_block
    # Cup summary table: one text block per column, so the rows line up.
    CupTable:stack_box
    CupStageCol:text_block
    CupTimeCol:text_block
    CupMedalCol:text_block
    CupPointsCol:text_block
    CupFaultsCol:text_block
    VictoryCountdownText:text_block

    # Overall standings (inside the victory card) and live timing tower (left column).
    OverallTable:standings_table
    StagePodiumTable:standings_table
    TowerTable:standings_table

    # Widgets shown, hidden or resized by the HUD mode.
    TopLeftBorder:color_block
    TopLeftBg:color_block
    RankCard:overlay
    ProfileCard:overlay
    TopCenterCard:overlay
    TurboBg:color_block

    # 0 = Minimal, 1 = Normal, 2 = Full.
    var<private> HudMode:int = 1
    var<private> IsMultiHud:logic = false
    var<private> IsBeforeStart:logic = true

    var<private> ToastToken:int = 0
    var<private> TutorialToken:int = 0
    var<private> VictoryAnimToken:int = 0
    var<private> IsDisposed:logic = false

    # Shows or hides the underlying live race HUD cleanly while the Mode/Garage modal is open.
    SetHudVisible<public>(Visible:logic):void =
        if (IsDisposed?):
            return
        if (Visible?):
            RootCanvas.SetVisibility(widget_visibility.Visible)
        else:
            RootCanvas.SetVisibility(widget_visibility.Collapsed)

    SetHudMode<public>(NewMode:int):void =
        set HudMode = NewMode
        if (IsDisposed?):
            return
        if (HudMode = 0):
            CoDriverCard.SetVisibility(widget_visibility.Hidden)
            TrickComboCard.SetVisibility(widget_visibility.Hidden)
            SkiJumpCard.SetVisibility(widget_visibility.Hidden)
        ApplyHudLayout()

    ShowIf<private>(Target:widget, Visible:logic):void =
        Target.SetVisibility(if (Visible?) { widget_visibility.Visible } else { widget_visibility.Collapsed })

    # Minimal: time and turbo. Normal: plus faults, progress and position. Full: everything.
    ApplyHudLayout<private>():void =
        IsFull := if (HudMode >= 2) { true } else { false }
        IsNormalUp := if (HudMode >= 1) { true } else { false }
        ShowIf(StageMetaText, IsFull)
        ShowIf(ArchetypeSubText, IsFull)
        ShowIf(PenaltyText, IsNormalUp)
        ShowIf(ProfileCard, IsFull)
        ShowIf(TopCenterCard, IsNormalUp)
        ShowIf(RankCard, if (HudMode >= 2 or (HudMode = 1 and IsMultiHud?)) { true } else { false })
        ShowIf(CoDriverSubText, IsFull)

        CardW := if (HudMode = 0) { 260.0 } else { 372.0 }
        CardH := if (HudMode = 0) { 58.0 } else if (HudMode = 1) { 78.0 } else { 112.0 }
        TopLeftBorder.SetDesiredSize(vector2{X := CardW + 6.0, Y := CardH + 6.0})
        TopLeftBg.SetDesiredSize(vector2{X := CardW, Y := CardH})

        # Normal shows the keys only until the start line.
        HasHint := if (HudMode >= 2 or (HudMode = 1 and IsBeforeStart?)) { true } else { false }
        ShowIf(TurboHintText, HasHint)
        TurboW := if (HasHint?) { 480.0 } else { 380.0 }
        TurboH := if (HasHint?) { 78.0 } else { 50.0 }
        TurboBorder.SetDesiredSize(vector2{X := TurboW + 6.0, Y := TurboH + 6.0})
        TurboBg.SetDesiredSize(vector2{X := TurboW, Y := TurboH})

    # Updates live telemetry (stage archetype, mode, timer, global FAULTS & Medal pace, progress, rank).
    UpdateTelemetry<public>(
        DifficultyLevel:int,
        PackLabel:message,
        ArchetypeName:string,
        SurfaceName:string,
        ModeLabel:message,
        IsTrialsMode:logic,
        TotalSeconds:float,
        ParTimeSeconds:float,
        HasStarted:logic,
        IsFinished:logic,
        FaultCount:int,
        PenaltySeconds:float,
        ProgressFraction:float,
        ClearedCheckpoints:int,
        TotalCheckpoints:int,
        RankPos:int,
        TotalPlayers:int,
        BestTimeSeconds:float
    ):void =
        if (IsDisposed?):
            return

        IsMultiNow := if (TotalPlayers > 1) { true } else { false }
        IsWaiting := if (HasStarted?) { false } else { true }
        if (IsMultiNow <> IsMultiHud or IsWaiting <> IsBeforeStart):
            set IsMultiHud = IsMultiNow
            set IsBeforeStart = IsWaiting
            ApplyHudLayout()

        L := Lang
        StageMetaText.SetText(F_StageMeta(ModeLabel, DifficultyLevel, PackLabel))
        ArchetypeSubText.SetText(JoinDot(FindText(ArchetypeName), FindText(SurfaceName)))

        if (HasStarted?):
            TimerText.SetText(Raw(FormatRaceTime(TotalSeconds)))
            if (IsFinished?):
                TimerText.SetTextColor(MakeColorFromSRGB(1.0, 0.86, 0.28))
            else:
                TimerText.SetTextColor(MakeColorFromSRGB(0.96, 0.99, 1.0))
        else:
            TimerText.SetText(Tr(L, "00:00.0  ·  LISTO", "00:00.0  ·  READY"))
            TimerText.SetTextColor(MakeColorFromSRGB(0.58, 0.90, 1.0))

        PenaltyInt := if (P := Floor[PenaltySeconds]) { P } else { 0 }
        GoldTarget := ParTimeSeconds * 1.12
        if (IsTrialsMode?):
            # Trials medals go by faults: 0 = Gold (Platinum in time), up to 2 = Silver, more = Bronze.
            if (FaultCount = 0 and TotalSeconds <= ParTimeSeconds):
                PenaltyText.SetText(F_FaultsPlatinum(FormatRaceTime(ParTimeSeconds)))
                PenaltyText.SetTextColor(MakeColorFromSRGB(0.42, 0.94, 0.68))
            else if (FaultCount = 0):
                PenaltyText.SetText(Tr(L, "FALLOS: 0   ·   ORO", "FAULTS: 0   ·   GOLD"))
                PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.30))
            else if (FaultCount <= 2):
                PenaltyText.SetText(F_FaultsSilver(FaultCount, PenaltyInt))
                PenaltyText.SetTextColor(MakeColorFromSRGB(0.80, 0.88, 0.96))
            else:
                PenaltyText.SetText(F_FaultsBronze(FaultCount, PenaltyInt))
                PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.45, 0.42))
        else if (FaultCount = 0):
            PenaltyText.SetText(F_FaultsGold(FormatRaceTime(GoldTarget)))
            PenaltyText.SetTextColor(MakeColorFromSRGB(0.42, 0.94, 0.68))
        else if (FaultCount = 1):
            PenaltyText.SetText(F_FaultsStillGold(PenaltyInt))
            PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.30))
        else:
            PenaltyText.SetText(F_FaultsPenalty(FaultCount, PenaltyInt))
            PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.45, 0.42))

        ClampedFrac := if (ProgressFraction < 0.0) { 0.0 } else if (ProgressFraction > 1.0) { 1.0 } else { ProgressFraction }
        PctInt := if (Pct := Floor[ClampedFrac * 100.0]) { Pct } else { 0 }
        ProgressLabelText.SetText(F_Route(PctInt, ClearedCheckpoints, TotalCheckpoints))

        BarWidth := 6.0 + 344.0 * ClampedFrac
        ProgressFillBar.SetDesiredSize(vector2{X := BarWidth, Y := 11.0})
        if (IsFinished?):
            ProgressFillBar.SetColor(MakeColorFromSRGB(1.0, 0.84, 0.24))
        else if (IsTrialsMode?):
            ProgressFillBar.SetColor(MakeColorFromSRGB(1.0, 0.66, 0.16))
        else:
            ProgressFillBar.SetColor(MakeColorFromSRGB(0.18, 0.88, 1.0))

        if (TotalPlayers > 1):
            RankTitleText.SetText(F_Position(RankPos, TotalPlayers))
        else:
            RankTitleText.SetText(Tr(L, "MODO SOLO", "SOLO MODE"))

        if (BestTimeSeconds > 0.0):
            RankSubText.SetText(F_Best(FormatRaceTime(BestTimeSeconds)))
        else:
            RankSubText.SetText(Tr(L, "MEJOR: --:--.-", "BEST: --:--.-"))

        TurboHintText.SetText(if (IsTrialsMode?) { H_KeysTrials } else { H_Keys })

    # Live positions of every rider. An empty list hides the tower.
    UpdateTower<public>(Lines:[]table_line):void =
        if (IsDisposed?):
            return
        TowerTable.SetLines(Lines)

    # Updates Phase 3 rider/bike/coins strip and bottom-center rechargeable Turbo/Nitro gauge.
    UpdatePhase3Telemetry<public>(
        RiderName:string,
        BikeName:string,
        Coins:int,
        StageStuntScore:int,
        TurboChargePct:float,
        IsTurboActive:logic,
        IsMultiplayer:logic,
        IsCatchUpActive:logic
    ):void =
        if (IsDisposed?):
            return

        ProfileLineText.SetText(F_ProfileLine(RiderName, BikeName, Coins))
        if (IsMultiplayer? and IsCatchUpActive?):
            StuntLineText.SetText(F_TricksDraft(StageStuntScore))
            StuntLineText.SetTextColor(MakeColorFromSRGB(0.42, 0.96, 1.0))
        else if (IsMultiplayer?):
            StuntLineText.SetText(F_TricksBalance(StageStuntScore))
            StuntLineText.SetTextColor(MakeColorFromSRGB(0.76, 0.92, 1.0))
        else:
            StuntLineText.SetText(F_Stunts(StageStuntScore))
            StuntLineText.SetTextColor(MakeColorFromSRGB(1.0, 0.86, 0.36))

        ClampedTurbo := if (TurboChargePct < 0.0) { 0.0 } else if (TurboChargePct > 100.0) { 100.0 } else { TurboChargePct }
        TurboInt := if (T := Floor[ClampedTurbo]) { T } else { 0 }
        FillW := 6.0 + 344.0 * (ClampedTurbo / 100.0)
        TurboFillBar.SetDesiredSize(vector2{X := FillW, Y := 12.0})

        if (IsTurboActive?):
            TurboLabelText.SetText(F_TurboOn(TurboInt))
            TurboLabelText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.22))
            TurboFillBar.SetColor(MakeColorFromSRGB(1.0, 0.56, 0.12))
            TurboBorder.SetColor(MakeColorFromSRGB(1.0, 0.72, 0.16))
        else if (ClampedTurbo >= 25.0):
            TurboLabelText.SetText(F_TurboReady(TurboInt))
            TurboLabelText.SetTextColor(MakeColorFromSRGB(0.46, 0.96, 1.0))
            TurboFillBar.SetColor(MakeColorFromSRGB(0.14, 0.88, 1.0))
            TurboBorder.SetColor(MakeColorFromSRGB(0.18, 0.78, 0.98))
        else:
            TurboLabelText.SetText(F_TurboCharging(TurboInt))
            TurboLabelText.SetTextColor(MakeColorFromSRGB(0.68, 0.78, 0.90))
            TurboFillBar.SetColor(MakeColorFromSRGB(0.32, 0.52, 0.76))
            TurboBorder.SetColor(MakeColorFromSRGB(0.28, 0.44, 0.62))

    # Shows or hides the live airborne aerial stunt combo pill.
    UpdateTrickCombo<public>(IsVisible:logic, ComboCount:int, LastTrickName:message, PendingPoints:int):void =
        if (IsDisposed?):
            return
        if (IsVisible = false or HudMode = 0):
            TrickComboCard.SetVisibility(widget_visibility.Hidden)
            return

        TrickComboTitleText.SetText(F_Combo(ComboCount, PendingPoints))
        TrickComboDetailText.SetText(F_LandClean(LastTrickName))
        TrickComboCard.SetVisibility(widget_visibility.Visible)

    # Displays an animated unlock tutorial popup when the player unlocks an upgrade, trick, or Sport Bike.
    ShowUnlockTutorial<public>(Headline:message, ControlCue:message, Detail:message, DurationSec:float):void =
        if (IsDisposed?):
            return
        TutorialHeadlineText.SetText(Headline)
        TutorialControlText.SetText(ControlCue)
        TutorialSubText.SetText(Detail)
        TutorialCard.SetVisibility(widget_visibility.Visible)
        set TutorialToken += 1
        CurrentToken := TutorialToken
        spawn { AnimateUnlockTutorial(DurationSec, CurrentToken) }

    AnimateUnlockTutorial<private>(DurationSec:float, Token:int)<suspends>:void =
        StartT := GetSimulationElapsedTime()
        RevealDur := 0.35
        loop:
            if (IsDisposed? or TutorialToken <> Token):
                return
            Elapsed := GetSimulationElapsedTime() - StartT
            Frac := Clamp(Elapsed / RevealDur, 0.0, 1.0)
            BarW := Lerp(24.0, 520.0, Frac)
            TutorialAccentBar.SetDesiredSize(vector2{X := BarW, Y := 5.0})
            if (Frac >= 1.0):
                break
            Sleep(0.0)

        WaitRest := if (DurationSec > RevealDur) { DurationSec - RevealDur } else { 2.5 }
        Sleep(WaitRest)
        if (not IsDisposed? and TutorialToken = Token):
            TutorialCard.SetVisibility(widget_visibility.Hidden)

    # Updates the live rally co-driver anticipation badge below the top progress bar.
    UpdateCoDriverCallout<public>(
        HasCallout:logic,
        StyleKind:int,
        Headline:string,
        Detail:string,
        DistanceMeters:int
    ):void =
        if (IsDisposed?):
            return
        if (HasCallout = false or HudMode = 0):
            CoDriverCard.SetVisibility(widget_visibility.Hidden)
            return

        SafeDist := if (DistanceMeters < 5) { 5 } else { DistanceMeters }
        CoDriverTitleText.SetText(F_CoDriver(FindText(Headline), SafeDist))
        CoDriverSubText.SetText(FindText(Detail))

        if (StyleKind = 1):
            CoDriverAccent.SetColor(MakeColorFromSRGB(1.0, 0.72, 0.16))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(1.0, 0.90, 0.56))
        else if (StyleKind = 2):
            CoDriverAccent.SetColor(MakeColorFromSRGB(1.0, 0.44, 0.16))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(1.0, 0.78, 0.58))
        else if (StyleKind = 3):
            CoDriverAccent.SetColor(MakeColorFromSRGB(0.22, 0.88, 1.0))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(0.76, 0.96, 1.0))
        else if (StyleKind = 4):
            CoDriverAccent.SetColor(MakeColorFromSRGB(1.0, 0.36, 0.44))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(1.0, 0.78, 0.80))
        else if (StyleKind = 5):
            CoDriverAccent.SetColor(MakeColorFromSRGB(0.92, 0.34, 1.0))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(0.98, 0.78, 1.0))
        else if (StyleKind = 6):
            CoDriverAccent.SetColor(MakeColorFromSRGB(1.0, 0.84, 0.22))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(1.0, 0.94, 0.62))
        else if (StyleKind = 7):
            CoDriverAccent.SetColor(MakeColorFromSRGB(0.18, 0.94, 1.0))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(0.68, 0.98, 1.0))
        else if (StyleKind = 8):
            CoDriverAccent.SetColor(MakeColorFromSRGB(1.0, 0.54, 0.12))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(1.0, 0.88, 0.46))
        else:
            CoDriverAccent.SetColor(MakeColorFromSRGB(0.28, 0.92, 0.58))
            CoDriverTitleText.SetTextColor(MakeColorFromSRGB(0.84, 1.0, 0.90))

        CoDriverCard.SetVisibility(widget_visibility.Visible)

    # Shows or hides the live airborne Ski Jumping flight distance & airtime badge.
    UpdateSkiJumpMeter<public>(IsVisible:logic, JumpLabel:string, FlightMeters:int, AirtimeTenths:int):void =
        if (IsDisposed?):
            return
        if (IsVisible = false or HudMode = 0):
            SkiJumpCard.SetVisibility(widget_visibility.Hidden)
            return

        WholeSec := if (W := Quotient[AirtimeTenths, 10]) { W } else { 0 }
        RemTenths := if (R := Mod[AirtimeTenths, 10]) { R } else { 0 }
        SkiJumpTitleText.SetText(F_SkiTitle(FindText(JumpLabel)))
        SkiJumpMetricText.SetText(F_Flight(FlightMeters, "{WholeSec}.{RemTenths}"))
        SkiJumpCard.SetVisibility(widget_visibility.Visible)

    # Shows a styled transient banner for checkpoint splits (1), penalties (2), gold stunts/jumps (3), or stage info (0).
    ShowToast<public>(Headline:message, Subline:message, StyleKind:int, DurationSec:float):void =
        if (IsDisposed?):
            return
        # Minimal keeps faults and notices, but not checkpoint splits or trick scores.
        if (HudMode = 0 and (StyleKind = 1 or StyleKind = 3)):
            return
        ToastMainText.SetText(Headline)
        ToastSubText.SetText(Subline)
        if (StyleKind = 1):
            ToastBorder.SetColor(MakeColorFromSRGB(0.16, 0.92, 0.48))
            ToastAccent.SetColor(MakeColorFromSRGB(0.20, 0.98, 0.56))
            ToastMainText.SetTextColor(MakeColorFromSRGB(0.84, 1.0, 0.90))
        else if (StyleKind = 2):
            ToastBorder.SetColor(MakeColorFromSRGB(1.0, 0.34, 0.32))
            ToastAccent.SetColor(MakeColorFromSRGB(1.0, 0.44, 0.38))
            ToastMainText.SetTextColor(MakeColorFromSRGB(1.0, 0.86, 0.86))
        else if (StyleKind = 3):
            ToastBorder.SetColor(MakeColorFromSRGB(1.0, 0.82, 0.16))
            ToastAccent.SetColor(MakeColorFromSRGB(1.0, 0.90, 0.32))
            ToastMainText.SetTextColor(MakeColorFromSRGB(1.0, 0.95, 0.62))
        else:
            ToastBorder.SetColor(MakeColorFromSRGB(0.20, 0.84, 1.0))
            ToastAccent.SetColor(MakeColorFromSRGB(0.35, 0.92, 1.0))
            ToastMainText.SetTextColor(MakeColorFromSRGB(0.90, 0.98, 1.0))

        ToastCard.SetVisibility(widget_visibility.Visible)
        set ToastToken += 1
        CurrentToken := ToastToken
        spawn { HideToastAfter(DurationSec, CurrentToken) }

    HideToastAfter<private>(DurationSec:float, Token:int)<suspends>:void =
        Sleep(DurationSec)
        if (not IsDisposed? and ToastToken = Token):
            ToastCard.SetVisibility(widget_visibility.Hidden)

    # Displays the Summit Victory trophy card with Medal tier, Faults count, coins, dual ranks & multiplayer podium.
    ShowVictorySummary<public>(
        DifficultyLevel:int,
        ArchetypeName:string,
        FinishTimeSec:float,
        FaultCount:int,
        PenaltySec:float,
        MedalTier:int,
        MedalBonusCoins:int,
        BestJumpMeters:int,
        TotalStuntPts:int,
        CoinsEarned:int,
        TimeBoardRank:int,
        StuntBoardRank:int,
        NextStageLabel:message,
        CountdownSec:int,
        CoinBreakdown:message,
        MultiplayerStandings:?stage_standings
    ):void =
        if (IsDisposed?):
            return
        PenaltyInt := if (P := Floor[PenaltySec]) { P } else { 0 }

        VictoryHeadlineText.SetTextColor(MakeColorFromSRGB(1.0, 0.88, 0.30))
        if (MedalTier >= 4):
            VictoryBorder.SetColor(MakeColorFromSRGB(0.42, 0.96, 1.0))
            VictoryMedalText.SetTextColor(MakeColorFromSRGB(0.54, 0.98, 1.0))
        else if (MedalTier = 3):
            VictoryBorder.SetColor(MakeColorFromSRGB(1.0, 0.84, 0.18))
            VictoryMedalText.SetTextColor(MakeColorFromSRGB(1.0, 0.90, 0.34))
        else if (MedalTier = 2):
            VictoryBorder.SetColor(MakeColorFromSRGB(0.76, 0.84, 0.94))
            VictoryMedalText.SetTextColor(MakeColorFromSRGB(0.86, 0.92, 0.98))
        else:
            VictoryBorder.SetColor(MakeColorFromSRGB(0.86, 0.54, 0.28))
            VictoryMedalText.SetTextColor(MakeColorFromSRGB(0.96, 0.68, 0.42))

        VictoryHeadlineText.SetText(F_Summit(DifficultyLevel, FindText(ArchetypeName)))
        VictoryMedalText.SetText(F_MedalLine(GetMedalName(MedalTier), FaultCount, MedalBonusCoins))
        # Phase 5.5: time line + full coin breakdown (checkpoints, tricks, stage, medal) + wallet and next upgrade.
        TimeText := FormatRaceTime(FinishTimeSec)
        TimeLine := if (BestJumpMeters > 0) { F_TimeJump(TimeText, BestJumpMeters) } else { F_TimePenalty(TimeText, PenaltyInt) }
        VictoryStatsText.SetText(JoinLine(TimeLine, CoinBreakdown))
        VictoryRecordsText.SetText(F_StageRecords(TotalStuntPts, DifficultyLevel, TimeBoardRank, StuntBoardRank))
        ApplyVictoryStandings(MultiplayerStandings)
        VictoryCountdownText.SetText(F_Preparing(NextStageLabel, CountdownSec))
        VictoryCard.SetVisibility(widget_visibility.Visible)
        set VictoryAnimToken += 1
        CurrentToken := VictoryAnimToken
        spawn { AnimateTrophyPop(CurrentToken) }

    # Displays the final multiplayer stage podium for a rider who did not reach Finish before the cutoff.
    ShowStageTimeoutSummary<public>(
        DifficultyLevel:int,
        ArchetypeName:string,
        ProgressPct:int,
        FaultCount:int,
        TotalStuntPts:int,
        MultiplayerStandings:?stage_standings,
        NextStageLabel:message,
        CountdownSec:int
    ):void =
        if (IsDisposed?):
            return
        VictoryBorder.SetColor(MakeColorFromSRGB(0.36, 0.76, 1.0))
        VictoryHeadlineText.SetTextColor(MakeColorFromSRGB(0.56, 0.90, 1.0))
        VictoryMedalText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.34))
        VictoryHeadlineText.SetText(F_StageComplete(DifficultyLevel, FindText(ArchetypeName)))
        VictoryMedalText.SetText(F_Cutoff(ProgressPct, FaultCount))
        VictoryStatsText.SetText(F_StageStunts(TotalStuntPts))
        VictoryRecordsText.SetText(H_Standings)
        ApplyVictoryStandings(MultiplayerStandings)
        UpdateVictoryCountdown(NextStageLabel, CountdownSec)
        VictoryCard.SetVisibility(widget_visibility.Visible)

    # Final card of a cup: time, medal, points and faults of its nine stages, plus the totals.
    ShowCupSummary<public>(CupLabel:message, Results:[]cup_stage_result, CountdownSec:int):void =
        if (IsDisposed?):
            return
        var StageRows:message = H_Stage
        var TimeRows:message = H_Time
        var MedalRows:message = H_Medal
        var PointRows:message = H_Points
        var FaultRows:message = H_Faults
        var TotalTime:float = 0.0
        var TotalPoints:int = 0
        var TotalFaults:int = 0
        var TotalCoins:int = 0
        var Platinums:int = 0
        var Golds:int = 0
        var Silvers:int = 0
        var Bronzes:int = 0
        for (Lv := 1..ArchetypeCount):
            Theme := ResolveStageTheme(101, Lv)
            var TimeCell:string = "-"
            var MedalCell:message = H_NotFinished
            var PointCell:string = "-"
            var FaultCell:string = "-"
            for (Res : Results, Res.Level = Lv):
                set TimeCell = FormatRaceTime(Res.TimeSec)
                set MedalCell = GetMedalName(Res.MedalTier)
                set PointCell = "{Res.StuntScore}"
                set FaultCell = "{Res.FaultCount}"
                set TotalTime += Res.TimeSec
                set TotalPoints += Res.StuntScore
                set TotalFaults += Res.FaultCount
                set TotalCoins += Res.Coins
                if (Res.MedalTier >= 4):
                    set Platinums += 1
                else if (Res.MedalTier = 3):
                    set Golds += 1
                else if (Res.MedalTier = 2):
                    set Silvers += 1
                else:
                    set Bronzes += 1
            set StageRows = JoinLine(StageRows, Numbered(Lv, FindText(Theme(1))))
            set TimeRows = JoinLine(TimeRows, Raw(TimeCell))
            set MedalRows = JoinLine(MedalRows, MedalCell)
            set PointRows = JoinLine(PointRows, Raw(PointCell))
            set FaultRows = JoinLine(FaultRows, Raw(FaultCell))
        DoneCount := Results.Length

        VictoryBorder.SetColor(MakeColorFromSRGB(1.0, 0.84, 0.18))
        VictoryHeadlineText.SetTextColor(MakeColorFromSRGB(1.0, 0.88, 0.30))
        VictoryMedalText.SetTextColor(MakeColorFromSRGB(0.54, 0.98, 1.0))
        if (DoneCount >= ArchetypeCount):
            VictoryHeadlineText.SetText(F_CupComplete(CupLabel))
        else:
            VictoryHeadlineText.SetText(F_CupEnd(CupLabel, DoneCount, ArchetypeCount))
        VictoryMedalText.SetText(F_TotalTime(FormatRaceTime(TotalTime), TotalPoints))
        VictoryStatsText.SetText(F_MedalCount(Platinums, Golds, Silvers, Bronzes))
        VictoryRecordsText.SetText(F_StageRewards(TotalFaults, TotalCoins))
        ApplyVictoryStandings(false)
        CupStageCol.SetText(StageRows)
        CupTimeCol.SetText(TimeRows)
        CupMedalCol.SetText(MedalRows)
        CupPointsCol.SetText(PointRows)
        CupFaultsCol.SetText(FaultRows)
        CupTable.SetVisibility(widget_visibility.Visible)
        VictoryBorder.SetDesiredSize(vector2{X := 860.0, Y := 640.0})
        VictoryBg.SetDesiredSize(vector2{X := 852.0, Y := 632.0})
        UpdateCupSummaryCountdown(CountdownSec)
        VictoryCard.SetVisibility(widget_visibility.Visible)
        set VictoryAnimToken += 1
        CurrentToken := VictoryAnimToken
        spawn { AnimateTrophyPop(CurrentToken) }

    # Multiplayer card with the overall standings, after a stage or at the end of the cup (Subhead = champion).
    ShowOverallCard<public>(Headline:message, Subhead:message, Lines:[]table_line, Countdown:message):void =
        if (IsDisposed?):
            return
        VictoryBorder.SetColor(MakeColorFromSRGB(1.0, 0.84, 0.18))
        VictoryHeadlineText.SetTextColor(MakeColorFromSRGB(1.0, 0.88, 0.30))
        VictoryMedalText.SetTextColor(MakeColorFromSRGB(0.54, 0.98, 1.0))
        VictoryHeadlineText.SetText(Headline)
        VictoryMedalText.SetText(Subhead)
        VictoryStatsText.SetText(V_PointsKey)
        VictoryRecordsText.SetText(Raw(""))
        ApplyVictoryStandings(false)
        # A wide borderless panel without the trophy, so the table is what stands out.
        VictoryBorder.SetVisibility(widget_visibility.Collapsed)
        VictoryTrophy.SetVisibility(widget_visibility.Collapsed)
        OverallTable.SetLines(Lines)
        VictoryBg.SetDesiredSize(vector2{X := 960.0, Y := 240.0 + 54.0 * (1.0 * Lines.Length)})
        VictoryCountdownText.SetText(Countdown)
        VictoryCard.SetVisibility(widget_visibility.Visible)
        set VictoryAnimToken += 1
        CurrentToken := VictoryAnimToken
        spawn { AnimateTrophyPop(CurrentToken) }

    UpdateCardCountdown<public>(Countdown:message):void =
        if (not IsDisposed?):
            VictoryCountdownText.SetText(Countdown)

    UpdateCupSummaryCountdown<public>(CountdownSec:int):void =
        if (IsDisposed?):
            return
        VictoryCountdownText.SetText(F_PickCup(CountdownSec))

    ApplyVictoryStandings<private>(Standings:?stage_standings):void =
        CupTable.SetVisibility(widget_visibility.Collapsed)
        OverallTable.Hide()
        if (Stage := Standings?):
            # With other riders, the same wide borderless panel as the overall standings.
            VictoryBorder.SetVisibility(widget_visibility.Collapsed)
            VictoryTrophy.SetVisibility(widget_visibility.Collapsed)
            StagePodiumTable.SetLines(Stage.Lines)
            VictoryStandingsText.SetText(Stage.Footer)
            VictoryStandingsText.SetVisibility(widget_visibility.Visible)
            VictoryBg.SetDesiredSize(vector2{X := 960.0, Y := 320.0 + 46.0 * (1.0 * Stage.Lines.Length)})
        else:
            StagePodiumTable.Hide()
            VictoryBorder.SetVisibility(widget_visibility.Visible)
            VictoryTrophy.SetVisibility(widget_visibility.Visible)
            VictoryStandingsText.SetVisibility(widget_visibility.Collapsed)
            VictoryBorder.SetDesiredSize(vector2{X := 700.0, Y := 356.0})
            VictoryBg.SetDesiredSize(vector2{X := 692.0, Y := 348.0})

    # Updates the multiplayer stage podium rows live while riders finish.
    UpdateVictoryStandings<public>(Standings:?stage_standings):void =
        if (IsDisposed?):
            return
        ApplyVictoryStandings(Standings)

    # Shows waiting-for-rivals status before the final multiplayer podium countdown begins.
    UpdateVictoryWaitingRivals<public>(WaitRemainingSec:int):void =
        if (IsDisposed?):
            return
        VictoryCountdownText.SetText(F_WaitRiders(WaitRemainingSec))

    # Updates only the countdown text during the victory summary transition.
    UpdateVictoryCountdown<public>(NextStageLabel:message, CountdownSec:int):void =
        if (IsDisposed?):
            return
        VictoryCountdownText.SetText(if (CountdownSec > 0) { F_NextUp(NextStageLabel, CountdownSec) } else { F_Building(NextStageLabel) })

    # Hides the Summit Victory card when the new stage begins.
    HideVictorySummary<public>():void =
        set VictoryAnimToken += 1
        VictoryCard.SetVisibility(widget_visibility.Hidden)

    AnimateTrophyPop<private>(Token:int)<suspends>:void =
        StartT := GetSimulationElapsedTime()
        Duration := 0.30
        loop:
            if (IsDisposed? or VictoryAnimToken <> Token):
                break
            Elapsed := GetSimulationElapsedTime() - StartT
            RawT := Clamp(Elapsed / Duration, 0.0, 1.0)
            Size := if (RawT < 0.7):
                Lerp(84.0, 146.0, RawT / 0.7)
            else:
                Lerp(146.0, 126.0, (RawT - 0.7) / 0.3)
            VictoryTrophy.SetDesiredSize(vector2{X := Size, Y := Size})
            if (RawT >= 1.0):
                break
            Sleep(0.0)

    # Removes the HUD cleanly from the player's UI.
    Dispose<public>():void =
        set IsDisposed = true
        set ToastToken += 1
        set TutorialToken += 1
        set VictoryAnimToken += 1
        if (PlayerUI := GetPlayerUI[OwnerPlayer]):
            PlayerUI.RemoveWidget(RootCanvas)

# Factory creating and attaching a complete non-blocking Alpine MX HUD.
# Top-Right is kept 100% open for the native Fortnite Alpine Minimap!
CreatePlayerRaceHud(InPlayer:player):?player_race_hud =
    if (PlayerUI := GetPlayerUI[InPlayer]):
        StageMetaText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.54, 0.86, 1.0),
            DefaultTextSize := 14.0,
            DefaultJustification := text_justification.Left
        }
        ArchetypeSubText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.84, 0.36),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }
        TimerText := text_block{
            DefaultText := H_Ready,
            DefaultTextColor := MakeColorFromSRGB(0.96, 0.99, 1.0),
            DefaultTextSize := 28.0,
            DefaultJustification := text_justification.Left,
            DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.8
        }
        PenaltyText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.42, 0.94, 0.68),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }

        TopLeftBorder := color_block{
            DefaultColor := MakeColorFromSRGB(0.18, 0.76, 0.96),
            DefaultOpacity := 0.88,
            DefaultDesiredSize := vector2{X := 378.0, Y := 118.0}
        }
        TopLeftBg := color_block{
            DefaultColor := MakeColorFromSRGB(0.04, 0.08, 0.14),
            DefaultOpacity := 0.92,
            DefaultDesiredSize := vector2{X := 372.0, Y := 112.0}
        }
        TopLeftCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := TopLeftBorder,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := TopLeftBg,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.22, 0.88, 1.0),
                        DefaultOpacity := 1.0,
                        DefaultDesiredSize := vector2{X := 1.0, Y := 4.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Top,
                    Padding := margin{Left := 3.0, Top := 3.0, Right := 3.0}
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := StageMetaText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 10.0, Left := 16.0}
                            },
                            stack_box_slot{
                                Widget := ArchetypeSubText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 1.0, Left := 16.0}
                            },
                            stack_box_slot{
                                Widget := TimerText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 2.0, Left := 16.0}
                            },
                            stack_box_slot{
                                Widget := PenaltyText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 1.0, Left := 16.0, Bottom := 8.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        RankTitleText := text_block{
            DefaultText := H_Solo,
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.86, 0.30),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Left,
            DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.75
        }
        RankSubText := text_block{
            DefaultText := H_NoBest,
            DefaultTextColor := MakeColorFromSRGB(0.78, 0.88, 0.98),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }
        RankCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.84, 0.66, 0.18),
                        DefaultOpacity := 0.85,
                        DefaultDesiredSize := vector2{X := 378.0, Y := 42.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.05, 0.08, 0.14),
                        DefaultOpacity := 0.90,
                        DefaultDesiredSize := vector2{X := 372.0, Y := 36.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := array{
                            stack_box_slot{
                                Widget := RankTitleText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                VerticalAlignment := vertical_alignment.Center,
                                Padding := margin{Left := 16.0, Right := 18.0}
                            },
                            stack_box_slot{
                                Widget := RankSubText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                VerticalAlignment := vertical_alignment.Center
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        ProfileLineText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.90, 0.96, 1.0),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }
        StuntLineText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.86, 0.36),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }
        ProfileCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.14, 0.54, 0.82),
                        DefaultOpacity := 0.85,
                        DefaultDesiredSize := vector2{X := 378.0, Y := 52.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.04, 0.08, 0.14),
                        DefaultOpacity := 0.90,
                        DefaultDesiredSize := vector2{X := 372.0, Y := 46.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := ProfileLineText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 6.0, Left := 14.0}
                            },
                            stack_box_slot{
                                Widget := StuntLineText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 2.0, Left := 14.0, Bottom := 6.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        ProgressLabelText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.96, 1.0),
            DefaultTextSize := 16.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.75
        }
        ProgressFillBar := color_block{
            DefaultColor := MakeColorFromSRGB(0.18, 0.88, 1.0),
            DefaultOpacity := 1.0,
            DefaultDesiredSize := vector2{X := 8.0, Y := 11.0}
        }
        ProgressTrack := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.12, 0.20, 0.30),
                        DefaultOpacity := 0.95,
                        DefaultDesiredSize := vector2{X := 350.0, Y := 11.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := ProgressFillBar,
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        TopCenterCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.04, 0.08, 0.14),
                        DefaultOpacity := 0.88,
                        DefaultDesiredSize := vector2{X := 386.0, Y := 58.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := ProgressLabelText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 8.0, Bottom := 6.0}
                            },
                            stack_box_slot{
                                Widget := ProgressTrack,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 10.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        CoDriverAccent := color_block{
            DefaultColor := MakeColorFromSRGB(1.0, 0.72, 0.16),
            DefaultOpacity := 1.0,
            DefaultDesiredSize := vector2{X := 7.0, Y := 50.0}
        }
        CoDriverTitleText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.90, 0.56),
            DefaultTextSize := 16.0,
            DefaultJustification := text_justification.Left,
            DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.8
        }
        CoDriverSubText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.84, 0.92, 0.98),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }
        CoDriverCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.04, 0.07, 0.13),
                        DefaultOpacity := 0.90,
                        DefaultDesiredSize := vector2{X := 440.0, Y := 50.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := CoDriverAccent,
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := CoDriverTitleText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 6.0, Left := 18.0}
                            },
                            stack_box_slot{
                                Widget := CoDriverSubText,
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 1.0, Left := 18.0, Bottom := 6.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        CoDriverCard.SetVisibility(widget_visibility.Hidden)

        SkiJumpTitleText := text_block{
            DefaultText := Raw("SKI JUMPING"),
            DefaultTextColor := MakeColorFromSRGB(0.58, 0.96, 1.0),
            DefaultTextSize := 14.0,
            DefaultJustification := text_justification.Center
        }
        SkiJumpMetricText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.90, 0.34),
            DefaultTextSize := 24.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        SkiJumpCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.18, 0.92, 1.0),
                        DefaultOpacity := 0.92,
                        DefaultDesiredSize := vector2{X := 424.0, Y := 66.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.03, 0.09, 0.18),
                        DefaultOpacity := 0.94,
                        DefaultDesiredSize := vector2{X := 418.0, Y := 60.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := SkiJumpTitleText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 7.0}
                            },
                            stack_box_slot{
                                Widget := SkiJumpMetricText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 1.0, Bottom := 6.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        SkiJumpCard.SetVisibility(widget_visibility.Hidden)

        TurboBorder := color_block{
            DefaultColor := MakeColorFromSRGB(0.18, 0.78, 0.98),
            DefaultOpacity := 0.90,
            DefaultDesiredSize := vector2{X := 486.0, Y := 84.0}
        }
        TurboLabelText := text_block{
            DefaultText := F_TurboReady(100),
            DefaultTextColor := MakeColorFromSRGB(0.46, 0.96, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.8
        }
        TurboFillBar := color_block{
            DefaultColor := MakeColorFromSRGB(0.14, 0.88, 1.0),
            DefaultOpacity := 1.0,
            DefaultDesiredSize := vector2{X := 350.0, Y := 12.0}
        }
        TurboTrack := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.10, 0.16, 0.26),
                        DefaultOpacity := 0.96,
                        DefaultDesiredSize := vector2{X := 350.0, Y := 12.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := TurboFillBar,
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        TurboHintText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.76, 0.86, 0.96),
            DefaultTextSize := 11.5,
            DefaultJustification := text_justification.Center
        }
        TurboBg := color_block{
            DefaultColor := MakeColorFromSRGB(0.03, 0.07, 0.14),
            DefaultOpacity := 0.93,
            DefaultDesiredSize := vector2{X := 480.0, Y := 78.0}
        }
        TurboCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := TurboBorder,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := TurboBg,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := TurboLabelText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 6.0, Bottom := 4.0}
                            },
                            stack_box_slot{
                                Widget := TurboTrack,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 4.0}
                            },
                            stack_box_slot{
                                Widget := TurboHintText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 5.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        TrickComboTitleText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.24),
            DefaultTextSize := 20.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        TrickComboDetailText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.88, 0.96, 1.0),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Center
        }
        TrickComboCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(1.0, 0.72, 0.14),
                        DefaultOpacity := 0.94,
                        DefaultDesiredSize := vector2{X := 448.0, Y := 60.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.06, 0.08, 0.16),
                        DefaultOpacity := 0.95,
                        DefaultDesiredSize := vector2{X := 442.0, Y := 54.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := TrickComboTitleText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 6.0, Bottom := 2.0}
                            },
                            stack_box_slot{
                                Widget := TrickComboDetailText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 6.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        TrickComboCard.SetVisibility(widget_visibility.Hidden)

        TutorialAccentBar := color_block{
            DefaultColor := MakeColorFromSRGB(1.0, 0.84, 0.22),
            DefaultOpacity := 1.0,
            DefaultDesiredSize := vector2{X := 520.0, Y := 5.0}
        }
        TutorialHeadlineText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.90, 0.34),
            DefaultTextSize := 20.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        TutorialControlText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.42, 0.96, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Center
        }
        TutorialSubText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.86, 0.92, 0.98),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Center
        }
        TutorialCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.16, 0.84, 1.0),
                        DefaultOpacity := 0.94,
                        DefaultDesiredSize := vector2{X := 548.0, Y := 94.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.03, 0.08, 0.16),
                        DefaultOpacity := 0.96,
                        DefaultDesiredSize := vector2{X := 542.0, Y := 88.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := TutorialAccentBar,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Top,
                    Padding := margin{Top := 3.0}
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := TutorialHeadlineText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 12.0, Bottom := 2.0}
                            },
                            stack_box_slot{
                                Widget := TutorialControlText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 2.0}
                            },
                            stack_box_slot{
                                Widget := TutorialSubText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 10.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        TutorialCard.SetVisibility(widget_visibility.Hidden)

        ToastBorder := color_block{
            DefaultColor := MakeColorFromSRGB(0.20, 0.84, 1.0),
            DefaultOpacity := 0.92,
            DefaultDesiredSize := vector2{X := 520.0, Y := 72.0}
        }
        ToastAccent := color_block{
            DefaultColor := MakeColorFromSRGB(0.35, 0.92, 1.0),
            DefaultOpacity := 1.0,
            DefaultDesiredSize := vector2{X := 8.0, Y := 66.0}
        }
        ToastMainText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.98, 1.0),
            DefaultTextSize := 21.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        ToastSubText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.84, 0.92, 0.98),
            DefaultTextSize := 14.0,
            DefaultJustification := text_justification.Center
        }
        ToastCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := ToastBorder,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.04, 0.07, 0.13),
                        DefaultOpacity := 0.94,
                        DefaultDesiredSize := vector2{X := 514.0, Y := 66.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := ToastAccent,
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Left := 3.0}
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := ToastMainText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 10.0, Bottom := 2.0}
                            },
                            stack_box_slot{
                                Widget := ToastSubText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 10.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        ToastCard.SetVisibility(widget_visibility.Hidden)

        VictoryBorder := color_block{
            DefaultColor := MakeColorFromSRGB(1.0, 0.82, 0.20),
            DefaultOpacity := 0.94,
            DefaultDesiredSize := vector2{X := 700.0, Y := 356.0}
        }
        VictoryTrophy := texture_block{
            DefaultImage := T_WinnerTrophy,
            DefaultDesiredSize := vector2{X := 126.0, Y := 126.0}
        }
        VictoryHeadlineText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.30),
            DefaultTextSize := 24.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        VictoryMedalText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.90, 0.34),
            DefaultTextSize := 20.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        VictoryStatsText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.97, 1.0),
            DefaultTextSize := 15.5,
            DefaultJustification := text_justification.Center
        }
        VictoryRecordsText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.42),
            DefaultTextSize := 14.5,
            DefaultJustification := text_justification.Center
        }
        VictoryStandingsText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.84, 0.96, 1.0),
            DefaultTextSize := 18.0,
            DefaultJustification := text_justification.Center
        }
        VictoryStandingsText.SetVisibility(widget_visibility.Collapsed)
        CupStageCol := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.97, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Left
        }
        CupTimeCol := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.46, 0.92, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Center
        }
        CupMedalCol := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.42),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Center
        }
        CupPointsCol := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.97, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Right
        }
        CupFaultsCol := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.97, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Right
        }
        CupTable := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{Widget := CupStageCol, Padding := margin{Right := 30.0}},
                stack_box_slot{Widget := CupTimeCol, Padding := margin{Right := 30.0}},
                stack_box_slot{Widget := CupMedalCol, Padding := margin{Right := 30.0}},
                stack_box_slot{Widget := CupPointsCol, Padding := margin{Right := 30.0}},
                stack_box_slot{Widget := CupFaultsCol}
            }
        }
        CupTable.SetVisibility(widget_visibility.Collapsed)
        VictoryCountdownText := text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.46, 0.92, 1.0),
            DefaultTextSize := 14.0,
            DefaultJustification := text_justification.Center
        }
        VictoryBg := color_block{
            DefaultColor := MakeColorFromSRGB(0.04, 0.07, 0.14),
            DefaultOpacity := 0.95,
            DefaultDesiredSize := vector2{X := 692.0, Y := 348.0}
        }
        OverallTable := MakeStandingsTable(array{H_Pos, H_Rider, H_Stage, H_Gap, H_Total}, array{90.0, 420.0, 130.0, 130.0, 130.0}, 8, 50.0, 26.0)
        StagePodiumTable := MakeStandingsTable(array{H_Pos, H_Rider, H_Time, H_Medal, H_Faults, H_Total}, array{70.0, 290.0, 200.0, 140.0, 80.0, 80.0}, 8, 44.0, 21.0)
        TowerTable := MakeStandingsTable(array{}, array{40.0, 190.0, 110.0}, 4, 30.0, 15.0)

        VictoryCard := overlay{
            Slots := array{
                overlay_slot{
                    Widget := VictoryBorder,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := VictoryBg,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := VictoryTrophy,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 12.0, Bottom := 4.0}
                            },
                            stack_box_slot{
                                Widget := VictoryHeadlineText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 4.0}
                            },
                            stack_box_slot{
                                Widget := VictoryMedalText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 6.0}
                            },
                            stack_box_slot{
                                Widget := VictoryStatsText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 4.0}
                            },
                            stack_box_slot{
                                Widget := VictoryRecordsText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 6.0}
                            },
                            stack_box_slot{
                                Widget := StagePodiumTable.Root,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Top := 4.0, Bottom := 6.0}
                            },
                            stack_box_slot{
                                Widget := VictoryStandingsText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 8.0}
                            },
                            stack_box_slot{
                                Widget := CupTable,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 10.0}
                            },
                            stack_box_slot{
                                Widget := OverallTable.Root,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 12.0}
                            },
                            stack_box_slot{
                                Widget := VictoryCountdownText,
                                HorizontalAlignment := horizontal_alignment.Center,
                                Padding := margin{Bottom := 12.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }
        VictoryCard.SetVisibility(widget_visibility.Hidden)

        # One column, so the cards below move up when the HUD mode hides or shrinks one.
        LeftColumn := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := TopLeftCard, HorizontalAlignment := horizontal_alignment.Left},
                stack_box_slot{Widget := RankCard, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 6.0}},
                stack_box_slot{Widget := ProfileCard, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 6.0}},
                stack_box_slot{Widget := TowerTable.Root, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 6.0}}
            }
        }

        RootCanvas := canvas{
            Slots := array{
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 0.0, Y := 0.0}},
                    Offsets := margin{Left := 24.0, Top := 22.0},
                    Alignment := vector2{X := 0.0, Y := 0.0},
                    SizeToContent := true,
                    ZOrder := 10,
                    Widget := LeftColumn
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.0}, Maximum := vector2{X := 0.5, Y := 0.0}},
                    Offsets := margin{Left := 0.0, Top := 22.0},
                    Alignment := vector2{X := 0.5, Y := 0.0},
                    SizeToContent := true,
                    ZOrder := 10,
                    Widget := TopCenterCard
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.0}, Maximum := vector2{X := 0.5, Y := 0.0}},
                    Offsets := margin{Left := 0.0, Top := 88.0},
                    Alignment := vector2{X := 0.5, Y := 0.0},
                    SizeToContent := true,
                    ZOrder := 12,
                    Widget := CoDriverCard
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.0}, Maximum := vector2{X := 0.5, Y := 0.0}},
                    Offsets := margin{Left := 0.0, Top := 148.0},
                    Alignment := vector2{X := 0.5, Y := 0.0},
                    SizeToContent := true,
                    ZOrder := 16,
                    Widget := SkiJumpCard
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.94}, Maximum := vector2{X := 0.5, Y := 0.94}},
                    Offsets := margin{Left := 0.0, Top := 0.0},
                    Alignment := vector2{X := 0.5, Y := 1.0},
                    SizeToContent := true,
                    ZOrder := 14,
                    Widget := TurboCard
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.80}, Maximum := vector2{X := 0.5, Y := 0.80}},
                    Offsets := margin{Left := 0.0, Top := 0.0},
                    Alignment := vector2{X := 0.5, Y := 0.5},
                    SizeToContent := true,
                    ZOrder := 18,
                    Widget := TrickComboCard
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.66}, Maximum := vector2{X := 0.5, Y := 0.66}},
                    Offsets := margin{Left := 0.0, Top := 0.0},
                    Alignment := vector2{X := 0.5, Y := 0.5},
                    SizeToContent := true,
                    ZOrder := 24,
                    Widget := TutorialCard
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.24}, Maximum := vector2{X := 0.5, Y := 0.24}},
                    Offsets := margin{Left := 0.0, Top := 0.0},
                    Alignment := vector2{X := 0.5, Y := 0.5},
                    SizeToContent := true,
                    ZOrder := 20,
                    Widget := ToastCard
                },
                canvas_slot{
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.44}, Maximum := vector2{X := 0.5, Y := 0.44}},
                    Offsets := margin{Left := 0.0, Top := 0.0},
                    Alignment := vector2{X := 0.5, Y := 0.5},
                    SizeToContent := true,
                    ZOrder := 30,
                    Widget := VictoryCard
                }
            }
        }

        PlayerUI.AddWidget(RootCanvas, player_ui_slot{ZOrder := 10, InputMode := ui_input_mode.None})

        option{
            player_race_hud{
                OwnerPlayer := InPlayer,
                RootCanvas := RootCanvas,
                StageMetaText := StageMetaText,
                ArchetypeSubText := ArchetypeSubText,
                TimerText := TimerText,
                PenaltyText := PenaltyText,
                RankTitleText := RankTitleText,
                RankSubText := RankSubText,
                ProfileLineText := ProfileLineText,
                StuntLineText := StuntLineText,
                ProgressLabelText := ProgressLabelText,
                ProgressFillBar := ProgressFillBar,
                CoDriverCard := CoDriverCard,
                CoDriverAccent := CoDriverAccent,
                CoDriverTitleText := CoDriverTitleText,
                CoDriverSubText := CoDriverSubText,
                SkiJumpCard := SkiJumpCard,
                SkiJumpTitleText := SkiJumpTitleText,
                SkiJumpMetricText := SkiJumpMetricText,
                TurboBorder := TurboBorder,
                TurboLabelText := TurboLabelText,
                TurboFillBar := TurboFillBar,
                TurboHintText := TurboHintText,
                TrickComboCard := TrickComboCard,
                TrickComboTitleText := TrickComboTitleText,
                TrickComboDetailText := TrickComboDetailText,
                TutorialCard := TutorialCard,
                TutorialAccentBar := TutorialAccentBar,
                TutorialHeadlineText := TutorialHeadlineText,
                TutorialControlText := TutorialControlText,
                TutorialSubText := TutorialSubText,
                ToastCard := ToastCard,
                ToastBorder := ToastBorder,
                ToastAccent := ToastAccent,
                ToastMainText := ToastMainText,
                ToastSubText := ToastSubText,
                VictoryCard := VictoryCard,
                VictoryBorder := VictoryBorder,
                VictoryBg := VictoryBg,
                VictoryTrophy := VictoryTrophy,
                VictoryHeadlineText := VictoryHeadlineText,
                VictoryMedalText := VictoryMedalText,
                VictoryStatsText := VictoryStatsText,
                VictoryRecordsText := VictoryRecordsText,
                VictoryStandingsText := VictoryStandingsText,
                CupTable := CupTable,
                CupStageCol := CupStageCol,
                CupTimeCol := CupTimeCol,
                CupMedalCol := CupMedalCol,
                CupPointsCol := CupPointsCol,
                CupFaultsCol := CupFaultsCol,
                VictoryCountdownText := VictoryCountdownText,
                OverallTable := OverallTable,
                StagePodiumTable := StagePodiumTable,
                TowerTable := TowerTable,
                TopLeftBorder := TopLeftBorder,
                TopLeftBg := TopLeftBg,
                RankCard := RankCard,
                ProfileCard := ProfileCard,
                TopCenterCard := TopCenterCard,
                TurboBg := TurboBg
            }
        }
    else:
        false
