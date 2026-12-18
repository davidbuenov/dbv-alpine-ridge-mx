// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 3: HUD, Audio/VFX y Niveles
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(3, "Ciclo de Etapa, HUD, Audio/VFX y Escalado de 8 Niveles", estado: "Completado", modulos: ("HUD", "Minimapa Nativo", "Audio/VFX", "Dificultad", "Medallas"))

#objetivo[
  Especificar el ciclo completo de etapa de ~90 segundos, la distribución del HUD y el minimapa alpino nativo, la suite de 14 dispositivos de Audio y VFX de la Fase 4.1, y la curva exacta de dificultad procedural a lo largo de los 8 arquetipos.
]

== Ciclo de Etapa Implementado (`Modo -> Aldea -> Checkpoints -> Cima -> Nv+1`)

Orquestado por `race_manager_component.verse` y `track_generator_component.verse`:
+ *Entrada y Selector de Modo*: Al entrar, `Alpine_RadioMusic` arranca la banda sonora global `ELEC ALTITUDE` y `OpenStartModeSelectorDelayed` muestra el selector compacto (`MODO`) para elegir *Arcade Mix* (`Nv 1..8`) o fijar uno de los 8 arquetipos (por ejemplo `TRIALS ALPINO 2.5D ★`).
+ *Generación Determinista*: Con `(Seed, DifficultyLevel, LockMode, Archetype)`, `GenerateAlpineTrack` construye la etapa, coloca los Arcos Metálicos Unificados (`SALIDA`, `CP 01–04`, `META`), recoloca las 5 balizas `Device_MapIndicator_V2`, estaciona los fuegos artificiales y confeti sobre `META`, activa `Alpine_VFX_AmbientSnow` en etapas nevadas, aplica la cámara lateral a 78° en `AlpineTrials` y genera a `SM_Gorila_Kaiju` junto a la recta final.
+ *Plataforma de Salida y Lanzamiento*: El piloto sube a la `Dirt Bike` o `Sport Bike`, puede elegir cualquiera de los 6 pilotos (cambiando su personaje en vivo con `disguise_device`) y cruza `Forward >= 1080` bajo `SALIDA` (sonando el timbre de inicio y arrancando el crono).
+ *Carrera Alpina (~80–95 segundos)*: Atraviesa la Aldea Alpina y el túnel `Ice House Hut B`, supera los retos del arquetipo (trampolines Ski Jumping, looping 360°, troncos, chicanes Grand Prix, bifurcaciones Nv 3+), encadena acrobacias (#kbd("Click Der") / #kbd("L2")), activa Turbo Nitro (#kbd("Q") / #kbd("B / ○")) y supera `CP 01–04` (`+40+5×Nv` Monedas, `+28%` Nitro, LEDs azul-esmeralda, chispas VFX y timbre SFX).
+ *Recuperación Antibucle*: Caer por debajo de `FallThresholdUp = 850 cm` (o el suelo dinámico `ActiveCpPose.Up - 560 cm` en `AlpineTrials`) dispara `Alpine_SFX_Fault`, limpia auras activas, cancela combos no aterrizados, suma `+1 FALLO` y recoloca la moto en la zona recta plana de ~22 m del último checkpoint (`+55 cm`, estabilización de 3–4 ticks, respaldo antibucle `< 3 s`).
+ *Victoria en la Cima, Medallas y Escalado*: Cruzar `META` dispara `Alpine_SFX_Victory`, `Alpine_VFX_FinishFireworks` (`FireworksLarge`), `Alpine_VFX_FinishConfetti` y destello dorado; evalúa la Medalla (*Bronce / Plata / Oro / Platino*); guarda monedas y *Doble Clasificación*; desbloquea gratis la `Sport Bike` al superar Nv 2; muestra la tarjeta `T_WinnerTrophy` (~6 s) y avanza a `DifficultyLevel + 1` (`Seed + 17`).

== HUD Limpio de Motocross y Minimapa Alpino Nativo

- *Minimapa Alpino Nativo (`Esquina Superior Derecha` libre)*: `Alpine_MapController` en `(54000, 0, -500)` (`Size = 240`, `Height = 35`, malla de captura oculta en juego) encuadra el valle alpino con 5 balizas dinámicas `Device_MapIndicator_V2` (`CP 01–04` + `META` dorada).
- *Aislamiento de HUD Battle Royale y Carrera Nativa*: `IslandSettings0`, `Alpine_HUDController` y `Alpine_RaceManager` silenciado (`Device_RaceManager_V2`) eliminan cualquier interfaz de construcción, inventario o vueltas heredadas; al abrir el menú de Modo/Garaje (`[B]`) se oculta temporalmente el HUD (`SetHudVisible(false)`) para evitar solapes visuales.
- *Telemetría en Vivo (`race_hud.verse`)*:
  + *Arriba-Izquierda*: Insignia de modo (`ARCADE MIX` / `MODO ARQUETIPO`), nivel, semilla, arquetipo y suelo, crono (`MM:SS.d`), `FALLOS: X · ORO <= MM:SS.d`, posición (`POS X/N` o `MODO SOLO`) y mejor marca personal.
  + *Medio-Izquierda*: Piloto activo, moto, monedas, puntos acrobáticos, aviso `[B] MODO / GARAJE` e indicador `REBUFO MULTI +35%` en Multijugador.
  + *Arriba-Centro*: Barra `RUTA A LA CIMA % · ARCOS X/4`, avisos *Co-Driver* (`GRAN SALTO`, `SKI JUMP`, `OBSTÁCULO TRIALS`, `LOOP 360°`, `STEP-UP`, `WHOOPS`, `PUENTE ESTRECHO`, `HORQUILLA`, `BIFURCACIÓN`, `SALTO FINAL`), medidor de vuelo *Ski Jumping* y avisos transitorios de *Combo* y *Tutoriales*.
  + *Abajo-Centro*: Barra recargable de *Turbo Nitro* (`LISTO` cian / `ACTIVO` ámbar / `RECARGANDO` gris) y recordatorio compacto de controles.

#figura("hud_radar_codriver.svg", [Diseño del HUD Alpino en `race_hud.verse`: telemetría superior izquierda con Fallos y objetivo Oro, barra central con Co-Driver + combo + tutorial animado, medidor inferior de Turbo Nitro, esquina superior derecha despejada para el minimapa nativo y ocultación automática al abrir el menú compacto.])

== Suite de Audio y Partículas VFX de Fase 4.1 (`Gameplay/Phase4`)

Los 14 dispositivos audiovisuales están agrupados en la carpeta `Gameplay/Phase4` del Outliner y conectados a `race_manager_component.verse` para una respuesta nítida y sin caída de volumen a lo largo de todo el kilómetro de montaña:

#tabla(
  (1.55fr, 1.3fr, 2.55fr),
  [*Dispositivo*], [*Tipo / Preset*], [*Disparador Jugable y Configuración*],
  [`Alpine_RadioMusic`], [`radio_device` · `ELEC ALTITUDE`], [Música alpina electrónica en bucle global (`LimitAudioDistance = False`, `Volume = 0.45`, `FadeInDuration = 1.5 s`), iniciada al arrancar la simulación.],
  [`Alpine_SFX_Checkpoint`], [`audio_player_device` · `SUCCESS 1`], [Timbre por jugador no espacializado (`Instigator Only`, sin atenuación) al cruzar `SALIDA` y los Checkpoints `01–04`.],
  [`Alpine_SFX_Nitro`], [`audio_player_device` · `TRANSITION 2`], [Efecto de impulso con tono elevado (`1.15x`) al activar el Turbo Nitro y al entrar en el Looping Vertical 360° de `AlpineTrials`.],
  [`Alpine_SFX_TrickLanding`], [`audio_player_device` · `REWARD 1`], [Timbre arcade de recompensa al aterrizar Combos Aéreos, saltos de Ski Jumping y comprar mejoras en el Garaje.],
  [`Alpine_SFX_Fault`], [`audio_player_device` · `FAILURE 1`], [Señal sonora clara al caer fuera de pista o reiniciar un checkpoint con fallo.],
  [`Alpine_SFX_Victory`], [`audio_player_device` · `REWARD 2`], [Fanfarria triunfal (`Volume = 1.2`) al cruzar el arco metálico `META`.],
  [`Alpine_VFX_FinishFireworks` y `FinishConfetti`], [2× `vfx_spawner_device`], [`FireworksLarge` (+ SFX de fuegos) y `Confetti` (`5.0 s`), estacionados sobre cada arco `META` y activados con `Restart()` al llegar.],
  [`Alpine_VFX_CheckpointBurst` y `LandingBurst`], [2× `vfx_spawner_device`], [`Sparkles` (`2.0 s`) teletransportado a cada arco superado (`+190 cm Up`); `Burst` -> `Dust Poof` (+ `Impact_Soft`) teletransportado al punto exacto de aterrizaje.],
  [`Alpine_VFX_AmbientSnow`], [`vfx_spawner_device` · `Snow`], [Nevada continua + viento `Alpine` activada en pistas nevadas (`SnowTrack`, `GlacierDescent`, `SkiJumping`) y recentrada delante del piloto cada `2.6 s`.],
  [`Alpine_VFX_NitroAura`, `SnowAura`, `TrickFlash`], [3× `visual_effect_powerup_device`], [Auras ocultas aplicadas al piloto (`WhoCanSeeThisPowerup = None`): `Spark Aura` naranja-dorada (`3.0 s`) en Nitro/Loop; `Glow` cian helado (`2.5 s`) cada `2.2 s` sobre `SnowTrack`; destello dorado `Level Up` (`1.5 s`) en Checkpoints, Aterrizajes, Mejoras y Meta.],
)

== Curva de Dificultad Procedural (`Nivel 1 -> 8+`)

`GenerateAlpineTrack` calcula `LevelFactor = Clamp((SafeLevel - 1) * 0.22, 0.0, 1.0)` rotando por los *8 arquetipos* (`Mod[SafeLevel - 1, 8]`):
- *Anchura de Pista*: `9.0 m` (`Nv 1`) -> `6.9 m` (`Nv 6+`); *Puentes de Precisión*: `5.0 m -> 3.2 m`; *Obstáculos Trials*: troncos `135 cm` y viga I `155 cm`.
- *Amplitud y Peralte*: `1300 -> 3200 cm` de giro lateral; `0.09 -> 0.23 rad` de peralte; *Salto*: `260 -> 490 cm`.

#tabla(
  (0.65fr, 1.45fr, 1.45fr, 1.85fr),
  [*Nivel*], [*Arquetipo y Superficie*], [*Reto Principal de la Pista*], [*Hitos de Progresión y Competición*],
  [*Nv 1*], [`CRESTA ALPINA` (`Dirt`)], [Cresta ancha `9.0 m`, gran salto, horquilla, puente S y whoops.], [Introduce la aldea, túnel `Ice House Hut B`, Medallas, Nitro y trucos base.],
  [*Nv 2*], [`SKI JUMPING ALPINO` (`SnowTrack`)], [Torres gemelas (`Z ~ 3700–3900`), rampas y colinas de 125 m + nieve.], [Puntuación de vuelo y aterrizaje; *completar Nv 2 desbloquea `Sport Bike` gratis.*],
  [*Nv 3*], [`TRIALS ALPINO 2.5D ★` (Troncos/Acero)], [*Cámara lateral 78°*, 3 troncos de pino, *looping 360°* con turbo, escalinata y viga I.], [Prueba estrella 2.5D; `0` fallos y salida limpia del loop para *Medalla Platino*.],
  [*Nv 4*], [`GRAND PRIX ALPINO` (Asfalto Modular)], [23 bloques `Racetrack Gallery E`: chicanes S, puentes metálicos, rampas.], [Escenario ideal para `Sport Bike` + *Overtaker* (`+6%` asfalto) a máxima velocidad.],
  [*Nv 5*], [`DESCENSO GLACIAR` (`SnowTrack`)], [Descenso rápido en nieve, step-downs, whoops, nevada y *Bifurcación Nv 3+*.], [Atajo ámbar elevado que premia trazada limpia y mejoras de *Turbo* / *Control*.],
  [*Nv 6*], [`PUERTO DE MONTAÑA` (`Asphalt`)], [Horquillas peraltadas de puerto, subidas step-up, puente S y bifurcación.], [Exige paso por curva técnico y combos aéreos (`SUPERMAN` / `BACKFLIP`).],
  [*Nv 7*], [`PUENTES DEL ABISMO` (`Gravel` + Cedro)], [Puentes S estrechos de `3.2 m` en madera `M_Alpine_WoodPlanks` sobre el valle.], [Máxima precisión; mejora *Control* y piloto *Control* minimizan penalizaciones.],
  [*Nv 8+*], [`CAÑÓN DE WHOOPS` -> Ciclo Completo (`Nv 9+`)], [Cañón de olas consecutivas + `LevelFactor = 1.0` en todos los arquetipos.], [Maestría final buscando *Medallas Platino* y récords `#1` en Doble Clasificación.],
)

#evidencia[
  *Criterios de verificación de Fases 3.5 y 4 (completados):*
  + `SolarisEditor.VerseSourceEditorSubsystem.BuildAll` devuelve `[]` (0 errores) en los 6 módulos Verse.
  + Los 8 arquetipos (incluido `TRIALS ALPINO 2.5D` con cámara lateral 78°, troncos longitudinales, looping vertical 360° con impulso y viga I de acero) funcionan con fluidez tanto en *Arcade Mix* como en *Modo Arquetipo*.
  + El sistema global de `FALLOS` y Medallas, la UI compacta de Modo/Garaje, el cambio real de personaje con 6 `disguise_device`, la Doble Clasificación y los 14 dispositivos de Audio/VFX de Fase 4.1 están configurados, enlazados y guardados en `MotocrossAlpino`.
]
