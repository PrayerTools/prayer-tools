import { describe, expect, test } from 'bun:test'
import { campaignColor, emptyOverlaps, planCampaigns, shareHomeHeader, siteColor, type CampaignPlan } from './campaigns'
import type { WpPost } from './wp'

const plan = (wpId: number, overlaps?: number) => ({ wpId, overlaps }) as CampaignPlan
const use = (entries: [number, number, number][]) => new Map(entries.map(([id, subscribers, fuel]) => [id, { subscribers, fuel }]))

describe('emptyOverlaps', () => {
  test('drops the empty one of two overlapping campaigns', () => {
    expect(emptyOverlaps([plan(3), plan(5, 3)], use([[3, 4, 0], [5, 0, 0]]), 3)).toEqual(new Set([5]))
    expect(emptyOverlaps([plan(3), plan(6, 3)], use([[3, 0, 0], [6, 0, 8]]), 6)).toEqual(new Set([3]))
  })

  test('keeps the home campaign WordPress showed when all are empty', () => {
    expect(emptyOverlaps([plan(4), plan(9, 4)], use([]), 9)).toEqual(new Set([4]))
    expect(emptyOverlaps([plan(4), plan(9, 4)], use([]), 4)).toEqual(new Set([9]))
  })

  test('keeps campaigns that have subscribers or content, and those not overlapping', () => {
    expect(emptyOverlaps([plan(1), plan(2, 1), plan(7)], use([[1, 43, 0], [2, 3, 34]]), 2)).toEqual(new Set())
  })
})

describe('campaign colors', () => {
  const meta = (entries: Record<string, string>) => new Map(Object.entries(entries).map(([k, v]) => [k, [v]]))
  const colored = (wpId: number, color: string | null, startDate: string, kind: string | null = null) => ({ wpId, color, startDate, kind }) as CampaignPlan

  test('a custom color wins over the theme, and a campaign without a theme has the default theme\'s blue', () => {
    expect(campaignColor(meta({ custom_theme_color: '#8E4585', theme_color: 'teal' }))).toBe('#8e4585')
    expect(campaignColor(meta({ theme_color: 'forestgreen' }))).toBe('#1eb858')
    expect(campaignColor(meta({ theme_color: 'preset' }))).toBe('#4676fa')
    expect(campaignColor(undefined)).toBe('#4676fa')
  })

  test('the site takes its home campaign color, else the most recent main campaign with one', () => {
    const plans = [colored(939, '#193043', '2024-03-10'), colored(1310, '#008533', '2026-02-18'), colored(1584, '#8e4585', '2025-01-01'), colored(2000, '#111111', '2027-01-01', 'side')]
    expect(siteColor(plans, 1584)).toBe('#8e4585')
    expect(siteColor(plans, 0)).toBe('#008533')
    expect(siteColor([colored(5, null, '2025-01-01'), colored(6, '#222222', '2024-01-01')], 5)).toBeNull()
  })
})

describe('the campaign WordPress showed on the home page', () => {
  const ts = (d: string) => String(Date.parse(`${d}T00:00:00Z`) / 1000)
  const post = (ID: number) => ({ ID, post_title: `C${ID}`, post_date_gmt: new Date('2025-01-01T00:00:00Z'), post_modified_gmt: new Date('2025-01-01T00:00:00Z') }) as WpPost
  const dated = (start: string, end: string | null, header?: string): Map<string, string[]> =>
    new Map(Object.entries({ start_date: ts(start), ...(end ? { end_date: ts(end) } : {}), campaign_url: `c-${start}`, ...(header ? { header_background_url: header } : {}) }).map(([k, v]) => [k, [v]]))
  const now = new Date('2026-11-30T00:00:00Z')

  test('stays main when another campaign has the same dates', () => {
    const meta = new Map([[5, dated('2025-10-15', '2025-11-13')], [7, dated('2025-10-15', '2025-11-13')]])
    expect(planCampaigns([post(5), post(7)], meta, now, 'x.prayer.tools', 7).map(p => [p.wpId, p.kind])).toEqual([[5, 'side'], [7, null]])
    expect(planCampaigns([post(5), post(7)], meta, now, 'x.prayer.tools', 0).map(p => [p.wpId, p.kind])).toEqual([[5, null], [7, 'side']])
  })

  test('lends its header to campaigns showing the stencil', () => {
    const meta = new Map([[1, dated('2024-10-02', '2024-10-12', 'https://x.prayer.tools/banner.jpg')], [2, dated('2025-09-22', '2025-10-02')], [3, dated('2026-01-01', '2026-01-10', 'https://x.prayer.tools/own.jpg')]])
    const plans = planCampaigns([post(1), post(2), post(3)], meta, now, 'x.prayer.tools', 1)
    shareHomeHeader(plans, 1)
    expect(plans.map(p => p.branding.image_url)).toEqual(['https://x.prayer.tools/banner.jpg', 'https://x.prayer.tools/banner.jpg', 'https://x.prayer.tools/own.jpg'])
  })

  test('lends nothing when it shows the stencil itself', () => {
    const meta = new Map([[1, dated('2024-10-02', '2024-10-12')], [2, dated('2025-09-22', '2025-10-02')]])
    const plans = planCampaigns([post(1), post(2)], meta, now, 'x.prayer.tools', 1)
    const before = plans.map(p => p.branding.image_url)
    shareHomeHeader(plans, 1)
    expect(plans.map(p => p.branding.image_url)).toEqual(before)
  })
})
