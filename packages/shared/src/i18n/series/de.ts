import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const de: SeriesLanguage = {
  common: {
    greeting: 'Hallo {name},',
    greeting_none: 'Hallo,',
    champion_reason: 'Du erhältst diese E-Mail, weil du auf Prayer.Tools eine Gebetskampagne gestartet hast.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Warum wir im Ramadan beten',
      preheader: 'Ein Monat, in dem viele Muslime Gott mehr suchen als sonst im Jahr.',
      body: `![Ein Mann betet mit erhobenen Händen](image:worship-hands.jpg)

Danke, dass du dich angemeldet hast, um in diesem Ramadan mit {site} zu beten. Wir schicken dir ein paar kurze E-Mails, die dich auf das Beten vorbereiten.

## Warum im Ramadan für Muslime beten?

Der Ramadan ist eine der fünf Säulen des Islam. Etwa 30 Tage lang fasten Muslime von der Morgendämmerung bis zum Sonnenuntergang. In dieser Zeit suchen viele Gott so, wie sie es im übrigen Jahr nicht tun. Darum ist es eine besonders gute Zeit, Gott zu bitten, dass er sich ihnen zeigt und ihnen seine Wahrheit offenbart.

> „Ja, ihr werdet mich suchen und finden, wenn ihr von ganzem Herzen nach mir verlangen werdet; und ich werde mich von euch finden lassen, spricht der Herr.“ (Jeremia 29,13–14)

Beten verändert auch dich: Wenn du für Muslime betest, lässt Gott deine Liebe zu ihnen wachsen und zieht dich näher zu sich.

## So funktionieren deine Gebetszeiten

- Vor jeder Gebetszeit bekommst du eine Erinnerung mit einem Link zu den Gebetsanliegen des Tages.
- Verbringe deine Gebetszeit in Gottes Gegenwart und lass dich von den Gebetsanliegen beim Beten leiten.
- Überlege, ob du andere einladen möchtest, mit dir zu beten.

Möchtest du deine Gebetszeiten oder Erinnerungen ändern?

[button: Meine Gebetszeiten verwalten]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Was dich erwartet, wenn es Zeit zum Beten ist',
      preheader: 'Tägliche Gebetsanliegen, ein Timer, der dich begleitet, und ein paar Tipps.',
      body: `![Ein Fernglas blickt in der Abenddämmerung über das Wasser](image:looking-ahead.jpg)

Ob du schon seit Jahren betest oder ob das neu für dich ist: So sehen deine Gebetszeiten im Ramadan aus.

## Jede Gebetszeit

- **Eine Erinnerung** kommt vor jeder Gebetszeit, mit einem Link zu den Gebetsanliegen des Tages.
- **Jeder Tag hat eigene Gebetsanliegen**, die auf der Bibel gründen und sich auf die Menschen richten, für die du betest.
- **Ein Timer** auf der Gebetsseite zählt deine Gebetszeit herunter und gibt einen Ton, wenn sie vorbei ist. Fünfzehn Minuten am Tag ergeben über den Ramadan etwa 7½ Stunden.

Such dir einen ruhigen Ort, an den du immer wieder zurückkommen kannst, schalte dein Handy stumm und nimm deine Bibel mit. Lass dir Zeit: Wenn du länger als 15 Minuten betest, wunderbar!

**Schreib auf, was Gott tut.** Während du betest, erlebst du vielleicht eine Gebetserhörung, spürst seinen Frieden, bekommst ein Wort oder Bild von ihm oder entdeckst eine neue Liebe zu den Menschen, für die du betest. Schreib es auf und überlege, wem du erzählen kannst, was Gott getan hat.

> „Du aber, wenn du betest, geh in dein Kämmerlein und schließe deine Türe zu und bete zu deinem Vater, der im Verborgenen ist; und dein Vater, der ins Verborgene sieht, wird es dir öffentlich vergelten.“ (Matthäus 6,6)

[button: Meine Gebetsseite öffnen]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Wer könnte mit dir beten?',
      preheader: 'Jeder, der mitmacht, trägt zu den Gebeten bei, die vor Gott aufsteigen.',
      body: `![Freunde stehen bei Sonnenuntergang zusammen auf einem Hügel](image:friends-together.jpg)

Danke, dass du in diesem Ramadan mit {site} betest. Würdest du jemanden einladen, mit dir zu beten?

In der Offenbarung steigen die Gebete von Gottes Volk wie Weihrauch vor seinen Thron auf. Jeder Mensch, den du einlädst, trägt zu diesem Opfer bei.

> „…sie hatten jeder eine Harfe und eine goldene Schale voll Räucherwerk; das sind die Gebete der Heiligen.“ (Offenbarung 5,8)

**Frag den Herrn, wen du einladen könntest.** Achte darauf, ob er dir jemanden in den Sinn bringt:

- Freunde und Familie
- deine Gemeinde oder dein Hauskreis
- Menschen, mit denen du arbeitest oder studierst

Noch auf der Suche nach Ideen? Die [Liste der 100](${LIST_OF_100_URL}) von Zúme hilft dir, die Menschen aufzuschreiben, die Gott um dich herum gestellt hat.

Erzähl ihnen, warum du dich angemeldet hast, und schick ihnen den Link, damit sie sich auch anmelden können. Jemanden zum Beten einzuladen gehört dazu, ein Jünger zu sein, der Jünger macht.

[button: Jemanden zum Beten einladen]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'In zwei Tagen beginnt der Ramadan',
      preheader: 'Ein paar Dinge, die du vor deiner ersten Gebetszeit tun kannst.',
      body: `![Eine Hand schreibt in ein Tagebuch](image:journal.jpg)

Der Ramadan beginnt am {starts_on}. Ein paar Dinge, die du vor deiner ersten Gebetszeit tun kannst:

- **Prüfe deine Gebetszeiten** und trag sie in deinen Kalender ein.
- **Wähle deinen Ort:** einen ruhigen Platz, an den du jedes Mal zurückkommen kannst.
- **Bitte Gott**, dein Herz vorzubereiten, und auch die Herzen der Menschen, für die du betest.

> „Seid ausdauernd im Gebet und wacht darin mit Danksagung.“ (Kolosser 4,2)

[button: Meine Gebetszeiten verwalten]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Gemeinsam beten',
      preheader: 'Du hast dich angemeldet, um allein zu beten. Darum lohnt es sich, auch mit anderen zu beten.',
      body: `![Hände verschiedener Menschen liegen zusammen auf einem Tisch](image:hands-together.jpg)

Wahrscheinlich hast du dich angemeldet, um allein zu beten. Hast du schon daran gedacht, in diesem Ramadan auch mit jemand anderem zu beten?

Gemeinsames Beten hilft dir dranzubleiben, und es zeigt anderen, wie man betet. So machen Jünger Jünger: nicht nur, indem sie beten, sondern indem sie anderen helfen zu beten.

## Drei Wege, wie du anfangen kannst

- **Beim Essen oder bei einem Kaffee:** Bete die Gebetsanliegen des Tages mit einem Freund, einer Kollegin oder deiner Familie durch.
- **Mit deinem Hauskreis oder deiner Gemeinde:** Teile die Gebetsanliegen und betet für die Menschen, für die deine Kampagne betet.
- **Online:** Lade andere zu einem kurzen Videoanruf ein, um gemeinsam zu beten, einmal oder jede Woche im Ramadan.

> „Denn wo zwei oder drei in meinem Namen versammelt sind, da bin ich in ihrer Mitte.“ (Matthäus 18,20)

[button: Meine Gebetsseite öffnen]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Das Gebet hört nicht auf, wenn der Ramadan endet',
      preheader: 'Wie du weiter beten und im Gebet wachsen kannst.',
      body: `![Eine Hand schreibt in ein Tagebuch](image:journal.jpg)

Danke, dass du den Ramadan über mit {site} gebetet hast. Gott hat jedes deiner Gebete gehört.

Das Gebet für die Nationen muss hier nicht aufhören:

- **Behalte deine Gebetszeit bei.** Die Gewohnheit, die du aufgebaut hast, ist ein Geschenk. Bete jeden Tag zur selben Zeit für dieselben Menschen.
- **Mach bei einer anderen Kampagne mit.** Gebetskampagnen gibt es das ganze Jahr über, für Volksgruppen, Orte und Ereignisse.
- **Wachse weiter im Gebet.** Der Gebetszyklus führt dich durch 12 Arten zu beten, die die Bibel uns lehrt, jeweils fünf Minuten lang. Nutze ihn für dich selbst, und teile ihn mit jemandem, dem du hilfst, Jesus nachzufolgen.

> „Betet ohne Unterlass!“ (1. Thessalonicher 5,17)

[button: Den Gebetszyklus ausprobieren](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Deine Gebete zählen',
      preheader: 'Was geschieht, wenn du betest, und wie deine Gebetszeiten funktionieren.',
      body: `![Menschen beten mit erhobenen Händen](image:crowd-worship.jpg)

Danke, dass du dich angemeldet hast, um mit {campaign} zu beten. Wir schicken dir ein paar kurze E-Mails, die dich auf das Beten vorbereiten.

Wenn du betest, wirkt Gott an den Menschen und Orten, für die du betest. Er wirkt auch in dir: Wenn du für andere betest, wächst deine Liebe zu ihnen, und Gott zieht dich näher zu sich.

> „So ermahne ich nun, dass man vor allen Dingen Bitten, Gebete, Fürbitten und Danksagungen darbringe für alle Menschen.“ (1. Timotheus 2,1)

## So funktionieren deine Gebetszeiten

- Vor jeder Gebetszeit bekommst du eine Erinnerung mit einem Link zu den Gebetsanliegen für diese Zeit.
- Verbringe deine Gebetszeit in Gottes Gegenwart und lass dich von den Gebetsanliegen beim Beten leiten.
- Überlege, ob du andere einladen möchtest, mit dir zu beten.

Möchtest du deine Gebetszeiten oder Erinnerungen ändern?

[button: Meine Gebetszeiten verwalten]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Das Beste aus deiner Gebetszeit machen',
      preheader: 'Ein paar Dinge, die helfen, und warum es gut ist aufzuschreiben, was Gott tut.',
      body: `![Ein Fernglas blickt in der Abenddämmerung über das Wasser](image:looking-ahead.jpg)

Ob du schon seit Jahren betest oder ob das neu für dich ist: Ein paar Dinge helfen.

## Was eine gute Gebetszeit ausmacht

- Such dir einen ruhigen Ort, an den du jedes Mal zurückkommen kannst.
- Schalte die Benachrichtigungen auf deinem Handy stumm.
- Nimm deine Bibel mit und lies die Verse in den Gebetsanliegen langsam.
- Lass dir Zeit. Wenn du länger betest als geplant, wunderbar!

**Schreib auf, was Gott tut.** Während du betest, erlebst du vielleicht eine Gebetserhörung, spürst seinen Frieden, bekommst ein Wort oder Bild von ihm oder entdeckst eine neue Liebe zu den Menschen, für die du betest. Schreib es auf und überlege, wem du erzählen kannst, was Gott getan hat.

> „Du aber, wenn du betest, geh in dein Kämmerlein und schließe deine Türe zu und bete zu deinem Vater, der im Verborgenen ist; und dein Vater, der ins Verborgene sieht, wird es dir öffentlich vergelten.“ (Matthäus 6,6)

[button: Meine Gebetsseite öffnen]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Wer könnte mit dir beten?',
      preheader: 'Jeder, der mitmacht, trägt zu den Gebeten bei, die vor Gott aufsteigen.',
      body: `![Freunde stehen bei Sonnenuntergang zusammen auf einem Hügel](image:friends-together.jpg)

Danke, dass du mit {campaign} betest. Würdest du jemanden einladen, mit dir zu beten?

In der Offenbarung steigen die Gebete von Gottes Volk wie Weihrauch vor seinen Thron auf. Jeder Mensch, den du einlädst, trägt zu diesem Opfer bei.

> „…sie hatten jeder eine Harfe und eine goldene Schale voll Räucherwerk; das sind die Gebete der Heiligen.“ (Offenbarung 5,8)

**Frag den Herrn, wen du einladen könntest.** Achte darauf, ob er dir jemanden in den Sinn bringt:

- Freunde und Familie
- deine Gemeinde oder dein Hauskreis
- Menschen, mit denen du arbeitest oder studierst

Wenn dir keine Namen einfallen, hilft dir die [Liste der 100](${LIST_OF_100_URL}) von Zúme, die Menschen aufzuschreiben, die Gott um dich herum gestellt hat.

Erzähl ihnen, warum du dich angemeldet hast, und schick ihnen den Link, damit sie sich auch anmelden können. Jemanden zum Beten einzuladen gehört dazu, ein Jünger zu sein, der Jünger macht.

[button: Jemanden zum Beten einladen]({share_url})`
    },
    'general-i.together': {
      subject: 'Gemeinsam beten',
      preheader: 'Du hast dich angemeldet, um allein zu beten. Darum lohnt es sich, auch mit anderen zu beten.',
      body: `![Hände verschiedener Menschen liegen zusammen auf einem Tisch](image:hands-together.jpg)

Wahrscheinlich hast du dich angemeldet, um allein zu beten. Hast du schon daran gedacht, auch mit jemand anderem zu beten?

Gemeinsames Beten hilft dir dranzubleiben, und es zeigt anderen, wie man betet. So machen Jünger Jünger: nicht nur, indem sie beten, sondern indem sie anderen helfen zu beten.

## Drei Wege, wie du anfangen kannst

- **Beim Essen oder bei einem Kaffee:** Bete die Gebetsanliegen mit einem Freund, einer Kollegin oder deiner Familie durch.
- **Mit deinem Hauskreis oder deiner Gemeinde:** Teile die Gebetsanliegen und betet für die Menschen, für die deine Kampagne betet.
- **Online:** Lade andere zu einem kurzen Videoanruf ein, um gemeinsam zu beten, einmal oder jede Woche.

> „Denn wo zwei oder drei in meinem Namen versammelt sind, da bin ich in ihrer Mitte.“ (Matthäus 18,20)

[button: Meine Gebetsseite öffnen]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Im Gebet wachsen',
      preheader: 'Wie du weiter im Gebet wachsen kannst.',
      body: `![Eine Hand schreibt in ein Tagebuch](image:journal.jpg)

Danke, dass du mit {campaign} betest. Gott hat jedes deiner Gebete gehört.

So kannst du weiter im Gebet wachsen: **Der Gebetszyklus** führt dich durch 12 Arten zu beten, die die Bibel uns lehrt, jeweils fünf Minuten lang. Am Ende hast du eine Stunde lang gebetet. Nutze ihn für dich selbst, und teile ihn mit jemandem, dem du hilfst, Jesus nachzufolgen.

> „Herr, lehre uns beten, wie auch Johannes seine Jünger lehrte!“ (Lukas 11,1)

[button: Den Gebetszyklus ausprobieren](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Willkommen! Du leitest jetzt eine Gebetskampagne',
      preheader: 'Danke, dass du eine Ramadan-Kampagne gestartet hast. So machst du alles startklar.',
      body: `![Ein Mann betet mit erhobenen Händen](image:worship-hands.jpg)

::: goal people
Danke, dass du bei {site} eine Ramadan-Kampagne gestartet hast! Damit gehörst du zu Menschen auf der ganzen Welt, die andere sammeln, um im Ramadan für Muslime zu beten.
:::

::: goal prayer_time
Danke, dass du bei {site} eine Ramadan-Kampagne gestartet hast! Damit gehörst du zu Menschen auf der ganzen Welt, die im Ramadan Tag für Tag Stunden an Gebet für Muslime zusammenbringen.
:::

::: goal coverage
Danke, dass du bei {site} eine Ramadan-Kampagne gestartet hast! Damit gehörst du zu Menschen auf der ganzen Welt, die andere sammeln, um im Ramadan rund um die Uhr für Muslime zu beten.
:::

Wer eine Kampagne leitet, lädt nicht nur zum Beten ein, sondern hilft anderen, beten zu lernen. Das ist Jüngerschaft, und sie ist das Herzstück von Prayer.Tools.

## Die ersten Schritte

1. **Deine Landingpage.** Das ist die Seite, die du teilst. Füge unter [Landing page]({landing_url}) deine Vision und ein Foto hinzu.
2. **Deine Gebetsinhalte.** Das sind die Gebetsanliegen, die deine Beter bei jeder Gebetszeit sehen. Prayer.Tools stellt für den Ramadan Anliegen für 30 Tage bereit. Wenn du die Inhalte für dieses Jahr noch nicht siehst, werden sie noch vorbereitet. Unter [Content]({content_url}) kannst du auch eigene hinzufügen.
3. **Dein Team.** Lade unter [Team]({team_url}) Menschen ein, die dir helfen.
4. **Melde dich selbst zum Beten an**, auf der [Seite deiner Kampagne]({campaign_url}). Du bekommst dieselben E-Mails wie deine Beter und kannst sie alle unter [Email series]({email_series_url}) ansehen.

Deine Kampagne kann auch in anderen Sprachen angezeigt werden: Schalte sie unter [Settings]({settings_url}) bei „Languages and time zone“ ein.

> „Darum bittet den Herrn der Ernte, dass er Arbeiter in seine Ernte aussende!“ (Matthäus 9,38)

[button: Deine Seite öffnen]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Menschen zum Beten einladen',
      preheader: 'Deine eigenen Kontakte sind ein Anfang. So erreichst du mehr Menschen.',
      body: `![Menschen beten mit erhobenen Händen](image:crowd-worship.jpg)

Sobald deine Landingpage fertig ist, ist es Zeit, Menschen einzuladen, für die Muslime zu beten, die Gott dir aufs Herz gelegt hat.

::: goal people
**Nenne deine Zahl.** Deine Kampagne zählt, wie viele Menschen sich zum Beten anmelden. Sag beim Einladen, wie viele du erreichen möchtest: Eine klare Zahl hilft ihnen zu sehen, dass sie Teil von etwas Größerem sind.
:::

::: goal prayer_time
**Denk in Gebetsstunden.** Deine Kampagne zählt zusammen, wie viel Gebet die Menschen jeden Tag zusagen. Jede Gebetszeit zählt: Vier Menschen, die je 15 Minuten beten, ergeben eine Stunde Gebet am Tag.
:::

::: goal coverage
**Wie viele Menschen brauchst du?** Damit alle 24 Stunden abgedeckt sind, braucht es 96 Menschen, die täglich 15 Minuten beten. Manche Stunden sind schwer zu füllen, besonders mitten in der Nacht, wenn die meisten deiner Beter am selben Ort leben. Peile deshalb etwa 200 Menschen an. Such auch nach Netzwerken in anderen Zeitzonen, etwa einer Gemeinde auf der anderen Seite der Welt.
:::

Deine eigenen Kontakte einzuladen ist ein guter Anfang, aber meist reichen sie nicht, um eine Kampagne zu füllen. Bitte Pastoren, Missionare und Freunde, auch ihre Netzwerke einzuladen.

## Wer steht auf deiner Liste?

::: goal people, prayer_time
- Menschen, die schon einmal mit dir gebetet haben
- Deine Gemeinde oder dein Hauskreis
- Missionswerke, Dienste und Gebetsnetzwerke
- Freunde und Partner in anderen Ländern
:::

::: goal coverage
- Menschen, die schon einmal mit dir gebetet haben
- Deine Gemeinde oder dein Hauskreis
- Missionswerke, Dienste und Gebetsnetzwerke
- Freunde und Partner in anderen Ländern, die beten können, während bei dir Nacht ist
:::

Noch auf der Suche nach Ideen? Die [Liste der 100](${LIST_OF_100_URL}) von Zúme hilft dir, alle aufzuschreiben, die Gott um dich herum gestellt hat.

**Erzähl beim Einladen eine Geschichte.** Wenn du erzählst, wie Gott schon einmal Gebet erhört hat, verstehen die Menschen, warum das wichtig ist. Verweise sie auf deine Landingpage, bitte sie, sich anzumelden und im Ramadan täglich 15 Minuten zu beten, und bitte sie, auch andere einzuladen.

> „Und lasst uns aufeinander achtgeben, damit wir uns gegenseitig anspornen zur Liebe und zu guten Werken.“ (Hebräer 10,24)

[button: Landing page öffnen]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Du musst das nicht allein machen',
      preheader: 'Vier Menschen, die dir helfen könnten, deine Ramadan-Kampagne zu leiten.',
      body: `![Hände verschiedener Menschen liegen zusammen auf einem Tisch](image:hands-together.jpg)

Du musst deine Ramadan-Kampagne nicht allein leiten. Halte Ausschau nach Menschen, die helfen könnten:

- **Mobilisierer in der Gemeinde:** Wer in deiner Gemeinde kann Menschen zum Beten zusammenrufen?
- **Inhalte erstellen:** Wer kann Fotos oder Videos über die Menschen machen, für die du betest?
- **Technikhilfe:** Wer kann Betern helfen, die nicht weiterkommen?
- **Übersetzungshilfe:** Wer kann bei Gebetsinhalten in einer anderen Sprache helfen?

Lade sie unter [Team]({team_url}) ein. Sie können dann bei der Landingpage, den Inhalten und den E-Mails helfen.

**Bete jeden Tag für deine Beter**, dass Gott durch diese Kampagne in ihren Herzen wirkt.

> „Aaron aber und Hur stützten seine Hände, auf jeder Seite einer. So blieben seine Hände fest, bis die Sonne unterging.“ (2. Mose 17,12)

[button: Dein Team einladen]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Wer könnte noch eine Ramadan-Kampagne leiten?',
      preheader: 'Erzähl jemandem von Prayer.Tools, dem ein muslimisches Volk auf dem Herzen liegt.',
      body: `![Freunde stehen bei Sonnenuntergang zusammen auf einem Hügel](image:friends-together.jpg)

Kennst du jemanden, dem ein muslimisches Volk oder ein muslimisch geprägter Ort auf dem Herzen liegt? Auch diese Person könnte eine eigene Ramadan-Gebetskampagne leiten.

Erzähl ihr, wie es für dich war, deine Kampagne zu leiten, und stell ihr noch heute Prayer.Tools vor: [prayer.tools](https://prayer.tools)

> „Und was du von mir gehört hast vor vielen Zeugen, das vertraue treuen Menschen an, die fähig sein werden, auch andere zu lehren.“ (2. Timotheus 2,2)`
    },
    'ramadan-c.gaps': {
      subject: 'Noch eine Woche',
      preheader: 'Sieh, wie nah du deinem Ziel bist und wie du es erreichst.',
      body: `![Hände halten in der Abendsonne einen Globus](image:globe-in-hand.jpg)

Der Ramadan beginnt am {starts_on}. So nutzt du die letzte Woche am besten.

::: goal people
**Sieh nach, wie nah du dran bist.** Unter [Stats]({stats_url}) siehst du, wie viele Menschen sich bisher angemeldet haben, verglichen mit deinem Ziel.

## Erreiche dein Ziel

- Bitte alle, die sich angemeldet haben, noch eine weitere Person einzuladen.
- Bitte einen Hauskreis oder eine Gemeinde, sich gemeinsam anzumelden.
- Teile deine Landingpage noch einmal und sag dazu, wie viele Menschen du noch brauchst.
:::

::: goal prayer_time
**Sieh nach, wie nah du dran bist.** Unter [Stats]({stats_url}) siehst du, wie viel Gebet die Menschen bisher täglich zugesagt haben, verglichen mit deinem Ziel.

## Erreiche dein Ziel

- Bitte alle, die sich angemeldet haben, noch eine weitere Person einzuladen. Jede neue Gebetszeit erhöht die Summe.
- Bitte einen Hauskreis oder eine Gemeinde, gemeinsam eine Stunde am Tag zu übernehmen.
- Teile deine Landingpage noch einmal und sag dazu, wie viel Gebet noch fehlt.
:::

::: goal coverage
**Sieh nach, welche Stunden noch offen sind.** Unter [Stats]({stats_url}) siehst du, in welchen Stunden des Tages jemand betet und welche noch leer sind. Die Stunden mitten in der Nacht sind meist am schwersten zu füllen.

## Füll die Lücken

- Bitte jemanden im Ausland, deine Nachtstunden zu übernehmen. Dort ist es dann Tag.
- Bitte einen Hauskreis oder eine Gemeinde, gemeinsam einen Block von Stunden zu übernehmen.
- Teile deine Landingpage noch einmal und nenne die Stunden, die noch offen sind.
:::

**Bereite deine Beter vor.** Schick allen, die sich angemeldet haben, unter [Email]({email_url}) eine kurze Nachricht: Danke ihnen, erinnere sie daran, wann es losgeht, und bitte sie, noch eine Person einzuladen.

> „O Jerusalem, ich habe Wächter auf deine Mauern gestellt, die den ganzen Tag und die ganze Nacht nicht einen Augenblick schweigen sollen.“ (Jesaja 62,6)

[button: Stats öffnen]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Wie das Gebet nach dem Ramadan weitergeht',
      preheader: 'Was deine Beter bekommen, wenn der Ramadan endet, und was danach kommt.',
      body: `![Ein Fernglas blickt in der Abenddämmerung über das Wasser](image:looking-ahead.jpg)

Der Ramadan endet in einer Woche. Überlege schon jetzt, wie die Menschen, die mit dir beten, danach weiter beten könnten.

Wenn eine Kampagne endet, bekommen alle, die beten, eine Dankes-E-Mail: wie oft sie gebetet haben, deine Nachricht und einen Button. Die Seite der Kampagne bittet sie dann, ihre Geschichten davon zu erzählen, was Gott getan hat.

## Bevor der Ramadan endet

- **Schreib deine Dankesnachricht.** Öffne unter [Campaigns]({campaigns_url}) die Kampagne und fülle dort „Thank-you message“ aus.
- **Wähle, was als Nächstes kommt.** Der Button kann sie zu deiner nächsten Kampagne einladen oder sie zu deiner Gemeinde, einer Gruppe oder einer anderen Gebetsinitiative führen.
- **Plane, die Geschichten zu teilen**, die Menschen einsenden.

Prayer.Tools gibt es für Jüngerschaft durch Gebet. Gebet verändert die Menschen und Orte, für die wir beten, und es verändert uns, während wir beten.

> „Lasst uns aber im Gutestun nicht müde werden; denn zu seiner Zeit werden wir auch ernten, wenn wir nicht ermatten.“ (Galater 6,9)

[button: Dankesnachricht schreiben]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Danke, dass du in diesem Ramadan eine Gebetskampagne geleitet hast',
      preheader: 'Deine Geschichte, und was als Nächstes kommen könnte.',
      body: `![Die Große Moschee in Mekka](image:mecca.jpg)

Danke, dass du in diesem Ramadan bei {site} eine Gebetskampagne geleitet hast. Nur Gott weiß, was all diese Gebete bewirkt haben.

**Wir würden gern deine Geschichte hören.** Antworte auf diese E-Mail und erzähl uns, wie es gelaufen ist.

## Was als Nächstes kommen könnte

- **Eine kurze Kampagne rund um das Opferfest (Eid al-Adha)**, etwa zwei Monate nach dem Ramadan.
- **Eine fortlaufende Kampagne**, bei der deine Beter ihre Gebetszeit behalten und du Gebetsanliegen für sie schreibst.
- **Die Kampagne von jemand anderem im nächsten Ramadan.** Erzähl jemandem von Prayer.Tools, der eine leiten könnte: [prayer.tools](https://prayer.tools)

> „Erzählt unter den Heiden von seiner Herrlichkeit, unter allen Völkern von seinen Wundern!“ (Psalm 96,3)

[button: Neue Kampagne starten]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Willkommen! Du leitest jetzt eine Gebetskampagne',
      preheader: 'Danke, dass du {campaign} gestartet hast. So machst du alles startklar.',
      body: `![Ein Mann betet mit erhobenen Händen](image:worship-hands.jpg)

Danke, dass du {campaign} gestartet hast! Damit gehörst du zu Menschen auf der ganzen Welt, die andere sammeln, um für Volksgruppen, Orte und Ereignisse zu beten.

Wer eine Kampagne leitet, lädt nicht nur zum Beten ein, sondern hilft anderen, beten zu lernen. Das ist Jüngerschaft, und sie ist das Herzstück von Prayer.Tools.

## Die ersten Schritte

1. **Deine Landingpage.** Das ist die Seite, die du teilst. Füge unter [Landing page]({landing_url}) deine Vision und ein Foto hinzu.
2. **Deine Gebetsinhalte.** Das sind die Gebetsanliegen, die deine Beter bei jeder Gebetszeit sehen. Schreib eigene oder nutze unter [Content]({content_url}) eine Bibliothek.
3. **Dein Team.** Lade unter [Team]({team_url}) Menschen ein, die dir helfen.
4. **Melde dich selbst zum Beten an**, auf der [Seite deiner Kampagne]({campaign_url}). Du bekommst dieselben E-Mails wie deine Beter und kannst sie alle unter [Email series]({email_series_url}) ansehen.

Deine Kampagne kann auch in anderen Sprachen angezeigt werden: Schalte sie unter [Settings]({settings_url}) bei „Languages and time zone“ ein.

> „Darum bittet den Herrn der Ernte, dass er Arbeiter in seine Ernte aussende!“ (Matthäus 9,38)

[button: Deine Seite öffnen]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Menschen zum Beten einladen',
      preheader: 'Deine eigenen Kontakte sind ein Anfang. So erreichst du mehr Menschen.',
      body: `![Menschen beten mit erhobenen Händen](image:crowd-worship.jpg)

Sobald deine Landingpage fertig ist, ist es Zeit, Menschen zum Beten einzuladen.

Deine eigenen Kontakte einzuladen ist ein guter Anfang, aber meist reichen sie nicht, um eine Kampagne zu füllen. Bitte Pastoren, Missionare und Freunde, auch ihre Netzwerke einzuladen.

## Wer steht auf deiner Liste?

::: goal people, prayer_time
- Menschen, die schon einmal mit dir gebetet haben
- Deine Gemeinde oder dein Hauskreis
- Missionswerke, Dienste und Gebetsnetzwerke
- Freunde und Partner in anderen Ländern
:::

::: goal coverage
- Menschen, die schon einmal mit dir gebetet haben
- Deine Gemeinde oder dein Hauskreis
- Missionswerke, Dienste und Gebetsnetzwerke
- Freunde und Partner in anderen Ländern, die beten können, während bei dir Nacht ist
:::

Noch auf der Suche nach Ideen? Die [Liste der 100](${LIST_OF_100_URL}) von Zúme hilft dir, alle aufzuschreiben, die Gott um dich herum gestellt hat.

**Erzähl beim Einladen eine Geschichte.** Wenn du erzählst, wie Gott schon einmal Gebet erhört hat, verstehen die Menschen, warum das wichtig ist. Verweise sie auf deine Landingpage, bitte sie, sich für eine Gebetszeit anzumelden, und bitte sie, auch andere einzuladen.

> „Und lasst uns aufeinander achtgeben, damit wir uns gegenseitig anspornen zur Liebe und zu guten Werken.“ (Hebräer 10,24)

[button: Landing page öffnen]({landing_url})`
    },
    'general-c.team': {
      subject: 'Du musst das nicht allein machen',
      preheader: 'Vier Menschen, die dir helfen könnten, deine Kampagne zu leiten.',
      body: `![Hände verschiedener Menschen liegen zusammen auf einem Tisch](image:hands-together.jpg)

Du musst {campaign} nicht allein leiten. Halte Ausschau nach Menschen, die helfen könnten:

- **Mobilisierer in der Gemeinde:** Wer in deiner Gemeinde kann Menschen zum Beten zusammenrufen?
- **Inhalte erstellen:** Wer kann Fotos oder Videos über die Menschen machen, für die du betest?
- **Technikhilfe:** Wer kann Betern helfen, die nicht weiterkommen?
- **Übersetzungshilfe:** Wer kann bei Gebetsinhalten in einer anderen Sprache helfen?

Lade sie unter [Team]({team_url}) ein. Sie können dann bei der Landingpage, den Inhalten und den E-Mails helfen.

**Bete jeden Tag für deine Beter**, dass Gott durch diese Kampagne in ihren Herzen wirkt.

> „Aaron aber und Hur stützten seine Hände, auf jeder Seite einer. So blieben seine Hände fest, bis die Sonne unterging.“ (2. Mose 17,12)

[button: Dein Team einladen]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Damit das Gebet weitergeht',
      preheader: 'Was deine Beter bekommen, wenn die Kampagne endet, und was danach kommt.',
      body: `![Ein Fernglas blickt in der Abenddämmerung über das Wasser](image:looking-ahead.jpg)

Überlege schon jetzt, wie die Menschen, die mit {campaign} beten, weiter beten könnten, wenn die Kampagne zu Ende ist.

Wenn eine Kampagne endet, bekommen alle, die beten, eine Dankes-E-Mail: wie oft sie gebetet haben, deine Nachricht und einen Button. Die Seite der Kampagne bittet sie dann, ihre Geschichten davon zu erzählen, was Gott getan hat.

## Bevor die Kampagne endet

- **Schreib deine Dankesnachricht.** Öffne unter [Campaigns]({campaigns_url}) die Kampagne und fülle dort „Thank-you message“ aus.
- **Wähle, was als Nächstes kommt.** Der Button kann sie zu deiner nächsten Kampagne einladen oder sie zu deiner Gemeinde, einer Gruppe oder einer anderen Gebetsinitiative führen.
- **Plane, die Geschichten zu teilen**, die Menschen einsenden.

Prayer.Tools gibt es für Jüngerschaft durch Gebet. Gebet verändert die Menschen und Orte, für die wir beten, und es verändert uns, während wir beten.

> „Lasst uns aber im Gutestun nicht müde werden; denn zu seiner Zeit werden wir auch ernten, wenn wir nicht ermatten.“ (Galater 6,9)

[button: Dankesnachricht schreiben]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Wer könnte noch eine Kampagne leiten?',
      preheader: 'Erzähl jemandem von Prayer.Tools, dem ein Volk oder ein Ort auf dem Herzen liegt.',
      body: `![Freunde stehen bei Sonnenuntergang zusammen auf einem Hügel](image:friends-together.jpg)

Danke, dass du mit {campaign} Menschen zum Gebet gesammelt hast. Nur Gott weiß, was all diese Gebete bewirkt haben.

Kennst du jemanden, dem ein Volk, ein Ort oder ein Ereignis auf dem Herzen liegt? Auch diese Person könnte eine Gebetskampagne leiten. Erzähl ihr, wie es für dich war, {campaign} zu leiten, und stell ihr noch heute Prayer.Tools vor: [prayer.tools](https://prayer.tools)

**Wir würden gern deine Geschichte hören.** Antworte auf diese E-Mail und erzähl uns, wie es gelaufen ist.

> „Und was du von mir gehört hast vor vielen Zeugen, das vertraue treuen Menschen an, die fähig sein werden, auch andere zu lehren.“ (2. Timotheus 2,2)`
    }
  }
}

export default de
