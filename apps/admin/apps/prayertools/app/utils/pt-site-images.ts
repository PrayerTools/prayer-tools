// An image in the site's image library, as /api/pt/site/images lists it. An
// image uploaded outside a site has no `id`: it was only stored.
export interface PtImage {
  id: string | null
  url: string
  url_small: string | null
  alt: { source: string, values: Record<string, string> } | null
  credit: string | null
}

export interface PtSiteImage extends PtImage {
  id: string
  width: number | null
  height: number | null
  created_at: string
  archived_at: string | null
  added_by_name: string | null
}

export interface PtSiteImages {
  images: PtSiteImage[]
  canUpload: boolean
  canManage: boolean
}

// Uploads an image: into the current site's image library when `site`, else
// only stored, for pages that aren't part of a site.
export async function ptUploadImage(file: File, meta: { alt?: { source: string, values: Record<string, string> } | null, credit?: string | null }, site: boolean): Promise<PtImage> {
  const form = new FormData()
  form.append('file', file)
  if (meta.alt) form.append('alt', JSON.stringify(meta.alt))
  if (meta.credit) form.append('credit', meta.credit)
  if (site) return (await $fetch<{ image: PtSiteImage }>('/api/pt/site/images', { method: 'POST', body: form })).image
  const { image } = await $fetch<{ image: { url: string, url_small: string } }>('/api/pt/images', { method: 'POST', body: form })
  return { id: null, url: image.url, url_small: image.url_small, alt: meta.alt ?? null, credit: meta.credit ?? null }
}
