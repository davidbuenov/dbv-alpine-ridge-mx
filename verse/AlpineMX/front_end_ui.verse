# =============================================================================
# UEFNBootcampVerseProject — Title screen, Illustrated Mode, Cups & Soundtrack
# Galleries, Credits, How to play & ES/EN language switch
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

# --- LANGUAGE ---
# Not used since 0.4.0: every text is localizable and follows the language of Fortnite (loc_text.verse). The saved map
# stays because it was already published.
alpine_language_pref<public> := class<final><persistable>:
    LangIdx<public>:int = 0

var AlpineLanguagePrefs<public>:weak_map(player, alpine_language_pref) = map{}

GetPlayerLanguage<public>(Player:player)<transacts>:int =
    if (Pref := AlpineLanguagePrefs[Player]):
        Pref.LangIdx
    else:
        1

# First visit: saves the language so it does not change later. New players start in English; whoever already has a
# profile played before 0.4.0, when the default was Spanish. Call it before LoadOrCreateProfile creates the profile.
EnsurePlayerLanguage<public>(Player:player):void =
    HasLanguage := if (Pref := AlpineLanguagePrefs[Player]) { true } else { false }
    if (HasLanguage = false):
        IsReturning := if (Prof := AlpinePlayerProfiles[Player]) { true } else { false }
        SavePlayerLanguage(Player, if (IsReturning?) { 0 } else { 1 })

SavePlayerLanguage<public>(Player:player, LangIdx:int)<transacts>:void =
    SafeIdx := if (LangIdx = 1) { 1 } else { 0 }
    if (set AlpineLanguagePrefs[Player] = alpine_language_pref{LangIdx := SafeIdx}) {}

# Callbacks from the title screen into race_manager_component.
title_screen_delegate<public> := interface:
    HandleTitlePlayArcade<public>(Player:player):void
    HandleTitleOpenMenu<public>(Player:player, TabIdx:int):void
    HandleTitleExit<public>(Player:player):void
    # Mode gallery: CardIdx 0 = Arcade Mix, 1..8 = archetype catalog index 0..7.
    HandleTitlePlayMode<public>(Player:player, CardIdx:int):void
    # Cups gallery: PackIdx 0..3; PlayAfter=true equips and launches directly, false unlocks/equips in-place.
    HandleTitleSelectPack<public>(Player:player, PackIdx:int, PlayAfter:logic):void
    # Cups gallery card 4: Freestyle Shuffle — generates a fresh layout and launches directly.
    HandleTitleShuffleTracks<public>(Player:player):void
    HandleTitleToggleMusic<public>(Player:player):void
    HandleTitleToggleSfx<public>(Player:player):void
    # Soundtrack gallery: unlocks (with coins if locked), equips & plays TrackIdx 0..8 immediately.
    HandleTitleSelectMusic<public>(Player:player, TrackIdx:int):void
    # Welcome screen: starts the first race on the chosen bike (0 = Dirt, 1 = Sport on loan).
    HandleWelcomePlay<public>(Player:player, BikeKind:int):void

# View of player_title_screen for new players: logo, language, bike and PLAY.
CupsViewIdx<public>:int = 3
WelcomeViewIdx<public>:int = 6

# Range of values that a color_block accepts as opacity.
scrim_opacity := type{_X:float where 0.0 <= _X, _X <= 1.0}

# Current game version shown on the Title Screen (bottom-left) and in Credits.
GameVersion<public>:string = "0.4.0"

# Mode gallery (10 cards) and Cups gallery (4 Cups + Freestyle Shuffle = 5 cards).
GalleryCardCount<public>:int = 10
CupsCardCount<public>:int = 5

GetGalleryCardName<public>(Lang:int, CardIdx:int):message =
    if (CardIdx = 0):
        Raw("ARCADE MIX")
    else if (CardIdx = 1):
        Tr(Lang, "CRESTA ALPINA", "ALPINE RIDGE")
    else if (CardIdx = 2):
        Raw("SKI JUMPING")
    else if (CardIdx = 3):
        Tr(Lang, "TRIALS ALPINO 2.5D", "ALPINE TRIALS 2.5D")
    else if (CardIdx = 4):
        Tr(Lang, "GRAND PRIX ALPINO", "ALPINE GRAND PRIX")
    else if (CardIdx = 5):
        Tr(Lang, "DESCENSO GLACIAR", "GLACIER DESCENT")
    else if (CardIdx = 6):
        Tr(Lang, "PUERTO DE MONTAÑA", "MOUNTAIN PASS")
    else if (CardIdx = 7):
        Tr(Lang, "PUENTES DEL ABISMO", "SKY BRIDGES")
    else if (CardIdx = 9):
        Tr(Lang, "BOSQUE ALPINO", "ALPINE FOREST")
    else:
        Tr(Lang, "CAÑÓN DE WHOOPS", "WHOOPS CANYON")

GetGalleryCardDesc<public>(Lang:int, CardIdx:int):message =
    if (CardIdx = 0):
        Tr(Lang, "Los 9 estilos encadenados en un campeonato.\nCada etapa superada sube la dificultad.", "All 9 styles back to back in one championship.\nEvery stage you clear raises the difficulty.")
    else if (CardIdx = 1):
        Tr(Lang, "El clásico alpino equilibrado:\nsaltos, curvas y bosques nevados.", "The balanced alpine classic:\njumps, turns and snowy forests.")
    else if (CardIdx = 2):
        Tr(Lang, "Bajada estrecha a fondo hacia un trampolín gigante.\nVuela lejos, haz trucos y aterriza recto.", "A narrow flat-out chute into a giant ramp.\nFly far, do tricks and land straight.")
    else if (CardIdx = 3):
        Tr(Lang, "Cámara lateral: troncos, escalones y looping 360°.\nEquilibrio y gas fino, sin barandillas.", "Side camera: logs, steps and a 360° loop.\nBalance and fine throttle, no rails.")
    else if (CardIdx = 4):
        Tr(Lang, "Circuito de asfalto modular muy rápido\ncon chicanes, puentes y gran salto final.", "A very fast modular asphalt circuit\nwith chicanes, bridges and a big final jump.")
    else if (CardIdx = 5):
        Tr(Lang, "Bajada veloz sobre hielo y nieve\ncon saltos step-down encadenados.", "A fast run over ice and snow\nwith chained step-down jumps.")
    else if (CardIdx = 6):
        Tr(Lang, "Horquillas peraltadas y subida técnica\npor una carretera de montaña.", "Banked hairpins and a technical climb\nup a mountain road.")
    else if (CardIdx = 7):
        Tr(Lang, "Puentes estrechos de madera sobre el vacío.\nUn error y al checkpoint.", "Narrow wooden bridges over the void.\nOne mistake and it's back to the checkpoint.")
    else if (CardIdx = 9):
        Tr(Lang, "Baja al fondo del valle y cruza el bosque\npor un camino a ras de suelo.", "Go down to the valley floor and cross the forest\non a ground-level path.")
    else:
        Tr(Lang, "Olas rítmicas y saltos encadenados\npara los amantes del ritmo.", "Rhythm whoops and chained jumps\nfor lovers of flow.")

GetGalleryCardTags<public>(Lang:int, CardIdx:int):message =
    if (CardIdx = 0):
        Tr(Lang, "TODAS LAS MOTOS  ·  DIFICULTAD PROGRESIVA", "ALL BIKES  ·  PROGRESSIVE DIFFICULTY")
    else if (CardIdx = 3):
        Tr(Lang, "DIRT BIKE  ·  DIFÍCIL", "DIRT BIKE  ·  HARD")
    else if (CardIdx = 4 or CardIdx = 6):
        Tr(Lang, "SPORT BIKE  ·  MEDIA", "SPORT BIKE  ·  MEDIUM")
    else if (CardIdx = 2 or CardIdx = 7):
        Tr(Lang, "DIRT BIKE  ·  MEDIA", "DIRT BIKE  ·  MEDIUM")
    else:
        Tr(Lang, "DIRT BIKE  ·  FÁCIL", "DIRT BIKE  ·  EASY")

# Accent colour per mode card (frames, badges & dots).
GetGalleryCardColor<public>(CardIdx:int)<computes>:color =
    if (CardIdx = 0):
        MakeColorFromSRGB(1.0, 0.78, 0.16)
    else if (CardIdx = 1):
        MakeColorFromSRGB(0.22, 0.72, 0.44)
    else if (CardIdx = 2):
        MakeColorFromSRGB(0.36, 0.76, 1.0)
    else if (CardIdx = 3):
        MakeColorFromSRGB(0.92, 0.50, 0.16)
    else if (CardIdx = 4):
        MakeColorFromSRGB(0.90, 0.22, 0.26)
    else if (CardIdx = 5):
        MakeColorFromSRGB(0.42, 0.90, 0.98)
    else if (CardIdx = 6):
        MakeColorFromSRGB(0.56, 0.46, 0.88)
    else if (CardIdx = 7):
        MakeColorFromSRGB(0.76, 0.52, 0.26)
    else if (CardIdx = 9):
        MakeColorFromSRGB(0.12, 0.56, 0.30)
    else:
        MakeColorFromSRGB(0.96, 0.66, 0.26)

# Accent colour per Cup gallery card (Classic, Vertigo, Glacier, Extreme, Freestyle).
GetCupsCardColor<public>(CupCardIdx:int)<computes>:color =
    if (CupCardIdx = 0):
        MakeColorFromSRGB(0.22, 0.74, 0.98)
    else if (CupCardIdx = 1):
        MakeColorFromSRGB(0.74, 0.44, 0.98)
    else if (CupCardIdx = 2):
        MakeColorFromSRGB(0.24, 0.92, 0.84)
    else if (CupCardIdx = 3):
        MakeColorFromSRGB(0.98, 0.54, 0.14)
    else:
        MakeColorFromSRGB(1.0, 0.82, 0.18)

# Accent colour per Soundtrack album card (0..8).
GetMusicCardColor<public>(TrackIdx:int)<computes>:color =
    if (TrackIdx = 0):
        MakeColorFromSRGB(1.0, 0.78, 0.18)
    else if (TrackIdx = 1):
        MakeColorFromSRGB(0.28, 0.86, 0.98)
    else if (TrackIdx = 2):
        MakeColorFromSRGB(0.26, 0.76, 1.0)
    else if (TrackIdx = 3):
        MakeColorFromSRGB(0.36, 0.88, 0.66)
    else if (TrackIdx = 4):
        MakeColorFromSRGB(0.96, 0.34, 0.34)
    else if (TrackIdx = 5):
        MakeColorFromSRGB(0.72, 0.44, 0.98)
    else if (TrackIdx = 6):
        MakeColorFromSRGB(0.46, 0.62, 1.0)
    else if (TrackIdx = 7):
        MakeColorFromSRGB(0.98, 0.54, 0.22)
    else:
        MakeColorFromSRGB(1.0, 0.84, 0.28)

# ActionKind:
#   0 = Play Arcade · 1 = Open in-race menu tab (Param)
#   3 = Switch view (Param: 0=Title, 1=Help, 2=Modes, 3=Cups, 4=Music, 5=Credits) · 4 = Exit
#   5 = Mode gallery step (Param -1 / +1) · 6 = Play selected mode card
#   7 = Cups gallery step (Param -1 / +1) · 8 = Select/Unlock Cup (Param: 0=stay, 1=play)
#   9 = Freestyle Shuffle & Play · 10 = Next music volume · 11 = Next SFX volume
#   12 = Music gallery step (Param -1 / +1) · 13 = Select / Unlock & Play music track
#   14 = Welcome screen: choose bike (Param: 0=Dirt, 1=Sport) · 15 = Welcome screen: play
title_button_binder := class:
    Screen:player_title_screen
    ActionKind:int
    Param:int

    OnButtonClicked(Msg:widget_message):void =
        Screen.HandleAction(ActionKind, Param)

# Full-screen start screen with illustrated Game Modes, Cups & Soundtrack galleries,
# Credits, How to Play, clean side menu & ES/EN switcher.
player_title_screen<public> := class:
    OwnerPlayer<public>:player
    Delegate<public>:title_screen_delegate
    var IsOpen<public>:logic = false
    var CurrentView<public>:int = 0
    var ActiveCanvas<private>:?canvas = false
    var IsWelcomeCanvas<private>:logic = false
    var ActiveMainWidget<private>:?widget = false
    var ActiveSideWidget<private>:?widget = false
    var ActiveHintWidget<private>:?widget = false
    var PendingFocusWidget<private>:?widget = false
    # Button (action, param) that gets the focus back after the next rebuild; -1 = the panel's main button.
    var FocusKind<private>:int = -1
    var FocusParam<private>:int = 0
    var RestoredFocusWidget<private>:?widget = false
    var FadeVeil<private>:?color_block = false
    var AccentBar<private>:?color_block = false
    var CachedProfile<private>:alpine_player_profile = alpine_player_profile{}
    var CachedLang<private>:int = 0
    var CachedIsSolo<private>:logic = true
    var CachedActivePackIdx<private>:int = 0
    var CachedIsShuffle<private>:logic = false
    var CachedActivePackLabel<private>:message = T_CupClassic
    var CachedMusicPref<private>:alpine_music_pref = alpine_music_pref{}
    var GalleryIdx<public>:int = 0
    var CupsIdx<public>:int = 0
    var MusicIdx<public>:int = 0
    var WelcomeBikeIdx<public>:int = 0
    var MusicOn<public>:logic = true
    var SfxOn<public>:logic = true
    var MusicLevel<public>:int = 2
    var SfxLevel<public>:int = 2

    Open<public>(
        Profile:alpine_player_profile,
        LangIdx:int,
        IsSolo:logic,
        ViewIdx:int,
        ActivePackIdx:int,
        IsShuffleMode:logic,
        ActivePackLabel:message,
        MusicPref:alpine_music_pref
    ):void =
        set CachedProfile = Profile
        set CachedLang = LangIdx
        set CachedIsSolo = IsSolo
        set CachedActivePackIdx = ActivePackIdx
        set CachedIsShuffle = IsShuffleMode
        set CachedActivePackLabel = ActivePackLabel
        set CachedMusicPref = MusicPref
        set CurrentView = if (ViewIdx = 1) { 1 } else if (ViewIdx = 2) { 2 } else if (ViewIdx = 3) { 3 } else if (ViewIdx = 4) { 4 } else if (ViewIdx = 5) { 5 } else if (ViewIdx = WelcomeViewIdx) { WelcomeViewIdx } else { 0 }
        IsWelcome := if (CurrentView = WelcomeViewIdx) { true } else { false }
        # The welcome screen has another background: a canvas made for the other kind of view cannot be reused.
        if (IsOpen?, IsWelcome <> IsWelcomeCanvas):
            Close()
        set IsWelcomeCanvas = IsWelcome
        if (PlayerUI := GetPlayerUI[OwnerPlayer]):
            set PendingFocusWidget = false
            set RestoredFocusWidget = false
            NewMain := if (CurrentView = 1):
                BuildHelpPanel()
            else if (CurrentView = 2):
                BuildGalleryPanel()
            else if (CurrentView = 3):
                BuildCupsGalleryPanel()
            else if (CurrentView = 4):
                BuildMusicGalleryPanel()
            else if (CurrentView = 5):
                BuildCreditsPanel()
            else if (IsWelcome?):
                BuildWelcomePanel()
            else:
                BuildHeroPanel()
            NewSide:widget = if (IsWelcome?) { stack_box{Orientation := orientation.Vertical, Slots := array{}} } else { BuildSideMenu() }
            NewHint := MakeText(
                Tr(CachedLang, "En carrera pulsa [B] (PC) o [↓] (Mando) para modos, copas, garaje y reinicio", "During a race press [B] (PC) or [↓] (Gamepad) for modes, cups, garage and restart"),
                13.0,
                MakeColorFromSRGB(0.66, 0.82, 0.96)
            )
            MainSlot := canvas_slot{
                Anchors := anchors{Minimum := vector2{X := 0.06, Y := 0.5}, Maximum := vector2{X := 0.06, Y := 0.5}},
                Alignment := vector2{X := 0.0, Y := 0.5},
                SizeToContent := true,
                ZOrder := 3,
                Widget := NewMain
            }
            # Welcome screen: the languages go to the top corner, away from the bike.
            SideY := if (IsWelcome?) { 0.08 } else { 0.48 }
            SideSlot := canvas_slot{
                Anchors := anchors{Minimum := vector2{X := 0.94, Y := SideY}, Maximum := vector2{X := 0.94, Y := SideY}},
                Alignment := vector2{X := 1.0, Y := 0.5},
                SizeToContent := true,
                ZOrder := 3,
                Widget := NewSide
            }
            HintSlot := canvas_slot{
                Anchors := anchors{Minimum := vector2{X := 0.46, Y := 0.965}, Maximum := vector2{X := 0.46, Y := 0.965}},
                Alignment := vector2{X := 0.5, Y := 1.0},
                SizeToContent := true,
                ZOrder := 3,
                Widget := NewHint
            }

            if (RootCanvas := ActiveCanvas?):
                # Keep root canvas alive while switching language/views/cards so cursor & focus stay stable.
                RootCanvas.AddWidget(MainSlot)
                RootCanvas.AddWidget(SideSlot)
                RootCanvas.AddWidget(HintSlot)
                if (OldMain := ActiveMainWidget?):
                    RootCanvas.RemoveWidget(OldMain)
                if (OldSide := ActiveSideWidget?):
                    RootCanvas.RemoveWidget(OldSide)
                if (OldHint := ActiveHintWidget?):
                    RootCanvas.RemoveWidget(OldHint)
                set ActiveMainWidget = option{NewMain}
                set ActiveSideWidget = option{NewSide}
                set ActiveHintWidget = option{NewHint}
                set IsOpen = true
            else:
                Veil := color_block{DefaultColor := MakeColorFromSRGB(0.0, 0.0, 0.0), DefaultOpacity := 1.0}
                set FadeVeil = option{Veil}
                NewCanvas := canvas{
                    Slots := MakeScrimSlots(IsWelcome) + array{
                        # Left accent stripe.
                        canvas_slot{
                            Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 0.0, Y := 1.0}},
                            Offsets := margin{Left := 0.0, Top := 0.0, Right := 10.0, Bottom := 0.0},
                            ZOrder := 2,
                            Widget := color_block{DefaultColor := MakeColorFromSRGB(1.0, 0.84, 0.18), DefaultOpacity := 1.0}
                        },
                        MainSlot,
                        SideSlot,
                        HintSlot,
                        # Subtle version tag in the bottom-left corner.
                        canvas_slot{
                            Anchors := anchors{Minimum := vector2{X := 0.025, Y := 0.97}, Maximum := vector2{X := 0.025, Y := 0.97}},
                            Alignment := vector2{X := 0.0, Y := 1.0},
                            SizeToContent := true,
                            ZOrder := 3,
                            Widget := MakeLeftText(Raw("v{GameVersion}"), 12.0, MakeColorFromSRGB(0.58, 0.74, 0.88))
                        },
                        canvas_slot{
                            Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}},
                            Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0},
                            ZOrder := 9,
                            Widget := Veil
                        }
                    }
                }
                PlayerUI.AddWidget(NewCanvas, player_ui_slot{ZOrder := 60, InputMode := ui_input_mode.All})
                set ActiveCanvas = option{NewCanvas}
                set ActiveMainWidget = option{NewMain}
                set ActiveSideWidget = option{NewSide}
                set ActiveHintWidget = option{NewHint}
                set IsOpen = true
                spawn { PlayIntroAsync() }

            # The rebuilt copy of the button just used keeps the focus; otherwise the panel's main button.
            if (SameBtn := RestoredFocusWidget?):
                PlayerUI.SetFocus(SameBtn)
            else if (FocusW := PendingFocusWidget?):
                PlayerUI.SetFocus(FocusW)
            set FocusKind = -1

    Close<public>():void =
        if (OldCanvas := ActiveCanvas?):
            if (PlayerUI := GetPlayerUI[OwnerPlayer]):
                PlayerUI.RemoveWidget(OldCanvas)
        set ActiveCanvas = false
        set ActiveMainWidget = false
        set ActiveSideWidget = false
        set ActiveHintWidget = false
        set PendingFocusWidget = false
        set RestoredFocusWidget = false
        set FadeVeil = false
        set AccentBar = false
        set IsOpen = false

    # Decides which button keeps the focus after this action: going back returns to the button that opened
    # the panel, opening a panel goes to its main button, and everything else stays on the pressed button.
    # The menu button (1) is remembered until the title screen opens again.
    RememberFocus<private>(ActionKind:int, Param:int):void =
        if (ActionKind = 3):
            set FocusKind = if (Param = 0) { 3 } else { -1 }
            set FocusParam = CurrentView
        # On the welcome screen, choosing a bike moves the focus to PLAY.
        else if (ActionKind = 0 or ActionKind = 4 or ActionKind = 6 or ActionKind = 9 or ActionKind = 14 or ActionKind = 15 or (ActionKind = 8 and Param = 1)):
            set FocusKind = -1
        else:
            set FocusKind = ActionKind
            set FocusParam = Param

    HandleAction<public>(ActionKind:int, Param:int):void =
        RememberFocus(ActionKind, Param)
        if (ActionKind = 0):
            Delegate.HandleTitlePlayArcade(OwnerPlayer)
        else if (ActionKind = 1):
            Delegate.HandleTitleOpenMenu(OwnerPlayer, Param)
        else if (ActionKind = 3):
            if (Param = 3 and CurrentView <> 3):
                set CupsIdx = if (CachedIsShuffle?) { 4 } else { CachedActivePackIdx }
            if (Param = 4 and CurrentView <> 4):
                set MusicIdx = CachedMusicPref.SelectedTrackIdx
            Open(CachedProfile, CachedLang, CachedIsSolo, Param, CachedActivePackIdx, CachedIsShuffle, CachedActivePackLabel, CachedMusicPref)
        else if (ActionKind = 5):
            Next := GalleryIdx + Param
            set GalleryIdx = if (Next < 0) { GalleryCardCount - 1 } else if (Next >= GalleryCardCount) { 0 } else { Next }
            Open(CachedProfile, CachedLang, CachedIsSolo, 2, CachedActivePackIdx, CachedIsShuffle, CachedActivePackLabel, CachedMusicPref)
        else if (ActionKind = 6):
            Delegate.HandleTitlePlayMode(OwnerPlayer, GalleryIdx)
        else if (ActionKind = 7):
            NextCup := CupsIdx + Param
            set CupsIdx = if (NextCup < 0) { CupsCardCount - 1 } else if (NextCup >= CupsCardCount) { 0 } else { NextCup }
            Open(CachedProfile, CachedLang, CachedIsSolo, 3, CachedActivePackIdx, CachedIsShuffle, CachedActivePackLabel, CachedMusicPref)
        else if (ActionKind = 8):
            PlayAfter := if (Param = 1) { true } else { false }
            Delegate.HandleTitleSelectPack(OwnerPlayer, CupsIdx, PlayAfter)
        else if (ActionKind = 9):
            Delegate.HandleTitleShuffleTracks(OwnerPlayer)
        else if (ActionKind = 10):
            Delegate.HandleTitleToggleMusic(OwnerPlayer)
        else if (ActionKind = 11):
            Delegate.HandleTitleToggleSfx(OwnerPlayer)
        else if (ActionKind = 12):
            NextTrack := MusicIdx + Param
            set MusicIdx = if (NextTrack < 0) { MusicTrackCount - 1 } else if (NextTrack >= MusicTrackCount) { 0 } else { NextTrack }
            Open(CachedProfile, CachedLang, CachedIsSolo, 4, CachedActivePackIdx, CachedIsShuffle, CachedActivePackLabel, CachedMusicPref)
        else if (ActionKind = 13):
            Delegate.HandleTitleSelectMusic(OwnerPlayer, MusicIdx)
        else if (ActionKind = 14):
            # A late press after PLAY must not open the welcome screen again.
            if (IsOpen?):
                set WelcomeBikeIdx = Param
                Open(CachedProfile, CachedLang, CachedIsSolo, WelcomeViewIdx, CachedActivePackIdx, CachedIsShuffle, CachedActivePackLabel, CachedMusicPref)
        else if (ActionKind = 15):
            Delegate.HandleWelcomePlay(OwnerPlayer, WelcomeBikeIdx)
        else:
            Delegate.HandleTitleExit(OwnerPlayer)

    # Intro effect: black veil fades out while the yellow accent bar sweeps under the title.
    PlayIntroAsync<private>()<suspends>:void =
        if (Veil := FadeVeil?):
            Veil.SetOpacity(0.85)
            Sleep(0.05)
            Veil.SetOpacity(0.65)
            Sleep(0.05)
            Veil.SetOpacity(0.45)
            Sleep(0.05)
            Veil.SetOpacity(0.25)
            Sleep(0.05)
            Veil.SetOpacity(0.10)
            Sleep(0.05)
            Veil.SetOpacity(0.0)
            Veil.SetVisibility(widget_visibility.Collapsed)
        if (Bar := AccentBar?):
            for (Step := 1..12):
                Bar.SetDesiredSize(vector2{X := Step * 40.0, Y := 6.0})
                Sleep(0.025)

    # --- POSTER TEXTURE RESOLVERS (Phase 5.3, Cups Gallery & Soundtrack Album) ---

    MakeModePosterWidget<private>(CardIdx:int, Size:vector2):texture_block =
        if (CardIdx = 0):
            texture_block{DefaultImage := Textures.T_Mode_ArcadeMix, DefaultDesiredSize := Size}
        else if (CardIdx = 1):
            texture_block{DefaultImage := Textures.T_Mode_AlpineRidge, DefaultDesiredSize := Size}
        else if (CardIdx = 2):
            texture_block{DefaultImage := Textures.T_Mode_SkiJumping, DefaultDesiredSize := Size}
        else if (CardIdx = 3):
            texture_block{DefaultImage := Textures.T_Mode_AlpineTrials, DefaultDesiredSize := Size}
        else if (CardIdx = 4):
            texture_block{DefaultImage := Textures.T_Mode_GrandPrix, DefaultDesiredSize := Size}
        else if (CardIdx = 5):
            texture_block{DefaultImage := Textures.T_Mode_GlacierDescent, DefaultDesiredSize := Size}
        else if (CardIdx = 6):
            texture_block{DefaultImage := Textures.T_Mode_MountainPass, DefaultDesiredSize := Size}
        else if (CardIdx = 7):
            texture_block{DefaultImage := Textures.T_Mode_SkyBridges, DefaultDesiredSize := Size}
        else if (CardIdx = 9):
            texture_block{DefaultImage := Textures.T_Mode_AlpineForest,DefaultDesiredSize := Size}
        else:
            texture_block{DefaultImage := Textures.T_Mode_WhoopsCanyon, DefaultDesiredSize := Size}

    MakeCupPosterWidget<private>(CupCardIdx:int, Size:vector2):texture_block =
        if (CupCardIdx = 0):
            texture_block{DefaultImage := Textures.T_Cup_Classic, DefaultDesiredSize := Size}
        else if (CupCardIdx = 1):
            texture_block{DefaultImage := Textures.T_Cup_Vertigo, DefaultDesiredSize := Size}
        else if (CupCardIdx = 2):
            texture_block{DefaultImage := Textures.T_Cup_Glacier, DefaultDesiredSize := Size}
        else if (CupCardIdx = 3):
            texture_block{DefaultImage := Textures.T_Cup_Extreme, DefaultDesiredSize := Size}
        else:
            # Freestyle Shuffle card uses its exclusive T_Cup_Freestyle key art.
            texture_block{DefaultImage := Textures.T_Cup_Freestyle, DefaultDesiredSize := Size}

    MakeMusicPosterWidget<private>(TrackIdx:int, Size:vector2):texture_block =
        if (TrackIdx = 0):
            texture_block{DefaultImage := Textures.T_Music_RidgeLineDrive, DefaultDesiredSize := Size}
        else if (TrackIdx = 1):
            texture_block{DefaultImage := Textures.T_Music_GlacierCruiser, DefaultDesiredSize := Size}
        else if (TrackIdx = 2):
            texture_block{DefaultImage := Textures.T_Music_SubzeroDescent, DefaultDesiredSize := Size}
        else if (TrackIdx = 3):
            texture_block{DefaultImage := Textures.T_Mode_AlpineRidge, DefaultDesiredSize := Size}
        else if (TrackIdx = 4):
            texture_block{DefaultImage := Textures.T_Music_BlackIcePursuit, DefaultDesiredSize := Size}
        else if (TrackIdx = 5):
            texture_block{DefaultImage := Textures.T_Music_MidnightSlalom, DefaultDesiredSize := Size}
        else if (TrackIdx = 6):
            texture_block{DefaultImage := Textures.T_Music_MoonlightDrift, DefaultDesiredSize := Size}
        else if (TrackIdx = 7):
            texture_block{DefaultImage := Textures.T_Music_MidnightOnTheRidge, DefaultDesiredSize := Size}
        else:
            texture_block{DefaultImage := Textures.T_Music_SummitAtMidnight, DefaultDesiredSize := Size}

    # --- UI PRIMITIVES ---

    MakeButton<private>(Label:message,IsLoud:logic, ActionKind:int, Param:int):widget =
        Binder := title_button_binder{Screen := Self, ActionKind := ActionKind, Param := Param}
        NewBtn:widget = if (IsLoud?):
            Btn := button_loud{DefaultText := Label}
            Btn.OnClick().Subscribe(Binder.OnButtonClicked)
            Btn
        else:
            Btn := button_quiet{DefaultText := Label}
            Btn.OnClick().Subscribe(Binder.OnButtonClicked)
            Btn
        if (FocusKind = ActionKind, FocusParam = Param):
            set RestoredFocusWidget = option{NewBtn}
        NewBtn

    # "<" and ">" of a gallery, placed in the same row as its action buttons: left / right on the gamepad
    # reaches every button and the arrows never move when the labels change.
    MakeStepSlots<private>(StepKind:int):[]stack_box_slot =
        array{
            stack_box_slot{Widget := MakeButton(Raw("<"), false, StepKind, -1), Padding := margin{Right := 8.0}},
            stack_box_slot{Widget := MakeButton(Raw(">"), false, StepKind, 1), Padding := margin{Right := 20.0}}
        }

    # Uniform quiet button + crisp 3 px gold active underline (zero vertical swelling or overlap!).
    MakeNavButton<private>(Label:message,IsActive:logic, ActionKind:int, Param:int):widget =
        Btn := MakeButton(Label, false, ActionKind, Param)
        BarOpacity := if (IsActive?) { 1.0 } else { 0.0 }
        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{
                    Widget := Btn,
                    HorizontalAlignment := horizontal_alignment.Fill
                },
                stack_box_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(1.0, 0.84, 0.18),
                        DefaultOpacity := BarOpacity,
                        DefaultDesiredSize := vector2{X := 1.0, Y := 3.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Top := 3.0}
                }
            }
        }

    MakeText<private>(Label:message,Size:float, Col:color):widget =
        text_block{
            DefaultText := Label,
            DefaultTextColor := Col,
            DefaultTextSize := Size,
            DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }

    MakeLeftText<private>(Label:message,Size:float, Col:color):widget =
        text_block{
            DefaultText := Label,
            DefaultTextColor := Col,
            DefaultTextSize := Size,
            DefaultJustification := text_justification.Left,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }

    MakeBlock<private>(Col:color, W:float, H:float):color_block =
        color_block{DefaultColor := Col, DefaultOpacity := 1.0, DefaultDesiredSize := vector2{X := W, Y := H}}

    # Compact status pill badge (e.g. "1 / 9", "● ACTIVA", "✓ DESBLOQUEADA").
    MakeBadgePill<private>(Label:message,BorderCol:color, FillCol:color, TextCol:color):widget =
        overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{DefaultColor := BorderCol, DefaultOpacity := 0.92},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := color_block{DefaultColor := FillCol, DefaultOpacity := 0.92},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.5, Top := 1.5, Right := 1.5, Bottom := 1.5}
                },
                overlay_slot{
                    Widget := MakeText(Label, 13.0, TextCol),
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Left := 10.0, Right := 10.0, Top := 4.0, Bottom := 4.0}
                }
            }
        }

    # Card with a coloured frame (border) and a dark fill that always wraps its content.
    MakeFramedCard<private>(Inner:widget, FrameCol:color, FillCol:color, Pad:float):widget =
        overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{DefaultColor := FrameCol, DefaultOpacity := 0.95},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := color_block{DefaultColor := FillCol, DefaultOpacity := 0.96},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 2.5, Top := 2.5, Right := 2.5, Bottom := 2.5}
                },
                overlay_slot{
                    Widget := Inner,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Left := Pad, Top := Pad, Right := Pad, Bottom := Pad}
                }
            }
        }

    BuildWalletCard<private>():widget =
        L := CachedLang
        ActiveTrackName := GetMusicTrackTitle(CachedMusicPref.SelectedTrackIdx)
        TrackLine := if (MusicOn?) { Raw("♪ {ActiveTrackName}") } else { Tr(L, "♪ MÚSICA EN PAUSA", "♪ MUSIC MUTED") }
        Inner := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := MakeText(Tr(L, "TUS MONEDAS", "YOUR COINS"), 12.5, MakeColorFromSRGB(0.58, 0.92, 1.0)), HorizontalAlignment := horizontal_alignment.Center},
                stack_box_slot{Widget := MakeText(Raw("{CachedProfile.Coins}"), 34.0, MakeColorFromSRGB(1.0, 0.86, 0.28)), HorizontalAlignment := horizontal_alignment.Center},
                stack_box_slot{
                    Widget := MakeText(
                        F_StagesPack(CachedProfile.TotalStagesCleared, CachedActivePackLabel),
                        12.0,
                        MakeColorFromSRGB(0.84, 0.94, 1.0)
                    ),
                    HorizontalAlignment := horizontal_alignment.Center
                },
                stack_box_slot{
                    Widget := MakeText(
                        TrackLine,
                        11.5,
                        if (MusicOn?) { MakeColorFromSRGB(0.46, 0.92, 1.0) } else { MakeColorFromSRGB(0.56, 0.64, 0.74) }
                    ),
                    HorizontalAlignment := horizontal_alignment.Center,
                    Padding := margin{Top := 3.0}
                }
            }
        }
        MakeFramedCard(Inner, MakeColorFromSRGB(1.0, 0.80, 0.18), MakeColorFromSRGB(0.05, 0.08, 0.15), 12.0)

    BuildAudioRow<private>():widget =
        L := CachedLang
        MusicVol := GetVolumeName(MusicOn, MusicLevel)
        MusicLbl := F_Music(MusicVol)
        SfxLbl := Raw("SFX: {GetVolumeName(SfxOn, SfxLevel)}")
        stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{Widget := MakeNavButton(MusicLbl, MusicOn, 10, 0), VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 8.0}},
                stack_box_slot{Widget := MakeNavButton(SfxLbl, SfxOn, 11, 0), VerticalAlignment := vertical_alignment.Center}
            }
        }

    BuildSideMenu<private>():widget =
        L := CachedLang
        ExitLabel := if (CachedIsSolo?) { Tr(L, "SALIR", "EXIT") } else { Tr(L, "SALIR (MENÚ)", "EXIT (MENU)") }
        SideDivider := color_block{
            DefaultColor := MakeColorFromSRGB(0.32, 0.72, 0.96),
            DefaultOpacity := 0.28,
            DefaultDesiredSize := vector2{X := 220.0, Y := 1.0}
        }
        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := BuildWalletCard(), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 12.0}},
                stack_box_slot{Widget := MakeNavButton(Tr(L, "MODOS DE JUEGO", "GAME MODES"), if (CurrentView = 2) { true } else { false }, 3, 2), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                stack_box_slot{Widget := MakeNavButton(Tr(L, "COPAS", "CUPS"), if (CurrentView = 3) { true } else { false }, 3, 3), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                stack_box_slot{Widget := MakeNavButton(Tr(L, "♪  BANDA SONORA", "♪  SOUNDTRACK"), if (CurrentView = 4) { true } else { false }, 3, 4), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                stack_box_slot{Widget := MakeNavButton(Tr(L, "GARAJE", "GARAGE"), false, 1, 0), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                stack_box_slot{Widget := MakeNavButton(Tr(L, "PILOTOS", "RIDERS"), false, 1, 1), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                stack_box_slot{Widget := MakeNavButton(Tr(L, "RÉCORDS", "RECORDS"), false, 1, 2), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                stack_box_slot{Widget := SideDivider, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Top := 2.0, Bottom := 8.0}},
                stack_box_slot{Widget := MakeNavButton(Tr(L, "CÓMO SE JUEGA", "HOW TO PLAY"), if (CurrentView = 1) { true } else { false }, 3, 1), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                stack_box_slot{
                    Widget := stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := array{
                            stack_box_slot{Widget := MakeNavButton(Tr(L, "CRÉDITOS", "CREDITS"), if (CurrentView = 5) { true } else { false }, 3, 5), Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Right := 6.0}},
                            stack_box_slot{Widget := MakeNavButton(ExitLabel, false, 4, 0), Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Fill}
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Bottom := 8.0}
                },
                stack_box_slot{Widget := BuildAudioRow(), HorizontalAlignment := horizontal_alignment.Center}
            }
        }

    BuildHeroPanel<private>():widget =
        L := CachedLang
        Bar := MakeBlock(MakeColorFromSRGB(1.0, 0.84, 0.18), 40.0, 6.0)
        set AccentBar = option{Bar}

        PlayBtn := MakeButton(Tr(L, "▶  JUGAR AHORA", "▶  PLAY NOW"), true, 0, 0)
        set PendingFocusWidget = option{PlayBtn}
        PlayCardInner := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := MakeLeftText(F_Recommended(CachedActivePackLabel), 13.0, MakeColorFromSRGB(0.58, 0.92, 1.0)), HorizontalAlignment := horizontal_alignment.Left},
                stack_box_slot{Widget := MakeLeftText(Raw("ARCADE MIX"), 34.0, MakeColorFromSRGB(1.0, 1.0, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 2.0}},
                stack_box_slot{
                    Widget := MakeLeftText(
                        Tr(L, "9 mundos alpinos encadenados · etapas de ~90 s", "9 alpine worlds back to back · ~90 s stages"),
                        15.0,
                        MakeColorFromSRGB(0.84, 0.94, 1.0)
                    ),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Top := 2.0, Bottom := 14.0}
                },
                stack_box_slot{
                    Widget := PlayBtn,
                    HorizontalAlignment := horizontal_alignment.Left
                }
            }
        }
        PlayCard := MakeFramedCard(PlayCardInner, MakeColorFromSRGB(1.0, 0.84, 0.18), MakeColorFromSRGB(0.07, 0.14, 0.26), 18.0)

        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := MakeLeftText(Tr(L, "CAMPEONATO ALPINO DE MOTOCROSS", "ALPINE MOTOCROSS CHAMPIONSHIP"), 16.0, MakeColorFromSRGB(0.38, 0.94, 1.0)), HorizontalAlignment := horizontal_alignment.Left},
                stack_box_slot{
                    # Official logo (1440x608 PNG), shown at 560x236.
                    Widget := texture_block{
                        DefaultImage := Textures.T_AlpineRidgeLogo,
                        DefaultDesiredSize := vector2{X := 560.0, Y := 236.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Top := 4.0}
                },
                stack_box_slot{Widget := Bar, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 4.0, Bottom := 12.0}},
                stack_box_slot{
                    Widget := MakeLeftText(
                        Tr(L, "De la salida a la cima: salta, haz trucos y gana medallas.", "From the start gate to the summit: jump, trick and win medals."),
                        17.0,
                        MakeColorFromSRGB(0.90, 0.96, 1.0)
                    ),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 22.0}
                },
                stack_box_slot{Widget := PlayCard, HorizontalAlignment := horizontal_alignment.Left}
            }
        }

    # Rating of the welcome screen bike: label and five blocks, lit up to Level.
    MakeWelcomeStatRow<private>(Label:message,Level:int):stack_box_slot =
        Blocks := for (Step := 1..5):
            BlockCol := if (Step <= Level) { MakeColorFromSRGB(1.0, 0.84, 0.18) } else { MakeColorFromSRGB(0.20, 0.28, 0.38) }
            stack_box_slot{Widget := MakeBlock(BlockCol, 46.0, 9.0), VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 5.0}}
        stack_box_slot{
            Widget := stack_box{
                Orientation := orientation.Vertical,
                Slots := array{
                    stack_box_slot{Widget := MakeLeftText(Label, 14.0, MakeColorFromSRGB(0.84, 0.94, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 4.0}},
                    stack_box_slot{Widget := stack_box{Orientation := orientation.Horizontal, Slots := Blocks}, HorizontalAlignment := horizontal_alignment.Left}
                }
            },
            HorizontalAlignment := horizontal_alignment.Left,
            Padding := margin{Bottom := 10.0}
        }

    # Left side of the welcome screen. The chosen bike turns on the right, seen by the showroom camera of the race manager.
    BuildWelcomePanel<private>():widget =
        L := CachedLang
        IsSport := if (WelcomeBikeIdx = 1) { true } else { false }
        Bar := MakeBlock(MakeColorFromSRGB(1.0, 0.84, 0.18), 40.0, 6.0)
        set AccentBar = option{Bar}
        PlayBtn := MakeButton(Tr(L, "▶  JUGAR", "▶  PLAY"), true, 15, 0)
        set PendingFocusWidget = option{PlayBtn}
        DirtBtn := MakeNavButton(Raw("DIRT BIKE"), if (IsSport?) { false } else { true }, 14, 0)
        SportBtn := MakeNavButton(Raw("SPORT BIKE"), IsSport, 14, 1)
        BikeName := Raw(if (IsSport?) { "SPORT BIKE" } else { "DIRT BIKE" })
        Detail := if (IsSport?):
            Tr(L, "Más rápida y con salto propio. Prestada para esta carrera.", "Faster, with its own jump. On loan for this race.")
        else:
            Tr(L, "Para tierra, nieve y saltos. La mejor para empezar.", "For dirt, snow and jumps. The best one to start.")
        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{
                    Widget := texture_block{
                        DefaultImage := Textures.T_AlpineRidgeLogo,
                        DefaultDesiredSize := vector2{X := 500.0, Y := 211.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Left
                },
                stack_box_slot{Widget := Bar, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 4.0, Bottom := 22.0}},
                stack_box_slot{Widget := MakeLeftText(Tr(L, "ELIGE TU MOTO", "CHOOSE YOUR BIKE"), 18.0, MakeColorFromSRGB(0.38, 0.94, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 8.0}},
                stack_box_slot{
                    Widget := stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := array{
                            stack_box_slot{Widget := DirtBtn, Padding := margin{Right := 12.0}},
                            stack_box_slot{Widget := SportBtn}
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 18.0}
                },
                stack_box_slot{Widget := MakeLeftText(BikeName, 60.0, MakeColorFromSRGB(1.0, 1.0, 1.0)), HorizontalAlignment := horizontal_alignment.Left},
                stack_box_slot{Widget := MakeLeftText(Detail, 17.0, MakeColorFromSRGB(0.90, 0.96, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 16.0}},
                MakeWelcomeStatRow(Tr(L, "VELOCIDAD", "SPEED"), if (IsSport?) { 5 } else { 3 }),
                MakeWelcomeStatRow(Tr(L, "TIERRA Y NIEVE", "DIRT & SNOW"), if (IsSport?) { 3 } else { 5 }),
                MakeWelcomeStatRow(Tr(L, "FÁCIL DE LLEVAR", "EASY TO RIDE"), if (IsSport?) { 3 } else { 5 }),
                stack_box_slot{Widget := PlayBtn, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 14.0}}
            }
        }

    # One vertical band of the background, from X0 to X1 (0..1 of the screen width).
    MakeScrimBand<private>(X0:float, X1:float, Opacity:float):canvas_slot =
        BandOpacity := if (Safe := scrim_opacity[Opacity]) { Safe } else { 0.0 }
        canvas_slot{
            Anchors := anchors{Minimum := vector2{X := X0, Y := 0.0}, Maximum := vector2{X := X1, Y := 1.0}},
            Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0},
            ZOrder := 1,
            Widget := color_block{DefaultColor := MakeColorFromSRGB(0.01, 0.03, 0.08), DefaultOpacity := BandOpacity}
        }

    # Menus: the whole screen is dark and the scenery is faintly visible. Welcome screen: only the side of the texts,
    # fading out in bands towards the bike.
    MakeScrimSlots<private>(IsWelcome:logic):[]canvas_slot =
        if (IsWelcome?):
            # 48 thin bands, each 1.5 % lighter than the one before: the steps cannot be told apart.
            Fade := for (Step := 0..47):
                MakeScrimBand(0.26 + Step * 0.006, 0.266 + Step * 0.006, 0.72 - Step * 0.015)
            array{MakeScrimBand(0.0, 0.26, 0.735)} + Fade
        else:
            array{MakeScrimBand(0.0, 1.0, 0.80)}

    MakeHelpLine<private>(Head:message, Body:message):stack_box_slot =
        stack_box_slot{
            Widget := stack_box{
                Orientation := orientation.Vertical,
                Slots := array{
                    stack_box_slot{Widget := MakeLeftText(Head, 15.5, MakeColorFromSRGB(1.0, 0.86, 0.28)), HorizontalAlignment := horizontal_alignment.Left},
                    stack_box_slot{Widget := MakeLeftText(Body, 14.0, MakeColorFromSRGB(0.88, 0.95, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 2.0}}
                }
            },
            HorizontalAlignment := horizontal_alignment.Left,
            Padding := margin{Bottom := 12.0}
        }

    BuildHelpPanel<private>():widget =
        L := CachedLang
        HelpPlayBtn := MakeButton(Tr(L, "▶  JUGAR", "▶  PLAY"), true, 0, 0)
        set PendingFocusWidget = option{HelpPlayBtn}
        Inner := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := MakeLeftText(Tr(L, "CÓMO SE JUEGA", "HOW TO PLAY"), 28.0, MakeColorFromSRGB(1.0, 1.0, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 14.0}},
                MakeHelpLine(
                    Tr(L, "OBJETIVO", "GOAL"),
                    Tr(L, "Cruza los arcos de control y llega a la META lo antes posible.", "Ride through the checkpoint arches and reach the FINISH as fast as you can.")
                ),
                MakeHelpLine(
                    Tr(L, "NITRO", "NITRO"),
                    Tr(L, "PC: [Q]  ·  Xbox: [B]  ·  PS: [○]. Se recarga con el tiempo, en arcos y al aterrizar trucos.", "PC: [Q]  ·  Xbox: [B]  ·  PS: [○]. Recharges over time, through gates and by landing tricks.")
                ),
                MakeHelpLine(
                    Tr(L, "TRUCOS", "TRICKS"),
                    Tr(L, "En el aire pulsa [Click Der] (PC) o [L2 / LT] (Mando) para encadenar combos. Aterriza limpio.", "In the air press [Right Click] (PC) or [L2 / LT] (Gamepad) to chain tricks. Land cleanly.")
                ),
                MakeHelpLine(
                    Tr(L, "MEDALLAS Y COPAS", "MEDALS & CUPS"),
                    Tr(L, "Gana Bronce, Plata, Oro o Platino. Supera etapas o usa monedas para desbloquear nuevas Copas.", "Earn Bronze, Silver, Gold or Platinum. Clear stages or spend coins to unlock new Cups.")
                ),
                MakeHelpLine(
                    Tr(L, "MONEDAS, GARAJE Y DISCO", "COINS, GARAGE & ALBUM"),
                    Tr(L, "Ganas monedas en checkpoints, trucos y medallas. Mejora tu moto y desbloquea nuevas canciones.", "Earn coins at checkpoints, with tricks and medals. Upgrade your bike and unlock new songs.")
                ),
                MakeHelpLine(
                    Tr(L, "MENÚ EN CARRERA", "IN-RACE MENU"),
                    Tr(L, "PC: [B]  ·  Mando: [↓] para abrir modos, copas, garaje, pilotos y reiniciar.", "PC: [B]  ·  Gamepad: [↓] to open modes, cups, garage, riders and restart.")
                ),
                stack_box_slot{
                    Widget := stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := array{
                            stack_box_slot{Widget := HelpPlayBtn, Padding := margin{Right := 12.0}},
                            stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Top := 6.0}
                }
            }
        }
        MakeFramedCard(Inner, MakeColorFromSRGB(0.18, 0.78, 0.98), MakeColorFromSRGB(0.04, 0.08, 0.15), 22.0)

    # View 2: Illustrated Game Modes Gallery (9 cards with full-bleed 16:9 posters + bottom title scrim).
    BuildGalleryPanel<private>():widget =
        L := CachedLang
        Idx := GalleryIdx
        CardCol := GetGalleryCardColor(Idx)
        PosterSize := vector2{X := 640.0, Y := 310.0}

        TitleBand := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{DefaultColor := MakeColorFromSRGB(0.02, 0.04, 0.09), DefaultOpacity := 0.78},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := MakeLeftText(GetGalleryCardName(L, Idx), 28.0, MakeColorFromSRGB(1.0, 1.0, 1.0)),
                                HorizontalAlignment := horizontal_alignment.Left
                            },
                            stack_box_slot{
                                Widget := MakeLeftText(GetGalleryCardTags(L, Idx), 12.5, MakeColorFromSRGB(1.0, 0.86, 0.24)),
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 2.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Left := 18.0, Right := 18.0, Top := 9.0, Bottom := 10.0}
                }
            }
        }

        CounterBadge := MakeBadgePill(
            Raw("{Idx + 1} / {GalleryCardCount}"),
            CardCol,
            MakeColorFromSRGB(0.04, 0.08, 0.16),
            MakeColorFromSRGB(0.96, 0.99, 1.0)
        )

        Poster := overlay{
            Slots := array{
                overlay_slot{
                    Widget := MakeModePosterWidget(Idx, PosterSize),
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := CounterBadge,
                    HorizontalAlignment := horizontal_alignment.Right,
                    VerticalAlignment := vertical_alignment.Top,
                    Padding := margin{Top := 12.0, Right := 14.0}
                },
                overlay_slot{
                    Widget := TitleBand,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Bottom
                }
            }
        }

        PosterFrame := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{DefaultColor := CardCol, DefaultOpacity := 0.90},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := Poster,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 2.0, Top := 2.0, Right := 2.0, Bottom := 2.0}
                }
            }
        }

        var Dots:[]stack_box_slot = array{}
        for (D := 0..GalleryCardCount - 1):
            DotCol := if (D = Idx) { MakeColorFromSRGB(1.0, 0.84, 0.18) } else { MakeColorFromSRGB(0.32, 0.42, 0.54) }
            DotW := if (D = Idx) { 28.0 } else { 10.0 }
            set Dots += array{stack_box_slot{Widget := MakeBlock(DotCol, DotW, 8.0), Padding := margin{Right := 6.0}}}

        PlayModeBtn := MakeButton(Tr(L, "▶  JUGAR ESTE MODO", "▶  PLAY THIS MODE"), true, 6, 0)
        set PendingFocusWidget = option{PlayModeBtn}

        HeaderRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := MakeLeftText(Tr(L, "MODOS DE JUEGO", "GAME MODES"), 16.0, MakeColorFromSRGB(0.38, 0.94, 1.0)),
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center,
                    Distribution := option{1.0}
                },
                stack_box_slot{
                    Widget := MakeText(F_ActiveCup(CachedActivePackLabel), 13.0, MakeColorFromSRGB(1.0, 0.86, 0.28)),
                    HorizontalAlignment := horizontal_alignment.Right,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        Inner := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := HeaderRow, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 10.0}},
                stack_box_slot{
                    Widget := PosterFrame,
                    HorizontalAlignment := horizontal_alignment.Left
                },
                stack_box_slot{Widget := stack_box{Orientation := orientation.Horizontal, Slots := Dots}, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Top := 12.0, Bottom := 10.0}},
                stack_box_slot{Widget := MakeLeftText(GetGalleryCardDesc(L, Idx), 15.5, MakeColorFromSRGB(0.90, 0.96, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 14.0}},
                stack_box_slot{
                    Widget := stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := MakeStepSlots(5) + array{
                            stack_box_slot{Widget := PlayModeBtn, Padding := margin{Right := 12.0}},
                            stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Left
                }
            }
        }
        MakeFramedCard(Inner, CardCol, MakeColorFromSRGB(0.04, 0.08, 0.15), 20.0)

    # View 3: Illustrated Cups & Freestyle Gallery (4 Cups + Freestyle Shuffle) with locked states & dual unlocks!
    BuildCupsGalleryPanel<private>():widget =
        L := CachedLang
        Idx := CupsIdx
        IsFreestyle := if (Idx >= 4) { true } else { false }
        IsUnlocked := if (IsFreestyle?) { true } else { IsTrackPackUnlocked(CachedProfile, Idx) }
        IsActiveCup := if (IsFreestyle?):
            CachedIsShuffle
        else if (CachedIsShuffle = false and CachedActivePackIdx = Idx):
            true
        else:
            false

        CardCol := GetCupsCardColor(Idx)
        PosterSize := vector2{X := 640.0, Y := 310.0}

        CupName := if (IsFreestyle?):
            Tr(L, "CIRCUITO LIBRE (ALEATORIO)", "FREESTYLE SHUFFLE")
        else:
            GetTrackPackName(Idx)

        CupDesc := if (IsFreestyle?):
            Tr(L,
                "Genera un trazado completamente nuevo cada vez que juegas.\nNuevas curvas, rampas y retos en los 9 modos de juego, siempre gratis.",
                "Generates a brand-new layout every time you play.\nFresh turns, ramps and obstacles across all 9 modes, always free.")
        else:
            GetTrackPackDesc(Idx)

        CupSubTag := if (IsFreestyle?):
            Tr(L, "TRAZADOS INFINITOS  ·  GRATIS  ·  TODOS LOS MODOS", "ENDLESS LAYOUTS  ·  FREE  ·  ALL 9 MODES")
        else if (IsUnlocked?):
            Tr(L, "TRANSFORMA LOS CIRCUITOS DE LOS 9 MODOS DE JUEGO", "TRANSFORMS TRACK LAYOUTS ACROSS ALL 9 GAME MODES")
        else:
            GetTrackPackUnlockHint(Idx,CachedProfile.TotalStagesCleared)

        CounterBadge := MakeBadgePill(
            Raw("{Idx + 1} / {CupsCardCount}"),
            CardCol,
            MakeColorFromSRGB(0.04, 0.08, 0.16),
            MakeColorFromSRGB(0.96, 0.99, 1.0)
        )

        StatusBadge := if (IsActiveCup?):
            MakeBadgePill(
                Tr(L, "●  ACTIVA", "●  ACTIVE"),
                MakeColorFromSRGB(1.0, 0.84, 0.18),
                MakeColorFromSRGB(0.18, 0.14, 0.03),
                MakeColorFromSRGB(1.0, 0.90, 0.34)
            )
        else if (IsFreestyle?):
            MakeBadgePill(
                Tr(L, "✦  GRATIS", "✦  FREE"),
                MakeColorFromSRGB(1.0, 0.84, 0.18),
                MakeColorFromSRGB(0.14, 0.11, 0.03),
                MakeColorFromSRGB(1.0, 0.90, 0.36)
            )
        else if (IsUnlocked?):
            MakeBadgePill(
                Tr(L, "DESBLOQUEADA", "UNLOCKED"),
                MakeColorFromSRGB(0.24, 0.88, 0.56),
                MakeColorFromSRGB(0.04, 0.18, 0.11),
                MakeColorFromSRGB(0.68, 1.0, 0.82)
            )
        else:
            MakeBadgePill(
                Tr(L, "BLOQUEADA", "LOCKED"),
                MakeColorFromSRGB(0.96, 0.44, 0.24),
                MakeColorFromSRGB(0.22, 0.06, 0.05),
                MakeColorFromSRGB(1.0, 0.78, 0.66)
            )

        TitleBand := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{DefaultColor := MakeColorFromSRGB(0.02, 0.04, 0.09), DefaultOpacity := 0.80},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := stack_box{
                        Orientation := orientation.Vertical,
                        Slots := array{
                            stack_box_slot{
                                Widget := MakeLeftText(CupName, 26.0, if (IsUnlocked?) { MakeColorFromSRGB(1.0, 1.0, 1.0) } else { MakeColorFromSRGB(0.76, 0.84, 0.92) }),
                                HorizontalAlignment := horizontal_alignment.Left
                            },
                            stack_box_slot{
                                Widget := MakeLeftText(CupSubTag, 12.5, if (IsUnlocked?) { MakeColorFromSRGB(1.0, 0.86, 0.28) } else { MakeColorFromSRGB(1.0, 0.74, 0.34) }),
                                HorizontalAlignment := horizontal_alignment.Left,
                                Padding := margin{Top := 2.0}
                            }
                        }
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Left := 18.0, Right := 18.0, Top := 9.0, Bottom := 10.0}
                }
            }
        }

        var PosterSlots:[]overlay_slot = array{
            overlay_slot{
                Widget := MakeCupPosterWidget(Idx, PosterSize),
                HorizontalAlignment := horizontal_alignment.Fill,
                VerticalAlignment := vertical_alignment.Fill
            }
        }

        if (IsUnlocked = false):
            # Classic racing-game locked look: dimmed artwork + centered lock card showing both unlock paths.
            Cost := GetTrackPackCost(Idx)
            ReqStages := GetTrackPackUnlockStages(Idx)
            LockCardInner := stack_box{
                Orientation := orientation.Vertical,
                Slots := array{
                    stack_box_slot{
                        Widget := MakeText(Tr(L, "COPA BLOQUEADA", "CUP LOCKED"), 20.0, MakeColorFromSRGB(1.0, 0.88, 0.36)),
                        HorizontalAlignment := horizontal_alignment.Center
                    },
                    stack_box_slot{
                        Widget := MakeText(
                            F_UnlockPath(ReqStages, CachedProfile.TotalStagesCleared, Cost),
                            13.0,
                            MakeColorFromSRGB(0.92, 0.96, 1.0)
                        ),
                        HorizontalAlignment := horizontal_alignment.Center,
                        Padding := margin{Top := 4.0}
                    }
                }
            }
            LockCenterCard := MakeFramedCard(LockCardInner, MakeColorFromSRGB(0.96, 0.48, 0.20), MakeColorFromSRGB(0.06, 0.08, 0.14), 14.0)
            set PosterSlots += array{
                overlay_slot{
                    Widget := color_block{DefaultColor := MakeColorFromSRGB(0.02, 0.03, 0.07), DefaultOpacity := 0.66},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := LockCenterCard,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Bottom := 54.0}
                }
            }

        set PosterSlots += array{
            overlay_slot{
                Widget := StatusBadge,
                HorizontalAlignment := horizontal_alignment.Left,
                VerticalAlignment := vertical_alignment.Top,
                Padding := margin{Top := 12.0, Left := 14.0}
            },
            overlay_slot{
                Widget := CounterBadge,
                HorizontalAlignment := horizontal_alignment.Right,
                VerticalAlignment := vertical_alignment.Top,
                Padding := margin{Top := 12.0, Right := 14.0}
            },
            overlay_slot{
                Widget := TitleBand,
                HorizontalAlignment := horizontal_alignment.Fill,
                VerticalAlignment := vertical_alignment.Bottom
            }
        }

        Poster := overlay{Slots := PosterSlots}
        FrameCol := if (IsUnlocked?) { CardCol } else { MakeColorFromSRGB(0.46, 0.38, 0.34) }
        PosterFrame := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{DefaultColor := FrameCol, DefaultOpacity := 0.90},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := Poster,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 2.0, Top := 2.0, Right := 2.0, Bottom := 2.0}
                }
            }
        }

        var Dots:[]stack_box_slot = array{}
        for (D := 0..CupsCardCount - 1):
            DotUnlocked := if (D >= 4) { true } else { IsTrackPackUnlocked(CachedProfile, D) }
            DotCol := if (D = Idx):
                MakeColorFromSRGB(1.0, 0.84, 0.18)
            else if (DotUnlocked?):
                MakeColorFromSRGB(0.40, 0.56, 0.70)
            else:
                MakeColorFromSRGB(0.24, 0.28, 0.36)
            DotW := if (D = Idx) { 30.0 } else { 12.0 }
            set Dots += array{stack_box_slot{Widget := MakeBlock(DotCol, DotW, 8.0), Padding := margin{Right := 8.0}}}

        var ActionSlots:[]stack_box_slot = array{}
        if (IsFreestyle?):
            ShuffleBtn := MakeButton(Tr(L, "▶  NUEVO TRAZADO Y JUGAR", "▶  NEW LAYOUT & PLAY"), true, 9, 0)
            set PendingFocusWidget = option{ShuffleBtn}
            set ActionSlots = array{
                stack_box_slot{Widget := ShuffleBtn, Padding := margin{Right := 12.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
            }
        else if (IsUnlocked = false):
            PackCost := GetTrackPackCost(Idx)
            Missing := PackCost - CachedProfile.Coins
            CanAfford := if (CachedProfile.Coins >= PackCost) { true } else { false }
            UnlockLabel := if (CanAfford?):
                F_UnlockNow(PackCost)
            else:
                F_NeedCoins(Missing)
            UnlockBtn := MakeButton(UnlockLabel, CanAfford, 8, 0)
            set PendingFocusWidget = option{UnlockBtn}
            set ActionSlots = array{
                stack_box_slot{Widget := UnlockBtn, Padding := margin{Right := 12.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
            }
        else if (IsActiveCup?):
            PlayCupBtn := MakeButton(Tr(L, "▶  JUGAR CON ESTA COPA", "▶  PLAY WITH THIS CUP"), true, 8, 1)
            set PendingFocusWidget = option{PlayCupBtn}
            set ActionSlots = array{
                stack_box_slot{Widget := PlayCupBtn, Padding := margin{Right := 12.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
            }
        else:
            EquipPlayBtn := MakeButton(Tr(L, "▶  ACTIVAR Y JUGAR", "▶  EQUIP & PLAY"), true, 8, 1)
            set PendingFocusWidget = option{EquipPlayBtn}
            set ActionSlots = array{
                stack_box_slot{Widget := EquipPlayBtn, Padding := margin{Right := 10.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "ACTIVAR", "EQUIP"), false, 8, 0), Padding := margin{Right := 10.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
            }

        HeaderRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := MakeLeftText(Tr(L, "COPAS Y ESCENARIOS", "CUPS & TRACK SETS"), 16.0, MakeColorFromSRGB(0.38, 0.94, 1.0)),
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center,
                    Distribution := option{1.0}
                },
                stack_box_slot{
                    Widget := MakeText(F_Active(CachedActivePackLabel), 13.0, MakeColorFromSRGB(1.0, 0.86, 0.28)),
                    HorizontalAlignment := horizontal_alignment.Right,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        Inner := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := HeaderRow, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 10.0}},
                stack_box_slot{
                    Widget := PosterFrame,
                    HorizontalAlignment := horizontal_alignment.Left
                },
                stack_box_slot{Widget := stack_box{Orientation := orientation.Horizontal, Slots := Dots}, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Top := 12.0, Bottom := 10.0}},
                stack_box_slot{Widget := MakeLeftText(CupDesc, 15.0, MakeColorFromSRGB(0.90, 0.96, 1.0)), HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 14.0}},
                stack_box_slot{
                    Widget := stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := MakeStepSlots(7) + ActionSlots
                    },
                    HorizontalAlignment := horizontal_alignment.Left
                }
            }
        }
        MakeFramedCard(Inner, FrameCol, MakeColorFromSRGB(0.04, 0.08, 0.15), 20.0)

    # View 4: Illustrated Soundtrack Album Gallery (4 free tracks + 5 coin-unlockable tracks with square 512x512 covers).
    BuildMusicGalleryPanel<private>():widget =
        L := CachedLang
        Idx := MusicIdx
        IsUnlocked := IsMusicTrackUnlocked(CachedMusicPref, Idx)
        IsActiveTrack := if (CachedMusicPref.SelectedTrackIdx = Idx) { true } else { false }
        IsPlayingNow := if (IsActiveTrack? and MusicOn?) { true } else { false }
        CardCol := GetMusicCardColor(Idx)
        UnlockedTotal := CountUnlockedMusicTracks(CachedMusicPref)

        TrackTitle := GetMusicTrackTitle(Idx)
        TrackTag := GetMusicTrackTag(Idx)
        TrackDesc := GetMusicTrackDesc(Idx)
        TrackCost := GetMusicTrackCost(Idx)

        CoverSize := vector2{X := 320.0, Y := 320.0}

        CounterBadge := MakeBadgePill(
            Raw("{Idx + 1} / {MusicTrackCount}"),
            CardCol,
            MakeColorFromSRGB(0.04, 0.08, 0.16),
            MakeColorFromSRGB(0.96, 0.99, 1.0)
        )

        StatusBadge := if (IsPlayingNow?):
            MakeBadgePill(
                Tr(L, "♪  SONANDO", "♪  PLAYING"),
                MakeColorFromSRGB(1.0, 0.84, 0.18),
                MakeColorFromSRGB(0.18, 0.14, 0.03),
                MakeColorFromSRGB(1.0, 0.92, 0.36)
            )
        else if (IsActiveTrack?):
            MakeBadgePill(
                Tr(L, "●  EQUIPADA", "●  EQUIPPED"),
                MakeColorFromSRGB(0.36, 0.86, 1.0),
                MakeColorFromSRGB(0.04, 0.14, 0.22),
                MakeColorFromSRGB(0.76, 0.96, 1.0)
            )
        else if (IsUnlocked?):
            MakeBadgePill(
                Tr(L, "DESBLOQUEADA", "UNLOCKED"),
                MakeColorFromSRGB(0.24, 0.88, 0.56),
                MakeColorFromSRGB(0.04, 0.18, 0.11),
                MakeColorFromSRGB(0.68, 1.0, 0.82)
            )
        else:
            MakeBadgePill(
                F_Coins(TrackCost),
                MakeColorFromSRGB(0.96, 0.44, 0.24),
                MakeColorFromSRGB(0.22, 0.06, 0.05),
                MakeColorFromSRGB(1.0, 0.78, 0.66)
            )

        var CoverSlots:[]overlay_slot = array{
            overlay_slot{
                Widget := MakeMusicPosterWidget(Idx, CoverSize),
                HorizontalAlignment := horizontal_alignment.Fill,
                VerticalAlignment := vertical_alignment.Fill
            }
        }

        if (IsUnlocked = false):
            LockInner := stack_box{
                Orientation := orientation.Vertical,
                Slots := array{
                    stack_box_slot{
                        Widget := MakeText(Tr(L, "BLOQUEADA", "LOCKED"), 18.0, MakeColorFromSRGB(1.0, 0.88, 0.36)),
                        HorizontalAlignment := horizontal_alignment.Center
                    },
                    stack_box_slot{
                        Widget := MakeText(
                            F_Coins(TrackCost),
                            14.0,
                            MakeColorFromSRGB(0.94, 0.98, 1.0)
                        ),
                        HorizontalAlignment := horizontal_alignment.Center,
                        Padding := margin{Top := 3.0}
                    }
                }
            }
            LockCard := MakeFramedCard(LockInner, MakeColorFromSRGB(0.96, 0.48, 0.20), MakeColorFromSRGB(0.06, 0.08, 0.14), 12.0)
            set CoverSlots += array{
                overlay_slot{
                    Widget := color_block{DefaultColor := MakeColorFromSRGB(0.02, 0.03, 0.07), DefaultOpacity := 0.68},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := LockCard,
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center
                }
            }

        set CoverSlots += array{
            overlay_slot{
                Widget := StatusBadge,
                HorizontalAlignment := horizontal_alignment.Left,
                VerticalAlignment := vertical_alignment.Top,
                Padding := margin{Top := 10.0, Left := 10.0}
            },
            overlay_slot{
                Widget := CounterBadge,
                HorizontalAlignment := horizontal_alignment.Right,
                VerticalAlignment := vertical_alignment.Top,
                Padding := margin{Top := 10.0, Right := 10.0}
            }
        }

        CoverOverlay := overlay{Slots := CoverSlots}
        FrameCol := if (IsUnlocked?) { CardCol } else { MakeColorFromSRGB(0.46, 0.38, 0.34) }
        CoverFrame := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{DefaultColor := FrameCol, DefaultOpacity := 0.92},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := CoverOverlay,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 2.5, Top := 2.5, Right := 2.5, Bottom := 2.5}
                }
            }
        }

        InfoCol := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{
                    Widget := MakeLeftText(
                        F_SongOf(Idx + 1, MusicTrackCount),
                        12.5,
                        MakeColorFromSRGB(0.58, 0.92, 1.0)
                    ),
                    HorizontalAlignment := horizontal_alignment.Left
                },
                stack_box_slot{
                    Widget := MakeLeftText(Raw(TrackTitle), 26.0, if (IsUnlocked?) { MakeColorFromSRGB(1.0, 1.0, 1.0) } else { MakeColorFromSRGB(0.76, 0.84, 0.92) }),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Top := 4.0}
                },
                stack_box_slot{
                    Widget := MakeLeftText(TrackTag, 12.5, MakeColorFromSRGB(1.0, 0.86, 0.28)),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Top := 4.0, Bottom := 12.0}
                },
                stack_box_slot{
                    Widget := MakeBlock(FrameCol, 280.0, 2.0),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 12.0}
                },
                stack_box_slot{
                    Widget := MakeLeftText(TrackDesc, 14.5, MakeColorFromSRGB(0.90, 0.96, 1.0)),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 14.0}
                },
                stack_box_slot{
                    Widget := MakeLeftText(
                        Tr(L, "Suena en bucle en el menú y en carrera.\nSe guarda automáticamente en tu perfil.", "Loops in both the menu and during races.\nSaved automatically to your profile."),
                        12.5,
                        MakeColorFromSRGB(0.64, 0.80, 0.94)
                    ),
                    HorizontalAlignment := horizontal_alignment.Left
                }
            }
        }

        ShowcaseRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{Widget := CoverFrame, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 18.0}},
                stack_box_slot{Widget := InfoCol, VerticalAlignment := vertical_alignment.Center}
            }
        }

        var Dots:[]stack_box_slot = array{}
        for (D := 0..MusicTrackCount - 1):
            DotUnlocked := IsMusicTrackUnlocked(CachedMusicPref, D)
            DotCol := if (D = Idx):
                MakeColorFromSRGB(1.0, 0.84, 0.18)
            else if (D = CachedMusicPref.SelectedTrackIdx):
                MakeColorFromSRGB(0.32, 0.90, 0.64)
            else if (DotUnlocked?):
                MakeColorFromSRGB(0.40, 0.56, 0.70)
            else:
                MakeColorFromSRGB(0.24, 0.28, 0.36)
            DotW := if (D = Idx) { 28.0 } else { 10.0 }
            set Dots += array{stack_box_slot{Widget := MakeBlock(DotCol, DotW, 8.0), Padding := margin{Right := 6.0}}}

        var ActionSlots:[]stack_box_slot = array{}
        if (IsUnlocked = false):
            Missing := TrackCost - CachedProfile.Coins
            CanAfford := if (CachedProfile.Coins >= TrackCost) { true } else { false }
            BuyLabel := if (CanAfford?):
                F_UnlockPlay(TrackCost)
            else:
                F_NeedCoins(Missing)
            BuyBtn := MakeButton(BuyLabel, CanAfford, 13, 0)
            set PendingFocusWidget = option{BuyBtn}
            set ActionSlots = array{
                stack_box_slot{Widget := BuyBtn, Padding := margin{Right := 12.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
            }
        else if (IsPlayingNow?):
            ReplayBtn := MakeButton(Tr(L, "♪  SONANDO (REINICIAR)", "♪  PLAYING (RESTART)"), false, 13, 0)
            set PendingFocusWidget = option{ReplayBtn}
            set ActionSlots = array{
                stack_box_slot{Widget := ReplayBtn, Padding := margin{Right := 12.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
            }
        else:
            PlayTrackBtn := MakeButton(Tr(L, "▶  REPRODUCIR Y EQUIPAR", "▶  PLAY & EQUIP"), true, 13, 0)
            set PendingFocusWidget = option{PlayTrackBtn}
            set ActionSlots = array{
                stack_box_slot{Widget := PlayTrackBtn, Padding := margin{Right := 12.0}},
                stack_box_slot{Widget := MakeButton(Tr(L, "VOLVER", "BACK"), false, 3, 0)}
            }

        ActiveTrackName := GetMusicTrackTitle(CachedMusicPref.SelectedTrackIdx)
        HeaderRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := MakeLeftText(F_SoundtrackCount(UnlockedTotal, MusicTrackCount), 16.0, MakeColorFromSRGB(0.38, 0.94, 1.0)),
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center,
                    Distribution := option{1.0}
                },
                stack_box_slot{
                    Widget := MakeText(F_Active(Raw(ActiveTrackName)), 13.0, MakeColorFromSRGB(1.0, 0.86, 0.28)),
                    HorizontalAlignment := horizontal_alignment.Right,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        Inner := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := HeaderRow, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 12.0}},
                stack_box_slot{Widget := ShowcaseRow, HorizontalAlignment := horizontal_alignment.Left},
                stack_box_slot{Widget := stack_box{Orientation := orientation.Horizontal, Slots := Dots}, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Top := 14.0, Bottom := 12.0}},
                stack_box_slot{
                    Widget := stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := MakeStepSlots(12) + ActionSlots
                    },
                    HorizontalAlignment := horizontal_alignment.Left
                }
            }
        }
        MakeFramedCard(Inner, FrameCol, MakeColorFromSRGB(0.04, 0.08, 0.15), 20.0)

    # View 5: Discover-compliant Credits panel (no external URLs or store links per Fortnite Rules 1.2 & 1.12).
    BuildCreditsPanel<private>():widget =
        L := CachedLang
        BackBtn := MakeButton(Tr(L, "VOLVER", "BACK"), true, 3, 0)
        set PendingFocusWidget = option{BackBtn}
        Inner := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{
                    Widget := MakeLeftText(Tr(L, "CRÉDITOS", "CREDITS"), 28.0, MakeColorFromSRGB(1.0, 1.0, 1.0)),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 4.0}
                },
                stack_box_slot{
                    Widget := MakeLeftText(Raw("DBV ALPINE RIDGE MX  ·  v{GameVersion}"), 14.0, MakeColorFromSRGB(0.38, 0.94, 1.0)),
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 16.0}
                },
                MakeHelpLine(
                    Tr(L, "AUTORES", "AUTHORS"),
                    Raw("David Bueno Vallejo & David Bueno Carmona")
                ),
                MakeHelpLine(
                    Tr(L, "HERRAMIENTA DE CREACIÓN", "CREATED WITH"),
                    Tr(L, "Creado con DBV Unreal AI (asistente de desarrollo para UEFN y Verse).", "Created with DBV Unreal AI (UEFN and Verse development assistant).")
                ),
                MakeHelpLine(
                    Tr(L, "BANDA SONORA", "SOUNDTRACK"),
                    Tr(L, "Álbum original de 8 pistas generado con Gemini.\nPista clásica ambiental «Elec Altitude» incluida de Fortnite Creative.", "Original 8-track album generated with Gemini.\nClassic ambient track «Elec Altitude» included from Fortnite Creative.")
                ),
                MakeHelpLine(
                    Raw("BETA TESTERS"),
                    Raw("Eduardo López Pérez  ·  Iván Ayala Giráldez\nDavid Bueno Carmona  ·  Pablo Bueno Carmona")
                ),
                MakeHelpLine(
                    Tr(L, "AGRADECIMIENTOS", "SPECIAL THANKS"),
                    Tr(L, "Gracias por correr en las montañas alpinas y probar todos los modos.", "Thank you for riding the alpine peaks and playing every game mode.")
                ),
                stack_box_slot{
                    Widget := BackBtn,
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Top := 8.0}
                }
            }
        }
        MakeFramedCard(Inner, MakeColorFromSRGB(1.0, 0.84, 0.18), MakeColorFromSRGB(0.04, 0.08, 0.15), 24.0)
