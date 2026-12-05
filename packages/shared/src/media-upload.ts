// Video and audio files a site may upload: the formats accepted, the type and
// extension each is stored under, and the first bytes that show a file is one.

export interface MediaFormat {
  ext: string
  // The content type the file is stored and served as.
  type: string
  // The content types browsers send for it.
  sent: readonly string[]
  // Whether a file opens the way this format does.
  matches: (file: Uint8Array) => boolean
}

function hasText(file: Uint8Array, at: number, text: string): boolean {
  if (file.length < at + text.length) return false
  for (let i = 0; i < text.length; i++) if (file[at + i] !== text.charCodeAt(i)) return false
  return true
}

// MP4, M4A and current MOV files open with an `ftyp` box.
const isoMedia = (file: Uint8Array) => hasText(file, 4, 'ftyp')
// QuickTime movies written without `ftyp` open with one of these atoms.
const quickTime = (file: Uint8Array) => isoMedia(file) || ['moov', 'mdat', 'wide', 'free', 'skip'].some(atom => hasText(file, 4, atom))
// The EBML header of WebM and Matroska.
const ebml = (file: Uint8Array) => file[0] === 0x1A && file[1] === 0x45 && file[2] === 0xDF && file[3] === 0xA3
// An ID3 tag, or the header of an MPEG Layer III frame with a real version, bitrate and sample rate.
const mp3 = (file: Uint8Array) => hasText(file, 0, 'ID3') || (
  file.length >= 3 && file[0] === 0xFF && (file[1]! & 0xE6) === 0xE2 && (file[1]! & 0x18) !== 0x08
  && (file[2]! & 0xF0) !== 0xF0 && (file[2]! & 0x0C) !== 0x0C
)
const ogg = (file: Uint8Array) => hasText(file, 0, 'OggS')
const wav = (file: Uint8Array) => hasText(file, 0, 'RIFF') && hasText(file, 8, 'WAVE')

export const VIDEO_FORMATS: readonly MediaFormat[] = [
  { ext: 'mp4', type: 'video/mp4', sent: ['video/mp4'], matches: isoMedia },
  { ext: 'webm', type: 'video/webm', sent: ['video/webm'], matches: ebml },
  { ext: 'mov', type: 'video/quicktime', sent: ['video/quicktime'], matches: quickTime }
]

export const AUDIO_FORMATS: readonly MediaFormat[] = [
  { ext: 'mp3', type: 'audio/mpeg', sent: ['audio/mpeg', 'audio/mp3'], matches: mp3 },
  { ext: 'm4a', type: 'audio/mp4', sent: ['audio/mp4', 'audio/x-m4a', 'audio/m4a'], matches: isoMedia },
  { ext: 'ogg', type: 'audio/ogg', sent: ['audio/ogg', 'application/ogg'], matches: ogg },
  { ext: 'wav', type: 'audio/wav', sent: ['audio/wav', 'audio/x-wav', 'audio/wave', 'audio/vnd.wave'], matches: wav }
]

// The video format an upload's stated content type names, or null.
export function videoFormat(contentType: string): MediaFormat | null {
  return VIDEO_FORMATS.find(f => f.sent.includes(contentType)) ?? null
}

// The audio format an upload's stated content type names, or null. A file sent
// without a usable type is recognised by its name's extension.
export function audioFormat(contentType: string, fileName = ''): MediaFormat | null {
  const typed = AUDIO_FORMATS.find(f => f.sent.includes(contentType))
  if (typed) return typed
  if (contentType && contentType !== 'application/octet-stream') return null
  const named = fileName.split('.').pop()?.toLowerCase() ?? ''
  return AUDIO_FORMATS.find(f => f.ext === named) ?? null
}
