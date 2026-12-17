// Text of the email series (email/series.ts): English here, other languages
// in series/<lang>.ts. A language
// without an email falls back to English for that whole email, so one email
// never mixes languages. Bodies use the small markup `seriesBody` renders,
// with `::: goal <goals>` … `:::` around blocks for some campaign goals only;
// `{name}`-style fill-ins are listed in `SeriesVars`.
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './series/links'
import es from './series/es'
import fr from './series/fr'
import pt from './series/pt'
import de from './series/de'
import it from './series/it'
import nl from './series/nl'
import ro from './series/ro'
import ru from './series/ru'
import uk from './series/uk'
import tr from './series/tr'
import ar from './series/ar'
import ur from './series/ur'
import hi from './series/hi'
import ne from './series/ne'
import ta from './series/ta'
import te from './series/te'
import kn from './series/kn'
import id from './series/id'
import wo from './series/wo'
import zhHans from './series/zh-hans'
import zhHant from './series/zh-hant'
import ko from './series/ko'
import vi from './series/vi'
import az from './series/az'
import th from './series/th'

export interface SeriesEmailText {
  subject: string
  preheader: string
  body: string
}

export interface SeriesCommonText {
  greeting: string
  greeting_none: string
  // Footer reason on champion emails, which come from Prayer.Tools rather than a site.
  champion_reason: string
  // The closing line when the site has no email signature: the site's name, or Prayer.Tools.
  sign_off: string
}

export interface SeriesLanguage {
  common: SeriesCommonText
  emails: Record<string, SeriesEmailText>
}


const en: SeriesLanguage = {
  common: {
    greeting: 'Hi {name},',
    greeting_none: 'Hi,',
    champion_reason: 'You are receiving this because you started a prayer campaign on Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Why we pray during Ramadan',
      preheader: 'A month when many Muslims seek God more than at any other time.',
      body: `![A man worshipping with raised hands](image:worship-hands.jpg)

Thank you for signing up to pray with {site} this Ramadan. We'll send you a few short emails to help you get ready to pray.

## Why pray for Muslims during Ramadan?

Ramadan is one of the five pillars of Islam. For about 30 days, Muslims fast from dawn until sunset. It's a time when many seek God in ways they don't during the rest of the year, which makes it a great time to ask God to reveal Himself and His truth to them.

> "You will seek Me and find Me when you search for Me with all your heart." (Jeremiah 29:13)

Praying changes you too: as you pray for Muslims, God grows your love for them and draws you closer to Him.

## How your prayer times work

- Before each prayer time you'll get a reminder with a link to that day's prayer points.
- Spend your prayer time in God's presence, and use the prayer points to guide your prayers.
- Consider inviting others to pray with you.

Need to change your prayer times or reminders?

[button: Manage my prayer times]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'What to expect when it\'s time to pray',
      preheader: 'Daily prayer points, a timer to guide you, and a few tips.',
      body: `![Binoculars looking out over the water at dusk](image:looking-ahead.jpg)

Whether you've prayed for years or this is new to you, here's what your Ramadan prayer times will look like.

## Each prayer time

- **A reminder** comes before each prayer time, with a link to that day's prayer points.
- **Every day has its own prayer points**, based on Scripture and focused on the people you're praying for.
- **A timer** on the prayer page counts down your prayer time and chimes when it's done. Fifteen minutes a day adds up to about 7½ hours over Ramadan.

Find a quiet place you can come back to, silence your phone and bring your Bible. Don't rush: if you pray longer than 15 minutes, great!

**Write down what God does.** As you pray, you may see an answered prayer, feel His peace, receive a word or picture from Him, or find a new love for the people you're praying for. Write it down and consider sharing with someone else what God has done.

> "But when you pray, go into your inner room, shut your door, and pray to your Father, who is unseen. And your Father, who sees what is done in secret, will reward you." (Matthew 6:6)

[button: Open my prayer page]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Who could pray with you?',
      preheader: 'Every person who joins adds to the prayers rising before God.',
      body: `![Friends standing together on a hillside at sunset](image:friends-together.jpg)

Thank you for praying with {site} this Ramadan. Would you invite someone to pray with you?

In Revelation, the prayers of God's people rise before His throne like incense. Every person you invite adds to that offering.

> "Each one had a harp, and they were holding golden bowls full of incense, which are the prayers of the saints." (Revelation 5:8)

**Ask the Lord who you could invite.** See if He brings anyone to mind:

- friends and family
- your church or small group
- people you work or study with

Still looking for ideas? Zúme's [List of 100](${LIST_OF_100_URL}) helps you write down the people God has placed around you.

Tell them why you signed up, and send them the link to sign up too. Inviting someone to pray is part of being a disciple who makes disciples.

[button: Invite someone to pray]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Ramadan starts in two days',
      preheader: 'A few things to do before your first prayer time.',
      body: `![A hand writing in a journal](image:journal.jpg)

Ramadan starts on {starts_on}. A few things to do before your first prayer time:

- **Check your prayer times**, and add them to your calendar.
- **Choose your place:** somewhere quiet you can come back to each time.
- **Ask God** to prepare your heart, and the hearts of the people you're praying for.

> "Devote yourselves to prayer, being watchful and thankful." (Colossians 4:2)

[button: Manage my prayer times]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Praying together',
      preheader: 'You signed up to pray on your own. Here\'s why to pray with others too.',
      body: `![Hands of different people resting together on a table](image:hands-together.jpg)

You probably signed up to pray on your own. Have you thought about praying with someone else this Ramadan too?

Praying together helps you keep going, and it shows others how to pray. That's how disciples make disciples: not only by praying, but by helping others pray.

## Three ways to start

- **Over a meal or coffee:** pray through the day's prayer points with a friend, a coworker or your family.
- **With your small group or church:** share the prayer points and pray for the people your campaign is praying for.
- **Online:** invite others to a short video call to pray together, once or every week of Ramadan.

> "For where two or three gather together in My name, there am I with them." (Matthew 18:20)

[button: Open my prayer page]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Prayer doesn\'t stop when Ramadan does',
      preheader: 'Ways to keep praying, and to keep growing in prayer.',
      body: `![A hand writing in a journal](image:journal.jpg)

Thank you for praying through Ramadan with {site}. God has heard every one of your prayers.

Prayer for the nations doesn't have to stop here:

- **Keep your prayer time.** The habit you've built is a gift. Keep the same time each day and pray for the same people.
- **Join another campaign.** Prayer campaigns run all year, for people groups, places and events.
- **Keep growing in prayer.** The Prayer Cycle guides you through 12 ways the Bible teaches us to pray, five minutes each. Use it on your own, and share it with someone you're helping to follow Jesus.

> "Pray without ceasing." (1 Thessalonians 5:17)

[button: Try the Prayer Cycle](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Your prayers matter',
      preheader: 'What happens when you pray, and how your prayer times work.',
      body: `![People worshipping with raised hands](image:crowd-worship.jpg)

Thank you for signing up to pray with {campaign}. We'll send you a few short emails to help you get ready to pray.

When you pray, God works in the people and places you pray for. He works in you too: praying for others grows your love for them and draws you closer to Him.

> "First of all, then, I urge that petitions, prayers, intercessions, and thanksgiving be offered for everyone." (1 Timothy 2:1)

## How your prayer times work

- Before each prayer time you'll get a reminder with a link to that time's prayer points.
- Spend your prayer time in God's presence, and use the prayer points to guide your prayers.
- Consider inviting others to pray with you.

Need to change your prayer times or reminders?

[button: Manage my prayer times]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Making the most of your prayer time',
      preheader: 'A few things that help, and why to write down what God does.',
      body: `![Binoculars looking out over the water at dusk](image:looking-ahead.jpg)

Whether you've prayed for years or this is new to you, a few things help.

## Keys to a good prayer time

- Find a quiet place you can come back to each time.
- Silence your phone's notifications.
- Bring your Bible, and read the verses in the prayer points slowly.
- Don't rush. If you pray longer than planned, great!

**Write down what God does.** As you pray, you may see an answered prayer, feel His peace, receive a word or picture from Him, or find a new love for the people you're praying for. Write it down and consider sharing with someone else what God has done.

> "But when you pray, go into your inner room, shut your door, and pray to your Father, who is unseen. And your Father, who sees what is done in secret, will reward you." (Matthew 6:6)

[button: Open my prayer page]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Who could pray with you?',
      preheader: 'Every person who joins adds to the prayers rising before God.',
      body: `![Friends standing together on a hillside at sunset](image:friends-together.jpg)

Thank you for praying with {campaign}. Would you invite someone to pray with you?

In Revelation, the prayers of God's people rise before His throne like incense. Every person you invite adds to that offering.

> "Each one had a harp, and they were holding golden bowls full of incense, which are the prayers of the saints." (Revelation 5:8)

**Ask the Lord who you could invite.** See if He brings anyone to mind:

- friends and family
- your church or small group
- people you work or study with

If no names come to mind, Zúme's [List of 100](${LIST_OF_100_URL}) helps you write down the people God has placed around you.

Tell them why you signed up, and send them the link to sign up too. Inviting someone to pray is part of being a disciple who makes disciples.

[button: Invite someone to pray]({share_url})`
    },
    'general-i.together': {
      subject: 'Praying together',
      preheader: 'You signed up to pray on your own. Here\'s why to pray with others too.',
      body: `![Hands of different people resting together on a table](image:hands-together.jpg)

You probably signed up to pray on your own. Have you thought about praying with someone else too?

Praying together helps you keep going, and it shows others how to pray. That's how disciples make disciples: not only by praying, but by helping others pray.

## Three ways to start

- **Over a meal or coffee:** pray through the prayer points with a friend, a coworker or your family.
- **With your small group or church:** share the prayer points and pray for the people your campaign is praying for.
- **Online:** invite others to a short video call to pray together, once or every week.

> "For where two or three gather together in My name, there am I with them." (Matthew 18:20)

[button: Open my prayer page]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Growing in prayer',
      preheader: 'A way to keep growing in prayer.',
      body: `![A hand writing in a journal](image:journal.jpg)

Thank you for praying with {campaign}. God has heard every one of your prayers.

Here's a way to keep growing in prayer: **the Prayer Cycle** guides you through 12 ways the Bible teaches us to pray, five minutes each. At the end, you'll have prayed for an hour. Use it on your own, and share it with someone you're helping to follow Jesus.

> "Lord, teach us to pray, just as John taught his disciples." (Luke 11:1)

[button: Try the Prayer Cycle](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Welcome, prayer champion',
      preheader: 'Thank you for starting a Ramadan campaign. Here\'s how to get it ready.',
      body: `![A man worshipping with raised hands](image:worship-hands.jpg)

::: goal people
Thank you for starting a Ramadan campaign on {site}! You've joined champions around the world who gather people to pray for Muslims during Ramadan.
:::

::: goal prayer_time
Thank you for starting a Ramadan campaign on {site}! You've joined champions around the world who gather hours of prayer every day for Muslims during Ramadan.
:::

::: goal coverage
Thank you for starting a Ramadan campaign on {site}! You've joined champions around the world who gather people to pray 24/7 for Muslims during Ramadan.
:::

As a champion, you don't just invite people to pray: you help others learn to pray. That's discipleship, and it's at the heart of Prayer.Tools.

## Getting started

1. **Your landing page.** This is the page you share. Add your vision and a photo in [Landing page]({landing_url}).
2. **Your prayer content.** These are the prayer points your intercessors will see each time they pray. Prayer.Tools provides 30 days of them for Ramadan. If you don't see this year's content yet, it is still being prepared. You can also add your own in [Content]({content_url}).
3. **Your team.** Invite people to help you in [Team]({team_url}).
4. **Sign up to pray yourself** on your [campaign's page]({campaign_url}). You'll get the same emails your intercessors get, and you can see all of them under [Email series]({email_series_url}).

Your campaign can also be shown in other languages: turn them on in [Settings]({settings_url}), under Languages and time zone.

> "Ask the Lord of the harvest, therefore, to send out workers into His harvest." (Matthew 9:38)

[button: Open your site]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Inviting people to pray',
      preheader: 'Your own contacts are a start. Here\'s how to reach further.',
      body: `![People worshipping with raised hands](image:crowd-worship.jpg)

Once your landing page is ready, it's time to invite people to pray for the Muslim people God has put on your heart.

::: goal people
**Name your number.** Your campaign counts how many people sign up to pray. Tell people how many you're aiming for when you invite them: a clear number helps them see they're part of something bigger.
:::

::: goal prayer_time
**Think in hours of prayer.** Your campaign adds up how much prayer people commit to each day. Every prayer time counts: four people praying 15 minutes each make an hour of prayer a day.
:::

::: goal coverage
**How many people do you need?** It takes 96 people praying 15 minutes a day to cover all 24 hours. Some hours are hard to fill, especially the middle of the night when most of your intercessors live in one place, so aim for about 200 people. Look for networks in other time zones too, such as a church on the other side of the world.
:::

Inviting your own contacts is a great start, but they usually aren't enough to fill a campaign. Ask pastors, missionaries and friends to invite their networks too.

## Who's on your list?

::: goal people, prayer_time
- People who prayed with you before
- Your church or small group
- Mission organizations, ministries and prayer networks
- Friends and partners in other countries
:::

::: goal coverage
- People who prayed with you before
- Your church or small group
- Mission organizations, ministries and prayer networks
- Friends and partners in other countries, who can pray while it's night where you are
:::

Still looking for ideas? Zúme's [List of 100](${LIST_OF_100_URL}) helps you write down everyone God has placed around you.

**Tell a story when you invite.** A time God answered prayer before helps people see why this matters. Point them to your landing page, ask them to sign up to pray 15 minutes a day during Ramadan, and ask them to invite others too.

> "And let us consider how to spur one another on to love and good deeds." (Hebrews 10:24)

[button: Open your landing page]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Don\'t do it alone',
      preheader: 'Four people who could help you lead your Ramadan campaign.',
      body: `![Hands of different people resting together on a table](image:hands-together.jpg)

You don't have to lead your Ramadan campaign on your own. Look for people who could help:

- **Church mobilizer:** who in your church can rally people to pray?
- **Content creator:** who can make photos or videos about the people you're praying for?
- **Tech helper:** who can help intercessors who get stuck?
- **Translation helper:** who can help with prayer content in another language?

Invite them in [Team]({team_url}). They'll be able to help with the landing page, content and email.

**Pray for your intercessors every day**, that God would work in their hearts through this campaign.

> "Aaron and Hur held his hands up, one on each side, so that his hands remained steady until the sun went down." (Exodus 17:12)

[button: Invite your team]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Who else could champion a Ramadan campaign?',
      preheader: 'Share Prayer.Tools with someone who carries a Muslim people on their heart.',
      body: `![Friends standing together on a hillside at sunset](image:friends-together.jpg)

Do you know someone with a Muslim people or place on their heart? They could lead their own Ramadan prayer campaign too.

Tell them what leading yours has been like, and share Prayer.Tools with them today: [prayer.tools](https://prayer.tools)

> "And the things that you have heard me say among many witnesses, entrust these to faithful men who will be qualified to teach others as well." (2 Timothy 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'One week to go',
      preheader: 'See how close you are to your goal, and how to reach it.',
      body: `![Hands holding a globe in the evening sun](image:globe-in-hand.jpg)

Ramadan starts on {starts_on}. Here's how to make the most of the last week.

::: goal people
**See how close you are.** [Stats]({stats_url}) shows how many people have signed up so far, against your goal.

## Reach your goal

- Ask everyone who signed up to invite one more person.
- Ask a small group or church to sign up together.
- Share your landing page one more time, saying how many more people you need.
:::

::: goal prayer_time
**See how close you are.** [Stats]({stats_url}) shows how much prayer people have committed to each day, against your goal.

## Reach your goal

- Ask everyone who signed up to invite one more person. Each new prayer time adds to the total.
- Ask a small group or church to take an hour a day together.
- Share your landing page one more time, saying how much prayer is still needed.
:::

::: goal coverage
**See which hours are still open.** [Stats]({stats_url}) shows which hours of the day have someone praying, and which are still empty. The middle of the night is usually the hardest to fill.

## Fill the gaps

- Ask someone abroad to cover your night hours. It's daytime where they are.
- Ask a small group or church to take one block of hours together.
- Share your landing page one more time, naming the hours that are still open.
:::

**Get your intercessors ready.** Send everyone who signed up a short note from [Email]({email_url}): thank them, remind them when it starts, and ask them to invite one more person.

> "On your walls, O Jerusalem, I have posted watchmen; they will never be silent day or night." (Isaiah 62:6)

[button: Open Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Keeping prayer going after Ramadan',
      preheader: 'What your intercessors get when Ramadan ends, and what comes next.',
      body: `![Binoculars looking out over the water at dusk](image:looking-ahead.jpg)

Ramadan ends in a week. Think ahead about how the people praying with you could keep praying once it's over.

When a campaign ends, everyone praying gets a thank-you email: how many times they prayed, your message, and one button. The campaign's page then asks them to share their stories of what God did.

## Before Ramadan ends

- **Write your thank-you message.** In [Campaigns]({campaigns_url}), open the campaign and fill in its Thank-you message.
- **Choose what comes next.** The button can invite them to your next campaign, or point them to your church, a group or another prayer effort.
- **Plan to share the stories** people send in.

Prayer.Tools exists for discipleship through prayer. Prayer changes the people and places we pray for, and it changes us as we pray.

> "Let us not grow weary in well-doing, for in due time we will reap a harvest if we do not give up." (Galatians 6:9)

[button: Write your thank-you message]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Thank you for championing prayer this Ramadan',
      preheader: 'Your story, and what could come next.',
      body: `![The Grand Mosque in Mecca](image:mecca.jpg)

Thank you for championing prayer this Ramadan with {site}. Only God knows everything those prayers have done.

**We'd love to hear your story.** Reply to this email and tell us how it went.

## What could come next

- **A short campaign around Eid al-Adha**, about two months after Ramadan.
- **An ongoing campaign** where your intercessors keep their prayer time and you write prayer points for them.
- **Someone else's campaign next Ramadan.** Share Prayer.Tools with someone who could lead one: [prayer.tools](https://prayer.tools)

> "Declare His glory among the nations, His wonderful deeds among all peoples." (Psalm 96:3)

[button: Start a new campaign]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Welcome, prayer champion',
      preheader: 'Thank you for starting {campaign}. Here\'s how to get it ready.',
      body: `![A man worshipping with raised hands](image:worship-hands.jpg)

Thank you for starting {campaign}! You've joined champions around the world who gather people to pray for people groups, places and events.

As a champion, you don't just invite people to pray: you help others learn to pray. That's discipleship, and it's at the heart of Prayer.Tools.

## Getting started

1. **Your landing page.** This is the page you share. Add your vision and a photo in [Landing page]({landing_url}).
2. **Your prayer content.** These are the prayer points your intercessors will see each time they pray. Write your own or use a library in [Content]({content_url}).
3. **Your team.** Invite people to help you in [Team]({team_url}).
4. **Sign up to pray yourself** on your [campaign's page]({campaign_url}). You'll get the same emails your intercessors get, and you can see all of them under [Email series]({email_series_url}).

Your campaign can also be shown in other languages: turn them on in [Settings]({settings_url}), under Languages and time zone.

> "Ask the Lord of the harvest, therefore, to send out workers into His harvest." (Matthew 9:38)

[button: Open your site]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Inviting people to pray',
      preheader: 'Your own contacts are a start. Here\'s how to reach further.',
      body: `![People worshipping with raised hands](image:crowd-worship.jpg)

Once your landing page is ready, it's time to invite people to pray.

Inviting your own contacts is a great start, but they usually aren't enough to fill a campaign. Ask pastors, missionaries and friends to invite their networks too.

## Who's on your list?

::: goal people, prayer_time
- People who prayed with you before
- Your church or small group
- Mission organizations, ministries and prayer networks
- Friends and partners in other countries
:::

::: goal coverage
- People who prayed with you before
- Your church or small group
- Mission organizations, ministries and prayer networks
- Friends and partners in other countries, who can pray while it's night where you are
:::

Still looking for ideas? Zúme's [List of 100](${LIST_OF_100_URL}) helps you write down everyone God has placed around you.

**Tell a story when you invite.** A time God answered prayer before helps people see why this matters. Point them to your landing page, ask them to sign up for a prayer time, and ask them to invite others too.

> "And let us consider how to spur one another on to love and good deeds." (Hebrews 10:24)

[button: Open your landing page]({landing_url})`
    },
    'general-c.team': {
      subject: 'Don\'t do it alone',
      preheader: 'Four people who could help you lead your campaign.',
      body: `![Hands of different people resting together on a table](image:hands-together.jpg)

You don't have to lead {campaign} on your own. Look for people who could help:

- **Church mobilizer:** who in your church can rally people to pray?
- **Content creator:** who can make photos or videos about the people you're praying for?
- **Tech helper:** who can help intercessors who get stuck?
- **Translation helper:** who can help with prayer content in another language?

Invite them in [Team]({team_url}). They'll be able to help with the landing page, content and email.

**Pray for your intercessors every day**, that God would work in their hearts through this campaign.

> "Aaron and Hur held his hands up, one on each side, so that his hands remained steady until the sun went down." (Exodus 17:12)

[button: Invite your team]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Keeping prayer going',
      preheader: 'What your intercessors get when the campaign ends, and what comes next.',
      body: `![Binoculars looking out over the water at dusk](image:looking-ahead.jpg)

Think ahead about how the people praying with {campaign} could keep praying once it ends.

When a campaign ends, everyone praying gets a thank-you email: how many times they prayed, your message, and one button. The campaign's page then asks them to share their stories of what God did.

## Before it ends

- **Write your thank-you message.** In [Campaigns]({campaigns_url}), open the campaign and fill in its Thank-you message.
- **Choose what comes next.** The button can invite them to your next campaign, or point them to your church, a group or another prayer effort.
- **Plan to share the stories** people send in.

Prayer.Tools exists for discipleship through prayer. Prayer changes the people and places we pray for, and it changes us as we pray.

> "Let us not grow weary in well-doing, for in due time we will reap a harvest if we do not give up." (Galatians 6:9)

[button: Write your thank-you message]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Who else could lead a campaign?',
      preheader: 'Share Prayer.Tools with someone who carries a people or place on their heart.',
      body: `![Friends standing together on a hillside at sunset](image:friends-together.jpg)

Thank you for championing prayer with {campaign}. Only God knows everything those prayers have done.

Do you know someone with a people, place or event on their heart? They could lead a prayer campaign too. Tell them what leading {campaign} has been like, and share Prayer.Tools with them today: [prayer.tools](https://prayer.tools)

**We'd love to hear your story.** Reply to this email and tell us how it went.

> "And the things that you have heard me say among many witnesses, entrust these to faithful men who will be qualified to teach others as well." (2 Timothy 2:2)`
    }
  }
}

export const SERIES_STRINGS: Record<string, SeriesLanguage> = { en, es, fr, pt, de, it, nl, ro, ru, uk, tr, ar, ur, hi, ne, ta, te, kn, id, wo, 'zh-hans': zhHans, 'zh-hant': zhHant, ko, vi, az, th }

export function seriesText(lang: string, emailId: string): (SeriesEmailText & { lang: string }) | null {
  const own = SERIES_STRINGS[lang]?.emails[emailId]
  if (own) return { ...own, lang }
  const fallback = en.emails[emailId]
  return fallback ? { ...fallback, lang: 'en' } : null
}

export function seriesCommon(lang: string): SeriesCommonText {
  return SERIES_STRINGS[lang]?.common ?? en.common
}
