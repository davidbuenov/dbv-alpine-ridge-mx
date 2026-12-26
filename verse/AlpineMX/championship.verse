# =============================================================================
# UEFNBootcampVerseProject — Alpine MX multiplayer championship: points, overall standings and vote card
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

# Place of one player in the running cup (this session only, never saved). It stays when the player leaves.
cup_rider_entry<public> := class<unique>:
    Rider<public>:player
    var Points<public>:int = 0
    var StageWins<public>:int = 0
    var StagesFinished<public>:int = 0
    var TotalSec<public>:float = 0.0
    var StuntPoints<public>:int = 0
    # Points of the last stage, and place before it (0 = this is the first one).
    var LastPoints<public>:int = 0
    var PrevRank<public>:int = 0
    var HasLeft<public>:logic = false

# What a player asks for when changing cup, mode or tracks.
track_change<public> := struct:
    PackIdx<public>:int = 0
    IsShuffle<public>:logic = false
    # Makes new Freestyle tracks; false keeps the Freestyle tracks already made.
    IsNewShuffle<public>:logic = false
    LockMode<public>:logic = false
    ArchIdx<public>:int = 0
    StageLevel<public>:int = 1

# Point for the best stunts among the riders who finish a stage.
BestStuntsPoints<public>:int = 1

GetPlacePoints<public>(Place:int)<computes>:int =
    if (Place = 1):
        10
    else if (Place = 2):
        7
    else if (Place = 3):
        5
    else if (Place = 4):
        3
    else:
        0

# Order of the overall standings. Ties: stages won, stages finished, total time and stunt points.
IsAheadInCup<public>(A:cup_rider_entry, B:cup_rider_entry)<reads>:logic =
    if (A.Points <> B.Points):
        if (A.Points > B.Points) { true } else { false }
    else if (A.StageWins <> B.StageWins):
        if (A.StageWins > B.StageWins) { true } else { false }
    else if (A.StagesFinished <> B.StagesFinished):
        if (A.StagesFinished > B.StagesFinished) { true } else { false }
    else if (A.TotalSec <> B.TotalSec):
        if (A.TotalSec < B.TotalSec) { true } else { false }
    else if (A.StuntPoints > B.StuntPoints):
        true
    else:
        false

SortCupEntries<public>(Entries:[]cup_rider_entry)<transacts>:[]cup_rider_entry =
    var Sorted:[]cup_rider_entry = array{}
    for (Entry : Entries):
        var Before:[]cup_rider_entry = array{}
        var After:[]cup_rider_entry = array{}
        for (Other : Sorted):
            if (IsAheadInCup(Entry, Other)?):
                set After += array{Other}
            else:
                set Before += array{Other}
        set Sorted = Before + array{Entry} + After
    Sorted

# Card of a vote to change the track. The proposer (or whoever has voted) only sees the state.
vote_card<public> := class:
    OwnerPlayer<public>:player
    Title<public>:message
    Detail<public>:message
    # -1 = no vote yet, 0 = No, 1 = Yes.
    var Choice<public>:int = -1
    # Whoever asked for the vote gets a button to cancel it.
    var IsProposer<public>:logic = false
    var IsCancelled<public>:logic = false
    var ActiveCanvas<private>:?canvas = false
    var StatusText<private>:?text_block = false

    Show<public>():void =
        Close()
        if (PlayerUI := GetPlayerUI[OwnerPlayer]):
            NewStatus := text_block{
                DefaultTextColor := MakeColorFromSRGB(1.0, 0.84, 0.36),
                DefaultTextSize := 16.0,
                DefaultJustification := text_justification.Center
            }
            set StatusText = option{NewStatus}
            var Rows:[]stack_box_slot = array{
                MakeRow(text_block{
                    DefaultText := Title,
                    DefaultTextColor := MakeColorFromSRGB(0.96, 0.99, 1.0),
                    DefaultTextSize := 24.0,
                    DefaultJustification := text_justification.Center
                }),
                MakeRow(text_block{
                    DefaultText := Detail,
                    DefaultTextColor := MakeColorFromSRGB(0.70, 0.86, 0.96),
                    DefaultTextSize := 16.0,
                    DefaultJustification := text_justification.Center
                }),
                MakeRow(NewStatus)
            }
            CanVote := if (Choice < 0) { true } else { false }
            NoBtn := button_quiet{DefaultText := V_No}
            if (CanVote?):
                YesBtn := button_loud{DefaultText := V_Yes}
                YesBtn.OnClick().Subscribe(OnYes)
                NoBtn.OnClick().Subscribe(OnNo)
                set Rows += array{
                    MakeRow(stack_box{
                        Orientation := orientation.Horizontal,
                        Slots := array{
                            stack_box_slot{Padding := margin{Left := 12.0, Right := 12.0}, Widget := YesBtn},
                            stack_box_slot{Padding := margin{Left := 12.0, Right := 12.0}, Widget := NoBtn}
                        }
                    })
                }
            CancelBtn := button_quiet{DefaultText := V_VoteCancel}
            if (IsProposer?):
                CancelBtn.OnClick().Subscribe(OnCancel)
                set Rows += array{MakeRow(CancelBtn)}
            NewCanvas := canvas{
                Slots := array{
                    canvas_slot{
                        Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.16}, Maximum := vector2{X := 0.5, Y := 0.16}},
                        Offsets := margin{Left := 0.0, Top := 0.0},
                        Alignment := vector2{X := 0.5, Y := 0.0},
                        SizeToContent := true,
                        Widget := overlay{
                            Slots := array{
                                overlay_slot{
                                    HorizontalAlignment := horizontal_alignment.Fill,
                                    VerticalAlignment := vertical_alignment.Fill,
                                    Widget := color_block{DefaultColor := MakeColorFromSRGB(1.0, 0.82, 0.16), DefaultOpacity := 1.0}
                                },
                                overlay_slot{
                                    HorizontalAlignment := horizontal_alignment.Fill,
                                    VerticalAlignment := vertical_alignment.Fill,
                                    Padding := margin{Left := 3.0, Top := 3.0, Right := 3.0, Bottom := 3.0},
                                    Widget := color_block{DefaultColor := MakeColorFromSRGB(0.03, 0.06, 0.12), DefaultOpacity := 1.0}
                                },
                                overlay_slot{
                                    Padding := margin{Left := 34.0, Top := 18.0, Right := 34.0, Bottom := 18.0},
                                    Widget := stack_box{Orientation := orientation.Vertical, Slots := Rows}
                                }
                            }
                        }
                    }
                }
            }
            CardInput := if (CanVote? or IsProposer?) { ui_input_mode.All } else { ui_input_mode.None }
            PlayerUI.AddWidget(NewCanvas, player_ui_slot{ZOrder := 90, InputMode := CardInput})
            set ActiveCanvas = option{NewCanvas}
            # An accidental press keeps things as they are.
            if (CanVote?):
                PlayerUI.SetFocus(NoBtn)
            else if (IsProposer?):
                PlayerUI.SetFocus(CancelBtn)

    UpdateStatus<public>(YesCount:int, NeededCount:int):void =
        if (Status := StatusText?):
            Status.SetText(F_VoteCount(YesCount, NeededCount))

    Close<public>():void =
        if (OldCanvas := ActiveCanvas?, PlayerUI := GetPlayerUI[OwnerPlayer]):
            PlayerUI.RemoveWidget(OldCanvas)
        set ActiveCanvas = false
        set StatusText = false

    MakeRow<private>(Content:widget):stack_box_slot =
        stack_box_slot{
            HorizontalAlignment := horizontal_alignment.Center,
            Padding := margin{Top := 5.0, Bottom := 5.0},
            Widget := Content
        }

    OnCancel<private>(Msg:widget_message):void =
        set IsCancelled = true

    OnYes<private>(Msg:widget_message):void =
        Vote(1)

    OnNo<private>(Msg:widget_message):void =
        Vote(0)

    Vote<private>(NewChoice:int):void =
        if (Choice < 0):
            set Choice = NewChoice
            Show()
