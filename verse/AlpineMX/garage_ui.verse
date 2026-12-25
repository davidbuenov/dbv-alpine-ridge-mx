# =============================================================================
# UEFNBootcampVerseProject — Interactive Mode Selector, Garage, Riders & Records
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

# Localized message builders for Mode Selector, Garage UI & Dual Leaderboards.
GarageMsg<localizes>(Text:string):message = "{Text}"
BoardTimeRowMsg<localizes>(Rank:int, RiderAgent:agent, TimeStr:string, MedalStr:string, BikeStr:string):message =
    "#{Rank}  {RiderAgent}  ·  {TimeStr} [{MedalStr}] ({BikeStr})"
BoardStuntRowMsg<localizes>(Rank:int, RiderAgent:agent, ScorePts:int, RiderStr:string):message =
    "#{Rank}  {RiderAgent}  ·  {ScorePts} PTS ({RiderStr})"

# Decoupled callback contract between the interactive Mode/Garage UI and race_manager_component.
garage_ui_delegate<public> := interface:
    HandleGarageTabSwitch<public>(Player:player, NewTabIdx:int, BoardLevel:int):void
    HandleGarageUpgrade<public>(Player:player, StatKind:int):void
    HandleGarageBikeAction<public>(Player:player, BikeKind:int):void
    HandleGarageRiderPick<public>(Player:player, RiderIdx:int):void
    HandleGarageUniformToggle<public>(Player:player):void
    HandleModeSelectArcadeMix<public>(Player:player):void
    HandleModeSelectArchetype<public>(Player:player, ArchIdx:int):void
    HandleQuickRespawnCheckpoint<public>(Player:player):void
    HandleQuickRestartStage<public>(Player:player):void
    HandleGarageClose<public>(Player:player):void
    HandleGarageGoHome<public>(Player:player):void
    HandleGarageSelectPack<public>(Player:player, PackIdx:int):void
    HandleGarageShuffleTracks<public>(Player:player):void
    HandleGarageToggleMusic<public>(Player:player):void
    HandleGarageToggleSfx<public>(Player:player):void
    HandleGarageCycleHud<public>(Player:player):void

# Small helper binding a button click to a parameterized callback cleanly in Verse.
garage_button_binder := class:
    TargetPlayer:player
    Delegate:garage_ui_delegate
    ActionKind:int
    ParamA:int
    ParamB:int
    Modal:player_garage_modal

    OnButtonClicked(Msg:widget_message):void =
        Modal.RememberFocus(ActionKind, ParamA, ParamB)
        if (ActionKind = 0):
            Delegate.HandleGarageTabSwitch(TargetPlayer, ParamA, ParamB)
        else if (ActionKind = 1):
            Delegate.HandleGarageUpgrade(TargetPlayer, ParamA)
        else if (ActionKind = 2):
            Delegate.HandleGarageBikeAction(TargetPlayer, ParamA)
        else if (ActionKind = 3):
            Delegate.HandleGarageRiderPick(TargetPlayer, ParamA)
        else if (ActionKind = 4):
            Delegate.HandleGarageUniformToggle(TargetPlayer)
        else if (ActionKind = 5):
            Delegate.HandleModeSelectArcadeMix(TargetPlayer)
        else if (ActionKind = 6):
            Delegate.HandleModeSelectArchetype(TargetPlayer, ParamA)
        else if (ActionKind = 7):
            Delegate.HandleQuickRespawnCheckpoint(TargetPlayer)
        else if (ActionKind = 8):
            Delegate.HandleQuickRestartStage(TargetPlayer)
        else if (ActionKind = 10):
            Delegate.HandleGarageGoHome(TargetPlayer)
        else if (ActionKind = 11):
            Delegate.HandleGarageSelectPack(TargetPlayer, ParamA)
        else if (ActionKind = 12):
            Delegate.HandleGarageShuffleTracks(TargetPlayer)
        else if (ActionKind = 13):
            Delegate.HandleGarageToggleMusic(TargetPlayer)
        else if (ActionKind = 14):
            Delegate.HandleGarageToggleSfx(TargetPlayer)
        else if (ActionKind = 15):
            Delegate.HandleGarageCycleHud(TargetPlayer)
        else:
            Delegate.HandleGarageClose(TargetPlayer)

# One menu button plus its place in the menu (row, and horizontal centre from 0 to 1).
# It uses the basic `button` because it is the only one with HighlightEvent (it tells when it gets the focus).
garage_nav_button := class:
    RootButton:button
    Bg:color_block
    Label:text_block
    IdleBg:color
    IdleText:color
    NavRow:int
    NavX:float
    Modal:player_garage_modal

    OnHighlight(Msg:widget_message):void =
        Bg.SetColor(MakeColorFromSRGB(1.0, 1.0, 1.0))
        Label.SetTextColor(MakeColorFromSRGB(0.03, 0.06, 0.12))
        Modal.HandleNavHighlight(Self)

    OnUnhighlight(Msg:widget_message):void =
        Bg.SetColor(IdleBg)
        Label.SetTextColor(IdleText)

# Clean AAA-style tabbed modal ("Alpine Dark Glass"):
#   - Fixed 920 px inner width so switching tabs never jumps the frame.
#   - Strict button hierarchy: ONE yellow primary CTA ("BACK TO THE RACE"), uniform blue buttons everywhere else.
#   - Active tabs highlighted with a 3 px luminous underline instead of oversized loud pills.
#   - Cards feature 1 px borders, 4 px category color accent strips, Fill x Fill symmetric grids, and left-aligned copy.
player_garage_modal<public> := class:
    OwnerPlayer<public>:player
    Delegate<public>:garage_ui_delegate
    var ActiveCanvas<private>:?canvas = false
    var ActiveCard<private>:?widget = false
    var PendingFocusWidget<private>:?widget = false
    var NextFocusUpgradeIdx<public>:int = -1
    # Button (action, param) that keeps the focus after the next rebuild; -1 = the active tab.
    # 20 / 21 = next / previous level in RECORDS (their level number changes on every press).
    var FocusKind<private>:int = -1
    var FocusParam<private>:int = 0
    # Buttons of the card on screen and the last one that had the focus.
    var NavItems<private>:[]garage_nav_button = array{}
    var LastNav<private>:?garage_nav_button = false
    var CurrentTab<public>:int = 3
    var ViewingLevel<public>:int = 1
    var IsOpen<public>:logic = false
    # 0 = ES, 1 = EN (set by race_manager_component from AlpineLanguagePrefs before every open).
    var Lang<public>:int = 0
    var MusicOn<public>:logic = true
    var SfxOn<public>:logic = true
    var MusicLevel<public>:int = 2
    var SfxLevel<public>:int = 2
    # 0 = Minimal, 1 = Normal, 2 = Full.
    var HudMode<public>:int = 1
    # Cup and mode of the records shown in RECORDS (see MakeRecordKeyBase), and their on-screen name.
    var RecordKeyBase<public>:int = MinRecordKey
    var RecordScopeLabel<public>:string = "ARCADE MIX"

    # Opens or refreshes the modal with the latest profile, game mode & dual leaderboard snapshot.
    # Keeps a single root canvas alive while open so ui_input_mode.All never drops 1->0->1
    # (preventing screen flicker and mouse-cursor re-centering on clicks/upgrades) and explicitly
    # hands gamepad focus to the active button via PlayerUI.SetFocus.
    OpenOrRefresh<public>(
        Profile:alpine_player_profile,
        TabIdx:int,
        BoardLevel:int,
        TimeEntries:[]level_leaderboard_entry,
        StuntEntries:[]level_leaderboard_entry,
        IsMultiplayer:logic,
        IsArchetypeLocked:logic,
        ActiveArchetypeIdx:int,
        ActivePackIdx:int,
        IsShuffleMode:logic,
        ActivePackLabel:string
    ):void =
        SafeTab := if (TabIdx < 0) { 0 } else if (TabIdx > 4) { 4 } else { TabIdx }
        SafeLv := if (BoardLevel < 1) { 1 } else { BoardLevel }
        set CurrentTab = SafeTab
        set ViewingLevel = SafeLv

        if (PlayerUI := GetPlayerUI[OwnerPlayer]):
            set PendingFocusWidget = false
            set NavItems = array{}
            set LastNav = false
            NewCard := BuildModalCard(
                Profile,
                SafeTab,
                SafeLv,
                TimeEntries,
                StuntEntries,
                IsMultiplayer,
                IsArchetypeLocked,
                ActiveArchetypeIdx,
                ActivePackIdx,
                IsShuffleMode,
                ActivePackLabel
            )
            set NextFocusUpgradeIdx = -1
            CardSlot := canvas_slot{
                Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}},
                Offsets := margin{Left := 0.0, Top := 0.0},
                Alignment := vector2{X := 0.5, Y := 0.5},
                SizeToContent := true,
                ZOrder := 50,
                Widget := NewCard
            }

            if (RootCanvas := ActiveCanvas?):
                RootCanvas.AddWidget(CardSlot)
                if (OldCard := ActiveCard?):
                    RootCanvas.RemoveWidget(OldCard)
                set ActiveCard = option{NewCard}
                set IsOpen = true
            else:
                NewCanvas := canvas{
                    Slots := array{
                        canvas_slot{
                            Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}},
                            Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0},
                            ZOrder := 49,
                            Widget := color_block{
                                DefaultColor := MakeColorFromSRGB(0.01, 0.02, 0.05),
                                DefaultOpacity := 0.84
                            }
                        },
                        CardSlot
                    }
                }
                PlayerUI.AddWidget(NewCanvas, player_ui_slot{ZOrder := 50, InputMode := ui_input_mode.All})
                set ActiveCanvas = option{NewCanvas}
                set ActiveCard = option{NewCard}
                set IsOpen = true

            if (FocusW := PendingFocusWidget?):
                PlayerUI.SetFocus(FocusW)
            set FocusKind = -1

    RememberFocus<public>(ActionKind:int, ParamA:int, ParamB:int):void =
        set FocusParam = ParamA
        if (ActionKind <> 0):
            set FocusKind = ActionKind
        else if (ParamA = CurrentTab and ParamB > ViewingLevel):
            set FocusKind = 20
        else if (ParamA = CurrentTab and ParamB < ViewingLevel):
            set FocusKind = 21
        else:
            set FocusKind = -1

    # Removes the interactive modal cleanly and restores normal driving input.
    Close<public>():void =
        if (OldCanvas := ActiveCanvas?):
            if (PlayerUI := GetPlayerUI[OwnerPlayer]):
                PlayerUI.RemoveWidget(OldCanvas)
        set ActiveCanvas = false
        set ActiveCard = false
        set PendingFocusWidget = false
        set NextFocusUpgradeIdx = -1
        set FocusKind = -1
        set NavItems = array{}
        set LastNav = false
        set IsOpen = false

    # The gamepad jumps to the button whose centre is nearest, which can skip a whole row
    # (STUNT KIT -> BACK TO THE RACE over the bikes). When a row is skipped, the focus goes back to it.
    HandleNavHighlight(Item:garage_nav_button):void =
        var Accepted:garage_nav_button = Item
        if (Prev := LastNav?):
            MaybeSkipped := FindSkippedButton(Prev, Item)
            if (Skipped := MaybeSkipped?):
                set Accepted = Skipped
                if (PlayerUI := GetPlayerUI[OwnerPlayer]):
                    PlayerUI.SetFocus(Skipped.RootButton)
        set LastNav = option{Accepted}

    # Button of the first row between both that is closest to the column of Prev (left one on a tie).
    FindSkippedButton<private>(Prev:garage_nav_button, Item:garage_nav_button):?garage_nav_button =
        var Best:?garage_nav_button = false
        for (Cand : NavItems):
            IsBetween := if (Prev.NavRow < Cand.NavRow, Cand.NavRow < Item.NavRow):
                true
            else if (Item.NavRow < Cand.NavRow, Cand.NavRow < Prev.NavRow):
                true
            else:
                false
            if (IsBetween?):
                if (Current := Best?):
                    CandRows := Abs(Cand.NavRow - Prev.NavRow)
                    CurrentRows := Abs(Current.NavRow - Prev.NavRow)
                    if (CandRows < CurrentRows):
                        set Best = option{Cand}
                    else if (CandRows = CurrentRows, Abs(Cand.NavX - Prev.NavX) < Abs(Current.NavX - Prev.NavX)):
                        set Best = option{Cand}
                else:
                    set Best = option{Cand}
        Best

    # Row and column of an item inside a two-column grid.
    GridRow<private>(Idx:int):int =
        if (Row := Quotient[Idx, 2]) { Row } else { 0 }

    GridX<private>(Idx:int):float =
        if (Mod[Idx, 2] = 0) { 0.25 } else { 0.75 }

    # --- UI DESIGN SYSTEM PRIMITIVES ---

    # Uniform quiet button (identical height across all tabs, cards, and grids).
    # NavRow: 0 = tabs, 1..n = tab content from top to bottom, 100 = BACK TO THE RACE, 101 = footer shortcuts.
    # NavX: horizontal centre of the button (0 = left edge of the panel, 1 = right edge).
    MakeQuietButton<private>(Label:string, ActionKind:int, ParamA:int, ParamB:int, NavRow:int, NavX:float):button =
        Btn := MakeNavButton(
            Label, ActionKind, ParamA, ParamB, NavRow, NavX,
            MakeColorFromSRGB(0.20, 0.32, 0.48), MakeColorFromSRGB(0.97, 0.99, 1.0), 15.0, 32.0
        )
        if (ActionKind <> 0, FocusKind = ActionKind, FocusParam = ParamA):
            set PendingFocusWidget = option{Btn}
        Btn

    # Single primary CTA button (used ONLY for the bottom "BACK TO THE RACE" action).
    MakePrimaryCtaButton<private>(Label:string, ActionKind:int, ParamA:int, ParamB:int):button =
        MakeNavButton(
            Label, ActionKind, ParamA, ParamB, 100, 0.5,
            MakeColorFromSRGB(1.0, 0.92, 0.10), MakeColorFromSRGB(0.05, 0.05, 0.10), 20.0, 44.0
        )

    MakeNavButton<private>(
        Label:string,
        ActionKind:int,
        ParamA:int,
        ParamB:int,
        NavRow:int,
        NavX:float,
        BgColor:color,
        TextColor:color,
        TextSize:float,
        HeightPx:float
    ):button =
        Binder := garage_button_binder{
            TargetPlayer := OwnerPlayer,
            Delegate := Delegate,
            ActionKind := ActionKind,
            ParamA := ParamA,
            ParamB := ParamB,
            Modal := Self
        }
        BgBlock := color_block{
            DefaultColor := BgColor,
            DefaultOpacity := 1.0,
            DefaultDesiredSize := vector2{X := 40.0, Y := HeightPx}
        }
        LabelBlock := text_block{
            DefaultText := GarageMsg(Label),
            DefaultTextColor := TextColor,
            DefaultTextSize := TextSize,
            DefaultJustification := text_justification.Center
        }
        Btn := button{
            Slot := button_slot{
                Widget := overlay{
                    Slots := array{
                        overlay_slot{
                            Widget := BgBlock,
                            HorizontalAlignment := horizontal_alignment.Fill,
                            VerticalAlignment := vertical_alignment.Fill
                        },
                        overlay_slot{
                            Widget := LabelBlock,
                            HorizontalAlignment := horizontal_alignment.Center,
                            VerticalAlignment := vertical_alignment.Center,
                            Padding := margin{Left := 12.0, Right := 12.0}
                        }
                    }
                },
                HorizontalAlignment := horizontal_alignment.Fill,
                VerticalAlignment := vertical_alignment.Fill
            }
        }
        NavItem := garage_nav_button{
            RootButton := Btn,
            Bg := BgBlock,
            Label := LabelBlock,
            IdleBg := BgColor,
            IdleText := TextColor,
            NavRow := NavRow,
            NavX := NavX,
            Modal := Self
        }
        set NavItems += array{NavItem}
        Btn.OnClick().Subscribe(Binder.OnButtonClicked)
        Btn.HighlightEvent().Subscribe(NavItem.OnHighlight)
        Btn.UnhighlightEvent().Subscribe(NavItem.OnUnhighlight)
        Btn

    # Wraps a uniform tab button with a crisp 3 px luminous underline when active (zero height jumping!).
    WrapTabIndicator<private>(Btn:widget, IsActive:logic):widget =
        BarColor := if (IsActive?) { MakeColorFromSRGB(0.98, 0.82, 0.16) } else { MakeColorFromSRGB(0.18, 0.30, 0.46) }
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
                        DefaultColor := BarColor,
                        DefaultOpacity := BarOpacity,
                        DefaultDesiredSize := vector2{X := 1.0, Y := 3.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Top := 4.0}
                }
            }
        }

    # Invisible horizontal spacer enforcing consistent modal width across every tab.
    MakeWidthSpacer<private>(WidthPx:float):widget =
        color_block{
            DefaultColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultOpacity := 0.0,
            DefaultDesiredSize := vector2{X := WidthPx, Y := 1.0}
        }

    # Subtle 1 px horizontal divider separating modal zones cleanly.
    MakeDivider<private>():widget =
        color_block{
            DefaultColor := MakeColorFromSRGB(0.32, 0.72, 0.96),
            DefaultOpacity := 0.20,
            DefaultDesiredSize := vector2{X := 1.0, Y := 1.0}
        }

    # Subtle 1 px vertical divider for navigation & utility bars.
    MakeVertDivider<private>(HeightPx:float):widget =
        color_block{
            DefaultColor := MakeColorFromSRGB(0.32, 0.72, 0.96),
            DefaultOpacity := 0.24,
            DefaultDesiredSize := vector2{X := 1.0, Y := HeightPx}
        }

    # Sleek elevated card: 1 px border + dark glass fill + 4 px left category color strip.
    WrapAccentCard<private>(
        Inner:widget,
        BgColor:color,
        BorderColor:color,
        AccentColor:color,
        PadX:float,
        PadY:float
    ):widget =
        ContentRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := color_block{
                        DefaultColor := AccentColor,
                        DefaultOpacity := 0.96,
                        DefaultDesiredSize := vector2{X := 4.0, Y := 1.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Fill
                },
                stack_box_slot{
                    Widget := Inner,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Center,
                    Distribution := option{1.0},
                    Padding := margin{Left := PadX, Right := PadX, Top := PadY, Bottom := PadY}
                }
            }
        }
        overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := BorderColor,
                        DefaultOpacity := 0.85
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := BgColor,
                        DefaultOpacity := 0.97
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.0, Top := 1.0, Right := 1.0, Bottom := 1.0}
                },
                overlay_slot{
                    Widget := ContentRow,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.0, Top := 1.0, Right := 1.0, Bottom := 1.0}
                }
            }
        }

    # Card whose button fills the whole width, with its description below. Gamepad navigation is geometric
    # (Verse has no "neighbour" setting), so full-width buttons are what makes every direction reach
    # the button seen next to it.
    MakeActionCard<private>(
        Btn:widget,
        Desc:string,
        Hint:string,
        BgColor:color,
        BorderColor:color,
        AccentColor:color
    ):widget =
        var CardSlots:[]stack_box_slot = array{
            stack_box_slot{Widget := Btn, HorizontalAlignment := horizontal_alignment.Fill},
            stack_box_slot{
                Widget := text_block{
                    DefaultText := GarageMsg(Desc),
                    DefaultTextColor := MakeColorFromSRGB(0.72, 0.84, 0.95),
                    DefaultTextSize := 11.5,
                    DefaultJustification := text_justification.Left
                },
                HorizontalAlignment := horizontal_alignment.Left,
                Padding := margin{Left := 4.0, Top := 3.0}
            }
        }
        if (Hint.Length > 0):
            set CardSlots += array{
                stack_box_slot{
                    Widget := text_block{
                        DefaultText := GarageMsg(Hint),
                        DefaultTextColor := MakeColorFromSRGB(1.0, 0.84, 0.32),
                        DefaultTextSize := 11.0,
                        DefaultJustification := text_justification.Left
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Left := 4.0, Top := 2.0}
                }
            }
        WrapAccentCard(
            stack_box{Orientation := orientation.Vertical, Slots := CardSlots},
            BgColor,
            BorderColor,
            AccentColor,
            8.0,
            6.0
        )

    # Two equal halves, aligned with the two-column card grids.
    MakeHalfRow<private>(LeftWidget:widget, RightWidget:widget):widget =
        stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := LeftWidget,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Right := 10.0}
                },
                stack_box_slot{
                    Widget := RightWidget,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

    # Sleek elevated card with a 3 px top color strip (used for dual leaderboard columns and pills).
    WrapTopAccentCard<private>(
        Inner:widget,
        BgColor:color,
        BorderColor:color,
        AccentColor:color,
        PadX:float,
        PadY:float
    ):widget =
        ContentCol := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{
                    Widget := color_block{
                        DefaultColor := AccentColor,
                        DefaultOpacity := 0.95,
                        DefaultDesiredSize := vector2{X := 1.0, Y := 3.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Fill
                },
                stack_box_slot{
                    Widget := Inner,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Top,
                    Padding := margin{Left := PadX, Right := PadX, Top := PadY, Bottom := PadY}
                }
            }
        }
        overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := BorderColor,
                        DefaultOpacity := 0.85
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := BgColor,
                        DefaultOpacity := 0.97
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.0, Top := 1.0, Right := 1.0, Bottom := 1.0}
                },
                overlay_slot{
                    Widget := ContentCol,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.0, Top := 1.0, Right := 1.0, Bottom := 1.0}
                }
            }
        }

    # Cup accent color per Track Pack (Classic Alpine Blue, Vertigo Violet, Glacier Cyan, Extreme Amber/Gold).
    GetTrackPackAccentColor<private>(PackIdx:int)<computes>:color =
        if (PackIdx = 0):
            MakeColorFromSRGB(0.22, 0.72, 0.98)
        else if (PackIdx = 1):
            MakeColorFromSRGB(0.74, 0.44, 0.98)
        else if (PackIdx = 2):
            MakeColorFromSRGB(0.24, 0.92, 0.84)
        else:
            MakeColorFromSRGB(0.98, 0.56, 0.14)

    # Rider accent color per roster slot.
    GetRiderAccentColor<private>(RiderIdx:int)<computes>:color =
        if (RiderIdx = 0):
            MakeColorFromSRGB(0.32, 0.76, 1.0)
        else if (RiderIdx = 1):
            MakeColorFromSRGB(0.22, 0.86, 0.56)
        else if (RiderIdx = 2):
            MakeColorFromSRGB(0.98, 0.62, 0.14)
        else if (RiderIdx = 3):
            MakeColorFromSRGB(0.84, 0.42, 0.96)
        else if (RiderIdx = 4):
            MakeColorFromSRGB(0.96, 0.28, 0.34)
        else:
            MakeColorFromSRGB(0.30, 0.88, 0.92)

    # --- MODAL SHELL (HEADER · NAVIGATION · BODY · FOOTER) ---

    BuildModalCard<private>(
        Profile:alpine_player_profile,
        TabIdx:int,
        BoardLevel:int,
        TimeEntries:[]level_leaderboard_entry,
        StuntEntries:[]level_leaderboard_entry,
        IsMultiplayer:logic,
        IsArchetypeLocked:logic,
        ActiveArchetypeIdx:int,
        ActivePackIdx:int,
        IsShuffleMode:logic,
        ActivePackLabel:string
    ):widget =
        L := Lang
        SectionLabel := if (TabIdx = 3):
            Tr(L, "MODO DE JUEGO", "GAME MODE")
        else if (TabIdx = 4):
            Tr(L, "COPAS DE CIRCUITOS", "TRACK CUPS")
        else if (TabIdx = 0):
            Tr(L, "GARAJE Y MOTOS", "GARAGE & BIKES")
        else if (TabIdx = 1):
            Tr(L, "PILOTOS ALPINOS", "ALPINE RIDERS")
        else:
            Tr(L, "RÉCORDS · NIVEL {BoardLevel}", "RECORDS · LEVEL {BoardLevel}")

        # Header Left: Eyebrow brand + Crisp section heading
        HeaderLeft := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{
                    Widget := text_block{
                        DefaultText := GarageMsg("DBV ALPINE RIDGE MX"),
                        DefaultTextColor := MakeColorFromSRGB(0.42, 0.84, 1.0),
                        DefaultTextSize := 11.0,
                        DefaultJustification := text_justification.Left
                    },
                    HorizontalAlignment := horizontal_alignment.Left
                },
                stack_box_slot{
                    Widget := text_block{
                        DefaultText := GarageMsg(SectionLabel),
                        DefaultTextColor := MakeColorFromSRGB(0.97, 0.99, 1.0),
                        DefaultTextSize := 21.0,
                        DefaultJustification := text_justification.Left,
                        DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.5}},
                        DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
                        DefaultShadowOpacity := 0.85
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Top := 1.0}
                }
            }
        }

        # Header Right: Gold Coin Pill + Clean status summary
        ModeTag := if (IsArchetypeLocked?):
            TranslateArchetypeName(Lang, GetArchetypeCatalogName(ActiveArchetypeIdx))
        else:
            "ARCADE MIX"
        CoinPill := overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.86, 0.66, 0.12),
                        DefaultOpacity := 0.90
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.14, 0.11, 0.03),
                        DefaultOpacity := 0.98
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.0, Top := 1.0, Right := 1.0, Bottom := 1.0}
                },
                overlay_slot{
                    Widget := text_block{
                        DefaultText := GarageMsg(Tr(L, "●  {Profile.Coins} MONEDAS", "●  {Profile.Coins} COINS")),
                        DefaultTextColor := MakeColorFromSRGB(1.0, 0.86, 0.22),
                        DefaultTextSize := 16.0,
                        DefaultJustification := text_justification.Right
                    },
                    HorizontalAlignment := horizontal_alignment.Center,
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Left := 12.0, Right := 12.0, Top := 4.0, Bottom := 4.0}
                }
            }
        }
        StatusMeta := text_block{
            DefaultText := GarageMsg(Tr(L,
                "{Profile.TotalStagesCleared} ETAPAS  ·  {GetBikeDisplayName(Profile.SelectedBikeKind)}  ·  {GetRiderName(Profile.SelectedRiderIdx)}  ·  {ActivePackLabel}",
                "{Profile.TotalStagesCleared} STAGES  ·  {GetBikeDisplayName(Profile.SelectedBikeKind)}  ·  {GetRiderName(Profile.SelectedRiderIdx)}  ·  {ActivePackLabel}")),
            DefaultTextColor := MakeColorFromSRGB(0.62, 0.80, 0.94),
            DefaultTextSize := 11.5,
            DefaultJustification := text_justification.Right
        }
        HeaderRight := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := CoinPill, HorizontalAlignment := horizontal_alignment.Right},
                stack_box_slot{Widget := StatusMeta, HorizontalAlignment := horizontal_alignment.Right, Padding := margin{Top := 5.0}}
            }
        }

        HeaderBar := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := HeaderLeft,
                    HorizontalAlignment := horizontal_alignment.Left,
                    VerticalAlignment := vertical_alignment.Center,
                    Distribution := option{1.0}
                },
                stack_box_slot{
                    Widget := HeaderRight,
                    HorizontalAlignment := horizontal_alignment.Right,
                    VerticalAlignment := vertical_alignment.Center
                }
            }
        }

        # Uniform navigation bar: ALL buttons are button_quiet (identical height) + luminous active underline.
        HomeBtn := MakeQuietButton(Tr(L, "⌂ INICIO", "⌂ HOME"), 10, 0, 0, 0, 0.07)
        Tab3Btn := MakeQuietButton(Tr(L, "MODO", "MODE"), 0, 3, BoardLevel, 0, 0.26)
        Tab4Btn := MakeQuietButton(Tr(L, "COPAS", "CUPS"), 0, 4, BoardLevel, 0, 0.42)
        Tab0Btn := MakeQuietButton(Tr(L, "GARAJE", "GARAGE"), 0, 0, BoardLevel, 0, 0.59)
        Tab1Btn := MakeQuietButton(Tr(L, "PILOTOS", "RIDERS"), 0, 1, BoardLevel, 0, 0.75)
        Tab2Btn := MakeQuietButton(Tr(L, "RÉCORDS", "RECORDS"), 0, 2, BoardLevel, 0, 0.92)

        ActiveTabBtn := if (TabIdx = 3) { Tab3Btn } else if (TabIdx = 4) { Tab4Btn } else if (TabIdx = 0) { Tab0Btn } else if (TabIdx = 1) { Tab1Btn } else { Tab2Btn }
        set PendingFocusWidget = option{ActiveTabBtn}

        NavRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := WrapTabIndicator(HomeBtn, false),
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Right := 12.0}
                },
                stack_box_slot{
                    Widget := MakeVertDivider(28.0),
                    VerticalAlignment := vertical_alignment.Center,
                    Padding := margin{Right := 12.0, Bottom := 7.0}
                },
                stack_box_slot{
                    Widget := WrapTabIndicator(Tab3Btn, if (TabIdx = 3) { true } else { false }),
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Right := 8.0}
                },
                stack_box_slot{
                    Widget := WrapTabIndicator(Tab4Btn, if (TabIdx = 4) { true } else { false }),
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Right := 8.0}
                },
                stack_box_slot{
                    Widget := WrapTabIndicator(Tab0Btn, if (TabIdx = 0) { true } else { false }),
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Right := 8.0}
                },
                stack_box_slot{
                    Widget := WrapTabIndicator(Tab1Btn, if (TabIdx = 1) { true } else { false }),
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Right := 8.0}
                },
                stack_box_slot{
                    Widget := WrapTabIndicator(Tab2Btn, if (TabIdx = 2) { true } else { false }),
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill
                }
            }
        }

        BodyWidget := if (TabIdx = 3):
            BuildModeSelectorTab(Profile, IsArchetypeLocked, ActiveArchetypeIdx, ActivePackIdx, IsShuffleMode, ActivePackLabel)
        else if (TabIdx = 4):
            BuildTrackPacksTab(Profile, ActivePackIdx, IsShuffleMode, ActivePackLabel)
        else if (TabIdx = 0):
            BuildUpgradesTab(Profile, IsMultiplayer)
        else if (TabIdx = 1):
            BuildRidersTab(Profile)
        else:
            BuildLeaderboardsTab(Profile, BoardLevel, TimeEntries, StuntEntries)

        # Structured Footer: ONE primary CTA ("BACK TO THE RACE"), then a row with stage shortcuts + audio toggles.
        CpResetBtn := MakeQuietButton(Tr(L, "RECOLOCAR EN CP", "RESPAWN AT CP"), 7, 0, 0, 101, 0.125)
        StageResetBtn := MakeQuietButton(Tr(L, "REINICIAR ETAPA", "RESTART STAGE"), 8, 0, 0, 101, 0.375)
        MusicVol := GetVolumeName(MusicOn, MusicLevel)
        MusicLbl := Tr(L, "♪ MÚSICA: {MusicVol}", "♪ MUSIC: {MusicVol}")
        SfxLbl := "SFX: {GetVolumeName(SfxOn, SfxLevel)}"
        HudBtn := MakeQuietButton("HUD: {GetHudModeName(L, HudMode)}", 15, 0, 0, 101, 0.59)
        MusicBtn := MakeQuietButton(MusicLbl, 13, 0, 0, 101, 0.76)
        SfxBtn := MakeQuietButton(SfxLbl, 14, 0, 0, 101, 0.92)
        OptionsRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{Widget := HudBtn, Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Right := 8.0}},
                stack_box_slot{Widget := MusicBtn, Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Right := 8.0}},
                stack_box_slot{Widget := SfxBtn, Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Fill}
            }
        }
        # The primary CTA spans the full width right below the tab content, so "down" from any last card reaches it.
        ResumeBtn := MakePrimaryCtaButton(Tr(L, "▶  VOLVER A LA CARRERA", "▶  BACK TO THE RACE"), 99, 0, 0)
        UtilityRow := MakeHalfRow(MakeHalfRow(CpResetBtn, StageResetBtn), OptionsRow)
        FooterBar := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := ResumeBtn, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := UtilityRow, HorizontalAlignment := horizontal_alignment.Fill}
            }
        }

        PanelContent := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                # Top luminous cyan accent strip
                stack_box_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.22, 0.78, 0.98),
                        DefaultOpacity := 0.95,
                        DefaultDesiredSize := vector2{X := 968.0, Y := 3.0}
                    },
                    HorizontalAlignment := horizontal_alignment.Fill
                },
                stack_box_slot{
                    Widget := HeaderBar,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Top := 16.0, Left := 24.0, Right := 24.0, Bottom := 12.0}
                },
                stack_box_slot{
                    Widget := MakeDivider(),
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Left := 24.0, Right := 24.0, Bottom := 12.0}
                },
                stack_box_slot{
                    Widget := NavRow,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Left := 24.0, Right := 24.0, Bottom := 12.0}
                },
                stack_box_slot{
                    Widget := BodyWidget,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Left := 24.0, Right := 24.0, Bottom := 14.0}
                },
                stack_box_slot{
                    Widget := MakeDivider(),
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Left := 24.0, Right := 24.0, Bottom := 12.0}
                },
                stack_box_slot{
                    Widget := FooterBar,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    Padding := margin{Left := 24.0, Right := 24.0, Bottom := 16.0}
                }
            }
        }

        # Outer modal frame with crisp 1.5 px alpine border and deep night-glass surface.
        overlay{
            Slots := array{
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.20, 0.56, 0.80),
                        DefaultOpacity := 0.72
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                },
                overlay_slot{
                    Widget := color_block{
                        DefaultColor := MakeColorFromSRGB(0.03, 0.06, 0.12),
                        DefaultOpacity := 0.98
                    },
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.5, Top := 1.5, Right := 1.5, Bottom := 1.5}
                },
                overlay_slot{
                    Widget := PanelContent,
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Left := 1.5, Top := 1.5, Right := 1.5, Bottom := 1.5}
                }
            }
        }

    # --- TAB 3: GAME MODE SELECTOR (CLEAN ARCADE BANNER + SYMMETRIC 2x4 GRID) ---
    BuildModeSelectorTab<private>(
        Profile:alpine_player_profile,
        IsArchetypeLocked:logic,
        ActiveArchetypeIdx:int,
        ActivePackIdx:int,
        IsShuffleMode:logic,
        ActivePackLabel:string
    ):widget =
        L := Lang
        IsArcadeActive := if (IsArchetypeLocked = false) { true } else { false }
        ArcadeBtnLabel := if (IsArcadeActive?) { Tr(L, "● ARCADE MIX  ·  ACTIVO", "● ARCADE MIX  ·  ACTIVE") } else { Tr(L, "ARCADE MIX  ·  JUGAR", "ARCADE MIX  ·  PLAY") }
        ArcadeBtn := MakeQuietButton(ArcadeBtnLabel, 5, 0, 0, 1, 0.5)
        ArcadeDesc := Tr(L,
            "Campeonato alpino (Nv 1–9) · Progresión oficial por los 9 estilos · Pack activo: {ActivePackLabel}",
            "Alpine championship (Lv 1–9) · Official progression across all 9 styles · Active pack: {ActivePackLabel}")
        ArcadeBg := if (IsArcadeActive?) { MakeColorFromSRGB(0.09, 0.19, 0.32) } else { MakeColorFromSRGB(0.07, 0.13, 0.23) }
        ArcadeBorder := if (IsArcadeActive?) { MakeColorFromSRGB(0.95, 0.78, 0.20) } else { MakeColorFromSRGB(0.18, 0.32, 0.48) }
        ArcadeCard := MakeActionCard(ArcadeBtn, ArcadeDesc, "", ArcadeBg, ArcadeBorder, MakeColorFromSRGB(1.0, 0.82, 0.18))

        # Clean section header + subtle shortcut to change Cups or shuffle layouts
        PickLabel := text_block{
            DefaultText := GarageMsg(Tr(L, "MODOS DIRECTOS  ·  ELIGE UN ESTILO DE CIRCUITO", "DIRECT MODES  ·  PICK A TRACK STYLE")),
            DefaultTextColor := MakeColorFromSRGB(0.58, 0.78, 0.94),
            DefaultTextSize := 11.5,
            DefaultJustification := text_justification.Left
        }
        ShuffleBtn := MakeQuietButton(Tr(L, "NUEVO TRAZADO", "NEW LAYOUT"), 12, 0, 0, 2, 0.75)
        CupsLinkBtn := MakeQuietButton(Tr(L, "CAMBIAR COPA", "CHANGE CUP"), 0, 4, ViewingLevel, 2, 0.25)
        PickHeaderBar := stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := MakeHalfRow(CupsLinkBtn, ShuffleBtn), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := PickLabel, HorizontalAlignment := horizontal_alignment.Left}
            }
        }

        RowA := BuildArchetypeRowPair(0, 1, IsArchetypeLocked, ActiveArchetypeIdx)
        RowB := BuildArchetypeRowPair(2, 3, IsArchetypeLocked, ActiveArchetypeIdx)
        RowC := BuildArchetypeRowPair(4, 5, IsArchetypeLocked, ActiveArchetypeIdx)
        RowD := BuildArchetypeRowPair(6, 7, IsArchetypeLocked, ActiveArchetypeIdx)
        # The ninth mode takes the whole last row.
        RowE := BuildArchetypeCard(8, IsArchetypeLocked, ActiveArchetypeIdx)

        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := ArcadeCard, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 10.0}},
                stack_box_slot{Widget := PickHeaderBar, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := RowA, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := RowB, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := RowC, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := RowD, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := RowE, HorizontalAlignment := horizontal_alignment.Fill}
            }
        }

    # Perfectly symmetric 2-column row (Fill x Fill, equal 50/50 distribution, uniform card heights).
    BuildArchetypeRowPair<private>(
        LeftIdx:int,
        RightIdx:int,
        IsArchetypeLocked:logic,
        ActiveArchetypeIdx:int
    ):widget =
        LeftCard := BuildArchetypeCard(LeftIdx, IsArchetypeLocked, ActiveArchetypeIdx)
        RightCard := BuildArchetypeCard(RightIdx, IsArchetypeLocked, ActiveArchetypeIdx)
        stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := LeftCard,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Right := 10.0}
                },
                stack_box_slot{
                    Widget := RightCard,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                }
            }
        }

    BuildArchetypeCard<private>(
        ArchIdx:int,
        IsArchetypeLocked:logic,
        ActiveArchetypeIdx:int
    ):widget =
        IsActive := if (IsArchetypeLocked? and ActiveArchetypeIdx = ArchIdx) { true } else { false }
        NameStr := TranslateArchetypeName(Lang, GetArchetypeCatalogName(ArchIdx))
        TagStr := TranslateArchetypeTag(Lang, GetArchetypeCatalogTag(ArchIdx))
        BtnLabel := if (IsActive?) { "● {NameStr}" } else { NameStr }
        NavX := if (ArchIdx = 8) { 0.5 } else { GridX(ArchIdx) }
        PickBtn := MakeQuietButton(BtnLabel, 6, ArchIdx, 0, 3 + GridRow(ArchIdx), NavX)

        AccentCol := GetGalleryCardColor(ArchIdx + 1)
        BgCol := if (IsActive?):
            MakeColorFromSRGB(0.10, 0.21, 0.34)
        else:
            MakeColorFromSRGB(0.06, 0.11, 0.20)
        BorderCol := if (IsActive?):
            MakeColorFromSRGB(0.95, 0.78, 0.20)
        else:
            MakeColorFromSRGB(0.14, 0.24, 0.38)
        MakeActionCard(PickBtn, TagStr, "", BgCol, BorderCol, AccentCol)

    # --- TAB 4: DEDICATED CUPS & TRACK PACKS + FREESTYLE NEW LAYOUTS ---
    BuildTrackPacksTab<private>(
        Profile:alpine_player_profile,
        ActivePackIdx:int,
        IsShuffleMode:logic,
        ActivePackLabel:string
    ):widget =
        L := Lang
        Intro := text_block{
            DefaultText := GarageMsg(Tr(L,
                "CADA COPA TRANSFORMA LOS CIRCUITOS DE LOS 9 MODOS AL INSTANTE (SE GUARDA PARA TUS PRÓXIMAS ETAPAS)",
                "EACH CUP TRANSFORMS THE TRACKS ACROSS ALL 9 MODES INSTANTLY (SAVED FOR FUTURE STAGES)")),
            DefaultTextColor := MakeColorFromSRGB(0.62, 0.82, 0.96),
            DefaultTextSize := 11.5,
            DefaultJustification := text_justification.Left
        }

        var PackRows:[]stack_box_slot = array{
            stack_box_slot{Widget := Intro, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 10.0}}
        }

        for (PIdx := 0..TrackPackCount - 1):
            IsUnlocked := IsTrackPackUnlocked(Profile, PIdx)
            IsSelected := if (IsShuffleMode = false and ActivePackIdx = PIdx) { true } else { false }
            PackName := GetTrackPackName(L, PIdx)
            PackDesc := GetTrackPackDesc(L, PIdx)
            PackCost := GetTrackPackCost(PIdx)
            Missing := PackCost - Profile.Coins
            CanAfford := if (Profile.Coins >= PackCost) { true } else { false }

            StatusTag := if (IsSelected?):
                Tr(L, "● ACTIVA", "● ACTIVE")
            else if (IsUnlocked?):
                Tr(L, "DESBLOQUEADA", "UNLOCKED")
            else:
                Tr(L, "BLOQUEADA  ·  {PackCost} MON", "LOCKED  ·  {PackCost} COINS")

            BtnLabel := if (IsSelected?):
                Tr(L, "ACTIVA", "ACTIVE")
            else if (IsUnlocked?):
                Tr(L, "USAR", "USE")
            else if (CanAfford?):
                Tr(L, "COMPRAR · {PackCost}", "UNLOCK · {PackCost}")
            else:
                Tr(L, "FALTAN {Missing}", "NEED {Missing}")

            ActBtn := MakeQuietButton("{PackName}  ·  {BtnLabel}", 11, PIdx, 0, 1 + PIdx, 0.5)
            AccentCol := GetTrackPackAccentColor(PIdx)

            BgCol := if (IsSelected?):
                MakeColorFromSRGB(0.10, 0.21, 0.34)
            else:
                MakeColorFromSRGB(0.06, 0.11, 0.20)

            BorderCol := if (IsSelected?):
                MakeColorFromSRGB(0.95, 0.78, 0.20)
            else if (IsUnlocked = false and CanAfford?):
                MakeColorFromSRGB(0.24, 0.76, 0.96)
            else:
                MakeColorFromSRGB(0.14, 0.24, 0.38)

            UnlockHint := if (IsUnlocked?) { "" } else { GetTrackPackUnlockHint(L, PIdx, Profile.TotalStagesCleared) }
            Card := MakeActionCard(ActBtn, "{StatusTag}  ·  {PackDesc}", UnlockHint, BgCol, BorderCol, AccentCol)
            set PackRows += array{stack_box_slot{Widget := Card, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}}}

        ShuffleTitle := if (IsShuffleMode?):
            Tr(L, "CIRCUITO LIBRE  ·  ● {ActivePackLabel}", "FREESTYLE  ·  ● {ActivePackLabel}")
        else:
            Tr(L, "CIRCUITO LIBRE (ALEATORIO)  ·  GRATIS", "FREESTYLE SHUFFLE  ·  FREE")
        ShuffleDesc := Tr(L,
            "Genera escenarios nuevos al instante con curvas y obstáculos distintos cada vez que pulses",
            "Generates fresh track layouts on the spot with new curves and obstacles every time you click")
        ShuffleBtn := MakeQuietButton(Tr(L, "NUEVO TRAZADO", "NEW LAYOUT"), 12, 0, 0, 1 + TrackPackCount, 0.5)
        ShuffleBorder := if (IsShuffleMode?) { MakeColorFromSRGB(0.98, 0.82, 0.18) } else { MakeColorFromSRGB(0.56, 0.44, 0.14) }
        ShuffleCard := MakeActionCard(
            ShuffleBtn,
            ShuffleTitle,
            ShuffleDesc,
            MakeColorFromSRGB(0.12, 0.10, 0.04),
            ShuffleBorder,
            MakeColorFromSRGB(1.0, 0.82, 0.18)
        )
        set PackRows += array{stack_box_slot{Widget := ShuffleCard, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Top := 2.0}}}

        stack_box{
            Orientation := orientation.Vertical,
            Slots := PackRows
        }

    # --- TAB 0: BIKE UPGRADES & SYMMETRIC 2-BIKE FLEET CARDS ---
    BuildUpgradesTab<private>(Profile:alpine_player_profile, IsMultiplayer:logic):widget =
        L := Lang
        Row0 := BuildUpgradeRow(
            Tr(L, "MOTOR (VELOCIDAD)", "ENGINE (SPEED)"),
            Tr(L, "Sube la velocidad máxima del turbo (+2 / +4 / +6 km/h)", "Raises the turbo top speed (+2 / +4 / +6 km/h)"),
            Profile.SpeedLevel,
            GetUpgradeCost(0, Profile.SpeedLevel),
            Profile.Coins,
            0
        )
        Row1 := BuildUpgradeRow(
            "TURBO NITRO",
            Tr(L, "Más potencia, duración (2.2s → 3.4s) y recarga rápida", "More power, duration (2.2s → 3.4s) and faster recharge"),
            Profile.TurboLevel,
            GetUpgradeCost(1, Profile.TurboLevel),
            Profile.Coins,
            1
        )
        Row2 := BuildUpgradeRow(
            Tr(L, "CONTROL Y SUSPENSIÓN", "CONTROL & SUSPENSION"),
            Tr(L, "Reduce penalización por fallo y estabiliza al instante", "Smaller fault penalty and instant stabilisation"),
            Profile.ControlLevel,
            GetUpgradeCost(2, Profile.ControlLevel),
            Profile.Coins,
            2
        )
        Row3 := BuildUpgradeRow(
            Tr(L, "KIT ACROBÁTICO", "STUNT KIT"),
            Tr(L, "Desbloquea Superman, Backflip y Tsunami 360 (+x1.65 pts)", "Unlocks Superman, Backflip and Tsunami 360 (+x1.65 pts)"),
            Profile.TricksLevel,
            GetUpgradeCost(3, Profile.TricksLevel),
            Profile.Coins,
            3
        )

        # Two symmetric Bike Fleet cards side by side (50% / 50%)
        IsDirtActive := if (Profile.SelectedBikeKind = 0) { true } else { false }
        DirtBtnLabel := if (IsDirtActive?) { Tr(L, "ACTIVA", "ACTIVE") } else { Tr(L, "USAR", "USE") }
        DirtBtn := MakeQuietButton("DIRT BIKE  ·  {DirtBtnLabel}", 2, 0, 0, 5, 0.25)
        DirtCard := MakeActionCard(
            DirtBtn,
            Tr(L, "Ideal para Off-Road, nieve y Trials 2.5D", "Best for Off-Road, snow and Trials 2.5D"),
            "",
            if (IsDirtActive?) { MakeColorFromSRGB(0.10, 0.21, 0.34) } else { MakeColorFromSRGB(0.06, 0.11, 0.20) },
            if (IsDirtActive?) { MakeColorFromSRGB(0.95, 0.78, 0.20) } else { MakeColorFromSRGB(0.14, 0.24, 0.38) },
            MakeColorFromSRGB(0.88, 0.56, 0.14)
        )

        IsSportActive := if (Profile.SportBikeUnlocked? and Profile.SelectedBikeKind = 1) { true } else { false }
        SportMissing := SportBikeUnlockCost - Profile.Coins
        SportBtnLabel := if (Profile.SportBikeUnlocked?):
            if (IsSportActive?) { Tr(L, "ACTIVA", "ACTIVE") } else { Tr(L, "USAR", "USE") }
        else if (SportMissing > 0):
            Tr(L, "FALTAN {SportMissing}", "NEED {SportMissing}")
        else:
            Tr(L, "COMPRAR · {SportBikeUnlockCost}", "UNLOCK · {SportBikeUnlockCost}")
        SportBtn := MakeQuietButton("SPORT BIKE  ·  {SportBtnLabel}", 2, 1, 0, 5, 0.75)
        SportPrice := if (Profile.SportBikeUnlocked?):
            ""
        else:
            Tr(L, "{SportBikeUnlockCost} MON  ·  ", "{SportBikeUnlockCost} COINS  ·  ")
        SportBorder := if (IsSportActive?):
            MakeColorFromSRGB(0.95, 0.78, 0.20)
        else if (Profile.SportBikeUnlocked = false and Profile.Coins >= SportBikeUnlockCost):
            MakeColorFromSRGB(0.24, 0.76, 0.96)
        else:
            MakeColorFromSRGB(0.14, 0.24, 0.38)
        SportDesc := Tr(L, "Velocidad extrema en Asfalto y Grand Prix", "Extreme speed on Asphalt and Grand Prix")
        SportCard := MakeActionCard(
            SportBtn,
            "{SportPrice}{SportDesc}",
            "",
            if (IsSportActive?) { MakeColorFromSRGB(0.10, 0.21, 0.34) } else { MakeColorFromSRGB(0.06, 0.11, 0.20) },
            SportBorder,
            MakeColorFromSRGB(0.92, 0.22, 0.28)
        )

        FleetRow := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := DirtCard,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Right := 10.0}
                },
                stack_box_slot{
                    Widget := SportCard,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                }
            }
        }

        # Compact economy tip strip
        EarnBody := text_block{
            DefaultText := GarageMsg(Tr(L,
                "MONEDAS:  Checkpoint +40  ·  Trucos +30..150  ·  Medalla: Bronce +20 / Plata +45 / Oro +80 / Platino +120",
                "COINS:  Checkpoint +40  ·  Tricks +30..150  ·  Medal: Bronze +20 / Silver +45 / Gold +80 / Platinum +120")),
            DefaultTextColor := MakeColorFromSRGB(0.96, 0.88, 0.56),
            DefaultTextSize := 11.5,
            DefaultJustification := text_justification.Left
        }
        GuardNote := if (IsMultiplayer?):
            Tr(L, "Guardarraíl Multi ACTIVO: velocidad pasiva max +8% y +35% recarga Nitro al rebufo.", "Multiplayer guardrail ON: passive speed max +8% and +35% Nitro recharge when drafting.")
        else:
            Tr(L, "Consejo: menos fallos = mejor medalla = muchas más monedas.", "Tip: fewer faults = better medal = many more coins.")
        GuardText := text_block{
            DefaultText := GarageMsg(GuardNote),
            DefaultTextColor := MakeColorFromSRGB(0.56, 0.86, 0.70),
            DefaultTextSize := 11.0,
            DefaultJustification := text_justification.Left
        }
        EarnCard := WrapAccentCard(
            stack_box{
                Orientation := orientation.Vertical,
                Slots := array{
                    stack_box_slot{Widget := EarnBody, HorizontalAlignment := horizontal_alignment.Left},
                    stack_box_slot{Widget := GuardText, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 2.0}}
                }
            },
            MakeColorFromSRGB(0.11, 0.09, 0.04),
            MakeColorFromSRGB(0.46, 0.36, 0.12),
            MakeColorFromSRGB(0.96, 0.78, 0.16),
            12.0,
            7.0
        )

        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := Row0, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 7.0}},
                stack_box_slot{Widget := Row1, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 7.0}},
                stack_box_slot{Widget := Row2, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 7.0}},
                stack_box_slot{Widget := Row3, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 10.0}},
                stack_box_slot{Widget := FleetRow, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := EarnCard, HorizontalAlignment := horizontal_alignment.Fill}
            }
        }

    BuildUpgradeRow<private>(
        Title:string,
        Desc:string,
        CurLv:int,
        Cost:int,
        Coins:int,
        StatKind:int
    ):widget =
        L := Lang
        Missing := Cost - Coins
        IsMax := if (CurLv >= 3) { true } else { false }
        CanAfford := if (CurLv < 3 and Coins >= Cost) { true } else { false }
        BtnLabel := if (IsMax?):
            Tr(L, "MÁX", "MAX")
        else if (Missing > 0):
            Tr(L, "FALTAN {Missing}", "NEED {Missing}")
        else:
            Tr(L, "MEJORAR · {Cost}", "UPGRADE · {Cost}")
        ActBtn := MakeQuietButton("{Title}  ·  {BtnLabel}", 1, StatKind, 0, 1 + StatKind, 0.5)
        if (StatKind = NextFocusUpgradeIdx):
            set PendingFocusWidget = option{ActBtn}
        Pips := if (CurLv >= 3) { "●●●" } else if (CurLv = 2) { "●●○" } else if (CurLv = 1) { "●○○" } else { "○○○" }

        AccentCol := if (IsMax?):
            MakeColorFromSRGB(0.20, 0.84, 0.52)
        else if (CanAfford?):
            MakeColorFromSRGB(0.24, 0.80, 0.98)
        else:
            MakeColorFromSRGB(0.32, 0.42, 0.56)
        BorderCol := if (IsMax?):
            MakeColorFromSRGB(0.18, 0.54, 0.36)
        else if (CanAfford?):
            MakeColorFromSRGB(0.20, 0.50, 0.72)
        else:
            MakeColorFromSRGB(0.14, 0.24, 0.38)
        MakeActionCard(ActBtn, "{Pips}  ({CurLv}/3)  ·  {Desc}", "", MakeColorFromSRGB(0.06, 0.11, 0.20), BorderCol, AccentCol)

    # --- TAB 1: CURATED 6-RIDER ALPINE ROSTER (SYMMETRIC 2x3 GRID) ---
    BuildRidersTab<private>(Profile:alpine_player_profile):widget =
        L := Lang
        Intro := text_block{
            DefaultText := GarageMsg(Tr(L,
                "ELIGE TU PILOTO (CAMBIA PERSONAJE Y ESPECIALIDAD AL INSTANTE · TAMBIÉN EN EL PADDOCK)",
                "PICK YOUR RIDER (SWAPS CHARACTER & SPECIALTY INSTANTLY · ALSO AVAILABLE IN THE PADDOCK)")),
            DefaultTextColor := MakeColorFromSRGB(0.62, 0.82, 0.96),
            DefaultTextSize := 11.5,
            DefaultJustification := text_justification.Left
        }

        Row0 := BuildRiderRowPair(0, 1, Profile)
        Row1 := BuildRiderRowPair(2, 3, Profile)
        Row2 := BuildRiderRowPair(4, 5, Profile)

        UniformStatus := if (Profile.UseTeamUniform?):
            Tr(L, "APARIENCIA: DISFRAZ DEL PILOTO ALPINO (cambia al cambiar de piloto)", "APPEARANCE: ALPINE RIDER DISGUISE (changes with each rider)")
        else:
            Tr(L, "APARIENCIA: TU SKIN PERSONAL DE FORTNITE (manteniendo el bonus del piloto)", "APPEARANCE: YOUR OWN FORTNITE SKIN (rider bonus kept)")
        UniformBtnLabel := if (Profile.UseTeamUniform?) { Tr(L, "USAR MI SKIN", "USE MY SKIN") } else { Tr(L, "USAR DISFRAZ", "USE DISGUISE") }
        UniformBtn := MakeQuietButton(UniformBtnLabel, 4, 0, 0, 4, 0.5)
        UniformCard := MakeActionCard(
            UniformBtn,
            UniformStatus,
            "",
            MakeColorFromSRGB(0.07, 0.13, 0.22),
            MakeColorFromSRGB(0.18, 0.34, 0.50),
            MakeColorFromSRGB(0.28, 0.82, 0.98)
        )

        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := Intro, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Bottom := 10.0}},
                stack_box_slot{Widget := Row0, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := Row1, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 8.0}},
                stack_box_slot{Widget := Row2, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 12.0}},
                stack_box_slot{Widget := UniformCard, HorizontalAlignment := horizontal_alignment.Fill}
            }
        }

    BuildRiderRowPair<private>(LeftIdx:int, RightIdx:int, Profile:alpine_player_profile):widget =
        LeftCard := BuildRiderCard(LeftIdx, Profile)
        RightCard := BuildRiderCard(RightIdx, Profile)
        stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := LeftCard,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Right := 10.0}
                },
                stack_box_slot{
                    Widget := RightCard,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                }
            }
        }

    BuildRiderCard<private>(Idx:int, Profile:alpine_player_profile):widget =
        RName := GetRiderName(Idx)
        RSpec := if (Lang = 1) { GetRiderSpecialtyEn(Idx) } else { GetRiderSpecialty(Idx) }
        IsSelected := if (Profile.SelectedRiderIdx = Idx) { true } else { false }
        BtnLabel := if (IsSelected?) { "● {RName}" } else { RName }
        RowBtn := MakeQuietButton(BtnLabel, 3, Idx, 0, 1 + GridRow(Idx), GridX(Idx))

        AccentCol := GetRiderAccentColor(Idx)
        BgCol := if (IsSelected?) { MakeColorFromSRGB(0.10, 0.21, 0.34) } else { MakeColorFromSRGB(0.06, 0.11, 0.20) }
        BorderCol := if (IsSelected?) { MakeColorFromSRGB(0.95, 0.78, 0.20) } else { MakeColorFromSRGB(0.14, 0.24, 0.38) }

        MakeActionCard(RowBtn, RSpec, "", BgCol, BorderCol, AccentCol)

    # --- TAB 2: DUAL PER-LEVEL LEADERBOARDS + PERSONAL BESTS & MEDALS SUMMARY ---
    BuildPersonalRecordsSummary<private>(Profile:alpine_player_profile):widget =
        L := Lang
        Lv := Tr(L, "NV", "LV")
        var PlatCnt:int = 0
        var GoldCnt:int = 0
        var SilvCnt:int = 0
        var BrzCnt:int = 0
        HighestLv := FindHighestRecordedLevel(Profile, RecordKeyBase)
        for (Rec : Profile.LevelRecords, Rec.Level >= MinRecordKey):
            if (Rec.BestMedalTier >= 4):
                set PlatCnt += 1
            else if (Rec.BestMedalTier = 3):
                set GoldCnt += 1
            else if (Rec.BestMedalTier = 2):
                set SilvCnt += 1
            else if (Rec.BestMedalTier = 1):
                set BrzCnt += 1

        SummaryHead := Tr(L,
            "RESUMEN DE TUS MARCAS Y MEDALLAS   ·   {Profile.TotalStagesCleared} ETAPAS   ·   {PlatCnt} PLA · {GoldCnt} ORO · {SilvCnt} PLT · {BrzCnt} BRZ",
            "YOUR BEST TIMES & MEDALS SUMMARY   ·   {Profile.TotalStagesCleared} STAGES   ·   {PlatCnt} PLA · {GoldCnt} GLD · {SilvCnt} SLV · {BrzCnt} BRZ")

        var SummarySlots:[]stack_box_slot = array{
            stack_box_slot{
                Widget := text_block{
                    DefaultText := GarageMsg(SummaryHead),
                    DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.30),
                    DefaultTextSize := 15.0,
                    DefaultJustification := text_justification.Left
                },
                HorizontalAlignment := horizontal_alignment.Left,
                Padding := margin{Bottom := 6.0}
            },
            stack_box_slot{
                Widget := text_block{
                    DefaultText := GarageMsg(Tr(L, "MARCAS DE:  {RecordScopeLabel}", "RECORDS OF:  {RecordScopeLabel}")),
                    DefaultTextColor := MakeColorFromSRGB(0.42, 0.84, 1.0),
                    DefaultTextSize := 13.0,
                    DefaultJustification := text_justification.Left
                },
                HorizontalAlignment := horizontal_alignment.Left,
                Padding := margin{Bottom := 4.0}
            }
        }

        if (HighestLv = 0):
            set SummarySlots += array{
                stack_box_slot{
                    Widget := text_block{
                        DefaultText := GarageMsg(Tr(L,
                            "Aún no tienes marcas en este modo y copa. ¡Completa una etapa para guardar tu mejor tiempo y medalla!",
                            "No records in this mode and cup yet. Clear a stage to save your best time and medal!")),
                        DefaultTextColor := MakeColorFromSRGB(0.76, 0.88, 0.98),
                        DefaultTextSize := 14.0,
                        DefaultJustification := text_justification.Left
                    },
                    HorizontalAlignment := horizontal_alignment.Left
                }
            }
        else:
            var CurLine:string = ""
            var ItemsInLine:int = 0
            var LineCount:int = 0
            for (LvNum := 1..20):
                if (Rec := FindLevelRecord(Profile, RecordKeyBase + LvNum)?):
                    EntryTxt := "{Lv} {LvNum}: {FormatRaceTime(Rec.BestTimeSec)} [{GetMedalTag(Rec.BestMedalTier)}]"
                    set CurLine = if (ItemsInLine = 0) { EntryTxt } else { "{CurLine}   ·   {EntryTxt}" }
                    set ItemsInLine += 1
                    if (ItemsInLine >= 3):
                        if (LineCount < 4):
                            set SummarySlots += array{
                                stack_box_slot{
                                    Widget := text_block{
                                        DefaultText := GarageMsg(CurLine),
                                        DefaultTextColor := MakeColorFromSRGB(0.94, 0.98, 1.0),
                                        DefaultTextSize := 14.5,
                                        DefaultJustification := text_justification.Left
                                    },
                                    HorizontalAlignment := horizontal_alignment.Left,
                                    Padding := margin{Top := 3.0}
                                }
                            }
                            set LineCount += 1
                        set CurLine = ""
                        set ItemsInLine = 0
            if (ItemsInLine > 0 and LineCount < 4):
                set SummarySlots += array{
                    stack_box_slot{
                        Widget := text_block{
                            DefaultText := GarageMsg(CurLine),
                            DefaultTextColor := MakeColorFromSRGB(0.94, 0.98, 1.0),
                            DefaultTextSize := 14.5,
                            DefaultJustification := text_justification.Left
                        },
                        HorizontalAlignment := horizontal_alignment.Left,
                        Padding := margin{Top := 3.0}
                    }
                }

        WrapAccentCard(
            stack_box{Orientation := orientation.Vertical, Slots := SummarySlots},
            MakeColorFromSRGB(0.08, 0.13, 0.22),
            MakeColorFromSRGB(0.32, 0.56, 0.78),
            MakeColorFromSRGB(0.32, 0.88, 1.0),
            16.0,
            10.0
        )

    BuildLeaderboardsTab<private>(
        Profile:alpine_player_profile,
        BoardLevel:int,
        TimeEntries:[]level_leaderboard_entry,
        StuntEntries:[]level_leaderboard_entry
    ):widget =
        PrevLv := if (BoardLevel > 1) { BoardLevel - 1 } else { 1 }
        NextLv := BoardLevel + 1
        Lv := Tr(Lang, "NV", "LV")
        PrevBtn := MakeQuietButton("< {Lv} {PrevLv}", 0, 2, PrevLv, 1, 0.25)
        NextBtn := MakeQuietButton("{Lv} {NextLv} >", 0, 2, NextLv, 1, 0.75)
        if (FocusKind = 20):
            set PendingFocusWidget = option{NextBtn}
        else if (FocusKind = 21):
            set PendingFocusWidget = option{PrevBtn}

        SummaryCard := BuildPersonalRecordsSummary(Profile)

        PersonalNote := if (Rec := FindLevelRecord(Profile, RecordKeyBase + BoardLevel)?):
            Tr(Lang,
                "TU MARCA NV {BoardLevel}:  {FormatRaceTime(Rec.BestTimeSec)}  ·  ★ {GetMedalNameLoc(Lang, Rec.BestMedalTier)}  ·  {Rec.BestStuntScore} PTS",
                "YOUR BEST LV {BoardLevel}:  {FormatRaceTime(Rec.BestTimeSec)}  ·  ★ {GetMedalNameLoc(Lang, Rec.BestMedalTier)}  ·  {Rec.BestStuntScore} PTS")
        else:
            Tr(Lang, "Sin marca en NV {BoardLevel} — ¡cruza la Meta para ganar tu Medalla!", "No record on LV {BoardLevel} yet — cross the Finish to earn your Medal!")

        HeaderBar := WrapAccentCard(
            stack_box{
                Orientation := orientation.Vertical,
                Slots := array{
                    stack_box_slot{Widget := MakeHalfRow(PrevBtn, NextBtn), HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 6.0}},
                    stack_box_slot{
                        Widget := text_block{
                            DefaultText := GarageMsg(PersonalNote),
                            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.30),
                            DefaultTextSize := 14.5,
                            DefaultJustification := text_justification.Left
                        },
                        HorizontalAlignment := horizontal_alignment.Left
                    }
                }
            },
            MakeColorFromSRGB(0.07, 0.13, 0.22),
            MakeColorFromSRGB(0.16, 0.28, 0.44),
            MakeColorFromSRGB(1.0, 0.82, 0.18),
            12.0,
            8.0
        )

        var TimeSlots:[]stack_box_slot = array{
            stack_box_slot{
                Widget := text_block{
                    DefaultText := GarageMsg(Tr(Lang, "MEJORES TIEMPOS Y MEDALLAS · NV {BoardLevel}", "BEST TIMES & MEDALS · LV {BoardLevel}")),
                    DefaultTextColor := MakeColorFromSRGB(0.38, 0.90, 1.0),
                    DefaultTextSize := 15.0,
                    DefaultJustification := text_justification.Left
                },
                HorizontalAlignment := horizontal_alignment.Left,
                Padding := margin{Bottom := 10.0}
            }
        }
        if (TimeEntries.Length = 0):
            set TimeSlots += array{
                stack_box_slot{
                    Widget := text_block{
                        DefaultText := GarageMsg(Tr(Lang, "Sin registros aún en Nivel {BoardLevel}.", "No records yet on Level {BoardLevel}.")),
                        DefaultTextColor := MakeColorFromSRGB(0.62, 0.74, 0.86),
                        DefaultTextSize := 14.0,
                        DefaultJustification := text_justification.Left
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 6.0}
                }
            }
        else:
            for (Idx -> Entry : TimeEntries):
                RankNum := Idx + 1
                RowCol := if (RankNum = 1) { MakeColorFromSRGB(1.0, 0.86, 0.28) } else { MakeColorFromSRGB(0.92, 0.96, 1.0) }
                set TimeSlots += array{
                    stack_box_slot{
                        Widget := text_block{
                            DefaultText := BoardTimeRowMsg(RankNum, Entry.OwnerPlayer, FormatRaceTime(Entry.TimeSec), GetMedalTag(Entry.MedalTier), Entry.BikeLabel),
                            DefaultTextColor := RowCol,
                            DefaultTextSize := 14.0,
                            DefaultJustification := text_justification.Left
                        },
                        HorizontalAlignment := horizontal_alignment.Left,
                        Padding := margin{Bottom := 6.0}
                    }
                }

        TimePanel := WrapTopAccentCard(
            stack_box{Orientation := orientation.Vertical, Slots := TimeSlots},
            MakeColorFromSRGB(0.06, 0.11, 0.20),
            MakeColorFromSRGB(0.14, 0.26, 0.42),
            MakeColorFromSRGB(0.24, 0.82, 0.98),
            16.0,
            14.0
        )

        var StuntSlots:[]stack_box_slot = array{
            stack_box_slot{
                Widget := text_block{
                    DefaultText := GarageMsg(Tr(Lang, "MÁX. ACROBACIAS Y SALTOS · NV {BoardLevel}", "TOP STUNTS & JUMPS · LV {BoardLevel}")),
                    DefaultTextColor := MakeColorFromSRGB(1.0, 0.80, 0.22),
                    DefaultTextSize := 15.0,
                    DefaultJustification := text_justification.Left
                },
                HorizontalAlignment := horizontal_alignment.Left,
                Padding := margin{Bottom := 10.0}
            }
        }
        if (StuntEntries.Length = 0):
            set StuntSlots += array{
                stack_box_slot{
                    Widget := text_block{
                        DefaultText := GarageMsg(Tr(Lang, "Sin acrobacias aún en Nivel {BoardLevel}.", "No stunts yet on Level {BoardLevel}.")),
                        DefaultTextColor := MakeColorFromSRGB(0.62, 0.74, 0.86),
                        DefaultTextSize := 14.0,
                        DefaultJustification := text_justification.Left
                    },
                    HorizontalAlignment := horizontal_alignment.Left,
                    Padding := margin{Bottom := 6.0}
                }
            }
        else:
            for (Idx -> Entry : StuntEntries):
                RankNum := Idx + 1
                RowCol := if (RankNum = 1) { MakeColorFromSRGB(1.0, 0.86, 0.28) } else { MakeColorFromSRGB(0.92, 0.96, 1.0) }
                set StuntSlots += array{
                    stack_box_slot{
                        Widget := text_block{
                            DefaultText := BoardStuntRowMsg(RankNum, Entry.OwnerPlayer, Entry.StuntScore, Entry.RiderName),
                            DefaultTextColor := RowCol,
                            DefaultTextSize := 14.0,
                            DefaultJustification := text_justification.Left
                        },
                        HorizontalAlignment := horizontal_alignment.Left,
                        Padding := margin{Bottom := 6.0}
                    }
                }

        StuntPanel := WrapTopAccentCard(
            stack_box{Orientation := orientation.Vertical, Slots := StuntSlots},
            MakeColorFromSRGB(0.06, 0.11, 0.20),
            MakeColorFromSRGB(0.14, 0.26, 0.42),
            MakeColorFromSRGB(1.0, 0.76, 0.18),
            16.0,
            14.0
        )

        Columns := stack_box{
            Orientation := orientation.Horizontal,
            Slots := array{
                stack_box_slot{
                    Widget := TimePanel,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill,
                    Padding := margin{Right := 12.0}
                },
                stack_box_slot{
                    Widget := StuntPanel,
                    Distribution := option{1.0},
                    HorizontalAlignment := horizontal_alignment.Fill,
                    VerticalAlignment := vertical_alignment.Fill
                }
            }
        }

        stack_box{
            Orientation := orientation.Vertical,
            Slots := array{
                stack_box_slot{Widget := SummaryCard, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 10.0}},
                stack_box_slot{Widget := HeaderBar, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := 10.0}},
                stack_box_slot{Widget := Columns, HorizontalAlignment := horizontal_alignment.Fill}
            }
        }
