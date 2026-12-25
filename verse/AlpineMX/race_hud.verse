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

GetHudModeName<public>(Lang:int, HudMode:int)<computes>:string =
    if (HudMode = 0):
        Tr(Lang, "MÍNIMO", "MINIMAL")
    else if (HudMode = 1):
        "NORMAL"
    else:
        Tr(Lang, "COMPLETO", "FULL")

# Converts any runtime string to a Verse UI message.
HudTextMsg<localizes>(Text:string):message = "{Text}"

# 3.5.5: English for the co-driver callouts written in Spanish by spline_math.verse (exact match;
# unknown text is returned unchanged).
TranslateCalloutText<public>(Text:string)<computes>:string =
    Pairs:[]tuple(string, string) = array{
        ("TRONCOS LONGITUDINALES", "LENGTHWISE LOGS"),
        ("¡SIN BARANDILLAS! Equilibrio fino sobre los troncos", "NO RAILS! Fine balance on the logs"),
        ("ASCENSOR", "LIFT"),
        ("Sube, frena encima y sal cuando llegue arriba", "Ride on, brake on top and leave when it is up"),
        ("DOBLE BALANCÍN", "DOUBLE SEESAW"),
        ("Baja el primero con impulso y salta al segundo", "Ride down the first with speed and hop to the second"),
        ("ISLAS QUE SUBEN Y BAJAN", "RISING AND SINKING ISLANDS"),
        ("Salta cuando la siguiente isla esté baja", "Jump when the next island is low"),
        ("BALANCÍN AL ASCENSOR", "SEESAW TO LIFT"),
        ("Espera arriba y baja cuando el ascensor esté abajo", "Wait on top and go when the lift is down"),
        ("TRONCOS LOCOS", "CRAZY LOGS"),
        ("Pasa cada tronco cuando esté hundido", "Cross each log while it is sunk"),
        ("PLATAFORMAS QUE SE CRUZAN", "MEETING PLATFORMS"),
        ("Cruza cuando se junten en el centro", "Cross when they meet in the middle"),
        ("TORRE DE ASCENSORES", "LIFT TOWER"),
        ("Cambia de ascensor cuando se junten", "Change lifts when they meet"),
        ("CASCADA DE BALANCINES", "SEESAW CASCADE"),
        ("Mantén el ritmo y no frenes entre balancines", "Keep the rhythm and do not brake between seesaws"),
        ("DESCENSO GIGANTE", "GIANT DESCENT"),
        ("¡Déjate caer y salta al final!", "Let it roll and jump at the end!"),
        ("LA LOCURA", "THE MADNESS"),
        ("Balancín, dos islas y un tronco: ¡sin parar!", "Seesaw, two islands and a log: don't stop!"),
        ("ESPIRAL PERALTADA", "BANKED SPIRAL"),
        ("Vuelta completa a IZQUIERDA · suelta gas y sigue el peralte", "Full turn to the LEFT · ease off and follow the banking"),
        ("Vuelta completa a DERECHA · suelta gas y sigue el peralte", "Full turn to the RIGHT · ease off and follow the banking"),
        ("SALTO DE DOS ALTURAS", "TWO-LEVEL JUMP"),
        ("Con velocidad: arriba y rápido · Sin ella: abajo y seguro", "With speed: high and fast · Without it: low and safe"),
        ("TÚNEL DE HIELO", "ICE TUNNEL"),
        ("Curvas entre paredes de nieve · no frenes de golpe", "Curves between snow walls · no sudden braking"),
        ("PUENTE ROTO", "BROKEN BRIDGE"),
        ("¡Faltan tablones! Recto y sin soltar gas", "Planks are missing! Straight and full throttle"),
        ("ZIGZAG ENTRE ROCAS", "ROCK SLALOM"),
        ("Rocas a un lado y a otro · elige pronto el hueco", "Rocks on both sides · choose your gap early"),
        ("BALANCÍN GIGANTE", "GIANT SEESAW"),
        ("Despacio se inclina · a fondo sales volando", "Slow and it tips · flat out and you fly"),
        ("BAJADA AL BOSQUE", "DOWN TO THE FOREST"),
        ("Sigue el camino · si te alejas vuelves al checkpoint", "Follow the path · stray too far and you go back to the checkpoint"),
        ("PUENTE DEL ARROYO", "CREEK BRIDGE"),
        ("Tablones de madera · no te salgas", "Wooden planks · stay on them"),
        ("SALTO DEL LEÑADOR", "LUMBERJACK JUMP"),
        ("Acelera en la rampa y aterriza en el camino", "Speed up on the ramp and land on the path"),
        ("BADENES DEL BOSQUE", "FOREST ROLLERS"),
        ("Dos lomas seguidas entre los árboles", "Two hills in a row between the trees"),
        ("PUENTE DEL MIRADOR", "LOOKOUT BRIDGE"),
        ("Pasa por encima del bosque sin salirte", "Cross above the forest without falling off"),
        ("PASARELA DE LAS COPAS", "TREETOP WALKWAY"),
        ("Arriba, entre los árboles · no te caigas", "High among the trees · do not fall off"),
        ("COLINAS DEL BOSQUE", "FOREST HILLS"),
        ("Sube y baja entre los pinos · cuidado con las rocas", "Up and down between the pines · watch out for rocks"),
        ("SALTO TRAS SALTO", "JUMP AFTER JUMP"),
        ("Dos seguidos · aterriza recto y sigue a fondo", "Two in a row · land straight and keep going"),
        ("LA GRAN SUBIDA", "THE LONG CLIMB"),
        ("ESLALON Y DOBLE ESPIRAL", "SLALOM AND DOUBLE SPIRAL"),
        ("PUENTES EN EL CIELO", "BRIDGES IN THE SKY"),
        ("VUELO LARGO", "LONG FLIGHT"),
        ("DOBLE TRAMPOLÍN", "DOUBLE SKI JUMP"),
        ("TORRE EN ESPIRAL", "SPIRAL TOWER"),
        ("Este es el recorrido de este nivel", "This is the route of this level"),
        ("SALIDA DEL BOSQUE", "OUT OF THE FOREST"),
        ("¡Recta final hacia la meta dorada!", "Final straight to the golden finish!"),
        ("LOOPING VERTICAL 360°", "360° VERTICAL LOOP"),
        ("¡COGE CARRERILLA + NITRO! Sin velocidad te quedarás a medias", "BUILD SPEED + NITRO! Too slow and you stall halfway"),
        ("VIGA DE ACERO + SALTO", "STEEL BEAM + JUMP"),
        ("¡Viga estrecha sin barandillas y salto al vacío!", "Narrow beam with no rails and a jump over the void!"),
        ("ESCALONES ALPINOS 2.5D", "2.5D ALPINE STEPS"),
        ("Dosifica el gas + salto cargado [ESPACIO] en cada cresta", "Feather the throttle + charged jump [SPACE] on each crest"),
        ("¡Acelera recto, salta y absorbe la recepción!", "Go straight, jump and absorb the landing!"),
        ("OLAS TÉCNICAS TRIALS", "TECHNICAL TRIALS WAVES"),
        ("Equilibra la moto sobre las crestas seguidas", "Balance the bike over the back-to-back crests"),
        ("ISLAS COLGANTES DE MADERA", "HANGING WOOD ISLANDS"),
        ("¡Encadena saltos precisos de plataforma en plataforma!", "Chain precise jumps from platform to platform!"),
        ("CAÍDA ALPINA + GRAN SALTO", "ALPINE DROP + BIG JUMP"),
        ("¡Coge máxima velocidad en la bajada y vuela sobre el abismo!", "Take max speed downhill and fly over the chasm!"),
        ("PASARELA TRONCOS Y VIGAS", "LOGS & BEAMS WALKWAY"),
        ("¡SIN BARANDILLAS! Alterna troncos estrechos y vigas con saltos", "NO RAILS! Narrow logs and beams with jumps"),
        ("DESCENSO EN DIENTE DE SIERRA", "SAWTOOTH DESCENT"),
        ("¡Controla los escalones en bajada y enlaza los dos saltos!", "Control the downhill steps and link both jumps!"),
        ("ESCALADA FINAL TRIALS", "FINAL TRIALS CLIMB"),
        ("¡Nitro a fondo en la gran rampa hacia la META!", "Full Nitro up the big ramp to the FINISH!"),
        ("PUENTE GRAND PRIX", "GRAND PRIX BRIDGE"),
        ("Tramo de acero a fondo · mantén la línea", "Flat-out steel section · hold your line"),
        ("CHICANE EN S", "S CHICANE"),
        ("Enlazada rápida a IZQUIERDA · traza por el interior", "Fast link to the LEFT · take the inside line"),
        ("Enlazada rápida a DERECHA · traza por el interior", "Fast link to the RIGHT · take the inside line"),
        ("SALTO FINAL GRAND PRIX", "GRAND PRIX FINAL JUMP"),
        ("¡Turbo a fondo hacia la línea de meta!", "Full Turbo to the finish line!"),
        ("RAMPA DE ASFALTO", "ASPHALT RAMP"),
        ("Despegue rápido · aterriza recto en la bajada", "Fast take-off · land straight on the downslope"),
        ("HORQUILLA PERALTADA", "BANKED HAIRPIN"),
        ("Curva cerrada a IZQUIERDA · aprovecha el peralte", "Tight LEFT turn · use the banking"),
        ("Curva cerrada a DERECHA · aprovecha el peralte", "Tight RIGHT turn · use the banking"),
        ("WHOOPS RÍTMICOS", "RHYTHM WHOOPS"),
        ("Mantén el gas recto sobre las crestas", "Keep the throttle straight over the crests"),
        ("SALTO STEP-UP", "STEP-UP JUMP"),
        ("Acelera a fondo para coronar la meseta alta", "Full throttle to reach the high plateau"),
        ("SALTO STEP-DOWN", "STEP-DOWN JUMP"),
        ("Gran caída alpina · alinea la moto en el aire", "Big alpine drop · line the bike up in the air"),
        ("GRAN SALTO ALPINO", "BIG ALPINE JUMP"),
        ("Salto de cresta · prepara la recepción", "Crest jump · get ready to land"),
        ("DESCENSO SKI JUMPING", "SKI JUMPING DESCENT"),
        ("Tubo estrecho a fondo · ¡salta, haz trucos y aterriza recto!", "Narrow chute flat out · jump, trick and land straight!"),
        ("¡RAMPA DE DESPEGUE!", "TAKE-OFF RAMP!"),
        ("¡Gas a fondo + acrobacias en el aire!", "Full throttle + stunts in the air!"),
        ("PUENTE DE MADERA EN S", "S-SHAPED WOOD BRIDGE"),
        ("Tablones estrechos · controla el gas", "Narrow planks · control the throttle"),
        ("BIFURCACIÓN RIESGO/PREMIO", "RISK/REWARD FORK"),
        ("Recto: atajo de madera · Lateral: ruta segura", "Straight: wooden shortcut · Side: safe route"),
        ("SALTO FINAL A LA CIMA", "FINAL JUMP TO THE SUMMIT"),
        ("¡Último vuelo hacia la meta dorada!", "Last flight to the golden finish!")
    }
    for (Pair : Pairs, Pair(0) = Text):
        return Pair(1)
    Text

# English names for the 8 track archetypes (Spanish is the canonical source in spline_math.verse).
TranslateArchetypeName<public>(Lang:int, Text:string)<computes>:string =
    if (Lang <> 1):
        return Text
    Pairs:[]tuple(string, string) = array{
        ("CRESTA ALPINA", "ALPINE RIDGE"),
        ("SKI JUMPING ALPINO", "ALPINE SKI JUMPING"),
        ("TRIALS ALPINO 2.5D", "ALPINE TRIALS 2.5D"),
        ("TRIALS ALPINO 2.5D ★", "ALPINE TRIALS 2.5D ★"),
        ("GRAND PRIX ALPINO", "ALPINE GRAND PRIX"),
        ("DESCENSO GLACIAR", "GLACIER DESCENT"),
        ("PUERTO DE MONTAÑA", "MOUNTAIN PASS"),
        ("PUENTES DEL ABISMO", "SKY BRIDGES"),
        ("CAÑÓN DE WHOOPS", "WHOOPS CANYON"),
        ("BOSQUE ALPINO", "ALPINE FOREST")
    }
    for (Pair : Pairs, Pair(0) = Text):
        return Pair(1)
    Text

# English flavor tags for the 8 track archetypes shown in the Mode & Garage modal.
TranslateArchetypeTag<public>(Lang:int, Text:string)<computes>:string =
    if (Lang <> 1):
        return Text
    Pairs:[]tuple(string, string) = array{
        ("Trampolines gigantes · vuelos largos y aterrizaje", "Giant ramps · long flights and clean landings"),
        ("Cámara lateral 78° · escalones y obstáculos 2.5D", "78° side camera · 2.5D steps and obstacles"),
        ("Asfalto modular rápido · chicanes y puentes", "Fast modular asphalt · chicanes and bridges"),
        ("Bajada veloz en nieve · saltos step-down", "Fast snowy descent · chained step-down jumps"),
        ("Horquillas peraltadas · subida técnica en asfalto", "Banked hairpins · technical asphalt climb"),
        ("Puentes estrechos de madera sobre el abismo", "Narrow wooden bridges over the void"),
        ("Olas rítmicas (whoops) y encadenado de saltos", "Rhythm whoops and chained jumps"),
        ("Camino a ras de suelo entre los árboles del valle", "Ground-level path through the valley trees"),
        ("Clásico alpino equilibrado · saltos y curvas", "Balanced alpine classic · jumps and turns")
    }
    for (Pair : Pairs, Pair(0) = Text):
        return Pair(1)
    Text

# English names for the PBR track surfaces shown in the HUD and stage toasts.
TranslateSurfaceName<public>(Lang:int, Text:string)<computes>:string =
    if (Lang <> 1):
        return Text
    Pairs:[]tuple(string, string) = array{
        ("NIEVE DE TRAMPOLÍN", "SKI JUMP SNOW"),
        ("PISTA TRIALS 2.5D", "TRIALS 2.5D TRACK"),
        ("CARRETERA MODULAR", "MODULAR ROAD"),
        ("NIEVE COMPACTA", "PACKED SNOW"),
        ("ASFALTO ALPINO", "ALPINE ASPHALT"),
        ("GRAVA ALTA MONTAÑA", "HIGH ALPINE GRAVEL"),
        ("CAMINO DE BOSQUE", "FOREST PATH"),
        ("TIERRA ALPINA", "ALPINE DIRT")
    }
    for (Pair : Pairs, Pair(0) = Text):
        return Pair(1)
    Text

# English labels for Ski Jumping ramps shown in the live airborne distance meter.
TranslateSkiJumpLabel<public>(Lang:int, Text:string)<computes>:string =
    if (Lang <> 1):
        return Text
    Pairs:[]tuple(string, string) = array{
        ("TRAMPOLÍN DEL GLACIAR", "GLACIER RAMP"),
        ("GRAN TRAMPOLÍN OLÍMPICO", "OLYMPIC MEGA RAMP"),
        ("SALTO SKI JUMP", "SKI JUMP")
    }
    for (Pair : Pairs, Pair(0) = Text):
        return Pair(1)
    Text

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
        PackLabel:string,
        ArchetypeName:string,
        SurfaceName:string,
        ModeLabel:string,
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
        StageMetaText.SetText(HudTextMsg(Tr(L, "{ModeLabel}  ·  NV {DifficultyLevel}  ·  {PackLabel}", "{ModeLabel}  ·  LV {DifficultyLevel}  ·  {PackLabel}")))
        LocArch := TranslateArchetypeName(L, ArchetypeName)
        LocSurf := TranslateSurfaceName(L, SurfaceName)
        ArchetypeSubText.SetText(HudTextMsg("{LocArch}  ·  {LocSurf}"))

        if (HasStarted?):
            TimerText.SetText(HudTextMsg(FormatRaceTime(TotalSeconds)))
            if (IsFinished?):
                TimerText.SetTextColor(MakeColorFromSRGB(1.0, 0.86, 0.28))
            else:
                TimerText.SetTextColor(MakeColorFromSRGB(0.96, 0.99, 1.0))
        else:
            TimerText.SetText(HudTextMsg(Tr(L, "00:00.0  ·  LISTO", "00:00.0  ·  READY")))
            TimerText.SetTextColor(MakeColorFromSRGB(0.58, 0.90, 1.0))

        PenaltyInt := if (P := Floor[PenaltySeconds]) { P } else { 0 }
        GoldTarget := ParTimeSeconds * 1.12
        if (IsTrialsMode?):
            # Trials medals go by faults: 0 = Gold (Platinum in time), up to 2 = Silver, more = Bronze.
            if (FaultCount = 0 and TotalSeconds <= ParTimeSeconds):
                PenaltyText.SetText(HudTextMsg(Tr(L, "FALLOS: 0   ·   PLATINO <= {FormatRaceTime(ParTimeSeconds)}", "FAULTS: 0   ·   PLATINUM <= {FormatRaceTime(ParTimeSeconds)}")))
                PenaltyText.SetTextColor(MakeColorFromSRGB(0.42, 0.94, 0.68))
            else if (FaultCount = 0):
                PenaltyText.SetText(HudTextMsg(Tr(L, "FALLOS: 0   ·   ORO", "FAULTS: 0   ·   GOLD")))
                PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.30))
            else if (FaultCount <= 2):
                PenaltyText.SetText(HudTextMsg(Tr(L, "FALLOS: {FaultCount} (+{PenaltyInt}s)   ·   PLATA", "FAULTS: {FaultCount} (+{PenaltyInt}s)   ·   SILVER")))
                PenaltyText.SetTextColor(MakeColorFromSRGB(0.80, 0.88, 0.96))
            else:
                PenaltyText.SetText(HudTextMsg(Tr(L, "FALLOS: {FaultCount} (+{PenaltyInt}s)   ·   BRONCE", "FAULTS: {FaultCount} (+{PenaltyInt}s)   ·   BRONZE")))
                PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.45, 0.42))
        else if (FaultCount = 0):
            PenaltyText.SetText(HudTextMsg(Tr(L, "FALLOS: 0   ·   ORO <= {FormatRaceTime(GoldTarget)}", "FAULTS: 0   ·   GOLD <= {FormatRaceTime(GoldTarget)}")))
            PenaltyText.SetTextColor(MakeColorFromSRGB(0.42, 0.94, 0.68))
        else if (FaultCount = 1):
            PenaltyText.SetText(HudTextMsg(Tr(L, "FALLOS: 1 (+{PenaltyInt}s)   ·   AÚN ORO", "FAULTS: 1 (+{PenaltyInt}s)   ·   STILL GOLD")))
            PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.30))
        else:
            PenaltyText.SetText(HudTextMsg(Tr(L, "FALLOS: {FaultCount}   ·   PENALIZACIÓN: +{PenaltyInt}s", "FAULTS: {FaultCount}   ·   PENALTY: +{PenaltyInt}s")))
            PenaltyText.SetTextColor(MakeColorFromSRGB(1.0, 0.45, 0.42))

        ClampedFrac := if (ProgressFraction < 0.0) { 0.0 } else if (ProgressFraction > 1.0) { 1.0 } else { ProgressFraction }
        PctInt := if (Pct := Floor[ClampedFrac * 100.0]) { Pct } else { 0 }
        ProgressLabelText.SetText(HudTextMsg(Tr(L, "RUTA A LA CIMA  {PctInt}%   ·   ARCOS {ClearedCheckpoints}/{TotalCheckpoints}", "ROUTE TO THE SUMMIT  {PctInt}%   ·   GATES {ClearedCheckpoints}/{TotalCheckpoints}")))

        BarWidth := 6.0 + 344.0 * ClampedFrac
        ProgressFillBar.SetDesiredSize(vector2{X := BarWidth, Y := 11.0})
        if (IsFinished?):
            ProgressFillBar.SetColor(MakeColorFromSRGB(1.0, 0.84, 0.24))
        else if (IsTrialsMode?):
            ProgressFillBar.SetColor(MakeColorFromSRGB(1.0, 0.66, 0.16))
        else:
            ProgressFillBar.SetColor(MakeColorFromSRGB(0.18, 0.88, 1.0))

        if (TotalPlayers > 1):
            RankTitleText.SetText(HudTextMsg("POS  {RankPos} / {TotalPlayers}"))
        else:
            RankTitleText.SetText(HudTextMsg(Tr(L, "MODO SOLO", "SOLO MODE")))

        if (BestTimeSeconds > 0.0):
            RankSubText.SetText(HudTextMsg(Tr(L, "MEJOR: {FormatRaceTime(BestTimeSeconds)}", "BEST: {FormatRaceTime(BestTimeSeconds)}")))
        else:
            RankSubText.SetText(HudTextMsg(Tr(L, "MEJOR: --:--.-", "BEST: --:--.-")))

        if (IsTrialsMode?):
            TurboHintText.SetText(HudTextMsg(Tr(L,
                "TECLADO   [Q] TURBO  ·  [ESPACIO] SALTO  ·  [B] MENÚ\nMANDO   [B / ○] TURBO  ·  [A / ×] SALTO  ·  [↓] MENÚ",
                "KEYBOARD   [Q] TURBO  ·  [SPACE] JUMP  ·  [B] MENU\nGAMEPAD   [B / ○] TURBO  ·  [A / ×] JUMP  ·  [↓] MENU")))
        else:
            TurboHintText.SetText(HudTextMsg(Tr(L,
                "TECLADO   [Q] TURBO  ·  [CLIC DER] TRUCO EN EL AIRE  ·  [B] MENÚ\nMANDO   [B / ○] TURBO  ·  [LT / L2] TRUCO EN EL AIRE  ·  [↓] MENÚ",
                "KEYBOARD   [Q] TURBO  ·  [RIGHT CLICK] AIR TRICK  ·  [B] MENU\nGAMEPAD   [B / ○] TURBO  ·  [LT / L2] AIR TRICK  ·  [↓] MENU")))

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

        L := Lang
        ProfileLineText.SetText(HudTextMsg(Tr(L, "{RiderName}  ·  {BikeName}  ·  {Coins} MON", "{RiderName}  ·  {BikeName}  ·  {Coins} COINS")))
        if (IsMultiplayer? and IsCatchUpActive?):
            StuntLineText.SetText(HudTextMsg(Tr(L, "TRUCOS: {StageStuntScore} PTS  ·  REBUFO MULTI +35%", "TRICKS: {StageStuntScore} PTS  ·  MULTI DRAFT +35%")))
            StuntLineText.SetTextColor(MakeColorFromSRGB(0.42, 0.96, 1.0))
        else if (IsMultiplayer?):
            StuntLineText.SetText(HudTextMsg(Tr(L, "TRUCOS: {StageStuntScore} PTS  ·  EQUILIBRIO MULTI", "TRICKS: {StageStuntScore} PTS  ·  MULTI BALANCE")))
            StuntLineText.SetTextColor(MakeColorFromSRGB(0.76, 0.92, 1.0))
        else:
            StuntLineText.SetText(HudTextMsg(Tr(L, "ACROBACIAS: {StageStuntScore} PTS", "STUNTS: {StageStuntScore} PTS")))
            StuntLineText.SetTextColor(MakeColorFromSRGB(1.0, 0.86, 0.36))

        ClampedTurbo := if (TurboChargePct < 0.0) { 0.0 } else if (TurboChargePct > 100.0) { 100.0 } else { TurboChargePct }
        TurboInt := if (T := Floor[ClampedTurbo]) { T } else { 0 }
        FillW := 6.0 + 344.0 * (ClampedTurbo / 100.0)
        TurboFillBar.SetDesiredSize(vector2{X := FillW, Y := 12.0})

        if (IsTurboActive?):
            TurboLabelText.SetText(HudTextMsg(Tr(L, "¡TURBO NITRO ACTIVO!   {TurboInt}%", "TURBO NITRO ON!   {TurboInt}%")))
            TurboLabelText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.22))
            TurboFillBar.SetColor(MakeColorFromSRGB(1.0, 0.56, 0.12))
            TurboBorder.SetColor(MakeColorFromSRGB(1.0, 0.72, 0.16))
        else if (ClampedTurbo >= 25.0):
            TurboLabelText.SetText(HudTextMsg(Tr(L, "TURBO NITRO  {TurboInt}%   ·   LISTO", "TURBO NITRO  {TurboInt}%   ·   READY")))
            TurboLabelText.SetTextColor(MakeColorFromSRGB(0.46, 0.96, 1.0))
            TurboFillBar.SetColor(MakeColorFromSRGB(0.14, 0.88, 1.0))
            TurboBorder.SetColor(MakeColorFromSRGB(0.18, 0.78, 0.98))
        else:
            TurboLabelText.SetText(HudTextMsg(Tr(L, "TURBO NITRO  {TurboInt}%   ·   RECARGANDO", "TURBO NITRO  {TurboInt}%   ·   RECHARGING")))
            TurboLabelText.SetTextColor(MakeColorFromSRGB(0.68, 0.78, 0.90))
            TurboFillBar.SetColor(MakeColorFromSRGB(0.32, 0.52, 0.76))
            TurboBorder.SetColor(MakeColorFromSRGB(0.28, 0.44, 0.62))

    # Shows or hides the live airborne aerial stunt combo pill.
    UpdateTrickCombo<public>(IsVisible:logic, ComboCount:int, LastTrickName:string, PendingPoints:int):void =
        if (IsDisposed?):
            return
        if (IsVisible = false or HudMode = 0):
            TrickComboCard.SetVisibility(widget_visibility.Hidden)
            return

        TrickComboTitleText.SetText(HudTextMsg(Tr(Lang, "COMBO ACROBÁTICO x{ComboCount}   ·   +{PendingPoints} PTS", "STUNT COMBO x{ComboCount}   ·   +{PendingPoints} PTS")))
        TrickComboDetailText.SetText(HudTextMsg(Tr(Lang, "{LastTrickName}  ·  ¡Aterriza limpio para sumar y cargar Nitro!", "{LastTrickName}  ·  Land clean to bank it and charge Nitro!")))
        TrickComboCard.SetVisibility(widget_visibility.Visible)

    # Displays an animated unlock tutorial popup when the player unlocks an upgrade, trick, or Sport Bike.
    ShowUnlockTutorial<public>(Headline:string, ControlCue:string, Detail:string, DurationSec:float):void =
        if (IsDisposed?):
            return
        TutorialHeadlineText.SetText(HudTextMsg(Headline))
        TutorialControlText.SetText(HudTextMsg(ControlCue))
        TutorialSubText.SetText(HudTextMsg(Detail))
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
        LocHeadline := if (Lang = 1) { TranslateCalloutText(Headline) } else { Headline }
        LocDetail := if (Lang = 1) { TranslateCalloutText(Detail) } else { Detail }
        CoDriverTitleText.SetText(HudTextMsg(Tr(Lang, "COPILOTO: {LocHeadline}   ·   EN {SafeDist} m", "CO-DRIVER: {LocHeadline}   ·   IN {SafeDist} m")))
        CoDriverSubText.SetText(HudTextMsg(LocDetail))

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
        LocJump := TranslateSkiJumpLabel(Lang, JumpLabel)
        SkiJumpTitleText.SetText(HudTextMsg("SKI JUMPING  ·  {LocJump}"))
        SkiJumpMetricText.SetText(HudTextMsg(Tr(Lang, "VUELO: {FlightMeters} m   ·   AIRE: {WholeSec}.{RemTenths} s", "FLIGHT: {FlightMeters} m   ·   AIR: {WholeSec}.{RemTenths} s")))
        SkiJumpCard.SetVisibility(widget_visibility.Visible)

    # Shows a styled transient banner for checkpoint splits (1), penalties (2), gold stunts/jumps (3), or stage info (0).
    ShowToast<public>(Headline:string, Subline:string, StyleKind:int, DurationSec:float):void =
        if (IsDisposed?):
            return
        # Minimal keeps faults and notices, but not checkpoint splits or trick scores.
        if (HudMode = 0 and (StyleKind = 1 or StyleKind = 3)):
            return
        ToastMainText.SetText(HudTextMsg(Headline))
        ToastSubText.SetText(HudTextMsg(Subline))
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
        NextStageLabel:string,
        CountdownSec:int,
        CoinBreakdown:string,
        MultiplayerStandings:string
    ):void =
        if (IsDisposed?):
            return
        PenaltyInt := if (P := Floor[PenaltySec]) { P } else { 0 }
        L := Lang
        MedalStr := if (L = 1) { GetMedalNameEn(MedalTier) } else { GetMedalName(MedalTier) }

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

        LocArch := TranslateArchetypeName(L, ArchetypeName)
        VictoryHeadlineText.SetText(HudTextMsg(Tr(L, "¡CIMA ALCANZADA!  ·  NV {DifficultyLevel} ({LocArch})", "SUMMIT REACHED!  ·  LV {DifficultyLevel} ({LocArch})")))
        VictoryMedalText.SetText(HudTextMsg(Tr(L,
            "★ MEDALLA {MedalStr} ★   ·   FALLOS: {FaultCount}   ·   +{MedalBonusCoins} MON BONUS",
            "★ {MedalStr} MEDAL ★   ·   FAULTS: {FaultCount}   ·   +{MedalBonusCoins} BONUS COINS")))
        # Phase 5.5: time line + full coin breakdown (checkpoints, tricks, stage, medal) + wallet and next upgrade.
        TimeLine := if (BestJumpMeters > 0):
            Tr(L, "TIEMPO: {FormatRaceTime(FinishTimeSec)}  ·  SALTO MÁX: {BestJumpMeters} m", "TIME: {FormatRaceTime(FinishTimeSec)}  ·  BEST JUMP: {BestJumpMeters} m")
        else:
            Tr(L, "TIEMPO: {FormatRaceTime(FinishTimeSec)}  ·  PENALIZACIÓN: +{PenaltyInt}s", "TIME: {FormatRaceTime(FinishTimeSec)}  ·  PENALTY: +{PenaltyInt}s")
        VictoryStatsText.SetText(HudTextMsg("{TimeLine}\n{CoinBreakdown}"))
        VictoryRecordsText.SetText(HudTextMsg(Tr(L,
            "ACROBACIAS: {TotalStuntPts} PTS   ·   RÉCORD NV {DifficultyLevel}: #{TimeBoardRank} TIEMPO  /  #{StuntBoardRank} TRUCOS",
            "STUNTS: {TotalStuntPts} PTS   ·   LV {DifficultyLevel} RECORDS: #{TimeBoardRank} TIME  /  #{StuntBoardRank} TRICKS")))
        ApplyVictoryStandings(MultiplayerStandings)
        VictoryCountdownText.SetText(HudTextMsg(Tr(L,
            "Preparando {NextStageLabel} en {CountdownSec}s...  (Menú: [B] · mando [↓])",
            "Preparing {NextStageLabel} in {CountdownSec}s...  (Menu: [B] · gamepad [↓])")))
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
        MultiplayerStandings:string,
        NextStageLabel:string,
        CountdownSec:int
    ):void =
        if (IsDisposed?):
            return
        L := Lang
        LocArch := TranslateArchetypeName(L, ArchetypeName)
        VictoryBorder.SetColor(MakeColorFromSRGB(0.36, 0.76, 1.0))
        VictoryHeadlineText.SetTextColor(MakeColorFromSRGB(0.56, 0.90, 1.0))
        VictoryMedalText.SetTextColor(MakeColorFromSRGB(1.0, 0.84, 0.34))
        VictoryHeadlineText.SetText(HudTextMsg(Tr(L,
            "ETAPA FINALIZADA  ·  NV {DifficultyLevel} ({LocArch})",
            "STAGE COMPLETE  ·  LV {DifficultyLevel} ({LocArch})")))
        VictoryMedalText.SetText(HudTextMsg(Tr(L,
            "TIEMPO LÍMITE ALCANZADO   ·   PROGRESO: {ProgressPct}%   ·   FALLOS: {FaultCount}",
            "CUTOFF REACHED   ·   PROGRESS: {ProgressPct}%   ·   FAULTS: {FaultCount}")))
        VictoryStatsText.SetText(HudTextMsg(Tr(L,
            "ACROBACIAS EN ETAPA: {TotalStuntPts} PTS   ·   ¡PREPÁRATE PARA LA SIGUIENTE!",
            "STAGE STUNTS: {TotalStuntPts} PTS   ·   GET READY FOR THE NEXT STAGE!")))
        VictoryRecordsText.SetText(HudTextMsg(Tr(L,
            "Podio completo de la etapa en curso:",
            "Full standings for this stage:")))
        ApplyVictoryStandings(MultiplayerStandings)
        UpdateVictoryCountdown(NextStageLabel, CountdownSec)
        VictoryCard.SetVisibility(widget_visibility.Visible)

    # Final card of a cup: time, medal, points and faults of its nine stages, plus the totals.
    ShowCupSummary<public>(CupLabel:string, Results:[]cup_stage_result, CountdownSec:int):void =
        if (IsDisposed?):
            return
        L := Lang
        var StageRows:string = Tr(L, "ETAPA", "STAGE")
        var TimeRows:string = Tr(L, "TIEMPO", "TIME")
        var MedalRows:string = Tr(L, "MEDALLA", "MEDAL")
        var PointRows:string = Tr(L, "PUNTOS", "POINTS")
        var FaultRows:string = Tr(L, "FALLOS", "FAULTS")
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
            StageName := TranslateArchetypeName(L, Theme(1))
            var TimeCell:string = "-"
            var MedalCell:string = Tr(L, "SIN TERMINAR", "NOT FINISHED")
            var PointCell:string = "-"
            var FaultCell:string = "-"
            for (Res : Results, Res.Level = Lv):
                set TimeCell = FormatRaceTime(Res.TimeSec)
                set MedalCell = GetMedalNameLoc(L, Res.MedalTier)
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
            set StageRows = "{StageRows}\n{Lv}. {StageName}"
            set TimeRows = "{TimeRows}\n{TimeCell}"
            set MedalRows = "{MedalRows}\n{MedalCell}"
            set PointRows = "{PointRows}\n{PointCell}"
            set FaultRows = "{FaultRows}\n{FaultCell}"
        DoneCount := Results.Length

        VictoryBorder.SetColor(MakeColorFromSRGB(1.0, 0.84, 0.18))
        VictoryHeadlineText.SetTextColor(MakeColorFromSRGB(1.0, 0.88, 0.30))
        VictoryMedalText.SetTextColor(MakeColorFromSRGB(0.54, 0.98, 1.0))
        if (DoneCount >= ArchetypeCount):
            VictoryHeadlineText.SetText(HudTextMsg(Tr(L, "¡{CupLabel} COMPLETADA!", "{CupLabel} COMPLETE!")))
        else:
            VictoryHeadlineText.SetText(HudTextMsg(Tr(L, "FIN DE {CupLabel}  ·  {DoneCount} DE {ArchetypeCount} ETAPAS", "END OF {CupLabel}  ·  {DoneCount} OF {ArchetypeCount} STAGES")))
        VictoryMedalText.SetText(HudTextMsg(Tr(L,
            "TIEMPO TOTAL: {FormatRaceTime(TotalTime)}   ·   {TotalPoints} PUNTOS",
            "TOTAL TIME: {FormatRaceTime(TotalTime)}   ·   {TotalPoints} POINTS")))
        VictoryStatsText.SetText(HudTextMsg(Tr(L,
            "Platino: {Platinums}  ·  Oro: {Golds}  ·  Plata: {Silvers}  ·  Bronce: {Bronzes}",
            "Platinum: {Platinums}  ·  Gold: {Golds}  ·  Silver: {Silvers}  ·  Bronze: {Bronzes}")))
        VictoryRecordsText.SetText(HudTextMsg(Tr(L,
            "FALLOS: {TotalFaults}   ·   PREMIOS DE ETAPA: +{TotalCoins} MONEDAS",
            "FAULTS: {TotalFaults}   ·   STAGE REWARDS: +{TotalCoins} COINS")))
        ApplyVictoryStandings("")
        CupStageCol.SetText(HudTextMsg(StageRows))
        CupTimeCol.SetText(HudTextMsg(TimeRows))
        CupMedalCol.SetText(HudTextMsg(MedalRows))
        CupPointsCol.SetText(HudTextMsg(PointRows))
        CupFaultsCol.SetText(HudTextMsg(FaultRows))
        CupTable.SetVisibility(widget_visibility.Visible)
        VictoryBorder.SetDesiredSize(vector2{X := 860.0, Y := 640.0})
        VictoryBg.SetDesiredSize(vector2{X := 852.0, Y := 632.0})
        UpdateCupSummaryCountdown(CountdownSec)
        VictoryCard.SetVisibility(widget_visibility.Visible)
        set VictoryAnimToken += 1
        CurrentToken := VictoryAnimToken
        spawn { AnimateTrophyPop(CurrentToken) }

    UpdateCupSummaryCountdown<public>(CountdownSec:int):void =
        if (IsDisposed?):
            return
        VictoryCountdownText.SetText(HudTextMsg(Tr(Lang,
            "Elige otra copa o repite esta: menú en {CountdownSec}s",
            "Pick another cup or play this one again: menu in {CountdownSec}s")))

    ApplyVictoryStandings<private>(StandingsText:string):void =
        CupTable.SetVisibility(widget_visibility.Collapsed)
        if (StandingsText = ""):
            VictoryStandingsText.SetText(HudTextMsg(""))
            VictoryStandingsText.SetVisibility(widget_visibility.Collapsed)
            VictoryBorder.SetDesiredSize(vector2{X := 700.0, Y := 356.0})
            VictoryBg.SetDesiredSize(vector2{X := 692.0, Y := 348.0})
        else:
            VictoryStandingsText.SetText(HudTextMsg(StandingsText))
            VictoryStandingsText.SetVisibility(widget_visibility.Visible)
            VictoryBorder.SetDesiredSize(vector2{X := 790.0, Y := 496.0})
            VictoryBg.SetDesiredSize(vector2{X := 782.0, Y := 488.0})

    # Updates the multiplayer stage podium rows live while riders finish.
    UpdateVictoryStandings<public>(StandingsText:string):void =
        if (IsDisposed?):
            return
        ApplyVictoryStandings(StandingsText)

    # Shows waiting-for-rivals status before the final multiplayer podium countdown begins.
    UpdateVictoryWaitingRivals<public>(WaitRemainingSec:int):void =
        if (IsDisposed?):
            return
        VictoryCountdownText.SetText(HudTextMsg(Tr(Lang,
            "Esperando a otros pilotos ({WaitRemainingSec}s)...  (Menú: [B] · mando [↓])",
            "Waiting for other riders ({WaitRemainingSec}s)...  (Menu: [B] · gamepad [↓])")))

    # Updates only the countdown text during the victory summary transition.
    UpdateVictoryCountdown<public>(NextStageLabel:string, CountdownSec:int):void =
        if (IsDisposed?):
            return
        if (CountdownSec > 0):
            VictoryCountdownText.SetText(HudTextMsg(Tr(Lang,
                "A continuación, {NextStageLabel} en {CountdownSec}s...  (Menú: [B] · mando [↓])",
                "Next up, {NextStageLabel} in {CountdownSec}s...  (Menu: [B] · gamepad [↓])")))
        else:
            VictoryCountdownText.SetText(HudTextMsg(Tr(Lang, "¡Construyendo {NextStageLabel}...!", "Building {NextStageLabel}...!")))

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
            DefaultText := HudTextMsg("ARCADE MIX  ·  NV 1"),
            DefaultTextColor := MakeColorFromSRGB(0.54, 0.86, 1.0),
            DefaultTextSize := 14.0,
            DefaultJustification := text_justification.Left
        }
        ArchetypeSubText := text_block{
            DefaultText := HudTextMsg("CRESTA ALPINA  ·  TIERRA ALPINA"),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.84, 0.36),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }
        TimerText := text_block{
            DefaultText := HudTextMsg("00:00.0  ·  LISTO"),
            DefaultTextColor := MakeColorFromSRGB(0.96, 0.99, 1.0),
            DefaultTextSize := 28.0,
            DefaultJustification := text_justification.Left,
            DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.8
        }
        PenaltyText := text_block{
            DefaultText := HudTextMsg("FALLOS: 0   ·   RITMO PLATINO"),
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
            DefaultText := HudTextMsg("MODO SOLO"),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.86, 0.30),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Left,
            DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.75
        }
        RankSubText := text_block{
            DefaultText := HudTextMsg("MEJOR: --:--.-"),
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
            DefaultText := HudTextMsg("CYRUS  ·  DIRT BIKE  ·  180 MON"),
            DefaultTextColor := MakeColorFromSRGB(0.90, 0.96, 1.0),
            DefaultTextSize := 13.0,
            DefaultJustification := text_justification.Left
        }
        StuntLineText := text_block{
            DefaultText := HudTextMsg("ACROBACIAS: 0 PTS"),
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
            DefaultText := HudTextMsg("RUTA A LA CIMA  0%   ·   ARCOS 0/4"),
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
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.90, 0.56),
            DefaultTextSize := 16.0,
            DefaultJustification := text_justification.Left,
            DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.8
        }
        CoDriverSubText := text_block{
            DefaultText := HudTextMsg(""),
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
            DefaultText := HudTextMsg("SKI JUMPING"),
            DefaultTextColor := MakeColorFromSRGB(0.58, 0.96, 1.0),
            DefaultTextSize := 14.0,
            DefaultJustification := text_justification.Center
        }
        SkiJumpMetricText := text_block{
            DefaultText := HudTextMsg("VUELO: 0 m   ·   AIRE: 0.0 s"),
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
            DefaultText := HudTextMsg("TURBO NITRO  100%   ·   LISTO"),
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
            DefaultText := HudTextMsg(""),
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
            DefaultText := HudTextMsg("COMBO ACROBÁTICO x1"),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.24),
            DefaultTextSize := 20.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        TrickComboDetailText := text_block{
            DefaultText := HudTextMsg(""),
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
            DefaultText := HudTextMsg("¡MEJORA DESBLOQUEADA!"),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.90, 0.34),
            DefaultTextSize := 20.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        TutorialControlText := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.42, 0.96, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Center
        }
        TutorialSubText := text_block{
            DefaultText := HudTextMsg(""),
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
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.98, 1.0),
            DefaultTextSize := 21.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        ToastSubText := text_block{
            DefaultText := HudTextMsg(""),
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
            DefaultText := HudTextMsg("¡CIMA ALCANZADA!"),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.30),
            DefaultTextSize := 24.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        VictoryMedalText := text_block{
            DefaultText := HudTextMsg("★ MEDALLA ORO ★"),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.90, 0.34),
            DefaultTextSize := 20.0,
            DefaultJustification := text_justification.Center,
            DefaultShadowOffset := option{vector2{X := 1.5, Y := 1.5}},
            DefaultShadowColor := MakeColorFromSRGB(0.0, 0.0, 0.0),
            DefaultShadowOpacity := 0.85
        }
        VictoryStatsText := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.97, 1.0),
            DefaultTextSize := 15.5,
            DefaultJustification := text_justification.Center
        }
        VictoryRecordsText := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.42),
            DefaultTextSize := 14.5,
            DefaultJustification := text_justification.Center
        }
        VictoryStandingsText := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.84, 0.96, 1.0),
            DefaultTextSize := 14.5,
            DefaultJustification := text_justification.Center
        }
        VictoryStandingsText.SetVisibility(widget_visibility.Collapsed)
        CupStageCol := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.97, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Left
        }
        CupTimeCol := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.46, 0.92, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Center
        }
        CupMedalCol := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(1.0, 0.88, 0.42),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Center
        }
        CupPointsCol := text_block{
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.92, 0.97, 1.0),
            DefaultTextSize := 15.0,
            DefaultJustification := text_justification.Right
        }
        CupFaultsCol := text_block{
            DefaultText := HudTextMsg(""),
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
            DefaultText := HudTextMsg(""),
            DefaultTextColor := MakeColorFromSRGB(0.46, 0.92, 1.0),
            DefaultTextSize := 14.0,
            DefaultJustification := text_justification.Center
        }
        VictoryBg := color_block{
            DefaultColor := MakeColorFromSRGB(0.04, 0.07, 0.14),
            DefaultOpacity := 0.95,
            DefaultDesiredSize := vector2{X := 692.0, Y := 348.0}
        }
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
                stack_box_slot{Widget := ProfileCard, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 6.0}}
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
