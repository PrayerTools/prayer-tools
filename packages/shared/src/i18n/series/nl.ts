import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const nl: SeriesLanguage = {
  common: {
    greeting: 'Hallo {name},',
    greeting_none: 'Hallo,',
    champion_reason: 'U ontvangt dit bericht omdat u een gebedscampagne bent begonnen op Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Waarom we bidden tijdens de ramadan',
      preheader: 'Een maand waarin veel moslims God meer zoeken dan in de rest van het jaar.',
      body: `![Een man aanbidt met opgeheven handen](image:worship-hands.jpg)

Bedankt dat u zich hebt aangemeld om deze ramadan met {site} te bidden. We sturen u een paar korte e-mails om u voor te bereiden op het bidden.

## Waarom bidden voor moslims tijdens de ramadan?

De ramadan is een van de vijf zuilen van de islam. Ongeveer 30 dagen lang vasten moslims van het ochtendgloren tot zonsondergang. In deze tijd zoeken velen God op een manier die ze de rest van het jaar niet doen. Daarom is het een uitgelezen moment om God te vragen Zichzelf en Zijn waarheid aan hen te openbaren.

> “U zult Mij zoeken en vinden, wanneer u naar Mij zult vragen met heel uw hart.” (Jeremia 29:13)

Bidden verandert ook u: als u voor moslims bidt, laat God uw liefde voor hen groeien en brengt Hij u dichter bij Zich.

## Hoe uw gebedstijden werken

- Voor elke gebedstijd krijgt u een herinnering met een link naar de gebedspunten van die dag.
- Breng uw gebedstijd door in Gods aanwezigheid en laat de gebedspunten uw gebed richting geven.
- Overweeg anderen uit te nodigen om met u mee te bidden.

Wilt u uw gebedstijden of herinneringen wijzigen?

[button: Mijn gebedstijden beheren]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Wat u kunt verwachten als het tijd is om te bidden',
      preheader: 'Dagelijkse gebedspunten, een timer die u helpt, en een paar tips.',
      body: `![Een verrekijker kijkt bij schemering uit over het water](image:looking-ahead.jpg)

Of u nu al jaren bidt of dit nieuw voor u is: zo zien uw gebedstijden tijdens de ramadan eruit.

## Elke gebedstijd

- **Een herinnering** komt voor elke gebedstijd, met een link naar de gebedspunten van die dag.
- **Elke dag heeft eigen gebedspunten**, gebaseerd op de Bijbel en gericht op de mensen voor wie u bidt.
- **Een timer** op de gebedspagina telt uw gebedstijd af en laat een belletje horen als die voorbij is. Vijftien minuten per dag is in de hele ramadan samen ongeveer 7½ uur.

Zoek een rustige plek waar u steeds naar terug kunt gaan, zet uw telefoon op stil en neem uw Bijbel mee. Neem de tijd: als u langer dan 15 minuten bidt, prima!

**Schrijf op wat God doet.** Terwijl u bidt, ziet u misschien een gebedsverhoring, voelt u Zijn vrede, krijgt u een woord of beeld van Hem, of ontdekt u een nieuwe liefde voor de mensen voor wie u bidt. Schrijf het op en overweeg met iemand anders te delen wat God heeft gedaan.

> “Maar u, wanneer u bidt, ga in uw binnenkamer, sluit uw deur en bid tot uw Vader, Die in het verborgene is; en uw Vader, Die in het verborgene ziet, zal het u in het openbaar vergelden.” (Mattheüs 6:6)

[button: Mijn gebedspagina openen]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Wie zou met u mee kunnen bidden?',
      preheader: 'Iedereen die meedoet, draagt bij aan de gebeden die opstijgen naar God.',
      body: `![Vrienden staan bij zonsondergang samen op een heuvel](image:friends-together.jpg)

Bedankt dat u deze ramadan met {site} bidt. Wilt u iemand uitnodigen om met u mee te bidden?

In Openbaring stijgen de gebeden van Gods volk als wierook op voor Zijn troon. Iedereen die u uitnodigt, voegt iets toe aan dat offer.

> “Zij hadden elk een citer en gouden schalen vol reukwerk. Dit zijn de gebeden van de heiligen.” (Openbaring 5:8)

**Vraag de Heer wie u zou kunnen uitnodigen.** Kijk of Hij iemand in gedachten brengt:

- vrienden en familie
- uw kerk of huiskring
- mensen met wie u werkt of studeert

Nog op zoek naar ideeën? De [Lijst van 100](${LIST_OF_100_URL}) van Zúme helpt u de mensen op te schrijven die God om u heen heeft geplaatst.

Vertel hun waarom u zich hebt aangemeld, en stuur hun de link zodat zij zich ook kunnen aanmelden. Iemand uitnodigen om te bidden hoort erbij als u een discipel bent die discipelen maakt.

[button: Iemand uitnodigen om te bidden]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Over twee dagen begint de ramadan',
      preheader: 'Een paar dingen om te doen voor uw eerste gebedstijd.',
      body: `![Een hand schrijft in een dagboek](image:journal.jpg)

De ramadan begint op {starts_on}. Een paar dingen om te doen voor uw eerste gebedstijd:

- **Controleer uw gebedstijden** en zet ze in uw agenda.
- **Kies uw plek:** een rustige plek waar u elke keer naar terug kunt gaan.
- **Vraag God** om uw hart voor te bereiden, en de harten van de mensen voor wie u bidt.

> “Houd sterk aan in het gebed, en wees daarin waakzaam met dankzegging.” (Kolossenzen 4:2)

[button: Mijn gebedstijden beheren]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Samen bidden',
      preheader: 'U hebt zich aangemeld om alleen te bidden. Daarom is samen bidden ook de moeite waard.',
      body: `![Handen van verschillende mensen liggen samen op een tafel](image:hands-together.jpg)

Waarschijnlijk hebt u zich aangemeld om alleen te bidden. Hebt u er al aan gedacht om deze ramadan ook samen met iemand anders te bidden?

Samen bidden helpt u vol te houden, en het laat anderen zien hoe je bidt. Zo maken discipelen discipelen: niet alleen door te bidden, maar door anderen te helpen bidden.

## Drie manieren om te beginnen

- **Bij een maaltijd of een kop koffie:** bid de gebedspunten van de dag door met een vriend, een collega of uw gezin.
- **Met uw huiskring of kerk:** deel de gebedspunten en bid voor de mensen voor wie uw campagne bidt.
- **Online:** nodig anderen uit voor een kort videogesprek om samen te bidden, één keer of elke week van de ramadan.

> “Want waar twee of drie in Mijn Naam bijeengekomen zijn, daar ben Ik in hun midden.” (Mattheüs 18:20)

[button: Mijn gebedspagina openen]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Het gebed stopt niet als de ramadan voorbij is',
      preheader: 'Manieren om te blijven bidden, en om te blijven groeien in gebed.',
      body: `![Een hand schrijft in een dagboek](image:journal.jpg)

Bedankt dat u de hele ramadan met {site} hebt gebeden. God heeft elk van uw gebeden gehoord.

Het gebed voor de volken hoeft hier niet te stoppen:

- **Houd uw gebedstijd vast.** De gewoonte die u hebt opgebouwd, is een geschenk. Houd elke dag dezelfde tijd aan en bid voor dezelfde mensen.
- **Doe mee met een andere campagne.** Gebedscampagnes lopen het hele jaar door, voor volken, plaatsen en gebeurtenissen.
- **Blijf groeien in gebed.** De Gebedscyclus leidt u langs 12 manieren van bidden die de Bijbel ons leert, elk vijf minuten. Gebruik hem voor uzelf, en deel hem met iemand die u helpt Jezus te volgen.

> “Bid zonder ophouden.” (1 Thessalonicenzen 5:17)

[button: Probeer de Gebedscyclus](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Uw gebeden doen ertoe',
      preheader: 'Wat er gebeurt als u bidt, en hoe uw gebedstijden werken.',
      body: `![Mensen aanbidden met opgeheven handen](image:crowd-worship.jpg)

Bedankt dat u zich hebt aangemeld om te bidden met {campaign}. We sturen u een paar korte e-mails om u voor te bereiden op het bidden.

Als u bidt, werkt God in de mensen en plaatsen waarvoor u bidt. Hij werkt ook in u: bidden voor anderen laat uw liefde voor hen groeien en brengt u dichter bij Hem.

> “Ik roep er dan vóór alles toe op dat smekingen, gebeden, voorbeden en dankzeggingen gedaan worden voor alle mensen.” (1 Timotheüs 2:1)

## Hoe uw gebedstijden werken

- Voor elke gebedstijd krijgt u een herinnering met een link naar de gebedspunten voor die tijd.
- Breng uw gebedstijd door in Gods aanwezigheid en laat de gebedspunten uw gebed richting geven.
- Overweeg anderen uit te nodigen om met u mee te bidden.

Wilt u uw gebedstijden of herinneringen wijzigen?

[button: Mijn gebedstijden beheren]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Haal het meeste uit uw gebedstijd',
      preheader: 'Een paar dingen die helpen, en waarom het goed is op te schrijven wat God doet.',
      body: `![Een verrekijker kijkt bij schemering uit over het water](image:looking-ahead.jpg)

Of u nu al jaren bidt of dit nieuw voor u is: een paar dingen helpen.

## Tips voor een goede gebedstijd

- Zoek een rustige plek waar u elke keer naar terug kunt gaan.
- Zet de meldingen van uw telefoon uit.
- Neem uw Bijbel mee en lees de verzen in de gebedspunten langzaam.
- Haast u niet. Als u langer bidt dan gepland, prima!

**Schrijf op wat God doet.** Terwijl u bidt, ziet u misschien een gebedsverhoring, voelt u Zijn vrede, krijgt u een woord of beeld van Hem, of ontdekt u een nieuwe liefde voor de mensen voor wie u bidt. Schrijf het op en overweeg met iemand anders te delen wat God heeft gedaan.

> “Maar u, wanneer u bidt, ga in uw binnenkamer, sluit uw deur en bid tot uw Vader, Die in het verborgene is; en uw Vader, Die in het verborgene ziet, zal het u in het openbaar vergelden.” (Mattheüs 6:6)

[button: Mijn gebedspagina openen]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Wie zou met u mee kunnen bidden?',
      preheader: 'Iedereen die meedoet, draagt bij aan de gebeden die opstijgen naar God.',
      body: `![Vrienden staan bij zonsondergang samen op een heuvel](image:friends-together.jpg)

Bedankt dat u met {campaign} bidt. Wilt u iemand uitnodigen om met u mee te bidden?

In Openbaring stijgen de gebeden van Gods volk als wierook op voor Zijn troon. Iedereen die u uitnodigt, voegt iets toe aan dat offer.

> “Zij hadden elk een citer en gouden schalen vol reukwerk. Dit zijn de gebeden van de heiligen.” (Openbaring 5:8)

**Vraag de Heer wie u zou kunnen uitnodigen.** Kijk of Hij iemand in gedachten brengt:

- vrienden en familie
- uw kerk of huiskring
- mensen met wie u werkt of studeert

Komen er geen namen in gedachten? Dan helpt de [Lijst van 100](${LIST_OF_100_URL}) van Zúme u de mensen op te schrijven die God om u heen heeft geplaatst.

Vertel hun waarom u zich hebt aangemeld, en stuur hun de link zodat zij zich ook kunnen aanmelden. Iemand uitnodigen om te bidden hoort erbij als u een discipel bent die discipelen maakt.

[button: Iemand uitnodigen om te bidden]({share_url})`
    },
    'general-i.together': {
      subject: 'Samen bidden',
      preheader: 'U hebt zich aangemeld om alleen te bidden. Daarom is samen bidden ook de moeite waard.',
      body: `![Handen van verschillende mensen liggen samen op een tafel](image:hands-together.jpg)

Waarschijnlijk hebt u zich aangemeld om alleen te bidden. Hebt u er al aan gedacht om ook samen met iemand anders te bidden?

Samen bidden helpt u vol te houden, en het laat anderen zien hoe je bidt. Zo maken discipelen discipelen: niet alleen door te bidden, maar door anderen te helpen bidden.

## Drie manieren om te beginnen

- **Bij een maaltijd of een kop koffie:** bid de gebedspunten door met een vriend, een collega of uw gezin.
- **Met uw huiskring of kerk:** deel de gebedspunten en bid voor de mensen voor wie uw campagne bidt.
- **Online:** nodig anderen uit voor een kort videogesprek om samen te bidden, één keer of elke week.

> “Want waar twee of drie in Mijn Naam bijeengekomen zijn, daar ben Ik in hun midden.” (Mattheüs 18:20)

[button: Mijn gebedspagina openen]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Groeien in gebed',
      preheader: 'Een manier om te blijven groeien in gebed.',
      body: `![Een hand schrijft in een dagboek](image:journal.jpg)

Bedankt dat u met {campaign} bidt. God heeft elk van uw gebeden gehoord.

Zo kunt u blijven groeien in gebed: **de Gebedscyclus** leidt u langs 12 manieren van bidden die de Bijbel ons leert, elk vijf minuten. Aan het eind hebt u een uur gebeden. Gebruik hem voor uzelf, en deel hem met iemand die u helpt Jezus te volgen.

> “Heere, leer ons bidden, zoals ook Johannes zijn discipelen geleerd heeft.” (Lukas 11:1)

[button: Probeer de Gebedscyclus](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Welkom, campagneleider',
      preheader: 'Bedankt dat u een ramadancampagne bent begonnen. Zo maakt u alles klaar.',
      body: `![Een man aanbidt met opgeheven handen](image:worship-hands.jpg)

::: goal people
Bedankt dat u een ramadancampagne bent begonnen bij {site}! U hoort nu bij campagneleiders over de hele wereld die mensen samenbrengen om tijdens de ramadan voor moslims te bidden.
:::

::: goal prayer_time
Bedankt dat u een ramadancampagne bent begonnen bij {site}! U hoort nu bij campagneleiders over de hele wereld die tijdens de ramadan elke dag uren gebed voor moslims bijeenbrengen.
:::

::: goal coverage
Bedankt dat u een ramadancampagne bent begonnen bij {site}! U hoort nu bij campagneleiders over de hele wereld die mensen samenbrengen om tijdens de ramadan dag en nacht voor moslims te bidden.
:::

Als campagneleider nodigt u niet alleen mensen uit om te bidden: u helpt anderen bidden te leren. Dat is discipelschap, en het vormt het hart van Prayer.Tools.

## Aan de slag

1. **Uw landingspagina.** Dit is de pagina die u deelt. Voeg in [Landing page]({landing_url}) uw visie en een foto toe.
2. **Uw gebedsinhoud.** Dit zijn de gebedspunten die uw bidders bij elke gebedstijd zien. Prayer.Tools levert gebedspunten voor 30 dagen ramadan. Ziet u de inhoud van dit jaar nog niet? Dan wordt die nog voorbereid. U kunt ook uw eigen inhoud toevoegen in [Content]({content_url}).
3. **Uw team.** Nodig in [Team]({team_url}) mensen uit om u te helpen.
4. **Meld u zelf aan om te bidden** op de [pagina van uw campagne]({campaign_url}). U krijgt dezelfde e-mails als uw bidders, en u kunt ze allemaal bekijken onder [Email series]({email_series_url}).

Uw campagne kan ook in andere talen worden getoond: zet die aan in [Settings]({settings_url}), onder Languages and time zone.

> “Bid daarom tot de Heere van de oogst dat Hij arbeiders in Zijn oogst uitzendt.” (Mattheüs 9:38)

[button: Uw site openen]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Mensen uitnodigen om te bidden',
      preheader: 'Uw eigen contacten zijn een begin. Zo bereikt u meer mensen.',
      body: `![Mensen aanbidden met opgeheven handen](image:crowd-worship.jpg)

Zodra uw landingspagina klaar is, is het tijd om mensen uit te nodigen om te bidden voor de moslims die God u op het hart heeft gelegd.

::: goal people
**Noem uw aantal.** Uw campagne telt hoeveel mensen zich aanmelden om te bidden. Vertel bij het uitnodigen hoeveel mensen u wilt bereiken: een duidelijk getal helpt hen te zien dat ze deel zijn van iets groters.
:::

::: goal prayer_time
**Denk in uren gebed.** Uw campagne telt op hoeveel gebed mensen elke dag toezeggen. Elke gebedstijd telt: vier mensen die elk 15 minuten bidden, zijn samen een uur gebed per dag.
:::

::: goal coverage
**Hoeveel mensen hebt u nodig?** Om alle 24 uur te vullen, zijn 96 mensen nodig die elk 15 minuten per dag bidden. Sommige uren zijn lastig te vullen, vooral midden in de nacht als de meeste van uw bidders op één plek wonen. Mik daarom op ongeveer 200 mensen. Zoek ook naar netwerken in andere tijdzones, zoals een kerk aan de andere kant van de wereld.
:::

Uw eigen contacten uitnodigen is een mooi begin, maar meestal zijn dat er niet genoeg om een campagne te vullen. Vraag voorgangers, zendelingen en vrienden om ook hun netwerk uit te nodigen.

## Wie staat er op uw lijst?

::: goal people, prayer_time
- Mensen die al eerder met u hebben gebeden
- Uw kerk of huiskring
- Zendingsorganisaties, bedieningen en gebedsnetwerken
- Vrienden en partners in andere landen
:::

::: goal coverage
- Mensen die al eerder met u hebben gebeden
- Uw kerk of huiskring
- Zendingsorganisaties, bedieningen en gebedsnetwerken
- Vrienden en partners in andere landen, die kunnen bidden terwijl het bij u nacht is
:::

Nog op zoek naar ideeën? De [Lijst van 100](${LIST_OF_100_URL}) van Zúme helpt u iedereen op te schrijven die God om u heen heeft geplaatst.

**Vertel een verhaal als u uitnodigt.** Een moment waarop God eerder een gebed verhoorde, helpt mensen te zien waarom dit ertoe doet. Wijs hen op uw landingspagina, vraag hen zich aan te melden om tijdens de ramadan elke dag 15 minuten te bidden, en vraag hen ook anderen uit te nodigen.

> “En laten wij op elkaar letten door elkaar aan te vuren tot liefde en goede werken.” (Hebreeën 10:24)

[button: Landing page openen]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Doe het niet alleen',
      preheader: 'Vier mensen die u kunnen helpen uw ramadancampagne te leiden.',
      body: `![Handen van verschillende mensen liggen samen op een tafel](image:hands-together.jpg)

U hoeft uw ramadancampagne niet alleen te leiden. Zoek mensen die kunnen helpen:

- **Mobilisator in de kerk:** wie in uw kerk kan mensen op de been brengen om te bidden?
- **Maker van content:** wie kan foto's of video's maken over de mensen voor wie u bidt?
- **Technische hulp:** wie kan bidders helpen die vastlopen?
- **Hulp bij vertalen:** wie kan helpen met gebedsinhoud in een andere taal?

Nodig hen uit in [Team]({team_url}). Ze kunnen dan helpen met de landingspagina, de inhoud en de e-mail.

**Bid elke dag voor uw bidders**, dat God door deze campagne in hun hart werkt.

> “Aäron en Hur ondersteunden zijn handen, de een aan de ene en de ander aan de andere kant. Zo bleven zijn handen onbeweeglijk, totdat de zon onderging.” (Exodus 17:12)

[button: Uw team uitnodigen]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Wie zou er nog een ramadancampagne kunnen leiden?',
      preheader: 'Vertel over Prayer.Tools aan iemand die een moslimvolk op het hart draagt.',
      body: `![Vrienden staan bij zonsondergang samen op een heuvel](image:friends-together.jpg)

Kent u iemand die een moslimvolk of een plaats in de moslimwereld op het hart draagt? Ook die persoon zou een eigen gebedscampagne voor de ramadan kunnen leiden.

Vertel hoe het voor u was om uw campagne te leiden, en laat diegene vandaag nog kennismaken met Prayer.Tools: [prayer.tools](https://prayer.tools)

> “En wat u van mij gehoord hebt onder vele getuigen, vertrouw dat toe aan trouwe mensen die bekwaam zijn om ook anderen te onderwijzen.” (2 Timotheüs 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Nog één week',
      preheader: 'Zie hoe dicht u bij uw doel bent, en hoe u het bereikt.',
      body: `![Handen houden een wereldbol vast in de avondzon](image:globe-in-hand.jpg)

De ramadan begint op {starts_on}. Zo haalt u het meeste uit de laatste week.

::: goal people
**Kijk hoe dichtbij u bent.** [Stats]({stats_url}) laat zien hoeveel mensen zich tot nu toe hebben aangemeld, vergeleken met uw doel.

## Bereik uw doel

- Vraag iedereen die zich heeft aangemeld nog één persoon uit te nodigen.
- Vraag een huiskring of kerk om zich samen aan te melden.
- Deel uw landingspagina nog één keer, en zeg erbij hoeveel mensen u nog nodig hebt.
:::

::: goal prayer_time
**Kijk hoe dichtbij u bent.** [Stats]({stats_url}) laat zien hoeveel gebed mensen per dag hebben toegezegd, vergeleken met uw doel.

## Bereik uw doel

- Vraag iedereen die zich heeft aangemeld nog één persoon uit te nodigen. Elke nieuwe gebedstijd telt mee in het totaal.
- Vraag een huiskring of kerk om samen een uur per dag op zich te nemen.
- Deel uw landingspagina nog één keer, en zeg erbij hoeveel gebed er nog nodig is.
:::

::: goal coverage
**Kijk welke uren nog open zijn.** [Stats]({stats_url}) laat zien in welke uren van de dag er iemand bidt, en welke nog leeg zijn. Midden in de nacht is meestal het lastigst te vullen.

## Vul de gaten

- Vraag iemand in het buitenland om uw nachturen te nemen. Daar is het dan dag.
- Vraag een huiskring of kerk om samen een blok uren op zich te nemen.
- Deel uw landingspagina nog één keer, en noem de uren die nog open zijn.
:::

**Bereid uw bidders voor.** Stuur iedereen die zich heeft aangemeld een kort bericht via [Email]({email_url}): bedank hen, herinner hen eraan wanneer het begint, en vraag hen nog één persoon uit te nodigen.

> “Op uw muren, Jeruzalem, heb Ik wachters aangesteld. Nooit zullen zij zwijgen, heel de dag en heel de nacht niet.” (Jesaja 62:6)

[button: Stats openen]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Blijven bidden na de ramadan',
      preheader: 'Wat uw bidders krijgen als de ramadan eindigt, en wat daarna komt.',
      body: `![Een verrekijker kijkt bij schemering uit over het water](image:looking-ahead.jpg)

De ramadan eindigt over een week. Denk alvast na over hoe de mensen die met u bidden kunnen blijven bidden als de ramadan voorbij is.

Als een campagne eindigt, krijgt iedereen die bidt een bedankmail: hoe vaak ze hebben gebeden, uw bericht en één knop. De pagina van de campagne vraagt hen daarna hun verhalen te delen over wat God heeft gedaan.

## Voordat de ramadan eindigt

- **Schrijf uw bedankbericht.** Open in [Campaigns]({campaigns_url}) de campagne en vul het veld Thank-you message in.
- **Kies wat er daarna komt.** De knop kan hen uitnodigen voor uw volgende campagne, of hen wijzen op uw kerk, een groep of een ander gebedsinitiatief.
- **Plan om de verhalen te delen** die mensen insturen.

Prayer.Tools bestaat voor discipelschap door gebed. Gebed verandert de mensen en plaatsen waarvoor we bidden, en het verandert ons terwijl we bidden.

> “En laten wij niet moe worden goed te doen, want te zijner tijd zullen wij oogsten, als wij het niet opgeven.” (Galaten 6:9)

[button: Uw bedankbericht schrijven]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Bedankt dat u deze ramadan een gebedscampagne hebt geleid',
      preheader: 'Uw verhaal, en wat er hierna kan komen.',
      body: `![De Grote Moskee in Mekka](image:mecca.jpg)

Bedankt dat u deze ramadan met {site} een gebedscampagne hebt geleid. Alleen God weet wat al die gebeden hebben gedaan.

**We horen graag uw verhaal.** Beantwoord deze e-mail en vertel ons hoe het ging.

## Wat er hierna kan komen

- **Een korte campagne rond het Offerfeest (Eid al-Adha)**, ongeveer twee maanden na de ramadan.
- **Een doorlopende campagne** waarin uw bidders hun gebedstijd houden en u gebedspunten voor hen schrijft.
- **De campagne van iemand anders, volgende ramadan.** Vertel over Prayer.Tools aan iemand die er een zou kunnen leiden: [prayer.tools](https://prayer.tools)

> “Vertel onder de heidenvolken van Zijn eer, onder alle volken van Zijn wonderen.” (Psalm 96:3)

[button: Een nieuwe campagne starten]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Welkom, campagneleider',
      preheader: 'Bedankt dat u {campaign} bent begonnen. Zo maakt u alles klaar.',
      body: `![Een man aanbidt met opgeheven handen](image:worship-hands.jpg)

Bedankt dat u {campaign} bent begonnen! U hoort nu bij campagneleiders over de hele wereld die mensen samenbrengen om te bidden voor volken, plaatsen en gebeurtenissen.

Als campagneleider nodigt u niet alleen mensen uit om te bidden: u helpt anderen bidden te leren. Dat is discipelschap, en het vormt het hart van Prayer.Tools.

## Aan de slag

1. **Uw landingspagina.** Dit is de pagina die u deelt. Voeg in [Landing page]({landing_url}) uw visie en een foto toe.
2. **Uw gebedsinhoud.** Dit zijn de gebedspunten die uw bidders bij elke gebedstijd zien. Schrijf uw eigen inhoud of gebruik een bibliotheek in [Content]({content_url}).
3. **Uw team.** Nodig in [Team]({team_url}) mensen uit om u te helpen.
4. **Meld u zelf aan om te bidden** op de [pagina van uw campagne]({campaign_url}). U krijgt dezelfde e-mails als uw bidders, en u kunt ze allemaal bekijken onder [Email series]({email_series_url}).

Uw campagne kan ook in andere talen worden getoond: zet die aan in [Settings]({settings_url}), onder Languages and time zone.

> “Bid daarom tot de Heere van de oogst dat Hij arbeiders in Zijn oogst uitzendt.” (Mattheüs 9:38)

[button: Uw site openen]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Mensen uitnodigen om te bidden',
      preheader: 'Uw eigen contacten zijn een begin. Zo bereikt u meer mensen.',
      body: `![Mensen aanbidden met opgeheven handen](image:crowd-worship.jpg)

Zodra uw landingspagina klaar is, is het tijd om mensen uit te nodigen om te bidden.

Uw eigen contacten uitnodigen is een mooi begin, maar meestal zijn dat er niet genoeg om een campagne te vullen. Vraag voorgangers, zendelingen en vrienden om ook hun netwerk uit te nodigen.

## Wie staat er op uw lijst?

::: goal people, prayer_time
- Mensen die al eerder met u hebben gebeden
- Uw kerk of huiskring
- Zendingsorganisaties, bedieningen en gebedsnetwerken
- Vrienden en partners in andere landen
:::

::: goal coverage
- Mensen die al eerder met u hebben gebeden
- Uw kerk of huiskring
- Zendingsorganisaties, bedieningen en gebedsnetwerken
- Vrienden en partners in andere landen, die kunnen bidden terwijl het bij u nacht is
:::

Nog op zoek naar ideeën? De [Lijst van 100](${LIST_OF_100_URL}) van Zúme helpt u iedereen op te schrijven die God om u heen heeft geplaatst.

**Vertel een verhaal als u uitnodigt.** Een moment waarop God eerder een gebed verhoorde, helpt mensen te zien waarom dit ertoe doet. Wijs hen op uw landingspagina, vraag hen zich aan te melden voor een gebedstijd, en vraag hen ook anderen uit te nodigen.

> “En laten wij op elkaar letten door elkaar aan te vuren tot liefde en goede werken.” (Hebreeën 10:24)

[button: Landing page openen]({landing_url})`
    },
    'general-c.team': {
      subject: 'Doe het niet alleen',
      preheader: 'Vier mensen die u kunnen helpen uw campagne te leiden.',
      body: `![Handen van verschillende mensen liggen samen op een tafel](image:hands-together.jpg)

U hoeft {campaign} niet alleen te leiden. Zoek mensen die kunnen helpen:

- **Mobilisator in de kerk:** wie in uw kerk kan mensen op de been brengen om te bidden?
- **Maker van content:** wie kan foto's of video's maken over de mensen voor wie u bidt?
- **Technische hulp:** wie kan bidders helpen die vastlopen?
- **Hulp bij vertalen:** wie kan helpen met gebedsinhoud in een andere taal?

Nodig hen uit in [Team]({team_url}). Ze kunnen dan helpen met de landingspagina, de inhoud en de e-mail.

**Bid elke dag voor uw bidders**, dat God door deze campagne in hun hart werkt.

> “Aäron en Hur ondersteunden zijn handen, de een aan de ene en de ander aan de andere kant. Zo bleven zijn handen onbeweeglijk, totdat de zon onderging.” (Exodus 17:12)

[button: Uw team uitnodigen]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Blijven bidden',
      preheader: 'Wat uw bidders krijgen als de campagne eindigt, en wat daarna komt.',
      body: `![Een verrekijker kijkt bij schemering uit over het water](image:looking-ahead.jpg)

Denk alvast na over hoe de mensen die met {campaign} bidden kunnen blijven bidden als de campagne is afgelopen.

Als een campagne eindigt, krijgt iedereen die bidt een bedankmail: hoe vaak ze hebben gebeden, uw bericht en één knop. De pagina van de campagne vraagt hen daarna hun verhalen te delen over wat God heeft gedaan.

## Voordat de campagne eindigt

- **Schrijf uw bedankbericht.** Open in [Campaigns]({campaigns_url}) de campagne en vul het veld Thank-you message in.
- **Kies wat er daarna komt.** De knop kan hen uitnodigen voor uw volgende campagne, of hen wijzen op uw kerk, een groep of een ander gebedsinitiatief.
- **Plan om de verhalen te delen** die mensen insturen.

Prayer.Tools bestaat voor discipelschap door gebed. Gebed verandert de mensen en plaatsen waarvoor we bidden, en het verandert ons terwijl we bidden.

> “En laten wij niet moe worden goed te doen, want te zijner tijd zullen wij oogsten, als wij het niet opgeven.” (Galaten 6:9)

[button: Uw bedankbericht schrijven]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Wie zou er nog een campagne kunnen leiden?',
      preheader: 'Vertel over Prayer.Tools aan iemand die een volk of plaats op het hart draagt.',
      body: `![Vrienden staan bij zonsondergang samen op een heuvel](image:friends-together.jpg)

Bedankt dat u met {campaign} mensen hebt samengebracht in gebed. Alleen God weet wat al die gebeden hebben gedaan.

Kent u iemand die een volk, een plaats of een gebeurtenis op het hart draagt? Ook die persoon zou een gebedscampagne kunnen leiden. Vertel hoe het voor u was om {campaign} te leiden, en laat diegene vandaag nog kennismaken met Prayer.Tools: [prayer.tools](https://prayer.tools)

**We horen graag uw verhaal.** Beantwoord deze e-mail en vertel ons hoe het ging.

> “En wat u van mij gehoord hebt onder vele getuigen, vertrouw dat toe aan trouwe mensen die bekwaam zijn om ook anderen te onderwijzen.” (2 Timotheüs 2:2)`
    }
  }
}

export default nl
