// The layer's own blocks, offered to every host.
import { h } from 'vue'
import { defineEmailBlock, safeHex, safeHref } from './blocks'

const ALIGN = [
  { label: 'Left', value: 'left' },
  { label: 'Centre', value: 'center' },
  { label: 'Right', value: 'right' }
]

export const buttonBlock = defineEmailBlock({
  type: 'mktButton',
  label: 'Button',
  icon: 'i-lucide-mouse-pointer-click',
  fields: {
    label: { type: 'text', label: 'Label', default: 'Pray with us' },
    href: { type: 'url', label: 'Link' },
    color: { type: 'color', label: 'Colour', default: '#2563eb' },
    align: { type: 'select', label: 'Alignment', default: 'center', options: ALIGN }
  },
  render: p => h('table', { role: 'presentation', width: '100%', cellpadding: '0', cellspacing: '0', border: '0', style: 'margin:24px 0;' }, [
    h('tbody', [h('tr', [h('td', { align: String(p.align), style: `text-align:${String(p.align)};` }, [
      h('a', {
        href: safeHref(p.href),
        style: `display:inline-block;background:${safeHex(p.color, '#2563eb')};color:#ffffff;padding:12px 24px;border-radius:8px;text-decoration:none;font-weight:600;font-size:16px;line-height:1.2;`
      }, String(p.label ?? ''))
    ])])])
  ]),
  text: p => `${p.label}: ${safeHref(p.href)}\n\n`
})

export const sectionBlock = defineEmailBlock({
  type: 'mktSection',
  label: 'Section',
  icon: 'i-lucide-square',
  slot: true,
  fields: {
    background: { type: 'color', label: 'Background', default: '#f4f4f5' },
    padding: { type: 'number', label: 'Padding', default: 24, min: 0, max: 64, step: 4 },
    radius: { type: 'number', label: 'Corner radius', default: 8, min: 0, max: 32, step: 2 }
  },
  render: (p, slot) => h('table', { role: 'presentation', width: '100%', cellpadding: '0', cellspacing: '0', border: '0', style: 'margin:16px 0;' }, [
    h('tbody', [h('tr', [h('td', {
      style: `background:${safeHex(p.background, '#f4f4f5')};padding:${Number(p.padding)}px;border-radius:${Number(p.radius)}px;`
    }, [slot()])])])
  ]),
  text: (_p, inner) => inner
})

export const spacerBlock = defineEmailBlock({
  type: 'mktSpacer',
  label: 'Spacer',
  icon: 'i-lucide-move-vertical',
  fields: {
    height: { type: 'number', label: 'Height', default: 32, min: 8, max: 120, step: 8 }
  },
  render: p => h('div', { style: `height:${Number(p.height)}px;line-height:${Number(p.height)}px;font-size:1px;` }, ' '),
  text: () => '\n'
})

export const builtinBlocks = [buttonBlock, sectionBlock, spacerBlock]
