# Kunden: Privatkunden, Garagen, Firmenautos
KUNDEN = [
  {
    slug: 'privatkunden', name: 'Privatkunden', short: 'Für alle, die ihr Auto lieben oder es einfach wieder sauber haben wollen.',
    title: 'Autoaufbereitung für Privatkunden in Recherswil & Solothurn | Uno Autocare',
    desc: 'Autoaufbereitung für Privatpersonen in Recherswil SO: vom Familienauto bis zum Liebhaberstück. Persönliche Beratung und klare Offerte vorab.',
    img: 'autoaufbereitung-glanz.jpg', alt: 'Frisch aufbereitetes Auto im goldenen Licht der Halle',
    h1: 'Autoaufbereitung für Privatkunden',
    lead: 'Vom Familienauto bis zum Liebhaberstück. Persönlich beraten, sorgfältig von Hand gepflegt.',
    summary: 'Als Privatkunde bringen Sie Ihr Auto zu uns nach Recherswil. Wir besprechen, was es braucht, nennen Ihnen vorab einen klaren Preis und bereiten es in Handarbeit auf. Ob nach dem Winter, vor den Ferien oder vor dem Verkauf.',
    body: <<~HTML,
      <h2>Ihr Auto, Ihre Wünsche</h2>
      <p>Jedes Auto hat seine Geschichte: Kindersitze, Hundehaare, lange Pendlerstrecken oder Wochenendausflüge. Wir hören zu und schlagen vor, was wirklich hilft, statt ein Standardpaket zu verkaufen.</p>
      <h2>Beliebte Anlässe</h2>
      <p>Frühlingsputz nach dem Winter, Aufbereitung vor dem Verkauf, Pflege für den Neuwagen oder ein Geschenkgutschein für jemanden, der sein Auto liebt.</p>
    HTML
    services: %w[komplettaufbereitung innenreinigung versiegelung],
    faqs: [
      ['Muss ich einen Termin vereinbaren?', 'Ja, bitte. So haben wir genug Zeit für Ihr Auto. Rufen Sie an oder schreiben Sie uns.'],
      ['Wie erfahre ich den Preis?', 'Sie erhalten vorab eine Offerte. Der Preis richtet sich nach Fahrzeug und Aufwand.']
    ]
  },
  {
    slug: 'garagen', name: 'Garagen', short: 'Fahrzeugaufbereitung für Garagen und Händler: verkaufsbereit und zuverlässig.',
    title: 'Fahrzeugaufbereitung für Garagen & Händler in der Region Solothurn | Uno Autocare',
    desc: 'Fahrzeugaufbereitung für Garagen und Autohändler in der Region Solothurn: Occasionen verkaufsbereit, zuverlässig und sorgfältig in Handarbeit.',
    img: 'mercedes-cls-schwarz-glanz.jpg', alt: 'Aufbereiteter schwarzer Mercedes, bereit für den Verkauf',
    h1: 'Fahrzeugaufbereitung für Garagen',
    lead: 'Occasionen verkaufsbereit, Auslieferungen makellos. Zuverlässig und in Handarbeit.',
    summary: 'Garagen und Händler aus der Region Solothurn können ihre Fahrzeuge bei uns aufbereiten lassen: Occasionen vor dem Verkauf, Neuwagen vor der Auslieferung oder Rücknahmen. Wir arbeiten sorgfältig, halten Termine ein und sprechen Abläufe und Konditionen direkt mit Ihnen ab.',
    body: <<~HTML,
      <h2>Der erste Eindruck verkauft</h2>
      <p>Eine sauber aufbereitete Occasion wirkt gepflegter und weckt Vertrauen. Wir bringen Lack, Felgen und Innenraum so in Form, dass Ihre Fahrzeuge auf Fotos und bei der Besichtigung überzeugen.</p>
      <h2>Zusammenarbeit nach Absprache</h2>
      <p>Wie viele Fahrzeuge, in welchem Rhythmus und mit welchem Umfang: Das besprechen wir persönlich. Rufen Sie uns an, wir finden eine Lösung, die zu Ihrem Betrieb passt.</p>
    HTML
    services: %w[komplettaufbereitung polieren innenreinigung],
    faqs: [
      ['Arbeiten Sie regelmässig für Garagen?', 'Ja, sehr gerne. Ablauf und Konditionen besprechen wir direkt mit Ihnen.'],
      ['Können Sie mehrere Fahrzeuge übernehmen?', 'Ja, nach Absprache. Rufen Sie uns an, dann planen wir gemeinsam.']
    ]
  },
  {
    slug: 'firmenautos', name: 'Firmenautos', short: 'Gepflegte Firmenfahrzeuge und Flotten: Ihr Auto ist Ihre Visitenkarte.',
    title: 'Aufbereitung von Firmenautos & Flotten in der Region Solothurn | Uno Autocare',
    desc: 'Aufbereitung von Firmenfahrzeugen und Flotten in der Region Solothurn: gepflegte Autos und Lieferwagen, die Ihr Unternehmen gut vertreten.',
    img: 'firmenauto-lieferwagen.jpg', alt: 'Gepflegter Firmen-Lieferwagen eines Kunden',
    h1: 'Aufbereitung für Firmenautos',
    lead: 'Ihr Firmenauto ist Ihre Visitenkarte. Wir sorgen dafür, dass sie gut aussieht.',
    summary: 'Für Unternehmen aus der Region Solothurn bereiten wir Firmenautos, Lieferwagen und kleine Flotten auf. Saubere Fahrzeuge hinterlassen bei Kunden einen guten Eindruck und halten ihren Wert länger. Umfang und Rhythmus legen wir gemeinsam fest.',
    body: <<~HTML,
      <h2>Gepflegt unterwegs</h2>
      <p>Ihre Mitarbeitenden sind täglich mit den Firmenfahrzeugen bei Kunden. Ein sauberes, gepflegtes Auto zeigt, dass Sie Wert auf Qualität legen.</p>
      <h2>Werterhalt für Ihre Flotte</h2>
      <p>Regelmässige Pflege schützt Lack und Innenraum und hilft beim Wiederverkauf oder bei der Leasingrückgabe.</p>
    HTML
    services: %w[aussenaufbereitung innenreinigung versiegelung],
    faqs: [
      ['Bereiten Sie auch Lieferwagen auf?', 'Ja. Sprechen Sie uns an, wir klären Grösse und Umfang vorab.'],
      ['Ist eine regelmässige Pflege möglich?', 'Ja. Rhythmus und Umfang vereinbaren wir gemeinsam.']
    ]
  }
]

def build_kunden_pages
  KUNDEN.each do |k|
    crumbs = [['Start', '/'], ['Kunden', '/kunden/'], [k[:name], "/kunden/#{k[:slug]}/"]]
    facts = facts_html([['Für', h(k[:name])], ['Ort', "#{BIZ[:street]}, #{BIZ[:zip]} #{BIZ[:city]}"], ['Region', 'Solothurn und Umgebung'], ['Preis', 'Auf Offerte'], ['Kontakt', %(<a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a>)]])
    body = [
      page_hero(crumbs: crumbs, eyebrow: 'Kunden', h1: k[:h1], lead: k[:lead], img: k[:img], alt: k[:alt]),
      prose_section(summary: h(k[:summary]), body: k[:body], facts: facts),
      %(<section class="block"><div class="wrap"><h2 class="h-lg reveal">Passende Leistungen</h2>#{cards_html(k[:services].map { |s| leistung_card(leistung_by(s)) })}</div></section>),
      faq_html(k[:faqs]),
      cta_band
    ].join("\n")
    page(path: "/kunden/#{k[:slug]}/", title: k[:title], desc: k[:desc], body: body, og_img: k[:img],
         schema: [breadcrumb_schema(crumbs), faq_schema(k[:faqs])])
  end
end
