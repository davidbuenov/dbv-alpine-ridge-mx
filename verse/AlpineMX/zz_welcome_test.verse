# =============================================================================
# UEFNBootcampVerseProject — TEST ONLY: shows the welcome screen to every player
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Vehicles }
using { /UnrealEngine.com/Temporary/SpatialMath }

# X = along the road, Y = right, Z = up. A rider facing the road prints about 1 0 0.
ZzPrintView<public>(Char:fort_character):void =
    Look := Char.GetViewRotation().GetLocalForward()
    Seat := if (Char.GetVehicle[]) { "on the bike" } else { "on foot" }
    Print("ZZ VIEW {Look.X} {Look.Y} {Look.Z} {Seat}")

# true: the welcome screen and the showcase track open in every session, also with a profile that already has
# cleared stages. Delete this file and its uses before publishing 0.4.0.
ZzForceWelcome<public>:logic = false

# true: the welcome screen presses its own buttons (Sport, Dirt, Sport, PLAY), to check the camera without a player.
ZzAutoPlay<public>:logic = false

# true: presses PLAY and then shows the multiplayer cards with made-up results, to check them with one player.
ZzPreviewCards<public>:logic = false

ZzPressButtonsAsync<public>(Title:player_title_screen)<suspends>:void =
    Sleep(15.0)
    Print("ZZ SPORT")
    Title.HandleAction(14, 1)
    Sleep(8.0)
    Print("ZZ DIRT")
    Title.HandleAction(14, 0)
    Sleep(8.0)
    Print("ZZ SPORT AGAIN")
    Title.HandleAction(14, 1)
    Sleep(8.0)
    Print("ZZ PLAY")
    Title.HandleAction(15, 0)
