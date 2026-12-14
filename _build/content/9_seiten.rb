# Startseite, Übersichten, Kontakt, Rechtliches
build_leistungen_pages
build_kunden_pages
build_standorte_pages

# ---------------------------------------------------------------- Startseite
home_faqs = [
  ['Was macht Uno Autocare?', 'Uno Autocare ist eine Autoaufbereitung in Recherswil SO. Wir reinigen, polieren und versiegeln Autos innen und aussen in Handarbeit.'],
  ['Wo befindet sich Uno Autocare?', "An der #{BIZ[:street]} in #{BIZ[:zip]} #{BIZ[:city]} im Kanton Solothurn. Unsere Kundinnen und Kunden kommen aus Recherswil, Solothurn, Zuchwil, Biberist, Derendingen, Gerlafingen und Umgebung."],
  ['Was kostet eine Autoaufbereitung?', 'Der Preis richtet sich nach Fahrzeuggrösse, Zustand und gewünschter Leistung. Sie erhalten vorab eine klare Offerte.'],
  ['Wann haben Sie geöffnet?', "#{BIZ[:hours_long]}. Termine nach Vereinbarung."],
  ['Arbeiten Sie auch für Garagen und Firmen?', 'Ja. Wir bereiten Occasionen für Garagen auf und pflegen Firmenautos und kleine Flotten. Ablauf und Umfang besprechen wir persönlich.']
]

chapters = [
  { from: 0, to: 0.22, cls: 'chapter--intro', html: %(<p class="eyebrow eyebrow--gold">Autoaufbereitung in Recherswil SO · Region Solothurn</p><h1 class="h-hero">Wir bringen Ihr<br>Auto in Form.</h1>) },
  { from: 0.29, to: 0.40, cls: 'chapter--right', html: %(<p class="display">Erst der Schaum.</p><p class="chapter__sub">Aktivschaum löst Schmutz und Insekten, bevor ein Handschuh den Lack berührt.</p>) },
  { from: 0.42, to: 0.52, cls: 'chapter--left', html: %(<p class="display">Dann die Handarbeit.</p><p class="chapter__sub">Keine Bürsten, keine Abkürzungen. Jede Fläche einzeln, bis alles sauber ist.</p>) },
  { from: 0.56, to: 0.66, cls: 'chapter--right', html: %(<p class="display">Und dann: Licht.</p><p class="chapter__sub">Politur und Versiegelung bringen Tiefe und Glanz zurück.</p>) },
  { from: 0.68, to: 1.01, cls: 'chapter--final', html: %(<p class="eyebrow eyebrow--gold">Uno Autocare</p><p class="display">Glanz, der bleibt.</p><p class="chapter__sub">Innen und aussen aufbereitet, Detail für Detail. Für Autobesitzer aus Recherswil, Solothurn und Umgebung.</p><div class="hero__ctas"><a class="pill pill--gold" href="/kontakt/">Offerte anfragen</a><a class="pill pill--capsule" href="tel:#{BIZ[:tel]}">Jetzt anrufen</a></div>) }
]
hero = <<~HTML
  <section class="scrolly" id="hero" aria-label="Uno Autocare: vom Schaum zum Glanz">
    <div class="scrolly__sticky">
      <div class="scrolly__frame" id="hero-frame"><canvas id="hero-canvas" aria-hidden="true"></canvas></div>
      <div class="scrolly__shade" aria-hidden="true"></div>
      <div class="wrap scrolly__chapters">
        #{chapters.map { |c| %(<div class="chapter #{c[:cls]}" data-from="#{c[:from]}" data-to="#{c[:to]}">#{c[:html]}</div>) }.join("\n      ")}
      </div>
      <div class="scrolly__hint" aria-hidden="true"><span></span>Scrollen</div>
      <div class="scrolly__progress" aria-hidden="true"><span id="hero-bar"></span></div>
    </div>
  </section>
HTML

steps = [
  ['Vorwäsche & Schaum', 'Aktivschaum löst Schmutz, Insekten und Strassenfilm, bevor ein Handschuh den Lack berührt. So entstehen keine neuen Kratzer.'],
  ['Handwäsche & Spülen', 'Sorgfältige Handwäsche statt Bürsten. Felgen und Scheiben inklusive. Danach wird gründlich gespült und schonend getrocknet.'],
  ['Innenraum & Details', 'Sitze, Teppiche, Cockpit und Himmel bei der Innenreinigung. Dazu Fugen, Lüftungsgitter und all die Stellen, die bei einer Schnellwäsche niemand sieht.'],
  ['Polieren & Versiegeln', 'Politur bringt Tiefe und Glanz zurück, die Versiegelung schützt Lack und Kunststoff. Erst dann bekommen Sie den Schlüssel zurück.']
]
process = <<~HTML
  <section class="block process" id="ablauf">
    <div class="wrap">
      <header class="section-head reveal">
        <p class="eyebrow eyebrow--gold">So arbeiten wir</p>
        <h2 class="h-xl">Vier Schritte.<br><span class="muted">Keiner davon im Schnelldurchgang.</span></h2>
        <p class="process__hint">Drücken Sie auf die Bilder und schauen Sie zu. <button class="sound-toggle" type="button" hidden>Ton an</button></p>
      </header>
      <div class="process__grid">
        <div class="process__media">
          <div class="scene scene--foam is-active" data-step="0" data-scene="foam">
            <img class="scene__img" src="/assets/img/mercedes-cls-schwarz-glanz.jpg" alt="Verschmutztes schwarzes Auto vor der Vorwäsche">
            <canvas class="scene__dirt" aria-hidden="true"></canvas>
            <canvas class="scene__foam" aria-hidden="true"></canvas>
            <div class="scene__bar"><button class="scene__btn" type="button" data-label="Einschäumen">Einschäumen</button><p class="scene__done" aria-live="polite"></p></div>
          </div>
          <div class="scene scene--wash" data-step="1" data-scene="wash">
            <img class="scene__img" src="/assets/img/mercedes-cls-schwarz-glanz.jpg" alt="Eingeschäumtes Auto bei der Handwäsche">
            <canvas class="scene__dirt" aria-hidden="true"></canvas>
            <canvas class="scene__foam" aria-hidden="true"></canvas>
            <span class="scene__mitt" aria-hidden="true"></span>
            <div class="scene__bar"><button class="scene__btn" type="button" data-label="Von Hand waschen">Von Hand waschen</button><p class="scene__done" aria-live="polite"></p></div>
          </div>
          <div class="scene scene--inside" data-step="2" data-scene="inside">
            <img class="scene__img" src="/assets/img/innenraum-nachher-fahrerseite.jpg" alt="Fussraum Fahrerseite nach der Innenreinigung">
            <img class="scene__img scene__before" src="/assets/img/innenraum-vorher-fahrerseite.jpg" alt="Fussraum Fahrerseite vor der Innenreinigung">
            <span class="scene__vac" aria-hidden="true"></span>
            <div class="scene__bar"><button class="scene__btn" type="button" data-label="Innenraum reinigen">Innenraum reinigen</button><p class="scene__done" aria-live="polite"></p></div>
          </div>
          <div class="scene scene--polish" data-step="3" data-scene="polish">
            <img class="scene__img" src="/assets/img/mercedes-cls55-schwarz.jpg" alt="Schwarzer Mercedes beim Polieren und Versiegeln">
            <canvas class="scene__dull" aria-hidden="true"></canvas>
            <span class="scene__pad" aria-hidden="true"></span>
            <canvas class="scene__glint" aria-hidden="true"></canvas>
            <div class="scene__bar"><button class="scene__btn" type="button" data-label="Polieren">Polieren</button><p class="scene__done" aria-live="polite"></p></div>
          </div>
          <div class="process__count" aria-hidden="true"><span id="step-num">01</span> / 04</div>
        </div>
        <ol class="process__steps">
          #{steps.each_with_index.map { |(t, d), i| %(<li class="step#{i.zero? ? ' is-active' : ''}" data-step="#{i}"><span class="step__n">0#{i + 1}</span><h3>#{h t}</h3><p>#{h d}</p></li>) }.join("\n        ")}
        </ol>
      </div>
    </div>
  </section>
HTML

others = LEISTUNGEN.reject { |l| l[:slug] == 'komplettaufbereitung' }
bento = <<~HTML
  <div class="bento">
    <a class="tile tile--big reveal" href="/leistungen/komplettaufbereitung/">
      <img src="/assets/img/autoaufbereitung-glanz.jpg" alt="Komplett aufbereitetes Auto glänzt im goldenen Licht der Halle" loading="lazy">
      <span class="tile__body"><span class="tile__title">Komplettaufbereitung</span><span class="tile__text">#{h leistung_by('komplettaufbereitung')[:short]}</span><span class="link">Mehr erfahren ›</span></span>
    </a>
    #{others.map { |l| %(<a class="tile reveal" href="/leistungen/#{l[:slug]}/"><span class="tile__title">#{h l[:name]}</span><span class="tile__text">#{h l[:short]}</span><span class="link">Mehr erfahren ›</span></a>) }.join("\n  ")}
    <a class="tile tile--gold reveal" href="#pflege-check"><span class="tile__title">Nicht sicher, was Ihr Auto braucht?</span><span class="tile__text">Machen Sie den Pflege-Check: drei Fragen, eine ehrliche Empfehlung.</span><span class="pill pill--gold">Zum Pflege-Check</span></a>
  </div>
HTML

kunden_cards = cards_html(KUNDEN.map { |k| { title: k[:name], text: k[:short], href: "/kunden/#{k[:slug]}/", img: k[:img], alt: k[:alt] } }, 'cards--3')

home = <<~HTML
  #{hero}

  <section class="block statement">
    <div class="wrap">
      <p class="statement__text" data-words>Ihr Auto verdient mehr als eine Standardreinigung. Es verdient Zeit, Sorgfalt und jemanden, der jedes Detail sieht.</p>
    </div>
  </section>

  #{process}

  <section class="block services" id="leistungen">
    <div class="wrap">
      <header class="section-head section-head--split reveal">
        <div><p class="eyebrow eyebrow--gold">Leistungen</p><h2 class="h-xl">Alles, was Ihr Auto wieder strahlen lässt.</h2></div>
        <p class="section-head__aside">Jedes Fahrzeug ist anders. Deshalb richtet sich der Preis nach Fahrzeuggrösse und Aufwand. Sie erhalten eine klare Offerte, bevor wir anfangen.</p>
      </header>
      #{bento}
    </div>
  </section>

  <section class="block">
    <div class="wrap">
      <header class="section-head reveal"><p class="eyebrow eyebrow--gold">Kunden</p><h2 class="h-xl">Für wen wir arbeiten.</h2></header>
      #{kunden_cards}
    </div>
  </section>

  #{before_after_html}

  #{wipe_html}

  <section class="compare band">
    <div class="wrap">
      <header class="section-head section-head--center reveal">
        <p class="eyebrow eyebrow--gold">Der Unterschied</p>
        <h2 class="h-xl">Waschstrasse oder Handarbeit?</h2>
      </header>
      <div class="compare__grid reveal">
        <div class="compare__col compare__col--light">
          <h3>Schnellwäsche</h3>
          <ul><li>Rotierende Bürsten auf dem Lack</li><li>Ein Programm für jedes Auto</li><li>Fertig in wenigen Minuten</li><li>Innenraum bleibt, wie er ist</li></ul>
        </div>
        <div class="compare__col compare__col--uno">
          <h3>Uno Autocare</h3>
          <ul><li>Präzise Handarbeit, Schritt für Schritt</li><li>Abgestimmt auf Ihr Fahrzeug</li><li>So viel Zeit, wie das Detail braucht</li><li>Innen und aussen wie frisch</li></ul>
          <a class="pill pill--gold" href="/kontakt/">Offerte anfragen</a>
        </div>
      </div>
    </div>
  </section>

  <section class="block why">
    <div class="wrap">
      <header class="section-head reveal"><p class="eyebrow eyebrow--gold">Warum Uno Autocare</p><h2 class="h-xl">Vier Versprechen.<br><span class="muted">An jedem Auto.</span></h2></header>
      <div class="why__grid">
        <div class="feature reveal"><h3>Qualität</h3><p>Professionelle Produkte und Werkzeuge, sorgfältig eingesetzt. Kein Auto verlässt die Halle, bevor es stimmt.</p></div>
        <div class="feature reveal"><h3>Massarbeit</h3><p>Wir richten uns nach Ihrem Fahrzeug und Ihren Wünschen, nicht nach einem Standardprogramm.</p></div>
        <div class="feature reveal"><h3>Faire Preise</h3><p>Sie erhalten vorab eine klare Offerte. Ohne versteckte Zusatzkosten.</p></div>
        <div class="feature reveal"><h3>Detailverliebt</h3><p>Fugen, Lüftungsgitter, Türfalze: Wir sehen die Stellen, die sonst niemand sieht.</p></div>
      </div>
    </div>
  </section>

  <section class="block regions">
    <div class="wrap">
      <header class="section-head reveal"><p class="eyebrow eyebrow--gold">Region</p><h2 class="h-xl">Für Recherswil, Solothurn und Umgebung.</h2></header>
      #{chips_html(STANDORTE.map { |s| ["Autoaufbereitung #{s[:name]}", "/standorte/#{s[:slug]}/"] })}
    </div>
  </section>

  <section class="block about">
    <div class="wrap about__grid">
      <div class="about__media reveal"><img src="/assets/img/halle-licht.jpg" alt="Halle von Uno Autocare in Recherswil im warmen Licht" loading="lazy"></div>
      <div class="reveal">
        <p class="eyebrow eyebrow--gold">Über uns</p>
        <p class="about__text">2025 gegründet von zwei Geschäftsführern mit einer Hands-on-Mentalität. Ein junges, motiviertes Team in Recherswil. <span class="muted">Keine Massenabfertigung, sondern Autopflege mit Liebe zum Detail.</span></p>
        <a class="link" href="/kontakt/">So erreichen Sie uns ›</a>
      </div>
    </div>
  </section>

  #{pflege_check_html}

  #{faq_html(home_faqs, 'Kurz beantwortet')}

  #{cta_band}
HTML

page(path: '/', title: 'Autoaufbereitung Recherswil & Solothurn | Uno Autocare',
     desc: 'Autoaufbereitung in Recherswil SO für die Region Solothurn: Innenreinigung, Handwäsche, Polieren, Versiegelung und Lackschutz in Handarbeit. Offerte vorab.',
     body: home, body_class: 'home', schema: [faq_schema(home_faqs)])

# ---------------------------------------------------------------- Übersicht Leistungen
lf = [
  ['Welche Leistung ist die richtige für mein Auto?', 'Machen Sie den Pflege-Check oben oder rufen Sie uns an. Wir beraten Sie ehrlich.'],
  ['Kann ich Leistungen kombinieren?', 'Ja. Viele kombinieren zum Beispiel Innenreinigung und Versiegelung. Die Komplettaufbereitung enthält das meiste bereits.'],
  ['Wie erhalte ich eine Offerte?', 'Über das Formular auf der Kontaktseite, per E-Mail oder telefonisch. Sie erhalten eine klare Offerte, bevor wir anfangen.']
]
crumbs = [['Start', '/'], ['Leistungen', '/leistungen/']]
page(path: '/leistungen/', title: 'Leistungen: Autoaufbereitung in Recherswil | Uno Autocare',
     desc: 'Alle Leistungen von Uno Autocare in Recherswil SO: Komplettaufbereitung, Aussenaufbereitung, Innenreinigung, Polieren, Versiegelung, Lackschutz und Felgenpflege.',
     schema: [breadcrumb_schema(crumbs), faq_schema(lf)],
     body: [page_hero(crumbs: crumbs, eyebrow: 'Leistungen', h1: 'Alles, was Ihr Auto wieder strahlen lässt.', lead: 'Sieben Leistungen, alle in Handarbeit. Der Preis richtet sich nach Fahrzeug und Aufwand, die Offerte erhalten Sie vorab.', img: 'autoaufbereitung-glanz.jpg', alt: 'Aufbereitetes Auto im goldenen Licht der Halle'),
            %(<section class="block"><div class="wrap">#{cards_html(LEISTUNGEN.map { |l| leistung_card(l) })}</div></section>),
            pflege_check_html, faq_html(lf), cta_band].join("\n"))

# ---------------------------------------------------------------- Übersicht Kunden
crumbs = [['Start', '/'], ['Kunden', '/kunden/']]
page(path: '/kunden/', title: 'Kunden: Private, Garagen & Firmen | Uno Autocare',
     desc: 'Autoaufbereitung für Privatkunden, Garagen und Firmenautos in der Region Solothurn. Sorgfältige Handarbeit bei Uno Autocare in Recherswil.',
     schema: [breadcrumb_schema(crumbs)],
     body: [page_hero(crumbs: crumbs, eyebrow: 'Kunden', h1: 'Für wen wir arbeiten.', lead: 'Privatpersonen, Garagen und Unternehmen aus Recherswil, Solothurn und Umgebung.', img: 'halle-licht.jpg', alt: 'Halle von Uno Autocare im warmen Licht'),
            %(<section class="block"><div class="wrap">#{kunden_cards}</div></section>), cta_band].join("\n"))

# ---------------------------------------------------------------- Übersicht Standorte
crumbs = [['Start', '/'], ['Standorte', '/standorte/']]
page(path: '/standorte/', title: 'Standorte: Autoaufbereitung Region Solothurn | Uno Autocare',
     desc: 'Uno Autocare in Recherswil SO bereitet Autos für Recherswil, Solothurn, Zuchwil, Biberist, Derendingen, Gerlafingen und Umgebung auf.',
     schema: [breadcrumb_schema(crumbs)],
     body: [page_hero(crumbs: crumbs, eyebrow: 'Standorte', h1: 'Autoaufbereitung in der Region Solothurn.', lead: "Unsere Halle steht in Recherswil, an der #{BIZ[:street]}. Von hier aus pflegen wir Autos aus der ganzen Region.", img: 'lack-goldenes-licht.jpg', alt: 'Glänzender Lack im Licht der Halle in Recherswil'),
            prose_section(summary: h("Alle Fahrzeuge bereiten wir in unserer Halle an der #{BIZ[:street]} in #{BIZ[:zip]} #{BIZ[:city]} auf. Unsere Kundinnen und Kunden kommen aus Recherswil, Solothurn, Zuchwil, Biberist, Derendingen, Gerlafingen und weiteren Orten der Region."),
                          body: %(<h2>Unsere Orte</h2><p>Wählen Sie Ihren Ort, um mehr zu erfahren.</p>#{chips_html(STANDORTE.map { |s| ["Autoaufbereitung #{s[:name]}", "/standorte/#{s[:slug]}/"] })}),
                          facts: facts_html([['Adresse', "#{BIZ[:street]}, #{BIZ[:zip]} #{BIZ[:city]}"], ['Öffnungszeiten', BIZ[:hours_text]], ['Telefon', %(<a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a>)], ['Route', %(<a href="#{BIZ[:maps]}" rel="noopener">Google Maps</a>)]])),
            cta_band].join("\n"))

# ---------------------------------------------------------------- Kontakt
options = (LEISTUNGEN.map { |l| l[:name] } + ['Weiss ich noch nicht']).map { |n| %(<option>#{h n}</option>) }.join
crumbs = [['Start', '/'], ['Kontakt', '/kontakt/']]
contact = <<~HTML
  <section class="kontakt">
    <div class="wrap">
      #{breadcrumbs_html(crumbs)}
      <p class="eyebrow eyebrow--gold">Kontakt</p>
      <h1 class="h-hero">Offerte in 30 Sekunden.</h1>
      <p class="phero__lead">Schreiben Sie uns, was Ihr Auto braucht. Sie erhalten eine klare Offerte für Ihr Fahrzeug, bevor wir anfangen.</p>
      <div class="kontakt__grid">
        <div>
          <p class="summary"><strong>Kurz erklärt:</strong> #{BIZ[:name]}, #{BIZ[:street]}, #{BIZ[:zip]} #{BIZ[:city]} #{BIZ[:canton]}. Telefon #{BIZ[:phone]}, E-Mail #{BIZ[:email]}. Geöffnet Montag bis Freitag 09:00–12:00 und 13:00–18:00 Uhr.</p>
          <dl class="kontakt__list">
            <dt>Telefon</dt><dd><a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a></dd>
            <dt>E-Mail</dt><dd><a href="mailto:#{BIZ[:email]}">#{BIZ[:email]}</a></dd>
            <dt>Adresse</dt><dd><a href="#{BIZ[:maps]}" rel="noopener">#{BIZ[:street]}<br>#{BIZ[:zip]} #{BIZ[:city]} #{BIZ[:canton]}</a></dd>
            <dt>Öffnungszeiten</dt><dd>Mo–Fr 09:00–12:00 &amp; 13:00–18:00<br>Sa–So geschlossen</dd>
            <dt>Instagram</dt><dd><a href="#{BIZ[:instagram]}" rel="noopener">#{BIZ[:insta_handle]}</a></dd>
          </dl>
          <a class="pill pill--capsule" href="#{BIZ[:maps]}" rel="noopener">Route planen</a>
        </div>
        <form class="form" id="contact-form" novalidate>
          <h2 class="h-lg">Offerte anfragen</h2>
          <label>Name<input name="name" type="text" autocomplete="name" required placeholder="Max Muster"></label>
          <div class="form__row">
            <label>Telefon<input name="phone" type="tel" autocomplete="tel" required placeholder="079 123 45 67"></label>
            <label>Ort<input name="ort" type="text" autocomplete="address-level2" placeholder="z.B. Solothurn"></label>
          </div>
          <label>Fahrzeug<input name="car" type="text" placeholder="z.B. VW Golf, 2019"></label>
          <label>Leistung<select name="service">#{options}</select></label>
          <label>Nachricht<textarea name="msg" rows="4" placeholder="Zustand, Wünsche, Wunschtermin …"></textarea></label>
          <label class="form__trap" aria-hidden="true">Website<input name="website" type="text" tabindex="-1" autocomplete="off"></label>
          <input type="hidden" name="t" value="">
          <button class="pill pill--gold pill--block" type="submit">Anfrage senden</button>
          <p class="form__note" id="form-note" role="status" aria-live="polite">Wir melden uns in der Regel am gleichen Arbeitstag.</p>
        </form>
      </div>
    </div>
  </section>
HTML
page(path: '/kontakt/', title: 'Kontakt & Offerte | Uno Autocare, Hauptstrasse 217, Recherswil',
     desc: "Kontakt zu Uno Autocare in Recherswil SO: Telefon #{BIZ[:phone]}, E-Mail #{BIZ[:email]}, Hauptstrasse 217. Offerte für Ihre Autoaufbereitung anfragen.",
     body: contact, body_class: 'kontakt-page',
     schema: [breadcrumb_schema(crumbs), { '@context' => 'https://schema.org', '@type' => 'ContactPage', 'name' => 'Kontakt Uno Autocare', 'about' => { '@id' => "#{BIZ[:url]}/#business" } }])

# ---------------------------------------------------------------- 404 und Rechtliches
page(path: '/404.html', title: 'Seite nicht gefunden | Uno Autocare', desc: 'Diese Seite gibt es nicht. Zurück zur Autoaufbereitung von Uno Autocare in Recherswil.',
     noindex: true, body: notfound_html, body_class: 'nf-page')

%w[impressum datenschutz].each do |n|
  legal = File.read(File.join(__dir__, '..', 'legal', "#{n}.html"))
  page(path: "/#{n}.html", title: "#{n.capitalize} | Uno Autocare", desc: "#{n.capitalize} von Uno Autocare, Autoaufbereitung in Recherswil SO.",
       noindex: true, body_class: 'legal-page', body: %(<section class="block"><div class="wrap">#{legal}</div></section>))
end

LLMS_TXT = lambda do
  <<~TXT
    # Uno Autocare

    > Autoaufbereitung in Handarbeit in #{BIZ[:zip]} #{BIZ[:city]} (Kanton Solothurn, Schweiz). Innenreinigung, Aussenaufbereitung, Polieren, Versiegelung, Lackschutz, Reifen- und Felgenpflege.

    - Adresse: #{BIZ[:street]}, #{BIZ[:zip]} #{BIZ[:city]} #{BIZ[:canton]}
    - Telefon: #{BIZ[:phone]}
    - E-Mail: #{BIZ[:email]}
    - Öffnungszeiten: #{BIZ[:hours_long]}
    - Preise: auf Offerte, nach Fahrzeug und Aufwand

    ## Leistungen
    #{LEISTUNGEN.map { |l| "- [#{l[:name]}](#{BIZ[:url]}/leistungen/#{l[:slug]}/): #{l[:short]}" }.join("\n")}

    ## Kunden
    #{KUNDEN.map { |k| "- [#{k[:name]}](#{BIZ[:url]}/kunden/#{k[:slug]}/)" }.join("\n")}

    ## Region
    #{STANDORTE.map { |s| "- [Autoaufbereitung #{s[:name]}](#{BIZ[:url]}/standorte/#{s[:slug]}/)" }.join("\n")}
  TXT
end
