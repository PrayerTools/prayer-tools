// Builds the view for a site page: parses `/{lang?}/{campaign?}/{page}/…`,
// picks the campaign and loads what the page shows, all inside the site's org.
import type { H3Event } from 'h3'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountById } from '@prayertools/shared/accounts'
import { parseSitePath, sitePath } from '@prayertools/shared/paths'
import { landingStories, visibleSections } from '@prayertools/shared/landing'
import { landingDoc } from '@prayertools/shared/i18n/landing'
import { prayingNowCached } from '@prayertools/shared/stats'
import { entryDate } from '@prayertools/shared/schedule'
import { addDays, todayIn } from '@prayertools/shared/dates'
import { parseLink } from '@prayertools/shared/links'
import { textIn } from '@prayertools/shared/translatable'
import { isEmptyDoc } from '@prayertools/shared/tiptap'
import { videoEmbed } from '@prayertools/shared/video'
import type { TranslatableText, CampaignLanding, SignupFieldKind } from '@prayertools/shared/db/schema'
import type { CampaignRow } from '@prayertools/shared/subscriptions'
import { platformConfig } from '@prayertools/shared/config'
import { isSideCampaign, pickCurrentCampaign } from '@prayertools/shared/setup'
import { nextStep, nextStepCampaign, prayingIn } from '@prayertools/shared/next-step'
import { notifyOffer } from '@prayertools/shared/notify-requests'
import { restartLinkValid } from '@prayertools/shared/subscriptions'
import { campaignSegment } from '@prayertools/shared/campaigns'
import { contentLength } from '@prayertools/shared/content'
import type { PageView, SignupFieldView, SiteResponse, TodayView } from '../../shared/view'
import { useDb } from './db'
import type { SiteContext } from './site-context'
import { buildSiteView, campaignView, loadSiteData, sideCampaigns, stateOf, type SiteData } from './site-data'
import { contentBlocks, contentVars, docHtml, formatDate, visibleEntries } from './content'
import { progressFor, runFor, signedUpFor, statsFor } from './site-stats'
import { managedSubscription, manageView } from './manage'
import { socialProviders } from './social-sign-in'
import { sessionUserId } from './account-session'
import { withDraftStrings, type LandingDraft } from './editor'

const PRIVATE_PAGES = new Set(['manage', 'm', 'u', 'l', 'x', 'verify', 'add', 'notice', 'checkin', 'restart'])
const ARCHIVED_ALLOWED = new Set(['manage', 'm', 'u', 'l', 'verify', 'notice', 'embed'])
export const NOTICE_KEYS = new Set([
  'checkin_yes', 'checkin_sometimes', 'checkin_no', 'link_invalid', 'unsubscribed', 'unsubscribed_all', 'unsubscribed_all_emails', 'left_campaign', 'series_stopped', 'verify_invalid', 'deleted', 'not_found', 'notify_confirmed', 'restarted'
])

export function appAvailable(): boolean {
  const c = platformConfig()
  return !!(c.appStoreUrl || c.playStoreUrl)
}

export async function buildSiteResponse(event: H3Event, ctx: SiteContext, fullPath: string, draft?: LandingDraft): Promise<SiteResponse> {
  const url = new URL(fullPath, 'http://x')
  // Before the transaction: the session lookup queries its own connection.
  const userId = await sessionUserId(event)
  return await withOrg(useDb(), ctx.orgId, async (tx) => {
    const data = await loadSiteData(tx, { drafts: ctx.preview || ctx.editor })
    const parsed = parseSitePath(url.pathname, data.site.languages, data.campaigns.map(c => c.slug))
    const lang = parsed.lang ?? data.site.default_language
    const def = data.site.default_language
    let campaign = parsed.campaignSlug
      ? data.campaigns.find(c => c.slug === parsed.campaignSlug) ?? null
      : data.current?.campaign ?? null
    // The editor's draft is the landing page of the page it previews.
    if (draft && campaign) {
      const edited = {
        ...campaign,
        ...draft.campaign,
        landing: draft.landing,
        description: draft.description,
        ...(draft.branding ? { branding: draft.branding } : {})
      }
      data.campaigns = data.campaigns.map(c => c.id === edited.id ? edited : c)
      if (data.current?.campaign.id === edited.id) {
        // Draft dates can make the campaign upcoming or active.
        const picked = draft.campaign ? pickCurrentCampaign(data.campaigns) : null
        data.current = { ...data.current, campaign: edited, ...(picked?.campaign.id === edited.id ? { state: picked.state } : {}) }
      }
      campaign = edited
    }
    if (draft?.brand) data.site = { ...data.site, branding: { ...(data.site.branding ?? {}), ...draft.brand } }
    // The page keeps its language; the draft's languages show in the language switcher.
    if (draft?.languages) data.site = { ...data.site, ...draft.languages }
    const site = await buildSiteView(tx, ctx, data, lang, campaign, url.pathname)
    if (draft) site.strings = withDraftStrings(site.strings, draft.strings)
    const cv = site.campaign
    let status = 200
    let page: PageView

    const pageName = parsed.page
    const archived = data.site.status === 'archived' && !ARCHIVED_ALLOWED.has(pageName)

    if (archived) {
      page = { kind: 'archived' }
    } else {
      switch (pageName) {
        case '':
          page = parsed.rest.length ? { kind: 'not_found' } : await landingPage(tx, event, ctx, data, campaign, lang, userId)
          break
        case 'pray':
          page = await prayPage(tx, ctx, data, campaign, lang, parsed.rest)
          break
        case 'signup':
          page = cv && (cv.state === 'between' || cv.state === 'ended')
            ? await betweenPage(tx, event, ctx, data, campaign!, lang, userId)
            : { kind: 'signup', form: await signupForm(tx, data, lang, !!cv && (cv.state === 'upcoming' || cv.state === 'active')) }
          break
        case 'stats':
          page = campaign ? { kind: 'stats', stats: await statsFor(tx, campaign, data.settings.default_duration_min) } : { kind: 'not_found' }
          break
        case 'coverage':
        case 'calendar':
          page = campaign?.goal === 'coverage'
            ? { kind: 'coverage', progress: await progressFor(tx, campaign, data.settings.default_duration_min) }
            : { kind: 'not_found' }
          break
        case 'contact':
          page = { kind: 'contact', fields: fieldViews(data.site.contact_form.fields ?? [], lang, def) }
          break
        case 'about':
          page = campaign && !parsed.rest.length ? aboutPage(ctx, data, campaign, lang) : { kind: 'not_found' }
          break
        case 'stories':
        case 'story':
          page = { kind: 'stories' }
          break
        case 'manage': {
          const sub = await managedSubscription(tx, event, ctx.orgId, userId)
          const account = sub || !userId ? null : await accountById(tx, userId)
          page = { kind: 'manage', manage: sub ? await manageView(tx, ctx, sub, data.campaigns, data.settings.default_duration_min, lang, def) : null, signedInAs: account?.email ?? null }
          break
        }
        case 'm':
          page = { kind: 'link_expired', token: parsed.rest[0] ?? '' }
          break
        case 'u': {
          const token = parsed.rest[0] ?? ''
          const link = parseLink(token, 'u')
          const sub = link && link.orgId === ctx.orgId
            ? await tx.selectFrom('pt_subscription').select(['id', 'user_id']).where('id', '=', link.subscriptionId).where('anonymized_at', 'is', null).executeTakeFirst()
            : undefined
          page = { kind: 'unsubscribe', token, valid: !!sub, account: !!sub?.user_id }
          break
        }
        case 'l': {
          const token = parsed.rest[0] ?? ''
          const link = parseLink(token, 'l')
          let leaving: string | null = null
          if (link?.campaignId && link.orgId === ctx.orgId) {
            const sub = await tx.selectFrom('pt_subscription').select('id').where('id', '=', link.subscriptionId).where('anonymized_at', 'is', null).executeTakeFirst()
            leaving = sub ? data.campaigns.find(c => c.id === link.campaignId)?.name ?? null : null
          }
          page = { kind: 'leave', token, campaign: leaving }
          break
        }
        case 'x': {
          const token = parsed.rest[0] ?? ''
          const link = parseLink(token, 'x')
          const sub = link && link.orgId === ctx.orgId
            ? await tx.selectFrom('pt_subscription').select('id').where('id', '=', link.subscriptionId).executeTakeFirst()
            : undefined
          page = { kind: 'series_stop', token, valid: !!sub }
          break
        }
        case 'restart': {
          const token = parsed.rest[0] ?? ''
          page = { kind: 'restart', token, valid: await restartLinkValid(tx, token) }
          break
        }
        case 'verify':
          page = { kind: 'notice', key: 'verify_invalid' }
          break
        case 'add':
          page = { kind: 'notice', key: 'link_invalid' }
          break
        case 'notice': {
          const key = parsed.rest[0] ?? ''
          page = NOTICE_KEYS.has(key) ? { kind: 'notice', key } : { kind: 'not_found' }
          break
        }
        case 'embed': {
          // 24/7 campaigns sign up on the site's coverage picker; others sign up in the widget.
          const open = !!cv && (cv.state === 'upcoming' || cv.state === 'active') && campaign!.goal !== 'coverage' && data.site.status !== 'archived'
          page = parsed.rest.length
            ? { kind: 'not_found' }
            : {
                kind: 'embed',
                progress: campaign ? await progressFor(tx, campaign, data.settings.default_duration_min) : null,
                form: open ? await signupForm(tx, data, lang, true) : null
              }
          break
        }
        default:
          page = { kind: 'not_found' }
      }
    }
    if (page.kind === 'not_found') status = 404
    const personal = PRIVATE_PAGES.has(pageName) || ctx.preview || data.site.status === 'draft' || (page.kind === 'between' && page.next?.kind === 'praying')
    return {
      host: 'site',
      site,
      page,
      status,
      cache: personal ? 'private' : 'shared',
      title: ctx.name,
      robots: personal ? 'noindex' : undefined,
      canonical: `${ctx.canonicalOrigin}${url.pathname === '/' ? '' : url.pathname}`
    }
  })
}

async function landingPage(tx: Parameters<typeof loadSiteData>[0], event: H3Event, ctx: SiteContext, data: SiteData, campaign: CampaignRow | null, lang: string, userId: string | null): Promise<PageView> {
  const def = data.site.default_language
  if (campaign) {
    const state = stateOf(data, campaign)
    if (state === 'between' || state === 'ended') return await betweenPage(tx, event, ctx, data, campaign, lang, userId)
  }
  const landing = (campaign?.landing ?? {}) as CampaignLanding
  const templateKey = campaign?.template_key ?? null
  const side = !!campaign && isSideCampaign(campaign)
  const vars = campaign ? contentVars(data, ctx.name, campaign, lang) : undefined
  const whyDoc = landingDoc('why', landing.why, templateKey, lang, def)
  const why = whyDoc ? docHtml({ [lang]: whyDoc }, lang, def, vars) : ''
  const aboutDoc = landingDoc('about', landing.about, templateKey, lang, def)
  const about = aboutDoc ? docHtml({ [lang]: aboutDoc }, lang, def, vars) : ''
  const custom = (landing.custom ?? []).map(s => ({
    id: s.id,
    heading: textIn(s.heading, lang, def),
    html: docHtml(s.body, lang, def, vars),
    imageUrl: s.image_url ?? null,
    imageAlt: textIn(s.image_alt, lang, def),
    video: videoEmbed(s.video_url),
    buttonLabel: s.button_url ? textIn(s.button_label, lang, def) || null : null,
    buttonUrl: s.button_url ?? null
  })).filter(s => s.heading || s.html || s.video)
  const stories = await landingStories(tx, side ? { campaignId: campaign!.id, storyIds: landing.story_ids } : null)
  // Today's entry, or the latest one when the content stops before today.
  let today: TodayView | null = null
  if (campaign && stateOf(data, campaign) !== 'upcoming') {
    const cv = campaignView(data, campaign)
    const { max } = await visibleEntries(tx, campaign, cv, ctx.preview)
    const day = Math.min(cv.todayEntry, max)
    const blocks = day >= 1 ? await contentBlocks(tx, data, ctx.name, campaign, day, lang, 3) : []
    if (blocks[0]) {
      const date = campaign.start_mode === 'date' && campaign.start_date ? entryDate(campaign.start_date, campaign.cadence, day) : null
      today = { day, html: blocks[0].html, title: blocks[0].title, current: day === cv.todayEntry, date }
    }
  }
  // The editor's preview treats a custom section with nothing to see as empty.
  const blank = ctx.editor
    ? (landing.custom ?? []).filter(s => !textIn(s.heading, lang, def) && !s.image_url && !videoEmbed(s.video_url) && Object.values(s.body ?? {}).every(isEmptyDoc)).map(s => s.id)
    : []
  const withContent = new Set(custom.map(s => s.id).filter(id => !blank.includes(id)))
  const progress = campaign ? await progressFor(tx, campaign, data.settings.default_duration_min) : null
  const run = campaign ? await runFor(tx, campaign, data.settings.default_duration_min) : null
  // The goal section covers a run of shared dates, which start-anytime campaigns do not have.
  const goalSection = campaign?.start_mode === 'date'
  const shown = visibleSections(landing, templateKey, {
    hasStories: landing.stories !== false && stories.length > 0,
    hasWhy: !!why,
    hasAbout: !!about,
    appAvailable: appAvailable(),
    hasCustom: id => withContent.has(id)
  }).filter(s => (s !== 'today' || today) && (s !== 'goal' || !!run))
  // In the admin editor, sections that are switched on but have nothing to
  // show yet appear as placeholders.
  const sections = ctx.editor
    ? visibleSections(landing, templateKey, { hasStories: true, hasWhy: true, hasAbout: true, appAvailable: true, hasCustom: () => true }).filter(s => s !== 'goal' || goalSection)
    : shown
  const placeholders = sections.filter(s => !shown.includes(s))
  return {
    kind: 'landing',
    sections,
    progress,
    run,
    signedUp: campaign ? await signedUpFor(tx, campaign) : null,
    subtitle: textIn(landing.subtitle, lang, def),
    template: templateKey,
    why,
    about,
    today,
    stories: stories.map(s => ({ id: s.id, body: s.body, name: s.use_name ? s.name : null })),
    custom,
    prayingNow: data.settings.show_praying_now ? await prayingNowCached(tx, ctx.orgId) : 0,
    form: await signupForm(tx, data, lang, !!campaign),
    placeholders,
    side: side ? [] : sideCampaigns(data)
  }
}

// A campaign's About page: its about text, the text about praying together,
// and (on the page itself) why Prayer.Tools exists.
function aboutPage(ctx: SiteContext, data: SiteData, campaign: CampaignRow, lang: string): PageView {
  const landing = (campaign.landing ?? {}) as CampaignLanding
  const def = data.site.default_language
  const vars = contentVars(data, ctx.name, campaign, lang)
  const html = (kind: 'about' | 'together') => {
    const doc = landingDoc(kind, landing[kind], campaign.template_key, lang, def)
    return doc ? docHtml({ [lang]: doc }, lang, def, vars) : ''
  }
  const hidden = landing.about_hidden ?? []
  return { kind: 'about', template: campaign.template_key, about: html('about'), together: hidden.includes('together') ? '' : html('together'), prayertools: !hidden.includes('prayertools') }
}

// The person is known only from a manage session or a sign-in; anyone else
// gets the invitation to the next campaign.
async function betweenPage(tx: Parameters<typeof loadSiteData>[0], event: H3Event, ctx: SiteContext, data: SiteData, campaign: CampaignRow, lang: string, userId: string | null): Promise<PageView> {
  const def = data.site.default_language
  const main = nextStepCampaign(campaign, data.campaigns)
  const sub = main ? await managedSubscription(tx, event, ctx.orgId, userId) : null
  const praying = !!sub && (await prayingIn(tx, main!.id, [sub.id])).has(sub.id)
  const offer = await notifyOffer(tx, data.site, campaign)
  return {
    kind: 'between',
    template: campaign.template_key,
    stats: await statsFor(tx, campaign, data.settings.default_duration_min),
    endMessage: textIn(campaign.end_message as TranslatableText | null, lang, def),
    hasGuide: (await contentLength(tx, campaign.id)) > 0,
    next: nextStep(campaign, main, { lang, defaultLang: def, praying }),
    notify: offer.form,
    again: offer.running
      ? { campaign: offer.running.name, path: sitePath({ lang, defaultLang: def, campaignSlug: campaignSegment(offer.running, data.current?.campaign.id) }) }
      : null
  }
}

async function prayPage(tx: Parameters<typeof loadSiteData>[0], ctx: SiteContext, data: SiteData, campaign: CampaignRow | null, lang: string, rest: string[]): Promise<PageView> {
  if (!campaign || rest.length > 1) return { kind: 'not_found' }
  const cv = campaignView(data, campaign)
  if (cv.state === 'upcoming' && campaign.start_date && !ctx.preview) return { kind: 'not_started', startDate: campaign.start_date }
  const { last, max } = await visibleEntries(tx, campaign, cv, ctx.preview)
  // Without a chosen day: today's entry, or the latest one when the content stops before today.
  let day = Math.min(cv.todayEntry, Math.max(max, 1))
  if (rest[0] !== undefined) {
    if (!/^\d{1,5}$/.test(rest[0])) return { kind: 'not_found' }
    day = Number(rest[0])
  }
  if (day < 1 || day > max) return { kind: 'not_found' }
  const blocks = await contentBlocks(tx, data, ctx.name, campaign, day, lang)
  // Personal-start campaigns move each person forward one entry per day, so
  // their pages never link ahead.
  const personal = campaign.start_mode === 'join'
  const next = !personal && day < max ? day + 1 : null
  const nextDate = next && campaign.start_mode === 'date' && campaign.start_date && !ctx.preview
    ? entryDate(campaign.start_date, campaign.cadence, next)
    : null
  return {
    kind: 'pray',
    day,
    chosen: rest[0] !== undefined,
    personal,
    dateLabel: campaign.start_mode === 'date' && campaign.start_date ? formatDate(entryDate(campaign.start_date, campaign.cadence, day), lang) : null,
    blocks,
    prev: day > 1 ? day - 1 : null,
    next,
    // A viewer's date trails the campaign's by up to two days, so only a next
    // entry dated yesterday or today there can still be ahead of them.
    nextDate: nextDate && nextDate >= addDays(todayIn(campaign.timezone), -1) ? nextDate : null,
    length: last || null
  }
}

// A form's own questions in one language.
export function fieldViews(fields: { key: string, kind: string, label: unknown, required: boolean, options: unknown }[], lang: string, def: string): SignupFieldView[] {
  return fields.map(f => ({
    key: f.key,
    kind: f.kind as SignupFieldKind,
    label: textIn(f.label as TranslatableText, lang, def),
    required: f.required,
    options: ((f.options ?? []) as { key: string, label: TranslatableText }[]).map(o => ({ key: o.key, label: textIn(o.label, lang, def) }))
  }))
}

async function signupForm(tx: Parameters<typeof loadSiteData>[0], data: SiteData, lang: string, open: boolean) {
  const def = data.site.default_language
  const options = await tx.selectFrom('pt_consent_option').select(['key', 'label']).where('active', '=', true).orderBy('position').execute()
  const fields = await tx.selectFrom('pt_signup_field').select(['key', 'kind', 'label', 'options', 'required']).orderBy('position').execute()
  return {
    consentOptions: options.map(o => ({ key: o.key, label: textIn(o.label as TranslatableText, lang, def) })),
    fields: fieldViews(fields, lang, def),
    signIn: socialProviders(),
    open: open && data.site.status !== 'archived'
  }
}

