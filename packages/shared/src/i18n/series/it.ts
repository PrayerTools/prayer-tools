import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const it: SeriesLanguage = {
  common: {
    greeting: 'Ciao {name},',
    greeting_none: 'Ciao,',
    champion_reason: 'Ricevi questa email perché hai avviato una campagna di preghiera su Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Perché preghiamo durante il Ramadan',
      preheader: 'Un mese in cui molti musulmani cercano Dio più che in qualsiasi altro momento.',
      body: `![Un uomo in adorazione con le mani alzate](image:worship-hands.jpg)

Grazie per esserti iscritto per pregare con {site} durante questo Ramadan. Ti invieremo alcune brevi email per aiutarti a prepararti a pregare.

## Perché pregare per i musulmani durante il Ramadan?

Il Ramadan è uno dei cinque pilastri dell'islam. Per circa 30 giorni i musulmani digiunano dall'alba al tramonto. È un tempo in cui molti cercano Dio come non fanno nel resto dell'anno: per questo è un momento ideale per chiedere a Dio di rivelare loro sé stesso e la sua verità.

> "Voi mi cercherete e mi troverete, perché mi cercherete con tutto il vostro cuore." (Geremia 29:13)

La preghiera cambia anche te: mentre preghi per i musulmani, Dio fa crescere il tuo amore per loro e ti avvicina a sé.

## Come funzionano i tuoi momenti di preghiera

- Prima di ogni momento di preghiera riceverai un promemoria con un link ai punti di preghiera del giorno.
- Vivi il tuo momento di preghiera alla presenza di Dio e lasciati guidare dai punti di preghiera.
- Pensa a invitare altri a pregare con te.

Vuoi cambiare i tuoi momenti di preghiera o i promemoria?

[button: Gestisci i miei momenti di preghiera]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Cosa ti aspetta quando è ora di pregare',
      preheader: 'Punti di preghiera per ogni giorno, un timer che ti guida e qualche consiglio.',
      body: `![Un binocolo rivolto verso il mare al tramonto](image:looking-ahead.jpg)

Che tu preghi da anni o che sia una novità per te, ecco come saranno i tuoi momenti di preghiera durante il Ramadan.

## A ogni momento di preghiera

- **Un promemoria** arriva prima di ogni momento di preghiera, con un link ai punti di preghiera del giorno.
- **Ogni giorno ha i suoi punti di preghiera**, basati sulla Scrittura e centrati sulle persone per cui preghi.
- **Un timer** nella pagina di preghiera fa il conto alla rovescia del tuo momento di preghiera e suona quando è finito. Quindici minuti al giorno fanno circa 7 ore e mezza in tutto il Ramadan.

Trova un posto tranquillo in cui tornare ogni volta, metti il telefono in silenzioso e porta la tua Bibbia. Non avere fretta: se preghi più di 15 minuti, ancora meglio!

**Annota quello che Dio fa.** Mentre preghi, potresti vedere una preghiera esaudita, sentire la sua pace, ricevere da lui una parola o un'immagine, o scoprire un amore nuovo per le persone per cui preghi. Scrivilo e pensa a raccontare a qualcuno quello che Dio ha fatto.

> "Ma tu, quando preghi, entra nella tua cameretta e, chiusa la porta, rivolgi la preghiera al Padre tuo che è nel segreto; e il Padre tuo, che vede nel segreto, te ne darà la ricompensa." (Matteo 6:6)

[button: Apri la mia pagina di preghiera]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Chi potrebbe pregare con te?',
      preheader: 'Ogni persona che si unisce aggiunge preghiere a quelle che salgono davanti a Dio.',
      body: `![Amici insieme su una collina al tramonto](image:friends-together.jpg)

Grazie per pregare con {site} durante questo Ramadan. Inviteresti qualcuno a pregare con te?

Nell'Apocalisse le preghiere del popolo di Dio salgono davanti al suo trono come incenso. Ogni persona che inviti si aggiunge a questa offerta.

> "…ciascuno con una cetra e delle coppe d' oro piene di profumi, che sono le preghiere dei santi." (Apocalisse 5:8)

**Chiedi al Signore chi potresti invitare.** Guarda se ti fa venire in mente qualcuno:

- amici e familiari
- la tua chiesa o il tuo piccolo gruppo
- le persone con cui lavori o studi

Cerchi ancora idee? La [Lista dei 100](${LIST_OF_100_URL}) di Zúme ti aiuta a scrivere i nomi delle persone che Dio ha messo intorno a te.

Racconta loro perché ti sei iscritto e manda anche a loro il link per iscriversi. Invitare qualcuno a pregare fa parte dell'essere un discepolo che fa discepoli.

[button: Invita qualcuno a pregare]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Il Ramadan inizia tra due giorni',
      preheader: 'Alcune cose da fare prima del tuo primo momento di preghiera.',
      body: `![Una mano che scrive su un diario](image:journal.jpg)

Il Ramadan inizia il {starts_on}. Alcune cose da fare prima del tuo primo momento di preghiera:

- **Controlla i tuoi momenti di preghiera** e aggiungili al tuo calendario.
- **Scegli il tuo posto:** un luogo tranquillo in cui tornare ogni volta.
- **Chiedi a Dio** di preparare il tuo cuore e il cuore delle persone per cui preghi.

> "Perseverate nella preghiera, vegliando in essa con rendimento di grazie." (Colossesi 4:2)

[button: Gestisci i miei momenti di preghiera]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Pregare insieme',
      preheader: 'Ti sei iscritto per pregare da solo. Ecco perché pregare anche con altri.',
      body: `![Mani di persone diverse appoggiate insieme su un tavolo](image:hands-together.jpg)

Probabilmente ti sei iscritto per pregare da solo. Hai pensato di pregare anche con qualcun altro durante questo Ramadan?

Pregare insieme ti aiuta ad andare avanti e mostra agli altri come pregare. È così che i discepoli fanno discepoli: non solo pregando, ma aiutando altri a pregare.

## Tre modi per iniziare

- **Durante un pasto o un caffè:** prega con i punti di preghiera del giorno insieme a un amico, un collega o la tua famiglia.
- **Con il tuo piccolo gruppo o la tua chiesa:** condividi i punti di preghiera e pregate per le persone per cui prega la tua campagna.
- **Online:** invita altri a una breve videochiamata per pregare insieme, una volta o ogni settimana del Ramadan.

> "Poiché dove due o tre sono riuniti nel mio nome, lì sono io in mezzo a loro." (Matteo 18:20)

[button: Apri la mia pagina di preghiera]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'La preghiera non finisce con il Ramadan',
      preheader: 'Modi per continuare a pregare e a crescere nella preghiera.',
      body: `![Una mano che scrive su un diario](image:journal.jpg)

Grazie per aver pregato durante tutto il Ramadan con {site}. Dio ha ascoltato ognuna delle tue preghiere.

La preghiera per le nazioni non deve finire qui:

- **Mantieni il tuo momento di preghiera.** L'abitudine che hai costruito è un dono. Tieni lo stesso orario ogni giorno e prega per le stesse persone.
- **Unisciti a un'altra campagna.** Le campagne di preghiera si svolgono tutto l'anno, per popoli, luoghi ed eventi.
- **Continua a crescere nella preghiera.** Il Ciclo di preghiera ti guida attraverso 12 modi in cui la Bibbia ci insegna a pregare, cinque minuti ciascuno. Usalo da solo e condividilo con qualcuno che stai aiutando a seguire Gesù.

> "Non cessate mai di pregare." (1 Tessalonicesi 5:17)

[button: Prova il Ciclo di preghiera](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Le tue preghiere contano',
      preheader: 'Cosa succede quando preghi e come funzionano i tuoi momenti di preghiera.',
      body: `![Persone in adorazione con le mani alzate](image:crowd-worship.jpg)

Grazie per esserti iscritto per pregare con {campaign}. Ti invieremo alcune brevi email per aiutarti a prepararti a pregare.

Quando preghi, Dio opera nelle persone e nei luoghi per cui preghi. E opera anche in te: pregare per gli altri fa crescere il tuo amore per loro e ti avvicina a lui.

> "Esorto dunque, prima di ogni altra cosa, che si facciano suppliche, preghiere, intercessioni, ringraziamenti per tutti gli uomini." (1 Timoteo 2:1)

## Come funzionano i tuoi momenti di preghiera

- Prima di ogni momento di preghiera riceverai un promemoria con un link ai punti di preghiera per quel momento.
- Vivi il tuo momento di preghiera alla presenza di Dio e lasciati guidare dai punti di preghiera.
- Pensa a invitare altri a pregare con te.

Vuoi cambiare i tuoi momenti di preghiera o i promemoria?

[button: Gestisci i miei momenti di preghiera]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Vivere al meglio il tuo momento di preghiera',
      preheader: 'Alcune cose che aiutano, e perché annotare quello che Dio fa.',
      body: `![Un binocolo rivolto verso il mare al tramonto](image:looking-ahead.jpg)

Che tu preghi da anni o che sia una novità per te, alcune cose possono aiutarti.

## Le chiavi per un buon momento di preghiera

- Trova un posto tranquillo in cui tornare ogni volta.
- Disattiva le notifiche del telefono.
- Porta la tua Bibbia e leggi lentamente i versetti dei punti di preghiera.
- Non avere fretta. Se preghi più a lungo del previsto, ancora meglio!

**Annota quello che Dio fa.** Mentre preghi, potresti vedere una preghiera esaudita, sentire la sua pace, ricevere da lui una parola o un'immagine, o scoprire un amore nuovo per le persone per cui preghi. Scrivilo e pensa a raccontare a qualcuno quello che Dio ha fatto.

> "Ma tu, quando preghi, entra nella tua cameretta e, chiusa la porta, rivolgi la preghiera al Padre tuo che è nel segreto; e il Padre tuo, che vede nel segreto, te ne darà la ricompensa." (Matteo 6:6)

[button: Apri la mia pagina di preghiera]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Chi potrebbe pregare con te?',
      preheader: 'Ogni persona che si unisce aggiunge preghiere a quelle che salgono davanti a Dio.',
      body: `![Amici insieme su una collina al tramonto](image:friends-together.jpg)

Grazie per pregare con {campaign}. Inviteresti qualcuno a pregare con te?

Nell'Apocalisse le preghiere del popolo di Dio salgono davanti al suo trono come incenso. Ogni persona che inviti si aggiunge a questa offerta.

> "…ciascuno con una cetra e delle coppe d' oro piene di profumi, che sono le preghiere dei santi." (Apocalisse 5:8)

**Chiedi al Signore chi potresti invitare.** Guarda se ti fa venire in mente qualcuno:

- amici e familiari
- la tua chiesa o il tuo piccolo gruppo
- le persone con cui lavori o studi

Se non ti viene in mente nessun nome, la [Lista dei 100](${LIST_OF_100_URL}) di Zúme ti aiuta a scrivere i nomi delle persone che Dio ha messo intorno a te.

Racconta loro perché ti sei iscritto e manda anche a loro il link per iscriversi. Invitare qualcuno a pregare fa parte dell'essere un discepolo che fa discepoli.

[button: Invita qualcuno a pregare]({share_url})`
    },
    'general-i.together': {
      subject: 'Pregare insieme',
      preheader: 'Ti sei iscritto per pregare da solo. Ecco perché pregare anche con altri.',
      body: `![Mani di persone diverse appoggiate insieme su un tavolo](image:hands-together.jpg)

Probabilmente ti sei iscritto per pregare da solo. Hai pensato di pregare anche con qualcun altro?

Pregare insieme ti aiuta ad andare avanti e mostra agli altri come pregare. È così che i discepoli fanno discepoli: non solo pregando, ma aiutando altri a pregare.

## Tre modi per iniziare

- **Durante un pasto o un caffè:** prega con i punti di preghiera insieme a un amico, un collega o la tua famiglia.
- **Con il tuo piccolo gruppo o la tua chiesa:** condividi i punti di preghiera e pregate per le persone per cui prega la tua campagna.
- **Online:** invita altri a una breve videochiamata per pregare insieme, una volta o ogni settimana.

> "Poiché dove due o tre sono riuniti nel mio nome, lì sono io in mezzo a loro." (Matteo 18:20)

[button: Apri la mia pagina di preghiera]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Crescere nella preghiera',
      preheader: 'Un modo per continuare a crescere nella preghiera.',
      body: `![Una mano che scrive su un diario](image:journal.jpg)

Grazie per pregare con {campaign}. Dio ha ascoltato ognuna delle tue preghiere.

Ecco un modo per continuare a crescere nella preghiera: **il Ciclo di preghiera** ti guida attraverso 12 modi in cui la Bibbia ci insegna a pregare, cinque minuti ciascuno. Alla fine avrai pregato per un'ora. Usalo da solo e condividilo con qualcuno che stai aiutando a seguire Gesù.

> "Signore, insegnaci a pregare come anche Giovanni ha insegnato ai suoi discepoli." (Luca 11:1)

[button: Prova il Ciclo di preghiera](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Benvenuto tra i responsabili di campagna',
      preheader: 'Grazie per aver avviato una campagna per il Ramadan. Ecco come prepararla.',
      body: `![Un uomo in adorazione con le mani alzate](image:worship-hands.jpg)

::: goal people
Grazie per aver avviato una campagna per il Ramadan su {site}! Ti sei unito a responsabili di tutto il mondo che radunano persone per pregare per i musulmani durante il Ramadan.
:::

::: goal prayer_time
Grazie per aver avviato una campagna per il Ramadan su {site}! Ti sei unito a responsabili di tutto il mondo che raccolgono ogni giorno ore di preghiera per i musulmani durante il Ramadan.
:::

::: goal coverage
Grazie per aver avviato una campagna per il Ramadan su {site}! Ti sei unito a responsabili di tutto il mondo che radunano persone per pregare 24 ore su 24, 7 giorni su 7, per i musulmani durante il Ramadan.
:::

Come responsabile, non ti limiti a invitare le persone a pregare: aiuti altri a imparare a pregare. Questo è fare discepoli, ed è il cuore di Prayer.Tools.

## Per iniziare

1. **La tua pagina di presentazione.** È la pagina che condividi. Aggiungi la tua visione e una foto in [Landing page]({landing_url}).
2. **I tuoi contenuti di preghiera.** Sono i punti di preghiera che i tuoi intercessori vedranno ogni volta che pregano. Prayer.Tools ne fornisce per tutti i 30 giorni del Ramadan. Se non vedi ancora i contenuti di quest'anno, sono ancora in preparazione. Puoi anche aggiungere i tuoi in [Content]({content_url}).
3. **La tua squadra.** Invita delle persone ad aiutarti in [Team]({team_url}).
4. **Iscriviti anche tu per pregare** nella [pagina della tua campagna]({campaign_url}). Riceverai le stesse email dei tuoi intercessori e potrai vederle tutte in [Email series]({email_series_url}).

La tua campagna può essere mostrata anche in altre lingue: attivale in [Settings]({settings_url}), alla voce Languages and time zone.

> "Pregate dunque il Signore della mèsse che mandi degli operai nella sua mèsse." (Matteo 9:38)

[button: Apri il tuo sito]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Invitare le persone a pregare',
      preheader: 'I tuoi contatti sono un inizio. Ecco come arrivare più lontano.',
      body: `![Persone in adorazione con le mani alzate](image:crowd-worship.jpg)

Quando la tua pagina di presentazione è pronta, è il momento di invitare le persone a pregare per il popolo musulmano che Dio ti ha messo nel cuore.

::: goal people
**Fissa un numero.** La tua campagna conta quante persone si iscrivono per pregare. Quando inviti qualcuno, digli a quante persone punti: un numero chiaro aiuta a vedere che si fa parte di qualcosa di più grande.
:::

::: goal prayer_time
**Ragiona in ore di preghiera.** La tua campagna somma il tempo di preghiera che le persone si impegnano a dare ogni giorno. Ogni momento di preghiera conta: quattro persone che pregano 15 minuti ciascuna fanno un'ora di preghiera al giorno.
:::

::: goal coverage
**Di quante persone hai bisogno?** Servono 96 persone che pregano 15 minuti al giorno per coprire tutte le 24 ore. Alcune ore sono difficili da coprire, soprattutto nel cuore della notte quando la maggior parte dei tuoi intercessori vive nello stesso posto, quindi punta a circa 200 persone. Cerca anche reti in altri fusi orari, come una chiesa dall'altra parte del mondo.
:::

Invitare i tuoi contatti è un ottimo inizio, ma di solito non basta a riempire una campagna. Chiedi anche a pastori, missionari e amici di invitare le loro reti.

## Chi c'è nella tua lista?

::: goal people, prayer_time
- Persone che hanno già pregato con te
- La tua chiesa o il tuo piccolo gruppo
- Organizzazioni missionarie, ministeri e reti di preghiera
- Amici e partner in altri paesi
:::

::: goal coverage
- Persone che hanno già pregato con te
- La tua chiesa o il tuo piccolo gruppo
- Organizzazioni missionarie, ministeri e reti di preghiera
- Amici e partner in altri paesi, che possono pregare mentre da te è notte
:::

Cerchi ancora idee? La [Lista dei 100](${LIST_OF_100_URL}) di Zúme ti aiuta a scrivere i nomi di tutte le persone che Dio ha messo intorno a te.

**Racconta una storia quando inviti.** Una volta in cui Dio ha già risposto alla preghiera aiuta le persone a capire perché è importante. Indirizzale alla tua pagina di presentazione, chiedi loro di iscriversi per pregare 15 minuti al giorno durante il Ramadan e di invitare a loro volta altre persone.

> "Facciamo attenzione gli uni agli altri per stimolarci all' amore e alle buone opere." (Ebrei 10:24)

[button: Apri la tua pagina di presentazione]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Non farlo da solo',
      preheader: 'Quattro persone che potrebbero aiutarti a guidare la tua campagna per il Ramadan.',
      body: `![Mani di persone diverse appoggiate insieme su un tavolo](image:hands-together.jpg)

Non devi guidare da solo la tua campagna per il Ramadan. Cerca persone che potrebbero aiutarti:

- **Mobilitatore nella chiesa:** chi nella tua chiesa può coinvolgere le persone nella preghiera?
- **Creatore di contenuti:** chi può fare foto o video sulle persone per cui preghi?
- **Aiuto tecnico:** chi può aiutare gli intercessori che si bloccano?
- **Aiuto per le traduzioni:** chi può aiutare con i contenuti di preghiera in un'altra lingua?

Invitali in [Team]({team_url}). Potranno aiutarti con la pagina di presentazione, i contenuti e le email.

**Prega ogni giorno per i tuoi intercessori**, perché Dio operi nei loro cuori attraverso questa campagna.

> "Aaronne e Cur gli tenevano le mani alzate, uno da una parte e l' altro dall' altra. Così le sue mani rimasero ferme fino al tramonto del sole." (Esodo 17:12)

[button: Invita la tua squadra]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Chi altro potrebbe guidare una campagna per il Ramadan?',
      preheader: 'Fai conoscere Prayer.Tools a qualcuno che porta nel cuore un popolo musulmano.',
      body: `![Amici insieme su una collina al tramonto](image:friends-together.jpg)

Conosci qualcuno che porta nel cuore un popolo o un luogo musulmano? Anche questa persona potrebbe guidare una sua campagna di preghiera per il Ramadan.

Raccontale com'è guidare la tua e falle conoscere Prayer.Tools oggi stesso: [prayer.tools](https://prayer.tools)

> "E le cose che hai udite da me in presenza di molti testimoni, affidale a uomini fedeli, che siano capaci di insegnarle anche ad altri." (2 Timoteo 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Manca una settimana',
      preheader: 'Guarda quanto sei vicino al tuo obiettivo e come raggiungerlo.',
      body: `![Mani che tengono un mappamondo nella luce della sera](image:globe-in-hand.jpg)

Il Ramadan inizia il {starts_on}. Ecco come sfruttare al meglio l'ultima settimana.

::: goal people
**Guarda quanto sei vicino.** [Stats]({stats_url}) mostra quante persone si sono iscritte finora rispetto al tuo obiettivo.

## Raggiungi il tuo obiettivo

- Chiedi a ogni iscritto di invitare un'altra persona.
- Chiedi a un piccolo gruppo o a una chiesa di iscriversi insieme.
- Condividi ancora una volta la tua pagina di presentazione, dicendo quante persone mancano.
:::

::: goal prayer_time
**Guarda quanto sei vicino.** [Stats]({stats_url}) mostra quanto tempo di preghiera le persone si sono impegnate a dare ogni giorno rispetto al tuo obiettivo.

## Raggiungi il tuo obiettivo

- Chiedi a ogni iscritto di invitare un'altra persona. Ogni nuovo momento di preghiera si aggiunge al totale.
- Chiedi a un piccolo gruppo o a una chiesa di prendere insieme un'ora al giorno.
- Condividi ancora una volta la tua pagina di presentazione, dicendo quanta preghiera serve ancora.
:::

::: goal coverage
**Guarda quali ore sono ancora scoperte.** [Stats]({stats_url}) mostra in quali ore del giorno c'è qualcuno che prega e quali sono ancora vuote. Il cuore della notte è di solito il più difficile da coprire.

## Copri i vuoti

- Chiedi a qualcuno all'estero di coprire le tue ore notturne. Da lui è giorno.
- Chiedi a un piccolo gruppo o a una chiesa di prendere insieme una fascia di ore.
- Condividi ancora una volta la tua pagina di presentazione, indicando le ore ancora scoperte.
:::

**Prepara i tuoi intercessori.** Manda a tutti gli iscritti un breve messaggio da [Email]({email_url}): ringraziali, ricorda loro quando si inizia e chiedi loro di invitare un'altra persona.

> "Sulle tue mura, Gerusalemme, io ho posto delle sentinelle; non taceranno mai, né giorno né notte." (Isaia 62:6)

[button: Apri Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Continuare a pregare dopo il Ramadan',
      preheader: 'Cosa ricevono i tuoi intercessori quando il Ramadan finisce, e cosa viene dopo.',
      body: `![Un binocolo rivolto verso il mare al tramonto](image:looking-ahead.jpg)

Il Ramadan finisce tra una settimana. Pensa fin d'ora a come le persone che pregano con te potrebbero continuare a pregare quando sarà finito.

Quando una campagna termina, tutti quelli che pregano ricevono un'email di ringraziamento: quante volte hanno pregato, il tuo messaggio e un pulsante. Poi la pagina della campagna chiede loro di raccontare cosa ha fatto Dio.

## Prima che il Ramadan finisca

- **Scrivi il tuo messaggio di ringraziamento.** In [Campaigns]({campaigns_url}) apri la campagna e compila il campo Thank-you message.
- **Scegli cosa viene dopo.** Il pulsante può invitarli alla tua prossima campagna o indirizzarli alla tua chiesa, a un gruppo o a un'altra iniziativa di preghiera.
- **Prevedi di condividere le testimonianze** che le persone invieranno.

Prayer.Tools esiste per fare discepoli attraverso la preghiera. La preghiera trasforma le persone e i luoghi per cui preghiamo, e trasforma anche noi mentre preghiamo.

> "Non ci scoraggiamo di fare il bene; perché, se non ci stanchiamo, mieteremo a suo tempo." (Galati 6:9)

[button: Scrivi il tuo messaggio di ringraziamento]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Grazie per aver mobilitato la preghiera in questo Ramadan',
      preheader: 'La tua storia e cosa potrebbe venire dopo.',
      body: `![La Grande Moschea della Mecca](image:mecca.jpg)

Grazie per aver mobilitato la preghiera in questo Ramadan con {site}. Solo Dio sa tutto quello che quelle preghiere hanno compiuto.

**Ci piacerebbe sentire la tua storia.** Rispondi a questa email e raccontaci com'è andata.

## Cosa potrebbe venire dopo

- **Una breve campagna intorno all'Eid al-Adha**, circa due mesi dopo il Ramadan.
- **Una campagna continuativa** in cui i tuoi intercessori mantengono il loro momento di preghiera e tu scrivi per loro i punti di preghiera.
- **La campagna di qualcun altro il prossimo Ramadan.** Fai conoscere Prayer.Tools a qualcuno che potrebbe guidarne una: [prayer.tools](https://prayer.tools)

> "Proclamate la sua gloria fra le nazioni e i suoi prodigi fra tutti i popoli!" (Salmo 96:3)

[button: Avvia una nuova campagna]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Benvenuto tra i responsabili di campagna',
      preheader: 'Grazie per aver avviato {campaign}. Ecco come preparare la tua campagna.',
      body: `![Un uomo in adorazione con le mani alzate](image:worship-hands.jpg)

Grazie per aver avviato {campaign}! Ti sei unito a responsabili di tutto il mondo che radunano persone per pregare per popoli, luoghi ed eventi.

Come responsabile, non ti limiti a invitare le persone a pregare: aiuti altri a imparare a pregare. Questo è fare discepoli, ed è il cuore di Prayer.Tools.

## Per iniziare

1. **La tua pagina di presentazione.** È la pagina che condividi. Aggiungi la tua visione e una foto in [Landing page]({landing_url}).
2. **I tuoi contenuti di preghiera.** Sono i punti di preghiera che i tuoi intercessori vedranno ogni volta che pregano. Scrivi i tuoi o usa una libreria in [Content]({content_url}).
3. **La tua squadra.** Invita delle persone ad aiutarti in [Team]({team_url}).
4. **Iscriviti anche tu per pregare** nella [pagina della tua campagna]({campaign_url}). Riceverai le stesse email dei tuoi intercessori e potrai vederle tutte in [Email series]({email_series_url}).

La tua campagna può essere mostrata anche in altre lingue: attivale in [Settings]({settings_url}), alla voce Languages and time zone.

> "Pregate dunque il Signore della mèsse che mandi degli operai nella sua mèsse." (Matteo 9:38)

[button: Apri il tuo sito]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Invitare le persone a pregare',
      preheader: 'I tuoi contatti sono un inizio. Ecco come arrivare più lontano.',
      body: `![Persone in adorazione con le mani alzate](image:crowd-worship.jpg)

Quando la tua pagina di presentazione è pronta, è il momento di invitare le persone a pregare.

Invitare i tuoi contatti è un ottimo inizio, ma di solito non basta a riempire una campagna. Chiedi anche a pastori, missionari e amici di invitare le loro reti.

## Chi c'è nella tua lista?

::: goal people, prayer_time
- Persone che hanno già pregato con te
- La tua chiesa o il tuo piccolo gruppo
- Organizzazioni missionarie, ministeri e reti di preghiera
- Amici e partner in altri paesi
:::

::: goal coverage
- Persone che hanno già pregato con te
- La tua chiesa o il tuo piccolo gruppo
- Organizzazioni missionarie, ministeri e reti di preghiera
- Amici e partner in altri paesi, che possono pregare mentre da te è notte
:::

Cerchi ancora idee? La [Lista dei 100](${LIST_OF_100_URL}) di Zúme ti aiuta a scrivere i nomi di tutte le persone che Dio ha messo intorno a te.

**Racconta una storia quando inviti.** Una volta in cui Dio ha già risposto alla preghiera aiuta le persone a capire perché è importante. Indirizzale alla tua pagina di presentazione, chiedi loro di iscriversi per un momento di preghiera e di invitare a loro volta altre persone.

> "Facciamo attenzione gli uni agli altri per stimolarci all' amore e alle buone opere." (Ebrei 10:24)

[button: Apri la tua pagina di presentazione]({landing_url})`
    },
    'general-c.team': {
      subject: 'Non farlo da solo',
      preheader: 'Quattro persone che potrebbero aiutarti a guidare la tua campagna.',
      body: `![Mani di persone diverse appoggiate insieme su un tavolo](image:hands-together.jpg)

Non devi guidare {campaign} da solo. Cerca persone che potrebbero aiutarti:

- **Mobilitatore nella chiesa:** chi nella tua chiesa può coinvolgere le persone nella preghiera?
- **Creatore di contenuti:** chi può fare foto o video sulle persone per cui preghi?
- **Aiuto tecnico:** chi può aiutare gli intercessori che si bloccano?
- **Aiuto per le traduzioni:** chi può aiutare con i contenuti di preghiera in un'altra lingua?

Invitali in [Team]({team_url}). Potranno aiutarti con la pagina di presentazione, i contenuti e le email.

**Prega ogni giorno per i tuoi intercessori**, perché Dio operi nei loro cuori attraverso questa campagna.

> "Aaronne e Cur gli tenevano le mani alzate, uno da una parte e l' altro dall' altra. Così le sue mani rimasero ferme fino al tramonto del sole." (Esodo 17:12)

[button: Invita la tua squadra]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Continuare a pregare',
      preheader: 'Cosa ricevono i tuoi intercessori quando la campagna finisce, e cosa viene dopo.',
      body: `![Un binocolo rivolto verso il mare al tramonto](image:looking-ahead.jpg)

Pensa fin d'ora a come le persone che pregano con {campaign} potrebbero continuare a pregare dopo la fine della campagna.

Quando una campagna termina, tutti quelli che pregano ricevono un'email di ringraziamento: quante volte hanno pregato, il tuo messaggio e un pulsante. Poi la pagina della campagna chiede loro di raccontare cosa ha fatto Dio.

## Prima della fine

- **Scrivi il tuo messaggio di ringraziamento.** In [Campaigns]({campaigns_url}) apri la campagna e compila il campo Thank-you message.
- **Scegli cosa viene dopo.** Il pulsante può invitarli alla tua prossima campagna o indirizzarli alla tua chiesa, a un gruppo o a un'altra iniziativa di preghiera.
- **Prevedi di condividere le testimonianze** che le persone invieranno.

Prayer.Tools esiste per fare discepoli attraverso la preghiera. La preghiera trasforma le persone e i luoghi per cui preghiamo, e trasforma anche noi mentre preghiamo.

> "Non ci scoraggiamo di fare il bene; perché, se non ci stanchiamo, mieteremo a suo tempo." (Galati 6:9)

[button: Scrivi il tuo messaggio di ringraziamento]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Chi altro potrebbe guidare una campagna?',
      preheader: 'Fai conoscere Prayer.Tools a qualcuno che porta nel cuore un popolo o un luogo.',
      body: `![Amici insieme su una collina al tramonto](image:friends-together.jpg)

Grazie per aver mobilitato la preghiera con {campaign}. Solo Dio sa tutto quello che quelle preghiere hanno compiuto.

Conosci qualcuno che porta nel cuore un popolo, un luogo o un evento? Anche questa persona potrebbe guidare una campagna di preghiera. Raccontale com'è stato guidare {campaign} e falle conoscere Prayer.Tools oggi stesso: [prayer.tools](https://prayer.tools)

**Ci piacerebbe sentire la tua storia.** Rispondi a questa email e raccontaci com'è andata.

> "E le cose che hai udite da me in presenza di molti testimoni, affidale a uomini fedeli, che siano capaci di insegnarle anche ad altri." (2 Timoteo 2:2)`
    }
  }
}

export default it
