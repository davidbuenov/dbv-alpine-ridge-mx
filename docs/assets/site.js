/* DBV Alpine Ridge MX — web del juego · Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona · MIT */
(() => {
  const ES = document.documentElement.lang === "es";
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const cfg = window.ALPINE_CONFIG;
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* --- Botones «Jugar»: se activan al rellenar config.js --- */
  if (cfg.islandUrl) {
    $$("[data-play]").forEach((a) => {
      a.href = cfg.islandUrl;
      a.className = "btn btn-main";
      a.textContent = ES ? "Jugar en Fortnite" : "Play in Fortnite";
    });
    if (cfg.islandCode) $$("[data-code]").forEach((p) => {
      p.hidden = false;
      p.textContent = (ES ? "Código de la isla: " : "Island code: ") + cfg.islandCode;
    });
  }

  /* --- Vídeo: YouTube solo se carga al pulsar --- */
  $(".video button").addEventListener("click", (e) => {
    const f = document.createElement("iframe");
    f.src = `https://www.youtube-nocookie.com/embed/${cfg.youtubeId}?autoplay=1&rel=0`;
    f.title = "DBV Alpine Ridge MX";
    f.allow = "autoplay; encrypted-media; picture-in-picture; fullscreen";
    f.allowFullscreen = true;
    e.currentTarget.replaceWith(f);
    f.focus();
  });

  /* --- Modos de juego (pestañas) --- */
  const tabs = $$(".mode-list button");
  const view = $("#mode-view");
  function pickMode(i, focus) {
    const b = tabs[i];
    tabs.forEach((t, j) => { t.setAttribute("aria-selected", j === i); t.tabIndex = j === i ? 0 : -1; });
    view.setAttribute("aria-labelledby", b.id);
    const img = $("img", view);
    img.src = b.dataset.img;
    $("h3", view).textContent = b.textContent.trim();
    $(".desc", view).textContent = b.dataset.desc;
    $(".tags", view).textContent = b.dataset.tags;
    if (focus) b.focus();
  }
  tabs.forEach((b, i) => {
    b.addEventListener("click", () => pickMode(i));
    b.addEventListener("keydown", (e) => {
      const d = { ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 }[e.key];
      if (!d) return;
      e.preventDefault();
      pickMode((i + d + tabs.length) % tabs.length, true);
    });
  });

  /* --- Capturas --- */
  const dlg = $("dialog");
  $$(".shots button").forEach((b) => b.addEventListener("click", () => {
    const img = $("img", b);
    $("img", dlg).src = img.src;
    $("img", dlg).alt = img.alt;
    $("p", dlg).textContent = img.alt;
    dlg.showModal();
  }));
  dlg.addEventListener("click", (e) => { if (e.target === dlg || e.target.tagName === "BUTTON") dlg.close(); });

  /* --- Banda sonora --- */
  const songs = $$(".tracks button");
  const audio = $("audio");
  function pickSong(i, play) {
    const b = songs[i];
    songs.forEach((s) => s.setAttribute("aria-current", s === b));
    $(".now img").src = $("img", b).src;
    $(".now h3").textContent = b.textContent.trim();
    $(".now p").textContent = b.dataset.desc;
    audio.src = b.dataset.src;
    if (play) audio.play().catch(() => {});
  }
  songs.forEach((b, i) => b.addEventListener("click", () => pickSong(i, true)));
  audio.addEventListener("ended", () => pickSong((songs.findIndex((s) => s.getAttribute("aria-current") === "true") + 1) % songs.length, true));

  /* --- Generador de pistas: el mismo código del juego, convertido desde Verse --- */
  const canvas = $("#track"), ctx = canvas.getContext("2d");
  const form = $(".controls");
  const CUP_SEEDS = [101, 314, 647, 972];
  const COLORS = { track: "#5a6784", wood: "#b8762f", ramp: "#e88a00", gap: "#d8312f", whoops: "#6a3fc4", finish: "#12875b" };
  const ZONE = { WoodDeck: "wood", PrecisionBridge: "wood", BalanceLog: "wood", SteelBeam: "wood", Ramp: "ramp", VerticalLoop: "ramp", JumpGap: "gap", Whoops: "whoops", Finish: "finish" };
  let custom = null, raf = 0, scene = null;

  const spline = (a, b, c, d, t) => 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t);
  const cubic = (a, b, c, d, t) => { const u = 1 - t; return u * u * u * a + 3 * u * u * t * b + 3 * u * t * t * c + t * t * t * d; };

  // Muestras {f, l, u, w, z} a lo largo de la pista (cm).
  function samplePoints(P) {
    const out = [];
    for (let i = 0; i < P.length - 1; i++) {
      const p = [P[Math.max(0, i - 1)], P[i], P[i + 1], P[Math.min(P.length - 1, i + 2)]];
      for (let k = 0; k < 10; k++) {
        const t = k / 10, at = (key) => spline(...p.map((q) => q.Position[key]), t);
        out.push({ f: at("Forward"), l: at("Left"), u: at("Up"), w: p[1].WidthCm + (p[2].WidthCm - p[1].WidthCm) * t, z: ZONE[p[1].Zone] || "track" });
      }
    }
    return out;
  }
  // El Grand Prix se monta con bloques modulares de asfalto; su recorrido sale de la posición de cada bloque.
  function samplePieces(pieces, start) {
    const out = start.slice();
    const LEN = { Straight4x1: 4096, Bridge4x1: 3072, SLeft: 3072, SRight: 3072, RampUp: 3072, RampLanding: 3072, Finishline1x1: 1024 };
    pieces.forEach((q) => {
      const n = LEN[q.Kind], side = q.Kind === "SLeft" ? 2048 : q.Kind === "SRight" ? -2048 : 0;
      const from = q.Position.Forward - (q.Kind === "RampLanding" ? n : 0);
      for (let k = 0; k <= 12; k++) {
        const t = k / 12;
        const up = q.Kind === "RampUp" ? t * t * 520 : q.Kind === "RampLanding" ? (1 - t) * (1 - t) * 520 : 0;
        const z = q.Kind === "Bridge4x1" ? "wood" : q.Kind.startsWith("Ramp") ? (q.Kind === "RampUp" && k === 12 ? "gap" : "ramp") : q.Kind === "Finishline1x1" ? "finish" : "track";
        out.push({ f: from + n * t, l: q.Position.Left + cubic(0, 0, side, side, t), u: q.Position.Up + up, w: 980, z });
      }
    });
    return out;
  }

  const fmt = (s) => `${Math.floor(s / 60)}:${(s % 60).toFixed(1).padStart(4, "0")}`;

  function build(still) {
    const arch = form.mode.value, level = +form.level.value;
    const idx = AlpineTrack.ARCHETYPES.indexOf(arch);
    const seed = (form.cup.value === "free" ? custom : CUP_SEEDS[+form.cup.value]) + idx * 31 + (level - 1) * 17;
    const cup = form.cup.value === "free" ? 4 : +form.cup.value;
    const T = AlpineTrack.generate(seed, level, true, arch, cup);
    const gp = arch === "AlpineGrandPrix";
    const pts = samplePoints(gp ? T.ControlPoints.slice(0, 6) : T.ControlPoints);
    const samples = gp ? samplePieces(T.ModularRoadPieces, pts) : pts;
    scene = { T, samples, fork: T.HasFork ? samplePoints(T.ForkControlPoints) : [] };
    $("#out-level").textContent = level;
    $("#s-seed").textContent = seed;
    $("#s-length").textContent = `${Math.round(T.TotalLengthCm / 100).toLocaleString(ES ? "es-ES" : "en-US")} m`;
    // Recorte por copa y nivel, como GetMedalTimeFactor en el juego (Freestyle = Clásica).
    const par = T.StageParTimeSec * (([1, 0.97, 0.94, 0.9][cup] || 1) - 0.005 * Math.min(8, level - 1));
    $("#s-plat").textContent = fmt(par * 0.92);
    $("#s-gold").textContent = fmt(par * 1.12);
    canvas.setAttribute("aria-label", (ES ? "Mapa de la pista. Retos en orden: " : "Track map. Obstacles in order: ") + T.Callouts.map(label).join(", "));
    cancelAnimationFrame(raf);
    if (calm || still === true) return draw(1);
    const t0 = performance.now();
    const step = (now) => {
      const t = Math.min(1, (now - t0) / 1500);
      draw(1 - Math.pow(1 - t, 3));
      if (t < 1) raf = requestAnimationFrame(step);
    };
    raf = requestAnimationFrame(step);
  }
  const label = (c) => { const s = ES ? c.Label : AlpineTrack.CALLOUTS_EN[c.Label] || c.Label; return s.charAt(0) + s.slice(1).toLowerCase(); };

  function draw(progress) {
    const W = canvas.clientWidth, H = canvas.clientHeight, dpr = Math.min(2, devicePixelRatio || 1);
    if (canvas.width !== Math.round(W * dpr)) { canvas.width = Math.round(W * dpr); canvas.height = Math.round(H * dpr); }
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, W, H);
    const { T, samples, fork } = scene;
    const f0 = samples[0].f, f1 = samples[samples.length - 1].f;
    const x = (f) => 34 + (f - f0) / (f1 - f0) * (W - 68);

    // Vista en planta (arriba)
    const midY = 148;
    const kl = Math.min(0.016, 92 / Math.max(...samples.concat(fork).map((s) => Math.abs(s.l)), 1));
    // Perfil de altura (abajo)
    const us = samples.map((s) => s.u), uMax = Math.max(...us, ...T.VerticalLoops.map((v) => v.BaseUp + 1080));
    const base = H - 34, ku = 100 / (uMax - 1000);
    const y2 = (u) => base - (u - 1000) * ku;

    ctx.font = "700 15px Barlow, sans-serif";
    ctx.fillStyle = "#43527d"; ctx.textAlign = "left";
    ctx.fillText(ES ? "Vista desde arriba" : "Seen from above", 20, 28);
    ctx.fillText(ES ? "Perfil de altura" : "Height profile", 20, H - 152);

    const end = f0 + (f1 - f0) * progress;
    // Montaña bajo el perfil
    ctx.beginPath(); ctx.moveTo(x(f0), base + 12);
    let last = f0;
    samples.forEach((s) => { if (s.f <= end) { ctx.lineTo(x(s.f), y2(s.u)); last = s.f; } });
    ctx.lineTo(x(last), base + 12); ctx.closePath();
    ctx.fillStyle = "#dbe8f7"; ctx.fill();

    const stroke = (list, y, width) => {
      ctx.lineCap = "round";
      for (let i = 1; i < list.length; i++) {
        const a = list[i - 1], b = list[i];
        if (b.f > end) break;
        ctx.strokeStyle = COLORS[a.z];
        ctx.lineWidth = width(a);
        ctx.setLineDash(a.z === "gap" ? [2, 5] : []);
        ctx.beginPath(); ctx.moveTo(x(a.f), y(a)); ctx.lineTo(x(b.f), y(b)); ctx.stroke();
      }
      ctx.setLineDash([]);
    };
    const plan = (s) => midY - s.l * kl;
    const wide = (s) => Math.max(3, s.w * 0.0115);
    if (fork.length) stroke(fork, plan, (s) => wide(s) * 0.7);
    stroke(samples, plan, wide);
    stroke(samples, (s) => y2(s.u), () => 4);

    T.VerticalLoops.forEach((v) => {
      if (v.CenterForward > end) return;
      const r = v.RadiusCm * ku;
      ctx.strokeStyle = COLORS.ramp; ctx.lineWidth = 4;
      ctx.beginPath(); ctx.arc(x(v.CenterForward), y2(v.BaseUp) - r, r, 0, 7); ctx.stroke();
    });

    // Puertas: salida, checkpoints y meta
    const at = (f) => samples.reduce((m, s) => (Math.abs(s.f - f) < Math.abs(m.f - f) ? s : m));
    const gate = (f, text, color) => {
      if (f > end) return;
      const s = at(f), gx = x(f), gy = plan(s);
      ctx.strokeStyle = color; ctx.lineWidth = 3;
      ctx.beginPath(); ctx.moveTo(gx, gy - 13); ctx.lineTo(gx, gy + 13); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(gx, y2(s.u)); ctx.lineTo(gx, y2(s.u) - 14); ctx.stroke();
      ctx.font = "700 14px Barlow, sans-serif"; ctx.textAlign = "center"; ctx.fillStyle = color;
      ctx.fillText(text, gx, gy - 20);
    };
    gate(1080, ES ? "Salida" : "Start", "#0b1433");
    T.Checkpoints.forEach((c) => gate(c.Position.Forward, "CP " + c.Index, "#1c48b8"));
    gate(T.FinishPosition.Forward, ES ? "Meta" : "Finish", COLORS.finish);

    // La moto que abre la pista
    if (progress < 1) {
      const s = at(end);
      [plan(s), y2(s.u)].forEach((yy) => { ctx.fillStyle = "#ffb020"; ctx.strokeStyle = "#0b1433"; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(x(s.f), yy, 7, 0, 7); ctx.fill(); ctx.stroke(); });
    }
  }

  form.addEventListener("input", (e) => {
    if (e.target === form.cup && form.cup.value === "free" && custom === null) custom = 211;
    build();
  });
  form.addEventListener("submit", (e) => {
    e.preventDefault();
    custom = 1 + Math.floor(Math.random() * 99999);
    form.cup.value = "free";
    build();
  });
  let seen = false;
  new IntersectionObserver((en, ob) => { if (en.some((i) => i.isIntersecting)) { seen = true; ob.disconnect(); build(); } }, { threshold: 0.4 }).observe(canvas);
  document.fonts.ready.then(() => { if (!seen) build(true); });
  new ResizeObserver(() => { if (scene) { cancelAnimationFrame(raf); draw(1); } }).observe(canvas);
})();
