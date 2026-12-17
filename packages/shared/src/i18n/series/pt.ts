import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const pt: SeriesLanguage = {
  common: {
    greeting: 'Olá, {name},',
    greeting_none: 'Olá,',
    champion_reason: 'Você está recebendo isto porque criou uma campanha de oração no Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Por que oramos durante o Ramadã',
      preheader: 'Um mês em que muitos muçulmanos buscam a Deus mais do que em qualquer outra época.',
      body: `![Um homem adorando com as mãos levantadas](image:worship-hands.jpg)

Obrigado por se inscrever para orar com {site} neste Ramadã. Vamos enviar alguns e-mails curtos para ajudar você a se preparar para orar.

## Por que orar pelos muçulmanos durante o Ramadã?

O Ramadã é um dos cinco pilares do islã. Durante cerca de 30 dias, os muçulmanos jejuam do amanhecer ao pôr do sol. É uma época em que muitos buscam a Deus como não fazem no resto do ano, por isso é um ótimo momento para pedir a Deus que se revele a eles e lhes mostre a sua verdade.

> "Vocês me buscarão e me acharão quando me buscarem de todo o coração." (Jeremias 29:13)

Orar também transforma você: enquanto você ora pelos muçulmanos, Deus faz crescer o seu amor por eles e leva você para mais perto dele.

## Como funcionam seus horários de oração

- Antes de cada horário de oração, você receberá um lembrete com um link para os motivos de oração daquele dia.
- Passe seu tempo de oração na presença de Deus e use os motivos de oração para guiar suas orações.
- Pense em convidar outras pessoas para orar com você.

Precisa mudar seus horários de oração ou lembretes?

[button: Gerenciar meus horários de oração]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'O que esperar na hora de orar',
      preheader: 'Motivos de oração para cada dia, um cronômetro para guiar você e algumas dicas.',
      body: `![Binóculos olhando para o mar ao entardecer](image:looking-ahead.jpg)

Quer você ore há anos, quer isso seja novidade para você, veja como serão seus momentos de oração no Ramadã.

## Cada momento de oração

- **Um lembrete** chega antes de cada horário de oração, com um link para os motivos de oração daquele dia.
- **Cada dia tem seus próprios motivos de oração**, baseados nas Escrituras e voltados para as pessoas por quem você ora.
- **Um cronômetro** na página de oração faz a contagem regressiva do seu tempo de oração e toca quando termina. Quinze minutos por dia somam cerca de 7½ horas durante o Ramadã.

Encontre um lugar tranquilo para onde você possa voltar, silencie o celular e tenha sua Bíblia por perto. Não tenha pressa: se orar mais de 15 minutos, ótimo!

**Anote o que Deus faz.** Enquanto você ora, talvez veja uma oração respondida, sinta a paz de Deus, receba dele uma palavra ou uma imagem, ou descubra um novo amor pelas pessoas por quem você ora. Anote e pense em contar a alguém o que Deus fez.

> "Mas, ao orar, entre no seu quarto e, fechada a porta, ore ao seu Pai, que está em secreto. E o seu Pai, que vê em secreto, lhe dará a recompensa." (Mateus 6:6)

[button: Abrir minha página de oração]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Quem poderia orar com você?',
      preheader: 'Cada pessoa que participa se soma às orações que sobem diante de Deus.',
      body: `![Amigos juntos numa colina ao pôr do sol](image:friends-together.jpg)

Obrigado por orar com {site} neste Ramadã. Você convidaria alguém para orar com você?

Em Apocalipse, as orações do povo de Deus sobem diante do seu trono como incenso. Cada pessoa que você convida aumenta essa oferta.

> "…tendo cada um deles uma harpa e taças de ouro cheias de incenso, que são as orações dos santos." (Apocalipse 5:8)

**Pergunte ao Senhor quem você poderia convidar.** Veja se ele traz alguém à sua mente:

- amigos e família
- sua igreja ou pequeno grupo
- pessoas com quem você trabalha ou estuda

Ainda procurando ideias? A [Lista dos 100](${LIST_OF_100_URL}) do Zúme ajuda você a anotar as pessoas que Deus colocou ao seu redor.

Conte por que você se inscreveu e envie o link para que elas também se inscrevam. Convidar alguém para orar faz parte de ser um discípulo que faz discípulos.

[button: Convidar alguém para orar]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'O Ramadã começa em dois dias',
      preheader: 'Algumas coisas para fazer antes do seu primeiro momento de oração.',
      body: `![Uma mão escrevendo num diário](image:journal.jpg)

O Ramadã começa em {starts_on}. Algumas coisas para fazer antes do seu primeiro momento de oração:

- **Confira seus horários de oração** e adicione-os ao seu calendário.
- **Escolha seu lugar:** um lugar tranquilo para onde você possa voltar sempre.
- **Peça a Deus** que prepare o seu coração e o coração das pessoas por quem você ora.

> "Continuem a orar, vigiando em oração com ação de graças." (Colossenses 4:2)

[button: Gerenciar meus horários de oração]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Orar juntos',
      preheader: 'Você se inscreveu para orar por conta própria. Veja por que orar também com outras pessoas.',
      body: `![Mãos de pessoas diferentes juntas sobre uma mesa](image:hands-together.jpg)

Você provavelmente se inscreveu para orar por conta própria. Já pensou em orar também com outra pessoa neste Ramadã?

Orar juntos ajuda você a perseverar e mostra a outras pessoas como orar. É assim que discípulos fazem discípulos: não só orando, mas ajudando outros a orar.

## Três maneiras de começar

- **Durante uma refeição ou um café:** ore pelos motivos de oração do dia junto com um amigo, um colega de trabalho ou sua família.
- **Com seu pequeno grupo ou igreja:** compartilhe os motivos de oração e orem pelas pessoas por quem sua campanha está orando.
- **On-line:** convide outras pessoas para uma chamada de vídeo curta para orar juntos, uma vez ou toda semana do Ramadã.

> "Porque, onde estiverem dois ou três reunidos em meu nome, ali estou no meio deles." (Mateus 18:20)

[button: Abrir minha página de oração]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'A oração não para quando o Ramadã termina',
      preheader: 'Maneiras de continuar orando e de continuar crescendo na oração.',
      body: `![Uma mão escrevendo num diário](image:journal.jpg)

Obrigado por orar durante o Ramadã com {site}. Deus ouviu cada uma das suas orações.

A oração pelas nações não precisa parar aqui:

- **Mantenha seu momento de oração.** O hábito que você construiu é um presente. Mantenha o mesmo horário todos os dias e continue orando pelas mesmas pessoas.
- **Participe de outra campanha.** Há campanhas de oração o ano todo, por povos, lugares e eventos.
- **Continue crescendo na oração.** O Ciclo de Oração guia você por 12 maneiras como a Bíblia nos ensina a orar, cinco minutos cada uma. Use-o por conta própria e compartilhe-o com alguém que você está ajudando a seguir Jesus.

> "Orem sem cessar." (1 Tessalonicenses 5:17)

[button: Experimentar o Ciclo de Oração](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Suas orações importam',
      preheader: 'O que acontece quando você ora e como funcionam seus horários de oração.',
      body: `![Pessoas adorando com as mãos levantadas](image:crowd-worship.jpg)

Obrigado por se inscrever para orar com {campaign}. Vamos enviar alguns e-mails curtos para ajudar você a se preparar para orar.

Quando você ora, Deus age nas pessoas e nos lugares pelos quais você ora. Ele age em você também: orar pelos outros faz crescer o seu amor por eles e leva você para mais perto de Deus.

> "Antes de tudo, peço que se façam súplicas, orações, intercessões e ações de graças em favor de todas as pessoas." (1 Timóteo 2:1)

## Como funcionam seus horários de oração

- Antes de cada horário de oração, você receberá um lembrete com um link para os motivos de oração daquele horário.
- Passe seu tempo de oração na presença de Deus e use os motivos de oração para guiar suas orações.
- Pense em convidar outras pessoas para orar com você.

Precisa mudar seus horários de oração ou lembretes?

[button: Gerenciar meus horários de oração]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Como aproveitar ao máximo seu tempo de oração',
      preheader: 'Algumas coisas que ajudam, e por que anotar o que Deus faz.',
      body: `![Binóculos olhando para o mar ao entardecer](image:looking-ahead.jpg)

Quer você ore há anos, quer isso seja novidade para você, algumas coisas ajudam.

## Dicas para um bom tempo de oração

- Encontre um lugar tranquilo para onde você possa voltar sempre.
- Silencie as notificações do celular.
- Tenha sua Bíblia por perto e leia devagar os versículos dos motivos de oração.
- Não tenha pressa. Se orar mais do que planejou, ótimo!

**Anote o que Deus faz.** Enquanto você ora, talvez veja uma oração respondida, sinta a paz de Deus, receba dele uma palavra ou uma imagem, ou descubra um novo amor pelas pessoas por quem você ora. Anote e pense em contar a alguém o que Deus fez.

> "Mas, ao orar, entre no seu quarto e, fechada a porta, ore ao seu Pai, que está em secreto. E o seu Pai, que vê em secreto, lhe dará a recompensa." (Mateus 6:6)

[button: Abrir minha página de oração]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Quem poderia orar com você?',
      preheader: 'Cada pessoa que participa se soma às orações que sobem diante de Deus.',
      body: `![Amigos juntos numa colina ao pôr do sol](image:friends-together.jpg)

Obrigado por orar com {campaign}. Você convidaria alguém para orar com você?

Em Apocalipse, as orações do povo de Deus sobem diante do seu trono como incenso. Cada pessoa que você convida aumenta essa oferta.

> "…tendo cada um deles uma harpa e taças de ouro cheias de incenso, que são as orações dos santos." (Apocalipse 5:8)

**Pergunte ao Senhor quem você poderia convidar.** Veja se ele traz alguém à sua mente:

- amigos e família
- sua igreja ou pequeno grupo
- pessoas com quem você trabalha ou estuda

Se nenhum nome vier à mente, a [Lista dos 100](${LIST_OF_100_URL}) do Zúme ajuda você a anotar as pessoas que Deus colocou ao seu redor.

Conte por que você se inscreveu e envie o link para que elas também se inscrevam. Convidar alguém para orar faz parte de ser um discípulo que faz discípulos.

[button: Convidar alguém para orar]({share_url})`
    },
    'general-i.together': {
      subject: 'Orar juntos',
      preheader: 'Você se inscreveu para orar por conta própria. Veja por que orar também com outras pessoas.',
      body: `![Mãos de pessoas diferentes juntas sobre uma mesa](image:hands-together.jpg)

Você provavelmente se inscreveu para orar por conta própria. Já pensou em orar também com outra pessoa?

Orar juntos ajuda você a perseverar e mostra a outras pessoas como orar. É assim que discípulos fazem discípulos: não só orando, mas ajudando outros a orar.

## Três maneiras de começar

- **Durante uma refeição ou um café:** ore pelos motivos de oração junto com um amigo, um colega de trabalho ou sua família.
- **Com seu pequeno grupo ou igreja:** compartilhe os motivos de oração e orem pelas pessoas por quem sua campanha está orando.
- **On-line:** convide outras pessoas para uma chamada de vídeo curta para orar juntos, uma vez ou toda semana.

> "Porque, onde estiverem dois ou três reunidos em meu nome, ali estou no meio deles." (Mateus 18:20)

[button: Abrir minha página de oração]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Crescer na oração',
      preheader: 'Uma maneira de continuar crescendo na oração.',
      body: `![Uma mão escrevendo num diário](image:journal.jpg)

Obrigado por orar com {campaign}. Deus ouviu cada uma das suas orações.

Aqui está uma maneira de continuar crescendo na oração: **o Ciclo de Oração** guia você por 12 maneiras como a Bíblia nos ensina a orar, cinco minutos cada uma. No fim, você terá orado por uma hora. Use-o por conta própria e compartilhe-o com alguém que você está ajudando a seguir Jesus.

> "Senhor, ensine-nos a orar como também João ensinou os discípulos dele." (Lucas 11:1)

[button: Experimentar o Ciclo de Oração](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Boas-vindas, líder de oração',
      preheader: 'Obrigado por criar uma campanha de Ramadã. Veja como prepará-la.',
      body: `![Um homem adorando com as mãos levantadas](image:worship-hands.jpg)

::: goal people
Obrigado por criar uma campanha de Ramadã em {site}! Você se juntou a líderes do mundo todo que reúnem pessoas para orar pelos muçulmanos durante o Ramadã.
:::

::: goal prayer_time
Obrigado por criar uma campanha de Ramadã em {site}! Você se juntou a líderes do mundo todo que reúnem horas de oração todos os dias pelos muçulmanos durante o Ramadã.
:::

::: goal coverage
Obrigado por criar uma campanha de Ramadã em {site}! Você se juntou a líderes do mundo todo que reúnem pessoas para orar 24/7 pelos muçulmanos durante o Ramadã.
:::

Como líder, você não apenas convida pessoas para orar: você ajuda outros a aprender a orar. Isso é discipulado, e está no coração do Prayer.Tools.

## Primeiros passos

1. **Sua página inicial.** É a página que você compartilha. Adicione sua visão e uma foto em [Landing page]({landing_url}).
2. **Seu conteúdo de oração.** São os motivos de oração que seus intercessores verão sempre que orarem. O Prayer.Tools oferece 30 dias de motivos para o Ramadã. Se você ainda não vê o conteúdo deste ano, é porque ele ainda está sendo preparado. Você também pode adicionar o seu em [Content]({content_url}).
3. **Sua equipe.** Convide pessoas para ajudar você em [Team]({team_url}).
4. **Inscreva-se você também para orar** na [página da sua campanha]({campaign_url}). Você receberá os mesmos e-mails que seus intercessores, e pode ver todos eles em [Email series]({email_series_url}).

Sua campanha também pode ser exibida em outros idiomas: ative-os em [Settings]({settings_url}), em Languages and time zone.

> "Por isso, peçam ao Senhor da seara que mande trabalhadores para a sua seara." (Mateus 9:38)

[button: Abrir seu site]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Convidar pessoas para orar',
      preheader: 'Seus próprios contatos são um começo. Veja como ir mais longe.',
      body: `![Pessoas adorando com as mãos levantadas](image:crowd-worship.jpg)

Quando sua página inicial estiver pronta, é hora de convidar pessoas para orar pelos muçulmanos que Deus colocou no seu coração.

::: goal people
**Defina um número.** Sua campanha conta quantas pessoas se inscrevem para orar. Ao convidar, diga quantas pessoas você quer alcançar: um número claro ajuda as pessoas a ver que fazem parte de algo maior.
:::

::: goal prayer_time
**Pense em horas de oração.** Sua campanha soma quanto tempo de oração as pessoas assumem por dia. Cada horário de oração conta: quatro pessoas orando 15 minutos cada uma somam uma hora de oração por dia.
:::

::: goal coverage
**De quantas pessoas você precisa?** São necessárias 96 pessoas orando 15 minutos por dia para cobrir as 24 horas. Algumas horas são difíceis de preencher, principalmente no meio da noite, quando a maioria dos seus intercessores mora no mesmo lugar; por isso, procure ter cerca de 200 pessoas. Busque também redes em outros fusos horários, como uma igreja do outro lado do mundo.
:::

Convidar seus próprios contatos é um ótimo começo, mas eles geralmente não bastam para preencher uma campanha. Peça a pastores, missionários e amigos que também convidem as redes deles.

## Quem está na sua lista?

::: goal people, prayer_time
- Pessoas que já oraram com você
- Sua igreja ou pequeno grupo
- Organizações missionárias, ministérios e redes de oração
- Amigos e parceiros em outros países
:::

::: goal coverage
- Pessoas que já oraram com você
- Sua igreja ou pequeno grupo
- Organizações missionárias, ministérios e redes de oração
- Amigos e parceiros em outros países, que podem orar enquanto é noite onde você está
:::

Ainda procurando ideias? A [Lista dos 100](${LIST_OF_100_URL}) do Zúme ajuda você a anotar todas as pessoas que Deus colocou ao seu redor.

**Conte uma história ao convidar.** Uma vez em que Deus respondeu a uma oração ajuda as pessoas a ver por que isso importa. Indique sua página inicial, peça que se inscrevam para orar 15 minutos por dia durante o Ramadã e que também convidem outras pessoas.

> "Cuidemos também de nos animar uns aos outros no amor e na prática de boas obras." (Hebreus 10:24)

[button: Abrir sua página inicial]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Não faça tudo por conta própria',
      preheader: 'Quatro pessoas que poderiam ajudar você a liderar sua campanha de Ramadã.',
      body: `![Mãos de pessoas diferentes juntas sobre uma mesa](image:hands-together.jpg)

Você não precisa liderar sua campanha de Ramadã por conta própria. Procure pessoas que possam ajudar:

- **Mobilizador na igreja:** quem na sua igreja pode mobilizar pessoas para orar?
- **Criador de conteúdo:** quem pode fazer fotos ou vídeos sobre as pessoas por quem você ora?
- **Ajudante de tecnologia:** quem pode ajudar os intercessores que tiverem dificuldades?
- **Ajudante de tradução:** quem pode ajudar com o conteúdo de oração em outro idioma?

Convide-os em [Team]({team_url}). Eles poderão ajudar com a página inicial, o conteúdo e o e-mail.

**Ore pelos seus intercessores todos os dias**, para que Deus aja no coração deles por meio desta campanha.

> "Arão e Hur sustentavam as mãos de Moisés, um, de um lado, e o outro, do outro; assim as mãos dele ficaram firmes até o pôr do sol." (Êxodo 17:12)

[button: Convidar sua equipe]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Quem mais poderia liderar uma campanha de Ramadã?',
      preheader: 'Compartilhe o Prayer.Tools com alguém que leva um povo muçulmano no coração.',
      body: `![Amigos juntos numa colina ao pôr do sol](image:friends-together.jpg)

Você conhece alguém que leva no coração um povo ou um lugar muçulmano? Essa pessoa também poderia liderar a própria campanha de oração no Ramadã.

Conte como tem sido liderar a sua e compartilhe o Prayer.Tools com ela hoje: [prayer.tools](https://prayer.tools)

> "E o que você ouviu de mim na presença de muitas testemunhas, isso mesmo transmita a homens fiéis, idôneos para instruir a outros." (2 Timóteo 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Falta uma semana',
      preheader: 'Veja quanto falta para a sua meta e como alcançá-la.',
      body: `![Mãos segurando um globo sob o sol da tarde](image:globe-in-hand.jpg)

O Ramadã começa em {starts_on}. Veja como aproveitar ao máximo a última semana.

::: goal people
**Veja quanto falta.** [Stats]({stats_url}) mostra quantas pessoas já se inscreveram, em comparação com a sua meta.

## Alcance sua meta

- Peça a cada pessoa inscrita que convide mais uma pessoa.
- Peça a um pequeno grupo ou a uma igreja que se inscrevam juntos.
- Compartilhe sua página inicial mais uma vez, dizendo quantas pessoas ainda faltam.
:::

::: goal prayer_time
**Veja quanto falta.** [Stats]({stats_url}) mostra quanto tempo de oração as pessoas assumiram por dia, em comparação com a sua meta.

## Alcance sua meta

- Peça a cada pessoa inscrita que convide mais uma pessoa. Cada novo horário de oração aumenta o total.
- Peça a um pequeno grupo ou a uma igreja que assumam juntos uma hora por dia.
- Compartilhe sua página inicial mais uma vez, dizendo quanta oração ainda falta.
:::

::: goal coverage
**Veja quais horas ainda estão abertas.** [Stats]({stats_url}) mostra quais horas do dia têm alguém orando e quais ainda estão vazias. O meio da noite costuma ser o mais difícil de preencher.

## Preencha as lacunas

- Peça a alguém no exterior que cubra suas horas da noite. Lá é dia.
- Peça a um pequeno grupo ou a uma igreja que assumam juntos um bloco de horas.
- Compartilhe sua página inicial mais uma vez, citando as horas que ainda estão abertas.
:::

**Prepare seus intercessores.** Envie a todos os inscritos um recado curto em [Email]({email_url}): agradeça, lembre quando começa e peça que convidem mais uma pessoa.

> "Sobre as suas muralhas, ó Jerusalém, pus guardas, que jamais se calarão, nem de dia nem de noite." (Isaías 62:6)

[button: Abrir Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Para a oração continuar depois do Ramadã',
      preheader: 'O que seus intercessores recebem quando o Ramadã termina, e o que vem depois.',
      body: `![Binóculos olhando para o mar ao entardecer](image:looking-ahead.jpg)

O Ramadã termina em uma semana. Pense com antecedência em como as pessoas que oram com você poderiam continuar orando quando ele acabar.

Quando uma campanha termina, todos que estão orando recebem um e-mail de agradecimento: quantas vezes oraram, sua mensagem e um botão. Depois, a página da campanha pede que compartilhem seus testemunhos do que Deus fez.

## Antes de o Ramadã terminar

- **Escreva sua mensagem de agradecimento.** Em [Campaigns]({campaigns_url}), abra a campanha e preencha o campo Thank-you message.
- **Escolha o que vem depois.** O botão pode convidá-los para sua próxima campanha ou levá-los à sua igreja, a um grupo ou a outra iniciativa de oração.
- **Planeje compartilhar os testemunhos** que as pessoas enviarem.

O Prayer.Tools existe para o discipulado por meio da oração. A oração transforma as pessoas e os lugares pelos quais oramos, e transforma a nós enquanto oramos.

> "E não nos cansemos de fazer o bem, porque no tempo certo faremos a colheita, se não desanimarmos." (Gálatas 6:9)

[button: Escrever sua mensagem de agradecimento]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Obrigado por liderar a oração neste Ramadã',
      preheader: 'Sua história, e o que pode vir depois.',
      body: `![A Grande Mesquita de Meca](image:mecca.jpg)

Obrigado por liderar a oração neste Ramadã com {site}. Só Deus sabe tudo o que essas orações fizeram.

**Adoraríamos ouvir sua história.** Responda a este e-mail e conte como foi.

## O que pode vir depois

- **Uma campanha curta em torno da Festa do Sacrifício (Eid al-Adha)**, cerca de dois meses depois do Ramadã.
- **Uma campanha contínua** em que seus intercessores mantêm seu momento de oração e você escreve motivos de oração para eles.
- **A campanha de outra pessoa no próximo Ramadã.** Compartilhe o Prayer.Tools com alguém que poderia liderar uma: [prayer.tools](https://prayer.tools)

> "Anunciem entre as nações a sua glória, entre todos os povos, as suas maravilhas." (Salmos 96:3)

[button: Criar uma nova campanha]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Boas-vindas, líder de oração',
      preheader: 'Obrigado por criar {campaign}. Veja como deixar tudo pronto.',
      body: `![Um homem adorando com as mãos levantadas](image:worship-hands.jpg)

Obrigado por criar {campaign}! Você se juntou a líderes do mundo todo que reúnem pessoas para orar por povos, lugares e eventos.

Como líder, você não apenas convida pessoas para orar: você ajuda outros a aprender a orar. Isso é discipulado, e está no coração do Prayer.Tools.

## Primeiros passos

1. **Sua página inicial.** É a página que você compartilha. Adicione sua visão e uma foto em [Landing page]({landing_url}).
2. **Seu conteúdo de oração.** São os motivos de oração que seus intercessores verão sempre que orarem. Escreva o seu ou use uma biblioteca em [Content]({content_url}).
3. **Sua equipe.** Convide pessoas para ajudar você em [Team]({team_url}).
4. **Inscreva-se você também para orar** na [página da sua campanha]({campaign_url}). Você receberá os mesmos e-mails que seus intercessores, e pode ver todos eles em [Email series]({email_series_url}).

Sua campanha também pode ser exibida em outros idiomas: ative-os em [Settings]({settings_url}), em Languages and time zone.

> "Por isso, peçam ao Senhor da seara que mande trabalhadores para a sua seara." (Mateus 9:38)

[button: Abrir seu site]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Convidar pessoas para orar',
      preheader: 'Seus próprios contatos são um começo. Veja como ir mais longe.',
      body: `![Pessoas adorando com as mãos levantadas](image:crowd-worship.jpg)

Quando sua página inicial estiver pronta, é hora de convidar pessoas para orar.

Convidar seus próprios contatos é um ótimo começo, mas eles geralmente não bastam para preencher uma campanha. Peça a pastores, missionários e amigos que também convidem as redes deles.

## Quem está na sua lista?

::: goal people, prayer_time
- Pessoas que já oraram com você
- Sua igreja ou pequeno grupo
- Organizações missionárias, ministérios e redes de oração
- Amigos e parceiros em outros países
:::

::: goal coverage
- Pessoas que já oraram com você
- Sua igreja ou pequeno grupo
- Organizações missionárias, ministérios e redes de oração
- Amigos e parceiros em outros países, que podem orar enquanto é noite onde você está
:::

Ainda procurando ideias? A [Lista dos 100](${LIST_OF_100_URL}) do Zúme ajuda você a anotar todas as pessoas que Deus colocou ao seu redor.

**Conte uma história ao convidar.** Uma vez em que Deus respondeu a uma oração ajuda as pessoas a ver por que isso importa. Indique sua página inicial, peça que se inscrevam em um horário de oração e que também convidem outras pessoas.

> "Cuidemos também de nos animar uns aos outros no amor e na prática de boas obras." (Hebreus 10:24)

[button: Abrir sua página inicial]({landing_url})`
    },
    'general-c.team': {
      subject: 'Não faça tudo por conta própria',
      preheader: 'Quatro pessoas que poderiam ajudar você a liderar sua campanha.',
      body: `![Mãos de pessoas diferentes juntas sobre uma mesa](image:hands-together.jpg)

Você não precisa liderar {campaign} por conta própria. Procure pessoas que possam ajudar:

- **Mobilizador na igreja:** quem na sua igreja pode mobilizar pessoas para orar?
- **Criador de conteúdo:** quem pode fazer fotos ou vídeos sobre as pessoas por quem você ora?
- **Ajudante de tecnologia:** quem pode ajudar os intercessores que tiverem dificuldades?
- **Ajudante de tradução:** quem pode ajudar com o conteúdo de oração em outro idioma?

Convide-os em [Team]({team_url}). Eles poderão ajudar com a página inicial, o conteúdo e o e-mail.

**Ore pelos seus intercessores todos os dias**, para que Deus aja no coração deles por meio desta campanha.

> "Arão e Hur sustentavam as mãos de Moisés, um, de um lado, e o outro, do outro; assim as mãos dele ficaram firmes até o pôr do sol." (Êxodo 17:12)

[button: Convidar sua equipe]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Para a oração continuar',
      preheader: 'O que seus intercessores recebem quando a campanha termina, e o que vem depois.',
      body: `![Binóculos olhando para o mar ao entardecer](image:looking-ahead.jpg)

Pense com antecedência em como as pessoas que oram com {campaign} poderiam continuar orando quando ela terminar.

Quando uma campanha termina, todos que estão orando recebem um e-mail de agradecimento: quantas vezes oraram, sua mensagem e um botão. Depois, a página da campanha pede que compartilhem seus testemunhos do que Deus fez.

## Antes de terminar

- **Escreva sua mensagem de agradecimento.** Em [Campaigns]({campaigns_url}), abra a campanha e preencha o campo Thank-you message.
- **Escolha o que vem depois.** O botão pode convidá-los para sua próxima campanha ou levá-los à sua igreja, a um grupo ou a outra iniciativa de oração.
- **Planeje compartilhar os testemunhos** que as pessoas enviarem.

O Prayer.Tools existe para o discipulado por meio da oração. A oração transforma as pessoas e os lugares pelos quais oramos, e transforma a nós enquanto oramos.

> "E não nos cansemos de fazer o bem, porque no tempo certo faremos a colheita, se não desanimarmos." (Gálatas 6:9)

[button: Escrever sua mensagem de agradecimento]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Quem mais poderia liderar uma campanha?',
      preheader: 'Compartilhe o Prayer.Tools com alguém que leva um povo ou um lugar no coração.',
      body: `![Amigos juntos numa colina ao pôr do sol](image:friends-together.jpg)

Obrigado por liderar a oração com {campaign}. Só Deus sabe tudo o que essas orações fizeram.

Você conhece alguém que leva no coração um povo, um lugar ou um evento? Essa pessoa também poderia liderar uma campanha de oração. Conte como tem sido liderar {campaign} e compartilhe o Prayer.Tools com ela hoje: [prayer.tools](https://prayer.tools)

**Adoraríamos ouvir sua história.** Responda a este e-mail e conte como foi.

> "E o que você ouviu de mim na presença de muitas testemunhas, isso mesmo transmita a homens fiéis, idôneos para instruir a outros." (2 Timóteo 2:2)`
    }
  }
}

export default pt
