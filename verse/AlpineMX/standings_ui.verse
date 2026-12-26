# =============================================================================
# UEFNBootcampVerseProject — Alpine MX borderless standings table (overall table and live timing tower)
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }

# One row of a standings table: a text per column.
table_line<public> := struct:
    Cells<public>:[]message
    IsViewer<public>:logic = false

# Podium of one stage: its rows and the line under them.
stage_standings<public> := struct:
    Lines<public>:[]table_line
    Footer<public>:message

# A row with its own background and columns of fixed width, so every row lines up.
standings_row<public> := class:
    Root<public>:overlay
    Bg<public>:color_block
    Texts<public>:[]text_block

    # The viewer's row is light with dark text; the others alternate two dark shades.
    Show<public>(Line:table_line, RowIdx:int):void =
        IsOdd := if (Rest := Mod[RowIdx, 2], Rest = 1) { true } else { false }
        BgColor := if (Line.IsViewer?):
            MakeColorFromSRGB(0.88, 0.90, 0.94)
        else if (IsOdd?):
            MakeColorFromSRGB(0.10, 0.14, 0.23)
        else:
            MakeColorFromSRGB(0.05, 0.08, 0.15)
        Bg.SetColor(BgColor)
        TextColor := if (Line.IsViewer?) { MakeColorFromSRGB(0.04, 0.06, 0.12) } else { MakeColorFromSRGB(0.96, 0.98, 1.0) }
        for (CellIdx -> Cell : Texts, Value := Line.Cells[CellIdx]):
            Cell.SetText(Value)
            Cell.SetTextColor(TextColor)
        Root.SetVisibility(widget_visibility.Visible)

# Widths of the columns, in order. The second column (the rider) is aligned to the left, the others are centred.
MakeStandingsRow<public>(Widths:[]float, Height:float, FontSize:float):standings_row =
    Texts := for (Width : Widths):
        text_block{
            DefaultText := Raw(""),
            DefaultTextColor := MakeColorFromSRGB(0.96, 0.98, 1.0),
            DefaultTextSize := FontSize
        }
    Columns := for (Idx -> Width : Widths, Cell := Texts[Idx]):
        stack_box_slot{
            Widget := overlay{
                Slots := array{
                    overlay_slot{Widget := color_block{DefaultOpacity := 0.0, DefaultDesiredSize := vector2{X := Width, Y := Height}}},
                    overlay_slot{
                        Widget := Cell,
                        HorizontalAlignment := if (Idx = 1) { horizontal_alignment.Left } else { horizontal_alignment.Center },
                        VerticalAlignment := vertical_alignment.Center
                    }
                }
            }
        }
    Background := color_block{DefaultColor := MakeColorFromSRGB(0.05, 0.08, 0.15), DefaultOpacity := 0.94}
    standings_row:
        Root := overlay:
            Slots := array:
                overlay_slot{Widget := Background, HorizontalAlignment := horizontal_alignment.Fill, VerticalAlignment := vertical_alignment.Fill}
                overlay_slot{Widget := stack_box{Orientation := orientation.Horizontal, Slots := Columns}}
        Bg := Background
        Texts := Texts

# Fixed number of rows; the ones without a line are collapsed.
standings_table<public> := class:
    Root<public>:stack_box
    Rows<public>:[]standings_row

    SetLines<public>(Lines:[]table_line):void =
        for (Idx -> Row : Rows):
            if (Line := Lines[Idx]):
                Row.Show(Line, Idx)
            else:
                Row.Root.SetVisibility(widget_visibility.Collapsed)
        Root.SetVisibility(if (Lines.Length > 0) { widget_visibility.Visible } else { widget_visibility.Collapsed })

    Hide<public>():void =
        Root.SetVisibility(widget_visibility.Collapsed)

# Header is optional (empty array = no header row). It keeps its titles for the whole session.
MakeStandingsTable<public>(Header:[]message, Widths:[]float, RowCount:int, Height:float, FontSize:float):standings_table =
    Rows := for (Idx := 1..RowCount):
        MakeStandingsRow(Widths, Height, FontSize)
    var Slots:[]stack_box_slot = array{}
    if (Header.Length > 0):
        HeaderRow := MakeStandingsRow(Widths, Height * 0.65, FontSize * 0.6)
        HeaderRow.Show(table_line{Cells := Header}, 0)
        set Slots += array{stack_box_slot{Widget := HeaderRow.Root}}
    for (Row : Rows):
        set Slots += array{stack_box_slot{Widget := Row.Root, Padding := margin{Top := 2.0}}}
    Box := stack_box{Orientation := orientation.Vertical, Slots := Slots}
    Box.SetVisibility(widget_visibility.Collapsed)
    standings_table{Root := Box, Rows := Rows}
