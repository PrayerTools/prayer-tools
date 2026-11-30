// A page of the site with the site's preview key, so it opens even while the
// site or campaign is a draft, and the link can be shared.
export function ptPreviewUrl(url: string, key: string | null | undefined): string {
  if (!key) return url
  const u = new URL(url)
  u.searchParams.set('preview', key)
  return u.toString()
}
