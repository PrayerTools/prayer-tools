import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const wo: SeriesLanguage = {
  common: {
    greeting: 'Na nga def {name},',
    greeting_none: 'Na nga def,',
    champion_reason: 'Yaa ngi jot lii ndax tàmbali nga ab kampaañu ñaan ci Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Lu tax nuy ñaan ci weeru Koor',
      preheader: 'Weer wu jullit yu bare di seet Yàlla ni ñu ko dul defe ci yeneen jamono.',
      body: `![Ab góor buy jaamu Yàlla, yékkati loxoom yi](image:worship-hands.jpg)

Jërëjëf ci li nga bindu ngir ñaan ak {site} ci Koor gii. Dinanu la yónne ay email yu gàtt ngir dimbali la nga waajal sa ñaan.

## Lu tax nuy ñaanal jullit yi ci Koor?

Koor mi ngi bokk ci juróomi kenu Lislaam. Ci lu tollu ci 30 bés, jullit yi dañuy woor dale ko fajar ba jant so. Jamono la ju ñu bare di seet Yàlla ni ñu ko dul defe ci yeneen weer yi. Looloo tax mu doon jamono ju baax ngir ñaan Yàlla mu feeñu leen, te won leen dëggam.

> "Su boobaa ngeen làmb, daj ma, ndegam làmbe ngeen seen léppi xol…" (Yeremi 29:13)

Ñaan bi dina la soppi yow itam: bu ngay ñaanal jullit yi, Yàlla dina yokk sa mbëggeel ci ñoom, te jegeñal la ak Moom.

## Naka la say waxtu ñaan di doxe

- Balaa waxtu ñaan bu nekk, dinga jot ab fàttali ak ab lien bu jëm ci gindikaayu ñaanu bés boobu.
- Nekkal ci kanam Yàlla ci sa waxtu ñaan, te jëfandikool gindikaayu ñaan bi ngir mu gindi say ñaan.
- Xalaatal ci woo ñeneen ñu ñaan ak yow.

Ndax danga bëgg a soppi say waxtu ñaan walla say fàttali?

[button: Saytu samay waxtu ñaan]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Li ngay gis bu waxtu ñaan jotee',
      preheader: 'Gindikaayu ñaan bés bu nekk, ab montar buy gindi, ak ay digle.',
      body: `![Ab jumel buy xool ci kaw ndox ci timis](image:looking-ahead.jpg)

Muy ñaan nga ay at walla lii bees na ci yow, lii mooy ni say waxtu ñaan ci Koor di mel.

## Waxtu ñaan bu nekk

- **Ab fàttali** dina ñëw balaa waxtu ñaan bu nekk, ak ab lien bu jëm ci gindikaayu ñaanu bés boobu.
- **Bés bu nekk am na gindikaayu ñaanam**, bu sukkandiku ci Kàddug Yàlla te jublu ci nit ñi ngay ñaanal.
- **Ab montar** ci sa xëtu ñaan dina waññi sa waxtu ñaan, te riir bu jeexee. Fukki minit ak juróom bés bu nekk, ci Koor gépp, dina tollu ci 7½ waxtu.

Wutal bérab bu dal boo mën a dellu, dindil coowu sa telefon te indil sa Biib. Bul gaaw: soo ñaanee lu ëpp 15 minit, baax na lool!

**Bindal li Yàlla def.** Bu ngay ñaan, mën nga gis ab ñaan bu Yàlla tontu, yëg jàmmam, jot ci Moom ab kàddu walla ab nataal, walla am mbëggeel bu bees ci nit ñi ngay ñaanal. Bindal ko, te xalaatal ci wax keneen li Yàlla def.

> "Yaw nag booy ñaan, duggal sa néegu biir, tëj sa bunt, te nga ñaan sa Baay ci kumpa. Sa Baay biy gis ci biir kumpa moo lay yool." (Macë 6:6)

[button: Ubbi sama xëtu ñaan]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Kan moo mën a ñaan ak yow?',
      preheader: 'Ku nekk ku bokk dina yokk ñaan yiy yéeg ci kanam Yàlla.',
      body: `![Ay xarit taxaw ànd ci kaw tund bu jant biy so](image:friends-together.jpg)

Jërëjëf ci li ngay ñaan ak {site} ci Koor gii. Ndax dinga woo kenn mu ñaan ak yow?

Ci téereb Peeñu, ñaani gaayi Yàlla dañuy yéeg ci kanam gàngunaayam ni cuuraay. Ku nekk koo woo dina yokk sarax soosu.

> "…ku nekk yor xalam ak andi wurus yu fees ak cuuraay, cuuraay li di ñaani aji sell ñi." (Peeñu ma 5:8)

**Laajal Boroom bi ku nga mën a woo.** Seetal ndax dina la fàttali kenn:

- say xarit ak sa njaboot
- sa jàngu walla sa kurél
- ñi ngay liggéeyandoo walla jàngandoo

Ngay wut ay xalaat ba tey? [Limu 100 nit](${LIST_OF_100_URL}) bu Zúme dina la dimbali nga bind nit ñi Yàlla teg ci sa wet.

Waxal leen lu tax nga bindu, te yónne leen lien bi ngir ñoom itam ñu bindu. Woo kenn ngir mu ñaan, bokk na ci nekk taalibe buy def ay taalibe.

[button: Woo kenn mu ñaan]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Koor dina tàmbali ci ñaari fan',
      preheader: 'Ay mbir yoo war a def balaa sa waxtu ñaan bu jëkk.',
      body: `![Ab loxo buy bind ci ab kaye](image:journal.jpg)

Koor dina tàmbali {starts_on}. Ay mbir yoo war a def balaa sa waxtu ñaan bu jëkk:

- **Seetal say waxtu ñaan**, te yokk leen ci sa arminaat.
- **Tànnal sa bérab:** fu dal foo mën a dellu saa su nekk.
- **Ñaan Yàlla** mu waajal sa xol, ak xoli nit ñi ngay ñaanal.

> "Ag ñaan nag, saxooleen ko, te ngeen teewlu ci, boole ci ag cant." (Kolos 4:2)

[button: Saytu samay waxtu ñaan]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Ñaanandoo',
      preheader: 'Bindu nga ngir ñaan sa bopp. Lii mooy lu tax nga war a ñaanandoo ak ñeneen itam.',
      body: `![Loxoy ay nit yu wuute, teg ànd ci kaw taabal](image:hands-together.jpg)

Xéyna bindu nga ngir ñaan sa bopp. Ndax xalaat nga ci ñaanandoo ak keneen ci Koor gii itam?

Ñaanandoo dafay dimbali ngir nga wéy, te dafay won ñeneen naka lañuy ñaane. Noonu la taalibe yiy defe ay taalibe: du ci ñaan rekk, waaye ci dimbali ñeneen ñu ñaan.

## Ñetti anam ngir tàmbali

- **Ci reer walla ci kafe:** ñaanal jaar ci gindikaayu ñaanu bés bi ak ab xarit, ab moroom liggéey walla sa njaboot.
- **Ak sa kurél walla sa jàngu:** séddoo gindikaayu ñaan bi te ñaanal nit ñi sa kampaañ di ñaanal.
- **Ci internet:** woo ñeneen ci ab woote widewo bu gàtt ngir ñaanandoo, benn yoon walla ayu-bés bu nekk ci Koor.

> "Ndax fu ñaar mbaa ñett dajee ci sama tur, maa ngi ci seen biir." (Macë 18:20)

[button: Ubbi sama xëtu ñaan]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Ñaan du taxaw bu Koor jeexee',
      preheader: 'Ay anam ngir wéy di ñaan, te wéy di yokku ci ñaan.',
      body: `![Ab loxo buy bind ci ab kaye](image:journal.jpg)

Jërëjëf ci li nga ñaan Koor gépp ak {site}. Yàlla dégg na sa ñaan yépp.

Ñaan ngir xeet yi waru fi taxaw:

- **Denc sa waxtu ñaan.** Aada bi nga sos, ab may la. Ñaanal ci benn waxtu wi bés bu nekk, te ñaanal nit ñooñu.
- **Bokkal ci beneen kampaañ.** Ay kampaañu ñaan am na at mépp, ngir ay xeet, ay bérab ak ay xew-xew.
- **Wéyal yokku ci ñaan.** Prayer Cycle bi dina la gindi ci 12 anam yu Biib bi jàngale ni nuy ñaane, juróomi minit bu nekk. Jëfandikool ko sa bopp, te séddoo ko ak ku ngay dimbali mu topp Yeesu.

> "Di saxoo ñaan." (1 Tesalonig 5:17)

[button: Jéemal Prayer Cycle bi](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Sa ñaan am na solo',
      preheader: 'Li xew bu ngay ñaan, ak naka la say waxtu ñaan di doxe.',
      body: `![Ay nit yuy jaamu Yàlla, yékkati seeni loxo](image:crowd-worship.jpg)

Jërëjëf ci li nga bindu ngir ñaan ak {campaign}. Dinanu la yónne ay email yu gàtt ngir dimbali la nga waajal sa ñaan.

Bu ngay ñaan, Yàlla dafay jëf ci nit ñi ak bérab yi ngay ñaanal. Dafay jëf ci yow itam: ñaanal ñeneen dafay yokk sa mbëggeel ci ñoom, te jegeñal la ak Moom.

> "Kon nag li jiitu ci mboolem li may dénkaane mooy ngeen di dagaan, di ñaan, di tinu aka sant, ñeel doom aadama yépp." (1 Timote 2:1)

## Naka la say waxtu ñaan di doxe

- Balaa waxtu ñaan bu nekk, dinga jot ab fàttali ak ab lien bu jëm ci gindikaayu ñaanu waxtu woowu.
- Nekkal ci kanam Yàlla ci sa waxtu ñaan, te jëfandikool gindikaayu ñaan bi ngir mu gindi say ñaan.
- Xalaatal ci woo ñeneen ñu ñaan ak yow.

Ndax danga bëgg a soppi say waxtu ñaan walla say fàttali?

[button: Saytu samay waxtu ñaan]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Jariñoo bu baax sa waxtu ñaan',
      preheader: 'Ay mbir yuy dimbali, ak lu tax nga war a bind li Yàlla def.',
      body: `![Ab jumel buy xool ci kaw ndox ci timis](image:looking-ahead.jpg)

Muy ñaan nga ay at walla lii bees na ci yow, am na ay mbir yuy dimbali.

## Caabi yi ngir am waxtu ñaan bu baax

- Wutal bérab bu dal boo mën a dellu saa su nekk.
- Dindil riiru xibaar yi ci sa telefon.
- Indil sa Biib, te jàng ndànk aaya yi nekk ci gindikaayu ñaan bi.
- Bul gaaw. Soo ñaanee lu ëpp li nga waroon, baax na lool!

**Bindal li Yàlla def.** Bu ngay ñaan, mën nga gis ab ñaan bu Yàlla tontu, yëg jàmmam, jot ci Moom ab kàddu walla ab nataal, walla am mbëggeel bu bees ci nit ñi ngay ñaanal. Bindal ko, te xalaatal ci wax keneen li Yàlla def.

> "Yaw nag booy ñaan, duggal sa néegu biir, tëj sa bunt, te nga ñaan sa Baay ci kumpa. Sa Baay biy gis ci biir kumpa moo lay yool." (Macë 6:6)

[button: Ubbi sama xëtu ñaan]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Kan moo mën a ñaan ak yow?',
      preheader: 'Ku nekk ku bokk dina yokk ñaan yiy yéeg ci kanam Yàlla.',
      body: `![Ay xarit taxaw ànd ci kaw tund bu jant biy so](image:friends-together.jpg)

Jërëjëf ci li ngay ñaan ak {campaign}. Ndax dinga woo kenn mu ñaan ak yow?

Ci téereb Peeñu, ñaani gaayi Yàlla dañuy yéeg ci kanam gàngunaayam ni cuuraay. Ku nekk koo woo dina yokk sarax soosu.

> "…ku nekk yor xalam ak andi wurus yu fees ak cuuraay, cuuraay li di ñaani aji sell ñi." (Peeñu ma 5:8)

**Laajal Boroom bi ku nga mën a woo.** Seetal ndax dina la fàttali kenn:

- say xarit ak sa njaboot
- sa jàngu walla sa kurél
- ñi ngay liggéeyandoo walla jàngandoo

Su fekkee benn tur ñëwul ci sa xel, [Limu 100 nit](${LIST_OF_100_URL}) bu Zúme dina la dimbali nga bind nit ñi Yàlla teg ci sa wet.

Waxal leen lu tax nga bindu, te yónne leen lien bi ngir ñoom itam ñu bindu. Woo kenn ngir mu ñaan, bokk na ci nekk taalibe buy def ay taalibe.

[button: Woo kenn mu ñaan]({share_url})`
    },
    'general-i.together': {
      subject: 'Ñaanandoo',
      preheader: 'Bindu nga ngir ñaan sa bopp. Lii mooy lu tax nga war a ñaanandoo ak ñeneen itam.',
      body: `![Loxoy ay nit yu wuute, teg ànd ci kaw taabal](image:hands-together.jpg)

Xéyna bindu nga ngir ñaan sa bopp. Ndax xalaat nga ci ñaanandoo ak keneen itam?

Ñaanandoo dafay dimbali ngir nga wéy, te dafay won ñeneen naka lañuy ñaane. Noonu la taalibe yiy defe ay taalibe: du ci ñaan rekk, waaye ci dimbali ñeneen ñu ñaan.

## Ñetti anam ngir tàmbali

- **Ci reer walla ci kafe:** ñaanal jaar ci gindikaayu ñaan bi ak ab xarit, ab moroom liggéey walla sa njaboot.
- **Ak sa kurél walla sa jàngu:** séddoo gindikaayu ñaan bi te ñaanal nit ñi sa kampaañ di ñaanal.
- **Ci internet:** woo ñeneen ci ab woote widewo bu gàtt ngir ñaanandoo, benn yoon walla ayu-bés bu nekk.

> "Ndax fu ñaar mbaa ñett dajee ci sama tur, maa ngi ci seen biir." (Macë 18:20)

[button: Ubbi sama xëtu ñaan]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Yokku ci ñaan',
      preheader: 'Ab anam ngir wéy di yokku ci ñaan.',
      body: `![Ab loxo buy bind ci ab kaye](image:journal.jpg)

Jërëjëf ci li nga ñaan ak {campaign}. Yàlla dégg na sa ñaan yépp.

Ab anam ngir wéy di yokku ci ñaan: **Prayer Cycle bi** dina la gindi ci 12 anam yu Biib bi jàngale ni nuy ñaane, juróomi minit bu nekk. Ci mujj gi, dinga ñaan benn waxtu bu mat. Jëfandikool ko sa bopp, te séddoo ko ak ku ngay dimbali mu topp Yeesu.

> "Sang bi, jàngal nu ñaan, noonee Yaxya jàngale ñaan ay taalibeem." (Luug 11:1)

[button: Jéemal Prayer Cycle bi](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Dalal ak jàmm, jiitu ñaan',
      preheader: 'Jërëjëf ci li nga tàmbali ab kampaañu Koor. Lii mooy ni nga koy waajale.',
      body: `![Ab góor buy jaamu Yàlla, yékkati loxoom yi](image:worship-hands.jpg)

::: goal people
Jërëjëf ci li nga tàmbali ab kampaañu Koor ci {site}! Bokk nga ci jiitu ñaan yi ci àddina sépp, ñiy dajale nit ñi ngir ñu ñaanal jullit yi ci Koor.
:::

::: goal prayer_time
Jërëjëf ci li nga tàmbali ab kampaañu Koor ci {site}! Bokk nga ci jiitu ñaan yi ci àddina sépp, ñiy dajale ay waxtu ñaan bés bu nekk ngir jullit yi ci Koor.
:::

::: goal coverage
Jërëjëf ci li nga tàmbali ab kampaañu Koor ci {site}! Bokk nga ci jiitu ñaan yi ci àddina sépp, ñiy dajale nit ñi ngir ñu ñaanal jullit yi bëccëg ak guddi ci Koor.
:::

Ni jiitu ñaan, doo woo nit ñi rekk ñu ñaan: dangay dimbali ñeneen ñu jàng ñaan. Loolu mooy def ay taalibe, te mooy xolu Prayer.Tools.

## Tàmbali

1. **Sa xëtu njëlbéen.** Xët woowu nga koy séddoo. Yokkal sa gis-gis ak ab nataal ci [Landing page]({landing_url}).
2. **Sa gindikaayu ñaan.** Lii mooy gindikaayu ñaan bi ñiy ñaan ak yow di gis saa su ñuy ñaan. Prayer.Tools dafay joxe 30 bési gindikaayu ñaan ngir Koor. Soo gisagul gindikaayu ñaanu at mii, ñu ngi koy waajal ba tey. Mën nga itam yokk sa bos ci [Content]({content_url}).
3. **Sa ekip.** Wooal ay nit ñu dimbali la ci [Team]({team_url}).
4. **Bindul sa bopp ngir ñaan** ci [xëtu sa kampaañ]({campaign_url}). Dinga jot email yi ñiy ñaan ak yow di jot, te mën nga leen gis yépp ci [Email series]({email_series_url}).

Sa kampaañ mën na feeñ itam ci yeneen làkk: taalal leen ci [Settings]({settings_url}), ci Languages and time zone.

> "Kon nag ñaanleen Boroom ngóob mi, mu yebal ay surga cim ngóobam." (Macë 9:38)

[button: Ubbi sa site]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Woo nit ñi ñu ñaan',
      preheader: 'Ñi nga xam ab tàmbali la. Lii mooy ni ngay gëna sore.',
      body: `![Ay nit yuy jaamu Yàlla, yékkati seeni loxo](image:crowd-worship.jpg)

Bu sa xëtu njëlbéen parewee, jot na ngir nga woo nit ñi ñu ñaanal jullit yi Yàlla def ci sa xol.

::: goal people
**Waxal sa limu jubluwaay.** Sa kampaañ dafay waññ ñaata nit ñoo bindu ngir ñaan. Bu ngay woo nit ñi, wax leen ñaata nit ngay jublu: ab lim bu leer dina leen dimbali ñu gis ne bokk nañu ci lu gëna rëy.
:::

::: goal prayer_time
**Xalaatal ci waxtu ñaan.** Sa kampaañ dafay boole ñaata ñaan la nit ñi dige bés bu nekk. Waxtu ñaan bu nekk am na solo: ñeenti nit yu ñaan 15 minit ku nekk, ñu def benn waxtu ñaan bés bu nekk.
:::

::: goal coverage
**Ñaata nit nga soxla?** Soxla na 96 nit yu ñaan 15 minit bés bu nekk ngir fees 24 waxtu yépp. Am na ay waxtu yu jafe a fees, rawatina digg guddi bu ñi ngay ñaan ak yow ñu ëpp dëkkee benn bérab. Kon jubluwal lu tollu ci 200 nit. Wutal itam ay mbooloo ci yeneen réew yu waxtu wuute, ni ab jàngu ci geneen wetu àddina.
:::

Woo ñi nga xam ab tàmbali bu baax la, waaye ñoom rekk du doy ngir fees ab kampaañ. Laajal ay pastoor, ay misioneer ak say xarit ñu woo seen mbooloo itam.

## Ñan ñoo nekk ci sa lim?

::: goal people, prayer_time
- Ñi ñaanoon ak yow bu jëkk
- Sa jàngu walla sa kurél
- Mbootaayi misioŋ, liggéeyu Yàlla yi ak mboolooy ñaan yi
- Say xarit ak say àndandoo ci yeneen réew
:::

::: goal coverage
- Ñi ñaanoon ak yow bu jëkk
- Sa jàngu walla sa kurél
- Mbootaayi misioŋ, liggéeyu Yàlla yi ak mboolooy ñaan yi
- Say xarit ak say àndandoo ci yeneen réew, ñu mën a ñaan bu guddee fi nga nekk
:::

Ngay wut ay xalaat ba tey? [Limu 100 nit](${LIST_OF_100_URL}) bu Zúme dina la dimbali nga bind ñépp ñi Yàlla teg ci sa wet.

**Waxal ab seede bu ngay woo.** Ab yoon bu Yàlla tontu woon ab ñaan dina dimbali nit ñi ñu gis lu tax lii am solo. Yóbbu leen ci sa xëtu njëlbéen, laaj leen ñu bindu ngir ñaan 15 minit bés bu nekk ci Koor, te laaj leen ñu woo ñeneen itam.

> "Nanu seet itam ci sunu biir nu nuy xiirtalantee ngir cofeel ak jëf ju baax." (Yawut ya 10:24)

[button: Ubbi sa xëtu njëlbéen]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Bul ko def yow rekk',
      preheader: 'Ñeenti nit ñu mën a dimbali la nga jiite sa kampaañu Koor.',
      body: `![Loxoy ay nit yu wuute, teg ànd ci kaw taabal](image:hands-together.jpg)

Soxlawoo jiite sa kampaañu Koor yow rekk. Wutal ay nit ñu mën a dimbali:

- **Kuy xiir jàngu bi:** kan ci sa jàngu moo mën a dajale nit ñi ñu ñaan?
- **Kuy sos mbind ak nataal:** kan moo mën a def ay nataal walla ay widewo ci nit ñi ngay ñaanal?
- **Kuy dimbali ci teknik:** kan moo mën a dimbali ñiy ñaan bu ñu jafe-jafeel?
- **Kuy dimbali ci tekki:** kan moo mën a dimbali ci gindikaayu ñaan ci beneen làkk?

Woo leen ci [Team]({team_url}). Dinañu mën a dimbali ci xëtu njëlbéen bi, gindikaay bi ak email yi.

**Ñaanal ñiy ñaan ak yow bés bu nekk**, ngir Yàlla jëf ci seen xol jaarale ko ci kampaañ bii.

> "Aaróona ak Ur séq ko, ku ci nekk taawu benn loxo, loxoom ya ne sàtt taxaw, ba jant so." (Mucc ga 17:12)

[button: Woo sa ekip]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Kan moo mën a jiite beneen kampaañu Koor?',
      preheader: 'Séddoo Prayer.Tools ak ku am ab xeetu jullit ci xolam.',
      body: `![Ay xarit taxaw ànd ci kaw tund bu jant biy so](image:friends-together.jpg)

Ndax xam nga kenn ku am ab xeet walla ab bérabu jullit ci xolam? Moom itam mën na jiite kampaañu ñaanam ci Koor.

Waxal ko naka la jiite sa kampaañ meloon, te séddoo ko Prayer.Tools tey: [prayer.tools](https://prayer.tools)

> "Li nga dégge ci man te seede yu bare teewe ko, nanga ko jottali nit ñu wóor ñu ko mana xamal ñeneen." (2 Timote 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Benn ayu-bés rekk a des',
      preheader: 'Seetal ni nga jegee sa jubluwaay, ak ni ngay ko agsee.',
      body: `![Ay loxo yu yor ab globu àddina ci leeru jant bu ngoon](image:globe-in-hand.jpg)

Koor dina tàmbali {starts_on}. Lii mooy ni ngay jariñoo ayu-bés bu mujj bi.

::: goal people
**Seetal ni nga jegee.** [Stats]({stats_url}) dafay won ñaata nit ñoo bindu ba leegi, méngale ko ak sa jubluwaay.

## Agsi ci sa jubluwaay

- Laajal ñépp ñi bindu ñu woo keneen.
- Laajal ab kurél walla ab jàngu ñu bindu ànd.
- Séddoowaatal sa xëtu njëlbéen, te wax ñaata nit nga soxlaa ba tey.
:::

::: goal prayer_time
**Seetal ni nga jegee.** [Stats]({stats_url}) dafay won ñaata ñaan la nit ñi dige bés bu nekk, méngale ko ak sa jubluwaay.

## Agsi ci sa jubluwaay

- Laajal ñépp ñi bindu ñu woo keneen. Waxtu ñaan bu bees bu nekk dafay yokk lim bi.
- Laajal ab kurél walla ab jàngu ñu jël benn waxtu bés bu nekk, ànd.
- Séddoowaatal sa xëtu njëlbéen, te wax ñaata ñaan lañu soxlaa ba tey.
:::

::: goal coverage
**Seetal waxtu yi des.** [Stats]({stats_url}) dafay won ban waxtu ci bés bi am ku ciy ñaan, ak yi des ba tey. Digg guddi moo gëna jafe a fees.

## Feesal bérab yi des

- Laajal kenn ci biti réew mu jël say waxtu guddi. Fa mu nekk, bëccëg la.
- Laajal ab kurél walla ab jàngu ñu jël ay waxtu yu toppante, ànd.
- Séddoowaatal sa xëtu njëlbéen, te tudd waxtu yi des ba tey.
:::

**Waajal ñiy ñaan ak yow.** Yónnee ñépp ñi bindu ab bataaxal bu gàtt ci [Email]({email_url}): sant leen, fàttali leen kañ lay tàmbali, te laaj leen ñu woo keneen.

> "Yerusalem, tabb naa ay wattukat ci sa kawi tata. Buñu selaw, du guddi du bëccëg!" (Esayi 62:6)

[button: Ubbi Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Wéyal ñaan ginnaaw Koor',
      preheader: 'Li ñiy ñaan ak yow di jot bu Koor jeexee, ak li ciy topp.',
      body: `![Ab jumel buy xool ci kaw ndox ci timis](image:looking-ahead.jpg)

Koor dina jeex ci benn ayu-bés. Xalaatal leegi ni ñiy ñaan ak yow mën a wéye di ñaan bu Koor jeexee.

Bu kampaañ jeexee, ñépp ñiy ñaan dinañu jot ab email bu leen di sant: ñaata yoon lañu ñaan, sa bataaxal, ak benn butoŋ. Ginnaaw loolu, xëtu kampaañ bi dina leen laaj ñu séddoo seen seede ci li Yàlla def.

## Balaa Koor di jeex

- **Bindal sa bataaxalu ngërëm.** Ci [Campaigns]({campaigns_url}), ubbil kampaañ bi te feesal Thank-you message bi.
- **Tànnal li ciy topp.** Butoŋ bi mën na leen woo ci sa kampaañ bi ci topp, walla yóbbu leen ci sa jàngu, ab kurél walla beneen liggéeyu ñaan.
- **Waajal ngir séddoo seede yi** nit ñi di yónne.

Prayer.Tools am na ngir def ay taalibe jaarale ko ci ñaan. Ñaan dafay soppi nit ñi ak bérab yi nuy ñaanal, te dafay soppi nun itam bu nuy ñaan.

> "Bunu tàyyi ci def lu baax, nde bu jotee rekk nooy góob, ndegam yoqiwunu." (Galasi 6:9)

[button: Bindal sa bataaxalu ngërëm]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Jërëjëf ci li nga jiite ñaan ci Koor gii',
      preheader: 'Sa seede, ak li mën a topp.',
      body: `![Jàkka ju mag ji ci Màkka](image:mecca.jpg)

Jërëjëf ci li nga jiite ñaan ci Koor gii ak {site}. Yàlla rekk a xam lépp li ñaan yooyu def.

**Bëgg nanu lool a dégg sa seede.** Tontul email bii te wax nu naka la demee.

## Li mën a topp

- **Ab kampaañ bu gàtt ci wetu Tabaski**, lu tollu ci ñaari weer ginnaaw Koor.
- **Ab kampaañ bu dul taxaw** fu ñiy ñaan ak yow di denc seen waxtu ñaan, te yaa leen di bindal gindikaayu ñaan.
- **Kampaañu keneen ci Koor gu ci topp.** Séddoo Prayer.Tools ak ku mën a jiite benn: [prayer.tools](https://prayer.tools)

> "Siiwalleen màggaayam ci biir xeet yi, xamal waasoo waaso ay jalooreem." (Taalifi cant 96:3)

[button: Tàmbali ab kampaañ bu bees]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Dalal ak jàmm, jiitu ñaan',
      preheader: 'Jërëjëf ci li nga tàmbali {campaign}. Lii mooy ni nga koy waajale.',
      body: `![Ab góor buy jaamu Yàlla, yékkati loxoom yi](image:worship-hands.jpg)

Jërëjëf ci li nga tàmbali {campaign}! Bokk nga ci jiitu ñaan yi ci àddina sépp, ñiy dajale nit ñi ngir ñu ñaanal ay xeet, ay bérab ak ay xew-xew.

Ni jiitu ñaan, doo woo nit ñi rekk ñu ñaan: dangay dimbali ñeneen ñu jàng ñaan. Loolu mooy def ay taalibe, te mooy xolu Prayer.Tools.

## Tàmbali

1. **Sa xëtu njëlbéen.** Xët woowu nga koy séddoo. Yokkal sa gis-gis ak ab nataal ci [Landing page]({landing_url}).
2. **Sa gindikaayu ñaan.** Lii mooy gindikaayu ñaan bi ñiy ñaan ak yow di gis saa su ñuy ñaan. Bindal sa bos walla jëfandikool ab bibliotek ci [Content]({content_url}).
3. **Sa ekip.** Wooal ay nit ñu dimbali la ci [Team]({team_url}).
4. **Bindul sa bopp ngir ñaan** ci [xëtu sa kampaañ]({campaign_url}). Dinga jot email yi ñiy ñaan ak yow di jot, te mën nga leen gis yépp ci [Email series]({email_series_url}).

Sa kampaañ mën na feeñ itam ci yeneen làkk: taalal leen ci [Settings]({settings_url}), ci Languages and time zone.

> "Kon nag ñaanleen Boroom ngóob mi, mu yebal ay surga cim ngóobam." (Macë 9:38)

[button: Ubbi sa site]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Woo nit ñi ñu ñaan',
      preheader: 'Ñi nga xam ab tàmbali la. Lii mooy ni ngay gëna sore.',
      body: `![Ay nit yuy jaamu Yàlla, yékkati seeni loxo](image:crowd-worship.jpg)

Bu sa xëtu njëlbéen parewee, jot na ngir nga woo nit ñi ñu ñaan.

Woo ñi nga xam ab tàmbali bu baax la, waaye ñoom rekk du doy ngir fees ab kampaañ. Laajal ay pastoor, ay misioneer ak say xarit ñu woo seen mbooloo itam.

## Ñan ñoo nekk ci sa lim?

::: goal people, prayer_time
- Ñi ñaanoon ak yow bu jëkk
- Sa jàngu walla sa kurél
- Mbootaayi misioŋ, liggéeyu Yàlla yi ak mboolooy ñaan yi
- Say xarit ak say àndandoo ci yeneen réew
:::

::: goal coverage
- Ñi ñaanoon ak yow bu jëkk
- Sa jàngu walla sa kurél
- Mbootaayi misioŋ, liggéeyu Yàlla yi ak mboolooy ñaan yi
- Say xarit ak say àndandoo ci yeneen réew, ñu mën a ñaan bu guddee fi nga nekk
:::

Ngay wut ay xalaat ba tey? [Limu 100 nit](${LIST_OF_100_URL}) bu Zúme dina la dimbali nga bind ñépp ñi Yàlla teg ci sa wet.

**Waxal ab seede bu ngay woo.** Ab yoon bu Yàlla tontu woon ab ñaan dina dimbali nit ñi ñu gis lu tax lii am solo. Yóbbu leen ci sa xëtu njëlbéen, laaj leen ñu bindu ngir ab waxtu ñaan, te laaj leen ñu woo ñeneen itam.

> "Nanu seet itam ci sunu biir nu nuy xiirtalantee ngir cofeel ak jëf ju baax." (Yawut ya 10:24)

[button: Ubbi sa xëtu njëlbéen]({landing_url})`
    },
    'general-c.team': {
      subject: 'Bul ko def yow rekk',
      preheader: 'Ñeenti nit ñu mën a dimbali la nga jiite sa kampaañ.',
      body: `![Loxoy ay nit yu wuute, teg ànd ci kaw taabal](image:hands-together.jpg)

Soxlawoo jiite {campaign} yow rekk. Wutal ay nit ñu mën a dimbali:

- **Kuy xiir jàngu bi:** kan ci sa jàngu moo mën a dajale nit ñi ñu ñaan?
- **Kuy sos mbind ak nataal:** kan moo mën a def ay nataal walla ay widewo ci nit ñi ngay ñaanal?
- **Kuy dimbali ci teknik:** kan moo mën a dimbali ñiy ñaan bu ñu jafe-jafeel?
- **Kuy dimbali ci tekki:** kan moo mën a dimbali ci gindikaayu ñaan ci beneen làkk?

Woo leen ci [Team]({team_url}). Dinañu mën a dimbali ci xëtu njëlbéen bi, gindikaay bi ak email yi.

**Ñaanal ñiy ñaan ak yow bés bu nekk**, ngir Yàlla jëf ci seen xol jaarale ko ci kampaañ bii.

> "Aaróona ak Ur séq ko, ku ci nekk taawu benn loxo, loxoom ya ne sàtt taxaw, ba jant so." (Mucc ga 17:12)

[button: Woo sa ekip]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Wéyal ñaan',
      preheader: 'Li ñiy ñaan ak yow di jot bu kampaañ bi jeexee, ak li ciy topp.',
      body: `![Ab jumel buy xool ci kaw ndox ci timis](image:looking-ahead.jpg)

Xalaatal leegi ni ñiy ñaan ak {campaign} mën a wéye di ñaan bu mu jeexee.

Bu kampaañ jeexee, ñépp ñiy ñaan dinañu jot ab email bu leen di sant: ñaata yoon lañu ñaan, sa bataaxal, ak benn butoŋ. Ginnaaw loolu, xëtu kampaañ bi dina leen laaj ñu séddoo seen seede ci li Yàlla def.

## Balaa mu jeex

- **Bindal sa bataaxalu ngërëm.** Ci [Campaigns]({campaigns_url}), ubbil kampaañ bi te feesal Thank-you message bi.
- **Tànnal li ciy topp.** Butoŋ bi mën na leen woo ci sa kampaañ bi ci topp, walla yóbbu leen ci sa jàngu, ab kurél walla beneen liggéeyu ñaan.
- **Waajal ngir séddoo seede yi** nit ñi di yónne.

Prayer.Tools am na ngir def ay taalibe jaarale ko ci ñaan. Ñaan dafay soppi nit ñi ak bérab yi nuy ñaanal, te dafay soppi nun itam bu nuy ñaan.

> "Bunu tàyyi ci def lu baax, nde bu jotee rekk nooy góob, ndegam yoqiwunu." (Galasi 6:9)

[button: Bindal sa bataaxalu ngërëm]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Kan moo mën a jiite ab kampaañ?',
      preheader: 'Séddoo Prayer.Tools ak ku am ab xeet walla ab bérab ci xolam.',
      body: `![Ay xarit taxaw ànd ci kaw tund bu jant biy so](image:friends-together.jpg)

Jërëjëf ci li nga jiite ñaan ak {campaign}. Yàlla rekk a xam lépp li ñaan yooyu def.

Ndax xam nga kenn ku am ab xeet, ab bérab walla ab xew-xew ci xolam? Moom itam mën na jiite ab kampaañu ñaan. Waxal ko naka la jiite {campaign} meloon, te séddoo ko Prayer.Tools tey: [prayer.tools](https://prayer.tools)

**Bëgg nanu lool a dégg sa seede.** Tontul email bii te wax nu naka la demee.

> "Li nga dégge ci man te seede yu bare teewe ko, nanga ko jottali nit ñu wóor ñu ko mana xamal ñeneen." (2 Timote 2:2)`
    }
  }
}

export default wo
