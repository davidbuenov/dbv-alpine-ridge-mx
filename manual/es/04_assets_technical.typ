// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 4: Referencia Técnica
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(4, "Referencia Técnica: Módulos Verse, Dispositivos y Assets", estado: "Completado", modulos: ("Verse", "Scene Graph", "PBR", "Dispositivos", "Lore"))

#objetivo[
  Servir de referencia técnica de la *v0.4.0*: los diez módulos Verse, los datos guardados, los dispositivos Creative de `MotocrossAlpino`, las lecciones aprendidas con UEFN 44.10, los materiales y los assets.
]

== Módulos Verse (`/UEFNBootcampVerseProject/AlpineMX/`)

Los diez módulos compilan sin errores y cuelgan de la entidad `AlpineTrackGenerator`, en `(0, 0, 0)`:

#tabla(
  (auto, 1fr),
  [*Módulo*], [*Qué hace*],
  [`spline_math.verse`], [Matemática de las pistas: 9 arquetipos y sus trazados, tramos nuevos, perfiles de Trials, Ski Jumping, Grand Prix y Bosque, tiempo de referencia (Par), dificultad y anchura por copa, zonas seguras y avisos del copiloto.],
  [`track_generator_component.verse`], [Construye y borra la pista: losas alineadas, troncos, looping, obstáculos móviles, superficies, arcos, bifurcaciones y `SM_Gorila_Kaiju` en la meta.],
  [`race_manager_component.verse`], [Dirige la partida: cuenta atrás, checkpoints, caídas, turbo, trucos, Ski Jumping, copas y su resumen, cambio de moto, audio, efectos y multijugador.],
  [`progression_state.verse`], [Datos guardados y reglas: monedas, mejoras, medallas, copas, récords por copa y modo, música, volumen, HUD, pilotos y trucos.],
  [`race_hud.verse`], [HUD de carrera con sus tres modos, avisos, tarjeta de victoria, resumen de copa y traducción de los textos.],
  [`garage_ui.verse`], [Menú en carrera con cinco pestañas: modo, copas, garaje, pilotos y récords.],
  [`front_end_ui.verse`], [Portada, galerías de modos, copas y música, bienvenida, ayuda y créditos. Contiene `GameVersion`.],
  [`championship.verse`], [Puntos del campeonato multijugador, orden de la general y tarjeta de votación.],
  [`standings_ui.verse`], [Tablas de resultados: general, podio de etapa y torre de posiciones.],
  [`loc_text.verse`], [Todos los textos traducibles del juego.],
)

== Datos Guardados

UEFN admite *6 variables persistentes por isla* y el juego usa las seis:

#tabla(
  (1.6fr, 2.6fr),
  [*Variable*], [*Contenido*],
  [`AlpinePlayerProfiles`], [Monedas, mejoras, moto, piloto y progreso.],
  [`AlpineTrackPackPrefs`], [Copa elegida.],
  [`AlpineAudioPrefs`], [Música y efectos encendidos o apagados.],
  [`AlpineHudPrefs`], [Modo de HUD y volumen de música y efectos.],
  [`AlpineMusicPrefs`], [Canción elegida y canciones desbloqueadas.],
  [`AlpineLanguagePrefs`], [Idioma elegido en versiones anteriores. Desde la v0.4.0 el idioma lo pone Fortnite, pero la variable se conserva por compatibilidad.],
)

#atencion[
  Los datos publicados solo admiten cambios compatibles. No cambies `alpine_player_profile` de forma incompatible: los jugadores de la v0.2.0 perderían su progreso. Cualquier preferencia nueva va dentro de una clase que ya exista.
]

== Dispositivos Creative (`MotocrossAlpino`)

#tabla(
  (1.7fr, 2.8fr),
  [*Dispositivos*], [*Para qué sirven*],
  [Audio], [8 canciones, radio y 5 efectos (estos dos con un dispositivo por volumen), más 2 `audio_mixer_device` para la música.],
  [5 `vfx_spawner_device` y 3 auras], [Fuegos, confeti, chispas, polvo y nieve; auras de Nitro, nieve y truco.],
  [`Alpine_VehicleBooster` y `Alpine_SportJumpBooster`], [Placas de impulso que se mueven bajo la moto para el turbo y el salto.],
  [`input_trigger_device`], [Turbo, trucos, menú y HUD. Otros bloquean el inventario y el marcador nativos.],
  [Generadores de `Dirt Bike` y `Sport Bike`], [Motos de la plataforma de salida.],
  [6 `character_device` y 6 `disguise_device`], [Pilotos de la salida y cambio real de personaje.],
  [`Alpine_TrialsCamSequence`], [Cámara lateral de Trials 2.5D.],
  [`Alpine_MapController` y 5 indicadores], [Minimapa, checkpoints y meta.],
  [`Alpine_HUDController` y `Alpine_RaceManager`], [Ocultan el HUD nativo de Fortnite.],
  [`GrandPrixPool` (26 `creative_prop`)], [Bloques de asfalto de `GRAND PRIX ALPINO`, ocultos en los demás modos.],
)

== Lecciones de UEFN 44.10

#tabla(
  (1.7fr, 3fr),
  [*Tema*], [*Regla comprobada*],
  [Coordenadas], [LUF (`/Verse.org/SpatialMath`) para la lógica 3D; `/UnrealEngine.com/Temporary/SpatialMath` solo para la interfaz.],
  [Velocidad de la moto], [Una moto conducida ignora `movement_modulator_device`. El turbo funciona con una placa de impulso.],
  [Volumen], [Verse no cambia el volumen de un dispositivo de audio. Un `audio_mixer_device` lo baja por jugador, pero no llega al sonido de la radio de Fortnite.],
  [Sonidos por jugador], [`Can Be Heard By = Instigator Only` y sin espacialización.],
  [Looping], [`MakeShortestRotationBetween`; nunca `ArcCos` sin signo.],
  [Cambio de moto], [Bajar al piloto de la moto antigua antes de sentarlo en la nueva, un momento después.],
  [Props controlados por Verse], [`bIsSpatiallyLoaded = false`.],
  [Texturas], [Tamaño potencia de dos. Los pósteres usan `StretchToPowerOfTwo`.],
  [Guardado], [Una sola vez al terminar cada tarea.],
)

== Materiales (`AlpineMX/Materials/`)

#tabla(
  (2fr, 2.4fr),
  [*Material*], [*Uso*],
  [`MI_Alpine_Dirt`, `SnowTrack`, `Asphalt`, `Gravel`], [Superficies de pista, instancias de `M_Alpine_Base`.],
  [`M_Alpine_WoodPlanks`], [Puentes, salida de la aldea y troncos.],
  [`MI_Alpine_Support`, `Ramp`, `SnowValley`], [Pilares, rampas y nieve del valle.],
  [`MI_Alpine_Origin`, `Finish`, `CheckpointCleared`], [Luces de los arcos: azul pendiente y esmeralda superado.],
  [`M_Alpine_ArchBanner` y sus `MI_Arch_*`], [Carteles de salida, checkpoints y meta.],
  [`MI_Arch_TrussMetal`], [Estructura de los arcos y viga de Trials.],
)

== Niveles y Assets

#tabla(
  (1.4fr, 3fr),
  [*Asset*], [*Notas*],
  [`MotocrossAlpino`], [Único nivel del juego.],
  [`MyBox`], [Cubo de 1 m con colisión, base de losas, troncos, pilares y arcos.],
  [`SM_Gorila_Kaiju`], [Gorila de la meta, generado con Tripo y reducido a 29.715 triángulos.],
  [Bosque PCG], [Unos 3900 pinos nevados de varios tamaños.],
  [Aldea, túnel y props], [Assets de Fortnite: cabañas, `Ice House Hut B`, neumáticos, farolas, banderas y cascada.],
  [`T_Mode_*` y `T_Cup_*`], [Pósteres de los modos y las copas.],
  [`SW_Music_*`], [Ocho canciones originales generadas con Gemini.],
  [`T_WinnerTrophy`], [Trofeo de la tarjeta de victoria.],
)

== Compilar este Manual

El manual existe en español e inglés, con edición de jugador y de desarrollo. Los cuatro PDF se generan en `dist/`:

```powershell
.\build.ps1 -Lang es
.\build.ps1 -Lang en
```
