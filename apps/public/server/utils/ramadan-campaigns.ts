import type { RamadanCampaignView } from '../../shared/view'
import { RAMADAN_NEXT_YEAR, timeCommitted } from '../../shared/ramadan'
import { useDb } from './db'

// The coming Ramadan's campaigns, from sites listed in the directory.
export async function listedRamadanCampaigns(): Promise<RamadanCampaignView[]> {
  const rows = await useDb().selectFrom('pt_directory_entry').select('ramadan').where('status', '=', 'listed').where('ramadan', 'is not', null).execute()
  return rows
    .flatMap(r => r.ramadan?.year === RAMADAN_NEXT_YEAR ? [r.ramadan] : [])
    .sort((a, b) => b.minutes - a.minutes || a.name.localeCompare(b.name))
    .map(r => ({ name: r.name, url: r.url, flags: '', countries: r.country ? [r.country] : [], coverage: r.percent, time: timeCommitted(r.minutes) }))
}
