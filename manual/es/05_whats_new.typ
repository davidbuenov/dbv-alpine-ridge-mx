// =============================================================================
// DBV Alpine Ridge MX — Guía Oficial del Juego (ES) · Capítulo 5: Novedades de la v0.2.0
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
// Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
// =============================================================================
#import "../styles.typ": *

#tema(5, "Novedades de la versión v0.2.0 del juego", estado: "Completado", modulos: ("v0.2.0", "Copas y Galerías", "Alpine Dark Glass", "Banda Sonora", "Controles y Cámara"))

#objetivo[
  Resumir todas las mejoras jugables, visuales, sonoras y de interfaz incorporadas en la versión *v0.2.0* de *DBV Alpine Ridge MX* tras la base v0.1.0 (15 de diciembre de 2026). El historial detallado por cambio está en `CHANGELOG.md`, en la raíz del proyecto; cada hito completado se guarda en Lore como punto de restauración.
]

== Portada, Copas, Galerías Ilustradas, Banda Sonora y Versión Visible

- *Número de versión visible (`v0.2.0`)* — la constante única `GameVersion` en `front_end_ui.verse` muestra la versión activa en la esquina inferior izquierda de la pantalla de título, en la cabecera del panel de *CRÉDITOS* y en la portada y cabecera de todas las páginas de este manual.
- *Galería ilustrada de Modos de juego (9 tarjetas)* — «MODOS DE JUEGO» abre un carrusel de pósteres 16:9 estilizados (`T_Mode_ArcadeMix` .. `T_Mode_WhoopsCanyon`) a pantalla ancha (`640 × 310 px`) con descripción en dos líneas, etiquetas de moto y dificultad, flechas `< >`, indicadores de punto y acceso directo «▶ JUGAR ESTE MODO».
- *4 Copas curadas + Freestyle Shuffle* — nueva galería visual de «COPAS» en portada (`T_Cup_Classic`, `T_Cup_Vertigo`, `T_Cup_Glacier`, `T_Cup_Extreme`) y pestaña dedicada *COPAS* en el menú en carrera: *Copa Clásica* (gratis), *Copa Vértigo* (3 etapas o 180 monedas), *Glaciar Pro* (6 etapas o 320 monedas) y *Cumbre Extrema* (10 etapas o 480 monedas), más *NUEVO TRAZADO* gratuito para variar trazados, curvas y obstáculos con semillas reales.
- *Banda sonora original de 8 pistas y Créditos* — galería musical en portada con 8 pistas originales generadas con Gemini más el tema clásico ambiental *Elec Altitude*, controles directos de música/SFX y panel de *CRÉDITOS* conforme a las normas de Discover.

== Menú en Carrera «Alpine Dark Glass» y Economía Clara

El modal en carrera (`garage_ui.verse`) se rediseñó con un marco centrado de `968 px`, pestañas uniformes `button_quiet` con subrayado dorado de `3 px`, rejillas simétricas `Fill × Fill`, botón principal destacado «▶ VOLVER A LA CARRERA», navegación estable con mando y ratón (canvas persistente con `SetFocus` sin captura externa de clics), botón *RECOLOCAR EN CP* y resumen superior de mejores tiempos y medallas en la pestaña *RÉCORDS*.

#tabla(
  (1.25fr, 2.35fr),
  [*Elemento*], [*Lo que ve el jugador*],
  [Insignia de monedas], [«● 640 MONEDAS» grande y dorado en la cabecera del menú en carrera.],
  [Botón de mejora], [«MEJORAR · 100» si puedes pagarla, «FALTAN 40» si no, «MÁX» en el nivel 3/3.],
  [Indicador de nivel], [●●○ junto al nombre de cada mejora.],
  [Sport Bike], [Muestra las monedas que faltan para desbloquearla (o gratis al superar el Nivel 2).],
  [Cómo ganar monedas], [Checkpoint +40 · Trucos +30..150 · Medalla +20 / +45 / +80 / +120.],
)

En la meta, la tarjeta de victoria desglosa las monedas obtenidas por checkpoints, trucos, etapa y medalla, el nuevo total de la cartera y una pista hacia la mejora más cercana.

== Conducción, Controles Limpios y Cámara de Trials 2.5D

- *Turbo Nitro calibrado* — ahora se activa únicamente con #kbd("Q") (PC) o #kbd("B / ○") (mando), eliminando el disparo accidental al acelerar con #kbd("RT / R2"). El pad `Alpine_VehicleBooster` se ajustó a impulso delantero `1500` (`ResetDelay = 0,4 s`, pulso cada `1,4 s` y tope de velocidad `2100–2200 cm/s`) para ofrecer empuje contundente y controlable.
- *Salto de la Sport Bike y sincronización de moto* — `Alpine_SportJumpBooster` calibrado a impulso delantero `1750` y vertical `950` (`ResetDelay = 0,4 s`) para describir una parábola natural hacia delante sin frenar en el aire, manteniendo `ActiveRidingBikeKind` sincronizado con la moto realmente montada.
- *Recuperación fiable en moto* — si el jugador se baja en carrera («¡SIN MOTO!»), `EnsurePlayerMountedOnBike` lo devuelve montado sobre su moto en el último checkpoint con enfriamiento antibucle (`3,5 s`). En *Trials Alpino 2.5D* el suelo de caída fijo a `1150 cm` evita falsos respawns en bajadas largas.
- *Restauración garantizada de la cámara lateral (Trials 2.5D)* — `LS_TrialsSideCam` se recortó a 10 fotogramas antes del final con `ForceRestoreState` en `Alpine_TrialsCamSequence` y limpieza incondicional (`ForceStopTrialsSideCamera`) al cruzar meta, reiniciar etapa, cambiar de modo o volver a portada, evitando que la cámara quede congelada al terminar el Nivel 3.
- *Bloqueo de botones nativos y HUD limpio* — las flechas del mando #kbd("Cruceta ↑") (Inventario/Recursos) y #kbd("Cruceta ←") (Marcador / Punto de ruta) están bloqueadas en partida mediante `Alpine_BlockInventoryInput` y `Alpine_BlockMarkerInput`; las barras nativas de vida, escudo y daño del vehículo (`Alpine_HUDController`) permanecen ocultas.

== Troncos de Pino en Trials Alpino y Bilingüe ES / EN

- *Troncos de equilibrio en Trials Alpino 2.5D* — 34 pilares del Dojo (`Trials_Log_01..34`, 57 × 57 × 384 cm) se colocan por parejas como troncos reales de pino siguiendo la curva Catmull-Rom de la pista (6 cm sobre el tablero). Las escaleras flotantes `Trials_Stair_01..04` se ocultan para mantener limpio el puente de Trials.
- *Español e inglés en toda la experiencia* — el selector de idioma de la portada actualiza la pantalla de título, las galerías de modos/copas/música, el menú en carrera, el HUD, los avisos de desbloqueo y los avisos del copiloto.
