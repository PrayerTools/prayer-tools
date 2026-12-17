// A campaign card for site email: picture, name, dates and a sign-up button.
import { h } from 'vue'
import { defineEmailBlock, safeHex, safeHref, safeImage } from '../../marketing/lib/blocks'

export const campaignCardBlock = defineEmailBlock({
  type: 'ptCampaignCard',
  label: 'Campaign card',
  icon: 'i-lucide-calendar-heart',
  fields: {
    image: { type: 'image', label: 'Picture' },
    title: { type: 'text', label: 'Campaign name', default: 'Ramadan 2027' },
    dates: { type: 'text', label: 'Dates', default: '17 February – 18 March' },
    blurb: { type: 'textarea', label: 'Short description', default: 'Join thousands praying through the month for the Muslim world.' },
    href: { type: 'url', label: 'Sign-up link' },
    buttonLabel: { type: 'text', label: 'Button label', default: 'Sign up to pray' },
    color: { type: 'color', label: 'Button colour', default: '#2563eb' }
  },
  render: (p) => {
    const image = safeImage(p.image)
    return h('table', { role: 'presentation', width: '100%', cellpadding: '0', cellspacing: '0', border: '0', style: 'margin:16px 0;border:1px solid #e4e4e7;border-radius:12px;border-collapse:separate;overflow:hidden;' }, [
      h('tbody', [
        image ? h('tr', [h('td', [h('img', { src: image, alt: String(p.title ?? ''), width: '544', style: 'display:block;width:100%;height:auto;border:0;' })])]) : null,
        h('tr', [h('td', { style: 'padding:20px 24px;' }, [
          h('p', { style: 'margin:0 0 4px;font-size:13px;letter-spacing:0.04em;text-transform:uppercase;color:#71717a;' }, String(p.dates ?? '')),
          h('p', { style: 'margin:0 0 8px;font-size:20px;font-weight:700;line-height:1.3;color:#18181b;' }, String(p.title ?? '')),
          h('p', { style: 'margin:0 0 16px;font-size:15px;line-height:1.5;color:#3f3f46;' }, String(p.blurb ?? '')),
          h('a', {
            href: safeHref(p.href),
            style: `display:inline-block;background:${safeHex(p.color, '#2563eb')};color:#ffffff;padding:10px 20px;border-radius:8px;text-decoration:none;font-weight:600;font-size:15px;`
          }, String(p.buttonLabel ?? ''))
        ])])
      ])
    ])
  },
  text: p => `${p.title} (${p.dates})\n${p.blurb}\n${p.buttonLabel}: ${safeHref(p.href)}\n\n`
})
