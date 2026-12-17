import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const fr: SeriesLanguage = {
  common: {
    greeting: 'Bonjour {name},',
    greeting_none: 'Bonjour,',
    champion_reason: 'Vous recevez ce message parce que vous avez lancé une campagne de prière sur Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Pourquoi prier pendant le ramadan',
      preheader: 'Un mois où beaucoup de musulmans cherchent Dieu plus qu\'à tout autre moment.',
      body: `![Un homme qui adore Dieu, les mains levées](image:worship-hands.jpg)

Merci de vous être inscrit pour prier avec {site} pendant ce ramadan. Nous allons vous envoyer quelques courts e-mails pour vous aider à vous préparer à prier.

## Pourquoi prier pour les musulmans pendant le ramadan ?

Le ramadan est l'un des cinq piliers de l'islam. Pendant environ 30 jours, les musulmans jeûnent de l'aube au coucher du soleil. C'est un temps où beaucoup cherchent Dieu comme ils ne le font pas le reste de l'année. C'est donc un moment idéal pour demander à Dieu de se révéler à eux, et de leur révéler sa vérité.

> « Vous me chercherez, et vous me trouverez, si vous me cherchez de tout votre cœur. » (Jérémie 29.13)

Prier vous transforme aussi : quand vous priez pour les musulmans, Dieu fait grandir votre amour pour eux et vous attire plus près de lui.

## Comment se passent vos temps de prière

- Avant chaque temps de prière, vous recevrez un rappel avec un lien vers les sujets de prière du jour.
- Passez votre temps de prière dans la présence de Dieu, en vous laissant guider par les sujets de prière.
- Pensez à inviter d'autres personnes à prier avec vous.

Besoin de modifier vos temps de prière ou vos rappels ?

[button: Gérer mes temps de prière]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Ce qui vous attend quand vient l\'heure de prier',
      preheader: 'Des sujets de prière pour chaque jour, un minuteur pour vous guider et quelques conseils.',
      body: `![Des jumelles tournées vers la mer au crépuscule](image:looking-ahead.jpg)

Que vous priiez depuis des années ou que ce soit nouveau pour vous, voici à quoi ressembleront vos temps de prière pendant le ramadan.

## À chaque temps de prière

- **Un rappel** arrive avant chaque temps de prière, avec un lien vers les sujets de prière du jour.
- **Chaque jour a ses propres sujets de prière**, fondés sur l'Écriture et centrés sur les personnes pour qui vous priez.
- **Un minuteur** sur la page de prière décompte votre temps de prière et sonne quand il est terminé. Quinze minutes par jour, cela fait environ 7 h 30 sur tout le ramadan.

Trouvez un endroit calme où revenir chaque fois, mettez votre téléphone en silencieux et prenez votre Bible. Ne vous pressez pas : si vous priez plus de 15 minutes, tant mieux !

**Notez ce que Dieu fait.** Pendant que vous priez, vous verrez peut-être une prière exaucée, ressentirez sa paix, recevrez de lui une parole ou une image, ou trouverez un amour nouveau pour les personnes pour qui vous priez. Notez-le, et pensez à raconter à quelqu'un ce que Dieu a fait.

> « Mais quand tu pries, entre dans ta chambre, ferme ta porte, et prie ton Père qui est là dans le lieu secret; et ton Père, qui voit dans le secret, te le rendra. » (Matthieu 6.6)

[button: Ouvrir ma page de prière]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Qui pourrait prier avec vous ?',
      preheader: 'Chaque personne qui se joint à vous ajoute aux prières qui montent devant Dieu.',
      body: `![Des amis réunis sur une colline au coucher du soleil](image:friends-together.jpg)

Merci de prier avec {site} pendant ce ramadan. Inviteriez-vous quelqu'un à prier avec vous ?

Dans l'Apocalypse, les prières du peuple de Dieu montent devant son trône comme un parfum d'encens. Chaque personne que vous invitez ajoute à cette offrande.

> « …tenant chacun une harpe et des coupes d’or remplies de parfums, qui sont les prières des saints. » (Apocalypse 5.8)

**Demandez au Seigneur qui vous pourriez inviter.** Voyez s'il vous met quelqu'un à l'esprit :

- vos amis et votre famille
- votre église ou votre groupe de maison
- les personnes avec qui vous travaillez ou étudiez

Vous cherchez encore des idées ? La [Liste des 100](${LIST_OF_100_URL}) de Zúme vous aide à noter les personnes que Dieu a placées autour de vous.

Dites-leur pourquoi vous vous êtes inscrit, et envoyez-leur le lien pour qu'ils s'inscrivent aussi. Inviter quelqu'un à prier fait partie de la vie d'un disciple qui fait des disciples.

[button: Inviter quelqu'un à prier]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Le ramadan commence dans deux jours',
      preheader: 'Quelques choses à faire avant votre premier temps de prière.',
      body: `![Une main qui écrit dans un carnet](image:journal.jpg)

Le ramadan commence le {starts_on}. Quelques choses à faire avant votre premier temps de prière :

- **Vérifiez vos temps de prière**, et ajoutez-les à votre agenda.
- **Choisissez votre lieu :** un endroit calme où revenir chaque fois.
- **Demandez à Dieu** de préparer votre cœur, et le cœur des personnes pour qui vous priez.

> « Persévérez dans la prière, veillez-y avec actions de grâces. » (Colossiens 4.2)

[button: Gérer mes temps de prière]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Prier ensemble',
      preheader: 'Vous vous êtes inscrit pour prier seul. Voici pourquoi prier aussi avec d\'autres.',
      body: `![Les mains de plusieurs personnes posées ensemble sur une table](image:hands-together.jpg)

Vous vous êtes sans doute inscrit pour prier seul. Avez-vous pensé à prier aussi avec quelqu'un d'autre pendant ce ramadan ?

Prier ensemble vous aide à persévérer, et montre aux autres comment prier. C'est ainsi que des disciples font des disciples : pas seulement en priant, mais en aidant d'autres à prier.

## Trois façons de commencer

- **Autour d'un repas ou d'un café :** priez avec un ami, un collègue ou votre famille à partir des sujets de prière du jour.
- **Avec votre groupe de maison ou votre église :** partagez les sujets de prière et priez pour les personnes que votre campagne porte dans la prière.
- **En ligne :** invitez d'autres personnes à un court appel vidéo pour prier ensemble, une fois ou chaque semaine du ramadan.

> « Car là où deux ou trois sont assemblés en mon nom, je suis au milieu d’eux. » (Matthieu 18.20)

[button: Ouvrir ma page de prière]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'La prière ne s\'arrête pas avec le ramadan',
      preheader: 'Des façons de continuer à prier, et de grandir dans la prière.',
      body: `![Une main qui écrit dans un carnet](image:journal.jpg)

Merci d'avoir prié pendant tout le ramadan avec {site}. Dieu a entendu chacune de vos prières.

La prière pour les nations n'a pas à s'arrêter ici :

- **Gardez votre temps de prière.** L'habitude que vous avez prise est un cadeau. Gardez le même moment chaque jour et priez pour les mêmes personnes.
- **Rejoignez une autre campagne.** Des campagnes de prière ont lieu toute l'année, pour des peuples, des lieux et des événements.
- **Continuez à grandir dans la prière.** Le Cycle de prière vous guide à travers 12 façons de prier que la Bible nous enseigne, cinq minutes chacune. Utilisez-le seul, et partagez-le avec quelqu'un que vous aidez à suivre Jésus.

> « Priez sans cesse. » (1 Thessaloniciens 5.17)

[button: Essayer le Cycle de prière](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Vos prières comptent',
      preheader: 'Ce qui se passe quand vous priez, et comment se passent vos temps de prière.',
      body: `![Une foule qui adore Dieu, les mains levées](image:crowd-worship.jpg)

Merci de vous être inscrit pour prier avec {campaign}. Nous allons vous envoyer quelques courts e-mails pour vous aider à vous préparer à prier.

Quand vous priez, Dieu agit dans la vie des personnes et dans les lieux pour lesquels vous priez. Il agit aussi en vous : prier pour les autres fait grandir votre amour pour eux et vous attire plus près de lui.

> « J’exhorte donc, avant toutes choses, à faire des prières, des supplications, des requêtes, des actions de grâces, pour tous les hommes. » (1 Timothée 2.1)

## Comment se passent vos temps de prière

- Avant chaque temps de prière, vous recevrez un rappel avec un lien vers les sujets de prière prévus pour ce moment.
- Passez votre temps de prière dans la présence de Dieu, en vous laissant guider par les sujets de prière.
- Pensez à inviter d'autres personnes à prier avec vous.

Besoin de modifier vos temps de prière ou vos rappels ?

[button: Gérer mes temps de prière]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Tirer le meilleur de votre temps de prière',
      preheader: 'Quelques conseils utiles, et pourquoi noter ce que Dieu fait.',
      body: `![Des jumelles tournées vers la mer au crépuscule](image:looking-ahead.jpg)

Que vous priiez depuis des années ou que ce soit nouveau pour vous, quelques conseils peuvent vous aider.

## Les clés d'un bon temps de prière

- Trouvez un endroit calme où revenir chaque fois.
- Coupez les notifications de votre téléphone.
- Prenez votre Bible, et lisez lentement les versets des sujets de prière.
- Ne vous pressez pas. Si vous priez plus longtemps que prévu, tant mieux !

**Notez ce que Dieu fait.** Pendant que vous priez, vous verrez peut-être une prière exaucée, ressentirez sa paix, recevrez de lui une parole ou une image, ou trouverez un amour nouveau pour les personnes pour qui vous priez. Notez-le, et pensez à raconter à quelqu'un ce que Dieu a fait.

> « Mais quand tu pries, entre dans ta chambre, ferme ta porte, et prie ton Père qui est là dans le lieu secret; et ton Père, qui voit dans le secret, te le rendra. » (Matthieu 6.6)

[button: Ouvrir ma page de prière]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Qui pourrait prier avec vous ?',
      preheader: 'Chaque personne qui se joint à vous ajoute aux prières qui montent devant Dieu.',
      body: `![Des amis réunis sur une colline au coucher du soleil](image:friends-together.jpg)

Merci de prier avec {campaign}. Inviteriez-vous quelqu'un à prier avec vous ?

Dans l'Apocalypse, les prières du peuple de Dieu montent devant son trône comme un parfum d'encens. Chaque personne que vous invitez ajoute à cette offrande.

> « …tenant chacun une harpe et des coupes d’or remplies de parfums, qui sont les prières des saints. » (Apocalypse 5.8)

**Demandez au Seigneur qui vous pourriez inviter.** Voyez s'il vous met quelqu'un à l'esprit :

- vos amis et votre famille
- votre église ou votre groupe de maison
- les personnes avec qui vous travaillez ou étudiez

Si aucun nom ne vous vient à l'esprit, la [Liste des 100](${LIST_OF_100_URL}) de Zúme vous aide à noter les personnes que Dieu a placées autour de vous.

Dites-leur pourquoi vous vous êtes inscrit, et envoyez-leur le lien pour qu'ils s'inscrivent aussi. Inviter quelqu'un à prier fait partie de la vie d'un disciple qui fait des disciples.

[button: Inviter quelqu'un à prier]({share_url})`
    },
    'general-i.together': {
      subject: 'Prier ensemble',
      preheader: 'Vous vous êtes inscrit pour prier seul. Voici pourquoi prier aussi avec d\'autres.',
      body: `![Les mains de plusieurs personnes posées ensemble sur une table](image:hands-together.jpg)

Vous vous êtes sans doute inscrit pour prier seul. Avez-vous pensé à prier aussi avec quelqu'un d'autre ?

Prier ensemble vous aide à persévérer, et montre aux autres comment prier. C'est ainsi que des disciples font des disciples : pas seulement en priant, mais en aidant d'autres à prier.

## Trois façons de commencer

- **Autour d'un repas ou d'un café :** priez avec un ami, un collègue ou votre famille à partir des sujets de prière.
- **Avec votre groupe de maison ou votre église :** partagez les sujets de prière et priez pour les personnes que votre campagne porte dans la prière.
- **En ligne :** invitez d'autres personnes à un court appel vidéo pour prier ensemble, une fois ou chaque semaine.

> « Car là où deux ou trois sont assemblés en mon nom, je suis au milieu d’eux. » (Matthieu 18.20)

[button: Ouvrir ma page de prière]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Grandir dans la prière',
      preheader: 'Une façon de continuer à grandir dans la prière.',
      body: `![Une main qui écrit dans un carnet](image:journal.jpg)

Merci de prier avec {campaign}. Dieu a entendu chacune de vos prières.

Voici une façon de continuer à grandir dans la prière : **le Cycle de prière** vous guide à travers 12 façons de prier que la Bible nous enseigne, cinq minutes chacune. À la fin, vous aurez prié une heure. Utilisez-le seul, et partagez-le avec quelqu'un que vous aidez à suivre Jésus.

> « Seigneur, enseigne-nous à prier, comme Jean l’a enseigné à ses disciples. » (Luc 11.1)

[button: Essayer le Cycle de prière](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Bienvenue parmi les responsables de campagne',
      preheader: 'Merci d\'avoir lancé une campagne pour le ramadan. Voici comment la préparer.',
      body: `![Un homme qui adore Dieu, les mains levées](image:worship-hands.jpg)

::: goal people
Merci d'avoir lancé une campagne pour le ramadan sur {site} ! Vous rejoignez des responsables du monde entier qui rassemblent des gens pour prier pour les musulmans pendant le ramadan.
:::

::: goal prayer_time
Merci d'avoir lancé une campagne pour le ramadan sur {site} ! Vous rejoignez des responsables du monde entier qui rassemblent chaque jour des heures de prière pour les musulmans pendant le ramadan.
:::

::: goal coverage
Merci d'avoir lancé une campagne pour le ramadan sur {site} ! Vous rejoignez des responsables du monde entier qui rassemblent des gens pour prier 24 h/24 et 7 j/7 pour les musulmans pendant le ramadan.
:::

En tant que responsable, vous n'invitez pas seulement des gens à prier : vous aidez d'autres personnes à apprendre à prier. C'est cela, faire des disciples, et c'est au cœur de Prayer.Tools.

## Pour commencer

1. **Votre page d'accueil.** C'est la page que vous partagez. Ajoutez votre vision et une photo dans [Landing page]({landing_url}).
2. **Votre contenu de prière.** Ce sont les sujets de prière que vos intercesseurs verront chaque fois qu'ils prieront. Prayer.Tools en fournit pour les 30 jours du ramadan. Si vous ne voyez pas encore le contenu de cette année, c'est qu'il est encore en préparation. Vous pouvez aussi ajouter le vôtre dans [Content]({content_url}).
3. **Votre équipe.** Invitez des personnes à vous aider dans [Team]({team_url}).
4. **Inscrivez-vous vous-même pour prier** sur la [page de votre campagne]({campaign_url}). Vous recevrez les mêmes e-mails que vos intercesseurs, et vous pouvez tous les voir dans [Email series]({email_series_url}).

Votre campagne peut aussi s'afficher dans d'autres langues : activez-les dans [Settings]({settings_url}), sous Languages and time zone.

> « Priez donc le maître de la moisson d’envoyer des ouvriers dans sa moisson. » (Matthieu 9.38)

[button: Ouvrir votre site]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Inviter des gens à prier',
      preheader: 'Vos propres contacts sont un début. Voici comment aller plus loin.',
      body: `![Une foule qui adore Dieu, les mains levées](image:crowd-worship.jpg)

Une fois votre page d'accueil prête, il est temps d'inviter des gens à prier pour les musulmans que Dieu vous a mis à cœur.

::: goal people
**Fixez un nombre.** Votre campagne compte combien de personnes s'inscrivent pour prier. Quand vous invitez, dites combien de personnes vous visez : un nombre clair aide chacun à voir qu'il fait partie de quelque chose de plus grand.
:::

::: goal prayer_time
**Pensez en heures de prière.** Votre campagne additionne le temps de prière auquel les gens s'engagent chaque jour. Chaque temps de prière compte : quatre personnes qui prient 15 minutes chacune, cela fait une heure de prière par jour.
:::

::: goal coverage
**De combien de personnes avez-vous besoin ?** Il faut 96 personnes qui prient 15 minutes par jour pour couvrir les 24 heures. Certaines heures sont difficiles à remplir, surtout au milieu de la nuit quand la plupart de vos intercesseurs vivent au même endroit : visez donc environ 200 personnes. Cherchez aussi des réseaux dans d'autres fuseaux horaires, comme une église à l'autre bout du monde.
:::

Inviter vos propres contacts est un excellent début, mais cela ne suffit généralement pas à remplir une campagne. Demandez aussi à des pasteurs, des missionnaires et des amis d'inviter leurs réseaux.

## Qui est sur votre liste ?

::: goal people, prayer_time
- Les personnes qui ont déjà prié avec vous
- Votre église ou votre groupe de maison
- Des organisations missionnaires, des ministères et des réseaux de prière
- Des amis et des partenaires dans d'autres pays
:::

::: goal coverage
- Les personnes qui ont déjà prié avec vous
- Votre église ou votre groupe de maison
- Des organisations missionnaires, des ministères et des réseaux de prière
- Des amis et des partenaires dans d'autres pays, qui peuvent prier pendant qu'il fait nuit chez vous
:::

Vous cherchez encore des idées ? La [Liste des 100](${LIST_OF_100_URL}) de Zúme vous aide à noter toutes les personnes que Dieu a placées autour de vous.

**Racontez une histoire quand vous invitez.** Une prière que Dieu a exaucée par le passé aide les gens à voir pourquoi c'est important. Envoyez-les vers votre page d'accueil, demandez-leur de s'inscrire pour prier 15 minutes par jour pendant le ramadan, et d'inviter d'autres personnes à leur tour.

> « Veillons les uns sur les autres, pour nous exciter à la charité et aux bonnes œuvres. » (Hébreux 10.24)

[button: Ouvrir votre page d'accueil]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Ne le faites pas seul',
      preheader: 'Quatre personnes qui pourraient vous aider à mener votre campagne du ramadan.',
      body: `![Les mains de plusieurs personnes posées ensemble sur une table](image:hands-together.jpg)

Vous n'avez pas à mener seul votre campagne du ramadan. Cherchez des personnes qui pourraient vous aider :

- **Mobilisateur d'église :** qui, dans votre église, peut entraîner d'autres personnes à prier ?
- **Créateur de contenu :** qui peut faire des photos ou des vidéos sur les personnes pour qui vous priez ?
- **Aide technique :** qui peut aider les intercesseurs qui se retrouvent bloqués ?
- **Aide à la traduction :** qui peut aider pour le contenu de prière dans une autre langue ?

Invitez-les dans [Team]({team_url}). Ils pourront vous aider pour la page d'accueil, le contenu et les e-mails.

**Priez chaque jour pour vos intercesseurs**, pour que Dieu agisse dans leur cœur à travers cette campagne.

> « Aaron et Hur soutenaient ses mains, l’un d’un côté, l’autre de l’autre; et ses mains restèrent fermes jusqu’au coucher du soleil. » (Exode 17.12)

[button: Inviter votre équipe]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Qui d\'autre pourrait mener une campagne pour le ramadan ?',
      preheader: 'Faites connaître Prayer.Tools à quelqu\'un qui porte à cœur un peuple musulman.',
      body: `![Des amis réunis sur une colline au coucher du soleil](image:friends-together.jpg)

Connaissez-vous quelqu'un qui porte à cœur un peuple ou un lieu musulman ? Cette personne pourrait, elle aussi, mener sa propre campagne de prière pour le ramadan.

Racontez-lui ce que vous vivez en menant la vôtre, et faites-lui connaître Prayer.Tools dès aujourd'hui : [prayer.tools](https://prayer.tools)

> « Et ce que tu as entendu de moi en présence de beaucoup de témoins, confie-le à des hommes fidèles, qui soient capables de l’enseigner aussi à d’autres. » (2 Timothée 2.2)`
    },
    'ramadan-c.gaps': {
      subject: 'Plus qu\'une semaine',
      preheader: 'Voyez où vous en êtes de votre objectif, et comment l\'atteindre.',
      body: `![Des mains qui tiennent un globe dans la lumière du soir](image:globe-in-hand.jpg)

Le ramadan commence le {starts_on}. Voici comment tirer le meilleur de cette dernière semaine.

::: goal people
**Voyez où vous en êtes.** [Stats]({stats_url}) indique combien de personnes se sont inscrites jusqu'ici, par rapport à votre objectif.

## Atteindre votre objectif

- Demandez à chaque inscrit d'inviter une personne de plus.
- Demandez à un groupe de maison ou à une église de s'inscrire ensemble.
- Partagez votre page d'accueil encore une fois, en disant combien de personnes il vous manque.
:::

::: goal prayer_time
**Voyez où vous en êtes.** [Stats]({stats_url}) indique combien de temps de prière les gens se sont engagés à donner chaque jour, par rapport à votre objectif.

## Atteindre votre objectif

- Demandez à chaque inscrit d'inviter une personne de plus. Chaque nouveau temps de prière s'ajoute au total.
- Demandez à un groupe de maison ou à une église de prendre ensemble une heure par jour.
- Partagez votre page d'accueil encore une fois, en disant combien de prière il manque encore.
:::

::: goal coverage
**Voyez quelles heures sont encore libres.** [Stats]({stats_url}) indique à quelles heures de la journée quelqu'un prie, et lesquelles sont encore vides. Le milieu de la nuit est généralement le plus difficile à remplir.

## Combler les trous

- Demandez à quelqu'un à l'étranger de couvrir vos heures de nuit. Chez lui, il fait jour.
- Demandez à un groupe de maison ou à une église de prendre ensemble une plage horaire.
- Partagez votre page d'accueil encore une fois, en indiquant les heures encore libres.
:::

**Préparez vos intercesseurs.** Envoyez à tous les inscrits un petit mot depuis [Email]({email_url}) : remerciez-les, rappelez-leur quand cela commence, et demandez-leur d'inviter une personne de plus.

> « Sur tes murs, Jérusalem, j’ai placé des gardes; Ils ne se tairont ni jour ni nuit. » (Ésaïe 62.6)

[button: Ouvrir Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Faire durer la prière après le ramadan',
      preheader: 'Ce que reçoivent vos intercesseurs à la fin du ramadan, et la suite.',
      body: `![Des jumelles tournées vers la mer au crépuscule](image:looking-ahead.jpg)

Le ramadan se termine dans une semaine. Réfléchissez dès maintenant à la manière dont les personnes qui prient avec vous pourraient continuer à prier une fois qu'il sera fini.

Quand une campagne se termine, chaque personne qui prie reçoit un e-mail de remerciement : le nombre de fois où elle a prié, votre message et un bouton. La page de la campagne l'invite ensuite à raconter ce que Dieu a fait.

## Avant la fin du ramadan

- **Écrivez votre message de remerciement.** Dans [Campaigns]({campaigns_url}), ouvrez la campagne et remplissez son champ Thank-you message.
- **Choisissez la suite.** Le bouton peut les inviter à votre prochaine campagne, ou les orienter vers votre église, un groupe ou une autre initiative de prière.
- **Prévoyez de partager les témoignages** que les gens enverront.

Prayer.Tools existe pour faire des disciples par la prière. La prière transforme les personnes et les lieux pour lesquels nous prions, et elle nous transforme pendant que nous prions.

> « Ne nous lassons pas de faire le bien; car nous moissonnerons au temps convenable, si nous ne nous relâchons pas. » (Galates 6.9)

[button: Écrire votre message de remerciement]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Merci d\'avoir mobilisé la prière pendant ce ramadan',
      preheader: 'Votre histoire, et ce qui pourrait suivre.',
      body: `![La Grande Mosquée de La Mecque](image:mecca.jpg)

Merci d'avoir mobilisé la prière pendant ce ramadan avec {site}. Dieu seul sait tout ce que ces prières ont accompli.

**Nous aimerions entendre votre histoire.** Répondez à cet e-mail pour nous raconter comment cela s'est passé.

## Ce qui pourrait suivre

- **Une courte campagne autour de l'Aïd al-Adha**, environ deux mois après le ramadan.
- **Une campagne continue** où vos intercesseurs gardent leur temps de prière et où vous rédigez pour eux des sujets de prière.
- **La campagne de quelqu'un d'autre au prochain ramadan.** Faites connaître Prayer.Tools à quelqu'un qui pourrait en mener une : [prayer.tools](https://prayer.tools)

> « Racontez parmi les nations sa gloire, Parmi tous les peuples ses merveilles! » (Psaume 96.3)

[button: Lancer une nouvelle campagne]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Bienvenue parmi les responsables de campagne',
      preheader: 'Merci d\'avoir lancé {campaign}. Voici comment préparer votre campagne.',
      body: `![Un homme qui adore Dieu, les mains levées](image:worship-hands.jpg)

Merci d'avoir lancé {campaign} ! Vous rejoignez des responsables du monde entier qui rassemblent des gens pour prier pour des peuples, des lieux et des événements.

En tant que responsable, vous n'invitez pas seulement des gens à prier : vous aidez d'autres personnes à apprendre à prier. C'est cela, faire des disciples, et c'est au cœur de Prayer.Tools.

## Pour commencer

1. **Votre page d'accueil.** C'est la page que vous partagez. Ajoutez votre vision et une photo dans [Landing page]({landing_url}).
2. **Votre contenu de prière.** Ce sont les sujets de prière que vos intercesseurs verront chaque fois qu'ils prieront. Rédigez les vôtres ou utilisez une bibliothèque dans [Content]({content_url}).
3. **Votre équipe.** Invitez des personnes à vous aider dans [Team]({team_url}).
4. **Inscrivez-vous vous-même pour prier** sur la [page de votre campagne]({campaign_url}). Vous recevrez les mêmes e-mails que vos intercesseurs, et vous pouvez tous les voir dans [Email series]({email_series_url}).

Votre campagne peut aussi s'afficher dans d'autres langues : activez-les dans [Settings]({settings_url}), sous Languages and time zone.

> « Priez donc le maître de la moisson d’envoyer des ouvriers dans sa moisson. » (Matthieu 9.38)

[button: Ouvrir votre site]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Inviter des gens à prier',
      preheader: 'Vos propres contacts sont un début. Voici comment aller plus loin.',
      body: `![Une foule qui adore Dieu, les mains levées](image:crowd-worship.jpg)

Une fois votre page d'accueil prête, il est temps d'inviter des gens à prier.

Inviter vos propres contacts est un excellent début, mais cela ne suffit généralement pas à remplir une campagne. Demandez aussi à des pasteurs, des missionnaires et des amis d'inviter leurs réseaux.

## Qui est sur votre liste ?

::: goal people, prayer_time
- Les personnes qui ont déjà prié avec vous
- Votre église ou votre groupe de maison
- Des organisations missionnaires, des ministères et des réseaux de prière
- Des amis et des partenaires dans d'autres pays
:::

::: goal coverage
- Les personnes qui ont déjà prié avec vous
- Votre église ou votre groupe de maison
- Des organisations missionnaires, des ministères et des réseaux de prière
- Des amis et des partenaires dans d'autres pays, qui peuvent prier pendant qu'il fait nuit chez vous
:::

Vous cherchez encore des idées ? La [Liste des 100](${LIST_OF_100_URL}) de Zúme vous aide à noter toutes les personnes que Dieu a placées autour de vous.

**Racontez une histoire quand vous invitez.** Une prière que Dieu a exaucée par le passé aide les gens à voir pourquoi c'est important. Envoyez-les vers votre page d'accueil, demandez-leur de s'inscrire pour un temps de prière, et d'inviter d'autres personnes à leur tour.

> « Veillons les uns sur les autres, pour nous exciter à la charité et aux bonnes œuvres. » (Hébreux 10.24)

[button: Ouvrir votre page d'accueil]({landing_url})`
    },
    'general-c.team': {
      subject: 'Ne le faites pas seul',
      preheader: 'Quatre personnes qui pourraient vous aider à mener votre campagne.',
      body: `![Les mains de plusieurs personnes posées ensemble sur une table](image:hands-together.jpg)

Vous n'avez pas à mener {campaign} seul. Cherchez des personnes qui pourraient vous aider :

- **Mobilisateur d'église :** qui, dans votre église, peut entraîner d'autres personnes à prier ?
- **Créateur de contenu :** qui peut faire des photos ou des vidéos sur les personnes pour qui vous priez ?
- **Aide technique :** qui peut aider les intercesseurs qui se retrouvent bloqués ?
- **Aide à la traduction :** qui peut aider pour le contenu de prière dans une autre langue ?

Invitez-les dans [Team]({team_url}). Ils pourront vous aider pour la page d'accueil, le contenu et les e-mails.

**Priez chaque jour pour vos intercesseurs**, pour que Dieu agisse dans leur cœur à travers cette campagne.

> « Aaron et Hur soutenaient ses mains, l’un d’un côté, l’autre de l’autre; et ses mains restèrent fermes jusqu’au coucher du soleil. » (Exode 17.12)

[button: Inviter votre équipe]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Faire durer la prière',
      preheader: 'Ce que reçoivent vos intercesseurs à la fin de la campagne, et la suite.',
      body: `![Des jumelles tournées vers la mer au crépuscule](image:looking-ahead.jpg)

Réfléchissez dès maintenant à la manière dont les personnes qui prient avec {campaign} pourraient continuer à prier une fois la campagne terminée.

Quand une campagne se termine, chaque personne qui prie reçoit un e-mail de remerciement : le nombre de fois où elle a prié, votre message et un bouton. La page de la campagne l'invite ensuite à raconter ce que Dieu a fait.

## Avant la fin

- **Écrivez votre message de remerciement.** Dans [Campaigns]({campaigns_url}), ouvrez la campagne et remplissez son champ Thank-you message.
- **Choisissez la suite.** Le bouton peut les inviter à votre prochaine campagne, ou les orienter vers votre église, un groupe ou une autre initiative de prière.
- **Prévoyez de partager les témoignages** que les gens enverront.

Prayer.Tools existe pour faire des disciples par la prière. La prière transforme les personnes et les lieux pour lesquels nous prions, et elle nous transforme pendant que nous prions.

> « Ne nous lassons pas de faire le bien; car nous moissonnerons au temps convenable, si nous ne nous relâchons pas. » (Galates 6.9)

[button: Écrire votre message de remerciement]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Qui d\'autre pourrait mener une campagne ?',
      preheader: 'Faites connaître Prayer.Tools à quelqu\'un qui porte à cœur un peuple ou un lieu.',
      body: `![Des amis réunis sur une colline au coucher du soleil](image:friends-together.jpg)

Merci d'avoir mobilisé la prière avec {campaign}. Dieu seul sait tout ce que ces prières ont accompli.

Connaissez-vous quelqu'un qui porte à cœur un peuple, un lieu ou un événement ? Cette personne pourrait, elle aussi, mener une campagne de prière. Racontez-lui ce que vous avez vécu en menant {campaign}, et faites-lui connaître Prayer.Tools dès aujourd'hui : [prayer.tools](https://prayer.tools)

**Nous aimerions entendre votre histoire.** Répondez à cet e-mail pour nous raconter comment cela s'est passé.

> « Et ce que tu as entendu de moi en présence de beaucoup de témoins, confie-le à des hommes fidèles, qui soient capables de l’enseigner aussi à d’autres. » (2 Timothée 2.2)`
    }
  }
}

export default fr
