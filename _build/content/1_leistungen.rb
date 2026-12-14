# Leistungen: je eine Unterseite pro Leistung
LEISTUNGEN = [
  {
    slug: 'komplettaufbereitung', name: 'Komplettaufbereitung', short: 'Innen und aussen in einem Termin. Ihr Auto kommt sichtbar aufgewertet zurück.',
    title: 'Komplettaufbereitung Auto in Recherswil & Solothurn | Uno Autocare',
    desc: 'Komplettaufbereitung Ihres Autos in Recherswil SO: Handwäsche, Innenreinigung, Politur und Versiegelung in einem Termin. Offerte vorab, Preis nach Aufwand.',
    img: 'mercedes-cls-schwarz-glanz.jpg', alt: 'Schwarzer Mercedes mit spiegelndem Lack nach der Komplettaufbereitung',
    h1: 'Komplettaufbereitung', lead: 'Innen und aussen in einem Termin. Ihr Auto kommt sichtbar aufgewertet zurück, als hätten Sie es gerade erst abgeholt.',
    summary: 'Bei der Komplettaufbereitung reinigen und pflegen wir Ihr Auto innen und aussen in Handarbeit: Vorwäsche mit Aktivschaum, Handwäsche, Felgen, Innenraum, Polieren nach Bedarf und eine schützende Versiegelung. Ideal vor dem Verkauf, nach dem Winter oder einfach, wenn Ihr Auto wieder wie neu wirken soll.',
    body: <<~HTML,
      <h2>Für wen sich die Komplettaufbereitung lohnt</h2>
      <p>Wenn sich innen und aussen einiges angesammelt hat, bringt eine einzelne Wäsche wenig. Die Komplettaufbereitung setzt Ihr Fahrzeug in einem Durchgang auf null: Lack, Felgen, Scheiben, Sitze, Teppiche und Cockpit.</p>
      <p>Besonders sinnvoll ist sie vor dem Verkauf oder der Rückgabe eines Leasingfahrzeugs, nach dem Winter mit Salz und Streusplit, oder wenn Sie ein gebrauchtes Auto übernommen haben.</p>
      <h2>Was wir anders machen</h2>
      <p>Bei uns gibt es keine Bürstenstrasse. Jeder Schritt passiert von Hand, mit Produkten, die zu Lack und Material Ihres Fahrzeugs passen. Wir nehmen uns die Zeit, die ein Auto braucht, statt einen festen Takt.</p>
    HTML
    included: ['Vorwäsche mit Aktivschaum', 'Schonende Handwäsche inklusive Felgen', 'Scheiben innen und aussen', 'Innenraum gesaugt und feucht gereinigt', 'Cockpit, Türverkleidungen und Fugen', 'Polieren nach Bedarf', 'Versiegelung von Lack und Kunststoff'],
    faqs: [
      ['Wie lange dauert eine Komplettaufbereitung?', 'Das hängt von Grösse und Zustand des Fahrzeugs ab. Wir nennen Ihnen die Dauer mit der Offerte, damit Sie planen können.'],
      ['Was kostet eine Komplettaufbereitung?', 'Der Preis richtet sich nach Fahrzeuggrösse und Aufwand. Sie erhalten vorab eine klare Offerte, ohne Überraschungen.'],
      ['Lohnt sich die Komplettaufbereitung vor dem Autoverkauf?', 'Ja. Ein gepflegtes Auto macht auf Käufer einen deutlich besseren Eindruck und lässt sich leichter verkaufen.']
    ],
    related: %w[innenreinigung polieren versiegelung]
  },
  {
    slug: 'aussenaufbereitung', name: 'Aussenaufbereitung', short: 'Lack, Felgen, Scheiben und mehr in Handarbeit.',
    title: 'Aussenaufbereitung Auto in Recherswil & Solothurn | Uno Autocare',
    desc: 'Aussenaufbereitung in Handarbeit in Recherswil SO: Aktivschaum, Handwäsche, Felgen und Scheiben. Schonend, gründlich und ohne rotierende Bürsten.',
    img: 'handwaesche-spuelen.jpg', alt: 'Auto wird nach der Handwäsche mit Wasser abgespült',
    h1: 'Aussenaufbereitung', lead: 'Lack, Felgen und Scheiben in Handarbeit gereinigt. Schonend, gründlich und ohne rotierende Bürsten.',
    summary: 'Die Aussenaufbereitung umfasst Vorwäsche mit Aktivschaum, eine schonende Handwäsche, die Reinigung von Felgen, Reifen und Scheiben sowie das Trocknen mit weichen Mikrofasertüchern. So entfernen wir Strassenfilm, Insekten und Bremsstaub, ohne neue Kratzer im Lack.',
    body: <<~HTML,
      <h2>Warum Handwäsche statt Waschstrasse</h2>
      <p>Rotierende Bürsten tragen Schmutzpartikel über den Lack und hinterlassen feine Kratzer, die im Sonnenlicht als Schleier sichtbar werden. Bei der Handwäsche löst zuerst der Aktivschaum den groben Schmutz, erst dann berührt ein weicher Waschhandschuh den Lack.</p>
      <h2>Felgen, Scheiben, Details</h2>
      <p>Bremsstaub setzt sich hartnäckig in Felgen fest. Wir reinigen sie separat mit passenden Mitteln. Scheiben und Spiegel werden streifenfrei, Türfalze und Tankdeckel nicht vergessen.</p>
    HTML
    included: ['Vorwäsche mit Aktivschaum', 'Handwäsche mit weichem Waschhandschuh', 'Felgen und Reifen', 'Scheiben und Spiegel aussen', 'Türfalze und Tankdeckel', 'Trocknen mit Mikrofasertüchern'],
    faqs: [
      ['Ist die Handwäsche schonender als die Waschanlage?', 'Ja. Ohne rotierende Bürsten entstehen keine Waschkratzer, und wir sehen jede Stelle, die besondere Aufmerksamkeit braucht.'],
      ['Wie oft sollte ich mein Auto aussen aufbereiten lassen?', 'Das hängt davon ab, wo Ihr Auto steht und wie viel Sie fahren. Nach dem Winter lohnt sich eine gründliche Aussenaufbereitung fast immer.']
    ],
    related: %w[versiegelung reifenpflege komplettaufbereitung]
  },
  {
    slug: 'innenreinigung', name: 'Innenreinigung', short: 'Sitze, Teppiche, Cockpit und Himmel gründlich gereinigt.',
    title: 'Auto Innenreinigung in Recherswil & Solothurn | Uno Autocare',
    desc: 'Professionelle Innenreinigung in Recherswil SO: Sitze, Teppiche, Cockpit, Himmel und Fugen. Gründlich gesaugt, gereinigt und gepflegt.',
    img: 'innenraum-nachher-fahrerseite.jpg', alt: 'Gereinigter Fussraum und Teppich auf der Fahrerseite nach der Innenreinigung',
    h1: 'Innenreinigung', lead: 'Sitze, Teppiche, Cockpit und Himmel. Dazu all die Stellen, die bei einer Schnellwäsche niemand sieht.',
    summary: 'Bei der Innenreinigung saugen wir den ganzen Innenraum gründlich, reinigen Sitze, Teppiche und Fussmatten, pflegen Cockpit, Türverkleidungen und Lüftungsgitter und reinigen die Scheiben von innen. Ergebnis: ein Innenraum, in dem Sie sich wieder wohlfühlen.',
    body: <<~HTML,
      <h2>Gründlich bis in die Fugen</h2>
      <p>Krümel, Sand und Tierhaare sammeln sich in Ritzen, unter den Sitzen und in den Teppichfasern. Wir arbeiten mit Pinseln, Druckluft und passenden Reinigern, damit auch die versteckten Stellen sauber werden.</p>
      <h2>Materialgerecht gepflegt</h2>
      <p>Leder, Stoff und Kunststoff brauchen unterschiedliche Pflege. Wir wählen die Mittel passend zum Material, damit nichts ausbleicht oder spröde wird.</p>
    HTML
    included: ['Gründliches Aussaugen inklusive Kofferraum', 'Sitze und Teppiche gereinigt', 'Fussmatten', 'Cockpit, Konsole und Türverkleidungen', 'Lüftungsgitter und Fugen', 'Scheiben innen'],
    faqs: [
      ['Entfernen Sie auch Tierhaare?', 'Ja. Tierhaare holen wir gründlich aus Sitzen, Teppichen und dem Kofferraum.'],
      ['Werden Ledersitze auch gepflegt?', 'Ja. Leder reinigen wir schonend und pflegen es anschliessend, damit es geschmeidig bleibt.']
    ],
    related: %w[komplettaufbereitung aussenaufbereitung versiegelung]
  },
  {
    slug: 'polieren', name: 'Polieren', short: 'Mehr Tiefe und Glanz für Ihren Lack.',
    title: 'Auto polieren in Recherswil & Solothurn | Uno Autocare',
    desc: 'Auto polieren lassen in Recherswil SO: Waschkratzer, Schleier und matten Lack sichtbar verbessern. Mehr Tiefe und Glanz, sorgfältig von Hand vorbereitet.',
    img: 'polierter-lack.jpg', alt: 'Polierter Lack eines Autos spiegelt das Licht in der Halle',
    h1: 'Polieren', lead: 'Feine Kratzer und matte Stellen verschwinden, der Lack bekommt seine Tiefe zurück.',
    summary: 'Beim Polieren tragen wir mit der Poliermaschine eine hauchdünne Lackschicht ab und glätten so feine Waschkratzer, Hologramme und matte Stellen. Der Lack wirkt danach wieder tief und glänzend. Wie stark wir polieren, entscheiden wir nach dem Zustand Ihres Lacks.',
    body: <<~HTML,
      <h2>Was Polieren bewirkt</h2>
      <p>Mit der Zeit wird jeder Lack stumpf: Waschanlagen, Staub und Sonne hinterlassen feine Kratzer, die das Licht streuen. Eine Politur glättet die Oberfläche, damit das Licht wieder gleichmässig reflektiert.</p>
      <h2>Ehrlich gesagt</h2>
      <p>Tiefe Kratzer, die bis auf die Grundierung gehen, lassen sich nicht wegpolieren. Wir sagen Ihnen vorher, was realistisch ist.</p>
    HTML
    included: ['Gründliche Vorwäsche und Handwäsche', 'Lackprüfung im hellen Licht', 'Maschinenpolitur nach Lackzustand', 'Abkleben empfindlicher Teile', 'Abschliessender Schutz auf Wunsch'],
    faqs: [
      ['Kann man alle Kratzer wegpolieren?', 'Nein. Feine Kratzer und Schleier ja, tiefe Kratzer bis auf die Grundierung nicht. Wir sagen Ihnen vorher, was möglich ist.'],
      ['Sollte man nach dem Polieren versiegeln?', 'Ja, wir empfehlen es. Die Versiegelung schützt den frisch polierten Lack und hält den Glanz länger.']
    ],
    related: %w[versiegelung lackschutz komplettaufbereitung]
  },
  {
    slug: 'versiegelung', name: 'Versiegelung', short: 'Langzeitschutz für Lack und Kunststoff.',
    title: 'Auto versiegeln in Recherswil & Solothurn | Uno Autocare',
    desc: 'Versiegelung für Ihr Auto in Recherswil SO: Wasser perlt ab, Schmutz haftet weniger, der Glanz bleibt länger. Fachgerecht aufgetragen nach gründlicher Reinigung.',
    img: 'versiegelung-glanz.jpg', alt: 'Versiegelter Lack glänzt im warmen Licht',
    h1: 'Versiegelung', lead: 'Langzeitschutz für Lack und Kunststoff. Wasser perlt ab, Schmutz haftet weniger, der Glanz bleibt länger.',
    summary: 'Eine Versiegelung legt eine schützende Schicht auf Lack und Kunststoff. Wasser perlt ab, Schmutz, Insekten und Vogelkot haften weniger, und die nächste Wäsche geht leichter. Wir tragen sie nach einer gründlichen Reinigung und auf Wunsch nach einer Politur auf.',
    body: <<~HTML,
      <h2>So wirkt die Versiegelung</h2>
      <p>Die Versiegelung füllt mikroskopische Poren im Lack und bildet eine glatte Oberfläche. Wasser bildet Tropfen und rollt ab, statt Flecken zu hinterlassen.</p>
      <h2>Gut vorbereitet hält länger</h2>
      <p>Eine Versiegelung ist nur so gut wie der Untergrund. Deshalb reinigen wir den Lack vorher gründlich und entfernen festsitzende Rückstände.</p>
    HTML
    included: ['Handwäsche und Dekontamination', 'Lack entfetten', 'Versiegelung auftragen und aushärten lassen', 'Kunststoffteile aussen pflegen'],
    faqs: [
      ['Wie lange hält eine Versiegelung?', 'Das hängt vom Produkt, von der Pflege und davon ab, wo Ihr Auto steht. Wir beraten Sie, welche Variante zu Ihnen passt.'],
      ['Was ist der Unterschied zum Lackschutz?', 'Die Versiegelung ist der Klassiker für Glanz und Abperleffekt. Beim Lackschutz geht es um einen stärkeren, langlebigeren Schutz.']
    ],
    related: %w[polieren lackschutz aussenaufbereitung]
  },
  {
    slug: 'lackschutz', name: 'Lackschutz', short: 'Schutz gegen Wetter, Schmutz und Alltag.',
    title: 'Lackschutz für Ihr Auto in Recherswil & Solothurn | Uno Autocare',
    desc: 'Lackschutz in Recherswil SO: Ihr Auto geschützt gegen Wetter, Streusalz, Baumharz und Alltag. Gründlich vorbereitet und fachgerecht aufgetragen.',
    img: 'lack-goldenes-licht.jpg', alt: 'Glänzender Lack im goldenen Licht der Halle',
    h1: 'Lackschutz', lead: 'Schutz gegen Wetter, Streusalz, Baumharz und den ganz normalen Alltag.',
    summary: 'Lackschutz bewahrt Ihren Lack vor Umwelteinflüssen wie UV-Licht, Streusalz, Baumharz und Vogelkot. Wir bereiten den Lack gründlich vor und tragen den Schutz fachgerecht auf, damit Ihr Auto länger gepflegt aussieht.',
    body: <<~HTML,
      <h2>Warum Lackschutz?</h2>
      <p>Wer draussen parkt, unter Bäumen steht oder im Winter viel fährt, setzt den Lack täglich Belastungen aus. Ein guter Schutz verhindert, dass sich Schmutz festsetzt und den Lack angreift.</p>
      <h2>Unsere Beratung</h2>
      <p>Welcher Schutz passt, hängt von Ihrem Fahrzeug und Ihrem Alltag ab. Wir beraten Sie ehrlich und empfehlen nur, was sich für Sie lohnt.</p>
    HTML
    included: ['Gründliche Reinigung und Vorbereitung', 'Lackprüfung', 'Polieren nach Bedarf', 'Auftragen des Lackschutzes', 'Pflegetipps für danach'],
    faqs: [
      ['Für wen lohnt sich Lackschutz?', 'Für alle, deren Auto draussen steht, viel gefahren wird oder lange schön bleiben soll, zum Beispiel ein Neuwagen.'],
      ['Kann ich danach normal waschen?', 'Ja. Wir geben Ihnen Tipps, wie Sie den Schutz bei der Wäsche schonen.']
    ],
    related: %w[versiegelung polieren komplettaufbereitung]
  },
  {
    slug: 'reifenpflege', name: 'Reifen- & Felgenpflege', short: 'Bremsstaub raus, tiefschwarze Reifen.',
    title: 'Reifen- & Felgenpflege in Recherswil & Solothurn | Uno Autocare',
    desc: 'Reifen- und Felgenpflege in Recherswil SO: Bremsstaub und Schmutz gründlich entfernt, Felgen gereinigt, Reifenflanken gepflegt.',
    img: 'felge-reifenpflege-amg.jpg', alt: 'Gereinigte AMG-Felge mit gepflegtem Reifen',
    h1: 'Reifen- & Felgenpflege', lead: 'Bremsstaub raus, Felgen sauber bis in die Speichen, Reifenflanken tiefschwarz.',
    summary: 'Bei der Reifen- und Felgenpflege entfernen wir festsitzenden Bremsstaub und Strassenschmutz von den Felgen, reinigen sie bis in die Zwischenräume und pflegen die Reifenflanken. So wirkt Ihr Auto sofort gepflegter.',
    body: <<~HTML,
      <h2>Bremsstaub ist hartnäckig</h2>
      <p>Bremsstaub brennt sich mit der Zeit in die Oberfläche der Felgen ein. Mit passenden Reinigern und weichen Pinseln lösen wir ihn, ohne die Felge zu beschädigen.</p>
      <h2>Der letzte Schliff</h2>
      <p>Gepflegte Reifenflanken lassen das ganze Auto frischer wirken. Wir tragen ein Pflegemittel auf, das nicht auf den Lack spritzt.</p>
    HTML
    included: ['Felgen gründlich gereinigt', 'Bremsstaub entfernt', 'Radkästen ausgespült', 'Reifenflanken gepflegt'],
    faqs: [
      ['Reinigen Sie auch Winterräder?', 'Ja, gerne. Fragen Sie einfach bei der Offerte danach.'],
      ['Kann ich die Felgenpflege mit einer Aufbereitung kombinieren?', 'Ja. Bei der Aussen- und Komplettaufbereitung sind Felgen bereits inklusive.']
    ],
    related: %w[aussenaufbereitung komplettaufbereitung versiegelung]
  }
]

def leistung_by(slug) LEISTUNGEN.find { |l| l[:slug] == slug } end

def leistung_card(l)
  { title: l[:name], text: l[:short], href: "/leistungen/#{l[:slug]}/", img: l[:img], alt: l[:alt] }
end

def build_leistungen_pages
  LEISTUNGEN.each do |l|
    crumbs = [['Start', '/'], ['Leistungen', '/leistungen/'], [l[:name], "/leistungen/#{l[:slug]}/"]]
    facts = facts_html([
      ['Leistung', h(l[:name])],
      ['Ort', "#{BIZ[:street]}, #{BIZ[:zip]} #{BIZ[:city]}"],
      ['Region', 'Recherswil, Solothurn und Umgebung'],
      ['Preis', 'Auf Offerte, nach Fahrzeug und Aufwand'],
      ['Termin', 'Nach Vereinbarung']
    ], leistung: l[:name])
    body = [
      page_hero(crumbs: crumbs, eyebrow: 'Leistung', h1: l[:h1], lead: l[:lead], img: l[:img], alt: l[:alt]),
      prose_section(summary: h(l[:summary]), body: l[:body], facts: facts),
      (l[:slug] == 'komplettaufbereitung' ? dirt_slider_html : ''),
      (l[:slug] == 'innenreinigung' ? before_after_html(title: 'So sieht das aus.', text: 'Innenreinigung an einem Kundenfahrzeug, vorher und nachher. Ziehen Sie den Regler.') : ''),
      checklist_html('Das ist enthalten', l[:included]),
      faq_html(l[:faqs]),
      %(<section class="block"><div class="wrap"><h2 class="h-lg reveal">Passt gut dazu</h2>#{cards_html(l[:related].map { |s| leistung_card(leistung_by(s)) })}</div></section>),
      cta_band
    ].join("\n")
    page(path: "/leistungen/#{l[:slug]}/", title: l[:title], desc: l[:desc], body: body, og_img: l[:img],
         schema: [breadcrumb_schema(crumbs), service_schema(l[:name], l[:summary]), faq_schema(l[:faqs])])
  end
end
