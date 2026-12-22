// The Ramadan being prepared for. Once it is over, save its results as a data
// file in server/data/ramadan and raise this year.
export const RAMADAN_NEXT_YEAR = 2027

// Minutes as the finished years word them: "1 year 334.2 days", "79 days", "16 hours".
export function timeCommitted(minutes: number): string {
  const unit = (n: number, name: string) => `${n} ${name}${n === 1 ? '' : 's'}`
  const days = minutes / 1440
  if (days < 1) return unit(Math.round(minutes / 60), 'hour')
  const years = Math.floor(days / 365)
  const rest = Math.round((days - years * 365) * 10) / 10
  return years ? `${unit(years, 'year')} ${unit(rest, 'day')}` : unit(rest, 'day')
}

// "February 8 – March 9", from ISO dates.
export function ramadanDateRange(dates: { start: string, end: string }): string {
  const day = (iso: string) => new Intl.DateTimeFormat('en-US', { month: 'long', day: 'numeric', timeZone: 'UTC' }).format(new Date(`${iso}T00:00:00Z`))
  return `${day(dates.start)} – ${day(dates.end)}`
}
