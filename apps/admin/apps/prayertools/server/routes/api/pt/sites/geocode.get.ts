// Place search for a site's location, called as the user types. Uses Photon
// (komoot's OpenStreetMap geocoder), which allows search-as-you-type, limited to
// places and regions rather than addresses and businesses.
import { requireAuth } from '#core/server/utils/auth'
import { platformConfig } from '@prayertools/shared/config'

interface PhotonFeature {
  geometry: { coordinates: [number, number] }
  properties: {
    name?: string
    type?: string
    osm_value?: string
    city?: string
    county?: string
    state?: string
    country?: string
    countrycode?: string
  }
}

const LAYERS = ['country', 'state', 'county', 'city', 'district', 'locality', 'other']

export default defineEventHandler(async (event) => {
  requireAuth(event)
  const q = String(getQuery(event).q ?? '').trim()
  if (q.length < 2) return { places: [] }
  try {
    const query = new URLSearchParams({ q: q.slice(0, 200), limit: '8', lang: 'en' })
    for (const layer of LAYERS) query.append('layer', layer)
    const res = await fetch(`https://photon.komoot.io/api/?${query}`, {
      headers: { 'User-Agent': `PrayerTools/3 (${platformConfig().adminUrl}; support@prayer.tools)`, 'Accept': 'application/json' },
      signal: AbortSignal.timeout(8000)
    })
    if (!res.ok) throw new Error(`Photon ${res.status}`)
    const { features } = await res.json() as { features: PhotonFeature[] }
    const seen = new Set<string>()
    const places = []
    for (const f of features) {
      const p = f.properties
      if (!p.name) continue
      const label = [...new Set([p.name, p.city, p.county, p.state, p.country].filter(Boolean))].join(', ')
      if (seen.has(label)) continue
      seen.add(label)
      const [lon, lat] = f.geometry.coordinates
      places.push({
        name: p.name,
        label,
        country: p.countrycode?.toUpperCase() ?? null,
        kind: p.type ?? p.osm_value ?? null,
        latitude: Math.round(lat * 1e5) / 1e5,
        longitude: Math.round(lon * 1e5) / 1e5
      })
    }
    return { places: places.slice(0, 6) }
  } catch (err) {
    console.warn('[geocode]', err)
    throw createError({ statusCode: 502, statusMessage: 'Place search is unavailable right now. You can type the place name instead.' })
  }
})
