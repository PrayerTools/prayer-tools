// Lets the site email editor hold every node and mark prayer content can hold
// (verses, videos, audio, buttons, tables, columns, colors, alignment), which
// the shared renderer sends in email, and adds images (the site's image
// library on a site) and blocks from the personal library to it.
import { registerMarketingExtensions, registerMarketingImageUpload, registerMarketingInserter } from '#marketing'
import { toEmailEditorContent, type EmailEditorChange } from '@prayertools/shared/tiptap'
import type { TiptapDoc } from '@prayertools/shared/db/schema'
import PtImagePicker from '../components/PtImagePicker.vue'
import { ptContentExtensions } from '../utils/pt-content-extensions'

const NOTES: Record<EmailEditorChange, string> = {
  video: 'Videos show as a link in the email.',
  audio: 'Audio shows as a link in the email.',
  checklist: 'Checklists show as bullet lists.'
}

export default defineNuxtPlugin(() => {
  const router = useRouter()
  // Whether each org the editor has been open in is a site, so an upload
  // asks once per org.
  const isSite = new Map<string, Promise<boolean>>()
  registerMarketingExtensions('pt', ptContentExtensions)
  registerMarketingInserter({
    id: 'pt-image',
    label: 'Image',
    icon: 'i-lucide-image',
    order: 10,
    picker: {
      component: PtImagePicker,
      toInsert: (picked: { url: string, alt: string }) => ({ content: [{ type: 'image', attrs: { src: picked.url, alt: picked.alt } }] })
    }
  })
  registerMarketingImageUpload(async (file) => {
    const slug = String(router.currentRoute.value.params.orgSlug ?? '')
    if (!isSite.has(slug)) isSite.set(slug, $fetch('/api/pt/site').then(() => true, () => false))
    const image = await ptUploadImage(file, {}, !!slug && await isSite.get(slug)!)
    return { url: image.url }
  })
  registerMarketingInserter({
    id: 'pt-blocks',
    label: 'Blocks',
    icon: 'i-lucide-blocks',
    order: 20,
    items: async () => {
      const res = await $fetch<{ blocks: { id: string, name: string, content: TiptapDoc }[] }>('/api/pt/blocks')
      return res.blocks.map(b => ({
        id: b.id,
        label: b.name,
        insert: () => {
          const { content, changes } = toEmailEditorContent(b.content.content ?? [])
          return { content, note: changes.map(c => NOTES[c]).join(' ') || undefined }
        }
      }))
    }
  })
})
