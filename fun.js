// Spielereien und Easter Eggs von Uno Autocare.
// Alles optional: fehlt ein Element, passiert nichts. Bei "Bewegung reduzieren" laufen keine Animationen.
(() => {
  const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const fine = window.matchMedia('(pointer: fine)').matches;   // Maus statt Finger
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const path = document.documentElement.dataset.path || location.pathname;
  const U = p => (window.UNO_BASE !== undefined ? window.UNO_BASE + p.replace(/^\//,'').replace(/\/(\?|$)/,'/index.html$1') : p);
  const el = (tag, cls, html) => { const e = document.createElement(tag); if (cls) e.className = cls; if (html) e.innerHTML = html; return e; };

  // ---------------------------------------------------------------
  // Realistischer Schmutz und Schaum, nur auf dem Auto
  // ---------------------------------------------------------------
  const rng = seed => { let s = seed % 2147483647 || 1; return () => (s = (s * 16807) % 2147483647) / 2147483647; };

  // Umriss der Autos auf den Fotos (in % von Bildbreite / Bildhöhe), von Hand nachgezeichnet
  const CARS = {
    'mercedes-cls-schwarz-glanz': [[3.75,68.3],[5.6,63.5],[12.5,59.2],[18.75,56.4],[25,55.4],[41.25,55.7],[58.75,60.2],[75,62.6],[85,64.6],[88.1,66.6],[91.25,71.1],[92.5,77.8],[91.9,80.7],[87.5,83.5],[70,87.8],[55,88.8],[41.25,87.8],[30,89.4],[23.75,86.8],[20,80.7],[10,78.3],[4.4,77.8],[3.1,74]],
    'mercedes-cls55-schwarz': [[11.5,68.3],[12.5,64.4],[16.25,60],[20,57.1],[25.6,55.4],[37.5,55.1],[47.5,55.4],[58.75,59],[65,60.7],[75,61.3],[78.5,62.4],[81,64.9],[83.1,68.3],[83.75,73.2],[80,75.1],[70,76.3],[56.25,77.6],[37.5,78.5],[35.6,81.2],[30,82],[26.9,78.5],[20,75.3],[15,75.9],[11.9,75.3],[11,71.2]]
  };
  const carKey = img => img && Object.keys(CARS).find(k => img.currentSrc.includes(k) || img.src.includes(k));

  const offscreen = (w, h) => { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; };

  // Bildkoordinaten (%) -> Canvas-Pixel, genau wie object-fit: cover + object-position
  function coverMap(img, cw, ch) {
    const iw = img.naturalWidth || 1, ih = img.naturalHeight || 1;
    const s = Math.max(cw / iw, ch / ih), w = iw * s, h = ih * s;
    const pos = getComputedStyle(img).objectPosition.split(' ').map(v => parseFloat(v) / 100);
    const px = isNaN(pos[0]) ? 0.5 : pos[0], py = isNaN(pos[1]) ? 0.5 : pos[1];
    const ox = (cw - w) * px, oy = (ch - h) * py;
    return { x: p => ox + p / 100 * w, y: p => oy + p / 100 * h, ox, oy, w, h };
  }

  // Weiche Maske des Autos (Kanten leicht ausgeblendet) + Begrenzungsrahmen
  const maskCache = new Map();
  function carMask(img, w, h) {
    const key = carKey(img);
    if (!key || !img.naturalWidth) return null;
    const id = `${key}|${w}|${h}|${getComputedStyle(img).objectPosition}`;
    if (maskCache.has(id)) return maskCache.get(id);
    const map = coverMap(img, w, h), pts = CARS[key].map(([a, b]) => [map.x(a), map.y(b)]);
    const c = offscreen(w, h), x = c.getContext('2d');
    const feather = Math.max(3, Math.min(w, h) * 0.012), far = w + 200;
    x.shadowColor = '#000'; x.shadowBlur = feather; x.shadowOffsetX = far;
    x.beginPath(); pts.forEach(([a, b], i) => (i ? x.lineTo(a - far, b) : x.moveTo(a - far, b))); x.closePath(); x.fill();
    const xs = pts.map(p => p[0]), ys = pts.map(p => p[1]);
    const m = { canvas: c, box: { l: Math.min(...xs), r: Math.max(...xs), t: Math.min(...ys), b: Math.max(...ys) }, pts };
    maskCache.set(id, m);
    return m;
  }
  const fullBox = (w, h) => ({ l: 0, r: w, t: 0, b: h });

  // Weiche Wolkentextur: kleine Zufallsfläche, weich hochskaliert
  function cloud(w, h, cell, seed, rgb, aMin = 0, aMax = 1) {
    const r = rng(seed);
    const sw = Math.max(2, Math.ceil(w / cell) + 2), sh = Math.max(2, Math.ceil(h / cell) + 2);
    const small = offscreen(sw, sh), sx = small.getContext('2d'), img = sx.createImageData(sw, sh);
    const [R, G, B] = rgb;
    for (let i = 0; i < sw * sh; i++) {
      img.data[i * 4] = R; img.data[i * 4 + 1] = G; img.data[i * 4 + 2] = B;
      img.data[i * 4 + 3] = 255 * (aMin + (aMax - aMin) * r());
    }
    sx.putImageData(img, 0, 0);
    const big = offscreen(w, h), bx = big.getContext('2d');
    bx.imageSmoothingEnabled = true; bx.imageSmoothingQuality = 'high';
    bx.drawImage(small, 0, 0, sw, sh, -cell, -cell, sw * cell, sh * cell);
    return big;
  }

  // Strassenschmutz: Staubfilm, unten dichter, Spritzer hinter den Rädern, Wasserflecken
  function paintDirt(ctx, w, h, level = 1, opts = {}) {
    ctx.clearRect(0, 0, w, h);
    if (level <= 0.01) return;
    const r = rng(opts.seed || 11);
    const m = carMask(opts.img, w, h), box = m ? m.box : fullBox(w, h);
    const bh = box.b - box.t, bw = box.r - box.l;
    const scale = Math.max(1, w / 900);
    const layer = offscreen(w, h), x = layer.getContext('2d');

    // Staubfilm in drei Grössen
    x.globalAlpha = 0.75; x.drawImage(cloud(w, h, Math.max(24, w / 9), (opts.seed || 11) + 1, [112, 98, 78], 0.25, 1), 0, 0);
    x.globalAlpha = 0.55; x.drawImage(cloud(w, h, Math.max(8, w / 45), (opts.seed || 11) + 2, [92, 80, 62], 0, 1), 0, 0);
    x.globalAlpha = 0.45; x.drawImage(cloud(w, h, Math.max(2, 2.5 * scale), (opts.seed || 11) + 3, [150, 136, 112], 0, 0.9), 0, 0);
    x.globalAlpha = 1;
    // oben wenig, unten viel
    x.globalCompositeOperation = 'destination-in';
    const g = x.createLinearGradient(0, box.t, 0, box.b);
    g.addColorStop(0, 'rgba(0,0,0,.42)'); g.addColorStop(0.55, 'rgba(0,0,0,.62)'); g.addColorStop(1, 'rgba(0,0,0,1)');
    x.fillStyle = g; x.fillRect(0, 0, w, h);
    x.globalCompositeOperation = 'source-over';

    // Spritzer von der Strasse (feine Sprenkel, unten dicht)
    const n = Math.round(2600 * Math.min(level, 1.4) * (bw * bh) / (w * h + 1) + 600);
    for (let i = 0; i < n; i++) {
      const px = box.l + r() * bw, py = box.b - Math.pow(r(), 1.7) * bh * 0.55;
      x.fillStyle = `rgba(${58 + r() * 30 | 0},${46 + r() * 24 | 0},${32 + r() * 18 | 0},${0.25 + r() * 0.5})`;
      x.beginPath(); x.arc(px, py, (0.4 + r() * r() * 2.2) * scale, 0, Math.PI * 2); x.fill();
    }
    // eingetrocknete Wasserflecken oben auf Haube und Dach
    x.lineWidth = 0.8 * scale;
    for (let i = 0; i < 45; i++) {
      const px = box.l + r() * bw, py = box.t + r() * bh * 0.45, rad = (1.5 + r() * 4) * scale;
      x.strokeStyle = `rgba(205,195,175,${0.12 + r() * 0.18})`;
      x.beginPath(); x.arc(px, py, rad, 0, Math.PI * 2); x.stroke();
    }
    // Fingerabdrücke (404-Seite)
    for (let f = 0; f < (opts.prints || 0); f++) {
      const cx = w * (0.15 + r() * 0.7), cy = h * (0.15 + r() * 0.7), s = Math.min(w, h) * (0.05 + r() * 0.03), rot = r() * Math.PI;
      x.save(); x.translate(cx, cy); x.rotate(rot);
      x.strokeStyle = 'rgba(40,32,22,.4)'; x.lineWidth = 1.2 * scale;
      for (let k = 1; k < 9; k++) { x.beginPath(); x.ellipse(0, 0, s * k / 9, s * 1.35 * k / 9, 0, Math.PI * (0.05 + r() * .2), Math.PI * (1.8 + r() * .15)); x.stroke(); }
      x.restore();
    }
    // nur aufs Auto
    if (m) { x.globalCompositeOperation = 'destination-in'; x.drawImage(m.canvas, 0, 0); }
    ctx.globalAlpha = Math.min(1, level);
    ctx.drawImage(layer, 0, 0);
    ctx.globalAlpha = 1;
  }

  // Schaumtextur (einmal pro Grösse berechnet): dichter, cremiger Aktivschaum
  function foamTexture(w, h, seed, scale, img) {
    const c = offscreen(w, h), x = c.getContext('2d'), r = rng(seed);
    x.fillStyle = 'rgb(242,242,245)'; x.fillRect(0, 0, w, h);
    // Klumpen und Mulden im Schaum
    x.globalAlpha = 0.7; x.drawImage(cloud(w, h, Math.max(22, w / 10), seed + 1, [188, 190, 200], 0, 1), 0, 0);
    x.globalAlpha = 0.45; x.drawImage(cloud(w, h, Math.max(6, w / 55), seed + 2, [206, 208, 216], 0, 1), 0, 0);
    x.globalAlpha = 1;
    // feine, weiche Bläschen
    const n = Math.round(w * h / (60 * scale * scale));
    for (let i = 0; i < n; i++) {
      const px = r() * w, py = r() * h, rad = (0.6 + r() * r() * 2.6) * scale;
      x.fillStyle = r() < 0.6 ? 'rgba(255,255,255,.75)' : 'rgba(176,178,190,.3)';
      x.beginPath(); x.arc(px, py, rad, 0, Math.PI * 2); x.fill();
    }
    // Form des Autos scheint durch: Licht und Schatten der Karosserie auf den Schaum übertragen
    if (img && img.naturalWidth) {
      const map = coverMap(img, w, h), sh = offscreen(w, h), s = sh.getContext('2d');
      s.drawImage(img, map.ox, map.oy, map.w, map.h);
      s.globalCompositeOperation = 'screen'; s.fillStyle = 'rgb(196,196,200)'; s.fillRect(0, 0, w, h);
      x.globalCompositeOperation = 'multiply'; x.drawImage(sh, 0, 0);
      x.globalCompositeOperation = 'source-over';
    }
    return c;
  }

  // Schaum bis "cover" (0..1) über das Auto gezogen, mit Laufnasen
  function paintFoam(ctx, w, h, cover, opts) {
    ctx.clearRect(0, 0, w, h);
    if (cover <= 0) return;
    const r = rng(opts.seed || 4);
    const m = carMask(opts.img, w, h), box = m ? m.box : fullBox(w, h);
    const bh = box.b - box.t, scale = opts.scale || 1;
    const edge = px => box.t + cover * bh * 1.15 + Math.sin(px / w * 11 + 2) * bh * 0.04 + Math.sin(px / w * 29) * bh * 0.015;
    const layer = offscreen(w, h), x = layer.getContext('2d');
    x.fillStyle = '#000';
    x.beginPath(); x.moveTo(0, 0);
    for (let px = 0; px <= w; px += w / 60) x.lineTo(px, edge(px));
    x.lineTo(w, 0); x.closePath(); x.fill();
    // Laufnasen: Schaum rutscht nach unten
    for (let i = 0; i < 26; i++) {
      const px = box.l + r() * (box.r - box.l), len = (0.04 + r() * 0.16) * bh * Math.min(1, cover * 1.3), wd = (3 + r() * 7) * scale;
      const top = edge(px) - 4 * scale;
      x.beginPath(); x.moveTo(px - wd, top); x.lineTo(px - wd * 0.7, top + len - wd); x.arc(px, top + len - wd, wd * 0.8, Math.PI, 0, true); x.lineTo(px + wd, top); x.fill();
    }
    x.globalCompositeOperation = 'source-in';
    x.drawImage(opts.tex, 0, 0);
    // Schaum ist unten dünner / durchscheinender
    x.globalCompositeOperation = 'destination-in';
    const g = x.createLinearGradient(0, box.t, 0, box.b);
    g.addColorStop(0, 'rgba(0,0,0,.94)'); g.addColorStop(1, 'rgba(0,0,0,.8)');
    x.fillStyle = g; x.fillRect(0, 0, w, h);
    if (m) x.drawImage(m.canvas, 0, 0);
    ctx.drawImage(layer, 0, 0);
  }

  // Weiches Wegwischen entlang einer Linie (Ränder bleiben leicht stehen, wie echt)
  function softErase(ctxs, x0, y0, x1, y1, rad) {
    const dist = Math.hypot(x1 - x0, y1 - y0), steps = Math.max(1, Math.ceil(dist / (rad * 0.3)));
    ctxs.forEach(ctx => {
      ctx.globalCompositeOperation = 'destination-out';
      for (let i = 0; i <= steps; i++) {
        const x = x0 + (x1 - x0) * i / steps, y = y0 + (y1 - y0) * i / steps;
        const g = ctx.createRadialGradient(x, y, 0, x, y, rad);
        g.addColorStop(0, 'rgba(0,0,0,.95)'); g.addColorStop(0.55, 'rgba(0,0,0,.7)'); g.addColorStop(1, 'rgba(0,0,0,0)');
        ctx.fillStyle = g; ctx.beginPath(); ctx.arc(x, y, rad, 0, Math.PI * 2); ctx.fill();
      }
      ctx.globalCompositeOperation = 'source-over';
    });
  }

  // Anteil sichtbarer Pixel (für "fertig gewischt")
  const coverage = ctx => {
    const { width: w, height: h } = ctx.canvas, d = ctx.getImageData(0, 0, w, h).data;
    let n = 0, t = 0;
    for (let i = 3; i < d.length; i += 4 * 29) { t++; if (d[i] > 45) n++; }
    return n / (t || 1);
  };

  // Matter, verkratzter Lack (nur Auto): Bild entsättigt + Grauschleier + Kratzerkreise
  function paintDull(ctx, w, h, img) {
    ctx.clearRect(0, 0, w, h);
    const m = carMask(img, w, h);
    if (!m) return;
    const map = coverMap(img, w, h);
    ctx.drawImage(img, map.ox, map.oy, map.w, map.h);
    ctx.globalCompositeOperation = 'saturation'; ctx.fillStyle = 'rgba(128,128,128,.75)'; ctx.fillRect(0, 0, w, h);
    ctx.globalCompositeOperation = 'source-over'; ctx.fillStyle = 'rgba(178,172,162,.2)'; ctx.fillRect(0, 0, w, h);
    const r = rng(9), box = m.box, scale = Math.max(1, w / 900);
    ctx.lineWidth = 0.7 * scale;
    for (let c = 0; c < 5; c++) {
      const cx = box.l + (0.25 + r() * 0.6) * (box.r - box.l), cy = box.t + (0.2 + r() * 0.45) * (box.b - box.t);
      for (let k = 0; k < 26; k++) {
        const rad = (6 + k * 5 + r() * 3) * scale, a0 = r() * Math.PI * 2;
        ctx.strokeStyle = `rgba(255,255,255,${0.05 + r() * 0.1})`;
        ctx.beginPath(); ctx.arc(cx, cy, rad, a0, a0 + 0.4 + r() * 1.4); ctx.stroke();
      }
    }
    ctx.globalCompositeOperation = 'destination-in'; ctx.drawImage(m.canvas, 0, 0);
    ctx.globalCompositeOperation = 'source-over';
  }

  // Lichtreflex, der nach dem Polieren über den Lack läuft (nur Auto)
  function paintGlint(ctx, w, h, img, p) {
    ctx.clearRect(0, 0, w, h);
    const m = carMask(img, w, h);
    if (!m || p <= 0 || p >= 1) return;
    const box = m.box, bw = box.r - box.l, cx = box.l - bw * 0.3 + p * bw * 1.6;
    const g = ctx.createLinearGradient(cx - bw * 0.18, 0, cx + bw * 0.18, bw * 0.12);
    g.addColorStop(0, 'rgba(255,240,215,0)'); g.addColorStop(0.5, 'rgba(255,244,225,.5)'); g.addColorStop(1, 'rgba(255,240,215,0)');
    ctx.fillStyle = g; ctx.fillRect(0, 0, w, h);
    ctx.globalCompositeOperation = 'destination-in'; ctx.drawImage(m.canvas, 0, 0);
    ctx.globalCompositeOperation = 'source-over';
  }

  const fitCanvas = (canvas, box) => {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const rect = box.getBoundingClientRect();
    canvas.width = Math.max(1, Math.round(rect.width * dpr));
    canvas.height = Math.max(1, Math.round(rect.height * dpr));
    return dpr;
  };
  // erst zeichnen, wenn das Foto geladen ist
  const whenLoaded = (img, fn) => { if (!img || (img.complete && img.naturalWidth)) fn(); else img.addEventListener('load', fn, { once: true }); };

  // ---------------------------------------------------------------
  // 1 + 7: Schmutz wegwischen (Startseite und 404-Seite)
  // ---------------------------------------------------------------
  $$('[data-wipe]').forEach(stage => {
    const canvas = $('canvas', stage), ctx = canvas.getContext('2d');
    const img = $('img', stage);
    const done = $('.wipe__done', stage.parentElement) || $('.wipe__done', stage);
    const hint = $('.wipe__hint', stage);
    const prints = +stage.dataset.prints || 0;
    let dpr = 1, last = null, moves = 0, finished = false, active = false, base = 1;

    const reset = () => {
      dpr = fitCanvas(canvas, stage);
      paintDirt(ctx, canvas.width, canvas.height, 1.15, { seed: 23, prints, img });
      base = coverage(ctx) || 1;
      canvas.style.opacity = 1; finished = false; moves = 0;
      stage.classList.remove('is-clean');
      if (done) { done.hidden = true; done.classList.remove('is-in'); }
      if (hint) hint.classList.remove('is-hidden');
    };

    const finish = () => {
      finished = true;
      canvas.style.opacity = 0;
      stage.classList.add('is-clean');
      if (done) { done.hidden = false; requestAnimationFrame(() => done.classList.add('is-in')); }
    };

    const wipe = e => {
      if (finished) return;
      const rect = canvas.getBoundingClientRect();
      const x = (e.clientX - rect.left) * dpr, y = (e.clientY - rect.top) * dpr;
      const rad = Math.max(rect.width, rect.height) * 0.06 * dpr;
      softErase([ctx], last ? last.x : x, last ? last.y : y, x, y, rad);
      last = { x, y };
      if (hint) hint.classList.add('is-hidden');
      if (++moves % 12 === 0 && coverage(ctx) / base < 0.3) finish();
    };

    canvas.addEventListener('pointerdown', e => { active = true; last = null; try { canvas.setPointerCapture(e.pointerId); } catch (_) {} wipe(e); });
    canvas.addEventListener('pointermove', e => { if (active || e.pointerType === 'mouse') wipe(e); else last = null; });
    const stop = () => { active = false; last = null; };
    canvas.addEventListener('pointerup', stop);
    canvas.addEventListener('pointerleave', stop);
    $$('[data-wipe-reset]', stage.parentElement).forEach(b => b.addEventListener('click', reset));
    let rt; window.addEventListener('resize', () => { clearTimeout(rt); rt = setTimeout(() => { if (!finished) reset(); }, 200); });
    whenLoaded(img, reset);
  });

  // ---------------------------------------------------------------
  // 10: Schmutz-Regler "Wie schlimm ist es?"
  // ---------------------------------------------------------------
  $$('[data-dirt-slider]').forEach(box => {
    const stage = $('.dirt__stage', box), canvas = $('canvas', stage), ctx = canvas.getContext('2d');
    const img = $('img', stage);
    const range = $('input[type=range]', box);
    const title = $('.dirt__title', box), text = $('.dirt__text', box), link = $('.dirt__link', box);
    const LEVELS = [
      ['Frisch aus der Halle.', 'So soll es bleiben. Eine Versiegelung hält den Glanz und erleichtert jede Wäsche.', 'versiegelung', 'Versiegelung'],
      ['Etwas staubig.', 'Nichts Dramatisches. Eine Aussenaufbereitung, und er glänzt wieder.', 'aussenaufbereitung', 'Aussenaufbereitung'],
      ['Winter überstanden.', 'Salz, Streusplit und Bremsstaub setzen Lack und Felgen zu. Jetzt lohnt sich eine gründliche Pflege.', 'reifenpflege', 'Reifen- & Felgenpflege'],
      ['Familienauto.', 'Krümel, Sand im Teppich, Fingerabdrücke überall. Hier hilft eine Komplettaufbereitung.', 'komplettaufbereitung', 'Komplettaufbereitung'],
      ['Hund, Kinder und ein Festival.', 'Wir haben schon Schlimmeres gesehen. Ehrlich. Rufen Sie an, wir machen das.', 'komplettaufbereitung', 'Komplettaufbereitung']
    ];
    const render = () => {
      const v = +range.value;
      fitCanvas(canvas, stage);
      paintDirt(ctx, canvas.width, canvas.height, [0, 0.35, 0.65, 0.95, 1.25][v], { seed: 5, img });
      const [t, d, slug, name] = LEVELS[v];
      title.textContent = t; text.textContent = d;
      link.href = U(`/leistungen/${slug}/`); link.textContent = `Mehr zu ${name}`;
      range.setAttribute('aria-valuetext', t);
    };
    range.addEventListener('input', render);
    let rt; window.addEventListener('resize', () => { clearTimeout(rt); rt = setTimeout(render, 200); });
    whenLoaded(img, render);
  });

  // ---------------------------------------------------------------
  // 9: Pflege-Check (3 Fragen -> Empfehlung)
  // ---------------------------------------------------------------
  $$('[data-check]').forEach(box => {
    const names = JSON.parse(box.dataset.services || '{}');
    const Q = [
      { k: 'a', q: 'Wann war Ihr Auto zuletzt richtig aufbereitet?', o: [['Vor wenigen Monaten', 0], ['Vor etwa einem Jahr', 1], ['Vor über einem Jahr', 2], ['Ehrlich gesagt: noch nie', 3]] },
      { k: 'i', q: 'Wer fährt mit?', o: [['Meistens nur ich', 0], ['Die Kinder', 2], ['Der Hund', 3], ['Mein Mittagessen', 2]] },
      { k: 'o', q: 'Wo steht das Auto meistens?', o: [['In der Garage', 0], ['Draussen', 2], ['Draussen unter Bäumen', 3]] }
    ];
    const ans = {};
    const body = $('.check__body', box), bar = $('.check__bar span', box);
    const step = i => {
      bar.style.width = `${(i / Q.length) * 100}%`;
      if (i >= Q.length) return result();
      const q = Q[i];
      body.innerHTML = `<p class="check__count">Frage ${i + 1} von ${Q.length}</p><h3 class="check__q">${q.q}</h3><div class="check__opts"></div>`;
      q.o.forEach(([label, v]) => {
        const b = el('button', 'check__opt', label); b.type = 'button';
        b.addEventListener('click', () => { ans[q.k] = v; step(i + 1); });
        $('.check__opts', body).appendChild(b);
      });
      if (i > 0) { const back = el('button', 'check__back', '← Zurück'); back.type = 'button'; back.addEventListener('click', () => step(i - 1)); body.appendChild(back); }
    };
    const result = () => {
      const { a, i, o } = ans;
      let slug, why;
      if (a >= 2 || (i >= 2 && o >= 2)) { slug = 'komplettaufbereitung'; why = 'Innen und aussen hat sich einiges angesammelt. Mit einer Komplettaufbereitung starten Sie wieder bei null.'; }
      else if (i >= 2) { slug = 'innenreinigung'; why = 'Aussen hält es sich, innen wird viel gelebt. Eine gründliche Innenreinigung holt Krümel, Haare und Flecken raus.'; }
      else if (o >= 2) { slug = a === 0 ? 'versiegelung' : 'aussenaufbereitung'; why = a === 0 ? 'Ihr Auto ist gut gepflegt, steht aber draussen. Eine Versiegelung schützt den Lack vor Wetter und Schmutz.' : 'Draussen sammelt sich Schmutz schnell an. Eine Aussenaufbereitung bringt den Glanz zurück.'; }
      else { slug = 'versiegelung'; why = 'Ihr Auto ist in gutem Zustand. Eine Versiegelung sorgt dafür, dass es so bleibt.'; }
      const tips = [];
      if (o === 3) tips.push('Baumharz und Vogelkot greifen den Lack an. Fragen Sie nach Polieren und Lackschutz.');
      if (i === 3) tips.push('Tierhaare entfernen wir gründlich, auch aus dem Teppich.');
      if (a >= 1) tips.push('Felgen und Reifen nehmen wir auf Wunsch gleich mit.');
      const name = names[slug] || slug;
      bar.style.width = '100%';
      body.innerHTML = `
        <p class="check__count">Unsere Empfehlung</p>
        <h3 class="check__q check__q--result">${name}</h3>
        <p class="check__why">${why}</p>
        ${tips.length ? `<ul class="check__tips">${tips.map(t => `<li>${t}</li>`).join('')}</ul>` : ''}
        <div class="check__ctas">
          <a class="pill pill--gold" href="${U('/kontakt/?leistung=' + encodeURIComponent(name))}">Offerte anfragen</a>
          <a class="pill pill--capsule" href="${U(`/leistungen/${slug}/`)}">Mehr zu ${name}</a>
        </div>
        <button class="check__back" type="button">Nochmal starten</button>
        <p class="check__note">Eine erste Orientierung. Die genaue Offerte machen wir, wenn wir Ihr Auto gesehen haben.</p>`;
      $('.check__back', body).addEventListener('click', () => step(0));
    };
    step(0);
  });

  // ---------------------------------------------------------------
  // 2: Wassertropfen perlen ab (Seite Versiegelung)
  // ---------------------------------------------------------------
  const dropHost = path.startsWith('/leistungen/versiegelung') && $('.phero');
  if (dropHost && !reduce) {
    const c = el('canvas', 'drops'); c.setAttribute('aria-hidden', 'true');
    dropHost.insertBefore(c, $('.phero__content', dropHost));
    const ctx = c.getContext('2d');
    let W = 0, H = 0, dpr = 1, mouse = null, running = false;
    const R = rng(3);
    const drops = [];
    const size = () => { dpr = fitCanvas(c, dropHost); W = c.width; H = c.height; };
    const spawn = (top) => ({ x: R() * W, y: top ? -20 * dpr : R() * H, r: (3 + Math.pow(R(), 2) * 11) * dpr, vx: 0, vy: 0 });
    size();
    for (let i = 0; i < 70; i++) drops.push(spawn(false));
    const draw = d => {
      ctx.fillStyle = 'rgba(0,0,0,.28)';
      ctx.beginPath(); ctx.ellipse(d.x + d.r * .15, d.y + d.r * .25, d.r, d.r * 1.05, 0, 0, Math.PI * 2); ctx.fill();
      const g = ctx.createRadialGradient(d.x - d.r * .3, d.y - d.r * .35, d.r * .1, d.x, d.y, d.r);
      g.addColorStop(0, 'rgba(255,255,255,.55)'); g.addColorStop(.35, 'rgba(255,240,215,.12)'); g.addColorStop(1, 'rgba(255,255,255,.22)');
      ctx.fillStyle = g; ctx.beginPath(); ctx.arc(d.x, d.y, d.r, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = 'rgba(255,255,255,.85)';
      ctx.beginPath(); ctx.arc(d.x - d.r * .35, d.y - d.r * .4, d.r * .18, 0, Math.PI * 2); ctx.fill();
    };
    const tick = () => {
      if (!running) return;
      ctx.clearRect(0, 0, W, H);
      drops.forEach((d, idx) => {
        if (d.r > 9 * dpr) d.vy += 0.06 * dpr;          // grosse Tropfen rollen ab
        if (mouse) {
          const dx = d.x - mouse.x, dy = d.y - mouse.y, dist = Math.hypot(dx, dy), reach = 110 * dpr;
          if (dist < reach && dist > 0.1) { const f = (1 - dist / reach) * 2.4 * dpr; d.vx += dx / dist * f; d.vy += dy / dist * f; }
        }
        d.vx *= 0.9; d.vy *= 0.9; d.x += d.vx; d.y += d.vy;
        if (d.y - d.r > H || d.x < -40 || d.x > W + 40) drops[idx] = spawn(true);
        draw(d);
      });
      requestAnimationFrame(tick);
    };
    dropHost.addEventListener('pointermove', e => { const r = c.getBoundingClientRect(); mouse = { x: (e.clientX - r.left) * dpr, y: (e.clientY - r.top) * dpr }; });
    dropHost.addEventListener('pointerleave', () => { mouse = null; });
    new IntersectionObserver(([e]) => { const was = running; running = e.isIntersecting; if (running && !was) tick(); }).observe(dropHost);
    window.addEventListener('resize', size);
  }

  // ---------------------------------------------------------------
  // 3: Lichtreflex auf den Autofotos
  // ---------------------------------------------------------------
  if (!reduce) {
    const hosts = $$('.phero, .card, .feature, .tile');
    hosts.forEach(h => { const s = el('span', 'sheen'); s.setAttribute('aria-hidden', 'true'); h.appendChild(s); h.classList.add('has-sheen'); });
    if (fine) {
      hosts.forEach(h => {
        h.addEventListener('pointermove', e => {
          const r = h.getBoundingClientRect();
          h.style.setProperty('--sx', `${((e.clientX - r.left) / r.width) * 100}%`);
          h.style.setProperty('--sy', `${((e.clientY - r.top) / r.height) * 100}%`);
          h.classList.add('is-lit');
        });
        h.addEventListener('pointerleave', () => h.classList.remove('is-lit'));
      });
    } else {
      // Handy: der Reflex wandert beim Scrollen über das Bild
      let ticking = false;
      const update = () => {
        ticking = false;
        hosts.forEach(h => {
          const r = h.getBoundingClientRect();
          if (r.bottom < 0 || r.top > innerHeight) return;
          const t = 1 - (r.top + r.height / 2) / innerHeight;
          h.style.setProperty('--sx', `${15 + t * 70}%`);
          h.style.setProperty('--sy', `${20 + t * 40}%`);
          h.classList.add('is-lit');
        });
      };
      window.addEventListener('scroll', () => { if (!ticking) { ticking = true; requestAnimationFrame(update); } }, { passive: true });
      update();
    }
  }

  // ---------------------------------------------------------------
  // 4: Schaum am Mauszeiger (Seite Aussenaufbereitung)
  // ---------------------------------------------------------------
  if (path.startsWith('/leistungen/aussenaufbereitung') && fine && !reduce) {
    let lastT = 0, alive = 0;
    document.addEventListener('pointermove', e => {
      const now = performance.now();
      if (now - lastT < 45 || alive > 28) return;
      lastT = now; alive++;
      const b = el('span', 'bubble'); b.setAttribute('aria-hidden', 'true');
      const s = 6 + Math.random() * 12;
      b.style.cssText = `left:${e.clientX + (Math.random() - .5) * 18}px;top:${e.clientY + (Math.random() - .5) * 18}px;width:${s}px;height:${s}px;--dx:${(Math.random() - .5) * 30}px`;
      document.body.appendChild(b);
      setTimeout(() => { b.remove(); alive--; }, 1100);
    });
  }

  // ---------------------------------------------------------------
  // Ton: kurze Hupe, synthetisch erzeugt (keine Datei, nur nach Klick)
  // ---------------------------------------------------------------
  let audio;
  const honk = (times = 2) => {
    try {
      audio = audio || new (window.AudioContext || window.webkitAudioContext)();
      const t0 = audio.currentTime + 0.02;
      for (let n = 0; n < times; n++) {
        const start = t0 + n * 0.32, len = n === times - 1 ? 0.42 : 0.2;
        const out = audio.createGain(); out.gain.setValueAtTime(0, start);
        out.gain.linearRampToValueAtTime(0.18, start + 0.02);
        out.gain.setValueAtTime(0.18, start + len - 0.05); out.gain.linearRampToValueAtTime(0, start + len);
        const lp = audio.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 1900;
        lp.connect(out); out.connect(audio.destination);
        [349, 440].forEach(f => { const o = audio.createOscillator(); o.type = 'sawtooth'; o.frequency.value = f; o.connect(lp); o.start(start); o.stop(start + len); });
      }
    } catch (_) { /* kein Ton verfügbar */ }
  };

  // ---------------------------------------------------------------
  // 5: Hupe: 5x schnell auf das Logo klicken (Startseite)
  // ---------------------------------------------------------------
  const brand = $('.nav__brand');
  if (brand && path === '/') {
    let clicks = [];
    brand.addEventListener('click', e => {
      e.preventDefault();
      window.scrollTo({ top: 0, behavior: reduce ? 'auto' : 'smooth' });
      const now = Date.now();
      clicks = clicks.filter(t => now - t < 2000); clicks.push(now);
      if (clicks.length >= 5) {
        clicks = [];
        honk(2);
        brand.classList.remove('is-honk'); void brand.offsetWidth; brand.classList.add('is-honk');
        toast('Tüüt tüüt! Ihr Auto möchte auch mal wieder glänzen.');
      }
    });
  }

  // kleine Meldung unten in der Mitte
  function toast(msg) {
    const t = el('div', 'funtoast', msg); t.setAttribute('role', 'status');
    document.body.appendChild(t);
    requestAnimationFrame(() => t.classList.add('is-in'));
    setTimeout(() => { t.classList.remove('is-in'); setTimeout(() => t.remove(), 400); }, 3200);
  }

  // ---------------------------------------------------------------
  // 6: Konami-Code (↑↑↓↓←→←→BA) oder 7x auf das Jahr im Footer -> Waschanlage
  // ---------------------------------------------------------------
  const carwash = () => {
    if ($('.carwash')) return;
    const o = el('div', 'carwash');
    o.setAttribute('role', 'dialog'); o.setAttribute('aria-modal', 'true'); o.setAttribute('aria-label', 'Waschanlage');
    let foam = '';
    for (let i = 0; i < 16; i++) foam += `<span class="carwash__foam" style="left:${i * 6.5 - 3}%;--d:${(i % 5) * 0.12}s;--h:${30 + (i * 37) % 45}vh"></span>`;
    o.innerHTML = `${foam}
      <span class="carwash__brush carwash__brush--a"></span><span class="carwash__brush carwash__brush--b"></span>
      <span class="carwash__squeegee"></span>
      <div class="carwash__card">
        <p class="eyebrow eyebrow--gold">Geheimprogramm: Nachtwäsche</p>
        <h2>Okay, okay.</h2>
        <p>Bei uns gibt es keine Bürsten. Versprochen. Nur Handarbeit.</p>
        <button class="pill pill--gold" type="button">Zurück zur Handarbeit</button>
      </div>`;
    document.body.appendChild(o);
    document.documentElement.classList.add('is-washing');
    const close = () => { o.classList.add('is-out'); document.documentElement.classList.remove('is-washing'); setTimeout(() => o.remove(), 400); document.removeEventListener('keydown', esc); };
    const esc = e => { if (e.key === 'Escape') close(); };
    document.addEventListener('keydown', esc);
    $('button', o).addEventListener('click', close);
    if (reduce) o.classList.add('is-static');
    requestAnimationFrame(() => o.classList.add('is-on'));
    setTimeout(() => $('button', o).focus({ preventScroll: true }), reduce ? 50 : 4300);
  };
  const KONAMI = ['ArrowUp', 'ArrowUp', 'ArrowDown', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'ArrowLeft', 'ArrowRight', 'b', 'a'];
  let kpos = 0;
  document.addEventListener('keydown', e => {
    const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
    kpos = k === KONAMI[kpos] ? kpos + 1 : (k === KONAMI[0] ? 1 : 0);
    if (kpos === KONAMI.length) { kpos = 0; carwash(); }
  });
  const year = $('#year');
  if (year) {
    let taps = [];
    year.addEventListener('click', () => {
      const now = Date.now(); taps = taps.filter(t => now - t < 3000); taps.push(now);
      if (taps.length >= 7) { taps = []; carwash(); }
    });
  }

  // ---------------------------------------------------------------
  // 8: "Wasch mich" im Staub, wer lange auf einer Seite bleibt
  // ---------------------------------------------------------------
  try {
    if (!sessionStorage.getItem('uno-washme') && !path.startsWith('/kontakt') && !path.startsWith('/404')) {
      setTimeout(() => {
        if (document.hidden || $('.carwash')) return;
        sessionStorage.setItem('uno-washme', '1');
        const w = el('button', 'washme', '<span>Wasch mich</span>');
        w.type = 'button'; w.setAttribute('aria-label', 'Staubfleck mit der Aufschrift Wasch mich. Zum Wegwischen klicken.');
        w.addEventListener('click', () => {
          w.classList.add('is-wiped');
          setTimeout(() => { w.remove(); toast('Danke! Soll Ihr Auto auch so sauber werden? 079 888 45 63'); }, 600);
        });
        document.body.appendChild(w);
        requestAnimationFrame(() => w.classList.add('is-in'));
      }, 45000);
    }
  } catch (_) { /* sessionStorage gesperrt */ }

  const animate = (dur, fn, done) => {
    if (reduce) { fn(1); done && done(); return () => {}; }
    let start = null, stop = false;
    const step = t => {
      if (stop) return;
      if (start === null) start = t;
      const p = Math.min(1, (t - start) / dur);
      fn(p);
      if (p < 1) requestAnimationFrame(step); else done && done();
    };
    requestAnimationFrame(step);
    return () => { stop = true; };
  };
  const easeIO = t => t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;

  // ---------------------------------------------------------------
  // Soundeffekte, im Browser erzeugt (keine Dateien):
  // Wasser-Hochdruck, Schaumkanone, Staubsauger, Poliermaschine.
  // Nur nach einem Klick, mit Schalter "Ton an/aus".
  // ---------------------------------------------------------------
  const SFX = (() => {
    let muted = false;
    try { muted = localStorage.getItem('uno-sound') === 'off'; } catch (_) {}
    let noiseBuf = null;
    const VOL = 0.22;
    const ac = () => (audio = audio || new (window.AudioContext || window.webkitAudioContext)());
    const noiseSrc = c => {
      if (!noiseBuf) {
        noiseBuf = c.createBuffer(1, c.sampleRate * 2, c.sampleRate);
        const d = noiseBuf.getChannelData(0);
        for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
      }
      const s = c.createBufferSource(); s.buffer = noiseBuf; s.loop = true; return s;
    };

    // ms = Dauer; 0 = läuft, bis stop() aufgerufen wird
    const play = (kind, ms) => {
      if (muted || reduce) return () => {};
      try {
        const c = ac(); if (c.state === 'suspended') c.resume();
        const t0 = c.currentTime + 0.02, dur = ms / 1000;
        const out = c.createGain();
        out.gain.setValueAtTime(0, t0); out.gain.linearRampToValueAtTime(VOL, t0 + 0.18);
        if (ms) { out.gain.setValueAtTime(VOL, t0 + dur - 0.35); out.gain.linearRampToValueAtTime(0, t0 + dur); }
        out.connect(c.destination);
        const srcs = [];
        const osc = (type, f) => { const o = c.createOscillator(); o.type = type; o.frequency.value = f; srcs.push(o); return o; };
        const flt = (type, f, q = 1) => { const b = c.createBiquadFilter(); b.type = type; b.frequency.value = f; b.Q.value = q; return b; };
        const amp = v => { const g = c.createGain(); g.gain.value = v; return g; };
        const noise = () => { const n = noiseSrc(c); srcs.push(n); return n; };
        // Motor hochfahren und (bei fester Dauer) wieder runter
        const motor = (o, lo, hi) => {
          o.frequency.setValueAtTime(lo, t0); o.frequency.exponentialRampToValueAtTime(hi, t0 + 0.55);
          if (ms) { o.frequency.setValueAtTime(hi, t0 + dur - 0.4); o.frequency.exponentialRampToValueAtTime(lo, t0 + dur); }
        };

        if (kind === 'water' || kind === 'foam') {
          // Hochdruckstrahl: gefiltertes Rauschen, das leicht flattert; dazu Pumpe
          const bp = flt('bandpass', kind === 'foam' ? 2800 : 1700, 0.55);
          noise().connect(flt('highpass', 350)).connect(bp).connect(amp(kind === 'foam' ? 0.9 : 1.3)).connect(out);
          const lfo = osc('sine', kind === 'foam' ? 4 : 11); lfo.connect(amp(kind === 'foam' ? 600 : 350)).connect(bp.frequency);
          const pump = osc('sawtooth', 52); motor(pump, 30, 52);
          pump.connect(flt('lowpass', 180)).connect(amp(kind === 'foam' ? 0.2 : 0.4)).connect(out);
          if (kind === 'foam') {
            // Schaum: zusätzliches weiches Zischen
            noise().connect(flt('highpass', 5000)).connect(amp(0.35)).connect(out);
          }
        }

        if (kind === 'vacuum') {
          // Staubsauger: hoher Motorton + Luftrauschen
          const m = osc('sawtooth', 190); motor(m, 70, 190);
          const m2 = osc('square', 380); motor(m2, 140, 380);
          const lp = flt('lowpass', 1300);
          m.connect(lp); m2.connect(amp(0.12)).connect(lp);
          lp.connect(amp(0.3)).connect(out);
          noise().connect(flt('bandpass', 950, 0.7)).connect(amp(1.1)).connect(out);
        }

        if (kind === 'polish') {
          // Poliermaschine: tiefer Motor, der im Rhythmus der Exzenterbewegung schwankt
          const m = osc('sawtooth', 96); motor(m, 35, 96);
          const wob = amp(0.5);
          const lfo = osc('sine', 6.5); lfo.connect(amp(0.28)).connect(wob.gain);
          m.connect(flt('lowpass', 650)).connect(wob).connect(out);
          noise().connect(flt('bandpass', 2600, 1.1)).connect(amp(0.3)).connect(out);
        }

        srcs.forEach(s => s.start(t0));
        if (ms) srcs.forEach(s => s.stop(t0 + dur + 0.05));
        let stopped = false;
        return (fade = 0.3) => {
          if (stopped) return; stopped = true;
          const t = c.currentTime;
          out.gain.cancelScheduledValues(t); out.gain.setValueAtTime(out.gain.value, t); out.gain.linearRampToValueAtTime(0, t + fade);
          srcs.forEach(s => { try { s.stop(t + fade + 0.05); } catch (_) {} });
        };
      } catch (_) { return () => {}; }
    };

    return {
      play,
      get muted() { return muted; },
      set muted(v) { muted = v; try { localStorage.setItem('uno-sound', v ? 'off' : 'on'); } catch (_) {} }
    };
  })();

  // Schalter "Ton an/aus"
  const ICON_ON = '<svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path fill="currentColor" d="M4 9v6h4l5 4V5L8 9H4z"/><path d="M16 8.5a5 5 0 0 1 0 7M18.5 6a8.5 8.5 0 0 1 0 12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>';
  const ICON_OFF = '<svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path fill="currentColor" d="M4 9v6h4l5 4V5L8 9H4z"/><path d="M16.5 9.5l5 5m0-5l-5 5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>';
  $$('.sound-toggle').forEach(b => {
    const show = () => {
      b.innerHTML = `${SFX.muted ? ICON_OFF : ICON_ON}<span>${SFX.muted ? 'Ton aus' : 'Ton an'}</span>`;
      b.setAttribute('aria-pressed', String(!SFX.muted));
    };
    b.hidden = reduce;
    b.addEventListener('click', () => { SFX.muted = !SFX.muted; $$('.sound-toggle').forEach(x => x.dispatchEvent(new Event('sync'))); });
    b.addEventListener('sync', show);
    show();
  });

  const process = $('.process');
  if (process && $('.scene', process)) {
    const media = $('.process__media', process);
    const scenes = $$('.scene', process);

    const setup = scene => {
      const kind = scene.dataset.scene;
      const img = $('.scene__img', scene);
      const btn = $('.scene__btn', scene), doneEl = $('.scene__done', scene);
      const dirt = $('.scene__dirt', scene), foam = $('.scene__foam', scene);
      const dull = $('.scene__dull', scene), glint = $('.scene__glint', scene);
      const ctxOf = c => c && c.getContext('2d');
      const dctx = ctxOf(dirt), fctx = ctxOf(foam), uctx = ctxOf(dull), gctx = ctxOf(glint);
      let state = 'idle', cancel = () => {}, dpr = 1, manual = null, snd = () => {}, tex = null, base = 1;

      const label = (txt, done) => { btn.textContent = txt; btn.classList.toggle('is-again', !!done); };
      const finish = msg => { snd(); state = 'done'; doneEl.textContent = msg; scene.classList.add('is-done'); label('Nochmal', true); };
      const sizeCanvases = () => { [dirt, foam, dull, glint].forEach(c => { if (c) dpr = fitCanvas(c, scene); }); };
      // Rahmen des Autos in Canvas-Pixeln
      const carBox = c => { const m = carMask(img, c.width, c.height); return m ? m.box : fullBox(c.width, c.height); };

      // Ausgangszustand jeder Szene
      const reset = () => {
        cancel(); snd(0.1); state = 'idle'; doneEl.textContent = ''; scene.classList.remove('is-done', 'is-running');
        label(btn.dataset.label);
        sizeCanvases();
        if (kind === 'foam' || kind === 'wash') {
          paintDirt(dctx, dirt.width, dirt.height, 1.0, { seed: 31, img });
          tex = foamTexture(foam.width, foam.height, 4, dpr, img);
        }
        if (kind === 'foam') {
          dirt.style.opacity = 1;
          fctx.clearRect(0, 0, foam.width, foam.height); foam.style.opacity = 1;
        }
        if (kind === 'wash') {
          dirt.style.opacity = .35;
          paintFoam(fctx, foam.width, foam.height, 1, { img, tex, seed: 4, scale: dpr }); foam.style.opacity = 1;
          base = coverage(fctx) || 1;
          $('.scene__mitt', scene).style.opacity = 0;
        }
        if (kind === 'inside') scene.style.setProperty('--p', '0%');
        if (kind === 'polish') {
          paintDull(uctx, dull.width, dull.height, img); dull.style.opacity = 1;
          gctx.clearRect(0, 0, glint.width, glint.height);
          $('.scene__pad', scene).style.opacity = 0;
        }
      };

      const run = () => {
        if (state === 'running') return;
        if (state === 'done') { reset(); return; }
        state = 'running'; scene.classList.add('is-running'); label('Läuft …');

        if (kind === 'foam') {
          snd = SFX.play('foam', 2400);
          cancel = animate(2400, p => {
            paintFoam(fctx, foam.width, foam.height, easeIO(p), { img, tex, seed: 4, scale: dpr });
            dirt.style.opacity = 1 - p * 0.75;
          }, () => finish('Schmutz gelöst. Ohne einen Kratzer.'));
        }

        if (kind === 'wash') {
          const m = $('.scene__mitt', scene);
          const W = foam.width, box = carBox(foam), bw = box.r - box.l, bh = box.b - box.t;
          const rad = Math.max(bh * 0.2, W * 0.05), rows = 4;
          let last = null;
          m.style.opacity = 1;
          snd(0.05); snd = SFX.play('water', 3000);
          cancel = animate(3000, p => {
            const row = Math.min(rows - 1, Math.floor(p * rows)), q = p * rows - row;
            const xr = row % 2 ? 1 - q : q;
            const x = box.l + (0.02 + xr * 0.96) * bw;
            const y = box.t + (0.14 + row * 0.25 + Math.sin(q * Math.PI * 2) * 0.04) * bh;
            softErase([fctx, dctx], last ? last.x : x, last ? last.y : y, x, y, rad);
            last = { x, y };
            m.style.transform = `translate(${x / dpr}px, ${y / dpr}px) rotate(${Math.sin(p * 30) * 10 - 8}deg)`;
          }, () => {
            m.style.opacity = 0; foam.style.opacity = 0; dirt.style.opacity = 0;
            finish('Blitzsauber. Ohne eine einzige Bürste.');
          });
        }

        if (kind === 'inside') {
          snd = SFX.play('vacuum', 2400);
          cancel = animate(2400, p => scene.style.setProperty('--p', `${easeIO(p) * 100}%`),
            () => finish('Krümel, Sand und Staub: weg.'));
        }

        if (kind === 'polish') {
          const pad = $('.scene__pad', scene);
          const W = dull.width, H = dull.height, box = carBox(dull);
          pad.style.opacity = 1;
          snd = SFX.play('polish', 2600);
          cancel = animate(2600, p => {
            const a = p * Math.PI * 6;
            const fx = 0.5 + Math.cos(a) * 0.3 * (0.7 + p * 0.3), fy = 0.4 + Math.sin(a * 1.4) * 0.22;
            pad.style.left = `${(box.l + fx * (box.r - box.l)) / W * 100}%`;
            pad.style.top = `${(box.t + fy * (box.b - box.t)) / H * 100}%`;
            dull.style.opacity = String(1 - easeIO(p));
          }, () => {
            pad.style.opacity = 0;
            cancel = animate(1300, q => paintGlint(gctx, glint.width, glint.height, img, q),
              () => finish('Tiefer Glanz. Versiegelt und geschützt.'));
          });
        }
      };

      btn.addEventListener('click', run);

      // Handwäsche auch selbst mit Finger oder Maus
      if (kind === 'wash') {
        let down = false, moves = 0;
        const pos = e => { const r = foam.getBoundingClientRect(); return { x: (e.clientX - r.left) * dpr, y: (e.clientY - r.top) * dpr }; };
        foam.addEventListener('pointerdown', e => {
          if (state !== 'idle' && state !== 'manual') return;
          state = 'manual'; down = true; manual = null;
          try { foam.setPointerCapture(e.pointerId); } catch (_) {}
          label('Weiter so …'); snd(0.05); snd = SFX.play('water', 0);
        });
        foam.addEventListener('pointermove', e => {
          if (!down) return;
          const p = pos(e), rad = Math.max(foam.width, foam.height) * 0.06;
          softErase([fctx, dctx], manual ? manual.x : p.x, manual ? manual.y : p.y, p.x, p.y, rad); manual = p;
          if (++moves % 15 === 0 && coverage(fctx) / base < 0.25) {
            down = false; foam.style.opacity = 0; dirt.style.opacity = 0; finish('Sauber gewaschen. Sie hätten Talent.');
          }
        });
        const up = () => { down = false; manual = null; if (state === 'manual') snd(); };
        foam.addEventListener('pointerup', up); foam.addEventListener('pointercancel', up);
      }

      scene._resize = () => { if (state !== 'running') reset(); };
      whenLoaded(img, reset);
    };

    // Handy: Szenen direkt unter den jeweiligen Schritt setzen; Computer: in die mitlaufende Bildfläche
    const mq = window.matchMedia('(max-width: 820px)');
    const place = () => {
      scenes.forEach(sc => {
        const li = $(`.step[data-step="${sc.dataset.step}"]`, process);
        if (mq.matches && sc.parentElement !== li) li.appendChild(sc);
        if (!mq.matches && sc.parentElement !== media) media.insertBefore(sc, $('.process__count', media));
      });
      requestAnimationFrame(() => scenes.forEach(sc => sc._resize && sc._resize()));
    };
    scenes.forEach(setup);
    place();
    mq.addEventListener ? mq.addEventListener('change', place) : mq.addListener(place);
    let rt; window.addEventListener('resize', () => { clearTimeout(rt); rt = setTimeout(() => scenes.forEach(sc => sc._resize && sc._resize()), 250); });
  }
})();
