// Text of the email series (email/series.ts), per language. A language
// without an email falls back to English for that whole email, so one email
// never mixes languages. Bodies use the small markup `seriesBody` renders;
// `{name}`-style fill-ins are listed in `SeriesVars`.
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
  // `{content_status}` in a Ramadan champion email: the prayer content's languages now, or none yet.
  content_ready: string
  content_coming: string
  // The closing line when the site has no email signature: the site's name, or Prayer.Tools.
  sign_off: string
}

interface SeriesLanguage {
  common: SeriesCommonText
  emails: Record<string, SeriesEmailText>
}

const PRAYER_CYCLE_URL = 'https://zume.training/how-to-spend-an-hour-in-prayer/'
const LIST_OF_100_URL = 'https://zume.training/relational-stewardship-list-of-100'

const together = (during: string) => `![Hands of different people resting together on a table](image:hands-together.jpg)

Praying with others can feel awkward at first, but praying together:

- reminds us that prayer is a conversation with the Lord
- unites us in purpose and vision
- deepens relationships
- shows the next generation how to pray
- makes us bolder in making Jesus known

> "For where two or three are gathered together in my name, there am I in the midst of them." (Matthew 18:20)

## Ideas to try${during}

- **With coworkers:** meet for coffee before work, pray over lunch, or prayer-walk around your workplace on a break.
- **With your small group:** share the prayer points and pray together for the people your campaign is praying for.
- **With children:** cook a meal from the region you're praying for and pray over it, pray in the car on the way to school, or start a new bedtime prayer routine.
- **Online:** invite others to a daily, weekly or one-time online prayer time.

You don't have to pray with others every time. It's a way to add variety to your prayer times, and to share the experience.

> "The Lord is near to all who call on him, to all who call on him in truth." (Psalm 145:18)`

const invite = `![Friends standing together on a hillside at sunset](image:friends-together.jpg)

Signing up to pray with {campaign} shows us your heart for the nations. Would you take it one step further?

You have friends, family and a church who trust you. Imagine doubling the prayer you bring, just by inviting one more person to pray with you.

**Stop for a moment and ask the Lord who you could invite.** See if He brings anyone to mind from:

- friends and family
- your church or small group
- people you work with
- your social media

Keep it simple: tell them why you signed up, and send them the link to sign up too.

[button: Invite someone to pray]({share_url})

Taking a step like this is part of being a disciple who makes disciples. You can do it!`

const keys = (longer: string) => `## Keys to a good prayer time

- Set your own reminder just before your prayer time.
- Find a quiet place you can use each time.
- Silence your phone's notifications.
- Bring your Bible.
- Write down any thoughts or impressions God gives you.
- Don't rush. If you pray longer than ${longer}, great!`

const mobilizeList = `## Who's on your list?

- People who prayed with you before
- Your small group, or several groups
- 100 people you know, invited by email or social media
- Your church: ask them to announce it and share it online
- Mission organizations and ministries
- Local, city or national prayer networks
- Missionaries and partners abroad
- Groups who care about the people you're praying for`

const team = `![Hands of different people resting together on a table](image:hands-together.jpg)

## Don't do it alone

Look for people who could help:

- **Church mobilizer:** who in your church can rally people to pray?
- **Content creator:** who can make photos or videos about the people you're praying for?
- **Tech helper:** who can help intercessors who get stuck?
- **Translation helper:** who can help with prayer content in another language?`

const anticipate = (after: string) => `![People worshipping with raised hands](image:crowd-worship.jpg)

We want to encourage you in your role as a prayer champion, and let you know we're praying for you. We believe God is about to do something great in response to your faithfulness.

## Preparing your team

- **Share a story** from a past time of prayer to build anticipation.
- **Pray daily for your intercessors**, that God would work in their hearts through this campaign.
- **Think ahead** about how you could keep prayer going for these people, or in your church, ${after}.

## Capturing God's work for His glory

As you pray, you'll see God's faithfulness: an answered prayer, peace during your prayer times, a picture or word from Him, or a sense of His presence.

![A hand writing in a journal](image:journal.jpg)

Whatever it is, write it down, and "tell everyone about the amazing things he does." Ways to tell:

- Keep a journal.
- Post a story or a short video on social media.
- Ask your intercessors to share their stories on your site.

[button: Your site's story page]({story_url})

May we keep praying and trusting Him for disciple-making movements among the nations.`

const languages = (content: string) => `![Hands holding a globe in the evening sun](image:globe-in-hand.jpg)

People pray best in the language they know best, and your campaign can be shown in many.

## What's translated for you

${content}
- **Pages and emails.** The buttons, signup form, prayer reminders and emails on your site are already translated into {ui_languages} languages.

## What you translate

- **Your own words.** The text you wrote for your landing page isn't translated for you. In [Landing page]({landing_url}), switch to the language and write it there.
- **Your own prayer content.** Content you wrote or edited stays as you wrote it. Translate it day by day on the [Content]({content_url}) page.

## To add a language

1. Turn it on in [Settings]({settings_url}), under Languages and time zone.
2. Translate your own words into it.
3. Share your landing page with people who speak it.

**Need a language we don't have yet?** Reply to this email and tell us which one.`

const multiply = (campaignFor: string) => `![Friends standing together on a hillside at sunset](image:friends-together.jpg)

As you invite people to pray, we pray this ignites a passion for praying for the least reached in our world.

**You know people.** Could you recruit one or two more prayer champions to lead their own campaign ${campaignFor}?

If you have names in mind, be bold and reach out with:

- a few words about what being a champion has been like for you
- a challenge to champion prayer for a people or place close to their heart
- the link to start a campaign

[button: Start a campaign](https://prayer.tools)`

const en: SeriesLanguage = {
  common: {
    greeting: 'Hi {name},',
    greeting_none: 'Hi,',
    champion_reason: 'You are receiving this because you started a prayer campaign on Prayer.Tools.',
    content_ready: 'This year\'s prayer content is ready in {languages}. More languages appear in your campaign automatically as their translations are finished, unless you have edited the content.',
    content_coming: 'This year\'s prayer content is still being prepared. It appears in your campaign automatically, one language at a time as each is finished, unless you have replaced it with your own.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Why we pray during Ramadan',
      preheader: 'A month when many Muslims seek God more than at any other time.',
      body: `![A man worshipping with raised hands](image:worship-hands.jpg)

Thank you for signing up to pray with {campaign}. Over the next few weeks we'll send you a few short emails to help you get ready for your prayer times.

## Why pray for Muslims during Ramadan?

Ramadan is one of the five pillars of Islam. For about 30 days, Muslims fast from dawn until sunset, going without food and drink. It's a time when many seek God in ways they don't during the rest of the year.

That makes it a great time for the Church to ask God to reveal Himself and His truth to them.

## Extraordinary prayer

We believe extraordinary prayer is one of the keys to fulfilling the Great Commission in our generation: prayer that is strategic, united and abundant, and that turns our eyes to people who have not yet heard the Good News.

God can take something very small and multiply it in ways we can't imagine. Your prayer times are part of that. You may also be the spark that gets your whole church praying for the nations.

We can't wait to see what God will do through your faithfulness.`
    },
    'ramadan-i.expect': {
      subject: 'What to expect when it\'s time to pray',
      preheader: 'Reminders, daily prayer points and a timer to guide you.',
      body: `![Binoculars looking out over the water at dusk](image:looking-ahead.jpg)

Whether you've prayed for years or this is new to you, you may be wondering how your prayer times will work.

## You'll get a reminder

Before each of your prayer times, we'll send you a reminder with a link to that day's prayer points. You can also add your times to your calendar.

## Every day has its own prayer points

Each day of Ramadan has its own prayer points, based on Scripture and focused on the people you're praying for, so you can pray with purpose.

## 15 minutes, a few minutes at a time

The prayer page has a timer that moves you from one topic to the next, a few minutes each. If you pray 15 minutes every day, that's 7.5 hours of prayer over the 30 days.

${keys('15 minutes')}

**Want to go deeper?** The Prayer Cycle guides you through 12 ways the Bible teaches us to pray, 5 minutes each. At the end, you'll have prayed for an hour.

[button: Try the Prayer Cycle](${PRAYER_CYCLE_URL})

Ramadan's start date and length depend on the moon, so the dates can shift by a day. Your reminders follow the campaign's dates.`
    },
    'ramadan-i.invite': {
      subject: 'Imagine doubling the prayer',
      preheader: 'One more person praying with you doubles what you bring.',
      body: invite
    },
    'ramadan-i.ready': {
      subject: 'Ramadan starts in two days',
      preheader: 'A few things to do before your first prayer time.',
      body: `![A hand writing in a journal](image:journal.jpg)

Ramadan starts on {starts_on}. Here are a few things to do before your first prayer time:

- **Check your prayer times** and add them to your calendar.
- **Choose your place.** Somewhere quiet you can come back to each time.
- **Ask God** to prepare your heart, and the hearts of the people you're praying for.

[button: See my prayer times]({pray_url})

Thank you for standing in the gap. We're praying for you as you pray.`
    },
    'ramadan-i.together': {
      subject: 'Praying together',
      preheader: 'Ideas for praying with coworkers, friends, family and children.',
      body: together(' during Ramadan')
    },
    'ramadan-i.beyond': {
      subject: 'Prayer doesn\'t stop when Ramadan does',
      preheader: 'Small ways to keep praying for the nations.',
      body: `Thank you for praying through Ramadan with {campaign}. Only God knows everything your prayers have done, and we believe He has heard every one.

Prayer for the nations doesn't have to stop here. A few ways to keep going:

- **Keep your prayer time.** The habit you've built is a gift. Keep the same time each day and pray for the same people.
- **Join another campaign.** Prayer campaigns run all year, for people groups, places and events.`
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

> "Lord, teach us to pray." (Luke 11:1)

[button: Try the Prayer Cycle](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Welcome, prayer champion',
      preheader: 'Thank you for starting {campaign}. Here\'s how to get it ready.',
      body: `![A man worshipping with raised hands](image:worship-hands.jpg)

Thank you for starting {campaign}! You've joined prayer champions around the world who are mobilizing 24/7 prayer for Muslims during Ramadan.

## The big vision

Through this campaign you join Almighty God in breaking down spiritual barriers, changing hearts and spreading the Good News of Jesus. Your prayers, and the prayers of everyone you invite, can change lives.

It doesn't stop with the people you pray for. As a champion, you have a great opportunity to teach other Christians how to pray for the lost.

Over the coming weeks we'll email you ideas and resources to get your campaign ready for Ramadan.

## Getting started

1. **Your landing page.** This is the page you'll share. Add your vision and a photo in [Landing page]({landing_url}).
2. **Your prayer content.** Prayer.Tools provides 30 days of prayer points for Ramadan. {content_status} You can also add your own in [Content]({content_url}).
3. **Your languages.** Turn on the languages your intercessors speak in [Settings]({settings_url}), under Languages and time zone.
4. **Your team.** Invite people to help you run the campaign in [Team]({team_url}).

![Binoculars looking out over the water at dusk](image:looking-ahead.jpg)

## Coming to your inbox

- Mobilizing intercessors
- Multiplying the vision
- Reaching more languages
- Filling the empty hours
- Anticipating the movement of God`
    },
    'ramadan-c.mobilize': {
      subject: 'Mobilizing intercessors like a champ',
      preheader: 'Who\'s on your list? Three steps to rally prayer.',
      body: `![People worshipping with raised hands](image:crowd-worship.jpg)

Once your landing page is ready, you can start inviting people to pray for the Muslim people God has put on your heart.

Pray4Tunisia has used this tool for 24/7 prayer for years, and found that emailing prayer partners isn't enough to cover every hour. They reached out to pastors, missionaries and friends to grow their network.

**How many people do you need?** It takes 96 people praying 15 minutes a day to cover all 24 hours. Most campaigns aim for about 200. Each person picks their own time, and we send them reminders. Your job is to invite people and encourage them to pray.

${mobilizeList}

## Three simple steps to rally prayer

1. **Point** people to your landing page.
2. Challenge them to **sign up** to pray 15 minutes a day for 30 days.
3. Ask them to **invite** others too.

**A tip:** one champion's friend served in a prison ministry, and the men he disciples signed up for several middle-of-the-night times. Another partnered with a missionary abroad: 2am where you live can be 8am somewhere else.

${team}

You can add them to your campaign in [Team]({team_url}).`
    },
    'ramadan-c.multiply': {
      subject: 'Who else could champion a campaign?',
      preheader: 'One or two more champions could double the prayer.',
      body: multiply('for another Muslim country or people group this Ramadan')
    },
    'ramadan-c.languages': {
      subject: 'Reach more people in their own language',
      preheader: 'What\'s translated for you, and what you translate.',
      body: languages('- **Ramadan prayer content.** {content_status}')
    },
    'ramadan-c.gaps': {
      subject: 'One week to go: filling the empty hours',
      preheader: 'See which hours still need someone, and how to fill them.',
      body: `Ramadan starts on {starts_on}. Here's how to make the most of the last week.

**See which hours are still open.** [Stats]({stats_url}) shows which hours of the day have someone praying, and which are still empty. The middle of the night is usually the hardest to fill.

## Fill the gaps

- Ask someone abroad to cover your night hours. They're daytime somewhere else.
- Ask a small group or church to take one block of hours together.
- Share your landing page one more time, naming the hours that are still open.

**Get your intercessors ready.** Send everyone who signed up a short note from [Email]({email_url}): thank them, remind them when it starts, and ask them to invite one more person.

[button: Open Stats]({stats_url})`
    },
    'ramadan-c.anticipate': {
      subject: 'When you see God move…',
      preheader: 'Preparing your team, and capturing what God does.',
      body: anticipate('after Ramadan')
    },
    'ramadan-c.beyond': {
      subject: 'Beyond Ramadan',
      preheader: 'Your campaign can keep going, all year.',
      body: `![The Grand Mosque in Mecca](image:mecca.jpg)

Thank you for championing prayer this Ramadan.

The tools you used for {campaign} work for any people or place, any time of year, for any length of time. A few ideas:

- **A short campaign around Eid al-Adha**, about two months after Ramadan.
- **A campaign around an event** in your country, like an election or a disaster.
- **An ongoing campaign** where your intercessors keep their prayer time and you write prayer points for them.

You can start a new campaign on your site in [Campaigns]({campaigns_url}).

[button: Start a new campaign]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Welcome, prayer champion',
      preheader: 'Thank you for starting {campaign}. Here\'s how to get it ready.',
      body: `![A man worshipping with raised hands](image:worship-hands.jpg)

Thank you for starting {campaign}! You've joined champions around the world who gather people to pray for people groups, places and events.

As a champion, you don't invite people to pray: you help others learn to pray. That's discipleship, and it's at the heart of Prayer.Tools.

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

Your own contacts are a great start, but they usually aren't enough to fill a campaign. Ask pastors, missionaries and friends to invite their networks too.

## Who's on your list?

- People who prayed with you before
- Your church or small group
- Mission organizations, ministries and prayer networks
- Friends and partners in other countries, who can pray while it's night where you are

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

> "And the things you have heard me say in the presence of many witnesses, entrust to reliable men who will be qualified to teach others as well." (2 Timothy 2:2)`
    }
  }
}

export const SERIES_STRINGS: Record<string, SeriesLanguage> = { en }

export function seriesText(lang: string, emailId: string): (SeriesEmailText & { lang: string }) | null {
  const own = SERIES_STRINGS[lang]?.emails[emailId]
  if (own) return { ...own, lang }
  const fallback = en.emails[emailId]
  return fallback ? { ...fallback, lang: 'en' } : null
}

export function seriesCommon(lang: string): SeriesCommonText {
  return SERIES_STRINGS[lang]?.common ?? en.common
}
