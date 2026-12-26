# =============================================================================
# UEFNBootcampVerseProject — Scene Graph procedural alpine spline generator
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Generated with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================

using { /Verse.org }
using { /Verse.org/Assets }
using { /Verse.org/SceneGraph }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/Vehicles }
using { /davidbuenov@fortnite.com/UEFNBootcampVerseProject/Meshes }
using { /davidbuenov@fortnite.com/UEFNBootcampVerseProject/Meshes/GorilaKaiju/model/StaticMeshes }
using { /davidbuenov@fortnite.com/UEFNBootcampVerseProject/AlpineMX/Materials }

# Spawns a continuous chord-aligned Catmull-Rom spline motocross track from (Seed, DifficultyLevel, Mode).
# Supports 8 stage archetypes (incl. Ski Jumping, AlpineTrials 2.5D & Modular Grand Prix), wood planks & forks.
track_generator_component<public> := class<final_super>(component):

    @editable
    var Seed<public>:int = 101

    @editable
    var DifficultyLevel<public>:int = 1

    # Spacing between sampled spline slabs (cm) on normal road/bridge sections.
    @editable
    var SegmentStepCm<public>:float = 240.0

    # Finer spacing (cm) on jump ramps, landings, and whoops so curved transitions stay silky smooth.
    @editable
    var RampStepCm<public>:float = 140.0

    # Small extra overlap (cm) across chord endpoints to close seams without creating steps.
    @editable
    var SeamOverlapCm<public>:float = 14.0

    # Vertical deck thickness of road slabs (cm).
    @editable
    var RoadThicknessCm<public>:float = 85.0

    # Spawn a vertical granite support pier every N solid road slabs.
    @editable
    var SupportSpacingSegments<public>:int = 10

    # World Up coordinate of the valley floor where granite piers anchor.
    @editable
    var ValleyFloorUp<public>:float = -400.0

    # Entities spawned per server tick inside OnSimulate to avoid frame hitches.
    @editable
    var BatchSizePerTick<public>:int = 32

    var<private> SpawnedEntities:[]entity = array{}
    var<private> CurrentTrackData:generated_track_data = generated_track_data{}
    var<private> CheckpointStripMeshes:[int][]MyBox = map{}
    var<private> IsRebuilding:logic = false
    # Grows on every ClearTrack so the seesaw loops of the previous track end by themselves.
    var<private> TrackBuildId:int = 0

    # Exposes generated route, checkpoints, callouts, ski jumps, modular road plan, and finish position.
    GetTrackData<public>()<reads>:generated_track_data =
        CurrentTrackData

    # True while RebuildTrack is actively spawning slabs across frames.
    GetIsRebuilding<public>()<reads>:logic =
        IsRebuilding

    # Switches a checkpoint's twin flush timing mats between racing blue (pending) and emerald (cleared).
    SetCheckpointClearedVisual<public>(CpIndex:int, IsCleared:logic):void =
        if (StripMeshes := CheckpointStripMeshes[CpIndex]):
            for (StripMesh : StripMeshes):
                if (IsCleared?):
                    set StripMesh.Material_0 = MI_Alpine_CheckpointCleared{}
                else:
                    set StripMesh.Material_0 = MI_Alpine_Origin{}

    # Resets all checkpoint visual strips back to pending blue (used on quick stage restart).
    ResetAllCheckpointVisuals<public>():void =
        for (CpIdx -> StripMeshes : CheckpointStripMeshes):
            for (StripMesh : StripMeshes):
                set StripMesh.Material_0 = MI_Alpine_Origin{}

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()

    OnSimulate<override>()<suspends>:void =
        RebuildTrack(Seed, DifficultyLevel)

    OnEndSimulation<override>():void =
        ClearTrack()
        (super:)OnEndSimulation()

    # Destroys all currently spawned procedural track entities.
    ClearTrack<public>():void =
        set TrackBuildId += 1
        for (Child : SpawnedEntities):
            Child.RemoveFromParent()
        set SpawnedEntities = array{}
        set CheckpointStripMeshes = map{}

    # Builds a fresh procedural spline track using Arcade Mix progression.
    RebuildTrack<public>(NewSeed:int, NewDifficulty:int)<suspends>:void =
        RebuildTrackWithMode(NewSeed, NewDifficulty, false, track_archetype.AlpineRidge, 0)

    # Builds a fresh procedural spline track either in Arcade Mix or locked to a specific archetype.
    RebuildTrackWithMode<public>(
        NewSeed:int,
        NewDifficulty:int,
        LockArchetype:logic,
        ForcedArchetype:track_archetype,
        CupIdx:int
    )<suspends>:void =
        set IsRebuilding = true
        ClearTrack()
        SafeLevel := if (NewDifficulty < 1) { 1 } else { NewDifficulty }
        set Seed = NewSeed
        set DifficultyLevel = SafeLevel

        TrackData := GenerateAlpineTrackWithMode(NewSeed, SafeLevel, LockArchetype, ForcedArchetype, CupIdx)
        set CurrentTrackData = TrackData

        if (TrackData.ControlPoints.Length < 4):
            set IsRebuilding = false
            return

        IsTrialsMode := if (TrackData.Archetype = track_archetype.AlpineTrials) { true } else { false }
        # Forest jumps have long spans: there the gap opens at the crest of the ramp (further on the deck already goes
        # down and throws the bike under the landing) and it is shorter.
        IsForestMode := if (TrackData.Archetype = track_archetype.AlpineForest) { true } else { false }
        GapStartT := if (IsForestMode?) { LerpFloat(0.06, 0.04, TrackData.LevelFactor) } else { LerpFloat(0.22, 0.14, TrackData.LevelFactor) }
        GapEndT := if (IsForestMode?) { LerpFloat(0.42, 0.50, TrackData.LevelFactor) } else { LerpFloat(0.64, 0.78, TrackData.LevelFactor) }
        SafeStep := ClampFloat(SegmentStepCm, 120.0, 500.0)
        SafeRampStep := ClampFloat(RampStepCm, 90.0, 300.0)
        SafeOverlap := ClampFloat(SeamOverlapCm, 4.0, 40.0)
        SafeBatch := if (BatchSizePerTick < 8) { 8 } else { BatchSizePerTick }
        SafePierInterval := if (SupportSpacingSegments < 2) { 2 } else { SupportSpacingSegments }

        # Pro Metal Truss Start Gantry (SALIDA + exact 2:3 & 16:9 Epic/UE/UEFN/Bootcamp sponsors).
        OriginGantry := BuildTrussGantryEntities(
            vector3{Forward := 1150.0, Left := 0.0, Up := 1500.0},
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            1060.0,
            0.0,
            MI_Arch_Start{},
            MI_Alpine_Origin{},
            false
        )
        CommitBatch(OriginGantry)

        # Build main spline deck + trims/guide rails + granite piers across ticks.
        SpawnSplineChain(
            TrackData.ControlPoints,
            TrackData.SurfaceType,
            IsTrialsMode,
            GapStartT,
            GapEndT,
            SafeStep,
            SafeRampStep,
            SafeOverlap,
            SafeBatch,
            SafePierInterval
        )

        # Build Level 3+ risk/reward shortcut branch if present.
        if (TrackData.HasFork? and TrackData.ForkControlPoints.Length >= 4):
            SpawnSplineChain(
                TrackData.ForkControlPoints,
                TrackData.SurfaceType,
                false,
                GapStartT,
                GapEndT,
                SafeStep,
                SafeRampStep,
                SafeOverlap,
                SafeBatch,
                SafePierInterval
            )
            ForkGate := BuildForkArchEntities(
                TrackData.ForkSplitPosition,
                vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
                1060.0
            )
            CommitBatch(ForkGate)

        # Build any 360-degree vertical stunt loops (AlpineTrials 2.5D signature obstacle!).
        for (LoopData : TrackData.VerticalLoops):
            LoopEnts := BuildTrialsVerticalLoopEntities(LoopData)
            var LoopChunk:[]entity = array{}
            for (LE : LoopEnts):
                set LoopChunk += array{LE}
                if (LoopChunk.Length >= SafeBatch):
                    CommitBatch(LoopChunk)
                    set LoopChunk = array{}
                    Sleep(0.0)
            if (LoopChunk.Length > 0):
                CommitBatch(LoopChunk)

        # Build moving Trials obstacles (seesaw, shuttle platform, spinning log).
        for (MoverData : TrackData.TrialsMovers):
            SpawnTrialsMover(MoverData)

        # Towering Championship Metal Truss Finish Gantry.
        var ArchBatch:[]entity = array{}
        FinishSpan := if (TrackData.Archetype = track_archetype.SkiJumping):
            1520.0
        else if (TrackData.Archetype = track_archetype.AlpineGrandPrix):
            1100.0
        else if (IsTrialsMode?):
            740.0
        else:
            1180.0
        FinishArch := BuildTrussGantryEntities(
            TrackData.FinishPosition,
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            FinishSpan,
            30.0,
            MI_Arch_Finish{},
            MI_Alpine_Finish{},
            true
        )
        set ArchBatch += FinishArch

        # Towering SM_Gorila_Kaiju cameo beside META (placed on +Left background side in AlpineTrials 2.5D!).
        GorilaCameo := BuildFinishGorilaCameoEntities(TrackData.FinishPosition, SafeLevel, IsTrialsMode)
        set ArchBatch += GorilaCameo

        # Compact Championship Truss Checkpoint Arches (CP 01..04).
        CpSpanWidth := if (IsTrialsMode?):
            640.0
        else if (TrackData.Archetype = track_archetype.AlpineGrandPrix):
            940.0
        else:
            980.0
        for (Cp : TrackData.Checkpoints):
            CpArch := BuildCheckpointTrussEntities(Cp.Index, Cp.Position, Cp.ForwardDir, CpSpanWidth)
            set ArchBatch += CpArch

        if (ArchBatch.Length > 0):
            CommitBatch(ArchBatch)

        set IsRebuilding = false
        Print("DBV Alpine Ridge MX: {TrackData.ArchetypeName} ({TrackData.SurfaceName}) | Seed={NewSeed} | Lv={SafeLevel} | Trials={if (IsTrialsMode?) { 1 } else { 0 }} | Entities={SpawnedEntities.Length}")

    # Samples and spawns all slabs, bridge edge trims / Trials guide rails, and granite support piers.
    SpawnSplineChain<private>(
        Points:[]spline_control_point,
        SurfaceType:track_surface_type,
        IsTrialsMode:logic,
        GapStartT:float,
        GapEndT:float,
        SafeStep:float,
        SafeRampStep:float,
        SafeOverlap:float,
        SafeBatch:int,
        SafePierInterval:int
    )<suspends>:void =
        PointCount := Points.Length
        if (PointCount < 4):
            return

        var PendingBatch:[]entity = array{}
        var SolidSlabCounter:int = 0

        LastSpanIndex := PointCount - 3
        for (SpanIdx := 1..LastSpanIndex):
            if:
                P0 := Points[SpanIdx - 1]
                P1 := Points[SpanIdx]
                P2 := Points[SpanIdx + 1]
                P3 := Points[SpanIdx + 2]
            then:
                SpanDist := VectorDistance(P1.Position, P2.Position)
                UseFineStep := if (
                    IsTrialsMode? or
                    P1.Zone = track_zone_type.Ramp or
                    P1.Zone = track_zone_type.Landing or
                    P1.Zone = track_zone_type.JumpGap or
                    P1.Zone = track_zone_type.Whoops or
                    P1.Zone = track_zone_type.Spiral
                ) { true } else { false }
                ActiveStep := if (UseFineStep?) { SafeRampStep } else if (P1.Zone = track_zone_type.Forest) { SafeStep * 1.2 } else { SafeStep }
                RawSteps := if (F := Floor[SpanDist / ActiveStep]):
                    F
                else:
                    4
                BaseSteps := if (RawSteps < 4) { 4 } else { RawSteps }

                # In a bend, two slabs leave an open wedge on the outer edge, and if the road also climbs or goes down
                # that wedge is a step. Longer slabs close the wedge and shorter ones make the step small.
                TurnRad := if (P1.Zone = track_zone_type.Spiral or IsTrialsMode?) { 0.0 } else { MeasureSpanTurnRad(P0.Position, P1.Position, P2.Position, P3.Position) }
                HalfWidthCm := 0.5 * (if (P1.WidthCm > P2.WidthCm) { P1.WidthCm } else { P2.WidthCm })
                BaseWedgeCm := HalfWidthCm * TurnRad / IntToFloat(BaseSteps)
                StepCm := BaseWedgeCm * Abs(P2.Position.Up - P1.Position.Up) / (if (SpanDist > 100.0) { SpanDist } else { 100.0 })
                SplitCount := if (StepCm > 6.0) { 3 } else if (StepCm > 3.0) { 2 } else { 1 }
                NumSteps := BaseSteps * SplitCount
                BendOverlapCm := ClampFloat(BaseWedgeCm * 1.4 / IntToFloat(SplitCount), 0.0, 60.0)

                for (StepIdx := 0..NumSteps - 1):
                    T0 := IntToFloat(StepIdx) / IntToFloat(NumSteps)
                    T1 := IntToFloat(StepIdx + 1) / IntToFloat(NumSteps)
                    TMid := 0.5 * (T0 + T1)

                    IsAirGap := if (
                        P1.Zone = track_zone_type.VerticalLoop or
                        (P1.Zone = track_zone_type.JumpGap and TMid >= GapStartT and TMid <= GapEndT)
                    ):
                        true
                    else:
                        false

                    if (IsAirGap = false):
                        PosA := EvaluateCatmullRom(P0.Position, P1.Position, P2.Position, P3.Position, T0)
                        PosB := EvaluateCatmullRom(P0.Position, P1.Position, P2.Position, P3.Position, T1)
                        BlendT := SmoothStepFloat(TMid)
                        WidthCm := LerpFloat(P1.WidthCm, P2.WidthCm, BlendT)
                        BankRad := LerpFloat(P1.BankRad, P2.BankRad, BlendT)

                        IsLogZone := if (P1.Zone = track_zone_type.BalanceLog) { true } else { false }
                        IsBeamZone := if (P1.Zone = track_zone_type.SteelBeam) { true } else { false }
                        ActiveThickness := if (IsLogZone?) { 42.0 } else if (IsBeamZone?) { 34.0 } else { RoadThicknessCm }

                        SlabMat := SelectZoneMaterial(P1.Zone, SurfaceType, TMid, GapStartT)
                        SlabXform := MakeChordSlabTransform(
                            PosA,
                            PosB,
                            BankRad,
                            WidthCm,
                            ActiveThickness,
                            # Tight turns open wedges on the outer edge: longer slabs close them.
                            if (P1.Zone = track_zone_type.Spiral) { SafeOverlap + 34.0 } else { SafeOverlap + BendOverlapCm }
                        )
                        SlabEnt := MakeBoxEntity(SlabXform, SlabMat, true)
                        set PendingBatch += array{SlabEnt}

                        # Add octagonal rounded underside for longitudinal balance logs, or I-beam steel web!
                        if (IsLogZone?):
                            LogEnts := BuildBalanceLogUnderBody(PosA, PosB, WidthCm, SafeOverlap)
                            set PendingBatch += LogEnts
                        else if (IsBeamZone?):
                            BeamEnts := BuildSteelBeamWeb(PosA, PosB, WidthCm, SafeOverlap)
                            set PendingBatch += BeamEnts
                        else if (IsTrialsMode? and PosA.Forward >= 1200.0):
                            # Guided collidable side curbs on normal Trials sections (disabled on Logs & I-Beams so balance matters!)
                            GuideEnts := BuildTrialsGuideRailEntities(PosA, PosB, WidthCm, SafeOverlap)
                            set PendingBatch += GuideEnts
                        else if (P1.Zone = track_zone_type.PrecisionBridge):
                            TrimEnts := BuildBridgeTrimEntities(PosA, PosB, BankRad, WidthCm, SafeOverlap)
                            set PendingBatch += TrimEnts
                        else if (P1.Zone = track_zone_type.Spiral):
                            WallEnts := BuildSideWallEntities(PosA, PosB, BankRad, WidthCm, 110.0, MI_Alpine_Ramp{}, false)
                            set PendingBatch += WallEnts
                        else if (P1.Zone = track_zone_type.IceTunnel):
                            HasRoofSlat := if (R2 := Mod[SolidSlabCounter, 2], R2 = 0) { true } else { false }
                            TunnelEnts := BuildSideWallEntities(PosA, PosB, BankRad, WidthCm, 560.0, MI_Alpine_SnowTrack{}, HasRoofSlat)
                            set PendingBatch += TunnelEnts
                        else if (P1.Zone = track_zone_type.Forest):
                            BankEnts := BuildForestBankEntities(PosA, PosB, WidthCm)
                            set PendingBatch += BankEnts

                        # Periodic granite support piers anchoring elevated slabs into the alpine valley.
                        set SolidSlabCounter += 1
                        ShouldPlacePier := if (
                            PosA.Forward >= 6800.0,
                            P1.Zone <> track_zone_type.Spiral,
                            P1.Zone <> track_zone_type.Forest,
                            M :=Mod[SolidSlabCounter, SafePierInterval],
                            M = 0
                        ):
                            true
                        else:
                            false
                        if (ShouldPlacePier = true):
                            MidPos := vector3{
                                Forward := 0.5 * (PosA.Forward + PosB.Forward),
                                Left := 0.5 * (PosA.Left + PosB.Left),
                                Up := 0.5 * (PosA.Up + PosB.Up) - RoadThicknessCm + 15.0
                            }
                            ChordDir := vector3{
                                Forward := PosB.Forward - PosA.Forward,
                                Left := PosB.Left - PosA.Left,
                                Up := PosB.Up - PosA.Up
                            }
                            PierXform := MakeSupportPierTransform(MidPos, ChordDir, 170.0, ValleyFloorUp)
                            PierEnt := MakeBoxEntity(PierXform, MI_Alpine_Support{}, true)
                            set PendingBatch += array{PierEnt}

                        if (PendingBatch.Length >= SafeBatch):
                            CommitBatch(PendingBatch)
                            set PendingBatch = array{}
                            Sleep(0.0)

        if (PendingBatch.Length > 0):
            CommitBatch(PendingBatch)

    # How much the road turns (radians, seen from above) along one span of the spline.
    MeasureSpanTurnRad<private>(P0:vector3, P1:vector3, P2:vector3, P3:vector3)<reads>:float =
        DirA := EvaluateCatmullRomTangent(P0, P1, P2, P3, 0.0)
        DirB := EvaluateCatmullRomTangent(P0, P1, P2, P3, 0.5)
        DirC := EvaluateCatmullRomTangent(P0, P1, P2, P3, 1.0)
        MeasureTurnRad(DirA, DirB) + MeasureTurnRad(DirB, DirC)

    MeasureTurnRad<private>(DirA:vector3, DirB:vector3)<reads>:float =
        Cross := DirA.Forward * DirB.Left - DirA.Left * DirB.Forward
        Dot := DirA.Forward * DirB.Forward + DirA.Left * DirB.Left
        if (Abs(Cross) < 0.001) { 0.0 } else { Abs(ArcTan(Cross, Dot)) }

    CommitBatch<private>(Batch:[]entity):void =
        Entity.AddEntities(Batch)
        set SpawnedEntities += Batch

    # Creates a single MyBox Scene Graph entity with the specified transform, material, and collision.
    MakeBoxEntity<private>(Xform:transform, Mat:material, IsCollidable:logic):entity =
        NewEnt := entity{}
        NewEnt.SetLocalTransform(Xform)
        BoxMesh := MyBox{Entity := NewEnt}
        set BoxMesh.Material_0 = Mat
        set BoxMesh.Collidable = IsCollidable
        set BoxMesh.Queryable = IsCollidable
        NewEnt.AddComponents(array{BoxMesh})
        NewEnt

    # Snow slope on both sides of the forest path, from its edge down to the valley floor (Up = 0),
    # gentle enough to ride back up after leaving the path.
    BuildForestBankEntities<private>(StartPos:vector3, EndPos:vector3, WidthCm:float):[]entity =
        RunF := EndPos.Forward - StartPos.Forward
        RunL := EndPos.Left - StartPos.Left
        RunCm := Sqrt(RunF * RunF + RunL * RunL)
        if (RunCm < 1.0):
            return array{}
        MidUp := 0.5 * (StartPos.Up + EndPos.Up)
        SlopeRad := ArcTan(EndPos.Up - StartPos.Up, RunCm)
        # Which side a positive bank raises, asked to the rotation itself.
        ProbeRot := MakeDirectionRotation(vector3{Forward := 1.0, Left := 0.0, Up := 0.0}, 0.1)
        BankSign := if (GetRotatedLeft(ProbeRot).Up > 0.0) { 1.0 } else { -1.0 }
        SlopeRunCm := if (MidUp * 3.0 > 900.0) { MidUp * 3.0 } else { 900.0 }
        var Out:[]entity = array{}
        for (Side : array{1.0, -1.0}):
            OutF := -RunL / RunCm * Side
            OutL := RunF / RunCm * Side
            InnerCm := WidthCm * 0.5 - 6.0
            Inner := vector3{
                Forward := 0.5 * (StartPos.Forward + EndPos.Forward) + OutF * InnerCm,
                Left := 0.5 * (StartPos.Left + EndPos.Left) + OutL * InnerCm,
                Up := MidUp - 4.0
            }
            Outer := vector3{
                Forward := Inner.Forward + OutF * SlopeRunCm,
                Left := Inner.Left + OutL * SlopeRunCm,
                Up := -20.0
            }
            # Seen outwards, "left" is backwards on the left bank and forwards on the right one:
            # bank the slab so its road edge follows the slope of the path.
            BankXform := MakeChordSlabTransform(Inner, Outer, -Side * BankSign * SlopeRad, RunCm * 1.35, 40.0, 0.0)
            set Out += array{MakeBoxEntity(BankXform, MI_Alpine_SnowValley{}, true)}
        Out

    # Solid walls on both road edges (spiral, ice tunnel) and, optionally, a roof slat without collision
    # so the chase camera is not pushed down.
    BuildSideWallEntities<private>(
        StartPos:vector3,
        EndPos:vector3,
        BankRad:float,
        WidthCm:float,
        HeightCm:float,
        WallMat:material,
        HasRoof:logic
    ):[]entity =
        Chord := vector3{
            Forward := EndPos.Forward - StartPos.Forward,
            Left := EndPos.Left - StartPos.Left,
            Up := EndPos.Up - StartPos.Up
        }
        LenScale := (VectorLength(Chord) + 50.0) / 100.0
        MidTop := vector3{
            Forward := 0.5 * (StartPos.Forward + EndPos.Forward),
            Left := 0.5 * (StartPos.Left + EndPos.Left),
            Up := 0.5 * (StartPos.Up + EndPos.Up)
        }
        Rot := MakeDirectionRotation(Chord, BankRad)
        LocalLeft := GetRotatedLeft(Rot)
        LocalUp := GetRotatedUp(Rot)
        var Out:[]entity = array{}
        for (Side : array{1.0, -1.0}):
            Offset := Side * (WidthCm * 0.5 - 15.0)
            Wall := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := MidTop.Forward + LocalLeft.Forward * Offset - LocalUp.Forward * 10.0,
                        Left := MidTop.Left + LocalLeft.Left * Offset - LocalUp.Left * 10.0,
                        Up := MidTop.Up + LocalLeft.Up * Offset - LocalUp.Up * 10.0
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := LenScale, Left := 0.35, Up := HeightCm / 100.0}
                },
                WallMat,
                true
            )
            set Out += array{Wall}
        if (HasRoof?):
            Roof := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := MidTop.Forward + LocalUp.Forward * (HeightCm - 12.0),
                        Left := MidTop.Left + LocalUp.Left * (HeightCm - 12.0),
                        Up := MidTop.Up + LocalUp.Up * (HeightCm - 12.0)
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := LenScale, Left := (WidthCm + 40.0) / 100.0, Up := 0.35}
                },
                WallMat,
                false
            )
            set Out += array{Roof}
        Out

    # Rotation around Left: positive angles raise the forward end (same sign as the 360° loop slabs).
    MakePitchRotation<private>(AngleRad:float)<reads>:rotation =
        MakeShortestRotationBetween(
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            vector3{Forward := Cos(AngleRad), Left := 0.0, Up := Sin(AngleRad)}
        )

    # One keyframe relative to the previous pose. Scale is additive, so zero keeps the size.
    MakeMoverDelta<private>(MoveBy:vector3, PitchRad:float, Seconds:float, Ease:easing_function):keyframed_movement_delta =
        keyframed_movement_delta{
            Transform := transform{
                Translation := MoveBy,
                Rotation := MakePitchRotation(PitchRad),
                Scale := vector3{Forward := 0.0, Left := 0.0, Up := 0.0}
            },
            Duration := Seconds,
            Easing := Ease
        }

    # Spawns one moving Trials obstacle and starts its motion.
    SpawnTrialsMover<private>(Data:trials_mover_data):void =
        Still := vector3{Forward := 0.0, Left := 0.0, Up := 0.0}
        case (Data.Kind):
            trials_mover_kind.Seesaw =>
                # MyBox pivots at its bottom center, which is exactly the seesaw axle.
                TiltRad := 0.157
                ThickCm := 30.0
                Deck := MakeBoxEntity(
                    transform{
                        Translation := vector3{Forward := Data.TopCenter.Forward, Left := Data.TopCenter.Left, Up := Data.TopCenter.Up - ThickCm},
                        Rotation := MakePitchRotation(TiltRad),
                        Scale := vector3{Forward := Data.LengthCm / 100.0, Left := Data.WidthCm / 100.0, Up := ThickCm / 100.0}
                    },
                    M_Alpine_WoodPlanks{},
                    true
                )
                Mover := keyframed_movement_component{Entity := Deck}
                Deck.AddComponents(array{Mover})
                AxleTop := vector3{Forward := Data.TopCenter.Forward, Left := Data.TopCenter.Left, Up := Data.TopCenter.Up - ThickCm - 4.0}
                Pier := MakeBoxEntity(
                    MakeSupportPierTransform(AxleTop, vector3{Forward := 1.0, Left := 0.0, Up := 0.0}, 70.0, ValleyFloorUp),
                    MI_Alpine_Support{},
                    false
                )
                CommitBatch(array{Deck, Pier})
                spawn { RunSeesaw(Mover, Data, TiltRad, TrackBuildId) }

            trials_mover_kind.Platform =>
                ThickCm := 45.0
                Deck := MakeBoxEntity(
                    transform{
                        Translation := vector3{Forward := Data.TopCenter.Forward, Left := Data.TopCenter.Left, Up := Data.TopCenter.Up - ThickCm},
                        Rotation := MakePitchRotation(0.0),
                        Scale := vector3{Forward := Data.LengthCm / 100.0, Left := Data.WidthCm / 100.0, Up := ThickCm / 100.0}
                    },
                    MI_Alpine_Ramp{},
                    true
                )
                # No travel: a fixed deck.
                if (VectorLength(Data.MoveBy) < 1.0):
                    CommitBatch(array{Deck})
                    return
                Mover := keyframed_movement_component{Entity := Deck}
                Deck.AddComponents(array{Mover})
                CommitBatch(array{Deck})
                # Pingpong plays each end pause twice (there and back), so every keyframe holds half of it.
                HalfPause := Data.PauseSeconds * 0.5
                Mover.SetKeyframes(
                    array{
                        MakeMoverDelta(Still, 0.0, HalfPause, linear_easing_function{}),
                        MakeMoverDelta(Data.MoveBy, 0.0, Data.MoveSeconds, ease_in_out_cubic_bezier_easing_function{}),
                        MakeMoverDelta(Still, 0.0, HalfPause, linear_easing_function{})
                    },
                    pingpong_keyframed_movement_playback_mode{}
                )
                Mover.Play()

            trials_mover_kind.Rock =>
                # Two crossed granite blocks sunk in the road, with a snow cap.
                SizeCm := Data.LengthCm
                BaseUp := Data.TopCenter.Up - 45.0
                RockAt := vector3{Forward := Data.TopCenter.Forward, Left := Data.TopCenter.Left, Up := BaseUp}
                CoreScale := vector3{Forward := SizeCm * 0.72 / 100.0, Left := SizeCm * 0.72 / 100.0, Up := SizeCm * 0.85 / 100.0}
                SideScale := vector3{Forward := SizeCm * 0.80 / 100.0, Left := SizeCm * 0.66 / 100.0, Up := SizeCm * 0.55 / 100.0}
                Core := MakeBoxEntity(transform{Translation := RockAt, Rotation := MakeFlatYawRotation(0.35), Scale := CoreScale}, MI_Alpine_Support{}, true)
                Shoulder := MakeBoxEntity(transform{Translation := RockAt, Rotation := MakeFlatYawRotation(1.15), Scale := SideScale}, MI_Alpine_Support{}, true)
                CapAt := vector3{Forward := RockAt.Forward, Left := RockAt.Left, Up := BaseUp + SizeCm * 0.85 - 4.0}
                CapScale := vector3{Forward := SizeCm * 0.76 / 100.0, Left := SizeCm * 0.76 / 100.0, Up := 0.18}
                Cap := MakeBoxEntity(transform{Translation := CapAt, Rotation := MakeFlatYawRotation(0.35), Scale := CapScale}, MI_Alpine_SnowTrack{}, false)
                CommitBatch(array{Core, Shoulder, Cap})

            trials_mover_kind.RollerLog =>
                # Six crossed boxes make a 12-sided log around a parent entity placed on its axis.
                Axis := entity{}
                Axis.SetLocalTransform(transform{Translation := Data.TopCenter})
                var Slices:[]entity = array{}
                for (Idx := 0..5):
                    SliceRot := MakePitchRotation(IntToFloat(Idx) * 0.523599)
                    SliceUp := GetRotatedUp(SliceRot)
                    HalfCm := Data.LengthCm * 0.5
                    SliceMat:material = if (M := Mod[Idx, 2], M = 0) { M_Alpine_WoodPlanks{} } else { MI_Alpine_Timber{} }
                    LogBox := MakeBoxEntity(
                        transform{
                            Translation := vector3{Forward := Data.OffAxisCm - SliceUp.Forward * HalfCm, Left := 0.0, Up := -SliceUp.Up * HalfCm},
                            Rotation := SliceRot,
                            Scale := vector3{Forward := Data.LengthCm * 0.268 / 100.0, Left := Data.WidthCm / 100.0, Up := Data.LengthCm / 100.0}
                        },
                        SliceMat,
                        true
                    )
                    set Slices += array{LogBox}
                Mover := keyframed_movement_component{Entity := Axis}
                Axis.AddComponents(array{Mover})
                Axis.AddEntities(Slices)
                CommitBatch(array{Axis})
                # Three 120° turns close a full circle, so the loop has no visible jump.
                ThirdTurn := MakeMoverDelta(Still, -2.094395 * Data.SpinSign, Data.MoveSeconds / 3.0, linear_easing_function{})
                Mover.SetKeyframes(array{ThirdTurn, ThirdTurn, ThirdTurn}, loop_keyframed_movement_playback_mode{})
                Mover.Play()

    # Tips the seesaw when a bike passes its axle and brings it back once nobody is on the far half.
    RunSeesaw<private>(Mover:keyframed_movement_component, Data:trials_mover_data, TiltRad:float, BuildId:int)<suspends>:void =
        # Longer seesaws tip slower, so the far end never slams down.
        TipSeconds := ClampFloat(Data.LengthCm * 0.00062, 0.7, 1.6)
        Still := vector3{Forward := 0.0, Left := 0.0, Up := 0.0}
        var IsTipped:logic = false
        var FreeTime:float = 0.0
        loop:
            Sleep(0.1)
            if (BuildId <> TrackBuildId):
                break
            var IsFarHalfBusy:logic = false
            if (Playspace := Entity.GetPlayspaceForEntity[]):
                for (Rider : Playspace.GetPlayers(), Bike := Rider.GetFortCharacter[].GetVehicle[]):
                    BikePos := Bike.GetGlobalTransform().Translation
                    AheadCm := BikePos.Forward - Data.TopCenter.Forward
                    if (AheadCm > 40.0, AheadCm < Data.LengthCm * 0.5 + 250.0, Abs(BikePos.Up - Data.TopCenter.Up) < 500.0):
                        set IsFarHalfBusy = true
            set FreeTime = if (IsFarHalfBusy?) { 0.0 } else { FreeTime + 0.1 }
            ShouldTip := if (IsFarHalfBusy?, IsTipped = false) { true } else { false }
            ShouldReturn := if (IsTipped?, FreeTime >= 1.0) { true } else { false }
            if (ShouldTip? or ShouldReturn?):
                TurnRad := if (ShouldTip?) { -2.0 * TiltRad } else { 2.0 * TiltRad }
                Mover.SetKeyframes(
                    array{MakeMoverDelta(Still, TurnRad, TipSeconds, ease_in_out_cubic_bezier_easing_function{})},
                    oneshot_keyframed_movement_playback_mode{}
                )
                Mover.Play()
                set IsTipped = ShouldTip
                # Let the move finish before measuring again (the next one starts from the current pose).
                Sleep(TipSeconds + 0.1)

    # Selects the primary stage surface PBR material instance.
    SelectPrimarySurfaceMaterial<private>(SurfaceType:track_surface_type):material =
        case (SurfaceType):
            track_surface_type.SnowTrack => MI_Alpine_SnowTrack{}
            track_surface_type.Asphalt => MI_Alpine_Asphalt{}
            track_surface_type.Gravel => MI_Alpine_Gravel{}
            _ => MI_Alpine_Dirt{}

    # Picks the Alpine material for the active spline zone and stage surface.
    SelectZoneMaterial<private>(
        Zone:track_zone_type,
        SurfaceType:track_surface_type,
        T:float,
        GapStartT:float
    ):material =
        case (Zone):
            track_zone_type.Ramp => MI_Alpine_Ramp{}
            track_zone_type.PrecisionBridge => M_Alpine_WoodPlanks{}
            track_zone_type.WoodDeck => M_Alpine_WoodPlanks{}
            track_zone_type.BalanceLog => M_Alpine_WoodPlanks{}
            track_zone_type.SteelBeam => MI_Arch_TrussMetal{}
            track_zone_type.IceTunnel => MI_Alpine_SnowTrack{}
            track_zone_type.Finish => MI_Alpine_Finish{}
            track_zone_type.JumpGap =>
                if (T < GapStartT):
                    MI_Alpine_Ramp{}
                else:
                    SelectPrimarySurfaceMaterial(SurfaceType)
            _ => SelectPrimarySurfaceMaterial(SurfaceType)

    # Collidable guided lane rails for AlpineTrials 2.5D:
    # - Far side (+Left / background): 54 cm alpine truss rail framing depth clearly
    # - Near side (-Left / camera side): 38 cm low guide curb keeping the bike centered without blocking view!
    BuildTrialsGuideRailEntities<private>(
        StartPos:vector3,
        EndPos:vector3,
        WidthCm:float,
        ExtraOverlapCm:float
    ):[]entity =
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
        Rot := MakeDirectionRotation(Chord, 0.0)
        LocalLeft := GetRotatedLeft(Rot)
        HalfOffset := (WidthCm * 0.5) - 10.0

        FarPos := vector3{
            Forward := MidTop.Forward + LocalLeft.Forward * HalfOffset,
            Left := MidTop.Left + LocalLeft.Left * HalfOffset,
            Up := MidTop.Up + LocalLeft.Up * HalfOffset - 6.0
        }
        NearPos := vector3{
            Forward := MidTop.Forward - LocalLeft.Forward * HalfOffset,
            Left := MidTop.Left - LocalLeft.Left * HalfOffset,
            Up := MidTop.Up - LocalLeft.Up * HalfOffset - 6.0
        }
        FarRail := MakeBoxEntity(
            transform{
                Translation := FarPos,
                Rotation := Rot,
                Scale := vector3{Forward := SafeLen / 100.0, Left := 0.22, Up := 0.56}
            },
            MI_Arch_TrussMetal{},
            true
        )
        # Low non-obstructing camera-side lip (~8 cm above deck) so tires & wood planks stay 100% visible!
        NearCurb := MakeBoxEntity(
            transform{
                Translation := NearPos,
                Rotation := Rot,
                Scale := vector3{Forward := SafeLen / 100.0, Left := 0.16, Up := 0.14}
            },
            MI_Alpine_Timber{},
            true
        )
        array{FarRail, NearCurb}

    # Adds a 45-degree rolled chamfered wood core beneath BalanceLog slabs so they look and feel
    # like real round pine tree trunks suspended lengthwise over the alpine ravine!
    BuildBalanceLogUnderBody<private>(
        StartPos:vector3,
        EndPos:vector3,
        WidthCm:float,
        ExtraOverlapCm:float
    ):[]entity =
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
        # Roll 45 degrees (0.7854 rad) around Forward for octagonal round log cross-section.
        # MyBox pivot is at bottom-center (0, 0, 0) while geometric center is at +0.5*DiagCm along LogUp.
        # Compute exact PivotPos from DesiredCenter so the rolled log is 100% laterally centered and its
        # top ridge stays 12 cm BELOW MidTop (never occluding motorcycle tires!).
        BaseRot := MakeDirectionRotation(Chord, 0.0)
        BaseUp := GetRotatedUp(BaseRot)
        RollRot := MakeRotationFromEulerRadians(0.0, 0.0, 0.785398)
        LogRot := RollRot * BaseRot
        LogUp := GetRotatedUp(LogRot)
        DiagCm := WidthCm * 0.76
        DropBelowDeck := (DiagCm * 0.707107) + 12.0
        DesiredCenter := vector3{
            Forward := MidTop.Forward - BaseUp.Forward * DropBelowDeck,
            Left := MidTop.Left - BaseUp.Left * DropBelowDeck,
            Up := MidTop.Up - BaseUp.Up * DropBelowDeck
        }
        PivotPos := vector3{
            Forward := DesiredCenter.Forward - LogUp.Forward * (DiagCm * 0.5),
            Left := DesiredCenter.Left - LogUp.Left * (DiagCm * 0.5),
            Up := DesiredCenter.Up - LogUp.Up * (DiagCm * 0.5)
        }
        LogCore := MakeBoxEntity(
            transform{
                Translation := PivotPos,
                Rotation := LogRot,
                Scale := vector3{Forward := SafeLen / 100.0, Left := DiagCm / 100.0, Up := DiagCm / 100.0}
            },
            M_Alpine_WoodPlanks{},
            false
        )
        array{LogCore}

    # Adds the vertical steel web and lower flange beneath a narrow SteelBeam top deck to form an I-beam girder.
    BuildSteelBeamWeb<private>(
        StartPos:vector3,
        EndPos:vector3,
        WidthCm:float,
        ExtraOverlapCm:float
    ):[]entity =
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
        Rot := MakeDirectionRotation(Chord, 0.0)
        Web := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := MidTop.Forward, Left := MidTop.Left, Up := MidTop.Up - 122.0},
                Rotation := Rot,
                Scale := vector3{Forward := SafeLen / 100.0, Left := 0.34, Up := 0.92}
            },
            MI_Arch_TrussMetal{},
            false
        )
        LowerFlange := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := MidTop.Forward, Left := MidTop.Left, Up := MidTop.Up - 148.0},
                Rotation := Rot,
                Scale := vector3{Forward := SafeLen / 100.0, Left := (WidthCm * 0.92) / 100.0, Up := 0.28}
            },
            MI_Alpine_Ramp{},
            false
        )
        array{Web, LowerFlange}

    # Builds a full 360-degree vertical helical stunt loop (36 smooth slabs + inner containment curbs + truss piers).
    # Uses sign-exact incremental MakeShortestRotationBetween so all 360 degrees orient inward with zero seams!
    BuildTrialsVerticalLoopEntities<private>(LoopData:trials_loop_data):[]entity =
        var Out:[]entity = array{}
        NumSegs := 36
        TwoPi := 6.2831853
        StepRad := TwoPi / IntToFloat(NumSegs)
        R := LoopData.RadiusCm
        CenterF := LoopData.CenterForward
        CenterU := LoopData.BaseUp + R
        DeckWidth := 310.0
        DeckThick := 46.0
        ChordLen := (2.0 * R * Sin(StepRad * 0.5)) + 26.0

        # Sign-exact incremental rotation around Left: (1,0,0) -> (Cos(StepRad), 0, Sin(StepRad))
        StepRot := MakeShortestRotationBetween(
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            vector3{Forward := Cos(StepRad), Left := 0.0, Up := Sin(StepRad)}
        )
        HalfStepRot := MakeShortestRotationBetween(
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            vector3{Forward := Cos(StepRad * 0.5), Left := 0.0, Up := Sin(StepRad * 0.5)}
        )
        var CurRot:rotation = HalfStepRot

        for (Idx := 0..NumSegs - 1):
            MidFrac := (IntToFloat(Idx) + 0.5) / IntToFloat(NumSegs)
            Theta := MidFrac * TwoPi
            InnerPos := vector3{
                Forward := CenterF + R * Sin(Theta),
                Left := LerpFloat(LoopData.EntryLeftCm, LoopData.ExitLeftCm, MidFrac),
                Up := CenterU - R * Cos(Theta)
            }
            InwardUp := GetRotatedUp(CurRot)
            SlabOrigin := vector3{
                Forward := InnerPos.Forward - InwardUp.Forward * DeckThick,
                Left := InnerPos.Left - InwardUp.Left * DeckThick,
                Up := InnerPos.Up - InwardUp.Up * DeckThick
            }
            SlabMat := if (M := Mod[Idx, 2], M = 0) { MI_Alpine_Ramp{} } else { MI_Alpine_Asphalt{} }
            SlabEnt := MakeBoxEntity(
                transform{
                    Translation := SlabOrigin,
                    Rotation := CurRot,
                    Scale := vector3{Forward := ChordLen / 100.0, Left := DeckWidth / 100.0, Up := DeckThick / 100.0}
                },
                SlabMat,
                true
            )
            set Out += array{SlabEnt}

            # Twin collidable inner containment rails (38 cm) keeping the bike locked smoothly inside the loop!
            HalfEdge := (DeckWidth * 0.5) - 10.0
            LeftRailPos := vector3{
                Forward := InnerPos.Forward - InwardUp.Forward * 6.0,
                Left := InnerPos.Left + HalfEdge,
                Up := InnerPos.Up - InwardUp.Up * 6.0
            }
            RightRailPos := vector3{
                Forward := InnerPos.Forward - InwardUp.Forward * 6.0,
                Left := InnerPos.Left - HalfEdge,
                Up := InnerPos.Up - InwardUp.Up * 6.0
            }
            LeftRail := MakeBoxEntity(
                transform{
                    Translation := LeftRailPos,
                    Rotation := CurRot,
                    Scale := vector3{Forward := ChordLen / 100.0, Left := 0.20, Up := 0.36}
                },
                MI_Arch_TrussMetal{},
                true
            )
            # Low camera-side containment lip so the bike & tires remain clearly visible inside the 360° loop!
            RightRail := MakeBoxEntity(
                transform{
                    Translation := RightRailPos,
                    Rotation := CurRot,
                    Scale := vector3{Forward := ChordLen / 100.0, Left := 0.16, Up := 0.16}
                },
                MI_Arch_TrussMetal{},
                true
            )
            set Out += array{LeftRail, RightRail}

            set CurRot = CurRot * StepRot

        # Structural steel truss support towers anchored cleanly UNDERNEATH the far flank of the loop
        # (never piercing the road deck or blocking the 2.5D side camera view!).
        SupportLeft := LoopData.ExitLeftCm + 125.0
        SupportTopUp := LoopData.BaseUp - 52.0
        TowerA := MakeSupportPierTransform(
            vector3{Forward := CenterF - R * 0.62, Left := SupportLeft, Up := SupportTopUp},
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            95.0,
            ValleyFloorUp
        )
        TowerB := MakeSupportPierTransform(
            vector3{Forward := CenterF + R * 0.62, Left := SupportLeft, Up := SupportTopUp},
            vector3{Forward := 1.0, Left := 0.0, Up := 0.0},
            95.0,
            ValleyFloorUp
        )
        set Out += array{
            MakeBoxEntity(TowerA, MI_Arch_TrussMetal{}, false),
            MakeBoxEntity(TowerB, MI_Arch_TrussMetal{}, false)
        }
        Out

    # Non-collidable low visual side strips framing narrow timber bridges and ski-jump chutes.
    BuildBridgeTrimEntities<private>(
        StartPos:vector3,
        EndPos:vector3,
        BankRad:float,
        WidthCm:float,
        ExtraOverlapCm:float
    ):[]entity =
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
        LocalLeft := GetRotatedLeft(Rot)
        HalfOffset := (WidthCm * 0.5) - 14.0
        TrimScale := vector3{
            Forward := SafeLen / 100.0,
            Left := 0.22,
            Up := 0.22
        }
        LeftPos := vector3{
            Forward := MidTop.Forward + LocalLeft.Forward * HalfOffset,
            Left := MidTop.Left + LocalLeft.Left * HalfOffset,
            Up := MidTop.Up + LocalLeft.Up * HalfOffset
        }
        RightPos := vector3{
            Forward := MidTop.Forward - LocalLeft.Forward * HalfOffset,
            Left := MidTop.Left - LocalLeft.Left * HalfOffset,
            Up := MidTop.Up - LocalLeft.Up * HalfOffset
        }
        LeftEnt := MakeBoxEntity(
            transform{Translation := LeftPos, Rotation := Rot, Scale := TrimScale},
            MI_Alpine_Ramp{},
            false
        )
        RightEnt := MakeBoxEntity(
            transform{Translation := RightPos, Rotation := Rot, Scale := TrimScale},
            MI_Alpine_Ramp{},
            false
        )
        array{LeftEnt, RightEnt}

    # Selects the crisp 3:2 hanging checkpoint tag material (CP 01..CP 04).
    SelectCheckpointTagMaterial<private>(CpIndex:int):material =
        case (CpIndex):
            1 => MI_Arch_CP01{}
            2 => MI_Arch_CP02{}
            3 => MI_Arch_CP03{}
            _ => MI_Arch_CP04{}

    # Builds a championship Metal Truss Sponsor Gantry for SALIDA and META.
    BuildTrussGantryEntities<private>(
        BaseCenter:vector3,
        ForwardDir:vector3,
        SpanWidthCm:float,
        ExtraPlinthCm:float,
        HeaderBannerMat:material,
        AccentMat:material,
        IsFinish:logic
    ):[]entity =
        var Out:[]entity = array{}
        Rot := MakeHorizontalDirectionRotation(ForwardDir)
        LocalFwd := NormalizeOrForward(vector3{Forward := ForwardDir.Forward, Left := ForwardDir.Left, Up := 0.0})
        LocalLeft := GetRotatedLeft(Rot)

        PillarSizeCm := 170.0
        PillarModH := 253.5
        SeamH := 10.0
        HalfPillarOffset := (SpanWidthCm * 0.5) + (PillarSizeCm * 0.5)
        TotalOuterWidthCm := SpanWidthCm + 2.0 * PillarSizeCm + 30.0

        LowerModBaseUp := BaseCenter.Up - 16.0 + ExtraPlinthCm
        SeamUp := LowerModBaseUp + PillarModH
        UpperModBaseUp := SeamUp + SeamH
        HeaderBaseUp := UpperModBaseUp + PillarModH

        for (SideIdx := 0..1):
            Sign := if (SideIdx = 0) { 1.0 } else { -1.0 }
            ColFwd := BaseCenter.Forward + LocalLeft.Forward * (HalfPillarOffset * Sign)
            ColLeft := BaseCenter.Left + LocalLeft.Left * (HalfPillarOffset * Sign)
            PlinthH := 54.0 + ExtraPlinthCm

            PlinthEnt := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := BaseCenter.Up - 70.0},
                    Rotation := Rot,
                    Scale := vector3{Forward := 2.20, Left := 2.20, Up := PlinthH / 100.0}
                },
                MI_Arch_TrussMetal{},
                false
            )
            LowerCol := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := LowerModBaseUp},
                    Rotation := Rot,
                    Scale := vector3{Forward := PillarSizeCm / 100.0, Left := PillarSizeCm / 100.0, Up := PillarModH / 100.0}
                },
                MI_Arch_Pillar{},
                false
            )
            SeamRing := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := SeamUp},
                    Rotation := Rot,
                    Scale := vector3{Forward := (PillarSizeCm + 8.0) / 100.0, Left := (PillarSizeCm + 8.0) / 100.0, Up := SeamH / 100.0}
                },
                MI_Arch_TrussMetal{},
                false
            )
            UpperCol := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := UpperModBaseUp},
                    Rotation := Rot,
                    Scale := vector3{Forward := PillarSizeCm / 100.0, Left := PillarSizeCm / 100.0, Up := PillarModH / 100.0}
                },
                MI_Arch_Pillar{},
                false
            )
            set Out += array{PlinthEnt, LowerCol, SeamRing, UpperCol}

        TrussBottomUp := HeaderBaseUp - 70.0
        TrussTopUp := HeaderBaseUp - 12.0
        TrussSpanCm := SpanWidthCm + 20.0
        for (FbIdx := 0..1):
            FbSign := if (FbIdx = 0) { -1.0 } else { 1.0 }
            RailOffset := 48.0 * FbSign
            BotRail := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := BaseCenter.Forward + LocalFwd.Forward * RailOffset,
                        Left := BaseCenter.Left + LocalFwd.Left * RailOffset,
                        Up := TrussBottomUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.13, Left := TrussSpanCm / 100.0, Up := 0.13}
                },
                MI_Arch_TrussMetal{},
                false
            )
            TopRail := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := BaseCenter.Forward + LocalFwd.Forward * RailOffset,
                        Left := BaseCenter.Left + LocalFwd.Left * RailOffset,
                        Up := TrussTopUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.13, Left := TrussSpanCm / 100.0, Up := 0.13}
                },
                MI_Arch_TrussMetal{},
                false
            )
            set Out += array{BotRail, TopRail}

        StrutCount := 7
        for (StrutIdx := 0..StrutCount - 1):
            Frac := (IntToFloat(StrutIdx) + 0.5) / IntToFloat(StrutCount)
            LatOff := LerpFloat(-SpanWidthCm * 0.46, SpanWidthCm * 0.46, Frac)
            StrutCenter := vector3{
                Forward := BaseCenter.Forward + LocalLeft.Forward * LatOff,
                Left := BaseCenter.Left + LocalLeft.Left * LatOff,
                Up := TrussBottomUp
            }
            CrossTie := MakeBoxEntity(
                transform{
                    Translation := StrutCenter,
                    Rotation := Rot,
                    Scale := vector3{Forward := 1.08, Left := 0.11, Up := 0.11}
                },
                MI_Arch_TrussMetal{},
                false
            )
            FrontRib := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := StrutCenter.Forward - LocalFwd.Forward * 48.0,
                        Left := StrutCenter.Left - LocalFwd.Left * 48.0,
                        Up := TrussBottomUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.11, Left := 0.11, Up := 0.70}
                },
                MI_Arch_TrussMetal{},
                false
            )
            RearRib := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := StrutCenter.Forward + LocalFwd.Forward * 48.0,
                        Left := StrutCenter.Left + LocalFwd.Left * 48.0,
                        Up := TrussBottomUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.11, Left := 0.11, Up := 0.70}
                },
                MI_Arch_TrussMetal{},
                false
            )
            set Out += array{CrossTie, FrontRib, RearRib}

        HeaderH := 288.0
        FasciaCore := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := HeaderBaseUp + 2.0},
                Rotation := Rot,
                Scale := vector3{Forward := 1.66, Left := TotalOuterWidthCm / 100.0, Up := (HeaderH - 4.0) / 100.0}
            },
            MI_Arch_NavyPanel{},
            false
        )
        LowerTrim := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := HeaderBaseUp - 14.0},
                Rotation := Rot,
                Scale := vector3{Forward := 1.72, Left := (TotalOuterWidthCm + 24.0) / 100.0, Up := 0.13}
            },
            AccentMat,
            false
        )
        UpperTrim := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := HeaderBaseUp + HeaderH + 1.0},
                Rotation := Rot,
                Scale := vector3{Forward := 1.72, Left := (TotalOuterWidthCm + 24.0) / 100.0, Up := 0.15}
            },
            AccentMat,
            false
        )
        set Out += array{FasciaCore, LowerTrim, UpperTrim}

        HeroBillboard := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := HeaderBaseUp},
                Rotation := Rot,
                Scale := vector3{Forward := 1.78, Left := 5.16, Up := HeaderH / 100.0}
            },
            HeaderBannerMat,
            false
        )
        set Out += array{HeroBillboard}

        if (IsFinish?):
            for (BeaconIdx := 0..1):
                BSign := if (BeaconIdx = 0) { 1.0 } else { -1.0 }
                BeaconEnt := MakeBoxEntity(
                    transform{
                        Translation := vector3{
                            Forward := BaseCenter.Forward + LocalLeft.Forward * (HalfPillarOffset * BSign),
                            Left := BaseCenter.Left + LocalLeft.Left * (HalfPillarOffset * BSign),
                            Up := HeaderBaseUp + HeaderH + 18.0
                        },
                        Rotation := Rot,
                        Scale := vector3{Forward := 1.25, Left := 1.55, Up := 0.65}
                    },
                    MI_Alpine_Finish{},
                    false
                )
                set Out += array{BeaconEnt}
            FinishMatEnt := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := BaseCenter.Up - 3.0},
                    Rotation := Rot,
                    Scale := vector3{Forward := 1.10, Left := SpanWidthCm / 100.0, Up := 0.09}
                },
                MI_Alpine_Finish{},
                false
            )
            set Out += array{FinishMatEnt}

        Out

    # Builds a compact Championship Truss Checkpoint Arch for CP 01..04.
    BuildCheckpointTrussEntities<private>(
        CpIndex:int,
        BaseCenter:vector3,
        ForwardDir:vector3,
        SpanWidthCm:float
    ):[]entity =
        var Out:[]entity = array{}
        var StatusMeshes:[]MyBox = array{}
        Rot := MakeHorizontalDirectionRotation(ForwardDir)
        LocalFwd := NormalizeOrForward(vector3{Forward := ForwardDir.Forward, Left := ForwardDir.Left, Up := 0.0})
        LocalLeft := GetRotatedLeft(Rot)

        PillarSizeCm := 150.0
        PillarModH := 223.6
        SeamH := 8.0
        HalfPillarOffset := (SpanWidthCm * 0.5) + (PillarSizeCm * 0.5)
        TotalOuterWidthCm := SpanWidthCm + 2.0 * PillarSizeCm + 24.0

        LowerModBaseUp := BaseCenter.Up + 10.0
        SeamUp := LowerModBaseUp + PillarModH
        UpperModBaseUp := SeamUp + SeamH
        HeaderBaseUp := UpperModBaseUp + PillarModH

        for (SideIdx := 0..1):
            Sign := if (SideIdx = 0) { 1.0 } else { -1.0 }
            ColFwd := BaseCenter.Forward + LocalLeft.Forward * (HalfPillarOffset * Sign)
            ColLeft := BaseCenter.Left + LocalLeft.Left * (HalfPillarOffset * Sign)

            PlinthEnt := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := BaseCenter.Up - 60.0},
                    Rotation := Rot,
                    Scale := vector3{Forward := 1.95, Left := 1.95, Up := 0.70}
                },
                MI_Arch_TrussMetal{},
                false
            )
            LowerCol := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := LowerModBaseUp},
                    Rotation := Rot,
                    Scale := vector3{Forward := PillarSizeCm / 100.0, Left := PillarSizeCm / 100.0, Up := PillarModH / 100.0}
                },
                MI_Arch_Pillar{},
                false
            )
            SeamRing := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := SeamUp},
                    Rotation := Rot,
                    Scale := vector3{Forward := (PillarSizeCm + 8.0) / 100.0, Left := (PillarSizeCm + 8.0) / 100.0, Up := SeamH / 100.0}
                },
                MI_Arch_TrussMetal{},
                false
            )
            UpperCol := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := UpperModBaseUp},
                    Rotation := Rot,
                    Scale := vector3{Forward := PillarSizeCm / 100.0, Left := PillarSizeCm / 100.0, Up := PillarModH / 100.0}
                },
                MI_Arch_Pillar{},
                false
            )
            set Out += array{PlinthEnt, LowerCol, SeamRing, UpperCol}

        TrussBottomUp := HeaderBaseUp - 60.0
        TrussTopUp := HeaderBaseUp - 10.0
        TrussSpanCm := SpanWidthCm + 16.0
        for (FbIdx := 0..1):
            FbSign := if (FbIdx = 0) { -1.0 } else { 1.0 }
            RailOffset := 42.0 * FbSign
            BotRail := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := BaseCenter.Forward + LocalFwd.Forward * RailOffset,
                        Left := BaseCenter.Left + LocalFwd.Left * RailOffset,
                        Up := TrussBottomUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.11, Left := TrussSpanCm / 100.0, Up := 0.11}
                },
                MI_Arch_TrussMetal{},
                false
            )
            TopRail := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := BaseCenter.Forward + LocalFwd.Forward * RailOffset,
                        Left := BaseCenter.Left + LocalFwd.Left * RailOffset,
                        Up := TrussTopUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.11, Left := TrussSpanCm / 100.0, Up := 0.11}
                },
                MI_Arch_TrussMetal{},
                false
            )
            set Out += array{BotRail, TopRail}

        StrutCount := 7
        for (StrutIdx := 0..StrutCount - 1):
            Frac := (IntToFloat(StrutIdx) + 0.5) / IntToFloat(StrutCount)
            LatOff := LerpFloat(-SpanWidthCm * 0.45, SpanWidthCm * 0.45, Frac)
            StrutCenter := vector3{
                Forward := BaseCenter.Forward + LocalLeft.Forward * LatOff,
                Left := BaseCenter.Left + LocalLeft.Left * LatOff,
                Up := TrussBottomUp
            }
            CrossTie := MakeBoxEntity(
                transform{
                    Translation := StrutCenter,
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.94, Left := 0.10, Up := 0.10}
                },
                MI_Arch_TrussMetal{},
                false
            )
            FrontRib := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := StrutCenter.Forward - LocalFwd.Forward * 42.0,
                        Left := StrutCenter.Left - LocalFwd.Left * 42.0,
                        Up := TrussBottomUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.10, Left := 0.10, Up := 0.60}
                },
                MI_Arch_TrussMetal{},
                false
            )
            RearRib := MakeBoxEntity(
                transform{
                    Translation := vector3{
                        Forward := StrutCenter.Forward + LocalFwd.Forward * 42.0,
                        Left := StrutCenter.Left + LocalFwd.Left * 42.0,
                        Up := TrussBottomUp
                    },
                    Rotation := Rot,
                    Scale := vector3{Forward := 0.10, Left := 0.10, Up := 0.60}
                },
                MI_Arch_TrussMetal{},
                false
            )
            set Out += array{CrossTie, FrontRib, RearRib}

        HeaderH := 232.0
        FasciaCore := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := HeaderBaseUp + 2.0},
                Rotation := Rot,
                Scale := vector3{Forward := 1.48, Left := TotalOuterWidthCm / 100.0, Up := (HeaderH - 4.0) / 100.0}
            },
            MI_Arch_TealPanel{},
            false
        )
        set Out += array{FasciaCore}

        for (RailIdx := 0..1):
            RailUp := if (RailIdx = 0) { HeaderBaseUp - 13.0 } else { HeaderBaseUp + HeaderH + 1.0 }
            RailEnt := entity{}
            RailEnt.SetLocalTransform(transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := RailUp},
                Rotation := Rot,
                Scale := vector3{Forward := 1.54, Left := (TotalOuterWidthCm + 20.0) / 100.0, Up := 0.12}
            })
            RailMesh := MyBox{Entity := RailEnt}
            set RailMesh.Material_0 = MI_Alpine_Origin{}
            set RailMesh.Collidable = false
            set RailMesh.Queryable = false
            RailEnt.AddComponents(array{RailMesh})
            set StatusMeshes += array{RailMesh}
            set Out += array{RailEnt}

        TopBannerEnt := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := HeaderBaseUp},
                Rotation := Rot,
                Scale := vector3{Forward := 1.60, Left := 4.16, Up := HeaderH / 100.0}
            },
            MI_Arch_CP{},
            false
        )
        set Out += array{TopBannerEnt}

        TagMat := SelectCheckpointTagMaterial(CpIndex)
        SignBottomUp := TrussBottomUp - 160.0
        HangingSignEnt := MakeBoxEntity(
            transform{
                Translation := vector3{Forward := BaseCenter.Forward, Left := BaseCenter.Left, Up := SignBottomUp},
                Rotation := Rot,
                Scale := vector3{Forward := 0.10, Left := 2.236, Up := 1.50}
            },
            TagMat,
            false
        )
        LeftCable := MakeBoxEntity(
            transform{
                Translation := vector3{
                    Forward := BaseCenter.Forward + LocalLeft.Forward * 92.0,
                    Left := BaseCenter.Left + LocalLeft.Left * 92.0,
                    Up := SignBottomUp + 148.0
                },
                Rotation := Rot,
                Scale := vector3{Forward := 0.08, Left := 0.08, Up := 0.18}
            },
            MI_Arch_TrussMetal{},
            false
        )
        RightCable := MakeBoxEntity(
            transform{
                Translation := vector3{
                    Forward := BaseCenter.Forward - LocalLeft.Forward * 92.0,
                    Left := BaseCenter.Left - LocalLeft.Left * 92.0,
                    Up := SignBottomUp + 148.0
                },
                Rotation := Rot,
                Scale := vector3{Forward := 0.08, Left := 0.08, Up := 0.18}
            },
            MI_Arch_TrussMetal{},
            false
        )
        set Out += array{HangingSignEnt, LeftCable, RightCable}

        for (MatIdx := 0..1):
            MSign := if (MatIdx = 0) { -1.0 } else { 1.0 }
            MatOffset := 46.0 * MSign
            StripEnt := entity{}
            StripEnt.SetLocalTransform(transform{
                Translation := vector3{
                    Forward := BaseCenter.Forward + LocalFwd.Forward * MatOffset,
                    Left := BaseCenter.Left + LocalFwd.Left * MatOffset,
                    Up := BaseCenter.Up - 3.0
                },
                Rotation := Rot,
                Scale := vector3{Forward := 0.42, Left := SpanWidthCm / 100.0, Up := 0.09}
            })
            StripMesh := MyBox{Entity := StripEnt}
            set StripMesh.Material_0 = MI_Alpine_Origin{}
            set StripMesh.Collidable = false
            set StripMesh.Queryable = false
            StripEnt.AddComponents(array{StripMesh})
            set StatusMeshes += array{StripMesh}
            set Out += array{StripEnt}

        if (set CheckpointStripMeshes[CpIndex] = StatusMeshes) {}
        Out

    # Compact metallic racing gate marking Level 3+ high-risk shortcut forks.
    BuildForkArchEntities<private>(
        BaseCenter:vector3,
        ForwardDir:vector3,
        SpanWidthCm:float
    ):[]entity =
        var Out:[]entity = array{}
        Rot := MakeHorizontalDirectionRotation(ForwardDir)
        LocalLeft := GetRotatedLeft(Rot)
        PillarSizeCm := 135.0
        PillarModH := 201.2
        HalfSpan := (SpanWidthCm * 0.5) + (PillarSizeCm * 0.5)
        for (SideIdx := 0..1):
            Sign := if (SideIdx = 0) { 1.0 } else { -1.0 }
            ColFwd := BaseCenter.Forward + LocalLeft.Forward * (HalfSpan * Sign)
            ColLeft := BaseCenter.Left + LocalLeft.Left * (HalfSpan * Sign)
            LowerP := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := BaseCenter.Up - 12.0},
                    Rotation := Rot,
                    Scale := vector3{Forward := PillarSizeCm / 100.0, Left := PillarSizeCm / 100.0, Up := PillarModH / 100.0}
                },
                MI_Arch_Pillar{},
                false
            )
            UpperP := MakeBoxEntity(
                transform{
                    Translation := vector3{Forward := ColFwd, Left := ColLeft, Up := BaseCenter.Up - 12.0 + PillarModH + 6.0},
                    Rotation := Rot,
                    Scale := vector3{Forward := PillarSizeCm / 100.0, Left := PillarSizeCm / 100.0, Up := PillarModH / 100.0}
                },
                MI_Arch_Pillar{},
                false
            )
            set Out += array{LowerP, UpperP}
        TopBeam := MakeBoxEntity(
            transform{
                Translation := vector3{
                    Forward := BaseCenter.Forward,
                    Left := BaseCenter.Left,
                    Up := BaseCenter.Up + 2.0 * PillarModH - 6.0
                },
                Rotation := Rot,
                Scale := vector3{Forward := 1.25, Left := (SpanWidthCm + 2.0 * PillarSizeCm + 20.0) / 100.0, Up := 0.90}
            },
            MI_Alpine_Ramp{},
            false
        )
        set Out += array{TopBeam}
        Out

    # Places our signature SM_Gorila_Kaiju towering beside META (always on +Left background side in AlpineTrials!).
    BuildFinishGorilaCameoEntities<private>(FinishPos:vector3, SafeLevel:int, IsTrialsMode:logic):[]entity =
        SideSign := if (IsTrialsMode?):
            1.0
        else if (M := Mod[SafeLevel, 2], M = 0):
            1.0
        else:
            -1.0
        GorilaScale := 34.0
        GorilaFwd := FinishPos.Forward - 1650.0
        GorilaLeft := FinishPos.Left + SideSign * 2750.0
        GorilaCenterUp := FinishPos.Up + 1150.0
        LookDir := NormalizeOrForward(vector3{
            Forward := -0.82,
            Left := -SideSign * 0.57,
            Up := 0.0
        })
        GorilaRot := MakeHorizontalDirectionRotation(LookDir)

        GorilaEnt := entity{}
        GorilaEnt.SetLocalTransform(transform{
            Translation := vector3{Forward := GorilaFwd, Left := GorilaLeft, Up := GorilaCenterUp},
            Rotation := GorilaRot,
            Scale := vector3{Forward := GorilaScale, Left := GorilaScale, Up := GorilaScale}
        })
        GorilaMesh := SM_Gorila_Kaiju{Entity := GorilaEnt}
        set GorilaMesh.Collidable = false
        set GorilaMesh.Queryable = false
        GorilaEnt.AddComponents(array{GorilaMesh})

        PedestalTop := vector3{Forward := GorilaFwd, Left := GorilaLeft, Up := FinishPos.Up - 160.0}
        PedestalXform := MakeSupportPierTransform(PedestalTop, LookDir, 1550.0, ValleyFloorUp)
        PedestalEnt := MakeBoxEntity(PedestalXform, MI_Alpine_Support{}, false)
        array{PedestalEnt, GorilaEnt}
