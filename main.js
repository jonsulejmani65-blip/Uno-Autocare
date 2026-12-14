// Uno Autocare: Grundfunktionen. Jede Funktion prüft zuerst, ob ihr Element existiert.
(() => {
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const BASE = window.UNO_BASE !== undefined ? window.UNO_BASE : '/';
  const path = document.documentElement.dataset.path || location.pathname;
  const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
  const ease = t => t * t * (3 - 2 * t);

  // Aktiver Menüpunkt
  $$('.nav__links > .dd > .dd__btn, .nav__links > .nav__link').forEach(a => {
    const sect = (a.dataset.sect = a.textContent.trim().toLowerCase());
    if (path.startsWith(`/${sect}/`)) a.classList.add('is-active');
  });

  // Navigation: Hintergrund beim Scrollen, Handy-Menü
  const nav = $('#nav');
  const onNav = () => nav && nav.classList.toggle('is-scrolled', scrollY > 10);
  addEventListener('scroll', onNav, { passive: true }); onNav();
  const burger = $('.nav__burger'), mm = $('#mm');
  if (burger && mm) {
    burger.addEventListener('click', () => {
      const open = burger.getAttribute('aria-expanded') !== 'true';
      burger.setAttribute('aria-expanded', open); mm.hidden = !open;
      document.documentElement.classList.toggle('is-menu', open);
    });
    $$('a', mm).forEach(a => a.addEventListener('click', () => { burger.setAttribute('aria-expanded', 'false'); mm.hidden = true; document.documentElement.classList.remove('is-menu'); }));
  }

  // Einblenden beim Scrollen
  const reveals = $$('.reveal');
  if ('IntersectionObserver' in window && !reduce) {
    const io = new IntersectionObserver(es => es.forEach(e => { if (e.isIntersecting) { e.target.classList.add('is-in'); io.unobserve(e.target); } }), { rootMargin: '0px 0px -8% 0px' });
    reveals.forEach(r => io.observe(r));
  } else reveals.forEach(r => r.classList.add('is-in'));

  // Statement: Wörter leuchten nacheinander auf
  const words = $('[data-words]');
  if (words) {
    words.innerHTML = words.textContent.trim().split(/\s+/).map(w => `<span>${w}</span>`).join(' ');
    const spans = $$('span', words);
    const lightWords = () => {
      const r = words.getBoundingClientRect();
      const p = clamp((innerHeight * 0.85 - r.top) / (r.height + innerHeight * 0.45));
      const n = Math.round(p * spans.length);
      spans.forEach((s, i) => s.classList.toggle('is-lit', reduce || i < n));
    };
    addEventListener('scroll', lightWords, { passive: true }); lightWords();
  }

  // Ablauf: die Szene zum Schritt in der Bildschirmmitte zeigen
  const process = $('.process');
  if (process) {
    const steps = $$('.step', process), num = $('#step-num');
    const imgs = $$('.scene');
    const setStep = i => {
      steps.forEach((s, k) => s.classList.toggle('is-active', k === i));
      imgs.forEach(s => s.classList.toggle('is-active', +s.dataset.step === i));
      if (num) num.textContent = `0${i + 1}`;
    };
    const onSteps = () => {
      const mid = innerHeight * 0.5;
      let best = 0, dist = Infinity;
      steps.forEach((s, i) => { const r = s.getBoundingClientRect(); const d = Math.abs(r.top + r.height / 2 - mid); if (d < dist) { dist = d; best = i; } });
      setStep(best);
    };
    addEventListener('scroll', onSteps, { passive: true }); onSteps();
  }

  // Hero der Startseite: Video als Bildsequenz, gesteuert durch Scrollen
  const scrolly = $('.scrolly');
  if (scrolly) {
    const canvas = $('#hero-canvas'), ctx = canvas.getContext('2d');
    const frameEl = $('#hero-frame'), bar = $('#hero-bar');
    const chapters = $$('.chapter', scrolly);
    // Hochformat (Handy): schmaler Ausschnitt, jedes 2. Bild. Querformat: 220 Bilder in voller Breite.
    // Nur echte Handys im Hochformat bekommen den schmalen Ausschnitt. Am Computer immer das ganze Video.
    const portrait = window.matchMedia('(pointer: coarse) and (max-width: 700px) and (max-aspect-ratio: 1/1)').matches;
    const FRAMES = portrait ? 110 : 220;
    const END = FRAMES - 1;                              // ganzes Video bis zum Ende: Auto fährt aus der Halle
    const STILL = Math.round(160 / 219 * END);          // Standbild bei reduzierter Bewegung: Auto im goldenen Licht
    const SEQ_V = 4;
    const pad = i => String(i).padStart(3, '0');
    const src = i => portrait ? `${BASE}assets/seq-m/m_${pad(i)}.webp?v=${SEQ_V}` : `${BASE}assets/seq/seq_${pad(i)}.webp?v=${SEQ_V}`;
    const images = new Array(FRAMES);
    let cw = 0, ch = 0, current = -1, smooth = 0, target = 0, raf = 0;

    const sizeCanvas = () => {
      const dpr = Math.min(devicePixelRatio || 1, 2);
      cw = canvas.clientWidth; ch = canvas.clientHeight;
      canvas.width = Math.round(cw * dpr); canvas.height = Math.round(ch * dpr);
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      current = -1;
    };
    const paint = (img) => {
      // Bild füllen, aber nie mehr als ~15 % der Breite abschneiden (sonst wirkt es gezoomt).
      const iw = img.naturalWidth, ih = img.naturalHeight;
      const s = portrait ? Math.max(cw / iw, ch / ih) : Math.min(Math.max(cw / iw, ch / ih), (cw / iw) * 1.18);
      const w = iw * s, hgt = ih * s;
      const x = (cw - w) / 2, y = (ch - hgt) / 2;
      ctx.fillStyle = '#000'; ctx.fillRect(0, 0, cw, ch);
      ctx.drawImage(img, x, y, w, hgt);
      if (y > 1) {   // schmales Fenster: weiche Übergänge statt harter Kanten oben und unten
        const f = Math.min(90, hgt * 0.18);
        let g = ctx.createLinearGradient(0, y, 0, y + f); g.addColorStop(0, '#000'); g.addColorStop(1, 'rgba(0,0,0,0)');
        ctx.fillStyle = g; ctx.fillRect(0, y - 1, cw, f + 1);
        g = ctx.createLinearGradient(0, y + hgt - f, 0, y + hgt); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, '#000');
        ctx.fillStyle = g; ctx.fillRect(0, y + hgt - f, cw, f + 1);
      }
    };
    const draw = i => {
      i = Math.round(clamp(i, 0, END));
      let k = i;
      while (k > 0 && !(images[k] && images[k].complete && images[k].naturalWidth)) k--;   // nächstes geladenes Bild davor
      const img = images[k];
      if (!img || !img.naturalWidth || k === current) return;
      current = k; paint(img);
    };
    const progress = () => {
      const r = scrolly.getBoundingClientRect();
      return clamp(-r.top / (scrolly.offsetHeight - innerHeight));
    };
    const chaptersAt = p => {
      chapters.forEach(c => {
        const from = +c.dataset.from, to = +c.dataset.to, len = to - from, fade = Math.min(0.05, len * 0.3);
        const inT = from <= 0 ? 1 : clamp((p - from) / fade);
        const outT = to >= 1 ? 1 : clamp((to - p) / fade);
        const t = Math.min(inT, outT);
        c.style.opacity = t;
        c.style.transform = `translate3d(0, ${(1 - t) * 24}px, ${(1 - t) * -60}px)`;
        c.style.filter = t < 1 ? `blur(${(1 - t) * 6}px)` : 'none';
        c.classList.toggle('is-on', t > 0.5);
      });
    };
    const tick = () => {
      smooth += (target - smooth) * 0.18;
      if (Math.abs(target - smooth) < 0.0005) smooth = target;
      draw(Math.round(clamp(smooth / 0.92) * END));
      frameEl.style.transform = `scale(${1 + ease(smooth) * 0.03})`;
      chaptersAt(smooth);
      if (bar) bar.style.transform = `scaleX(${smooth})`;
      scrolly.classList.toggle('is-started', smooth > 0.02);
      raf = smooth !== target ? requestAnimationFrame(tick) : 0;
    };
    const onScroll = () => { target = progress(); if (!raf) raf = requestAnimationFrame(tick); };

    const loadFrames = () => {
      const order = [];
      const gap = portrait ? 4 : 8;
      for (let i = 0; i <= END; i += gap) order.push(i);
      order.push(END);
      for (let i = 0; i <= END; i++) if (i % gap) order.push(i);
      let next = 0;
      const one = () => {
        if (next >= order.length) return;
        const i = order[next++];
        if (images[i]) return one();
        const img = new Image();
        img.decoding = 'async';
        img.onload = img.onerror = () => { if (Math.abs(i - Math.round(clamp(smooth / 0.92) * END)) < gap) { current = -1; draw(Math.round(clamp(smooth / 0.92) * END)); } one(); };
        img.src = src(i); images[i] = img;
      };
      for (let k = 0; k < 6; k++) one();
    };

    addEventListener('resize', () => { sizeCanvas(); draw(Math.round(clamp(smooth / 0.92) * END)); });
    const first = new Image();
    if (reduce) {
      scrolly.classList.add('is-static');
      first.onload = () => { images[STILL] = first; sizeCanvas(); current = -1; draw(STILL); chaptersAt(1); };
      first.src = src(STILL);
    } else {
      first.onload = () => { images[0] = first; sizeCanvas(); onScroll(); loadFrames(); };
      first.src = src(0);
      addEventListener('scroll', onScroll, { passive: true });
    }
  }

  // Vorher/Nachher-Regler
  $$('.ba__stage').forEach(stage => {
    const range = stage.querySelector('.ba__range');
    range.addEventListener('input', () => stage.style.setProperty('--pos', range.value + '%'));
  });

  // Kontaktformular: Leistung aus ?leistung= vorwählen, Versand an senden.php, sonst E-Mail-Programm
  const form = $('#contact-form');
  if (form) {
    const note = $('#form-note');
    const want = new URLSearchParams(location.search).get('leistung');
    if (want) [...form.elements.service.options].forEach(o => { if (o.text === want) o.selected = true; });
    if (form.elements.t) form.elements.t.value = Date.now();
    const btn = $('button[type=submit]', form);
    form.addEventListener('submit', async ev => {
      ev.preventDefault();
      if (btn.disabled) return;
      const d = Object.fromEntries(new FormData(form));
      if (!d.name.trim() || !d.phone.trim()) { note.textContent = 'Bitte Name und Telefon angeben, damit wir Sie erreichen.'; (d.name.trim() ? form.elements.phone : form.elements.name).focus(); return; }
      const lines = [`Name: ${d.name}`, `Telefon: ${d.phone}`, `Ort: ${d.ort}`, `Fahrzeug: ${d.car}`, `Leistung: ${d.service}`, '', d.msg];
      const subject = `Offerte: ${d.service}`;
      const viaMail = () => {
        window.location.href = `mailto:unoautocare@gmail.com?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(lines.join('\n'))}`;
        note.textContent = 'Ihr E-Mail-Programm öffnet sich mit der fertigen Anfrage. Oder rufen Sie an: 079 888 45 63.';
      };
      btn.disabled = true; btn.textContent = 'Wird gesendet …'; note.textContent = '';
      try {
        const res = await fetch(`${BASE}senden.php`, { method: 'POST', body: new FormData(form), headers: { Accept: 'application/json' } });
        const out = await res.json();             // kein PHP auf dem Server -> Fehler -> E-Mail-Programm
        if (out.ok) {
          form.reset(); form.classList.add('is-sent');
          btn.textContent = 'Gesendet ✓';
          note.textContent = 'Danke! Ihre Anfrage ist bei uns angekommen. Wir melden uns in der Regel am gleichen Arbeitstag.';
          return;
        }
        if (res.status === 422) { note.textContent = out.error; btn.disabled = false; btn.textContent = 'Anfrage senden'; return; }
        throw new Error(out.error);
      } catch (_) {
        viaMail();
      }
      btn.disabled = false; btn.textContent = 'Anfrage senden';
    });
  }

  // Mobiler Anruf-Button: ausblenden über Hero, Kontakt, Schlussband und Footer
  const callbar = $('#callbar');
  if (callbar) {
    const hide = $$('#hero, .kontakt, #ctaband, #footer');
    const state = new Map();
    const update = () => callbar.classList.toggle('is-hidden', [...state.values()].some(Boolean));
    if ('IntersectionObserver' in window) {
      const io = new IntersectionObserver(es => { es.forEach(e => state.set(e.target, e.isIntersecting)); update(); });
      hide.forEach(el => io.observe(el));
    }
  }
})();
