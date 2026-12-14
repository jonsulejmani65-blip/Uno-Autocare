# Standorte: Recherswil plus 5 Orte in der Region
STANDORTE = [
  { slug: 'recherswil', name: 'Recherswil', zip: '4565', img: 'mercedes-cls-schwarz-glanz.jpg',
    intro: 'Unsere Halle steht an der Hauptstrasse 217 in Recherswil. Hier bereiten wir jedes Auto von Hand auf.',
    text: 'Für Autobesitzer aus Recherswil sind wir direkt im Dorf. Bringen Sie Ihr Auto vorbei, wir besprechen vor Ort, was es braucht.' },
  { slug: 'solothurn', name: 'Solothurn', zip: '4500', img: 'autoaufbereitung-glanz.jpg',
    intro: 'Autoaufbereitung für Solothurn: sorgfältige Handarbeit in unserer Halle in Recherswil.',
    text: 'Viele Kundinnen und Kunden aus Solothurn bringen ihr Auto zu uns nach Recherswil. Vereinbaren Sie einfach einen Termin.' },
  { slug: 'zuchwil', name: 'Zuchwil', zip: '4528', img: 'mercedes-cls55-schwarz.jpg',
    intro: 'Autoaufbereitung für Zuchwil: innen und aussen in Handarbeit, in unserer Halle in Recherswil.',
    text: 'Aus Zuchwil sind Sie schnell bei uns in Recherswil. Rufen Sie an, und wir finden einen passenden Termin.' },
  { slug: 'biberist', name: 'Biberist', zip: '4562', img: 'handwaesche-spuelen.jpg',
    intro: 'Autoaufbereitung für Biberist: Handwäsche, Innenreinigung, Politur und Versiegelung.',
    text: 'Biberist liegt in unserer Nachbarschaft. Bringen Sie Ihr Auto zu uns nach Recherswil, wir kümmern uns um den Rest.' },
  { slug: 'derendingen', name: 'Derendingen', zip: '4552', img: 'lenkrad-leder-gereinigt.jpg',
    intro: 'Autoaufbereitung für Derendingen: gründlich, schonend und ohne Bürstenstrasse.',
    text: 'Für Autobesitzer aus Derendingen bereiten wir Fahrzeuge in unserer Halle in Recherswil auf. Offerte vorab, Termin nach Vereinbarung.' },
  { slug: 'gerlafingen', name: 'Gerlafingen', zip: '4563', img: 'lack-goldenes-licht.jpg',
    intro: 'Autoaufbereitung für Gerlafingen: Ihr Auto in Handarbeit wieder in Form gebracht.',
    text: 'Aus Gerlafingen ist Recherswil gleich nebenan. Kommen Sie vorbei oder rufen Sie an.' }
]

def build_standorte_pages
  STANDORTE.each do |s|
    crumbs = [['Start', '/'], ['Standorte', '/standorte/'], [s[:name], "/standorte/#{s[:slug]}/"]]
    home = s[:slug] == 'recherswil'
    faqs = [
      ["Wo ist Uno Autocare für #{s[:name]}?", "Unsere Halle steht an der #{BIZ[:street]} in #{BIZ[:zip]} #{BIZ[:city]}. Dort bereiten wir alle Fahrzeuge auf#{home ? '' : ", auch für Kundinnen und Kunden aus #{s[:name]}"}."],
      ["Welche Leistungen bieten Sie für #{s[:name]} an?", 'Komplettaufbereitung, Aussenaufbereitung, Innenreinigung, Polieren, Versiegelung, Lackschutz sowie Reifen- und Felgenpflege.'],
      ['Wann haben Sie geöffnet?', "#{BIZ[:hours_long]}. Termine nach Vereinbarung."]
    ]
    facts = facts_html([['Für', "#{s[:zip]} #{h s[:name]}"], ['Unsere Halle', "#{BIZ[:street]}, #{BIZ[:zip]} #{BIZ[:city]}"], ['Öffnungszeiten', BIZ[:hours_text]], ['Telefon', %(<a href="tel:#{BIZ[:tel]}">#{BIZ[:phone]}</a>)], ['Route', %(<a href="#{BIZ[:maps]}" rel="noopener">Auf Google Maps öffnen</a>)]])
    others = STANDORTE.reject { |o| o[:slug] == s[:slug] }.map { |o| ["Autoaufbereitung #{o[:name]}", "/standorte/#{o[:slug]}/"] }
    body = [
      page_hero(crumbs: crumbs, eyebrow: "Autoaufbereitung #{s[:zip]} #{s[:name]}", h1: "Autoaufbereitung #{s[:name]}", lead: s[:intro], img: s[:img], alt: "Aufbereitetes Auto, Uno Autocare für #{s[:name]}"),
      prose_section(summary: h("Uno Autocare bereitet Autos für #{s[:name]} und die Region Solothurn in Handarbeit auf: innen, aussen, poliert und versiegelt. #{s[:text]}"),
                    body: %(<h2>Unsere Leistungen für #{h s[:name]}</h2><p>Vom schnellen Innenraum-Frühlingsputz bis zur kompletten Aufbereitung vor dem Verkauf. Jede Leistung machen wir von Hand, ohne Bürstenstrasse.</p><h2>So einfach geht's</h2><p>Rufen Sie an oder senden Sie eine Anfrage. Sie erhalten eine klare Offerte, dann vereinbaren wir einen Termin in unserer Halle in Recherswil.</p>),
                    facts: facts),
      %(<section class="block"><div class="wrap"><h2 class="h-lg reveal">Leistungen für #{h s[:name]}</h2>#{cards_html(LEISTUNGEN.first(3).map { |l| leistung_card(l) })}</div></section>),
      %(<section class="block"><div class="wrap"><h2 class="h-lg reveal">Auch für diese Orte</h2>#{chips_html(others)}</div></section>),
      faq_html(faqs),
      cta_band
    ].join("\n")
    page(path: "/standorte/#{s[:slug]}/", title: "Autoaufbereitung #{s[:name]} (#{s[:zip]}) | Uno Autocare",
         desc: "Autoaufbereitung für #{s[:name]}: Innenreinigung, Handwäsche, Polieren und Versiegelung in Handarbeit bei Uno Autocare in Recherswil SO. Offerte vorab.",
         body: body, og_img: s[:img],
         schema: [breadcrumb_schema(crumbs), service_schema('Autoaufbereitung', "Autoaufbereitung für #{s[:name]} in Handarbeit", s[:name]), faq_schema(faqs)])
  end
end
