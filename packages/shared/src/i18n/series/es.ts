import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const es: SeriesLanguage = {
  common: {
    greeting: '¡Hola, {name}!',
    greeting_none: '¡Hola!',
    champion_reason: 'Recibes este correo porque iniciaste una campaña de oración en Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Por qué oramos durante el Ramadán',
      preheader: 'Un mes en el que muchos musulmanes buscan a Dios más que en cualquier otro momento.',
      body: `![Un hombre adorando con las manos levantadas](image:worship-hands.jpg)

Gracias por inscribirte para orar con {site} este Ramadán. Te enviaremos algunos correos breves para ayudarte a prepararte para orar.

## ¿Por qué orar por los musulmanes durante el Ramadán?

El Ramadán es uno de los cinco pilares del islam. Durante unos 30 días, los musulmanes ayunan desde el amanecer hasta la puesta del sol. Es un tiempo en el que muchos buscan a Dios como no lo hacen el resto del año, y por eso es un gran momento para pedirle a Dios que se revele a ellos y les muestre su verdad.

> "Y me buscaréis y me hallaréis, porque me buscaréis de todo vuestro corazón." (Jeremías 29:13)

Orar también te cambia a ti: mientras oras por los musulmanes, Dios hace crecer tu amor por ellos y te acerca más a Él.

## Cómo funcionan tus horarios de oración

- Antes de cada horario de oración recibirás un recordatorio con un enlace a los motivos de oración de ese día.
- Pasa tu tiempo de oración en la presencia de Dios, y deja que los motivos de oración guíen tus oraciones.
- Considera invitar a otros a orar contigo.

¿Necesitas cambiar tus horarios de oración o tus recordatorios?

[button: Administrar mis horarios de oración]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Qué esperar cuando llegue la hora de orar',
      preheader: 'Motivos de oración para cada día, un temporizador que te guía y algunos consejos.',
      body: `![Unos binoculares mirando hacia el agua al atardecer](image:looking-ahead.jpg)

Ya sea que lleves años orando o que esto sea nuevo para ti, así serán tus tiempos de oración durante el Ramadán.

## Cada tiempo de oración

- **Un recordatorio** llega antes de cada horario de oración, con un enlace a los motivos de oración de ese día.
- **Cada día tiene sus propios motivos de oración**, basados en las Escrituras y centrados en las personas por las que oras.
- **Un temporizador** en la página de oración lleva la cuenta regresiva de tu tiempo de oración y suena cuando termina. Quince minutos al día suman unas 7½ horas durante el Ramadán.

Busca un lugar tranquilo al que puedas volver, silencia tu teléfono y ten tu Biblia a mano. No te apresures: si oras más de 15 minutos, ¡qué bien!

**Escribe lo que Dios hace.** Mientras oras, puede que veas una oración respondida, sientas su paz, recibas de Él una palabra o una imagen, o descubras un nuevo amor por las personas por las que oras. Escríbelo y considera contarle a alguien lo que Dios ha hecho.

> "Mas tú, cuando ores, entra en tu aposento, y cerrada la puerta, ora a tu Padre que está en secreto; y tu Padre que ve en lo secreto te recompensará en público." (Mateo 6:6)

[button: Abrir mi página de oración]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: '¿Quién podría orar contigo?',
      preheader: 'Cada persona que se une se suma a las oraciones que suben delante de Dios.',
      body: `![Amigos juntos en una colina al atardecer](image:friends-together.jpg)

Gracias por orar con {site} este Ramadán. ¿Invitarías a alguien a orar contigo?

En Apocalipsis, las oraciones del pueblo de Dios suben delante de su trono como incienso. Cada persona que invitas se suma a esa ofrenda.

> "…todos tenían arpas, y copas de oro llenas de incienso, que son las oraciones de los santos." (Apocalipsis 5:8)

**Pregúntale al Señor a quién podrías invitar.** Fíjate si te trae a alguien a la mente:

- amigos y familia
- tu iglesia o grupo pequeño
- personas con las que trabajas o estudias

¿Todavía buscas ideas? La [Lista de 100](${LIST_OF_100_URL}) de Zúme te ayuda a anotar a las personas que Dios ha puesto a tu alrededor.

Cuéntales por qué te inscribiste y envíales el enlace para que también se inscriban. Invitar a alguien a orar es parte de ser un discípulo que hace discípulos.

[button: Invitar a alguien a orar]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'El Ramadán comienza en dos días',
      preheader: 'Algunas cosas que hacer antes de tu primer tiempo de oración.',
      body: `![Una mano escribiendo en un diario](image:journal.jpg)

El Ramadán comienza el {starts_on}. Algunas cosas que hacer antes de tu primer tiempo de oración:

- **Revisa tus horarios de oración** y agrégalos a tu calendario.
- **Elige tu lugar:** un sitio tranquilo al que puedas volver cada vez.
- **Pídele a Dios** que prepare tu corazón y el corazón de las personas por las que oras.

> "Perseverad en la oración, velando en ella con acción de gracias." (Colosenses 4:2)

[button: Administrar mis horarios de oración]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Orar juntos',
      preheader: 'Te inscribiste para orar por tu cuenta. Te contamos por qué orar también con otros.',
      body: `![Manos de distintas personas juntas sobre una mesa](image:hands-together.jpg)

Probablemente te inscribiste para orar por tu cuenta. ¿Has pensado en orar también con alguien más este Ramadán?

Orar juntos te ayuda a perseverar, y les muestra a otros cómo orar. Así es como los discípulos hacen discípulos: no solo orando, sino ayudando a otros a orar.

## Tres maneras de empezar

- **Durante una comida o un café:** ora con los motivos de oración del día junto a un amigo, un compañero de trabajo o tu familia.
- **Con tu grupo pequeño o tu iglesia:** comparte los motivos de oración y oren por las personas por las que ora tu campaña.
- **En línea:** invita a otros a una videollamada corta para orar juntos, una vez o cada semana del Ramadán.

> "Porque donde están dos o tres congregados en mi nombre, allí estoy yo en medio de ellos." (Mateo 18:20)

[button: Abrir mi página de oración]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'La oración no termina cuando termina el Ramadán',
      preheader: 'Maneras de seguir orando y de seguir creciendo en la oración.',
      body: `![Una mano escribiendo en un diario](image:journal.jpg)

Gracias por orar durante el Ramadán con {site}. Dios ha escuchado cada una de tus oraciones.

La oración por las naciones no tiene por qué terminar aquí:

- **Mantén tu tiempo de oración.** El hábito que has formado es un regalo. Mantén la misma hora cada día y sigue orando por las mismas personas.
- **Únete a otra campaña.** Hay campañas de oración todo el año, por pueblos, lugares y eventos.
- **Sigue creciendo en la oración.** El Ciclo de Oración te guía por 12 maneras en que la Biblia nos enseña a orar, cinco minutos cada una. Úsalo por tu cuenta y compártelo con alguien a quien estés ayudando a seguir a Jesús.

> "Orad sin cesar." (1 Tesalonicenses 5:17)

[button: Probar el Ciclo de Oración](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Tus oraciones importan',
      preheader: 'Qué pasa cuando oras y cómo funcionan tus horarios de oración.',
      body: `![Personas adorando con las manos levantadas](image:crowd-worship.jpg)

Gracias por inscribirte para orar con {campaign}. Te enviaremos algunos correos breves para ayudarte a prepararte para orar.

Cuando oras, Dios obra en las personas y los lugares por los que oras. También obra en ti: orar por otros hace crecer tu amor por ellos y te acerca más a Él.

> "Exhorto ante todo, a que se hagan rogativas, oraciones, peticiones y acciones de gracias, por todos los hombres." (1 Timoteo 2:1)

## Cómo funcionan tus horarios de oración

- Antes de cada horario de oración recibirás un recordatorio con un enlace a los motivos de oración de ese momento.
- Pasa tu tiempo de oración en la presencia de Dios, y deja que los motivos de oración guíen tus oraciones.
- Considera invitar a otros a orar contigo.

¿Necesitas cambiar tus horarios de oración o tus recordatorios?

[button: Administrar mis horarios de oración]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Cómo aprovechar al máximo tu tiempo de oración',
      preheader: 'Algunas cosas que ayudan, y por qué escribir lo que Dios hace.',
      body: `![Unos binoculares mirando hacia el agua al atardecer](image:looking-ahead.jpg)

Ya sea que lleves años orando o que esto sea nuevo para ti, algunas cosas ayudan.

## Claves para un buen tiempo de oración

- Busca un lugar tranquilo al que puedas volver cada vez.
- Silencia las notificaciones de tu teléfono.
- Ten tu Biblia a mano, y lee despacio los versículos de los motivos de oración.
- No te apresures. Si oras más de lo previsto, ¡qué bien!

**Escribe lo que Dios hace.** Mientras oras, puede que veas una oración respondida, sientas su paz, recibas de Él una palabra o una imagen, o descubras un nuevo amor por las personas por las que oras. Escríbelo y considera contarle a alguien lo que Dios ha hecho.

> "Mas tú, cuando ores, entra en tu aposento, y cerrada la puerta, ora a tu Padre que está en secreto; y tu Padre que ve en lo secreto te recompensará en público." (Mateo 6:6)

[button: Abrir mi página de oración]({pray_url})`
    },
    'general-i.invite': {
      subject: '¿Quién podría orar contigo?',
      preheader: 'Cada persona que se une se suma a las oraciones que suben delante de Dios.',
      body: `![Amigos juntos en una colina al atardecer](image:friends-together.jpg)

Gracias por orar con {campaign}. ¿Invitarías a alguien a orar contigo?

En Apocalipsis, las oraciones del pueblo de Dios suben delante de su trono como incienso. Cada persona que invitas se suma a esa ofrenda.

> "…todos tenían arpas, y copas de oro llenas de incienso, que son las oraciones de los santos." (Apocalipsis 5:8)

**Pregúntale al Señor a quién podrías invitar.** Fíjate si te trae a alguien a la mente:

- amigos y familia
- tu iglesia o grupo pequeño
- personas con las que trabajas o estudias

Si no te viene ningún nombre a la mente, la [Lista de 100](${LIST_OF_100_URL}) de Zúme te ayuda a anotar a las personas que Dios ha puesto a tu alrededor.

Cuéntales por qué te inscribiste y envíales el enlace para que también se inscriban. Invitar a alguien a orar es parte de ser un discípulo que hace discípulos.

[button: Invitar a alguien a orar]({share_url})`
    },
    'general-i.together': {
      subject: 'Orar juntos',
      preheader: 'Te inscribiste para orar por tu cuenta. Te contamos por qué orar también con otros.',
      body: `![Manos de distintas personas juntas sobre una mesa](image:hands-together.jpg)

Probablemente te inscribiste para orar por tu cuenta. ¿Has pensado en orar también con alguien más?

Orar juntos te ayuda a perseverar, y les muestra a otros cómo orar. Así es como los discípulos hacen discípulos: no solo orando, sino ayudando a otros a orar.

## Tres maneras de empezar

- **Durante una comida o un café:** ora con los motivos de oración junto a un amigo, un compañero de trabajo o tu familia.
- **Con tu grupo pequeño o tu iglesia:** comparte los motivos de oración y oren por las personas por las que ora tu campaña.
- **En línea:** invita a otros a una videollamada corta para orar juntos, una vez o cada semana.

> "Porque donde están dos o tres congregados en mi nombre, allí estoy yo en medio de ellos." (Mateo 18:20)

[button: Abrir mi página de oración]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Crecer en la oración',
      preheader: 'Una manera de seguir creciendo en la oración.',
      body: `![Una mano escribiendo en un diario](image:journal.jpg)

Gracias por orar con {campaign}. Dios ha escuchado cada una de tus oraciones.

Esta es una manera de seguir creciendo en la oración: **el Ciclo de Oración** te guía por 12 maneras en que la Biblia nos enseña a orar, cinco minutos cada una. Al final, habrás orado durante una hora. Úsalo por tu cuenta y compártelo con alguien a quien estés ayudando a seguir a Jesús.

> "Señor, enséñanos a orar, como también Juan enseñó a sus discípulos." (Lucas 11:1)

[button: Probar el Ciclo de Oración](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Te damos la bienvenida, líder de oración',
      preheader: 'Gracias por iniciar una campaña de Ramadán. Así puedes prepararla.',
      body: `![Un hombre adorando con las manos levantadas](image:worship-hands.jpg)

::: goal people
¡Gracias por iniciar una campaña de Ramadán en {site}! Te has unido a líderes de todo el mundo que reúnen a personas para orar por los musulmanes durante el Ramadán.
:::

::: goal prayer_time
¡Gracias por iniciar una campaña de Ramadán en {site}! Te has unido a líderes de todo el mundo que reúnen horas de oración cada día por los musulmanes durante el Ramadán.
:::

::: goal coverage
¡Gracias por iniciar una campaña de Ramadán en {site}! Te has unido a líderes de todo el mundo que reúnen a personas para orar 24/7 por los musulmanes durante el Ramadán.
:::

Como líder, no solo invitas a otros a orar: les ayudas a aprender a orar. Eso es discipulado, y está en el corazón de Prayer.Tools.

## Primeros pasos

1. **Tu página de inicio.** Es la página que compartes. Agrega tu visión y una foto en [Landing page]({landing_url}).
2. **Tu contenido de oración.** Son los motivos de oración que tus intercesores verán cada vez que oren. Prayer.Tools ofrece 30 días de motivos para el Ramadán. Si todavía no ves el contenido de este año, es porque aún se está preparando. También puedes agregar el tuyo en [Content]({content_url}).
3. **Tu equipo.** Invita a otras personas a ayudarte en [Team]({team_url}).
4. **Inscríbete tú también para orar** en la [página de tu campaña]({campaign_url}). Recibirás los mismos correos que tus intercesores, y puedes verlos todos en [Email series]({email_series_url}).

Tu campaña también se puede mostrar en otros idiomas: actívalos en [Settings]({settings_url}), en Languages and time zone.

> "Rogad, pues, al Señor de la mies, que envíe obreros a su mies." (Mateo 9:38)

[button: Abrir tu sitio]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Invitar a otros a orar',
      preheader: 'Tus propios contactos son un comienzo. Así puedes llegar más lejos.',
      body: `![Personas adorando con las manos levantadas](image:crowd-worship.jpg)

Cuando tu página de inicio esté lista, es hora de invitar a otros a orar por los musulmanes que Dios ha puesto en tu corazón.

::: goal people
**Ponle un número.** Tu campaña cuenta cuántas personas se inscriben para orar. Cuando invites, di cuántas personas quieres alcanzar: un número claro les ayuda a ver que son parte de algo más grande.
:::

::: goal prayer_time
**Piensa en horas de oración.** Tu campaña suma cuánto tiempo de oración se compromete cada día. Cada horario de oración cuenta: cuatro personas que oran 15 minutos cada una suman una hora de oración al día.
:::

::: goal coverage
**¿Cuántas personas necesitas?** Se necesitan 96 personas orando 15 minutos al día para cubrir las 24 horas. Algunas horas son difíciles de cubrir, sobre todo en plena noche si la mayoría de tus intercesores vive en el mismo lugar, así que apunta a unas 200 personas. Busca también redes en otras zonas horarias, como una iglesia al otro lado del mundo.
:::

Invitar a tus propios contactos es un gran comienzo, pero normalmente no bastan para llenar una campaña. Pide a pastores, misioneros y amigos que también inviten a sus redes.

## ¿Quién está en tu lista?

::: goal people, prayer_time
- Personas que ya oraron contigo antes
- Tu iglesia o grupo pequeño
- Organizaciones misioneras, ministerios y redes de oración
- Amigos y colaboradores en otros países
:::

::: goal coverage
- Personas que ya oraron contigo antes
- Tu iglesia o grupo pequeño
- Organizaciones misioneras, ministerios y redes de oración
- Amigos y colaboradores en otros países, que pueden orar mientras es de noche donde estás
:::

¿Todavía buscas ideas? La [Lista de 100](${LIST_OF_100_URL}) de Zúme te ayuda a anotar a todas las personas que Dios ha puesto a tu alrededor.

**Cuenta una historia cuando invites.** Una ocasión en que Dios respondió una oración ayuda a las personas a ver por qué esto importa. Llévalos a tu página de inicio, pídeles que se inscriban para orar 15 minutos al día durante el Ramadán, y que inviten también a otros.

> "Y considerémonos unos a otros para estimularnos al amor y a las buenas obras." (Hebreos 10:24)

[button: Abrir tu página de inicio]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'No lo hagas en solitario',
      preheader: 'Cuatro personas que podrían ayudarte a dirigir tu campaña de Ramadán.',
      body: `![Manos de distintas personas juntas sobre una mesa](image:hands-together.jpg)

No tienes que dirigir tu campaña de Ramadán sin ayuda. Busca personas que puedan ayudarte:

- **Movilizador en la iglesia:** ¿quién en tu iglesia puede animar a otros a orar?
- **Creador de contenido:** ¿quién puede hacer fotos o videos sobre las personas por las que oras?
- **Ayudante técnico:** ¿quién puede ayudar a los intercesores que se atascan?
- **Ayudante de traducción:** ¿quién puede ayudar con el contenido de oración en otro idioma?

Invítalos en [Team]({team_url}). Podrán ayudar con la página de inicio, el contenido y el correo.

**Ora por tus intercesores cada día**, para que Dios obre en sus corazones a través de esta campaña.

> "Aarón y Hur sostenían sus manos, el uno de un lado y el otro de otro; así hubo en sus manos firmeza hasta que se puso el sol." (Éxodo 17:12)

[button: Invitar a tu equipo]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: '¿Quién más podría liderar una campaña de Ramadán?',
      preheader: 'Comparte Prayer.Tools con alguien que lleve en el corazón a un pueblo musulmán.',
      body: `![Amigos juntos en una colina al atardecer](image:friends-together.jpg)

¿Conoces a alguien que lleve en el corazón a un pueblo o un lugar musulmán? También podría liderar su propia campaña de oración durante el Ramadán.

Cuéntale cómo ha sido liderar la tuya, y comparte hoy Prayer.Tools con esa persona: [prayer.tools](https://prayer.tools)

> "Lo que has oído de mí ante muchos testigos, esto encarga a hombres fieles que sean idóneos para enseñar también a otros." (2 Timoteo 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Falta una semana',
      preheader: 'Mira cuánto te falta para tu meta y cómo alcanzarla.',
      body: `![Manos sosteniendo un globo terráqueo bajo el sol de la tarde](image:globe-in-hand.jpg)

El Ramadán comienza el {starts_on}. Así puedes aprovechar al máximo la última semana.

::: goal people
**Mira cuánto te falta.** [Stats]({stats_url}) muestra cuántas personas se han inscrito hasta ahora, comparado con tu meta.

## Alcanza tu meta

- Pide a cada persona inscrita que invite a una persona más.
- Pide a un grupo pequeño o a una iglesia que se inscriban juntos.
- Comparte tu página de inicio una vez más, diciendo cuántas personas más necesitas.
:::

::: goal prayer_time
**Mira cuánto te falta.** [Stats]({stats_url}) muestra cuánto tiempo de oración se ha comprometido cada día, comparado con tu meta.

## Alcanza tu meta

- Pide a cada persona inscrita que invite a una persona más. Cada nuevo horario de oración se suma al total.
- Pide a un grupo pequeño o a una iglesia que tomen juntos una hora al día.
- Comparte tu página de inicio una vez más, diciendo cuánta oración falta todavía.
:::

::: goal coverage
**Mira qué horas siguen libres.** [Stats]({stats_url}) muestra qué horas del día tienen a alguien orando y cuáles siguen vacías. La madrugada suele ser lo más difícil de cubrir.

## Cubre los huecos

- Pide a alguien en el extranjero que cubra tus horas de la noche. Allí es de día.
- Pide a un grupo pequeño o a una iglesia que tomen juntos un bloque de horas.
- Comparte tu página de inicio una vez más, indicando las horas que siguen libres.
:::

**Prepara a tus intercesores.** Envía a todos los inscritos una nota breve desde [Email]({email_url}): dales las gracias, recuérdales cuándo empieza y pídeles que inviten a una persona más.

> "Sobre tus muros, oh Jerusalén, he puesto guardas; todo el día y toda la noche no callarán jamás." (Isaías 62:6)

[button: Abrir Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Que la oración continúe después del Ramadán',
      preheader: 'Lo que reciben tus intercesores cuando termina el Ramadán, y lo que viene después.',
      body: `![Unos binoculares mirando hacia el agua al atardecer](image:looking-ahead.jpg)

El Ramadán termina en una semana. Piensa con tiempo en cómo las personas que oran contigo podrían seguir orando cuando termine.

Cuando una campaña termina, todos los que oran reciben un correo de agradecimiento: cuántas veces oraron, tu mensaje y un botón. Luego, la página de la campaña les pide que compartan sus testimonios de lo que Dios hizo.

## Antes de que termine el Ramadán

- **Escribe tu mensaje de agradecimiento.** En [Campaigns]({campaigns_url}), abre la campaña y completa su Thank-you message.
- **Elige lo que viene después.** El botón puede invitarlos a tu próxima campaña, o llevarlos a tu iglesia, a un grupo o a otra iniciativa de oración.
- **Planea compartir los testimonios** que la gente envíe.

Prayer.Tools existe para el discipulado a través de la oración. La oración cambia a las personas y los lugares por los que oramos, y nos cambia a nosotros mientras oramos.

> "No nos cansemos, pues, de hacer bien; porque a su tiempo segaremos, si no desmayamos." (Gálatas 6:9)

[button: Escribir tu mensaje de agradecimiento]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Gracias por liderar la oración este Ramadán',
      preheader: 'Tu historia, y lo que podría venir después.',
      body: `![La Gran Mezquita de La Meca](image:mecca.jpg)

Gracias por liderar la oración este Ramadán con {site}. Solo Dios sabe todo lo que esas oraciones han hecho.

**Nos encantaría escuchar tu historia.** Responde a este correo y cuéntanos cómo te fue.

## Lo que podría venir después

- **Una campaña corta en torno a la Fiesta del Sacrificio (Eid al-Adha)**, unos dos meses después del Ramadán.
- **Una campaña continua** en la que tus intercesores mantienen su tiempo de oración y tú escribes motivos de oración para ellos.
- **La campaña de otra persona el próximo Ramadán.** Comparte Prayer.Tools con alguien que pueda liderar una: [prayer.tools](https://prayer.tools)

> "Proclamad entre las naciones su gloria, En todos los pueblos sus maravillas." (Salmo 96:3)

[button: Iniciar una nueva campaña]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Te damos la bienvenida, líder de oración',
      preheader: 'Gracias por iniciar {campaign}. Así puedes dejarlo todo listo.',
      body: `![Un hombre adorando con las manos levantadas](image:worship-hands.jpg)

¡Gracias por iniciar {campaign}! Te has unido a líderes de todo el mundo que reúnen a personas para orar por pueblos, lugares y eventos.

Como líder, no solo invitas a otros a orar: les ayudas a aprender a orar. Eso es discipulado, y está en el corazón de Prayer.Tools.

## Primeros pasos

1. **Tu página de inicio.** Es la página que compartes. Agrega tu visión y una foto en [Landing page]({landing_url}).
2. **Tu contenido de oración.** Son los motivos de oración que tus intercesores verán cada vez que oren. Escribe el tuyo o usa una biblioteca en [Content]({content_url}).
3. **Tu equipo.** Invita a otras personas a ayudarte en [Team]({team_url}).
4. **Inscríbete tú también para orar** en la [página de tu campaña]({campaign_url}). Recibirás los mismos correos que tus intercesores, y puedes verlos todos en [Email series]({email_series_url}).

Tu campaña también se puede mostrar en otros idiomas: actívalos en [Settings]({settings_url}), en Languages and time zone.

> "Rogad, pues, al Señor de la mies, que envíe obreros a su mies." (Mateo 9:38)

[button: Abrir tu sitio]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Invitar a otros a orar',
      preheader: 'Tus propios contactos son un comienzo. Así puedes llegar más lejos.',
      body: `![Personas adorando con las manos levantadas](image:crowd-worship.jpg)

Cuando tu página de inicio esté lista, es hora de invitar a otros a orar.

Invitar a tus propios contactos es un gran comienzo, pero normalmente no bastan para llenar una campaña. Pide a pastores, misioneros y amigos que también inviten a sus redes.

## ¿Quién está en tu lista?

::: goal people, prayer_time
- Personas que ya oraron contigo antes
- Tu iglesia o grupo pequeño
- Organizaciones misioneras, ministerios y redes de oración
- Amigos y colaboradores en otros países
:::

::: goal coverage
- Personas que ya oraron contigo antes
- Tu iglesia o grupo pequeño
- Organizaciones misioneras, ministerios y redes de oración
- Amigos y colaboradores en otros países, que pueden orar mientras es de noche donde estás
:::

¿Todavía buscas ideas? La [Lista de 100](${LIST_OF_100_URL}) de Zúme te ayuda a anotar a todas las personas que Dios ha puesto a tu alrededor.

**Cuenta una historia cuando invites.** Una ocasión en que Dios respondió una oración ayuda a las personas a ver por qué esto importa. Llévalos a tu página de inicio, pídeles que se inscriban en un horario de oración, y que inviten también a otros.

> "Y considerémonos unos a otros para estimularnos al amor y a las buenas obras." (Hebreos 10:24)

[button: Abrir tu página de inicio]({landing_url})`
    },
    'general-c.team': {
      subject: 'No lo hagas en solitario',
      preheader: 'Cuatro personas que podrían ayudarte a dirigir tu campaña.',
      body: `![Manos de distintas personas juntas sobre una mesa](image:hands-together.jpg)

No tienes que dirigir {campaign} sin ayuda. Busca personas que puedan ayudarte:

- **Movilizador en la iglesia:** ¿quién en tu iglesia puede animar a otros a orar?
- **Creador de contenido:** ¿quién puede hacer fotos o videos sobre las personas por las que oras?
- **Ayudante técnico:** ¿quién puede ayudar a los intercesores que se atascan?
- **Ayudante de traducción:** ¿quién puede ayudar con el contenido de oración en otro idioma?

Invítalos en [Team]({team_url}). Podrán ayudar con la página de inicio, el contenido y el correo.

**Ora por tus intercesores cada día**, para que Dios obre en sus corazones a través de esta campaña.

> "Aarón y Hur sostenían sus manos, el uno de un lado y el otro de otro; así hubo en sus manos firmeza hasta que se puso el sol." (Éxodo 17:12)

[button: Invitar a tu equipo]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Que la oración continúe',
      preheader: 'Lo que reciben tus intercesores cuando termina la campaña, y lo que viene después.',
      body: `![Unos binoculares mirando hacia el agua al atardecer](image:looking-ahead.jpg)

Piensa con tiempo en cómo las personas que oran con {campaign} podrían seguir orando cuando termine.

Cuando una campaña termina, todos los que oran reciben un correo de agradecimiento: cuántas veces oraron, tu mensaje y un botón. Luego, la página de la campaña les pide que compartan sus testimonios de lo que Dios hizo.

## Antes de que termine

- **Escribe tu mensaje de agradecimiento.** En [Campaigns]({campaigns_url}), abre la campaña y completa su Thank-you message.
- **Elige lo que viene después.** El botón puede invitarlos a tu próxima campaña, o llevarlos a tu iglesia, a un grupo o a otra iniciativa de oración.
- **Planea compartir los testimonios** que la gente envíe.

Prayer.Tools existe para el discipulado a través de la oración. La oración cambia a las personas y los lugares por los que oramos, y nos cambia a nosotros mientras oramos.

> "No nos cansemos, pues, de hacer bien; porque a su tiempo segaremos, si no desmayamos." (Gálatas 6:9)

[button: Escribir tu mensaje de agradecimiento]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: '¿Quién más podría liderar una campaña?',
      preheader: 'Comparte Prayer.Tools con alguien que lleve en el corazón a un pueblo o un lugar.',
      body: `![Amigos juntos en una colina al atardecer](image:friends-together.jpg)

Gracias por liderar la oración con {campaign}. Solo Dios sabe todo lo que esas oraciones han hecho.

¿Conoces a alguien que lleve en el corazón a un pueblo, un lugar o un evento? También podría liderar una campaña de oración. Cuéntale cómo ha sido liderar {campaign}, y comparte hoy Prayer.Tools con esa persona: [prayer.tools](https://prayer.tools)

**Nos encantaría escuchar tu historia.** Responde a este correo y cuéntanos cómo te fue.

> "Lo que has oído de mí ante muchos testigos, esto encarga a hombres fieles que sean idóneos para enseñar también a otros." (2 Timoteo 2:2)`
    }
  }
}

export default es
