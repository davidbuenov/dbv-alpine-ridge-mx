# =============================================================================
# UEFNBootcampVerseProject — Catmull-Rom spline math and modular alpine stages
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Verse.org/SpatialMath }

# Surface and gameplay role of each spline segment along the alpine stage.
track_zone_type<public> := enum:
    Dirt
    Ramp
    JumpGap
    Landing
    PrecisionBridge
    WoodDeck
    Whoops
    BalanceLog
    SteelBeam
    VerticalLoop
    # Spiral: low side walls and no support piers (they would cross the turn below).
    Spiral
    IceTunnel
    # Forest: dirt path at ground level with snow banks on both sides and no piers.
    Forest
    Origin
    Finish

# Primary road surface PBR theme selected per stage archetype and difficulty.
track_surface_type<public> := enum:
    Dirt
    SnowTrack
    Asphalt
    Gravel

# Procedural stage archetype defining elevation profile, obstacle mix, camera mode, and soil.
track_archetype<public> := enum:
    AlpineRidge
    SkiJumping
    AlpineTrials
    AlpineGrandPrix
    GlacierDescent
    MountainPass
    SkyBridges
    WhoopsCanyon
    AlpineForest

# Official Fortnite Racetrack Gallery modular road block kinds for AlpineGrandPrix stages.
modular_road_piece_kind<public> := enum:
    Straight4x1
    Bridge4x1
    SLeft
    SRight
    RampUp
    RampLanding
    Finishline1x1

# Placement descriptor for a single modular Fortnite road prop along an AlpineGrandPrix stage.
modular_road_piece_data<public> := struct<computes>:
    Kind<public>:modular_road_piece_kind = modular_road_piece_kind.Straight4x1
    Position<public>:vector3 = vector3{}
    YawRad<public>:float = 1.5707963
    ScaleVal<public>:float = 0.5

# Co-driver hazard callout category displayed ahead of critical features.
track_callout_kind<public> := enum:
    None
    BigJump
    SkiJump
    StepUp
    StepDown
    Whoops
    NarrowBridge
    Hairpin
    Fork
    TrialsObstacle
    Finish

# Control point defining position, deck width, curve banking, and zone type.
spline_control_point<public> := struct<computes>:
    Position<public>:vector3 = vector3{}
    WidthCm<public>:float = 850.0
    BankRad<public>:float = 0.0
    Zone<public>:track_zone_type = track_zone_type.Dirt

# Checkpoint metadata emitted by the generator for respawn and race progress.
track_checkpoint_data<public> := struct<computes>:
    Index<public>:int = 0
    Position<public>:vector3 = vector3{}
    YawRad<public>:float = 0.0
    ForwardDir<public>:vector3 = vector3{Forward := 1.0, Left := 0.0, Up := 0.0}
    DistanceCm<public>:float = 0.0

# Co-driver callout trigger placed along the stage for live HUD anticipation.
track_callout_data<public> := struct<computes>:
    Kind<public>:track_callout_kind = track_callout_kind.None
    ForwardCm<public>:float = 0.0
    Position<public>:vector3 = vector3{}
    Label<public>:string = ""
    Detail<public>:string = ""

# Ski Jumping ramp & landing hill metadata for live flight distance & landing scoring.
ski_jump_zone_data<public> := struct<computes>:
    Index<public>:int = 0
    TakeoffPos<public>:vector3 = vector3{}
    LandingStartF<public>:float = 0.0
    LandingEndF<public>:float = 0.0
    LandingStartUp<public>:float = 1500.0
    LandingEndUp<public>:float = 1300.0
    CenterLeftCm<public>:float = 0.0
    # Minimum takeoff speed (cm/s) the chute gives from AssistStartF on; 0 = no help.
    AssistSpeedCm<public>:float = 0.0
    AssistStartF<public>:float = 0.0
    Label<public>:string = "SALTO SKI JUMP"

# Vertical 360-degree stunt loop descriptor for AlpineTrials 2.5D stages.
trials_loop_data<public> := struct<computes>:
    CenterForward<public>:float = 0.0
    BaseUp<public>:float = 1800.0
    RadiusCm<public>:float = 680.0
    EntryLeftCm<public>:float = -175.0
    ExitLeftCm<public>:float = 175.0
    BoostStartF<public>:float = 0.0
    BoostEndF<public>:float = 0.0

# Obstacle families: moving ones (Trials 2.5D and giant seesaws) and fixed rocks. A Platform with no MoveBy stays still.
trials_mover_kind<public> := enum:
    Seesaw
    Platform
    RollerLog
    Rock

# Moving obstacle descriptor: TopCenter is the center of its riding surface in the start pose
# (for RollerLog, the center of the rotation axis).
trials_mover_data<public> := struct<computes>:
    Kind<public>:trials_mover_kind = trials_mover_kind.Platform
    TopCenter<public>:vector3 = vector3{}
    LengthCm<public>:float = 800.0
    WidthCm<public>:float = 420.0
    # Platform: displacement between its two stops, seconds per trip and seconds waiting at each stop.
    # Moving pieces push the bike when they hit it but do NOT carry it sideways (tested in session).
    MoveBy<public>:vector3 = vector3{}
    MoveSeconds<public>:float = 2.8
    PauseSeconds<public>:float = 1.6
    # RollerLog: spin sense (+1 top moves forward, -1 backward) and distance from its center to the axis.
    SpinSign<public>:float = 1.0
    OffAxisCm<public>:float = 0.0

# Complete deterministic procedural stage descriptor for (Seed, DifficultyLevel, Mode).
generated_track_data<public> := struct<computes>:
    Seed<public>:int = 1
    DifficultyLevel<public>:int = 1
    Archetype<public>:track_archetype = track_archetype.AlpineRidge
    ArchetypeName<public>:string = "CRESTA ALPINA"
    SurfaceType<public>:track_surface_type = track_surface_type.Dirt
    SurfaceName<public>:string = "TIERRA ALPINA"
    ControlPoints<public>:[]spline_control_point = array{}
    ForkControlPoints<public>:[]spline_control_point = array{}
    ForkSplitPosition<public>:vector3 = vector3{}
    HasFork<public>:logic = false
    ModularRoadPieces<public>:[]modular_road_piece_data = array{}
    Checkpoints<public>:[]track_checkpoint_data = array{}
    Callouts<public>:[]track_callout_data = array{}
    SkiJumpZones<public>:[]ski_jump_zone_data = array{}
    # First track of new players: forest path up to ShowcaseForestEndCm, high road after that.
    IsShowcase<public>:logic = false
    VerticalLoops<public>:[]trials_loop_data = array{}
    TrialsMovers<public>:[]trials_mover_data = array{}
    FinishPosition<public>:vector3 = vector3{}
    FinishYawRad<public>:float = 0.0
    TotalLengthCm<public>:float = 0.0
    StageParTimeSec<public>:float = 72.0
    # 0.0 (easiest) .. 1.0 (hardest), from the level and the cup.
    LevelFactor<public>:float = 0.0
    MinForwardCm<public>:float = 800.0
    MaxForwardCm<public>:float = 96000.0
    MaxAbsLeftCm<public>:float = 5800.0

# Converts an int to float using Verse's int*float multiplication rule.
IntToFloat<public>(Value:int)<computes>:float =
    Value * 1.0

ClampFloat<public>(Value:float, MinVal:float, MaxVal:float)<computes>:float =
    if (Value < MinVal):
        MinVal
    else if (Value > MaxVal):
        MaxVal
    else:
        Value

LerpFloat<public>(A:float, B:float, T:float)<computes>:float =
    A + (B - A) * T

SmoothStepFloat<public>(T:float)<computes>:float =
    C := ClampFloat(T, 0.0, 1.0)
    C * C * (3.0 - 2.0 * C)

# Deterministic LCG PRNG step returning (NextState, ValueInRange).
NextRandomRange<public>(State:int, MinVal:float, MaxVal:float)<computes>:tuple(int, float) =
    RawState := Abs(State * 1103515245 + 12345)
    NextState := if (M := Mod[RawState, 2147483647]):
        M
    else:
        1
    UnitVal := IntToFloat(NextState) / 2147483647.0
    (NextState, LerpFloat(MinVal, MaxVal, UnitVal))

# Standard uniform Catmull-Rom cubic spline evaluation at T in [0.0, 1.0].
EvaluateCatmullRom<public>(P0:vector3, P1:vector3, P2:vector3, P3:vector3, T:float)<computes>:vector3 =
    T2 := T * T
    T3 := T2 * T
    F := 0.5 * (
        (2.0 * P1.Forward) +
        (-P0.Forward + P2.Forward) * T +
        (2.0 * P0.Forward - 5.0 * P1.Forward + 4.0 * P2.Forward - P3.Forward) * T2 +
        (-P0.Forward + 3.0 * P1.Forward - 3.0 * P2.Forward + P3.Forward) * T3
    )
    L := 0.5 * (
        (2.0 * P1.Left) +
        (-P0.Left + P2.Left) * T +
        (2.0 * P0.Left - 5.0 * P1.Left + 4.0 * P2.Left - P3.Left) * T2 +
        (-P0.Left + 3.0 * P1.Left - 3.0 * P2.Left + P3.Left) * T3
    )
    U := 0.5 * (
        (2.0 * P1.Up) +
        (-P0.Up + P2.Up) * T +
        (2.0 * P0.Up - 5.0 * P1.Up + 4.0 * P2.Up - P3.Up) * T2 +
        (-P0.Up + 3.0 * P1.Up - 3.0 * P2.Up + P3.Up) * T3
    )
    vector3{Forward := F, Left := L, Up := U}

# Analytical first derivative (tangent vector) of the Catmull-Rom spline at T.
EvaluateCatmullRomTangent<public>(P0:vector3, P1:vector3, P2:vector3, P3:vector3, T:float)<computes>:vector3 =
    T2 := T * T
    DF := 0.5 * (
        (-P0.Forward + P2.Forward) +
        2.0 * (2.0 * P0.Forward - 5.0 * P1.Forward + 4.0 * P2.Forward - P3.Forward) * T +
        3.0 * (-P0.Forward + 3.0 * P1.Forward - 3.0 * P2.Forward + P3.Forward) * T2
    )
    DL := 0.5 * (
        (-P0.Left + P2.Left) +
        2.0 * (2.0 * P0.Left - 5.0 * P1.Left + 4.0 * P2.Left - P3.Left) * T +
        3.0 * (-P0.Left + 3.0 * P1.Left - 3.0 * P2.Left + P3.Left) * T2
    )
    DU := 0.5 * (
        (-P0.Up + P2.Up) +
        2.0 * (2.0 * P0.Up - 5.0 * P1.Up + 4.0 * P2.Up - P3.Up) * T +
        3.0 * (-P0.Up + 3.0 * P1.Up - 3.0 * P2.Up + P3.Up) * T2
    )
    vector3{Forward := DF, Left := DL, Up := DU}

VectorLength<public>(V:vector3)<reads>:float =
    Sqrt(V.Forward * V.Forward + V.Left * V.Left + V.Up * V.Up)

VectorDistance<public>(A:vector3, B:vector3)<reads>:float =
    VectorLength(vector3{
        Forward := B.Forward - A.Forward,
        Left := B.Left - A.Left,
        Up := B.Up - A.Up
    })

NormalizeOrForward<public>(V:vector3)<reads>:vector3 =
    Len := VectorLength(V)
    if (Len > 0.0001):
        vector3{Forward := V.Forward / Len, Left := V.Left / Len, Up := V.Up / Len}
    else:
        vector3{Forward := 1.0, Left := 0.0, Up := 0.0}

# Computes horizontal YawRad (right-handed about Down) from a horizontal LUF direction.
ComputeYawFromHorizontalDir<public>(Dir:vector3)<reads>:float =
    Horiz := NormalizeOrForward(vector3{Forward := Dir.Forward, Left := Dir.Left, Up := 0.0})
    ArcTan(-Horiz.Left, Horiz.Forward)

# Builds a guaranteed sign-exact up-stabilized rotation whose local +Forward
# aligns exactly with Dir and applies banking roll around local Forward.
# Identity check: (1, 0, 0) * FullRot == Normalize(Dir).
MakeDirectionRotation<public>(Dir:vector3, BankRad:float)<reads>:rotation =
    UnitDir := NormalizeOrForward(Dir)
    HorizLen := Sqrt(UnitDir.Forward * UnitDir.Forward + UnitDir.Left * UnitDir.Left)
    HorizUnit := if (HorizLen > 0.0001):
        vector3{Forward := UnitDir.Forward / HorizLen, Left := UnitDir.Left / HorizLen, Up := 0.0}
    else:
        vector3{Forward := 1.0, Left := 0.0, Up := 0.0}

    WorldForward := vector3{Forward := 1.0, Left := 0.0, Up := 0.0}
    ClampedBank := ClampFloat(BankRad, -0.35, 0.35)
    BankRot := MakeRotationFromEulerRadians(0.0, 0.0, ClampedBank)
    YawRot := MakeShortestRotationBetween(WorldForward, HorizUnit)
    PitchRot := MakeShortestRotationBetween(HorizUnit, UnitDir)
    (BankRot * YawRot) * PitchRot

# Builds a horizontal yaw-only rotation aligning +Forward with YawRad (about Down).
MakeFlatYawRotation<public>(YawRad:float)<reads>:rotation =
    MakeRotationFromYawPitchRollRadians(YawRad, 0.0, 0.0)

# Builds a horizontal yaw-only rotation aligning +Forward directly with a LUF direction vector.
MakeHorizontalDirectionRotation<public>(Dir:vector3)<reads>:rotation =
    MakeDirectionRotation(vector3{Forward := Dir.Forward, Left := Dir.Left, Up := 0.0}, 0.0)

# Returns the rotated LocalUp axis directly from the engine rotation operator.
GetRotatedUp<public>(Rot:rotation)<reads>:vector3 =
    vector3{Forward := 0.0, Left := 0.0, Up := 1.0} * Rot

# Returns the rotated LocalLeft axis directly from the engine rotation operator.
GetRotatedLeft<public>(Rot:rotation)<reads>:vector3 =
    vector3{Forward := 0.0, Left := 1.0, Up := 0.0} * Rot

# Builds a transform for MyBox (100x100x100 cm, bottom-center pivot at Up=0)
# spanning cleanly from StartPos to EndPos so consecutive top faces meet flush
# at every seam without steps or catching lips.
MakeChordSlabTransform<public>(
    StartPos:vector3,
    EndPos:vector3,
    BankRad:float,
    WidthCm:float,
    ThicknessCm:float,
    ExtraOverlapCm:float
)<reads>:transform =
    Chord := vector3{
        Forward := EndPos.Forward - StartPos.Forward,
        Left := EndPos.Left - StartPos.Left,
        Up := EndPos.Up - StartPos.Up
    }
    ChordLen := VectorLength(Chord)
    SafeLen := if (ChordLen < 20.0) { 20.0 } else { ChordLen + ExtraOverlapCm }
    MidTop := vector3{
        Forward := 0.5 * (StartPos.Forward + EndPos.Forward),
        Left := 0.5 * (StartPos.Left + EndPos.Left),
        Up := 0.5 * (StartPos.Up + EndPos.Up)
    }
    Rot := MakeDirectionRotation(Chord, BankRad)
    LocalUp := GetRotatedUp(Rot)
    SlabOrigin := vector3{
        Forward := MidTop.Forward - LocalUp.Forward * ThicknessCm,
        Left := MidTop.Left - LocalUp.Left * ThicknessCm,
        Up := MidTop.Up - LocalUp.Up * ThicknessCm
    }
    transform{
        Translation := SlabOrigin,
        Rotation := Rot,
        Scale := vector3{
            Forward := SafeLen / 100.0,
            Left := WidthCm / 100.0,
            Up := ThicknessCm / 100.0
        }
    }

# Builds a vertical granite support pier extending from ValleyFloorUp up to TopAnchor.
MakeSupportPierTransform<public>(
    TopAnchor:vector3,
    Dir:vector3,
    PierWidthCm:float,
    ValleyFloorUp:float
)<reads>:transform =
    HeightCm := ClampFloat(TopAnchor.Up - ValleyFloorUp, 100.0, 9500.0)
    BasePos := vector3{
        Forward := TopAnchor.Forward,
        Left := TopAnchor.Left,
        Up := TopAnchor.Up - HeightCm
    }
    HorizDir := vector3{Forward := Dir.Forward, Left := Dir.Left, Up := 0.0}
    Rot := MakeDirectionRotation(HorizDir, 0.0)
    transform{
        Translation := BasePos,
        Rotation := Rot,
        Scale := vector3{
            Forward := PierWidthCm / 100.0,
            Left := PierWidthCm / 100.0,
            Up := HeightCm / 100.0
        }
    }

# Number of game modes in the catalog (also the length of the Arcade Mix cycle).
ArchetypeCount<public>:int = 9

# Maps an archetype enum cleanly to its 0..8 catalog index.
GetArchetypeIndex<public>(Arch:track_archetype)<computes>:int =
    case (Arch):
        track_archetype.AlpineRidge => 0
        track_archetype.SkiJumping => 1
        track_archetype.AlpineTrials => 2
        track_archetype.AlpineGrandPrix => 3
        track_archetype.GlacierDescent => 4
        track_archetype.MountainPass => 5
        track_archetype.SkyBridges => 6
        track_archetype.WhoopsCanyon => 7
        track_archetype.AlpineForest => 8

# Maps a 0..8 catalog index cleanly back to its track_archetype enum.
GetArchetypeFromIndex<public>(Idx:int)<computes>:track_archetype =
    if (Idx = 1):
        track_archetype.SkiJumping
    else if (Idx = 2):
        track_archetype.AlpineTrials
    else if (Idx = 3):
        track_archetype.AlpineGrandPrix
    else if (Idx = 4):
        track_archetype.GlacierDescent
    else if (Idx = 5):
        track_archetype.MountainPass
    else if (Idx = 6):
        track_archetype.SkyBridges
    else if (Idx = 7):
        track_archetype.WhoopsCanyon
    else if (Idx = 8):
        track_archetype.AlpineForest
    else:
        track_archetype.AlpineRidge

# Short UI button label for the Mode Selector (indices 0..8).
GetArchetypeCatalogName<public>(Idx:int)<computes>:string =
    if (Idx = 1):
        "SKI JUMPING ALPINO"
    else if (Idx = 2):
        "TRIALS ALPINO 2.5D ★"
    else if (Idx = 3):
        "GRAND PRIX ALPINO"
    else if (Idx = 4):
        "DESCENSO GLACIAR"
    else if (Idx = 5):
        "PUERTO DE MONTAÑA"
    else if (Idx = 6):
        "PUENTES DEL ABISMO"
    else if (Idx = 7):
        "CAÑÓN DE WHOOPS"
    else if (Idx = 8):
        "BOSQUE ALPINO"
    else:
        "CRESTA ALPINA"

# Concise gameplay flavor tag shown under each archetype in the Mode Selector.
GetArchetypeCatalogTag<public>(Idx:int)<computes>:string =
    if (Idx = 1):
        "Trampolines gigantes · vuelos largos y aterrizaje"
    else if (Idx = 2):
        "Cámara lateral 78° · escalones y obstáculos 2.5D"
    else if (Idx = 3):
        "Asfalto modular rápido · chicanes y puentes"
    else if (Idx = 4):
        "Bajada veloz en nieve · saltos step-down"
    else if (Idx = 5):
        "Horquillas peraltadas · subida técnica en asfalto"
    else if (Idx = 6):
        "Puentes estrechos de madera sobre el abismo"
    else if (Idx = 7):
        "Olas rítmicas (whoops) y encadenado de saltos"
    else if (Idx = 8):
        "Camino a ras de suelo entre los árboles del valle"
    else:
        "Clásico alpino equilibrado · saltos y curvas"

# Seed of the showcase track (first race of a new player). No cup or shuffle uses negative seeds.
ShowcaseTrackSeed<public>:int = -40

# From this Forward on, the showcase track is above the trees and falls work as in the high tracks.
ShowcaseForestEndCm<public>:float = 45200.0

# Mutable builder helper assembling modular alpine motocross sections cleanly.
alpine_stage_builder := class:
    SafeLevel:int
    LevelFactor:float
    WidthScale:float
    BaseWidth:float
    BridgeWidth:float
    LandingWidth:float
    CurveAmp:float
    ElevSwing:float
    JumpKickRise:float
    JumpGapSpan:float
    MaxBank:float
    TurnSign:float

    var RngState:int = 17
    var Points:[]spline_control_point = array{}
    var ForkPoints:[]spline_control_point = array{}
    var ForkSplitPos:vector3 = vector3{}
    var HasFork:logic = false
    var ModularPieces:[]modular_road_piece_data = array{}
    var Checkpoints:[]track_checkpoint_data = array{}
    var Callouts:[]track_callout_data = array{}
    var SkiJumpZones:[]ski_jump_zone_data = array{}
    var VerticalLoops:[]trials_loop_data = array{}
    var TrialsMovers:[]trials_mover_data = array{}
    # Width of the decks around moving pieces (460 in Trials, wider in the 3D modes).
    var MoverDeckWidth:float = 460.0
    var CurF:float = 700.0
    var CurL:float = 0.0
    var CurU:float = 1500.0
    var ApproxDist:float = 0.0
    var CheckpointIdx:int = 1
    var SkiJumpIdx:int = 1
    # Highest checkpoint deck. Ski Jumping raises it for its tower.
    var MaxCheckpointUp:float = 4100.0
    var MaxAbsLeftSeen:float = 1800.0

    RollRange(MinVal:float, MaxVal:float)<transacts>:float =
        Res := NextRandomRange(RngState, MinVal, MaxVal)
        set RngState = Res(0)
        Res(1)

    RollInt(MaxExclusive:int)<transacts>:int =
        if (MaxExclusive <= 1):
            return 0
        RawRoll := RollRange(0.0, IntToFloat(MaxExclusive))
        if (Idx := Floor[RawRoll]):
            if (Idx < 0) { 0 } else if (Idx >= MaxExclusive) { MaxExclusive - 1 } else { Idx }
        else:
            0

    RecordLeftExtent(ValL:float)<transacts>:void =
        AbsL := Abs(ValL)
        if (AbsL > MaxAbsLeftSeen):
            set MaxAbsLeftSeen = AbsL

    AppendPoint(Pos:vector3, WidthCm:float, BankRad:float, Zone:track_zone_type)<transacts>:void =
        StepDist := if (PrevPt := Points[Points.Length - 1]):
            VectorDistance(PrevPt.Position, Pos)
        else:
            0.0
        set ApproxDist += StepDist
        set CurF = Pos.Forward
        set CurL = Pos.Left
        set CurU = Pos.Up
        RecordLeftExtent(Pos.Left)
        set Points += array{
            spline_control_point{
                Position := Pos,
                WidthCm := WidthCm,
                BankRad := BankRad,
                Zone := Zone
            }
        }

    AddCallout(Kind:track_callout_kind, AtPos:vector3, Label:string, Detail:string)<transacts>:void =
        set Callouts += array{
            track_callout_data{
                Kind := Kind,
                ForwardCm := AtPos.Forward,
                Position := AtPos,
                Label := Label,
                Detail := Detail
            }
        }

    # Emits a guaranteed ~22 m flat, straight, wide safety zone (BankRad = 0) around a checkpoint
    # and computes its exact outgoing horizontal tangent ForwardDir & YawRad.
    AddSafeCheckpoint()<transacts>:void =
        SafeCpWidth := if (BaseWidth + 140.0 > 920.0) { BaseWidth + 140.0 } else { 920.0 }
        FlatU := ClampFloat(CurU, 1300.0, MaxCheckpointUp)
        FlatL := ClampFloat(CurL, -5400.0, 5400.0)

        # Entry anchor stabilizing lateral & banking curvature into a flat runway
        PIn := vector3{Forward := CurF + 1000.0, Left := FlatL, Up := FlatU}
        AppendPoint(PIn, SafeCpWidth, 0.0, track_zone_type.Dirt)

        # Checkpoint center (+10 m straight flat)
        PCp := vector3{Forward := CurF + 1000.0, Left := FlatL, Up := FlatU}
        AppendPoint(PCp, SafeCpWidth, 0.0, track_zone_type.Dirt)
        CpDist := ApproxDist

        # Exit straight flat runout (+12 m straight flat -> 22 m total straight safe zone)
        POut := vector3{Forward := CurF + 1200.0, Left := FlatL, Up := FlatU}
        AppendPoint(POut, SafeCpWidth, 0.0, track_zone_type.Dirt)

        OutDir := NormalizeOrForward(vector3{
            Forward := POut.Forward - PCp.Forward,
            Left := POut.Left - PCp.Left,
            Up := 0.0
        })
        CpYaw := ComputeYawFromHorizontalDir(OutDir)

        set Checkpoints += array{
            track_checkpoint_data{
                Index := CheckpointIdx,
                Position := PCp,
                YawRad := CpYaw,
                ForwardDir := OutDir,
                DistanceCm := CpDist
            }
        }
        set CheckpointIdx += 1

    # Flat straight 16 m guided checkpoint platform locked at Left=0 for AlpineTrials 2.5D stages.
    AddTrialsSafeCheckpoint()<transacts>:void =
        TrialsCpWidth := 480.0
        FlatU := ClampFloat(CurU, 1500.0, 3900.0)
        PIn := vector3{Forward := CurF + 750.0, Left := 0.0, Up := FlatU}
        AppendPoint(PIn, TrialsCpWidth, 0.0, track_zone_type.WoodDeck)

        PCp := vector3{Forward := CurF + 750.0, Left := 0.0, Up := FlatU}
        AppendPoint(PCp, TrialsCpWidth, 0.0, track_zone_type.WoodDeck)
        CpDist := ApproxDist

        POut := vector3{Forward := CurF + 850.0, Left := 0.0, Up := FlatU}
        AppendPoint(POut, TrialsCpWidth, 0.0, track_zone_type.WoodDeck)

        set Checkpoints += array{
            track_checkpoint_data{
                Index := CheckpointIdx,
                Position := PCp,
                YawRad := 0.0,
                ForwardDir := vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
                DistanceCm := CpDist
            }
        }
        set CheckpointIdx += 1

    # Opening straight Alpine Village Launch Street running flush at Z=1500
    # right between the cozy mountain cabins, tirewalls, streetlights, and straight
    # through the Ice House Hut B archway (X = 4363..5054, Y = 0, Z = 1500),
    # followed by a warm timber plank deck exiting the village.
    AddOriginCorridor()<transacts>:void =
        VillageWidth := ClampFloat(BaseWidth, 760.0, 900.0)
        IceArchWidth := 560.0
        set Points += array{
            spline_control_point{
                Position := vector3{Forward := 500.0, Left := 0.0, Up := 1500.0},
                WidthCm := VillageWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 800.0, Left := 0.0, Up := 1500.0},
                WidthCm := VillageWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 2400.0, Left := 0.0, Up := 1500.0},
                WidthCm := VillageWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 3800.0, Left := 0.0, Up := 1500.0},
                WidthCm := IceArchWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            },
            spline_control_point{
                Position := vector3{Forward := 5500.0, Left := 0.0, Up := 1500.0},
                WidthCm := IceArchWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            },
            spline_control_point{
                Position := vector3{Forward := 7200.0, Left := 0.0, Up := 1510.0},
                WidthCm := BaseWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Dirt
            }
        }
        set CurF = 7200.0
        set CurL = 0.0
        set CurU = 1510.0
        set ApproxDist = 6400.0

    # Guided straight launch corridor for AlpineTrials 2.5D: runs flush through the Village & Ice House
    # and climbs straight up onto the elevated Trials obstacle deck (Left = 0 throughout).
    AddTrialsOriginCorridor()<transacts>:void =
        TrialsWidth := 480.0
        set Points += array{
            spline_control_point{
                Position := vector3{Forward := 500.0, Left := 0.0, Up := 1500.0},
                WidthCm := 780.0,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 800.0, Left := 0.0, Up := 1500.0},
                WidthCm := 660.0,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 2400.0, Left := 0.0, Up := 1500.0},
                WidthCm := TrialsWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            },
            spline_control_point{
                Position := vector3{Forward := 3800.0, Left := 0.0, Up := 1500.0},
                WidthCm := TrialsWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            },
            spline_control_point{
                Position := vector3{Forward := 5500.0, Left := 0.0, Up := 1500.0},
                WidthCm := TrialsWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            },
            spline_control_point{
                Position := vector3{Forward := 6900.0, Left := 0.0, Up := 1720.0},
                WidthCm := TrialsWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Ramp
            },
            spline_control_point{
                Position := vector3{Forward := 8200.0, Left := 0.0, Up := 1920.0},
                WidthCm := TrialsWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            }
        }
        set CurF = 8200.0
        set CurL = 0.0
        set CurU = 1920.0
        set ApproxDist = 7550.0

    # Longitudinal round pine logs laid lengthwise along +Forward (NO side guardrails!).
    # Riders must carefully balance the bike along the narrow 135 cm timber spine across three elevation steps.
    AddTrialsLogBalanceSection()<transacts>:void =
        TrialsWidth := 460.0
        LogWidth := 135.0
        CallPos := vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, "TRONCOS LONGITUDINALES", "¡SIN BARANDILLAS! Equilibrio fino sobre los troncos")

        # Approach funnel narrowing cleanly onto Log 1
        AppendPoint(vector3{Forward := CurF + 900.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := CurF + 650.0, Left := 0.0, Up := CurU}, LogWidth, 0.0, track_zone_type.BalanceLog)

        # Log 1: 14 m horizontal suspended balance log over open drop
        AppendPoint(vector3{Forward := CurF + 700.0, Left := 0.0, Up := CurU}, LogWidth, 0.0, track_zone_type.BalanceLog)
        AppendPoint(vector3{Forward := CurF + 700.0, Left := 0.0, Up := CurU}, LogWidth, 0.0, track_zone_type.BalanceLog)

        # Brief step-up transition onto Log 2 (inclined longitudinal timber beam)
        Log2Up := ClampFloat(CurU + 185.0, 1650.0, 3650.0)
        AppendPoint(vector3{Forward := CurF + 600.0, Left := 0.0, Up := CurU + 80.0}, LogWidth, 0.0, track_zone_type.BalanceLog)
        AppendPoint(vector3{Forward := CurF + 750.0, Left := 0.0, Up := Log2Up}, LogWidth, 0.0, track_zone_type.BalanceLog)
        AppendPoint(vector3{Forward := CurF + 750.0, Left := 0.0, Up := Log2Up}, LogWidth, 0.0, track_zone_type.BalanceLog)

        # Crisp drop-off onto Log 3 (declining narrow pine log)
        Log3Up := ClampFloat(Log2Up - 160.0, 1550.0, 3550.0)
        AppendPoint(vector3{Forward := CurF + 700.0, Left := 0.0, Up := Log3Up}, LogWidth, 0.0, track_zone_type.BalanceLog)
        AppendPoint(vector3{Forward := CurF + 750.0, Left := 0.0, Up := Log3Up - 60.0}, LogWidth, 0.0, track_zone_type.BalanceLog)

        # Safe catch deck after clearing the 3 longitudinal balance logs
        AppendPoint(vector3{Forward := CurF + 850.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

    # Full 360-degree vertical helical stunt loop (R = 5.4 m, 10.8 m tall!) requiring real speed + Nitro skill.
    # Dead-straight entry & exit anchors overlap the ring base by 35 cm so there is ZERO gap or lateral twist!
    AddTrialsVerticalLoopSection()<transacts>:void =
        TrialsWidth := 460.0
        LoopRadius := 540.0
        EntryL := -175.0
        ExitL := 175.0
        BaseU := ClampFloat(CurU, 1650.0, 2900.0)

        CallPos := vector3{Forward := CurF + 400.0, Left := 0.0, Up := BaseU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, "LOOPING VERTICAL 360°", "¡COGE CARRERILLA + NITRO! Sin velocidad te quedarás a medias")

        # High-speed straight boost runway easing cleanly to EntryL (-175 cm) well before the loop base
        BoostStart := CurF + 400.0
        AppendPoint(vector3{Forward := CurF + 950.0, Left := EntryL * 0.5, Up := BaseU}, TrialsWidth, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 1150.0, Left := EntryL, Up := BaseU}, 320.0, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 900.0, Left := EntryL, Up := BaseU}, 320.0, 0.0, track_zone_type.Ramp)

        # Loop base center (VerticalLoop zone skips flat spline slabs to exit anchor while 360° ring is built!)
        LoopCenterF := CurF + 620.0
        AppendPoint(vector3{Forward := LoopCenterF + 30.0, Left := EntryL, Up := BaseU}, 320.0, 0.0, track_zone_type.VerticalLoop)

        # Exit anchor overlaps the 360° ring exit (-35 cm) and runs straight before easing back to Left = 0
        AppendPoint(vector3{Forward := LoopCenterF - 35.0, Left := ExitL, Up := BaseU}, 320.0, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := LoopCenterF + 420.0, Left := ExitL, Up := BaseU}, 320.0, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := LoopCenterF + 1350.0, Left := ExitL * 0.45, Up := BaseU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := LoopCenterF + 2250.0, Left := 0.0, Up := BaseU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

        set VerticalLoops += array{
            trials_loop_data{
                CenterForward := LoopCenterF,
                BaseUp := BaseU,
                RadiusCm := LoopRadius,
                EntryLeftCm := EntryL,
                ExitLeftCm := ExitL,
                BoostStartF := BoostStart,
                BoostEndF := LoopCenterF + 180.0
            }
        }
        set ApproxDist += 4250.0

    # --- Moving obstacle pieces ---------------------------------------------------------------

    # Straight runway, then an open gap for moving pieces. Returns the Forward where the gap starts.
    # VerticalLoop zones get no static slabs; the twin points keep both decks flat at the edges.
    BeginMoverGap(RunwayCm:float)<transacts>:float =
        GapStartF := CurF + RunwayCm
        AppendPoint(vector3{Forward := GapStartF, Left := CurL, Up := CurU}, MoverDeckWidth, 0.0, track_zone_type.VerticalLoop)
        AppendPoint(vector3{Forward := GapStartF + 60.0, Left := CurL, Up := CurU}, MoverDeckWidth, 0.0, track_zone_type.VerticalLoop)
        GapStartF

    EndMoverGap(GapEndF:float, DeckUp:float)<transacts>:void =
        AppendPoint(vector3{Forward := GapEndF - 60.0, Left := CurL, Up := DeckUp}, MoverDeckWidth, 0.0, track_zone_type.VerticalLoop)
        AppendPoint(vector3{Forward := GapEndF, Left := CurL, Up := DeckUp}, MoverDeckWidth, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := GapEndF + 700.0, Left := CurL, Up := DeckUp}, MoverDeckWidth, 0.0, track_zone_type.WoodDeck)

    # Seesaw starting at NearF whose low end is flush with EntryUp (before and after tipping).
    PlaceSeesaw(NearF:float, EntryUp:float, LengthCm:float)<transacts>:void =
        set TrialsMovers += array{
            trials_mover_data{
                Kind := trials_mover_kind.Seesaw,
                TopCenter := vector3{Forward := NearF + LengthCm * 0.5, Left := CurL, Up := EntryUp - 4.6 + LengthCm * 0.0782},
                LengthCm := LengthCm,
                WidthCm := MoverDeckWidth - 40.0
            }
        }

    PlacePlatform(NearF:float, TopUp:float, LengthCm:float, MoveBy:vector3, MoveSeconds:float, PauseSeconds:float)<transacts>:void =
        set TrialsMovers += array{
            trials_mover_data{
                Kind := trials_mover_kind.Platform,
                TopCenter := vector3{Forward := NearF + LengthCm * 0.5, Left := CurL, Up := TopUp},
                LengthCm := LengthCm,
                WidthCm := MoverDeckWidth - 40.0,
                MoveBy := MoveBy,
                MoveSeconds := MoveSeconds,
                PauseSeconds := PauseSeconds
            }
        }

    # Log lying across the deck, half sunk in it. Off-axis logs rise and sink as they spin.
    PlaceRollerLog(AtF:float, DeckUp:float, BumpCm:float, SpinSign:float, OffAxisCm:float)<transacts>:void =
        RadiusCm := 150.0
        set TrialsMovers += array{
            trials_mover_data{
                Kind := trials_mover_kind.RollerLog,
                TopCenter := vector3{Forward := AtF, Left := 0.0, Up := DeckUp + BumpCm - RadiusCm},
                LengthCm := RadiusCm * 2.0,
                WidthCm := 400.0,
                MoveSeconds := 4.2,
                SpinSign := SpinSign,
                OffAxisCm := OffAxisCm
            }
        }

    # --- Moving obstacle combinations ---------------------------------------------------------

    # Lift up to a higher deck.
    AddTrialsLiftSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "ASCENSOR", "Sube, frena encima y sal cuando llegue arriba")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        PlacePlatform(GapF + 12.0, BaseU - 4.0, 800.0, vector3{Forward := 0.0, Left := 0.0, Up := 300.0}, 2.6, 2.0)
        EndMoverGap(GapF + 824.0, BaseU + 290.0)

    # Two seesaws in a row with a short hop between them.
    AddTrialsDoubleSeesawSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "DOBLE BALANCÍN", "Baja el primero con impulso y salta al segundo")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        PlaceSeesaw(GapF + 15.0, BaseU, 1100.0)
        PlaceSeesaw(GapF + 1315.0, BaseU - 45.0, 1100.0)
        EndMoverGap(GapF + 2430.0, BaseU - 55.0)

    # Three long islands climbing like stairs, each one moving opposite to the next. The length and the
    # height difference stop a single jump from skipping several islands.
    AddTrialsWaveIslandsSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "ISLAS QUE SUBEN Y BAJAN", "Salta cuando la siguiente isla esté baja")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        RiseBy := vector3{Forward := 0.0, Left := 0.0, Up := 130.0}
        SinkBy := vector3{Forward := 0.0, Left := 0.0, Up := -130.0}
        PlacePlatform(GapF + 200.0, BaseU - 100.0, 900.0, RiseBy, 1.8, 0.8)
        PlacePlatform(GapF + 1380.0, BaseU + 150.0, 900.0, SinkBy, 1.8, 0.8)
        PlacePlatform(GapF + 2560.0, BaseU + 140.0, 900.0, RiseBy, 1.8, 0.8)
        EndMoverGap(GapF + 3660.0, BaseU + 255.0)

    # Tower of three chained lifts (12 m up). Each lift meets the next one half way through its trip.
    AddTrialsLiftTowerSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "TORRE DE ASCENSORES", "Cambia de ascensor cuando se junten")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        PlacePlatform(GapF + 12.0, BaseU - 4.0, 800.0, vector3{Forward := 0.0, Left := 0.0, Up := 400.0}, 3.0, 1.8)
        PlacePlatform(GapF + 836.0, BaseU + 790.0, 800.0, vector3{Forward := 0.0, Left := 0.0, Up := -400.0}, 3.0, 1.8)
        PlacePlatform(GapF + 1660.0, BaseU + 784.0, 800.0, vector3{Forward := 0.0, Left := 0.0, Up := 400.0}, 3.0, 1.8)
        EndMoverGap(GapF + 2472.0, BaseU + 1178.0)

    # Three seesaws in a row, each one lower than the last.
    AddTrialsSeesawCascadeSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "CASCADA DE BALANCINES", "Mantén el ritmo y no frenes entre balancines")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        PlaceSeesaw(GapF + 15.0, BaseU, 1100.0)
        PlaceSeesaw(GapF + 1335.0, BaseU - 60.0, 1100.0)
        PlaceSeesaw(GapF + 2655.0, BaseU - 120.0, 1100.0)
        EndMoverGap(GapF + 3770.0, BaseU - 135.0)

    # Long steep drop (9 m) with a jump at the end. Only use it after a climb: decks must stay above 1480 cm.
    AddTrialsGiantDescentSection()<transacts>:void =
        AddCallout(track_callout_kind.BigJump, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "DESCENSO GIGANTE", "¡Déjate caer y salta al final!")
        BaseU := CurU
        AppendPoint(vector3{Forward := CurF + 900.0, Left := 0.0, Up := BaseU}, 460.0, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 2200.0, Left := 0.0, Up := BaseU - 820.0}, 460.0, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 900.0, Left := 0.0, Up := BaseU - 900.0}, 460.0, 0.0, track_zone_type.WoodDeck)
        GapF := BeginMoverGap(500.0)
        EndMoverGap(GapF + 900.0, BaseU - 1030.0)

    # Seesaw that drops the rider onto a lift.
    AddTrialsSeesawToLiftSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "BALANCÍN AL ASCENSOR", "Espera arriba y baja cuando el ascensor esté abajo")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        PlaceSeesaw(GapF + 15.0, BaseU, 1200.0)
        PlacePlatform(GapF + 1365.0, BaseU - 40.0, 800.0, vector3{Forward := 0.0, Left := 0.0, Up := 320.0}, 2.6, 2.0)
        EndMoverGap(GapF + 2177.0, BaseU + 270.0)

    # Three off-axis logs spinning in alternate directions.
    AddTrialsCrazyLogsSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "TRONCOS LOCOS", "Pasa cada tronco cuando esté hundido")
        BaseU := CurU
        FirstF := CurF + 1300.0
        AppendPoint(vector3{Forward := FirstF, Left := 0.0, Up := BaseU}, 460.0, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := FirstF + 1300.0, Left := 0.0, Up := BaseU}, 460.0, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := FirstF + 2100.0, Left := 0.0, Up := BaseU}, 460.0, 0.0, track_zone_type.WoodDeck)
        PlaceRollerLog(FirstF, BaseU, 15.0, 1.0, 35.0)
        PlaceRollerLog(FirstF + 650.0, BaseU, 15.0, -1.0, 35.0)
        PlaceRollerLog(FirstF + 1300.0, BaseU, 15.0, 1.0, 35.0)

    # Two platforms that meet in the middle of the gap and separate again.
    AddTrialsMeetingPlatformsSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "PLATAFORMAS QUE SE CRUZAN", "Cruza cuando se junten en el centro")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        PlacePlatform(GapF + 12.0, BaseU - 4.0, 650.0, vector3{Forward := 260.0, Left := 0.0, Up := 0.0}, 2.0, 1.2)
        PlacePlatform(GapF + 1238.0, BaseU - 8.0, 650.0, vector3{Forward := -260.0, Left := 0.0, Up := 0.0}, 2.0, 1.2)
        EndMoverGap(GapF + 1900.0, BaseU - 14.0)

    # Everything together: seesaw, rising island, sinking island and an off-axis log on the exit deck.
    AddTrialsMadnessSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}, "LA LOCURA", "Balancín, dos islas y un tronco: ¡sin parar!")
        BaseU := CurU
        GapF := BeginMoverGap(1300.0)
        PlaceSeesaw(GapF + 15.0, BaseU, 1100.0)
        PlacePlatform(GapF + 1275.0, BaseU - 60.0, 650.0, vector3{Forward := 0.0, Left := 0.0, Up := 220.0}, 2.2, 1.0)
        PlacePlatform(GapF + 2165.0, BaseU + 120.0, 650.0, vector3{Forward := 0.0, Left := 0.0, Up := -160.0}, 2.2, 1.0)
        EndMoverGap(GapF + 3015.0, BaseU + 70.0)
        PlaceRollerLog(CurF, CurU, 15.0, -1.0, 35.0)

    # Narrow suspended industrial steel I-beam (NO guardrails!) launching into a dramatic chasm jump.
    AddTrialsSteelBeamAndGap(GapSpanCm:float)<transacts>:void =
        TrialsWidth := 460.0
        BeamWidth := 155.0
        CallPos := vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, "VIGA DE ACERO + SALTO", "¡Viga estrecha sin barandillas y salto al vacío!")

        AppendPoint(vector3{Forward := CurF + 800.0, Left := 0.0, Up := CurU}, BeamWidth, 0.0, track_zone_type.SteelBeam)
        AppendPoint(vector3{Forward := CurF + 1100.0, Left := 0.0, Up := CurU}, BeamWidth, 0.0, track_zone_type.SteelBeam)
        LipUp := ClampFloat(CurU + 235.0, 1700.0, 3950.0)
        AppendPoint(vector3{Forward := CurF + 1050.0, Left := 0.0, Up := LipUp}, BeamWidth + 45.0, 0.0, track_zone_type.JumpGap)

        SafeGap := ClampFloat(GapSpanCm, 980.0, 1650.0)
        LandUp := ClampFloat(LipUp - 160.0, 1520.0, 3750.0)
        AppendPoint(vector3{Forward := CurF + SafeGap, Left := 0.0, Up := LandUp}, TrialsWidth, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := 0.0, Up := ClampFloat(LandUp - 160.0, 1500.0, 3650.0)}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

    # Vertical ascending Alpine Step-Up Staircase (2.5D Trials signature obstacle).
    AddTrialsStepUpStaircase(StepCount:int, StepRiseCm:float)<transacts>:void =
        TrialsWidth := 460.0
        CallPos := vector3{Forward := CurF + 600.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, "ESCALONES ALPINOS 2.5D", "Dosifica el gas + salto cargado [ESPACIO] en cada cresta")

        SafeSteps := if (StepCount < 2) { 2 } else if (StepCount > 4) { 4 } else { StepCount }
        for (SIdx := 0..SafeSteps - 1):
            # Approach + crisp step-up ramp
            AppendPoint(vector3{Forward := CurF + 1000.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.Ramp)
            TargetUp := ClampFloat(CurU + StepRiseCm, 1550.0, 3850.0)
            AppendPoint(vector3{Forward := CurF + 950.0, Left := 0.0, Up := TargetUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
            # Short flat landing terrace
            AppendPoint(vector3{Forward := CurF + 1150.0, Left := 0.0, Up := TargetUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

        # Smooth crest drop-off to build rhythm into the next checkpoint
        AppendPoint(vector3{Forward := CurF + 1400.0, Left := 0.0, Up := ClampFloat(CurU - 140.0, 1550.0, 3800.0)}, TrialsWidth, 0.0, track_zone_type.Dirt)

    # Suspended timber plank Trials jump gap with crisp launch lip and angled reception ramp (Left = 0).
    AddTrialsPlankGap(GapSpanCm:float, LaunchRiseCm:float, LandingDeltaUpCm:float, JumpTitle:string)<transacts>:void =
        TrialsWidth := 460.0
        CallPos := vector3{Forward := CurF + 700.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, JumpTitle, "¡Acelera recto, salta y absorbe la recepción!")

        # Run-up approach
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.PrecisionBridge)
        AppendPoint(vector3{Forward := CurF + 1300.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.Ramp)

        # Kicker lip into air gap
        LipUp := ClampFloat(CurU + LaunchRiseCm, 1650.0, 3950.0)
        AppendPoint(vector3{Forward := CurF + 1250.0, Left := 0.0, Up := LipUp}, TrialsWidth, 0.0, track_zone_type.JumpGap)

        # Angled downward reception pad
        SafeGap := ClampFloat(GapSpanCm, 850.0, 1700.0)
        LandUp := ClampFloat(LipUp + LandingDeltaUpCm, 1500.0, 3800.0)
        AppendPoint(vector3{Forward := CurF + SafeGap, Left := 0.0, Up := LandUp}, TrialsWidth + 40.0, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := CurF + 1800.0, Left := 0.0, Up := ClampFloat(LandUp - 190.0, 1480.0, 3700.0)}, TrialsWidth + 20.0, 0.0, track_zone_type.WoodDeck)

    # Technical high-amplitude Trials rollers + dramatic vertical drop-in (Left = 0).
    AddTrialsTechnicalRollers(WaveCount:int)<transacts>:void =
        TrialsWidth := 460.0
        CallPos := vector3{Forward := CurF + 600.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.Whoops, CallPos, "OLAS TÉCNICAS TRIALS", "Equilibra la moto sobre las crestas seguidas")

        BaseU := ClampFloat(CurU, 1700.0, 3600.0)
        SafeCount := if (WaveCount < 4) { 4 } else if (WaveCount > 7) { 7 } else { WaveCount }
        WaveAmp := 125.0 + 30.0 * LevelFactor
        HalfPitch := 460.0

        AppendPoint(vector3{Forward := CurF + 900.0, Left := 0.0, Up := BaseU}, TrialsWidth, 0.0, track_zone_type.Whoops)
        for (Idx := 0..SafeCount - 1):
            AppendPoint(vector3{Forward := CurF + HalfPitch, Left := 0.0, Up := ClampFloat(BaseU + WaveAmp, 1600.0, 3900.0)}, TrialsWidth, 0.0, track_zone_type.Whoops)
            AppendPoint(vector3{Forward := CurF + HalfPitch, Left := 0.0, Up := ClampFloat(BaseU - WaveAmp * 0.65, 1520.0, 3800.0)}, TrialsWidth, 0.0, track_zone_type.Whoops)

        # Steep Trials drop-in compression valley
        ValleyU := ClampFloat(BaseU - 420.0, 1520.0, 3300.0)
        AppendPoint(vector3{Forward := CurF + 1400.0, Left := 0.0, Up := BaseU - 140.0}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := CurF + 1900.0, Left := 0.0, Up := ValleyU}, TrialsWidth, 0.0, track_zone_type.Dirt)

    # Suspended floating timber islands separated by rhythmic precision jump gaps at staggered heights.
    AddTrialsTwinGapIslands(NumIslands:int)<transacts>:void =
        TrialsWidth := 440.0
        SafeIslands := if (NumIslands < 2) { 2 } else if (NumIslands > 4) { 4 } else { NumIslands }
        CallPos := vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, "ISLAS COLGANTES DE MADERA", "¡Encadena saltos precisos de plataforma en plataforma!")

        AppendPoint(vector3{Forward := CurF + 1100.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
        for (Idx := 0..SafeIslands - 1):
            # Upward timber launch lip -> open chasm gap -> elevated wooden island landing
            LipUp := ClampFloat(CurU + 165.0 + 25.0 * IntToFloat(Idx), 1650.0, 3950.0)
            AppendPoint(vector3{Forward := CurF + 850.0, Left := 0.0, Up := LipUp}, TrialsWidth - 40.0, 0.0, track_zone_type.JumpGap)
            GapLen := 960.0 + 130.0 * LevelFactor + 45.0 * IntToFloat(Idx)
            DeltaU := if (M := Mod[Idx, 2], M = 0) { -70.0 } else { 40.0 }
            IslandUp := ClampFloat(LipUp + DeltaU, 1580.0, 3880.0)
            AppendPoint(vector3{Forward := CurF + GapLen, Left := 0.0, Up := IslandUp}, TrialsWidth, 0.0, track_zone_type.Landing)
            AppendPoint(vector3{Forward := CurF + 1150.0, Left := 0.0, Up := IslandUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

        AppendPoint(vector3{Forward := CurF + 900.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

    # High timber launch tower -> steep alpine plunge chute -> massive uphill canyon leap & wooden reception.
    AddTrialsSteepAlpineDropAndMegaJump()<transacts>:void =
        TrialsWidth := 460.0
        CallPos := vector3{Forward := CurF + 600.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.BigJump, CallPos, "CAÍDA ALPINA + GRAN SALTO", "¡Coge máxima velocidad en la bajada y vuela sobre el abismo!")

        TowerUp := ClampFloat(CurU + 460.0, 1950.0, 3900.0)
        AppendPoint(vector3{Forward := CurF + 1300.0, Left := 0.0, Up := ClampFloat(CurU + 220.0, 1700.0, 3700.0)}, TrialsWidth, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 1300.0, Left := 0.0, Up := TowerUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
        AppendPoint(vector3{Forward := CurF + 950.0, Left := 0.0, Up := TowerUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

        # Steep downhill plunge building huge momentum into a high-angle kicker
        BottomUp := ClampFloat(TowerUp - 720.0, 1520.0, 3200.0)
        AppendPoint(vector3{Forward := CurF + 1650.0, Left := 0.0, Up := BottomUp + 220.0}, TrialsWidth, 0.0, track_zone_type.PrecisionBridge)
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := 0.0, Up := BottomUp}, TrialsWidth, 0.0, track_zone_type.Ramp)
        LipUp := ClampFloat(BottomUp + 390.0, 1850.0, 3950.0)
        AppendPoint(vector3{Forward := CurF + 1350.0, Left := 0.0, Up := LipUp}, TrialsWidth, 0.0, track_zone_type.JumpGap)

        # Long canyon chasm jump onto a generous sloped timber landing
        MegaGap := 1520.0 + 260.0 * LevelFactor
        LandUp := ClampFloat(LipUp - 210.0, 1550.0, 3700.0)
        AppendPoint(vector3{Forward := CurF + MegaGap, Left := 0.0, Up := LandUp}, TrialsWidth + 60.0, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := CurF + 1700.0, Left := 0.0, Up := ClampFloat(LandUp - 210.0, 1500.0, 3550.0)}, TrialsWidth + 40.0, 0.0, track_zone_type.WoodDeck)

    # Technical alternating gauntlet of narrow pine logs and suspended steel I-beams (NO guardrails!).
    AddTrialsAlternatingLogAndBeamGauntlet()<transacts>:void =
        TrialsWidth := 460.0
        LogW := 138.0
        BeamW := 150.0
        CallPos := vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, "PASARELA TRONCOS Y VIGAS", "¡SIN BARANDILLAS! Alterna troncos estrechos y vigas con saltos")

        AppendPoint(vector3{Forward := CurF + 800.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
        # Segment 1: Inclined pine balance log
        AppendPoint(vector3{Forward := CurF + 650.0, Left := 0.0, Up := CurU}, LogW, 0.0, track_zone_type.BalanceLog)
        Up1 := ClampFloat(CurU + 190.0, 1650.0, 3750.0)
        AppendPoint(vector3{Forward := CurF + 1250.0, Left := 0.0, Up := Up1}, LogW, 0.0, track_zone_type.BalanceLog)
        # Micro-hop onto suspended steel I-beam
        AppendPoint(vector3{Forward := CurF + 480.0, Left := 0.0, Up := Up1 + 55.0}, LogW + 20.0, 0.0, track_zone_type.JumpGap)
        AppendPoint(vector3{Forward := CurF + 820.0, Left := 0.0, Up := Up1}, BeamW + 60.0, 0.0, track_zone_type.SteelBeam)
        AppendPoint(vector3{Forward := CurF + 1200.0, Left := 0.0, Up := Up1}, BeamW, 0.0, track_zone_type.SteelBeam)
        # Step-down onto descending pine log
        Up2 := ClampFloat(Up1 - 180.0, 1560.0, 3600.0)
        AppendPoint(vector3{Forward := CurF + 750.0, Left := 0.0, Up := Up2}, LogW, 0.0, track_zone_type.BalanceLog)
        AppendPoint(vector3{Forward := CurF + 1150.0, Left := 0.0, Up := ClampFloat(Up2 - 80.0, 1540.0, 3550.0)}, LogW, 0.0, track_zone_type.BalanceLog)
        # Safe timber catch deck
        AppendPoint(vector3{Forward := CurF + 950.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

    # Descending industrial sawtooth step-downs + double kicker sprint.
    AddTrialsSawtoothStairDrop()<transacts>:void =
        TrialsWidth := 460.0
        CallPos := vector3{Forward := CurF + 500.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.TrialsObstacle, CallPos, "DESCENSO EN DIENTE DE SIERRA", "¡Controla los escalones en bajada y enlaza los dos saltos!")

        # Climb briefly onto start platform so drops have dramatic height
        StartUp := ClampFloat(CurU + 280.0, 1950.0, 3850.0)
        AppendPoint(vector3{Forward := CurF + 1100.0, Left := 0.0, Up := StartUp}, TrialsWidth, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 850.0, Left := 0.0, Up := StartUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

        # 3 crisp sawtooth drop ledges (steep drop + flat timber landing terrace)
        for (Idx := 0..2):
            DropUp := ClampFloat(CurU - 195.0, 1520.0, 3700.0)
            AppendPoint(vector3{Forward := CurF + 550.0, Left := 0.0, Up := DropUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)
            AppendPoint(vector3{Forward := CurF + 950.0, Left := 0.0, Up := DropUp}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

        # Double kicker jump finale into high-speed landing
        Kicker1Up := ClampFloat(CurU + 190.0, 1650.0, 3850.0)
        AppendPoint(vector3{Forward := CurF + 950.0, Left := 0.0, Up := Kicker1Up}, TrialsWidth, 0.0, track_zone_type.JumpGap)
        AppendPoint(vector3{Forward := CurF + 980.0, Left := 0.0, Up := ClampFloat(Kicker1Up - 95.0, 1560.0, 3750.0)}, TrialsWidth, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := CurF + 1100.0, Left := 0.0, Up := CurU}, TrialsWidth, 0.0, track_zone_type.WoodDeck)

    # Steep Trials summit climb + finale sky leap onto the golden 2.5D finish deck (Left = 0).
    AddTrialsSummitFinish()<transacts>:vector3 =
        TrialsWidth := 480.0
        CallPos := vector3{Forward := CurF + 700.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.Finish, CallPos, "ESCALADA FINAL TRIALS", "¡Nitro a fondo en la gran rampa hacia la META!")

        # Sustained Trials uphill climb
        AppendPoint(vector3{Forward := CurF + 1800.0, Left := 0.0, Up := ClampFloat(CurU + 220.0, 1600.0, 3600.0)}, TrialsWidth, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 2100.0, Left := 0.0, Up := ClampFloat(CurU + 360.0, 1700.0, 3850.0)}, TrialsWidth, 0.0, track_zone_type.Ramp)

        # Finale mega kicker + landing slope
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := 0.0, Up := ClampFloat(CurU + 330.0, 1850.0, 4050.0)}, TrialsWidth, 0.0, track_zone_type.JumpGap)
        AppendPoint(vector3{Forward := CurF + 1350.0 + 260.0 * LevelFactor, Left := 0.0, Up := ClampFloat(CurU - 240.0, 1550.0, 3750.0)}, TrialsWidth + 100.0, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := CurF + 2200.0, Left := 0.0, Up := ClampFloat(CurU - 200.0, 1500.0, 3650.0)}, TrialsWidth + 120.0, 0.0, track_zone_type.WoodDeck)

        # Golden Trials Finish Deck
        FinishPos := vector3{Forward := CurF + 1800.0, Left := 0.0, Up := CurU}
        AppendPoint(FinishPos, 640.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := FinishPos.Forward + 2400.0, Left := 0.0, Up := FinishPos.Up}, 680.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := FinishPos.Forward + 3600.0, Left := 0.0, Up := FinishPos.Up}, 680.0, 0.0, track_zone_type.Finish)
        FinishPos

    # Flush Village + Ice House Hut B launch corridor tailored to join seamlessly
    # into the first modular CRG_Racetrack asphalt straight at (7200, 0, 1500) (1024 cm wide).
    AddGrandPrixOriginCorridor()<transacts>:void =
        VillageWidth := 860.0
        IceArchWidth := 560.0
        set Points += array{
            spline_control_point{
                Position := vector3{Forward := 500.0, Left := 0.0, Up := 1500.0},
                WidthCm := VillageWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 800.0, Left := 0.0, Up := 1500.0},
                WidthCm := VillageWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 2400.0, Left := 0.0, Up := 1500.0},
                WidthCm := VillageWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Origin
            },
            spline_control_point{
                Position := vector3{Forward := 3800.0, Left := 0.0, Up := 1500.0},
                WidthCm := IceArchWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            },
            spline_control_point{
                Position := vector3{Forward := 5500.0, Left := 0.0, Up := 1500.0},
                WidthCm := IceArchWidth,
                BankRad := 0.0,
                Zone := track_zone_type.WoodDeck
            },
            spline_control_point{
                Position := vector3{Forward := 7200.0, Left := 0.0, Up := 1497.0},
                WidthCm := 980.0,
                BankRad := 0.0,
                Zone := track_zone_type.Dirt
            },
            spline_control_point{
                Position := vector3{Forward := 7550.0, Left := 0.0, Up := 1495.0},
                WidthCm := 980.0,
                BankRad := 0.0,
                Zone := track_zone_type.Dirt
            }
        }
        set CurF = 7200.0
        set CurL = 0.0
        set CurU = 1500.0
        set ApproxDist = 6400.0

    # Appends a modular 40.96 m asphalt straight (CP_Road_Straight_4x1_Rails, scale 0.5, yaw +Pi/2)
    # and optionally registers an official numbered Checkpoint right at its flat 10.24 m-wide center.
    AddModularStraight(WithCheckpoint:logic)<transacts>:void =
        StartPos := vector3{Forward := CurF, Left := CurL, Up := CurU}
        set ModularPieces += array{
            modular_road_piece_data{
                Kind := modular_road_piece_kind.Straight4x1,
                Position := StartPos,
                YawRad := 1.5707963,
                ScaleVal := 0.5
            }
        }
        if (WithCheckpoint?):
            CpPos := vector3{Forward := CurF + 2048.0, Left := CurL, Up := CurU}
            set Checkpoints += array{
                track_checkpoint_data{
                    Index := CheckpointIdx,
                    Position := CpPos,
                    YawRad := 0.0,
                    ForwardDir := vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
                    DistanceCm := ApproxDist + 2048.0
                }
            }
            set CheckpointIdx += 1
        set CurF += 4096.0
        set ApproxDist += 4096.0
        RecordLeftExtent(CurL)

    # Appends a modular 30.72 m steel-truss road bridge (CP_Road_Bridge_4x1_Rails, scale 0.5, yaw +Pi/2).
    AddModularBridge(EmitCallout:logic)<transacts>:void =
        StartPos := vector3{Forward := CurF, Left := CurL, Up := CurU}
        if (EmitCallout?):
            AddCallout(track_callout_kind.NarrowBridge, StartPos, "PUENTE GRAND PRIX", "Tramo de acero a fondo · mantén la línea")
        set ModularPieces += array{
            modular_road_piece_data{
                Kind := modular_road_piece_kind.Bridge4x1,
                Position := StartPos,
                YawRad := 1.5707963,
                ScaleVal := 0.5
            }
        }
        set CurF += 3072.0
        set ApproxDist += 3072.0
        RecordLeftExtent(CurL)

    # Appends a modular 30.72 m S-chicane shifting Left by +20.48 m (DirSign > 0) or -20.48 m (DirSign < 0).
    AddModularSChicane(DirSign:float, EmitCallout:logic)<transacts>:void =
        StartPos := vector3{Forward := CurF, Left := CurL, Up := CurU}
        PieceKind := if (DirSign >= 0.0) { modular_road_piece_kind.SLeft } else { modular_road_piece_kind.SRight }
        SideLabel := if (DirSign >= 0.0) { "IZQUIERDA" } else { "DERECHA" }
        if (EmitCallout?):
            AddCallout(track_callout_kind.Hairpin, StartPos, "CHICANE EN S", "Enlazada rápida a {SideLabel} · traza por el interior")
        set ModularPieces += array{
            modular_road_piece_data{
                Kind := PieceKind,
                Position := StartPos,
                YawRad := 1.5707963,
                ScaleVal := 0.5
            }
        }
        set CurF += 3072.0
        set CurL += if (DirSign >= 0.0) { 2048.0 } else { -2048.0 }
        set ApproxDist += 3700.0
        RecordLeftExtent(CurL)

    # Appends a modular asphalt launch ramp (Ramp_1x1_Rails) + air gap + reversed landing ramp (Ramp_Landing_Rails).
    AddModularJumpPair(GapSpanCm:float, IsFinale:logic)<transacts>:void =
        StartPos := vector3{Forward := CurF, Left := CurL, Up := CurU}
        if (IsFinale?):
            AddCallout(track_callout_kind.Finish, StartPos, "SALTO FINAL GRAND PRIX", "¡Turbo a fondo hacia la línea de meta!")
        else:
            AddCallout(track_callout_kind.BigJump, StartPos, "RAMPA DE ASFALTO", "Despegue rápido · aterriza recto en la bajada")

        set ModularPieces += array{
            modular_road_piece_data{
                Kind := modular_road_piece_kind.RampUp,
                Position := StartPos,
                YawRad := 1.5707963,
                ScaleVal := 0.5
            }
        }
        set CurF += 3072.0 + GapSpanCm

        LandExitF := CurF + 3072.0
        set ModularPieces += array{
            modular_road_piece_data{
                Kind := modular_road_piece_kind.RampLanding,
                Position := vector3{Forward := LandExitF, Left := CurL, Up := CurU},
                YawRad := -1.5707963,
                ScaleVal := 0.5
            }
        }
        set CurF = LandExitF
        set ApproxDist += 6144.0 + GapSpanCm
        RecordLeftExtent(CurL)

    # Appends the official painted checkered asphalt finishline block (10.24 m) + braking straight.
    AddModularGrandPrixFinish()<transacts>:vector3 =
        FinBlockStart := vector3{Forward := CurF, Left := CurL, Up := CurU}
        set ModularPieces += array{
            modular_road_piece_data{
                Kind := modular_road_piece_kind.Finishline1x1,
                Position := FinBlockStart,
                YawRad := 1.5707963,
                ScaleVal := 0.5
            }
        }
        FinishCenter := vector3{Forward := CurF + 512.0, Left := CurL, Up := CurU}
        set CurF += 1024.0
        set ApproxDist += 1024.0
        AddModularStraight(false)
        FinishCenter

    # Sustained alpine climb or exhilarating descent with subtle lateral flow.
    AddElevationShift(DeltaUpCm:float, LateralShiftCm:float, LengthCm:float)<transacts>:void =
        HalfLen := LengthCm * 0.5
        LatScale := RollRange(0.84, 1.16)
        UpScale := RollRange(0.86, 1.14)
        ScaledLat := LateralShiftCm * LatScale
        ScaledUp := DeltaUpCm * UpScale
        MidL := ClampFloat(CurL + ScaledLat * 0.55, -5500.0, 5500.0)
        MidU := ClampFloat(CurU + ScaledUp * 0.55, 1300.0, 4100.0)
        BankDir := if (ScaledLat > 300.0) { -MaxBank * 0.5 } else if (ScaledLat < -300.0) { MaxBank * 0.5 } else { 0.0 }
        AppendPoint(vector3{Forward := CurF + HalfLen, Left := MidL, Up := MidU}, BaseWidth, BankDir, track_zone_type.Dirt)

        EndL := ClampFloat(CurL + ScaledLat * 0.45, -5500.0, 5500.0)
        EndU := ClampFloat(CurU + ScaledUp * 0.45, 1300.0, 4100.0)
        AppendPoint(vector3{Forward := CurF + HalfLen, Left := EndL, Up := EndU}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Bold banked alpine hairpin sweep across the valley with readable berming.
    AddBankedHairpin(DirSign:float, DeltaUpCm:float)<transacts>:void =
        StartPos := vector3{Forward := CurF + 1200.0, Left := CurL, Up := CurU}
        SideLabel := if (DirSign > 0.0) { "IZQUIERDA" } else { "DERECHA" }
        AddCallout(track_callout_kind.Hairpin, StartPos, "HORQUILLA PERALTADA", "Curva cerrada a {SideLabel} · aprovecha el peralte")

        R1 := RollRange(0.85, 1.18)
        ApexL := ClampFloat(DirSign * (CurveAmp * 1.28 * R1), -5700.0, 5700.0)
        ApexU := ClampFloat(CurU + DeltaUpCm * 0.5, 1300.0, 4000.0)
        HairpinBank := ClampFloat(-DirSign * (MaxBank * 1.15), -0.24, 0.24)
        HairpinWidth := BaseWidth + 90.0

        AppendPoint(vector3{Forward := CurF + 3400.0, Left := LerpFloat(CurL, ApexL, 0.65), Up := LerpFloat(CurU, ApexU, 0.5)}, HairpinWidth, HairpinBank * 0.75, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 3200.0, Left := ApexL, Up := ApexU}, HairpinWidth + 60.0, HairpinBank, track_zone_type.Dirt)
        R2 := RollRange(0.70, 1.05)
        ExitL := ClampFloat(-DirSign * (CurveAmp * 0.75 * R2), -5500.0, 5500.0)
        ExitU := ClampFloat(ApexU + DeltaUpCm * 0.5, 1300.0, 4000.0)
        AppendPoint(vector3{Forward := CurF + 3800.0, Left := ExitL, Up := ExitU}, BaseWidth, -HairpinBank * 0.55, track_zone_type.Dirt)

    # Rhythmic motocross whoops rollers (smooth multi-wave undulations).
    AddWhoopsSection(WaveCount:int, PitchCm:float, AmpCm:float)<transacts>:void =
        CallPos := vector3{Forward := CurF + 1000.0, Left := CurL, Up := CurU}
        AddCallout(track_callout_kind.Whoops, CallPos, "WHOOPS RÍTMICOS", "Mantén el gas recto sobre las crestas")

        BaseU := ClampFloat(CurU, 1380.0, 3850.0)
        SafeCount := if (WaveCount < 4) { 4 } else if (WaveCount > 8) { 8 } else { WaveCount }
        SafeAmp := ClampFloat(AmpCm, 75.0, 155.0)
        HalfPitch := PitchCm * 0.5
        WhoopsWidth := BaseWidth + 40.0

        AppendPoint(vector3{Forward := CurF + 1200.0, Left := CurL, Up := BaseU}, WhoopsWidth, 0.0, track_zone_type.Whoops)
        for (Idx := 0..SafeCount - 1):
            AppendPoint(vector3{Forward := CurF + HalfPitch, Left := CurL, Up := ClampFloat(BaseU + SafeAmp, 1350.0, 4050.0)}, WhoopsWidth, 0.0, track_zone_type.Whoops)
            AppendPoint(vector3{Forward := CurF + HalfPitch, Left := CurL, Up := ClampFloat(BaseU - SafeAmp * 0.55, 1280.0, 3950.0)}, WhoopsWidth, 0.0, track_zone_type.Whoops)
        AppendPoint(vector3{Forward := CurF + 1400.0, Left := CurL, Up := BaseU}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Modular jump builder: Mode 0 = Big Air, Mode 1 = Step-Up, Mode 2 = Step-Down.
    AddJumpFeature(Mode:int)<transacts>:void =
        CallPos := vector3{Forward := CurF + 1200.0, Left := CurL, Up := CurU}
        if (Mode = 1):
            AddCallout(track_callout_kind.StepUp, CallPos, "SALTO STEP-UP", "Acelera a fondo para coronar la meseta alta")
        else if (Mode = 2):
            AddCallout(track_callout_kind.StepDown, CallPos, "SALTO STEP-DOWN", "Gran caída alpina · alinea la moto en el aire")
        else:
            AddCallout(track_callout_kind.BigJump, CallPos, "GRAN SALTO ALPINO", "Salto de cresta · prepara la recepción")

        AppendPoint(vector3{Forward := CurF + 2400.0, Left := CurL, Up := CurU}, BaseWidth, 0.0, track_zone_type.Ramp)

        KickMult := (if (Mode = 1) { 1.18 } else if (Mode = 2) { 0.88 } else { 1.05 }) * RollRange(0.92, 1.10)
        KickRise := JumpKickRise * KickMult
        AppendPoint(vector3{Forward := CurF + 1650.0, Left := CurL, Up := ClampFloat(CurU + KickRise, 1380.0, 4150.0)}, BaseWidth - 30.0, 0.0, track_zone_type.JumpGap)

        GapMult := (if (Mode = 1) { 0.92 } else if (Mode = 2) { 1.20 } else { 1.08 }) * RollRange(0.92, 1.08)
        LandDeltaU := if (Mode = 1) { -60.0 } else if (Mode = 2) { -320.0 } else { -160.0 }
        RunoutDeltaU := if (Mode = 1) { -90.0 } else if (Mode = 2) { -300.0 } else { -220.0 }

        AppendPoint(vector3{Forward := CurF + JumpGapSpan * GapMult, Left := CurL, Up := ClampFloat(CurU + LandDeltaU, 1300.0, 4050.0)}, LandingWidth, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := CurF + 3000.0, Left := CurL, Up := ClampFloat(CurU + RunoutDeltaU, 1280.0, 3950.0)}, BaseWidth, 0.0, track_zone_type.Dirt)

    # The jumps of the Ski Jumping stages. The comment of each one gives the valley length and the height it loses.
    # Warm-up jump: 151 m long, 27.9 m down.
    AddWarmUpSkiJump()<transacts>:void =
        AddSkiJumpChute(6000.0, 1150.0, 2800.0, 800.0, 0.42, 1000.0, 1500.0, 2600.0, false, "TRAMPOLÍN DEL GLACIAR")

    # Olympic jump: 235-238 m long, 71.9 m down.
    AddOlympicSkiJump()<transacts>:void =
        AddSkiJumpChute(9200.0, 1950.0, 4500.0 + 300.0 * LevelFactor, 1950.0, 0.60, 4500.0, 2000.0, 2800.0, true, "GRAN TRAMPOLÍN OLÍMPICO")

    # Six different Ski Jumping stages. Each one has four checkpoints and must finish before Forward 101000,
    # where the Summit Horizon mountain and its pines start.
    AddSkiStage(Variant:int)<transacts>:void =
        set MaxCheckpointUp = 9000.0
        RouteLabel := case (Variant):
            1 => "ESLALON Y DOBLE ESPIRAL"
            2 => "PUENTES EN EL CIELO"
            3 => "VUELO LARGO"
            4 => "DOBLE TRAMPOLÍN"
            5 => "TORRE EN ESPIRAL"
            _ => "LA GRAN SUBIDA"
        AddCallout(track_callout_kind.SkiJump, vector3{Forward := 7000.0, Left := 0.0, Up := 1510.0}, RouteLabel, "Este es el recorrido de este nivel")

        if (Variant = 1):
            # Warm-up jump, rocks and two opposite spirals up to the tower.
            AddSkiClimb(4100.0, 9600.0, TurnSign * -1300.0, TurnSign * 700.0)
            AddSafeCheckpoint()
            AddWarmUpSkiJump()
            AddSafeCheckpoint()
            AddRockSlalomSection(TurnSign)
            AddSpiralWithRise(TurnSign, 3600.0)
            AddSafeCheckpoint()
            AddSpiralWithRise(-TurnSign, 8540.0 - CurU)
            AddSafeCheckpoint()
            AddOlympicSkiJump()
        else if (Variant = 2):
            # Two-level jump as warm-up, then a spiral and a broken bridge at 70 m high.
            AddSkiClimb(2500.0, 4000.0, 0.0, 0.0)
            AddTwoLevelJumpSection()
            AddSafeCheckpoint()
            AddSkiClimb(4300.0, 8000.0, TurnSign * 1200.0, TurnSign * -900.0)
            AddSafeCheckpoint()
            AddSpiralWithRise(-TurnSign, 3000.0)
            AddBrokenBridgeSection()
            AddSafeCheckpoint()
            AddSkiClimb(8540.0, 5500.0, 0.0, 0.0)
            AddSafeCheckpoint()
            AddOlympicSkiJump()
        else if (Variant = 3):
            # Whoops at the start and the longest gap of all (60 m), with a faster chute.
            AddWhoopsSection(4, 1040.0, 88.0 + 25.0 * LevelFactor)
            AddSkiClimb(4100.0, 9600.0, TurnSign * 1500.0, TurnSign * 1100.0)
            AddSafeCheckpoint()
            AddWarmUpSkiJump()
            AddSafeCheckpoint()
            AddSpiralWithRise(TurnSign, 3200.0)
            AddSkiClimb(6200.0, 6600.0, TurnSign * -700.0, TurnSign * -500.0)
            AddSafeCheckpoint()
            AddSpiralWithRise(-TurnSign, 8660.0 - CurU)
            AddSafeCheckpoint()
            AddSkiJumpChute(9200.0, 1950.0, 6000.0, 2250.0, 0.60, 4200.0, 2000.0, 3200.0, true, "GRAN TRAMPOLÍN OLÍMPICO")
        else if (Variant = 4):
            # No warm-up: a high broken bridge, a seesaw and two big jumps in a row from the same tower.
            AddSkiClimb(4100.0, 9600.0, TurnSign * -700.0, TurnSign * -1500.0)
            AddSafeCheckpoint()
            AddSpiralWithRise(TurnSign, 3000.0)
            AddBrokenBridgeSection()
            AddSafeCheckpoint()
            AddGiantSeesawSection()
            AddSkiClimb(8580.0, 6500.0, TurnSign * 600.0, TurnSign * -600.0)
            AddSafeCheckpoint()
            AddSkiJumpChute(6000.0, 1150.0, 3200.0, 1000.0, 0.45, 1400.0, 1700.0, 2700.0, false, "TRAMPOLÍN DEL GLACIAR")
            AddSafeCheckpoint()
            AddSkiJumpChute(6000.0, 1150.0, 3800.0, 1250.0, 0.50, 2200.0, 2000.0, 2800.0, true, "GRAN TRAMPOLÍN OLÍMPICO")
        else if (Variant = 5):
            # Two spirals with an ice tunnel between them.
            AddSkiClimb(4100.0, 9600.0, TurnSign * 900.0, TurnSign * 1300.0)
            AddSafeCheckpoint()
            AddWarmUpSkiJump()
            AddSafeCheckpoint()
            AddSpiralWithRise(TurnSign, 3100.0)
            AddIceTunnelSection(-TurnSign)
            AddSafeCheckpoint()
            AddSpiralWithRise(-TurnSign, 3100.0)
            AddSkiClimb(8540.0, 4000.0, 0.0, 0.0)
            AddSafeCheckpoint()
            AddOlympicSkiJump()
        else:
            # Warm-up jump and one long climb with wide bends.
            AddSkiClimb(4100.0, 9600.0, TurnSign * 900.0, TurnSign * -900.0)
            AddSafeCheckpoint()
            AddWarmUpSkiJump()
            AddSafeCheckpoint()
            AddSkiClimb(4900.0, 13200.0, TurnSign * 1300.0, TurnSign * -1300.0)
            AddSafeCheckpoint()
            AddSkiClimb(8540.0, 13200.0, TurnSign * -1300.0, TurnSign * 1300.0)
            AddSafeCheckpoint()
            AddOlympicSkiJump()

    # Climb to the top of a ski jump in three bends. It always ends centered, so the chute starts straight.
    AddSkiClimb(TargetUp:float, LengthCm:float, SwayACm:float, SwayBCm:float)<transacts>:void =
        StartF := CurF
        StartU := CurU
        Third := LengthCm / 3.0
        SwayA := ClampFloat(SwayACm * RollRange(0.84, 1.16), -2600.0, 2600.0)
        SwayB := ClampFloat(SwayBCm * RollRange(0.84, 1.16), -2600.0, 2600.0)
        BankA := if (SwayA > 300.0) { -MaxBank * 0.5 } else if (SwayA < -300.0) { MaxBank * 0.5 } else { 0.0 }
        BankB := if (SwayB > 300.0) { -MaxBank * 0.5 } else if (SwayB < -300.0) { MaxBank * 0.5 } else { 0.0 }
        AppendPoint(vector3{Forward := StartF + Third, Left := SwayA, Up := LerpFloat(StartU, TargetUp, 0.31)}, BaseWidth + 60.0, BankA, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := StartF + Third * 2.0, Left := SwayB, Up := LerpFloat(StartU, TargetUp, 0.69)}, BaseWidth + 60.0, BankB, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := StartF + LengthCm, Left := 0.0, Up := TargetUp}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Winter-sports ski jump: steep chute, almost flat takeoff, a real gap and a steep landing hill that follows
    # the flight curve and flattens at the end. HillDropCm is the height from the takeoff to the hill's first edge.
    # Nothing here is clamped: the caller must leave the end of the hill above Up 1300 (the end is
    # ChuteDropCm - 5% + HillDropCm + HillSlope * (HillLengthCm + 1140) below the start).
    AddSkiJumpChute(
        ChuteLengthCm:float,
        ChuteDropCm:float,
        GapCm:float,
        HillDropCm:float,
        HillSlope:float,
        HillLengthCm:float,
        HillWidthCm:float,
        AssistSpeedCm:float,
        IsFinalJump:logic,
        JumpLabel:string
    )<transacts>:void =
        ChuteL := CurL
        ChuteF := CurF
        StartU := CurU
        ChuteWidth := ClampFloat(520.0 - 95.0 * LevelFactor, 400.0, 520.0)
        BottomU := StartU - ChuteDropCm

        CallPos := vector3{Forward := CurF + 800.0, Left := ChuteL, Up := StartU}
        AddCallout(track_callout_kind.SkiJump, CallPos, "DESCENSO SKI JUMPING", "Tubo estrecho a fondo · ¡salta, haz trucos y aterriza recto!")

        AppendPoint(vector3{Forward := ChuteF + ChuteLengthCm * 0.15, Left := ChuteL, Up := StartU - ChuteDropCm * 0.03}, ChuteWidth + 60.0, 0.0, track_zone_type.PrecisionBridge)
        AppendPoint(vector3{Forward := ChuteF + ChuteLengthCm * 0.45, Left := ChuteL, Up := StartU - ChuteDropCm * 0.46}, ChuteWidth, 0.0, track_zone_type.PrecisionBridge)
        AppendPoint(vector3{Forward := ChuteF + ChuteLengthCm * 0.72, Left := ChuteL, Up := StartU - ChuteDropCm * 0.90}, ChuteWidth, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := ChuteF + ChuteLengthCm * 0.84, Left := ChuteL, Up := BottomU}, ChuteWidth, 0.0, track_zone_type.Ramp)

        KickerCallPos := vector3{Forward := ChuteF + ChuteLengthCm * 0.72, Left := ChuteL, Up := BottomU}
        AddCallout(track_callout_kind.SkiJump, KickerCallPos, "¡RAMPA DE DESPEGUE!", "¡Gas a fondo + acrobacias en el aire!")

        LipRiseCm := ChuteDropCm * 0.05
        TakeoffPos := vector3{Forward := ChuteF + ChuteLengthCm, Left := ChuteL, Up := BottomU + LipRiseCm}
        LipSlope := LipRiseCm / (ChuteLengthCm * 0.16)

        # The VerticalLoop zone draws no road. The two extra points in the air keep the lip and the hill straight:
        # without them the curve would bend the takeoff down towards the hill.
        LandStartPos := vector3{Forward := TakeoffPos.Forward + GapCm, Left := ChuteL, Up := TakeoffPos.Up - HillDropCm}
        AppendPoint(TakeoffPos, ChuteWidth + 50.0, 0.0, track_zone_type.VerticalLoop)
        AppendPoint(vector3{Forward := TakeoffPos.Forward + GapCm * 0.4, Left := ChuteL, Up := TakeoffPos.Up + GapCm * 0.4 * LipSlope}, HillWidthCm, 0.0, track_zone_type.VerticalLoop)
        AppendPoint(vector3{Forward := LandStartPos.Forward - 600.0, Left := ChuteL, Up := LandStartPos.Up + 600.0 * HillSlope}, HillWidthCm, 0.0, track_zone_type.VerticalLoop)

        AppendPoint(LandStartPos, HillWidthCm, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := LandStartPos.Forward + HillLengthCm * 0.5, Left := ChuteL, Up := LandStartPos.Up - HillLengthCm * 0.5 * HillSlope}, HillWidthCm, 0.0, track_zone_type.Landing)
        HillEndPos := vector3{Forward := LandStartPos.Forward + HillLengthCm, Left := ChuteL, Up := LandStartPos.Up - HillLengthCm * HillSlope}
        AppendPoint(HillEndPos, HillWidthCm, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := HillEndPos.Forward + 1800.0, Left := ChuteL, Up := HillEndPos.Up - 900.0 * HillSlope}, HillWidthCm, 0.0, track_zone_type.Landing)
        AppendPoint(vector3{Forward := HillEndPos.Forward + 3800.0, Left := ChuteL, Up := HillEndPos.Up - 1140.0 * HillSlope}, HillWidthCm, 0.0, track_zone_type.Landing)

        LandEndPos := vector3{Forward := HillEndPos.Forward + 5300.0, Left := ChuteL, Up := HillEndPos.Up - 1140.0 * HillSlope}
        EndZone := if (IsFinalJump?) { track_zone_type.Finish } else { track_zone_type.Dirt }
        AppendPoint(LandEndPos, 1420.0, 0.0, EndZone)

        set SkiJumpZones += array{
            ski_jump_zone_data{
                Index := SkiJumpIdx,
                TakeoffPos := TakeoffPos,
                LandingStartF := LandStartPos.Forward - 200.0,
                LandingEndF := LandEndPos.Forward + 1500.0,
                LandingStartUp := LandStartPos.Up,
                LandingEndUp := LandEndPos.Up,
                CenterLeftCm := ChuteL,
                AssistSpeedCm := AssistSpeedCm,
                AssistStartF := ChuteF + ChuteLengthCm * 0.35,
                Label := JumpLabel
            }
        }
        set SkiJumpIdx += 1

    # Long dramatic S-curved narrow timber suspension bridge over the alpine ravine.
    AddLongSBridge(DirSign:float)<transacts>:void =
        CallPos := vector3{Forward := CurF + 1000.0, Left := CurL, Up := CurU}
        AddCallout(track_callout_kind.NarrowBridge, CallPos, "PUENTE DE MADERA EN S", "Tablones estrechos · controla el gas")

        AppendPoint(vector3{Forward := CurF + 2600.0, Left := CurL, Up := CurU}, BaseWidth * 0.78, 0.0, track_zone_type.PrecisionBridge)

        SwayScale := RollRange(0.82, 1.18)
        Sway1 := DirSign * (420.0 + 950.0 * LevelFactor) * SwayScale
        Sway2 := -DirSign * (480.0 + 1050.0 * LevelFactor) * SwayScale
        BridgeLift := 110.0 * LevelFactor

        AppendPoint(vector3{Forward := CurF + 3400.0, Left := ClampFloat(CurL + Sway1, -5500.0, 5500.0), Up := ClampFloat(CurU + BridgeLift, 1300.0, 4000.0)}, BridgeWidth, 0.0, track_zone_type.PrecisionBridge)
        AppendPoint(vector3{Forward := CurF + 3600.0, Left := ClampFloat(CurL + Sway2, -5500.0, 5500.0), Up := ClampFloat(CurU + BridgeLift * 0.6, 1300.0, 4000.0)}, BridgeWidth * 0.94, 0.0, track_zone_type.PrecisionBridge)
        AppendPoint(vector3{Forward := CurF + 3400.0, Left := ClampFloat(CurL - Sway2 * 0.45, -5500.0, 5500.0), Up := CurU}, BridgeWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 2400.0, Left := CurL, Up := CurU}, BaseWidth, 0.0, track_zone_type.Dirt)

    # --- 0.3.0 sections for the 3D modes ------------------------------------------------------

    # Full 360-degree banked spiral, one road above the other (7 m per turn). It climbs, or goes down when
    # already high, and turns towards the center of the valley.
    AddSpiralSection()<transacts>:void =
        TowardsCenter := if (CurL > 0.0) { -1.0 } else { 1.0 }
        AddSpiralWithRise(TowardsCenter, if (CurU + 700.0 > 3700.0) { -700.0 } else { 700.0 })

    # One turn is 138 m of road in only 68 m of valley, so a high rise is the shortest way up to a ski tower.
    AddSpiralWithRise(DirSign:float, RiseCm:float)<transacts>:void =
        SideLabel := if (DirSign > 0.0) { "IZQUIERDA" } else { "DERECHA" }
        AddCallout(track_callout_kind.Hairpin, vector3{Forward := CurF + 1200.0, Left := CurL, Up := CurU}, "ESPIRAL PERALTADA", "Vuelta completa a {SideLabel} · suelta gas y sigue el peralte")
        RadiusCm := 2200.0
        SpiralWidth := ClampFloat(BaseWidth, 700.0, 860.0)
        SpiralBank := -DirSign * 0.28
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := CurL, Up := CurU}, SpiralWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 1150.0, Left := CurL, Up := CurU}, SpiralWidth, SpiralBank * 0.5, track_zone_type.Spiral)
        BaseF := CurF
        BaseL := CurL
        BaseU := CurU
        for (Idx := 1..11):
            Frac := IntToFloat(Idx) / 12.0
            Theta := Frac * 6.2831853
            AppendPoint(
                vector3{
                    Forward := BaseF + RadiusCm * Sin(Theta),
                    Left := BaseL + DirSign * RadiusCm * (1.0 - Cos(Theta)),
                    Up := BaseU + RiseCm * Frac
                },
                SpiralWidth,
                SpiralBank,
                track_zone_type.Spiral
            )
        # Leaves over (or under) its own entrance; the piers start again once clear of the lower turn.
        AppendPoint(vector3{Forward := BaseF, Left := BaseL, Up := BaseU + RiseCm}, SpiralWidth, SpiralBank * 0.5, track_zone_type.Spiral)
        AppendPoint(vector3{Forward := BaseF + 1150.0, Left := BaseL, Up := BaseU + RiseCm}, SpiralWidth, 0.0, track_zone_type.Spiral)
        AppendPoint(vector3{Forward := BaseF + 3000.0, Left := BaseL, Up := BaseU + RiseCm}, BaseWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := BaseF + 4200.0, Left := BaseL, Up := BaseU + RiseCm}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Jump with two landings: a narrow fast deck above and a wide road with waves below it.
    AddTwoLevelJumpSection()<transacts>:void =
        BaseU := ClampFloat(CurU, 1700.0, 3800.0)
        AddCallout(track_callout_kind.BigJump, vector3{Forward := CurF + 1200.0, Left := CurL, Up := BaseU}, "SALTO DE DOS ALTURAS", "Con velocidad: arriba y rápido · Sin ella: abajo y seguro")
        AppendPoint(vector3{Forward := CurF + 1900.0, Left := CurL, Up := BaseU}, BaseWidth, 0.0, track_zone_type.Ramp)
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := CurL, Up := BaseU + 300.0}, BaseWidth, 0.0, track_zone_type.JumpGap)
        TakeoffF := CurF
        set MoverDeckWidth = 540.0 - 100.0 * LevelFactor
        PlacePlatform(TakeoffF + 1150.0, BaseU + 230.0, 4000.0, vector3{}, 0.0, 0.0)
        set MoverDeckWidth = 460.0
        LowU := BaseU - 250.0
        AppendPoint(vector3{Forward := TakeoffF + 1500.0, Left := CurL, Up := LowU}, LandingWidth, 0.0, track_zone_type.Whoops)
        for (Idx := 0..2):
            AppendPoint(vector3{Forward := CurF + 500.0, Left := CurL, Up := LowU + 80.0}, LandingWidth, 0.0, track_zone_type.Whoops)
            AppendPoint(vector3{Forward := CurF + 500.0, Left := CurL, Up := LowU - 30.0}, LandingWidth, 0.0, track_zone_type.Whoops)
        AppendPoint(vector3{Forward := CurF + 700.0, Left := CurL, Up := LowU}, LandingWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 3200.0, Left := CurL, Up := LowU - 80.0}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Curved tunnel with snow walls and an open-slat roof.
    AddIceTunnelSection(DirSign:float)<transacts>:void =
        AddCallout(track_callout_kind.Hairpin, vector3{Forward := CurF + 1000.0, Left := CurL, Up := CurU}, "TÚNEL DE HIELO", "Curvas entre paredes de nieve · no frenes de golpe")
        TunnelWidth := ClampFloat(BaseWidth, 720.0, 900.0)
        SwayCm := DirSign * (650.0 + 450.0 * LevelFactor) * RollRange(0.88, 1.12)
        MidL := CurL
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := MidL, Up := CurU}, TunnelWidth, 0.0, track_zone_type.IceTunnel)
        AppendPoint(vector3{Forward := CurF + 1900.0, Left := ClampFloat(MidL + SwayCm, -5500.0, 5500.0), Up := CurU}, TunnelWidth, -DirSign * 0.10, track_zone_type.IceTunnel)
        AppendPoint(vector3{Forward := CurF + 1900.0, Left := ClampFloat(MidL - SwayCm, -5500.0, 5500.0), Up := CurU}, TunnelWidth, DirSign * 0.10, track_zone_type.IceTunnel)
        AppendPoint(vector3{Forward := CurF + 1900.0, Left := ClampFloat(MidL + SwayCm * 0.5, -5500.0, 5500.0), Up := CurU}, TunnelWidth, 0.0, track_zone_type.IceTunnel)
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := MidL, Up := CurU}, TunnelWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 1200.0, Left := MidL, Up := CurU}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Wood bridge with four missing pieces; every next piece is a little lower and every gap a little longer.
    AddBrokenBridgeSection()<transacts>:void =
        AddCallout(track_callout_kind.NarrowBridge, vector3{Forward := CurF + 1000.0, Left := CurL, Up := CurU}, "PUENTE ROTO", "¡Faltan tablones! Recto y sin soltar gas")
        PlankWidth := ClampFloat(BridgeWidth + 120.0, 460.0, 620.0)
        var DeckU:float = CurU
        AppendPoint(vector3{Forward := CurF + 1200.0, Left := CurL, Up := DeckU}, PlankWidth, 0.0, track_zone_type.PrecisionBridge)
        for (Idx := 0..3):
            EdgeF := CurF + 1150.0
            GapCm := 260.0 + 60.0 * LevelFactor + 35.0 * IntToFloat(Idx)
            AppendPoint(vector3{Forward := EdgeF, Left := CurL, Up := DeckU}, PlankWidth, 0.0, track_zone_type.VerticalLoop)
            AppendPoint(vector3{Forward := EdgeF + 60.0, Left := CurL, Up := DeckU}, PlankWidth, 0.0, track_zone_type.VerticalLoop)
            set DeckU -= 45.0
            AppendPoint(vector3{Forward := EdgeF + GapCm - 60.0, Left := CurL, Up := DeckU}, PlankWidth, 0.0, track_zone_type.VerticalLoop)
            AppendPoint(vector3{Forward := EdgeF + GapCm, Left := CurL, Up := DeckU}, PlankWidth, 0.0, track_zone_type.PrecisionBridge)
        AppendPoint(vector3{Forward := CurF + 1150.0, Left := CurL, Up := DeckU}, PlankWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 1200.0, Left := CurL, Up := DeckU}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Wide straight road with rocks on alternate sides.
    AddRockSlalomSection(FirstSide:float)<transacts>:void =
        AddCallout(track_callout_kind.Hairpin, vector3{Forward := CurF + 1000.0, Left := CurL, Up := CurU}, "ZIGZAG ENTRE ROCAS", "Rocas a un lado y a otro · elige pronto el hueco")
        RoadWidth := BaseWidth + 260.0
        AppendPoint(vector3{Forward := CurF + 1500.0, Left := CurL, Up := CurU}, RoadWidth, 0.0, track_zone_type.Dirt)
        FirstF := CurF + 900.0
        SpacingCm := 1700.0 - 250.0 * LevelFactor
        for (Idx := 0..5):
            Side := if (M := Mod[Idx, 2], M = 0) { FirstSide } else { -FirstSide }
            set TrialsMovers += array{
                trials_mover_data{
                    Kind := trials_mover_kind.Rock,
                    TopCenter := vector3{Forward := FirstF + SpacingCm * IntToFloat(Idx), Left := CurL + Side * RoadWidth * 0.24, Up := CurU},
                    LengthCm := RoadWidth * 0.32
                }
            }
        AppendPoint(vector3{Forward := FirstF + SpacingCm * 2.5, Left := CurL, Up := CurU}, RoadWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := FirstF + SpacingCm * 5.0 + 900.0, Left := CurL, Up := CurU}, RoadWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 1300.0, Left := CurL, Up := CurU}, BaseWidth, 0.0, track_zone_type.Dirt)

    # 24 m seesaw: slow riders wait for it to tip, fast riders use it as a ramp.
    AddGiantSeesawSection()<transacts>:void =
        AddCallout(track_callout_kind.TrialsObstacle, vector3{Forward := CurF + 1000.0, Left := CurL, Up := CurU}, "BALANCÍN GIGANTE", "Despacio se inclina · a fondo sales volando")
        BaseU := CurU
        set MoverDeckWidth = 740.0
        AppendPoint(vector3{Forward := CurF + 1100.0, Left := CurL, Up := BaseU}, MoverDeckWidth, 0.0, track_zone_type.WoodDeck)
        GapF := BeginMoverGap(1100.0)
        PlaceSeesaw(GapF + 20.0, BaseU, 2400.0)
        EndMoverGap(GapF + 2440.0, BaseU - 10.0)
        set MoverDeckWidth = 460.0
        AppendPoint(vector3{Forward := CurF + 2200.0, Left := CurL, Up := CurU}, LandingWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 1000.0, Left := CurL, Up := CurU}, BaseWidth, 0.0, track_zone_type.Dirt)

    # Two 0.3.0 layouts (A / B) per 3D mode. No section comes twice in a row.
    AddModernStage(Arch:track_archetype, IsLayoutB:logic)<transacts>:void =
        WaveCm := 100.0 + 30.0 * LevelFactor
        case (Arch):
            track_archetype.GlacierDescent =>
                if (IsLayoutB?):
                    AddIceTunnelSection(TurnSign)
                    AddWhoopsSection(5, 1030.0, WaveCm)
                    AddSafeCheckpoint()
                    AddBrokenBridgeSection()
                    AddSafeCheckpoint()
                    AddSpiralSection()
                    AddSafeCheckpoint()
                    AddIceTunnelSection(-TurnSign)
                    AddJumpFeature(2)
                    AddSafeCheckpoint()
                else:
                    AddSpiralSection()
                    AddIceTunnelSection(TurnSign)
                    AddSafeCheckpoint()
                    AddJumpFeature(2)
                    AddRockSlalomSection(TurnSign)
                    AddSafeCheckpoint()
                    AddIceTunnelSection(-TurnSign)
                    AddSafeCheckpoint()
                    AddTwoLevelJumpSection()
                    AddSafeCheckpoint()
            track_archetype.MountainPass =>
                if (IsLayoutB?):
                    AddRockSlalomSection(-TurnSign)
                    AddLongSBridge(TurnSign)
                    AddSafeCheckpoint()
                    AddSpiralSection()
                    AddSafeCheckpoint()
                    AddGiantSeesawSection()
                    AddSafeCheckpoint()
                    AddBankedHairpin(TurnSign, 420.0)
                    AddJumpFeature(1)
                    AddSafeCheckpoint()
                else:
                    AddSpiralSection()
                    AddBankedHairpin(-TurnSign, 420.0)
                    AddSafeCheckpoint()
                    AddRockSlalomSection(TurnSign)
                    AddSafeCheckpoint()
                    AddSpiralSection()
                    AddSafeCheckpoint()
                    AddTwoLevelJumpSection()
                    AddSafeCheckpoint()
            track_archetype.SkyBridges =>
                if (IsLayoutB?):
                    AddLongSBridge(-TurnSign)
                    AddJumpFeature(1)
                    AddSafeCheckpoint()
                    AddBrokenBridgeSection()
                    AddSafeCheckpoint()
                    AddSpiralSection()
                    AddSafeCheckpoint()
                    AddGiantSeesawSection()
                    AddSafeCheckpoint()
                else:
                    AddBrokenBridgeSection()
                    AddLongSBridge(TurnSign)
                    AddSafeCheckpoint()
                    AddGiantSeesawSection()
                    AddSafeCheckpoint()
                    AddTwoLevelJumpSection()
                    AddSafeCheckpoint()
                    AddBrokenBridgeSection()
                    AddSafeCheckpoint()
            track_archetype.WhoopsCanyon =>
                if (IsLayoutB?):
                    AddRockSlalomSection(TurnSign)
                    AddSafeCheckpoint()
                    AddWhoopsSection(6, 1000.0, WaveCm)
                    AddBrokenBridgeSection()
                    AddSafeCheckpoint()
                    AddTwoLevelJumpSection()
                    AddSafeCheckpoint()
                    AddSpiralSection()
                    AddWhoopsSection(5, 980.0, WaveCm)
                    AddSafeCheckpoint()
                else:
                    AddWhoopsSection(5, 980.0, WaveCm)
                    AddTwoLevelJumpSection()
                    AddSafeCheckpoint()
                    AddGiantSeesawSection()
                    AddSafeCheckpoint()
                    AddWhoopsSection(6, 1000.0, WaveCm)
                    AddRockSlalomSection(-TurnSign)
                    AddSafeCheckpoint()
                    AddJumpFeature(0)
                    AddSafeCheckpoint()
            _ =>
                if (IsLayoutB?):
                    AddTwoLevelJumpSection()
                    AddSafeCheckpoint()
                    AddGiantSeesawSection()
                    AddBankedHairpin(TurnSign, 280.0)
                    AddSafeCheckpoint()
                    AddSpiralSection()
                    AddSafeCheckpoint()
                    AddRockSlalomSection(-TurnSign)
                    AddSafeCheckpoint()
                else:
                    AddSpiralSection()
                    AddSafeCheckpoint()
                    AddRockSlalomSection(TurnSign)
                    AddJumpFeature(0)
                    AddSafeCheckpoint()
                    AddTwoLevelJumpSection()
                    AddSafeCheckpoint()
                    AddBrokenBridgeSection()
                    AddSafeCheckpoint()

    # Risk/Reward Bifurcation (DifficultyLevel >= 3).
    AddRiskRewardFork(SafeDirSign:float)<transacts>:void =
        SplitPos := vector3{Forward := CurF, Left := CurL, Up := CurU}
        set ForkSplitPos = SplitPos
        set HasFork = true

        AddCallout(track_callout_kind.Fork, SplitPos, "BIFURCACIÓN RIESGO/PREMIO", "Recto: atajo de madera · Lateral: ruta segura")

        StartF := CurF
        StartL := CurL
        StartU := CurU

        SafeSwingL := ClampFloat(StartL + SafeDirSign * (2450.0 + 750.0 * LevelFactor), -5700.0, 5700.0)
        SafeMidL := ClampFloat(StartL + SafeDirSign * (2750.0 + 850.0 * LevelFactor), -5800.0, 5800.0)
        SafeBank := ClampFloat(-SafeDirSign * (MaxBank * 0.9), -0.22, 0.22)
        JoinL := ClampFloat(StartL * 0.4, -3500.0, 3500.0)
        JoinU := ClampFloat(StartU + 140.0, 1350.0, 3900.0)

        AppendPoint(vector3{Forward := StartF + 2400.0, Left := LerpFloat(StartL, SafeSwingL, 0.55), Up := StartU + 40.0}, BaseWidth + 120.0, SafeBank * 0.6, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := StartF + 5600.0, Left := SafeMidL, Up := ClampFloat(StartU + 120.0, 1350.0, 3950.0)}, BaseWidth + 140.0, SafeBank, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := StartF + 9400.0, Left := SafeSwingL, Up := ClampFloat(StartU + 160.0, 1350.0, 3950.0)}, BaseWidth + 120.0, SafeBank * 0.75, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := StartF + 12400.0, Left := LerpFloat(SafeSwingL, JoinL, 0.70), Up := JoinU}, BaseWidth + 160.0, 0.0, track_zone_type.Dirt)
        JoinPos := vector3{Forward := StartF + 14200.0, Left := JoinL, Up := JoinU}
        AppendPoint(JoinPos, BaseWidth + 220.0, 0.0, track_zone_type.Dirt)

        ShortDirL := ClampFloat(StartL - SafeDirSign * 750.0, -5200.0, 5200.0)
        ShortcutWidth := ClampFloat(BridgeWidth * 0.92, 280.0, 440.0)
        set ForkPoints = array{
            spline_control_point{
                Position := vector3{Forward := StartF - 1200.0, Left := StartL, Up := StartU},
                WidthCm := BaseWidth * 0.85,
                BankRad := 0.0,
                Zone := track_zone_type.PrecisionBridge
            },
            spline_control_point{
                Position := vector3{Forward := StartF, Left := StartL, Up := StartU},
                WidthCm := BaseWidth * 0.72,
                BankRad := 0.0,
                Zone := track_zone_type.PrecisionBridge
            },
            spline_control_point{
                Position := vector3{Forward := StartF + 2600.0, Left := ShortDirL, Up := StartU + 20.0},
                WidthCm := ShortcutWidth,
                BankRad := 0.0,
                Zone := track_zone_type.PrecisionBridge
            },
            spline_control_point{
                Position := vector3{Forward := StartF + 5600.0, Left := ShortDirL, Up := StartU + 60.0},
                WidthCm := ShortcutWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Ramp
            },
            spline_control_point{
                Position := vector3{Forward := StartF + 7200.0, Left := LerpFloat(ShortDirL, JoinL, 0.45), Up := ClampFloat(StartU + JumpKickRise + 90.0, 1400.0, 4150.0)},
                WidthCm := ShortcutWidth,
                BankRad := 0.0,
                Zone := track_zone_type.JumpGap
            },
            spline_control_point{
                Position := vector3{Forward := StartF + 7200.0 + JumpGapSpan * 0.95, Left := LerpFloat(ShortDirL, JoinL, 0.78), Up := ClampFloat(JoinU + 140.0, 1350.0, 4050.0)},
                WidthCm := BaseWidth * 0.88,
                BankRad := 0.0,
                Zone := track_zone_type.Landing
            },
            spline_control_point{
                Position := vector3{Forward := StartF + 12400.0, Left := JoinL, Up := JoinU + 20.0},
                WidthCm := BaseWidth,
                BankRad := 0.0,
                Zone := track_zone_type.Dirt
            },
            spline_control_point{
                Position := JoinPos,
                WidthCm := BaseWidth + 160.0,
                BankRad := 0.0,
                Zone := track_zone_type.Dirt
            },
            spline_control_point{
                Position := vector3{Forward := StartF + 15800.0, Left := JoinL, Up := JoinU},
                WidthCm := BaseWidth + 160.0,
                BankRad := 0.0,
                Zone := track_zone_type.Dirt
            }
        }

    # Final signature big air + recentered golden summit finish deck facing Gorila Kaiju.
    AddSummitFinish()<transacts>:vector3 =
        AppendPoint(vector3{Forward := CurF + 3200.0, Left := CurL * 0.35, Up := ClampFloat(CurU + 80.0, 1350.0, 3900.0)}, BaseWidth, 0.0, track_zone_type.Dirt)
        AppendPoint(vector3{Forward := CurF + 2600.0, Left := 0.0, Up := ClampFloat(CurU + 110.0, 1350.0, 3900.0)}, BaseWidth, 0.0, track_zone_type.Ramp)

        CallPos := vector3{Forward := CurF - 800.0, Left := 0.0, Up := CurU}
        AddCallout(track_callout_kind.Finish, CallPos, "SALTO FINAL A LA CIMA", "¡Último vuelo hacia la meta dorada!")

        AppendPoint(vector3{Forward := CurF + 1700.0, Left := 0.0, Up := ClampFloat(CurU + JumpKickRise * 1.12, 1450.0, 4150.0)}, BaseWidth - 20.0, 0.0, track_zone_type.JumpGap)
        AppendPoint(vector3{Forward := CurF + JumpGapSpan * 1.12, Left := 0.0, Up := ClampFloat(CurU - 180.0, 1320.0, 4000.0)}, LandingWidth + 120.0, 0.0, track_zone_type.Landing)

        FinishPos := vector3{Forward := CurF + 3400.0, Left := 0.0, Up := ClampFloat(CurU - 150.0, 1300.0, 3950.0)}
        AppendPoint(FinishPos, BaseWidth + 240.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := FinishPos.Forward + 2600.0, Left := 0.0, Up := FinishPos.Up}, BaseWidth + 420.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := FinishPos.Forward + 3800.0, Left := 0.0, Up := FinishPos.Up}, BaseWidth + 420.0, 0.0, track_zone_type.Finish)
        FinishPos

    # Forest stage: leaves the village, goes down to the valley floor and crosses the forest at ground level.
    # Seen from above the path is always the same, because the trees are placed by hand in the level along these
    # points. The variant changes its height and its pieces: 0 = classic, 1 = walkway among the treetops,
    # 2 = hills, 3 = jump after jump.
    AddForestStage(Variant:int)<transacts>:vector3 =
        KickCm := 60.0 * LevelFactor
        AddCallout(track_callout_kind.StepDown, vector3{Forward := 9600.0, Left := 0.0, Up := 1400.0}, "BAJADA AL BOSQUE", "Sigue el camino · si te alejas vuelves al checkpoint")
        AddCallout(track_callout_kind.NarrowBridge, vector3{Forward := 22400.0, Left := 1155.0, Up := 240.0}, "PUENTE DEL ARROYO", "Tablones de madera · no te salgas")
        if (Variant = 1):
            AddCallout(track_callout_kind.NarrowBridge, vector3{Forward := 33300.0, Left := -1594.0, Up := 380.0}, "PASARELA DE LAS COPAS", "Arriba, entre los árboles · no te caigas")
            AddCallout(track_callout_kind.NarrowBridge, vector3{Forward := 52000.0, Left := 300.0, Up := 520.0}, "PASARELA DE LAS COPAS", "Arriba, entre los árboles · no te caigas")
            AddCallout(track_callout_kind.BigJump, vector3{Forward := 60500.0, Left := 3566.0, Up := 700.0}, "SALTO DEL LEÑADOR", "Acelera en la rampa y aterriza en el camino")
        else if (Variant = 2):
            AddCallout(track_callout_kind.Whoops, vector3{Forward := 32000.0, Left := -2208.0, Up := 250.0}, "COLINAS DEL BOSQUE", "Sube y baja entre los pinos · cuidado con las rocas")
            AddCallout(track_callout_kind.Whoops, vector3{Forward := 50000.0, Left := -505.0, Up := 300.0}, "COLINAS DEL BOSQUE", "Sube y baja entre los pinos · cuidado con las rocas")
            AddCallout(track_callout_kind.Whoops, vector3{Forward := 73000.0, Left := -2667.0, Up := 300.0}, "COLINAS DEL BOSQUE", "Sube y baja entre los pinos · cuidado con las rocas")
        else:
            AddCallout(track_callout_kind.BigJump, vector3{Forward := 33300.0, Left := -1594.0, Up := 130.0}, "SALTO DEL LEÑADOR", "Acelera en la rampa y aterriza en el camino")
            AddCallout(track_callout_kind.BigJump, vector3{Forward := 52000.0, Left := 300.0, Up := 130.0}, "SALTO DEL LEÑADOR", "Acelera en la rampa y aterriza en el camino")
            AddCallout(track_callout_kind.BigJump, vector3{Forward := 75000.0, Left := -1772.0, Up := 130.0}, "SALTO DEL LEÑADOR", "Acelera en la rampa y aterriza en el camino")
            if (Variant = 3):
                AddCallout(track_callout_kind.BigJump, vector3{Forward := 42000.0, Left := 1163.0, Up := 130.0}, "SALTO TRAS SALTO", "Dos seguidos · aterriza recto y sigue a fondo")
                AddCallout(track_callout_kind.BigJump, vector3{Forward := 56500.0, Left := 2739.0, Up := 130.0}, "SALTO DEL LEÑADOR", "Acelera en la rampa y aterriza en el camino")
                AddCallout(track_callout_kind.BigJump, vector3{Forward := 86000.0, Left := 704.0, Up := 150.0}, "SALTO DEL LEÑADOR", "Acelera en la rampa y aterriza en el camino")
            else:
                AddCallout(track_callout_kind.Whoops, vector3{Forward := 42000.0, Left := 1163.0, Up := 110.0}, "BADENES DEL BOSQUE", "Dos lomas seguidas entre los árboles")
                AddCallout(track_callout_kind.NarrowBridge, vector3{Forward := 62300.0, Left := 2913.0, Up := 280.0}, "PUENTE DEL MIRADOR", "Pasa por encima del bosque sin salirte")
        AddCallout(track_callout_kind.Finish, vector3{Forward := 90800.0, Left := 0.0, Up := 110.0}, "SALIDA DEL BOSQUE", "¡Recta final hacia la meta dorada!")

        # (Forward, Up, zone) that replace the ones of the classic route. The village stretches do not go above
        # Up 230 in any variant, or the snow slopes would bury the cabins.
        Changes:[]tuple(float, float, track_zone_type) = if (Variant = 1):
            array{
                (32000.0, 160.0, track_zone_type.Forest), (33300.0, 380.0, track_zone_type.Forest), (34500.0, 600.0, track_zone_type.WoodDeck),
                (35900.0, 700.0, track_zone_type.WoodDeck), (37400.0, 700.0, track_zone_type.WoodDeck), (40000.0, 700.0, track_zone_type.WoodDeck),
                (42000.0, 620.0, track_zone_type.WoodDeck), (42800.0, 560.0, track_zone_type.WoodDeck), (43600.0, 480.0, track_zone_type.WoodDeck),
                (44400.0, 380.0, track_zone_type.Forest), (45200.0, 260.0, track_zone_type.Forest), (46600.0, 130.0, track_zone_type.Forest),
                (50000.0, 220.0, track_zone_type.Forest), (52000.0, 520.0, track_zone_type.WoodDeck), (53300.0, 700.0, track_zone_type.WoodDeck),
                (54900.0, 760.0, track_zone_type.WoodDeck), (56500.0, 760.0, track_zone_type.WoodDeck), (58500.0, 720.0, track_zone_type.WoodDeck),
                (60500.0, 700.0, track_zone_type.Ramp), (62300.0, 860.0 + KickCm, track_zone_type.JumpGap), (64000.0, 640.0, track_zone_type.WoodDeck),
                (75000.0, 230.0, track_zone_type.Forest), (76300.0, 110.0, track_zone_type.Forest), (77700.0, 230.0, track_zone_type.Forest)
            }
        else if (Variant = 2):
            array{
                (32000.0, 250.0, track_zone_type.Forest), (33300.0, 480.0, track_zone_type.Forest), (34500.0, 520.0, track_zone_type.Forest),
                (35900.0, 300.0, track_zone_type.Forest), (37400.0, 120.0, track_zone_type.Forest), (40000.0, 420.0, track_zone_type.Forest),
                (42000.0, 520.0, track_zone_type.Forest), (42800.0, 430.0, track_zone_type.Forest), (43600.0, 330.0, track_zone_type.Forest),
                (44400.0, 240.0, track_zone_type.Forest), (45200.0, 170.0, track_zone_type.Forest), (50000.0, 300.0, track_zone_type.Forest),
                (52000.0, 560.0, track_zone_type.Forest), (53300.0, 470.0, track_zone_type.Forest), (54900.0, 260.0, track_zone_type.Forest),
                (58500.0, 400.0, track_zone_type.Forest), (60500.0, 600.0, track_zone_type.Forest), (62300.0, 480.0, track_zone_type.Forest),
                (64000.0, 300.0, track_zone_type.Forest), (67000.0, 140.0, track_zone_type.Forest), (68600.0, 320.0, track_zone_type.Forest),
                (69800.0, 170.0, track_zone_type.Forest), (73000.0, 300.0, track_zone_type.Forest), (75000.0, 480.0, track_zone_type.Forest),
                (76300.0, 300.0, track_zone_type.Forest), (77700.0, 130.0, track_zone_type.Forest), (79200.0, 330.0, track_zone_type.Forest),
                (80600.0, 140.0, track_zone_type.Forest)
            }
        else if (Variant = 3):
            array{
                (42000.0, 130.0, track_zone_type.Ramp), (42800.0, 330.0, track_zone_type.JumpGap), (43600.0, 200.0, track_zone_type.Forest),
                (44400.0, 130.0, track_zone_type.Ramp), (45200.0, 330.0, track_zone_type.JumpGap), (46600.0, 130.0, track_zone_type.Forest),
                (56500.0, 130.0, track_zone_type.Ramp), (58500.0, 440.0 + KickCm, track_zone_type.JumpGap), (60500.0, 240.0, track_zone_type.Forest),
                (86000.0, 130.0, track_zone_type.Ramp), (87600.0, 330.0, track_zone_type.JumpGap), (89200.0, 150.0, track_zone_type.Forest)
            }
        else:
            array{}

        PathWidth := (840.0 - 130.0 * LevelFactor) * WidthScale
        FinishPos := vector3{Forward := 95000.0, Left := 0.0, Up := 110.0}
        # (Forward, Left, Up, zone). The editor script that plants the trees uses the same points.
        Route := array{
            (8800.0, 0.0, 1480.0, track_zone_type.Dirt),
            (11200.0, 287.0, 1120.0, track_zone_type.Dirt),
            (13600.0, 999.0, 640.0, track_zone_type.Forest),
            (16000.0, 1763.0, 270.0, track_zone_type.Forest),
            (18500.0, 2187.0, 140.0, track_zone_type.Forest),
            (21000.0, 1819.0, 140.0, track_zone_type.Forest),
            (22400.0, 1155.0, 240.0, track_zone_type.Forest),
            (23300.0, 607.0, 330.0, track_zone_type.WoodDeck),
            (25700.0, -1007.0, 330.0, track_zone_type.Forest),
            (26900.0, -1719.0, 220.0, track_zone_type.Forest),
            (28500.0, -2383.0, 110.0, track_zone_type.Forest),
            (30000.0, -2600.0, 110.0, track_zone_type.Forest),
            (32000.0, -2208.0, 110.0, track_zone_type.Forest),
            (33300.0, -1594.0, 130.0, track_zone_type.Ramp),
            (34500.0, -871.0, 330.0 + KickCm, track_zone_type.JumpGap),
            (35900.0, 22.0, 230.0, track_zone_type.Forest),
            (37400.0, 853.0, 120.0, track_zone_type.Forest),
            (40000.0, 1500.0, 110.0, track_zone_type.Forest),
            (42000.0, 1163.0, 110.0, track_zone_type.Forest),
            (42800.0, 872.0, 230.0, track_zone_type.Forest),
            (43600.0, 530.0, 110.0, track_zone_type.Forest),
            (44400.0, 170.0, 230.0, track_zone_type.Forest),
            (45200.0, -172.0, 110.0, track_zone_type.Forest),
            (46600.0, -631.0, 110.0, track_zone_type.Forest),
            (48000.0, -800.0, 110.0, track_zone_type.Forest),
            (50000.0, -505.0, 110.0, track_zone_type.Forest),
            (52000.0, 300.0, 130.0, track_zone_type.Ramp),
            (53300.0, 999.0, 400.0 + KickCm, track_zone_type.JumpGap),
            (54900.0, 1914.0, 270.0, track_zone_type.Forest),
            (56500.0, 2739.0, 120.0, track_zone_type.Forest),
            (58500.0, 3433.0, 110.0, track_zone_type.Forest),
            (60500.0, 3566.0, 160.0, track_zone_type.Forest),
            (62300.0, 2913.0, 280.0, track_zone_type.Forest),
            (64000.0, 1671.0, 420.0, track_zone_type.WoodDeck),
            (67000.0, -1071.0, 420.0, track_zone_type.Forest),
            (68600.0, -2255.0, 230.0, track_zone_type.Forest),
            (69800.0, -2808.0, 120.0, track_zone_type.Forest),
            (71000.0, -3000.0, 110.0, track_zone_type.Forest),
            (73000.0, -2667.0, 110.0, track_zone_type.Forest),
            (75000.0, -1772.0, 130.0, track_zone_type.Ramp),
            (76300.0, -1020.0, 360.0 + KickCm, track_zone_type.JumpGap),
            (77700.0, -194.0, 240.0, track_zone_type.Forest),
            (79200.0, 564.0, 115.0, track_zone_type.Forest),
            (80600.0, 1034.0, 110.0, track_zone_type.Forest),
            (82000.0, 1200.0, 110.0, track_zone_type.Forest),
            (84000.0, 1060.0, 110.0, track_zone_type.Forest),
            (86000.0, 704.0, 210.0, track_zone_type.Forest),
            (87600.0, 375.0, 110.0, track_zone_type.Forest),
            (89200.0, 115.0, 220.0, track_zone_type.Forest),
            (90800.0, 0.0, 110.0, track_zone_type.Forest),
            (92600.0, 0.0, 110.0, track_zone_type.Forest)
        }
        for (Step : Route):
            var StepUp:float = Step(2)
            var StepZone:track_zone_type = Step(3)
            for (Change : Changes, Change(0) = Step(0)):
                set StepUp = Change(1)
                set StepZone = Change(2)
            Pos := vector3{Forward := Step(0), Left := Step(1), Up := StepUp}
            StepWidth := if (StepZone = track_zone_type.WoodDeck) { PathWidth * 0.80 } else { PathWidth }
            AppendPoint(Pos, StepWidth, 0.0, StepZone)
            # The four checkpoints sit on the outermost point of a bend, where the path runs straight ahead.
            if (Step(0) = 30000.0 or Step(0) = 48000.0 or Step(0) = 71000.0 or Step(0) = 82000.0):
                set Checkpoints += array{
                    track_checkpoint_data{
                        Index := CheckpointIdx,
                        Position := Pos,
                        YawRad := 0.0,
                        ForwardDir := vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
                        DistanceCm := ApproxDist
                    }
                }
                set CheckpointIdx += 1

        AppendPoint(FinishPos, PathWidth + 240.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := 97600.0, Left := 0.0, Up := 110.0}, PathWidth + 420.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := 98800.0, Left := 0.0, Up := 110.0}, PathWidth + 420.0, 0.0, track_zone_type.Finish)

        # Rocks on one side of the path, away from jumps, bridges and checkpoints. More of them on high levels.
        RockSpots := array{
            (18500.0, 2187.0, 140.0), (21000.0, 1819.0, 140.0), (28500.0, -2383.0, 110.0), (40000.0, 1500.0, 110.0),
            (50000.0, -505.0, 110.0), (58500.0, 3433.0, 110.0), (60500.0, 3566.0, 160.0), (73000.0, -2667.0, 110.0),
            (80600.0, 1034.0, 110.0), (84000.0, 1060.0, 110.0), (87600.0, 375.0, 110.0)
        }
        for (Spot : RockSpots):
            Chance := RollRange(0.0, 1.0)
            Side := if (RollRange(-1.0, 1.0) >= 0.0) { 1.0 } else { -1.0 }
            var RockUp:float = Spot(2)
            # No rocks on ramps, walkways or the landing of the variant 3 jump.
            var IsFree:logic = if (Variant = 3, Spot(0) = 60500.0) { false } else { true }
            for (Change : Changes, Change(0) = Spot(0)):
                set RockUp = Change(1)
                if (Change(2) <> track_zone_type.Forest):
                    set IsFree = false
            if (IsFree?, Chance <= 0.45 + 0.55 * LevelFactor):
                set TrialsMovers += array{
                    trials_mover_data{
                        Kind := trials_mover_kind.Rock,
                        TopCenter := vector3{Forward := Spot(0), Left := Spot(1) + Side * PathWidth * 0.27, Up := RockUp},
                        LengthCm := PathWidth * 0.28
                    }
                }
        FinishPos

    # Showcase track: an easy jump leaving the village, the first half of the forest, a climb above the treetops and
    # a big ski jump to finish. Until ShowcaseForestEndCm the plan is the one of AddForestStage, because the trees
    # leave room only along those points.
    AddShowcaseStage()<transacts>:vector3 =
        set MaxCheckpointUp = 9000.0
        AddCallout(track_callout_kind.BigJump, vector3{Forward := 8800.0, Left := 0.0, Up := 1510.0}, "PRIMER SALTO", "Acelera recto · la bajada te recoge")
        AddCallout(track_callout_kind.StepDown, vector3{Forward := 13600.0, Left := 999.0, Up := 640.0}, "BAJADA AL BOSQUE", "Sigue el camino · si te alejas vuelves al checkpoint")
        AddCallout(track_callout_kind.NarrowBridge, vector3{Forward := 22400.0, Left := 1155.0, Up := 240.0}, "PUENTE DEL ARROYO", "Tablones de madera · no te salgas")
        AddCallout(track_callout_kind.BigJump, vector3{Forward := 33300.0, Left := -1594.0, Up := 130.0}, "SALTO DEL LEÑADOR", "Acelera en la rampa y aterriza en el camino")
        AddCallout(track_callout_kind.NarrowBridge, vector3{Forward := 43600.0, Left := 530.0, Up := 800.0}, "PASARELA DE LAS COPAS", "Arriba, entre los árboles · no te caigas")

        PathWidth := 840.0
        # First jump: at full speed with turbo the bike flies straight for about 40 m, so the landing goes straight on and
        # is very wide. The bend towards the forest starts after it.
        # (Forward, Left, Up, width, zone)
        FirstJump := array{
            (8800.0, 0.0, 1510.0, 840.0, track_zone_type.Ramp),
            (10000.0, 0.0, 1600.0, 900.0, track_zone_type.JumpGap),
            # Dirt, not Forest: the snow banks are three times as wide as the road is high and would bury the cabins.
            (11300.0, 0.0, 1290.0, 1300.0, track_zone_type.Dirt),
            (12900.0, 120.0, 900.0, 1300.0, track_zone_type.Dirt),
            (14600.0, 800.0, 520.0, 1150.0, track_zone_type.Forest),
            (16500.0, 1700.0, 250.0, 950.0, track_zone_type.Forest)
        }
        for (Step : FirstJump):
            AppendPoint(vector3{Forward := Step(0), Left := Step(1), Up := Step(2)}, Step(3), 0.0, Step(4))

        # (Forward, Left, Up, zone)
        Route := array{
            (18500.0, 2187.0, 140.0, track_zone_type.Forest),
            (21000.0, 1819.0, 140.0, track_zone_type.Forest),
            (22400.0, 1155.0, 240.0, track_zone_type.Forest),
            (23300.0, 607.0, 330.0, track_zone_type.WoodDeck),
            (25700.0, -1007.0, 330.0, track_zone_type.Forest),
            (26900.0, -1719.0, 220.0, track_zone_type.Forest),
            (28500.0, -2383.0, 110.0, track_zone_type.Forest),
            (30000.0, -2600.0, 110.0, track_zone_type.Forest),
            (32000.0, -2208.0, 110.0, track_zone_type.Forest),
            (33300.0, -1594.0, 130.0, track_zone_type.Ramp),
            (34500.0, -871.0, 330.0, track_zone_type.JumpGap),
            (35900.0, 22.0, 230.0, track_zone_type.Forest),
            (37400.0, 853.0, 120.0, track_zone_type.Forest),
            (40000.0, 1500.0, 110.0, track_zone_type.Forest),
            (42000.0, 1163.0, 330.0, track_zone_type.WoodDeck),
            (42800.0, 872.0, 560.0, track_zone_type.WoodDeck),
            (43600.0, 530.0, 800.0, track_zone_type.WoodDeck),
            (44400.0, 170.0, 1040.0, track_zone_type.WoodDeck),
            (45200.0, -172.0, 1280.0, track_zone_type.WoodDeck),
            (46600.0, -631.0, 1700.0, track_zone_type.WoodDeck),
            (48000.0, -800.0, 2120.0, track_zone_type.WoodDeck),
            (50500.0, -500.0, 2870.0, track_zone_type.WoodDeck),
            (53500.0, 0.0, 3770.0, track_zone_type.WoodDeck),
            (56200.0, 0.0, 4560.0, track_zone_type.Dirt)
        }
        for (Step : Route):
            Pos := vector3{Forward := Step(0), Left := Step(1), Up := Step(2)}
            AppendPoint(Pos, PathWidth, 0.0, Step(3))
            # On the outermost point of a bend, where the path runs straight ahead.
            if (Step(0) = 18500.0 or Step(0) = 30000.0 or Step(0) = 40000.0):
                set Checkpoints += array{
                    track_checkpoint_data{
                        Index := CheckpointIdx,
                        Position := Pos,
                        YawRad := 0.0,
                        ForwardDir := vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
                        DistanceCm := ApproxDist
                    }
                }
                set CheckpointIdx += 1

        # Fourth checkpoint at the top of the tower. The hill ends at Up 1325, over the trees.
        AddSafeCheckpoint()
        AddSkiJumpChute(6000.0, 1150.0, 3200.0, 1000.0, 0.45, 1400.0, 1700.0, 2700.0, true, "GRAN TRAMPOLÍN OLÍMPICO")
        AddSkiJumpFinishApron()

    # Flat golden Olympic finish apron after the final Ski Jump landing hill.
    AddSkiJumpFinishApron()<transacts>:vector3 =
        FinishPos := vector3{Forward := CurF + 1800.0, Left := 0.0, Up := CurU}
        AppendPoint(FinishPos, 1500.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := FinishPos.Forward + 2800.0, Left := 0.0, Up := FinishPos.Up}, 1600.0, 0.0, track_zone_type.Finish)
        AppendPoint(vector3{Forward := FinishPos.Forward + 4000.0, Left := 0.0, Up := FinishPos.Up}, 1600.0, 0.0, track_zone_type.Finish)
        FinishPos

# Resolves display name and primary PBR road surface for a specific archetype and level.
ResolveThemeForArchetype<public>(Arch:track_archetype, SafeLevel:int)<computes>:tuple(track_archetype, string, track_surface_type, string) =
    case (Arch):
        track_archetype.SkiJumping =>
            (track_archetype.SkiJumping, "SKI JUMPING ALPINO", track_surface_type.SnowTrack, "NIEVE DE TRAMPOLÍN")
        track_archetype.AlpineTrials =>
            (track_archetype.AlpineTrials, "TRIALS ALPINO 2.5D", track_surface_type.Dirt, "PISTA TRIALS 2.5D")
        track_archetype.AlpineGrandPrix =>
            (track_archetype.AlpineGrandPrix, "GRAND PRIX ALPINO", track_surface_type.Asphalt, "CARRETERA MODULAR")
        track_archetype.GlacierDescent =>
            (track_archetype.GlacierDescent, "DESCENSO GLACIAR", track_surface_type.SnowTrack, "NIEVE COMPACTA")
        track_archetype.MountainPass =>
            (track_archetype.MountainPass, "PUERTO DE MONTAÑA", track_surface_type.Asphalt, "ASFALTO ALPINO")
        track_archetype.SkyBridges =>
            (track_archetype.SkyBridges, "PUENTES DEL ABISMO", track_surface_type.Gravel, "GRAVA ALTA MONTAÑA")
        track_archetype.WhoopsCanyon =>
            IsEven := if (M2 := Mod[SafeLevel, 2], M2 = 0) { true } else { false }
            if (IsEven?):
                (track_archetype.WhoopsCanyon, "CAÑÓN DE WHOOPS", track_surface_type.SnowTrack, "NIEVE COMPACTA")
            else:
                (track_archetype.WhoopsCanyon, "CAÑÓN DE WHOOPS", track_surface_type.Dirt, "TIERRA ALPINA")
        track_archetype.AlpineForest =>
            (track_archetype.AlpineForest, "BOSQUE ALPINO", track_surface_type.Dirt, "CAMINO DE BOSQUE")
        _ =>
            IsHigh := if (SafeLevel >= 9) { true } else { false }
            if (IsHigh?):
                (track_archetype.AlpineRidge, "CRESTA ALPINA", track_surface_type.Gravel, "GRAVA ALTA MONTAÑA")
            else:
                (track_archetype.AlpineRidge, "CRESTA ALPINA", track_surface_type.Dirt, "TIERRA ALPINA")

# Selects stage archetype deterministically across the 9-archetype Arcade Mix cycle:
#   Lv 1: Cresta Alpina     | Lv 2: Ski Jumping Alpino | Lv 3: Trials Alpino 2.5D (78° oblique camera!)
#   Lv 4: Grand Prix Alpino | Lv 5: Descenso Glaciar   | Lv 6: Puerto de Montaña
#   Lv 7: Puentes del Abismo| Lv 8: Cañón de Whoops   | Lv 9: Bosque Alpino
ResolveStageTheme<public>(Seed:int, SafeLevel:int)<computes>:tuple(track_archetype, string, track_surface_type, string) =
    ArchIdx := if (M := Mod[SafeLevel - 1, ArchetypeCount]) { M } else { 0 }
    PickedArch := GetArchetypeFromIndex(ArchIdx)
    ResolveThemeForArchetype(PickedArch, SafeLevel)

# Computes fair deterministic Par Time (seconds) for Medal grading (Platinum/Gold/Silver/Bronze).
ComputeStageParTime<public>(Arch:track_archetype, TotalLengthCm:float)<computes>:float =
    case (Arch):
        track_archetype.AlpineTrials =>
            ClampFloat(TotalLengthCm / 1020.0, 46.0, 74.0)
        track_archetype.AlpineGrandPrix =>
            ClampFloat(TotalLengthCm / 1420.0, 50.0, 82.0)
        track_archetype.SkiJumping =>
            ClampFloat(TotalLengthCm / 1380.0, 56.0, 88.0)
        _ =>
            ClampFloat(TotalLengthCm / 1300.0, 54.0, 92.0)

# Generates a deterministic modular point-to-point alpine motocross stage using Arcade Mix progression.
GenerateAlpineTrack<public>(Seed:int, DifficultyLevel:int)<transacts>:generated_track_data =
    GenerateAlpineTrackWithMode(Seed, DifficultyLevel, false, track_archetype.AlpineRidge, 0)

# Track difficulty 0.0 .. 1.0. Vertigo, Glacier and Extreme (cups 1..3) start as if they were 1, 2 and 3 levels
# ahead of the Classic Cup. Freestyle (cup 4) is like the Classic Cup.
GetTrackLevelFactor<public>(CupIdx:int, SafeLevel:int)<computes>:float =
    CupSteps := if (CupIdx >= 1 and CupIdx <= 3) { CupIdx } else { 0 }
    ClampFloat(IntToFloat(SafeLevel - 1 + CupSteps) * 0.22, 0.0, 1.0)

# From level 6 the factor above is already at its top in every cup, so the harder cups also have a narrower road.
# Trials and Grand Prix keep their width: they are built with fixed size pieces.
GetCupWidthScale<public>(CupIdx:int, Arch:track_archetype)<computes>:float =
    if (Arch = track_archetype.AlpineTrials or Arch = track_archetype.AlpineGrandPrix):
        1.0
    else if (CupIdx = 1):
        0.97
    else if (CupIdx = 2):
        0.94
    else if (CupIdx = 3):
        0.90
    else:
        1.0

# Generates a deterministic stage either following Arcade Mix (LockArchetype = false)
# or locked to a player-selected archetype (LockArchetype = true).
GenerateAlpineTrackWithMode<public>(
    Seed:int,
    DifficultyLevel:int,
    LockArchetype:logic,
    ForcedArchetype:track_archetype,
    CupIdx:int
)<transacts>:generated_track_data =
    SafeLevel := if (DifficultyLevel < 1) { 1 } else { DifficultyLevel }
    LevelFactor := GetTrackLevelFactor(CupIdx, SafeLevel)

    Theme := if (LockArchetype?):
        ResolveThemeForArchetype(ForcedArchetype, SafeLevel)
    else:
        ResolveStageTheme(Seed, SafeLevel)
    StageArch := Theme(0)
    IsShowcase := if (Seed = ShowcaseTrackSeed and StageArch = track_archetype.AlpineForest) { true } else { false }
    ArchName := if (IsShowcase?) { "PISTA DE ESTRENO" } else { Theme(1) }
    StageSurf := Theme(2)
    SurfName := Theme(3)

    WidthScale := GetCupWidthScale(CupIdx, StageArch)
    BaseWidth := (900.0 - 210.0 * LevelFactor) * WidthScale        # Classic: 9.0 m (Lv1) -> 6.9 m (Lv6+)
    BridgeWidth := 500.0 - 180.0 * LevelFactor      # 5.0 m (Lv1) -> 3.2 m (Lv6+)
    LandingWidth := BaseWidth + 190.0
    CurveAmp := 1300.0 + 1900.0 * LevelFactor
    ElevSwing := 320.0 + 620.0 * LevelFactor
    JumpKickRise := 260.0 + 230.0 * LevelFactor
    JumpGapSpan := 1050.0 + 440.0 * LevelFactor
    MaxBank := 0.09 + 0.14 * LevelFactor

    InitRng := Abs(Seed * 7919 + SafeLevel * 104729) + 17
    SignStep := NextRandomRange(InitRng, -1.0, 1.0)
    InitTurnSign := if (SignStep(1) >= 0.0) { 1.0 } else { -1.0 }

    Builder := alpine_stage_builder{
        SafeLevel := SafeLevel,
        LevelFactor := LevelFactor,
        WidthScale := WidthScale,
        BaseWidth := BaseWidth,
        BridgeWidth := BridgeWidth,
        LandingWidth := LandingWidth,
        CurveAmp := CurveAmp,
        ElevSwing := ElevSwing,
        JumpKickRise := JumpKickRise,
        JumpGapSpan := JumpGapSpan,
        MaxBank := MaxBank,
        TurnSign := InitTurnSign,
        RngState := SignStep(0)
    }

    # --- SECTION 0: Alpine Mountain Village Street + Ice House Hut B Tunnel ---
    if (StageArch = track_archetype.AlpineGrandPrix):
        Builder.AddGrandPrixOriginCorridor()
    else if (StageArch = track_archetype.AlpineTrials):
        Builder.AddTrialsOriginCorridor()
    else:
        Builder.AddOriginCorridor()
        # Straight until the last village cabin (it ends at Forward 8576): the spiral turns back 22 m and used to
        # cross a cabin when it was the first section. The forest route has its own point here.
        if (StageArch <> track_archetype.AlpineForest):
            Builder.AppendPoint(vector3{Forward := 8800.0, Left := 0.0, Up := 1510.0}, BaseWidth, 0.0, track_zone_type.Dirt)

    # --- ARCHETYPE-DRIVEN MODULAR SECTORS (Checkpoints 1..4 with straight safe zones) ---
    # Seed drives genuine layout variety across every archetype while respecting prop pool limits & safe corridors.
    # The seed grows by 17 per level. Arcade Mix repeats a mode every 9 levels, so there the layout depends on the
    # cycle number instead (step 5 has no common factor with 4, 6 or 12). In both cases a mode visits all its
    # layouts before repeating one.
    ArcadeCycle := if (LockArchetype = false, Q9 := Quotient[SafeLevel - 1, ArchetypeCount]) { Q9 } else { 0 }
    LayoutSeed := if (LockArchetype?) { Abs(Seed) } else { Abs(Seed - 17 * (SafeLevel - 1)) + ArcadeCycle * 5 }
    # Ridge, Glacier, Pass, Bridges and Whoops have six layouts: 0..3 classic, 4..5 from 0.3.0.
    HasSixLayouts := if (StageArch = track_archetype.AlpineTrials or StageArch = track_archetype.AlpineGrandPrix or StageArch = track_archetype.SkiJumping or StageArch = track_archetype.AlpineForest) { false } else { true }
    # The order keeps the two new ones apart. Arcade Mix adds the mode index, as the locked modes do in their seed,
    # so its first cycle does not show the same slot in the five modes.
    SixSeed := if (LockArchetype?) { LayoutSeed } else { LayoutSeed + 31 * GetArchetypeIndex(StageArch) }
    SixOrder := array{0, 4, 1, 2, 5, 3}
    SeedMod6 := if (M6 := Mod[SixSeed, 6], Slot := SixOrder[M6]) { Slot } else { 0 }
    SeedMod4 := if (HasSixLayouts?) { SeedMod6 } else if (M4 := Mod[LayoutSeed, 4]) { M4 } else { 0 }
    IsModernB := if (SeedMod6 = 5) { true } else { false }

    var FinishPos:vector3 = vector3{}
    case (StageArch):
        track_archetype.AlpineForest =>
            if (IsShowcase?):
                set FinishPos = Builder.AddShowcaseStage()
            else:
                # + 3: the first level of the Classic Cup is variant 0.
                set FinishPos = Builder.AddForestStage(if (M4 := Mod[LayoutSeed + 3, 4]) { M4 } else { 0 })

        track_archetype.AlpineTrials =>
            # Authentic 2.5D Trials obstacle course (78° oblique camera!) with 12 distinct obstacle blueprints
            # driven by (Seed, Level) while staying strictly within the 34-log and 4-stair prop pools.
            StepRise := (205.0 + 45.0 * LevelFactor) * Builder.RollRange(0.92, 1.10)
            BeamGap := (1120.0 + 240.0 * LevelFactor) * Builder.RollRange(0.94, 1.08)
            # The seed grows by 17 per level, so in Trials mode 12 levels in a row visit the 12 layouts once.
            # One of every three slots is a moving-obstacle layout (8..11); the rest are 0..7.
            TrialsSlot := if (M12 := Mod[LayoutSeed + 2, 12]) { M12 } else { 0 }
            SlotThird := if (Q3 := Quotient[TrialsSlot, 3]) { Q3 } else { 0 }
            TrialsVariant := if (R3 := Mod[TrialsSlot, 3], R3 = 0) { 8 + SlotThird } else { TrialsSlot - SlotThird - 1 }

            # CP 01 right atop the initial village climb
            Builder.AddTrialsSafeCheckpoint()

            if (TrialsVariant = 8):
                # The Tower: Double Seesaw + Skill Looping 360° + Lift Tower + Crazy Logs + Giant Descent
                Builder.AddTrialsDoubleSeesawSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsVerticalLoopSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsLiftTowerSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsCrazyLogsSection()
                Builder.AddTrialsGiantDescentSection()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 9):
                # Living Stairs: Lift + Climbing Islands + Skill Looping 360° + Seesaw Cascade
                Builder.AddTrialsLiftSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsWaveIslandsSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsVerticalLoopSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSeesawCascadeSection()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 10):
                # Up and Down: Seesaw to Lift + Steel Beam Leap + Lift Tower + Giant Descent + The Madness
                Builder.AddTrialsSeesawToLiftSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSteelBeamAndGap(BeamGap)
                Builder.AddTrialsLiftTowerSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsGiantDescentSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsMadnessSection()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 11):
                # Alpine Circus: Seesaw Cascade + Sawmill Logs + Crazy Logs and Meeting Platforms + The Madness
                Builder.AddTrialsSeesawCascadeSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsLogBalanceSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsCrazyLogsSection()
                Builder.AddTrialsMeetingPlatformsSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsMadnessSection()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 0):
                # Sawmill Logs + Skill Looping 360° + Step-Up Staircase + Rollers
                Builder.AddTrialsLogBalanceSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsVerticalLoopSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsStepUpStaircase(3, StepRise)
                Builder.AddTrialsSteelBeamAndGap(BeamGap)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsTechnicalRollers(4)
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 1):
                # Floating Wood Islands + Steep Alpine Drop & Mega Jump + Double Seesaw + Sawtooth Drop
                Builder.AddTrialsTwinGapIslands(3)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSteepAlpineDropAndMegaJump()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsDoubleSeesawSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSawtoothStairDrop()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 2):
                # Log & Beam Gauntlet + 4 Floating Islands + Skill Looping 360° + Steep Mega Jump
                Builder.AddTrialsAlternatingLogAndBeamGauntlet()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsTwinGapIslands(4)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsVerticalLoopSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSteepAlpineDropAndMegaJump()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 3):
                # Extreme Mountain Trials — Mega Drop + Step-Up Staircase + Skill Looping + Sawtooth + Crazy Logs
                Builder.AddTrialsSteepAlpineDropAndMegaJump()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsStepUpStaircase(3, StepRise)
                Builder.AddTrialsTwinGapIslands(3)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsVerticalLoopSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSawtoothStairDrop()
                Builder.AddTrialsCrazyLogsSection()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 4):
                # Sawtooth Descent + Sawmill Logs + Steel Beam & Rollers + Finale 360° Looping
                Builder.AddTrialsSawtoothStairDrop()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsLogBalanceSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSteelBeamAndGap(BeamGap)
                Builder.AddTrialsTechnicalRollers(5)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsVerticalLoopSection()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 5):
                # Ascending Staircase & Rollers + Steep Mega Jump + Lift + Log/Beam Gauntlet
                Builder.AddTrialsStepUpStaircase(3, StepRise)
                Builder.AddTrialsTechnicalRollers(4)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSteepAlpineDropAndMegaJump()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsLiftSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsAlternatingLogAndBeamGauntlet()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else if (TrialsVariant = 6):
                # Steel Beam Leap + Floating Islands + Early 360° Looping + Sawtooth + Sawmill Logs
                Builder.AddTrialsSteelBeamAndGap(BeamGap)
                Builder.AddTrialsTwinGapIslands(3)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsVerticalLoopSection()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSawtoothStairDrop()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsLogBalanceSection()
                set FinishPos = Builder.AddTrialsSummitFinish()
            else:
                # High-Tempo Rollers + Gauntlet + Step-Up Staircase + Steep Mega Jump + Meeting Platforms
                Builder.AddTrialsTechnicalRollers(5)
                Builder.AddTrialsAlternatingLogAndBeamGauntlet()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsStepUpStaircase(3, StepRise)
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsSteepAlpineDropAndMegaJump()
                Builder.AddTrialsSafeCheckpoint()
                Builder.AddTrialsMeetingPlatformsSection()
                set FinishPos = Builder.AddTrialsSummitFinish()

        track_archetype.AlpineGrandPrix =>
            GpGap1 := (1350.0 + 300.0 * LevelFactor) * Builder.RollRange(0.92, 1.08)
            GpGap2 := (1450.0 + 300.0 * LevelFactor) * Builder.RollRange(0.92, 1.08)

            if (SeedMod4 = 0):
                # Layout A: Classic Chicane -> Bridge -> Jump -> Double Chicane -> Bridges -> Final Jump
                Builder.AddModularStraight(false)
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularBridge(true)
                Builder.AddModularStraight(true) # CP 01
                Builder.AddModularJumpPair(GpGap1, false)
                Builder.AddModularStraight(false)
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularSChicane(-InitTurnSign, false)
                Builder.AddModularStraight(true) # CP 02
                Builder.AddModularBridge(true)
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularBridge(false)
                Builder.AddModularSChicane(InitTurnSign, false)
                Builder.AddModularStraight(true) # CP 03
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularStraight(true) # CP 04
                Builder.AddModularJumpPair(GpGap2, true)
                Builder.AddModularBridge(false)
                Builder.AddModularStraight(false)
            else if (SeedMod4 = 1):
                # Layout B: Fast Bridge & Early Jump -> Technical S-Complex -> Mid Jump -> High-Speed Finish
                Builder.AddModularStraight(false)
                Builder.AddModularBridge(true)
                Builder.AddModularJumpPair(GpGap1, false)
                Builder.AddModularStraight(true) # CP 01
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularBridge(false)
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularStraight(true) # CP 02
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularBridge(true)
                Builder.AddModularSChicane(InitTurnSign, false)
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularStraight(true) # CP 03
                Builder.AddModularJumpPair(GpGap2, true)
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularStraight(true) # CP 04
                Builder.AddModularBridge(false)
                Builder.AddModularStraight(false)
                Builder.AddModularStraight(false)
            else if (SeedMod4 = 2):
                # Layout C: Double Chicane Sweep -> Bridge Jump -> Twin Bridge S -> Finale Jump
                Builder.AddModularStraight(false)
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularSChicane(InitTurnSign, false)
                Builder.AddModularStraight(true) # CP 01
                Builder.AddModularBridge(true)
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularJumpPair(GpGap1, false)
                Builder.AddModularStraight(true) # CP 02
                Builder.AddModularBridge(false)
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularSChicane(-InitTurnSign, false)
                Builder.AddModularBridge(true)
                Builder.AddModularStraight(true) # CP 03
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularStraight(false)
                Builder.AddModularStraight(true) # CP 04
                Builder.AddModularBridge(false)
                Builder.AddModularJumpPair(GpGap2, true)
                Builder.AddModularStraight(false)
            else:
                # Layout D: Bridge Opening -> Alternating S-Rhythm -> Twin Bridges -> Finale Jump
                Builder.AddModularStraight(false)
                Builder.AddModularBridge(true)
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularStraight(true) # CP 01
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularJumpPair(GpGap1, false)
                Builder.AddModularBridge(false)
                Builder.AddModularStraight(true) # CP 02
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularStraight(false)
                Builder.AddModularSChicane(-InitTurnSign, true)
                Builder.AddModularStraight(true) # CP 03
                Builder.AddModularBridge(true)
                Builder.AddModularSChicane(-InitTurnSign, false)
                Builder.AddModularSChicane(InitTurnSign, true)
                Builder.AddModularStraight(true) # CP 04
                Builder.AddModularStraight(false)
                Builder.AddModularBridge(false)
                Builder.AddModularJumpPair(GpGap2, true)
            set FinishPos = Builder.AddModularGrandPrixFinish()

        track_archetype.SkiJumping =>
            Builder.AddSkiStage(if (M6 := Mod[LayoutSeed, 6]) { M6 } else { 0 })
            set FinishPos = Builder.AddSkiJumpFinishApron()

        track_archetype.GlacierDescent =>
            if (SeedMod4 >= 4):
                Builder.AddModernStage(StageArch, IsModernB)
            else if (SeedMod4 = 0):
                Builder.AddElevationShift(720.0, InitTurnSign * 1450.0, 7000.0)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
                Builder.AddWhoopsSection(6, 1050.0, 100.0 + 35.0 * LevelFactor)
                Builder.AddBankedHairpin(-InitTurnSign, -460.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(-420.0, -InitTurnSign * 1500.0, 6600.0)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 1):
                Builder.AddBankedHairpin(InitTurnSign, 520.0)
                Builder.AddWhoopsSection(5, 1020.0, 100.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(-380.0, -InitTurnSign * 1400.0, 6600.0)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddJumpFeature(0)
                    Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(InitTurnSign, -420.0)
                Builder.AddElevationShift(320.0, -InitTurnSign * 1200.0, 6200.0)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 2):
                Builder.AddElevationShift(640.0, -InitTurnSign * 1350.0, 6600.0)
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(2)
                Builder.AddBankedHairpin(-InitTurnSign, -400.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddWhoopsSection(6, 1040.0, 105.0 + 35.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(1)
                Builder.AddElevationShift(-460.0, InitTurnSign * 1450.0, 6400.0)
                Builder.AddSafeCheckpoint()
            else:
                Builder.AddWhoopsSection(5, 1030.0, 95.0 + 30.0 * LevelFactor)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(620.0, InitTurnSign * 1500.0, 6800.0)
                Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddBankedHairpin(InitTurnSign, -440.0)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(2)
                Builder.AddWhoopsSection(5, 1040.0, 100.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
            set FinishPos = Builder.AddSummitFinish()

        track_archetype.MountainPass =>
            if (SeedMod4 >= 4):
                Builder.AddModernStage(StageArch, IsModernB)
            else if (SeedMod4 = 0):
                Builder.AddBankedHairpin(InitTurnSign, 520.0)
                Builder.AddJumpFeature(1)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(540.0, -InitTurnSign * 1200.0, 6200.0)
                Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddBankedHairpin(-InitTurnSign, -380.0)
                Builder.AddSafeCheckpoint()
                Builder.AddWhoopsSection(5, 1000.0, 95.0 + 30.0 * LevelFactor)
                Builder.AddElevationShift(-440.0, InitTurnSign * 1100.0, 5800.0)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 1):
                Builder.AddElevationShift(560.0, -InitTurnSign * 1350.0, 6200.0)
                Builder.AddBankedHairpin(InitTurnSign, 440.0)
                Builder.AddSafeCheckpoint()
                Builder.AddWhoopsSection(5, 1010.0, 95.0 + 30.0 * LevelFactor)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(-InitTurnSign, -460.0)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 2):
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddBankedHairpin(-InitTurnSign, 480.0)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(1)
                Builder.AddElevationShift(-360.0, InitTurnSign * 1300.0, 6000.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddBankedHairpin(InitTurnSign, -340.0)
                    Builder.AddWhoopsSection(5, 1020.0, 95.0 + 25.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(420.0, -InitTurnSign * 1200.0, 5800.0)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
            else:
                Builder.AddBankedHairpin(-InitTurnSign, 500.0)
                Builder.AddWhoopsSection(4, 1000.0, 95.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddElevationShift(480.0, -InitTurnSign * 1300.0, 6200.0)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(InitTurnSign, -400.0)
                Builder.AddJumpFeature(1)
                Builder.AddSafeCheckpoint()
            set FinishPos = Builder.AddSummitFinish()

        track_archetype.SkyBridges =>
            if (SeedMod4 >= 4):
                Builder.AddModernStage(StageArch, IsModernB)
            else if (SeedMod4 = 0):
                Builder.AddElevationShift(680.0, InitTurnSign * 1100.0, 6200.0)
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(1)
                Builder.AddBankedHairpin(-InitTurnSign, 240.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(2)
                Builder.AddWhoopsSection(5, 1020.0, 105.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 1):
                Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(580.0, InitTurnSign * 1200.0, 6000.0)
                Builder.AddWhoopsSection(5, 1020.0, 100.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddBankedHairpin(InitTurnSign, 280.0)
                Builder.AddSafeCheckpoint()
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 2):
                Builder.AddBankedHairpin(InitTurnSign, 460.0)
                Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(2)
                Builder.AddElevationShift(440.0, InitTurnSign * 1150.0, 6000.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddWhoopsSection(5, 1010.0, 100.0 + 30.0 * LevelFactor)
                Builder.AddJumpFeature(1)
                Builder.AddSafeCheckpoint()
            else:
                Builder.AddJumpFeature(1)
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddWhoopsSection(5, 1030.0, 105.0 + 30.0 * LevelFactor)
                Builder.AddBankedHairpin(-InitTurnSign, -260.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddElevationShift(520.0, InitTurnSign * 1100.0, 6000.0)
                Builder.AddSafeCheckpoint()
                Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
            set FinishPos = Builder.AddSummitFinish()

        track_archetype.WhoopsCanyon =>
            if (SeedMod4 >= 4):
                Builder.AddModernStage(StageArch, IsModernB)
            else if (SeedMod4 = 0):
                Builder.AddWhoopsSection(6, 980.0, 105.0 + 35.0 * LevelFactor)
                Builder.AddJumpFeature(1)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(InitTurnSign, 360.0)
                Builder.AddWhoopsSection(5, 960.0, 110.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(2)
                Builder.AddBankedHairpin(-InitTurnSign, -260.0)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 1):
                Builder.AddJumpFeature(0)
                Builder.AddWhoopsSection(6, 970.0, 108.0 + 35.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddWhoopsSection(6, 960.0, 110.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(InitTurnSign, -280.0)
                Builder.AddWhoopsSection(5, 990.0, 105.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 2):
                Builder.AddBankedHairpin(-InitTurnSign, 380.0)
                Builder.AddWhoopsSection(5, 980.0, 105.0 + 35.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(1)
                Builder.AddWhoopsSection(6, 950.0, 112.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddElevationShift(420.0, InitTurnSign * 1350.0, 6200.0)
                Builder.AddSafeCheckpoint()
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
            else:
                Builder.AddWhoopsSection(5, 960.0, 108.0 + 35.0 * LevelFactor)
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(-InitTurnSign, 320.0)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddWhoopsSection(6, 970.0, 110.0 + 30.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(1)
                Builder.AddBankedHairpin(InitTurnSign, -300.0)
                Builder.AddSafeCheckpoint()
            set FinishPos = Builder.AddSummitFinish()

        _ =>
            if (SeedMod4 >= 4):
                Builder.AddModernStage(StageArch, IsModernB)
            else if (SeedMod4 = 0):
                Builder.AddElevationShift(380.0, InitTurnSign * 1650.0, 6600.0)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(-InitTurnSign, 340.0)
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddWhoopsSection(5, 1020.0, 95.0 + 25.0 * LevelFactor)
                    Builder.AddJumpFeature(1)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(InitTurnSign, -280.0)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 1):
                Builder.AddBankedHairpin(InitTurnSign, 420.0)
                Builder.AddWhoopsSection(5, 1010.0, 95.0 + 25.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(1)
                Builder.AddLongSBridge(-InitTurnSign)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddElevationShift(380.0, InitTurnSign * 1500.0, 6400.0)
                    Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                Builder.AddBankedHairpin(-InitTurnSign, -320.0)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
            else if (SeedMod4 = 2):
                Builder.AddLongSBridge(InitTurnSign)
                Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(460.0, -InitTurnSign * 1550.0, 6400.0)
                Builder.AddBankedHairpin(InitTurnSign, 280.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(InitTurnSign)
                else:
                    Builder.AddWhoopsSection(6, 1000.0, 100.0 + 25.0 * LevelFactor)
                Builder.AddSafeCheckpoint()
                Builder.AddJumpFeature(2)
                Builder.AddBankedHairpin(-InitTurnSign, -260.0)
                Builder.AddSafeCheckpoint()
            else:
                Builder.AddJumpFeature(1)
                Builder.AddElevationShift(420.0, -InitTurnSign * 1500.0, 6400.0)
                Builder.AddSafeCheckpoint()
                Builder.AddWhoopsSection(5, 1010.0, 95.0 + 30.0 * LevelFactor)
                Builder.AddBankedHairpin(InitTurnSign, 300.0)
                Builder.AddSafeCheckpoint()
                if (SafeLevel >= 3):
                    Builder.AddRiskRewardFork(-InitTurnSign)
                else:
                    Builder.AddLongSBridge(-InitTurnSign)
                    Builder.AddJumpFeature(0)
                Builder.AddSafeCheckpoint()
                Builder.AddElevationShift(-340.0, InitTurnSign * 1450.0, 6200.0)
                Builder.AddJumpFeature(2)
                Builder.AddSafeCheckpoint()
            set FinishPos = Builder.AddSummitFinish()

    ParTimeSec := ComputeStageParTime(StageArch, Builder.ApproxDist)

    generated_track_data{
        Seed := Seed,
        DifficultyLevel := SafeLevel,
        Archetype := StageArch,
        ArchetypeName := ArchName,
        SurfaceType := StageSurf,
        SurfaceName := SurfName,
        ControlPoints := Builder.Points,
        ForkControlPoints := Builder.ForkPoints,
        ForkSplitPosition := Builder.ForkSplitPos,
        HasFork := Builder.HasFork,
        ModularRoadPieces := Builder.ModularPieces,
        Checkpoints := Builder.Checkpoints,
        Callouts := Builder.Callouts,
        SkiJumpZones := Builder.SkiJumpZones,
        IsShowcase := IsShowcase,
        VerticalLoops := Builder.VerticalLoops,
        TrialsMovers := Builder.TrialsMovers,
        FinishPosition := FinishPos,
        FinishYawRad := 0.0,
        TotalLengthCm := Builder.ApproxDist,
        StageParTimeSec := ParTimeSec,
        LevelFactor := LevelFactor,
        MinForwardCm := 800.0,
        MaxForwardCm := FinishPos.Forward + 3000.0,
        MaxAbsLeftCm := Builder.MaxAbsLeftSeen + 800.0
    }
