import type { DirectoryReviewEntry } from '@prayertools/shared/directory'

// A directory entry as the operator route returns it, with dates as strings.
export type PtDirectoryRow = Omit<DirectoryReviewEntry, 'requested_at' | 'last_edited_at'> & { requested_at: string | null, last_edited_at: string | null }

export type PtDirectoryAction = 'listed' | 'unlisted' | 'hidden'
