import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const ro: SeriesLanguage = {
  common: {
    greeting: 'Bună ziua, {name},',
    greeting_none: 'Bună ziua,',
    champion_reason: 'Primiți acest e-mail pentru că ați început o campanie de rugăciune pe Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'De ce ne rugăm în timpul Ramadanului',
      preheader: 'O lună în care mulți musulmani Îl caută pe Dumnezeu mai mult decât în orice altă perioadă.',
      body: `![Un bărbat care se închină cu mâinile ridicate](image:worship-hands.jpg)

Vă mulțumim că v-ați înscris să vă rugați cu {site} în acest Ramadan. Vă vom trimite câteva e-mailuri scurte, care să vă ajute să vă pregătiți pentru rugăciune.

## De ce să ne rugăm pentru musulmani în timpul Ramadanului?

Ramadanul este unul dintre cei cinci stâlpi ai islamului. Timp de aproximativ 30 de zile, musulmanii postesc din zori până la apusul soarelui. În această perioadă, mulți Îl caută pe Dumnezeu cum nu o fac în restul anului. De aceea este un moment minunat să-I cerem lui Dumnezeu să li Se descopere, pe Sine și adevărul Său.

> „Mă veți căuta și Mă veți găsi, dacă Mă veți căuta din toată inima.” (Ieremia 29:13)

Rugăciunea vă schimbă și pe dumneavoastră: în timp ce vă rugați pentru musulmani, Dumnezeu vă crește dragostea pentru ei și vă apropie de El.

## Cum funcționează orele de rugăciune

- Înainte de fiecare oră de rugăciune veți primi un memento cu un link către subiectele de rugăciune ale zilei.
- Petreceți timpul de rugăciune în prezența lui Dumnezeu și lăsați subiectele de rugăciune să vă călăuzească rugăciunile.
- Gândiți-vă să-i invitați și pe alții să se roage cu dumneavoastră.

Doriți să schimbați orele de rugăciune sau mementourile?

[button: Gestionați orele de rugăciune]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Ce vă așteaptă când este timpul pentru rugăciune',
      preheader: 'Subiecte de rugăciune pentru fiecare zi, un cronometru care vă ghidează și câteva sfaturi.',
      body: `![Un binoclu îndreptat spre apă, la amurg](image:looking-ahead.jpg)

Fie că vă rugați de ani de zile, fie că totul este nou pentru dumneavoastră, iată cum vor arăta orele de rugăciune din Ramadan.

## La fiecare oră de rugăciune

- **Un memento** vine înainte de fiecare oră de rugăciune, cu un link către subiectele de rugăciune ale zilei.
- **Fiecare zi are subiectele ei de rugăciune**, întemeiate pe Scriptură și îndreptate spre oamenii pentru care vă rugați.
- **Un cronometru** de pe pagina de rugăciune numără timpul de rugăciune și sună când s-a terminat. Cincisprezece minute pe zi înseamnă aproximativ 7 ore și jumătate în tot Ramadanul.

Găsiți un loc liniștit la care să puteți reveni, opriți sunetul telefonului și luați-vă Biblia. Nu vă grăbiți: dacă vă rugați mai mult de 15 minute, cu atât mai bine!

**Notați ce face Dumnezeu.** În timp ce vă rugați, s-ar putea să vedeți o rugăciune ascultată, să simțiți pacea Lui, să primiți de la El un cuvânt sau o imagine, ori să descoperiți o dragoste nouă pentru oamenii pentru care vă rugați. Scrieți totul și gândiți-vă să povestiți și altcuiva ce a făcut Dumnezeu.

> „Tu însă, când te rogi, intră în odăița ta, încuie ușa după tine și roagă‑te Tatălui tău, Care este în ascuns, iar Tatăl tău, Care vede în ascuns, îți va răsplăti.” (Matei 6:6)

[button: Deschideți pagina de rugăciune]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Cine s-ar putea ruga cu dumneavoastră?',
      preheader: 'Fiecare persoană care se alătură adaugă la rugăciunile care se înalță înaintea lui Dumnezeu.',
      body: `![Prieteni stând împreună pe un deal, la apus](image:friends-together.jpg)

Vă mulțumim că vă rugați cu {site} în acest Ramadan. Ați vrea să invitați pe cineva să se roage cu dumneavoastră?

În Apocalipsa, rugăciunile poporului lui Dumnezeu se înalță înaintea tronului Său ca tămâia. Fiecare persoană pe care o invitați adaugă la această jertfă.

> „Fiecare avea câte o kithara și vase de aur pline cu tămâie — care sunt rugăciunile sfinților.” (Apocalipsa 5:8)

**Întrebați-L pe Domnul pe cine ați putea invita.** Vedeți dacă vă aduce pe cineva în minte:

- prieteni și familie
- biserica sau grupul de casă
- colegi de serviciu sau de studiu

Mai căutați idei? [Lista celor 100](${LIST_OF_100_URL}) de la Zúme vă ajută să notați oamenii pe care Dumnezeu i-a pus în jurul dumneavoastră.

Spuneți-le de ce v-ați înscris și trimiteți-le linkul, ca să se înscrie și ei. Să invitați pe cineva la rugăciune face parte din a fi un ucenic care face ucenici.

[button: Invitați pe cineva să se roage]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Ramadanul începe peste două zile',
      preheader: 'Câteva lucruri de făcut înainte de prima oră de rugăciune.',
      body: `![O mână care scrie într-un jurnal](image:journal.jpg)

Ramadanul începe pe {starts_on}. Câteva lucruri de făcut înainte de prima oră de rugăciune:

- **Verificați-vă orele de rugăciune** și adăugați-le în calendar.
- **Alegeți-vă locul:** un loc liniștit la care să puteți reveni de fiecare dată.
- **Cereți-I lui Dumnezeu** să vă pregătească inima, și inimile oamenilor pentru care vă rugați.

> „Stăruiți în rugăciune! Vegheați în ea cu mulțumire!” (Coloseni 4:2)

[button: Gestionați orele de rugăciune]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Rugăciunea împreună',
      preheader: 'V-ați înscris să vă rugați pe cont propriu. Iată de ce merită să vă rugați și cu alții.',
      body: `![Mâinile mai multor oameni, așezate împreună pe o masă](image:hands-together.jpg)

Probabil v-ați înscris să vă rugați pe cont propriu. V-ați gândit să vă rugați în acest Ramadan și împreună cu altcineva?

Rugăciunea împreună vă ajută să nu renunțați și le arată altora cum să se roage. Așa fac ucenicii ucenici: nu doar rugându-se, ci ajutându-i și pe alții să se roage.

## Trei moduri de a începe

- **La o masă sau la o cafea:** rugați-vă după subiectele de rugăciune ale zilei cu un prieten, un coleg sau cu familia.
- **Cu grupul de casă sau cu biserica:** trimiteți-le subiectele de rugăciune și rugați-vă pentru oamenii pentru care se roagă campania dumneavoastră.
- **Online:** invitați-i pe alții la un apel video scurt, ca să vă rugați împreună, o dată sau în fiecare săptămână din Ramadan.

> „Căci unde sunt adunați doi sau trei în Numele Meu, acolo, în mijlocul lor, sunt și Eu!” (Matei 18:20)

[button: Deschideți pagina de rugăciune]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Rugăciunea nu se oprește când se încheie Ramadanul',
      preheader: 'Moduri în care să continuați să vă rugați și să creșteți în rugăciune.',
      body: `![O mână care scrie într-un jurnal](image:journal.jpg)

Vă mulțumim că v-ați rugat cu {site} în tot Ramadanul. Dumnezeu a auzit fiecare rugăciune a dumneavoastră.

Rugăciunea pentru neamuri nu trebuie să se oprească aici:

- **Păstrați-vă timpul de rugăciune.** Obiceiul pe care l-ați format este un dar. Păstrați aceeași oră în fiecare zi și rugați-vă pentru aceiași oameni.
- **Alăturați-vă altei campanii.** Campaniile de rugăciune au loc tot anul, pentru popoare, locuri și evenimente.
- **Continuați să creșteți în rugăciune.** Ciclul rugăciunii vă călăuzește prin 12 moduri în care Biblia ne învață să ne rugăm, câte cinci minute fiecare. Folosiți-l în rugăciunea personală și împărtășiți-l cu cineva pe care îl ajutați să-L urmeze pe Isus.

> „Rugați‑vă neîncetat!” (1 Tesaloniceni 5:17)

[button: Încercați Ciclul rugăciunii](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Rugăciunile dumneavoastră contează',
      preheader: 'Ce se întâmplă când vă rugați și cum funcționează orele de rugăciune.',
      body: `![Oameni care se închină cu mâinile ridicate](image:crowd-worship.jpg)

Vă mulțumim că v-ați înscris să vă rugați în campania {campaign}. Vă vom trimite câteva e-mailuri scurte, care să vă ajute să vă pregătiți pentru rugăciune.

Când vă rugați, Dumnezeu lucrează în oamenii și în locurile pentru care vă rugați. Lucrează și în dumneavoastră: rugăciunea pentru alții vă crește dragostea pentru ei și vă apropie de El.

> „Vă îndemn deci, înainte de toate, să faceți rugăciuni, mijlociri, cereri, mulțumiri pentru toți oamenii.” (1 Timotei 2:1)

## Cum funcționează orele de rugăciune

- Înainte de fiecare oră de rugăciune veți primi un memento cu un link către subiectele de rugăciune pentru acel moment.
- Petreceți timpul de rugăciune în prezența lui Dumnezeu și lăsați subiectele de rugăciune să vă călăuzească rugăciunile.
- Gândiți-vă să-i invitați și pe alții să se roage cu dumneavoastră.

Doriți să schimbați orele de rugăciune sau mementourile?

[button: Gestionați orele de rugăciune]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Cum să profitați cât mai mult de timpul de rugăciune',
      preheader: 'Câteva lucruri care ajută și de ce merită să notați ce face Dumnezeu.',
      body: `![Un binoclu îndreptat spre apă, la amurg](image:looking-ahead.jpg)

Fie că vă rugați de ani de zile, fie că totul este nou pentru dumneavoastră, câteva lucruri vă pot ajuta.

## Ce ajută la un timp bun de rugăciune

- Găsiți un loc liniștit la care să puteți reveni de fiecare dată.
- Opriți notificările telefonului.
- Luați-vă Biblia și citiți încet versetele din subiectele de rugăciune.
- Nu vă grăbiți. Dacă vă rugați mai mult decât ați plănuit, cu atât mai bine!

**Notați ce face Dumnezeu.** În timp ce vă rugați, s-ar putea să vedeți o rugăciune ascultată, să simțiți pacea Lui, să primiți de la El un cuvânt sau o imagine, ori să descoperiți o dragoste nouă pentru oamenii pentru care vă rugați. Scrieți totul și gândiți-vă să povestiți și altcuiva ce a făcut Dumnezeu.

> „Tu însă, când te rogi, intră în odăița ta, încuie ușa după tine și roagă‑te Tatălui tău, Care este în ascuns, iar Tatăl tău, Care vede în ascuns, îți va răsplăti.” (Matei 6:6)

[button: Deschideți pagina de rugăciune]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Cine s-ar putea ruga cu dumneavoastră?',
      preheader: 'Fiecare persoană care se alătură adaugă la rugăciunile care se înalță înaintea lui Dumnezeu.',
      body: `![Prieteni stând împreună pe un deal, la apus](image:friends-together.jpg)

Vă mulțumim că vă rugați în campania {campaign}. Ați vrea să invitați pe cineva să se roage cu dumneavoastră?

În Apocalipsa, rugăciunile poporului lui Dumnezeu se înalță înaintea tronului Său ca tămâia. Fiecare persoană pe care o invitați adaugă la această jertfă.

> „Fiecare avea câte o kithara și vase de aur pline cu tămâie — care sunt rugăciunile sfinților.” (Apocalipsa 5:8)

**Întrebați-L pe Domnul pe cine ați putea invita.** Vedeți dacă vă aduce pe cineva în minte:

- prieteni și familie
- biserica sau grupul de casă
- colegi de serviciu sau de studiu

Dacă nu vă vine niciun nume în minte, [Lista celor 100](${LIST_OF_100_URL}) de la Zúme vă ajută să notați oamenii pe care Dumnezeu i-a pus în jurul dumneavoastră.

Spuneți-le de ce v-ați înscris și trimiteți-le linkul, ca să se înscrie și ei. Să invitați pe cineva la rugăciune face parte din a fi un ucenic care face ucenici.

[button: Invitați pe cineva să se roage]({share_url})`
    },
    'general-i.together': {
      subject: 'Rugăciunea împreună',
      preheader: 'V-ați înscris să vă rugați pe cont propriu. Iată de ce merită să vă rugați și cu alții.',
      body: `![Mâinile mai multor oameni, așezate împreună pe o masă](image:hands-together.jpg)

Probabil v-ați înscris să vă rugați pe cont propriu. V-ați gândit să vă rugați și împreună cu altcineva?

Rugăciunea împreună vă ajută să nu renunțați și le arată altora cum să se roage. Așa fac ucenicii ucenici: nu doar rugându-se, ci ajutându-i și pe alții să se roage.

## Trei moduri de a începe

- **La o masă sau la o cafea:** rugați-vă după subiectele de rugăciune cu un prieten, un coleg sau cu familia.
- **Cu grupul de casă sau cu biserica:** trimiteți-le subiectele de rugăciune și rugați-vă pentru oamenii pentru care se roagă campania dumneavoastră.
- **Online:** invitați-i pe alții la un apel video scurt, ca să vă rugați împreună, o dată sau în fiecare săptămână.

> „Căci unde sunt adunați doi sau trei în Numele Meu, acolo, în mijlocul lor, sunt și Eu!” (Matei 18:20)

[button: Deschideți pagina de rugăciune]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Creșteți în rugăciune',
      preheader: 'Un mod de a continua să creșteți în rugăciune.',
      body: `![O mână care scrie într-un jurnal](image:journal.jpg)

Vă mulțumim că v-ați rugat în campania {campaign}. Dumnezeu a auzit fiecare rugăciune a dumneavoastră.

Iată un mod de a continua să creșteți în rugăciune: **Ciclul rugăciunii** vă călăuzește prin 12 moduri în care Biblia ne învață să ne rugăm, câte cinci minute fiecare. La final, vă veți fi rugat o oră întreagă. Folosiți-l în rugăciunea personală și împărtășiți-l cu cineva pe care îl ajutați să-L urmeze pe Isus.

> „Doamne, învață‑ne să ne rugăm, așa cum i‑a învățat și Ioan pe ucenicii lui!” (Luca 11:1)

[button: Încercați Ciclul rugăciunii](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Bun venit printre liderii de rugăciune',
      preheader: 'Vă mulțumim că ați început o campanie pentru Ramadan. Iată cum să o pregătiți.',
      body: `![Un bărbat care se închină cu mâinile ridicate](image:worship-hands.jpg)

::: goal people
Vă mulțumim că ați început o campanie pentru Ramadan pe {site}! V-ați alăturat liderilor din întreaga lume care adună oameni să se roage pentru musulmani în timpul Ramadanului.
:::

::: goal prayer_time
Vă mulțumim că ați început o campanie pentru Ramadan pe {site}! V-ați alăturat liderilor din întreaga lume care adună în fiecare zi ore de rugăciune pentru musulmani în timpul Ramadanului.
:::

::: goal coverage
Vă mulțumim că ați început o campanie pentru Ramadan pe {site}! V-ați alăturat liderilor din întreaga lume care adună oameni să se roage 24/7 pentru musulmani în timpul Ramadanului.
:::

Ca lider, nu doar invitați oameni la rugăciune: îi ajutați pe alții să învețe să se roage. Aceasta este ucenicia și se află în inima Prayer.Tools.

## Primii pași

1. **Pagina de prezentare.** Aceasta este pagina pe care o distribuiți. Adăugați viziunea dumneavoastră și o fotografie în [Landing page]({landing_url}).
2. **Conținutul de rugăciune.** Acestea sunt subiectele de rugăciune pe care mijlocitorii le vor vedea de fiecare dată când se roagă. Prayer.Tools oferă subiecte de rugăciune pentru cele 30 de zile ale Ramadanului. Dacă nu vedeți încă subiectele din acest an, înseamnă că sunt încă în pregătire. Puteți adăuga și propriul conținut în [Content]({content_url}).
3. **Echipa.** Invitați oameni să vă ajute în [Team]({team_url}).
4. **Înscrieți-vă și dumneavoastră la rugăciune** pe [pagina campaniei]({campaign_url}). Veți primi aceleași e-mailuri pe care le primesc mijlocitorii și le puteți vedea pe toate în [Email series]({email_series_url}).

Campania poate fi afișată și în alte limbi: activați-le în [Settings]({settings_url}), la Languages and time zone.

> „Deci, rugați‑L fierbinte pe Domnul secerișului să trimită lucrători la secerișul Său!.” (Matei 9:38)

[button: Deschideți site-ul]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Invitați oameni la rugăciune',
      preheader: 'Cunoștințele dumneavoastră sunt un început. Iată cum să ajungeți mai departe.',
      body: `![Oameni care se închină cu mâinile ridicate](image:crowd-worship.jpg)

Când pagina de prezentare este gata, a venit timpul să invitați oameni să se roage pentru poporul musulman pe care Dumnezeu vi l-a pus pe inimă.

::: goal people
**Stabiliți un număr.** Campania numără câte persoane se înscriu la rugăciune. Când invitați oameni, spuneți-le câte persoane vă propuneți să adunați: un număr clar îi ajută să vadă că fac parte din ceva mai mare.
:::

::: goal prayer_time
**Gândiți în ore de rugăciune.** Campania adună tot timpul de rugăciune pe care oamenii și-l asumă în fiecare zi. Fiecare rugăciune contează: patru persoane care se roagă câte 15 minute înseamnă o oră de rugăciune pe zi.
:::

::: goal coverage
**De câți oameni aveți nevoie?** Ca să acoperiți toate cele 24 de ore, sunt necesare 96 de persoane care se roagă câte 15 minute pe zi. Unele ore sunt greu de acoperit, mai ales cele din miezul nopții, când majoritatea mijlocitorilor locuiesc în aceeași zonă, așa că țintiți spre aproximativ 200 de persoane. Căutați și rețele din alte fusuri orare, de exemplu o biserică de pe cealaltă parte a globului.
:::

Să vă invitați cunoștințele este un început foarte bun, dar de obicei nu ajung pentru a umple o campanie. Rugați pastori, misionari și prieteni să-și invite și ei rețelele.

## Pe cine aveți pe listă?

::: goal people, prayer_time
- Oameni care s-au mai rugat cu dumneavoastră
- Biserica sau grupul de casă
- Organizații misionare, lucrări creștine și rețele de rugăciune
- Prieteni și parteneri din alte țări
:::

::: goal coverage
- Oameni care s-au mai rugat cu dumneavoastră
- Biserica sau grupul de casă
- Organizații misionare, lucrări creștine și rețele de rugăciune
- Prieteni și parteneri din alte țări, care se pot ruga cât timp la dumneavoastră este noapte
:::

Mai căutați idei? [Lista celor 100](${LIST_OF_100_URL}) de la Zúme vă ajută să notați pe toți cei pe care Dumnezeu i-a pus în jurul dumneavoastră.

**Spuneți o poveste când invitați.** O întâmplare în care Dumnezeu a ascultat rugăciunea îi ajută pe oameni să vadă de ce contează acest lucru. Trimiteți-i la pagina de prezentare, rugați-i să se înscrie să se roage 15 minute pe zi în timpul Ramadanului și să-i invite și pe alții.

> „Să veghem unii asupra altora, ca să ne îndemnăm la dragoste și la fapte bune.” (Evrei 10:24)

[button: Deschideți pagina de prezentare]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Nu trebuie să duceți totul pe umeri',
      preheader: 'Patru persoane care v-ar putea ajuta să conduceți campania pentru Ramadan.',
      body: `![Mâinile mai multor oameni, așezate împreună pe o masă](image:hands-together.jpg)

Nu trebuie să conduceți campania pentru Ramadan fără ajutor. Căutați oameni care v-ar putea ajuta:

- **Mobilizator în biserică:** cine din biserica dumneavoastră poate aduna oamenii la rugăciune?
- **Creator de conținut:** cine poate face fotografii sau videoclipuri despre oamenii pentru care vă rugați?
- **Ajutor tehnic:** cine îi poate ajuta pe mijlocitorii care se împotmolesc?
- **Ajutor la traducere:** cine poate ajuta cu conținutul de rugăciune în altă limbă?

Invitați-i în [Team]({team_url}). Vor putea ajuta cu pagina de prezentare, conținutul și e-mailurile.

**Rugați-vă în fiecare zi pentru mijlocitori**, ca Dumnezeu să lucreze în inimile lor prin această campanie.

> „Aaron și Hur i‑au sprijinit mâinile, unul de‑o parte, iar altul de cealaltă parte. Și astfel mâinile lui au rămas întinse până la apusul soarelui.” (Exodul 17:12)

[button: Invitați-vă echipa]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Cine altcineva ar putea conduce o campanie pentru Ramadan?',
      preheader: 'Prezentați Prayer.Tools cuiva care poartă pe inimă un popor musulman.',
      body: `![Prieteni stând împreună pe un deal, la apus](image:friends-together.jpg)

Cunoașteți pe cineva care poartă pe inimă un popor sau un loc musulman? Ar putea conduce și el propria campanie de rugăciune pentru Ramadan.

Povestiți-i cum a fost să vă conduceți campania și prezentați-i Prayer.Tools chiar astăzi: [prayer.tools](https://prayer.tools)

> „Și ceea ce ai auzit de la mine înaintea multor martori, încredințează unor oameni de încredere, care să fie în stare să‑i învețe pe alții.” (2 Timotei 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Mai este o săptămână',
      preheader: 'Vedeți cât de aproape sunteți de obiectiv și cum să-l atingeți.',
      body: `![Mâini care țin un glob în lumina soarelui de seară](image:globe-in-hand.jpg)

Ramadanul începe pe {starts_on}. Iată cum să profitați cât mai mult de ultima săptămână.

::: goal people
**Vedeți cât de aproape sunteți.** [Stats]({stats_url}) arată câte persoane s-au înscris până acum, față de obiectivul dumneavoastră.

## Atingeți-vă obiectivul

- Rugați-i pe toți cei înscriși să mai invite o persoană.
- Rugați un grup de casă sau o biserică să se înscrie împreună.
- Distribuiți încă o dată pagina de prezentare și spuneți de câte persoane mai aveți nevoie.
:::

::: goal prayer_time
**Vedeți cât de aproape sunteți.** [Stats]({stats_url}) arată cât timp de rugăciune și-au asumat oamenii pentru fiecare zi, față de obiectivul dumneavoastră.

## Atingeți-vă obiectivul

- Rugați-i pe toți cei înscriși să mai invite o persoană. Fiecare nou timp de rugăciune se adaugă la total.
- Rugați un grup de casă sau o biserică să-și asume împreună o oră pe zi.
- Distribuiți încă o dată pagina de prezentare și spuneți câtă rugăciune mai este nevoie.
:::

::: goal coverage
**Vedeți ce ore sunt încă libere.** [Stats]({stats_url}) arată în ce ore din zi se roagă cineva și care sunt încă goale. Orele din miezul nopții sunt de obicei cel mai greu de acoperit.

## Umpleți golurile

- Rugați pe cineva din străinătate să acopere orele dumneavoastră de noapte. Acolo este zi.
- Rugați un grup de casă sau o biserică să-și asume împreună un interval de ore.
- Distribuiți încă o dată pagina de prezentare și spuneți ce ore sunt încă libere.
:::

**Pregătiți-vă mijlocitorii.** Trimiteți tuturor celor înscriși un mesaj scurt din [Email]({email_url}): mulțumiți-le, amintiți-le când începe și rugați-i să mai invite o persoană.

> „Am pus străjeri pe zidurile tale, Ierusalime! Toată ziua și toată noaptea, neîncetat, ei nu vor tăcea!” (Isaia 62:6)

[button: Deschideți Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Cum continuă rugăciunea după Ramadan',
      preheader: 'Ce primesc mijlocitorii când se încheie Ramadanul și ce urmează.',
      body: `![Un binoclu îndreptat spre apă, la amurg](image:looking-ahead.jpg)

Ramadanul se încheie peste o săptămână. Gândiți-vă din timp cum ar putea cei care se roagă cu dumneavoastră să continue să se roage și după aceea.

Când o campanie se încheie, toți cei care se roagă primesc un e-mail de mulțumire: de câte ori s-au rugat, mesajul dumneavoastră și un buton. Apoi pagina campaniei îi invită să povestească ce a făcut Dumnezeu.

## Înainte să se încheie Ramadanul

- **Scrieți mesajul de mulțumire.** În [Campaigns]({campaigns_url}), deschideți campania și completați câmpul Thank-you message.
- **Alegeți ce urmează.** Butonul îi poate invita la următoarea dumneavoastră campanie sau îi poate îndrepta spre biserica dumneavoastră, spre un grup ori spre o altă inițiativă de rugăciune.
- **Plănuiți să împărtășiți poveștile** pe care le trimit oamenii.

Prayer.Tools există pentru ucenicie prin rugăciune. Rugăciunea îi schimbă pe oamenii și locurile pentru care ne rugăm și ne schimbă și pe noi în timp ce ne rugăm.

> „Să nu obosim făcând binele, căci, la vremea potrivită, vom secera, dacă nu vom cădea de oboseală.” (Galateni 6:9)

[button: Scrieți mesajul de mulțumire]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Vă mulțumim că ați condus rugăciunea în acest Ramadan',
      preheader: 'Povestea dumneavoastră și ce ar putea urma.',
      body: `![Marea Moschee din Mecca](image:mecca.jpg)

Vă mulțumim că ați condus rugăciunea în acest Ramadan cu {site}. Numai Dumnezeu știe tot ce au lucrat aceste rugăciuni.

**Ne-ar plăcea să aflăm povestea dumneavoastră.** Răspundeți la acest e-mail și spuneți-ne cum a fost.

## Ce ar putea urma

- **O campanie scurtă în jurul sărbătorii Eid al-Adha**, la aproximativ două luni după Ramadan.
- **O campanie continuă**, în care mijlocitorii își păstrează timpul de rugăciune, iar dumneavoastră scrieți subiectele de rugăciune pentru ei.
- **Campania altcuiva în Ramadanul următor.** Prezentați Prayer.Tools cuiva care ar putea conduce una: [prayer.tools](https://prayer.tools)

> „Istorisiți printre neamuri slava Lui și printre toate popoarele — minunile Lui!” (Psalmii 96:3)

[button: Începeți o campanie nouă]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Bun venit printre liderii de rugăciune',
      preheader: 'Vă mulțumim că ați început campania {campaign}. Iată cum să o pregătiți.',
      body: `![Un bărbat care se închină cu mâinile ridicate](image:worship-hands.jpg)

Vă mulțumim că ați început campania {campaign}! V-ați alăturat liderilor din întreaga lume care adună oameni să se roage pentru popoare, locuri și evenimente.

Ca lider, nu doar invitați oameni la rugăciune: îi ajutați pe alții să învețe să se roage. Aceasta este ucenicia și se află în inima Prayer.Tools.

## Primii pași

1. **Pagina de prezentare.** Aceasta este pagina pe care o distribuiți. Adăugați viziunea dumneavoastră și o fotografie în [Landing page]({landing_url}).
2. **Conținutul de rugăciune.** Acestea sunt subiectele de rugăciune pe care mijlocitorii le vor vedea de fiecare dată când se roagă. Scrieți-vă propriul conținut sau folosiți o bibliotecă din [Content]({content_url}).
3. **Echipa.** Invitați oameni să vă ajute în [Team]({team_url}).
4. **Înscrieți-vă și dumneavoastră la rugăciune** pe [pagina campaniei]({campaign_url}). Veți primi aceleași e-mailuri pe care le primesc mijlocitorii și le puteți vedea pe toate în [Email series]({email_series_url}).

Campania poate fi afișată și în alte limbi: activați-le în [Settings]({settings_url}), la Languages and time zone.

> „Deci, rugați‑L fierbinte pe Domnul secerișului să trimită lucrători la secerișul Său!.” (Matei 9:38)

[button: Deschideți site-ul]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Invitați oameni la rugăciune',
      preheader: 'Cunoștințele dumneavoastră sunt un început. Iată cum să ajungeți mai departe.',
      body: `![Oameni care se închină cu mâinile ridicate](image:crowd-worship.jpg)

Când pagina de prezentare este gata, a venit timpul să invitați oameni la rugăciune.

Să vă invitați cunoștințele este un început foarte bun, dar de obicei nu ajung pentru a umple o campanie. Rugați pastori, misionari și prieteni să-și invite și ei rețelele.

## Pe cine aveți pe listă?

::: goal people, prayer_time
- Oameni care s-au mai rugat cu dumneavoastră
- Biserica sau grupul de casă
- Organizații misionare, lucrări creștine și rețele de rugăciune
- Prieteni și parteneri din alte țări
:::

::: goal coverage
- Oameni care s-au mai rugat cu dumneavoastră
- Biserica sau grupul de casă
- Organizații misionare, lucrări creștine și rețele de rugăciune
- Prieteni și parteneri din alte țări, care se pot ruga cât timp la dumneavoastră este noapte
:::

Mai căutați idei? [Lista celor 100](${LIST_OF_100_URL}) de la Zúme vă ajută să notați pe toți cei pe care Dumnezeu i-a pus în jurul dumneavoastră.

**Spuneți o poveste când invitați.** O întâmplare în care Dumnezeu a ascultat rugăciunea îi ajută pe oameni să vadă de ce contează acest lucru. Trimiteți-i la pagina de prezentare, rugați-i să se înscrie pentru o oră de rugăciune și să-i invite și pe alții.

> „Să veghem unii asupra altora, ca să ne îndemnăm la dragoste și la fapte bune.” (Evrei 10:24)

[button: Deschideți pagina de prezentare]({landing_url})`
    },
    'general-c.team': {
      subject: 'Nu trebuie să duceți totul pe umeri',
      preheader: 'Patru persoane care v-ar putea ajuta să conduceți campania.',
      body: `![Mâinile mai multor oameni, așezate împreună pe o masă](image:hands-together.jpg)

Nu trebuie să conduceți campania {campaign} fără ajutor. Căutați oameni care v-ar putea ajuta:

- **Mobilizator în biserică:** cine din biserica dumneavoastră poate aduna oamenii la rugăciune?
- **Creator de conținut:** cine poate face fotografii sau videoclipuri despre oamenii pentru care vă rugați?
- **Ajutor tehnic:** cine îi poate ajuta pe mijlocitorii care se împotmolesc?
- **Ajutor la traducere:** cine poate ajuta cu conținutul de rugăciune în altă limbă?

Invitați-i în [Team]({team_url}). Vor putea ajuta cu pagina de prezentare, conținutul și e-mailurile.

**Rugați-vă în fiecare zi pentru mijlocitori**, ca Dumnezeu să lucreze în inimile lor prin această campanie.

> „Aaron și Hur i‑au sprijinit mâinile, unul de‑o parte, iar altul de cealaltă parte. Și astfel mâinile lui au rămas întinse până la apusul soarelui.” (Exodul 17:12)

[button: Invitați-vă echipa]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Cum continuă rugăciunea',
      preheader: 'Ce primesc mijlocitorii când se încheie campania și ce urmează.',
      body: `![Un binoclu îndreptat spre apă, la amurg](image:looking-ahead.jpg)

Gândiți-vă din timp cum ar putea cei care se roagă în campania {campaign} să continue să se roage și după ce aceasta se încheie.

Când o campanie se încheie, toți cei care se roagă primesc un e-mail de mulțumire: de câte ori s-au rugat, mesajul dumneavoastră și un buton. Apoi pagina campaniei îi invită să povestească ce a făcut Dumnezeu.

## Înainte să se încheie

- **Scrieți mesajul de mulțumire.** În [Campaigns]({campaigns_url}), deschideți campania și completați câmpul Thank-you message.
- **Alegeți ce urmează.** Butonul îi poate invita la următoarea dumneavoastră campanie sau îi poate îndrepta spre biserica dumneavoastră, spre un grup ori spre o altă inițiativă de rugăciune.
- **Plănuiți să împărtășiți poveștile** pe care le trimit oamenii.

Prayer.Tools există pentru ucenicie prin rugăciune. Rugăciunea îi schimbă pe oamenii și locurile pentru care ne rugăm și ne schimbă și pe noi în timp ce ne rugăm.

> „Să nu obosim făcând binele, căci, la vremea potrivită, vom secera, dacă nu vom cădea de oboseală.” (Galateni 6:9)

[button: Scrieți mesajul de mulțumire]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Cine altcineva ar putea conduce o campanie?',
      preheader: 'Prezentați Prayer.Tools cuiva care poartă pe inimă un popor sau un loc.',
      body: `![Prieteni stând împreună pe un deal, la apus](image:friends-together.jpg)

Vă mulțumim că ați condus rugăciunea în campania {campaign}. Numai Dumnezeu știe tot ce au lucrat aceste rugăciuni.

Cunoașteți pe cineva care poartă pe inimă un popor, un loc sau un eveniment? Ar putea conduce și el o campanie de rugăciune. Povestiți-i cum a fost să conduceți campania {campaign} și prezentați-i Prayer.Tools chiar astăzi: [prayer.tools](https://prayer.tools)

**Ne-ar plăcea să aflăm povestea dumneavoastră.** Răspundeți la acest e-mail și spuneți-ne cum a fost.

> „Și ceea ce ai auzit de la mine înaintea multor martori, încredințează unor oameni de încredere, care să fie în stare să‑i învețe pe alții.” (2 Timotei 2:2)`
    }
  }
}

export default ro
