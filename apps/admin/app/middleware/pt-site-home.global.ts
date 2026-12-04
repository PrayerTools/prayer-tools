// A site's home is its Site dashboard, not the org launcher. An org without
// the Site app (the staff org) keeps the launcher.
const HOME_RE = /^\/@([^/]+)(?:\/dashboard)?\/?$/

async function hasSiteApp(slug: string): Promise<boolean> {
  const cache = useAppAccessCache()
  let apps = cache.value[slug]
  if (!apps) {
    try {
      apps = (await $fetch<{ apps: ReturnType<typeof useAppAccessCache>['value'][string] }>(`/api/o/${slug}/_app-access`)).apps ?? []
      cache.value = { ...cache.value, [slug]: apps }
    } catch {
      return true
    }
  }
  return !!apps.find(a => a.id === 'site')?.enabled
}

export default defineNuxtRouteMiddleware(async (to) => {
  const match = to.path.match(HOME_RE)
  if (!match) return
  const slug = match[1]!
  if (await hasSiteApp(slug)) return navigateTo({ path: `/@${slug}/site`, query: to.query }, { replace: true })
})
