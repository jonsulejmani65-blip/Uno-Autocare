# Uno Autocare: statischer Seitengenerator.
# Aufruf:  ruby _build/build.rb            -> Website mit sauberen URLs im Projektordner
#          ruby _build/build.rb artifact   -> zusätzlich Vorschau mit relativen Links in _dist/artifact
Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8
require 'json'
require 'cgi'
require 'fileutils'

ROOT = File.expand_path('..', __dir__)
PAGES = []
ASSET_V = %w[styles.css main.js fun.js].map { |f| File.mtime(File.join(ROOT, f)) }.max.to_i.to_s(36)

BIZ = {
  name: 'Uno Autocare',
  url: 'https://unoautocare.ch',
  phone: '079 888 45 63',
  tel: '+41798884563',
  email: 'unoautocare@gmail.com',
  street: 'Hauptstrasse 217',
  zip: '4565',
  city: 'Recherswil',
  canton: 'SO',
  maps: 'https://www.google.com/maps/search/?api=1&query=Uno+Autocare+Hauptstrasse+217+4565+Recherswil',
  instagram: 'https://www.instagram.com/uno.autocare/',
  insta_handle: '@uno.autocare',
  hours_text: 'Mo–Fr 09:00–12:00 und 13:00–18:00',
  hours_long: 'Montag bis Freitag 09:00–12:00 und 13:00–18:00, Samstag und Sonntag geschlossen'
}

def h(s) CGI.escapeHTML(s.to_s) end

def page(path:, title:, desc:, body:, schema: [], noindex: false, body_class: '', og_img: 'autoaufbereitung-glanz.jpg')
  PAGES << { path: path, title: title, desc: desc, body: body, schema: schema, noindex: noindex, body_class: body_class, og_img: og_img }
end

# ---------------------------------------------------------------- Strukturierte Daten
def business_schema
  {
    '@context' => 'https://schema.org',
    '@type' => 'AutomotiveBusiness',
    'logo' => "#{BIZ[:url]}/assets/logo/logo-512.png",
    '@id' => "#{BIZ[:url]}/#business",
    'name' => BIZ[:name],
    'description' => 'Autoaufbereitung in Recherswil SO: Innenreinigung, Aussenaufbereitung, Polieren, Versiegelung und Lackschutz in sorgfältiger Handarbeit.',
    'url' => BIZ[:url],
    'telephone' => BIZ[:tel],
    'email' => BIZ[:email],
    'image' => "#{BIZ[:url]}/assets/img/autoaufbereitung-glanz.jpg",
    'address' => { '@type' => 'PostalAddress', 'streetAddress' => BIZ[:street], 'postalCode' => BIZ[:zip], 'addressLocality' => BIZ[:city], 'addressRegion' => BIZ[:canton], 'addressCountry' => 'CH' },
    'areaServed' => %w[Recherswil Solothurn Zuchwil Biberist Derendingen Gerlafingen].map { |c| { '@type' => 'City', 'name' => c } },
    'openingHoursSpecification' => [
      { '@type' => 'OpeningHoursSpecification', 'dayOfWeek' => %w[Monday Tuesday Wednesday Thursday Friday], 'opens' => '09:00', 'closes' => '12:00' },
      { '@type' => 'OpeningHoursSpecification', 'dayOfWeek' => %w[Monday Tuesday Wednesday Thursday Friday], 'opens' => '13:00', 'closes' => '18:00' }
    ],
    'sameAs' => [BIZ[:instagram]]
  }
end

def breadcrumb_schema(crumbs)
  { '@context' => 'https://schema.org', '@type' => 'BreadcrumbList',
    'itemListElement' => crumbs.each_with_index.map { |(name, path), i| { '@type' => 'ListItem', 'position' => i + 1, 'name' => name, 'item' => BIZ[:url] + path } } }
end

def faq_schema(faqs)
  { '@context' => 'https://schema.org', '@type' => 'FAQPage',
    'mainEntity' => faqs.map { |q, a| { '@type' => 'Question', 'name' => q, 'acceptedAnswer' => { '@type' => 'Answer', 'text' => a } } } }
end

def service_schema(name, desc, area = nil)
  { '@context' => 'https://schema.org', '@type' => 'Service', 'name' => name, 'description' => desc,
    'provider' => { '@id' => "#{BIZ[:url]}/#business" },
    'areaServed' => area ? { '@type' => 'City', 'name' => area } : %w[Recherswil Solothurn Zuchwil Biberist Derendingen Gerlafingen].map { |c| { '@type' => 'City', 'name' => c } } }
end

# ---------------------------------------------------------------- Navigation und Footer
def nav_group(label, href, items)
  links = items.map { |name, path| %(<a href="#{path}">#{h name}</a>) }.join
  <<~HTML
    <div class="dd">
      <a class="nav__link dd__btn" href="#{href}">#{label}<svg width="10" height="10" viewBox="0 0 10 10" aria-hidden="true"><path d="M2 3.5l3 3 3-3" fill="none" stroke="currentColor" stroke-width="1.4"/></svg></a>
      <div class="dd__menu"><a class="dd__all" href="#{href}">Alle #{label}</a>#{links}</div>
    </div>
  HTML
end

def nav_html
  l = LEISTUNGEN.map { |x| [x[:name], "/leistungen/#{x[:slug]}/"] }
  k = KUNDEN.map { |x| [x[:name], "/kunden/#{x[:slug]}/"] }
  s = STANDORTE.map { |x| [x[:name], "/standorte/#{x[:slug]}/"] }
  mm = ->(label, href, items) { %(<div class="mm__group"><a class="mm__head" href="#{href}">#{label}</a>#{items.map { |n, p| %(<a href="#{p}">#{h n}</a>) }.join}</div>) }
  <<~HTML
    <div class="topbar"><div class="wrap topbar__in"><span>Autoaufbereitung in Recherswil SO · Region Solothurn</span><span>#{BIZ[:hours_text]}</span></div></div>
    <header class="nav" id="nav">
      <div class="wrap nav__in">
        <a class="nav__brand" href="/" aria-label="Uno Autocare, Startseite"><img class="nav__logo" src="/assets/logo/logo-96.png" width="40" height="40" alt="">UNO <span>AUTOCARE</span></a>
        <nav class="nav__links" aria-label="Hauptnavigation">
          #{nav_group('Leistungen', '/leistungen/', l)}
          #{nav_group('Kunden', '/kunden/', k)}
          #{nav_group('Standorte', '/standorte/', s)}
          <a class="nav__link" href="/kontakt/">Kontakt</a>
        </nav>
        <a class="pill pill--gold nav__cta" href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a>
        <button class="nav__burger" type="button" aria-label="Menü öffnen" aria-expanded="false" aria-controls="mm"><span></span><span></span></button>
      </div>
      <div class="mm" id="mm" hidden>
        <div class="wrap">
          #{mm.('Leistungen', '/leistungen/', l)}
          #{mm.('Kunden', '/kunden/', k)}
          #{mm.('Standorte', '/standorte/', s)}
          <div class="mm__group"><a class="mm__head" href="/kontakt/">Kontakt</a><a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a><a href="mailto:#{BIZ[:email]}">#{BIZ[:email]}</a></div>
        </div>
      </div>
    </header>
  HTML
end

def footer_html
  col = ->(title, href, items) { %(<div class="footer__col"><a class="footer__title" href="#{href}">#{title}</a>#{items.map { |n, p| %(<a href="#{p}">#{h n}</a>) }.join}</div>) }
  <<~HTML
    <footer class="footer" id="footer">
      <div class="wrap">
        <div class="footer__grid">
          <div class="footer__about">
            <a class="footer__logo" href="/" aria-label="Uno Autocare, Startseite"><img src="/assets/logo/logo-192.png" width="88" height="88" alt="Logo Uno Autocare" loading="lazy"></a>
            <a class="nav__brand" href="/">UNO <span>AUTOCARE</span></a>
            <p>Autoaufbereitung in Handarbeit.<br>#{BIZ[:street]}, #{BIZ[:zip]} #{BIZ[:city]} #{BIZ[:canton]}</p>
            <p><a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a><br><a href="mailto:#{BIZ[:email]}">#{BIZ[:email]}</a><br><a href="#{BIZ[:instagram]}" rel="noopener">Instagram #{BIZ[:insta_handle]}</a></p>
            <p class="footer__hours">#{BIZ[:hours_text]}<br>Sa–So geschlossen</p>
          </div>
          #{col.('Leistungen', '/leistungen/', LEISTUNGEN.map { |x| [x[:name], "/leistungen/#{x[:slug]}/"] })}
          #{col.('Kunden', '/kunden/', KUNDEN.map { |x| [x[:name], "/kunden/#{x[:slug]}/"] })}
          #{col.('Standorte', '/standorte/', STANDORTE.map { |x| ["Autoaufbereitung #{x[:name]}", "/standorte/#{x[:slug]}/"] })}
        </div>
        <div class="footer__bottom">
          <span>© <button class="footer__year" id="year" type="button">#{Time.now.year}</button> Uno Autocare</span>
          <span><a href="/kontakt/">Kontakt</a> · <a href="/impressum.html">Impressum</a> · <a href="/datenschutz.html">Datenschutz</a></span>
        </div>
      </div>
    </footer>
    <a class="callbar" id="callbar" href="tel:#{BIZ[:tel]}"><span>Jetzt anrufen</span> #{BIZ[:phone]}</a>
  HTML
end

# ---------------------------------------------------------------- Bausteine
def breadcrumbs_html(crumbs)
  items = crumbs.each_with_index.map do |(name, path), i|
    i == crumbs.size - 1 ? %(<li aria-current="page">#{h name}</li>) : %(<li><a href="#{path}">#{h name}</a></li>)
  end
  %(<nav class="crumbs" aria-label="Brotkrumen"><ol>#{items.join}</ol></nav>)
end

def page_hero(crumbs:, eyebrow:, h1:, lead:, img:, alt:, pos: nil, cta: true)
  <<~HTML
    <section class="phero">
      <img class="phero__img" src="/assets/img/#{img}" alt="#{h alt}"#{pos ? %( style="object-position: #{pos}") : ''} fetchpriority="high">
      <div class="phero__shade" aria-hidden="true"></div>
      <div class="wrap phero__content">
        #{breadcrumbs_html(crumbs)}
        <p class="eyebrow eyebrow--gold">#{h eyebrow}</p>
        <h1 class="h-hero">#{h h1}</h1>
        <p class="phero__lead">#{h lead}</p>
        #{cta ? %(<div class="hero__ctas"><a class="pill pill--gold" href="/kontakt/">Offerte anfragen</a><a class="pill pill--capsule" href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a></div>) : ''}
      </div>
    </section>
  HTML
end

def facts_html(rows, leistung: nil)
  cta = leistung ? "/kontakt/?leistung=#{CGI.escape(leistung)}" : '/kontakt/'
  <<~HTML
    <aside class="facts">
      <p class="facts__title">Auf einen Blick</p>
      <dl>#{rows.map { |k, v| "<dt>#{h k}</dt><dd>#{v}</dd>" }.join}</dl>
      <a class="pill pill--gold pill--block" href="#{cta}">Offerte anfragen</a>
      <a class="facts__tel" href="tel:#{BIZ[:tel]}">oder anrufen: #{BIZ[:phone]}</a>
    </aside>
  HTML
end

def checklist_html(title, items)
  <<~HTML
    <section class="block">
      <div class="wrap">
        <h2 class="h-lg reveal">#{h title}</h2>
        <ul class="checks reveal">#{items.map { |i| "<li>#{h i}</li>" }.join}</ul>
      </div>
    </section>
  HTML
end

def steps_html(title, steps)
  <<~HTML
    <section class="block">
      <div class="wrap">
        <h2 class="h-lg reveal">#{h title}</h2>
        <ol class="steps reveal">#{steps.each_with_index.map { |(t, d), i| %(<li><span class="steps__n">#{i + 1}</span><h3>#{h t}</h3><p>#{h d}</p></li>) }.join}</ol>
      </div>
    </section>
  HTML
end

def faq_html(faqs, title = 'Häufige Fragen')
  <<~HTML
    <section class="block faq">
      <div class="wrap">
        <h2 class="h-xl reveal">#{h title}</h2>
        <div class="faq__list">
          #{faqs.map { |q, a| %(<details class="reveal"><summary>#{h q}</summary><p>#{h a}</p></details>) }.join}
        </div>
      </div>
    </section>
  HTML
end

def card_html(title:, text:, href:, img:, alt:, link: 'Mehr erfahren')
  <<~HTML
    <a class="card reveal" href="#{href}">
      <span class="card__media"><img src="/assets/img/#{img}" alt="#{h alt}" loading="lazy"></span>
      <span class="card__body"><span class="card__title">#{h title}</span><span class="card__text">#{h text}</span><span class="link">#{h link} ›</span></span>
    </a>
  HTML
end

def cards_html(cards, cls = '')
  %(<div class="cards #{cls}">#{cards.map { |c| card_html(**c) }.join}</div>)
end

def chips_html(items)
  %(<div class="chips">#{items.map { |n, p| %(<a class="chip" href="#{p}">#{h n}</a>) }.join}</div>)
end

def cta_band(title = 'Bereit für den Glanz?', text = 'Schreiben Sie uns oder rufen Sie an. Sie erhalten eine klare Offerte für Ihr Fahrzeug, bevor wir anfangen.')
  <<~HTML
    <section class="block">
      <div class="wrap">
        <div class="ctaband reveal" id="ctaband">
          <div><h2 class="h-lg">#{h title}</h2><p>#{h text}</p></div>
          <div class="hero__ctas"><a class="pill pill--gold" href="/kontakt/">Offerte anfragen</a><a class="pill pill--capsule" href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a></div>
        </div>
      </div>
    </section>
  HTML
end

def prose_section(summary:, body:, facts:)
  <<~HTML
    <section class="block content">
      <div class="wrap content__grid">
        <div>
          <p class="summary reveal"><strong>Kurz erklärt:</strong> #{summary}</p>
          <div class="prose reveal">#{body}</div>
        </div>
        #{facts}
      </div>
    </section>
  HTML
end

# Vorher/Nachher-Vergleich mit Schieberegler (echte Kundenfotos)
BA_PAIRS = [
  { vorher: 'innenraum-vorher-fahrerseite.jpg', nachher: 'innenraum-nachher-fahrerseite.jpg', label: 'Fussraum Fahrerseite' },
  { vorher: 'fond-vorher.jpg', nachher: 'fond-nachher.jpg', label: 'Fond und Sitzlehne' }
]

def before_after_html(title: 'Vorher. Nachher.', eyebrow: 'Echte Resultate', text: 'Innenreinigung an Kundenfahrzeugen. Ziehen Sie den Regler, um den Unterschied zu sehen.')
  figs = BA_PAIRS.map do |p|
    <<~HTML
      <figure class="ba reveal">
        <div class="ba__stage" style="--pos: 50%">
          <img class="ba__img" src="/assets/img/#{p[:nachher]}" alt="#{h p[:label]} nach der Innenreinigung" loading="lazy">
          <img class="ba__img ba__img--before" src="/assets/img/#{p[:vorher]}" alt="#{h p[:label]} vor der Innenreinigung" loading="lazy">
          <span class="ba__tag ba__tag--l">Vorher</span><span class="ba__tag ba__tag--r">Nachher</span>
          <span class="ba__line" aria-hidden="true"><span class="ba__knob"></span></span>
          <input class="ba__range" type="range" min="0" max="100" value="50" aria-label="Vorher/Nachher vergleichen: #{h p[:label]}">
        </div>
        <figcaption>#{h p[:label]}</figcaption>
      </figure>
    HTML
  end.join
  <<~HTML
    <section class="block beforeafter">
      <div class="wrap">
        <header class="section-head section-head--center reveal">
          <p class="eyebrow eyebrow--gold">#{h eyebrow}</p>
          <h2 class="h-xl">#{h title}</h2>
          <p class="section-head__sub">#{h text}</p>
        </header>
        <div class="ba__grid ba__grid--#{BA_PAIRS.size}">#{figs}</div>
      </div>
    </section>
  HTML
end

# ---------- Spielereien (Logik in fun.js) ----------

# 1: Schmutz wegwischen
def wipe_html
  <<~HTML
    <section class="block wipezone">
      <div class="wrap">
        <header class="section-head section-head--center reveal">
          <p class="eyebrow eyebrow--gold">Probieren Sie selbst</p>
          <h2 class="h-xl">Einmal wischen, bitte.</h2>
          <p class="section-head__sub">Fahren Sie mit der Maus oder dem Finger über das Bild und holen Sie den Glanz unter dem Schmutz hervor.</p>
        </header>
        <div class="wipe reveal">
          <div class="wipe__stage" data-wipe>
            <img src="/assets/img/mercedes-cls-schwarz-glanz.jpg" alt="Schwarzer Mercedes mit glänzendem Lack">
            <canvas aria-hidden="true"></canvas>
            <span class="wipe__hint" aria-hidden="true">Hier wischen</span>
          </div>
          <div class="wipe__done" hidden>
            <p class="wipe__big">Sie hätten Talent.</p>
            <p>Aber lassen Sie das lieber uns machen.</p>
            <div class="hero__ctas">
              <a class="pill pill--gold" href="/kontakt/">Offerte anfragen</a>
              <button class="pill pill--capsule" type="button" data-wipe-reset>Nochmal dreckig machen</button>
            </div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

# 10: Schmutz-Regler
def dirt_slider_html
  <<~HTML
    <section class="block dirt" data-dirt-slider>
      <div class="wrap">
        <header class="section-head section-head--center reveal">
          <p class="eyebrow eyebrow--gold">Selbsttest</p>
          <h2 class="h-xl">Wie schlimm ist es?</h2>
          <p class="section-head__sub">Schieben Sie den Regler, bis das Bild aussieht wie Ihr Auto.</p>
        </header>
        <div class="dirt__grid reveal">
          <div class="dirt__stage">
            <img src="/assets/img/mercedes-cls55-schwarz.jpg" alt="Schwarzer Mercedes, je nach Regler verschmutzt">
            <canvas aria-hidden="true"></canvas>
          </div>
          <div class="dirt__panel">
            <label class="dirt__label" for="dirt-range">Verschmutzung</label>
            <input id="dirt-range" type="range" min="0" max="4" step="1" value="2">
            <div class="dirt__scale" aria-hidden="true"><span>Glänzt</span><span>Katastrophe</span></div>
            <h3 class="dirt__title" aria-live="polite"></h3>
            <p class="dirt__text"></p>
            <div class="dirt__ctas">
              <a class="pill pill--gold" href="/kontakt/">Offerte anfragen</a>
              <a class="link dirt__link" href="/leistungen/">Alle Leistungen</a>
            </div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

# 9: Pflege-Check
def pflege_check_html
  services = LEISTUNGEN.map { |l| [l[:slug], l[:name]] }.to_h
  <<~HTML
    <section class="block pcheck" id="pflege-check">
      <div class="wrap">
        <div class="check reveal" data-check data-services="#{h JSON.generate(services)}">
          <div class="check__intro">
            <p class="eyebrow eyebrow--gold">Pflege-Check</p>
            <h2 class="h-xl">Was braucht Ihr Auto?</h2>
            <p class="check__lead">Drei Fragen, zehn Sekunden. Danach wissen Sie, welche Pflege zu Ihrem Auto passt.</p>
          </div>
          <div class="check__panel">
            <div class="check__bar" aria-hidden="true"><span></span></div>
            <div class="check__body" aria-live="polite">
              <noscript><p>Der Pflege-Check braucht JavaScript. Rufen Sie uns einfach an: <a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a></p></noscript>
            </div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

# 7: 404-Seite zum Freiwischen
def notfound_html
  <<~HTML
    <section class="notfound">
      <div class="wrap">
        <p class="eyebrow eyebrow--gold">Fehler 404</p>
        <h1 class="h-hero">Diese Seite ist noch nicht aufbereitet.</h1>
        <p class="phero__lead">Hier liegt ziemlich viel Staub. Wischen Sie ihn weg, darunter finden Sie den Weg zurück.</p>
        <div class="wipe">
          <div class="wipe__stage wipe__stage--404" data-wipe data-prints="7">
            <div class="nf__under">
              <p class="wipe__big">Na also. Blitzsauber.</p>
              <div class="hero__ctas">
                <a class="pill pill--gold" href="/">Zur Startseite</a>
                <a class="pill pill--capsule" href="/leistungen/">Leistungen</a>
                <a class="pill pill--capsule" href="/kontakt/">Kontakt</a>
              </div>
            </div>
            <canvas aria-hidden="true"></canvas>
            <span class="wipe__hint" aria-hidden="true">Hier wischen</span>
          </div>
        </div>
        <p class="nf__plain">Lieber ohne Wischen? <a href="/">Zur Startseite</a> · <a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a></p>
      </div>
    </section>
  HTML
end

# ---------------------------------------------------------------- Seitenrahmen
def layout(p)
  schemas = ([business_schema] + p[:schema]).map { |s| %(<script type="application/ld+json">#{JSON.generate(s)}</script>) }.join("\n  ")
  canon = BIZ[:url] + p[:path]
  <<~HTML
    <!DOCTYPE html>
    <html lang="de-CH" data-path="#{p[:path]}">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>#{h p[:title]}</title>
      <meta name="claude:search" content="Mehrseitige Website von Uno Autocare, einer Autoaufbereitung in Recherswil SO. Dunkles, edles Design mit goldenem Akzent, Scroll-Video im Kopf, Vorher/Nachher-Regler, Pflege-Check und kleinen Mitmach-Spielen. Seiten für Leistungen, Kunden, Standorte und Kontakt.">
      <meta name="description" content="#{h p[:desc]}">
      #{p[:noindex] ? '<meta name="robots" content="noindex, follow">' : %(<link rel="canonical" href="#{canon}">)}
      <meta name="geo.region" content="CH-SO">
      <meta name="geo.placename" content="Recherswil">
      <meta property="og:type" content="website">
      <meta property="og:locale" content="de_CH">
      <meta property="og:site_name" content="Uno Autocare">
      <meta property="og:title" content="#{h p[:title]}">
      <meta property="og:description" content="#{h p[:desc]}">
      <meta property="og:url" content="#{canon}">
      <meta property="og:image" content="#{BIZ[:url]}/assets/img/#{p[:og_img]}">
      <meta name="theme-color" content="#000000">
      <link rel="icon" href="/assets/logo/favicon-32.png" type="image/png" sizes="32x32">
      <link rel="icon" href="/assets/logo/logo-192.png" type="image/png" sizes="192x192">
      <link rel="apple-touch-icon" href="/assets/logo/apple-touch-icon.png">
      <link rel="preload" href="/assets/fonts/inter-latin.woff2" as="font" type="font/woff2" crossorigin>
      <link rel="stylesheet" href="/styles.css?v=#{ASSET_V}">
      #{schemas}
    </head>
    <body class="#{p[:body_class]}">
      <a class="skip" href="#main">Zum Inhalt</a>
      #{nav_html}
      <main id="main">
    #{p[:body]}
      </main>
      #{footer_html}
      <script src="/main.js?v=#{ASSET_V}"></script>
      <script src="/fun.js?v=#{ASSET_V}" defer></script>
    </body>
    </html>
  HTML
end

# ---------------------------------------------------------------- Inhalte laden
Dir[File.join(__dir__, 'content', '*.rb')].sort.each { |f| load f }

# ---------------------------------------------------------------- Schreiben
def out_file(path)
  path.end_with?('/') ? File.join(ROOT, path, 'index.html') : File.join(ROOT, path)
end

PAGES.each do |p|
  file = out_file(p[:path])
  FileUtils.mkdir_p(File.dirname(file))
  File.write(file, layout(p))
end

urls = PAGES.reject { |p| p[:noindex] }.map { |p| "  <url><loc>#{BIZ[:url]}#{p[:path]}</loc></url>" }
File.write(File.join(ROOT, 'sitemap.xml'), %(<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n#{urls.join("\n")}\n</urlset>\n))
File.write(File.join(ROOT, '.htaccess'), "ErrorDocument 404 /404.html\n")
File.write(File.join(ROOT, 'robots.txt'), "User-agent: *\nAllow: /\nDisallow: /_build/\nDisallow: /_dist/\n\nSitemap: #{BIZ[:url]}/sitemap.xml\n")
File.write(File.join(ROOT, 'llms.txt'), LLMS_TXT.call)
puts "#{PAGES.size} Seiten gebaut."

# ---------------------------------------------------------------- Vorschau-Kopie mit relativen Links
if ARGV.include?('artifact')
  dist = File.join(ROOT, '_dist', 'artifact')
  FileUtils.rm_rf(dist)
  FileUtils.mkdir_p(dist)
  FileUtils.cp_r(File.join(ROOT, 'assets'), dist)
  %w[styles.css main.js fun.js].each { |f| FileUtils.cp(File.join(ROOT, f), dist) }
  # Pfad /x/y/ -> x/y/index.html, relativ zur Seite
  rel = lambda do |from_dir_depth, target|
    t, q = target.split(/(?=[?#])/, 2)
    t = t.sub(%r{^/}, '')
    t = (t.empty? || t.end_with?('/')) ? "#{t}index.html" : t
    ('../' * from_dir_depth) + t + q.to_s
  end
  PAGES.each do |p|
    out = p[:path].end_with?('/') ? "#{p[:path]}index.html" : p[:path]
    out = out.sub(%r{^/}, '')
    depth = out.count('/')
    html = layout(p)
    html = html.gsub(/(href|src)="(\/[^"]*)"/) { %(#{$1}="#{rel.(depth, $2)}") }
    html = html.sub('<head>', %(<head>\n  <script>window.UNO_BASE=#{('../' * depth).to_json};</script>))
    file = File.join(dist, out)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, html)
  end
  css = File.read(File.join(dist, 'styles.css')).gsub('url(/assets/', 'url(assets/')
  File.write(File.join(dist, 'styles.css'), css)
  puts "Vorschau-Kopie: #{dist}"
end
