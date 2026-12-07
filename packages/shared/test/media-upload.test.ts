import { describe, expect, it } from 'vitest'
import { AUDIO_FORMATS, VIDEO_FORMATS, audioFormat, videoFormat, type MediaFormat } from '../src/media-upload'

const text = (s: string) => [...s].map(c => c.charCodeAt(0))
const file = (...parts: (number[] | string)[]) => new Uint8Array(parts.flatMap(p => typeof p === 'string' ? text(p) : p))
const padding = Array.from({ length: 64 }, () => 0)

const FILES = {
  mp4: file([0, 0, 0, 32], 'ftypisom', [0, 0, 2, 0], 'isomiso2avc1mp41', padding),
  mov: file([0, 0, 0, 20], 'ftypqt  ', [0, 0, 2, 0], 'qt  ', padding),
  oldMov: file([0, 0, 0, 8], 'wide', [0, 1, 0, 0], 'mdat', padding),
  webm: file([0x1A, 0x45, 0xDF, 0xA3, 0x9F, 0x42, 0x86, 0x81, 0x01], padding),
  mp3Tagged: file('ID3', [4, 0, 0, 0, 0, 0, 0x23], padding),
  mp3: file([0xFF, 0xFB, 0x90, 0x64], padding),
  mp3Mpeg2: file([0xFF, 0xF3, 0x48, 0xC4], padding),
  m4a: file([0, 0, 0, 28], 'ftypM4A ', [0, 0, 0, 0], 'M4A mp42isom', padding),
  ogg: file('OggS', [0, 2, 0, 0, 0, 0, 0, 0, 0, 0], padding),
  wav: file('RIFF', [0x24, 0x08, 0, 0], 'WAVEfmt ', padding),
  html: file('<!DOCTYPE html><html><script>alert(1)</script></html>'),
  svg: file('<svg xmlns="http://www.w3.org/2000/svg" onload="alert(1)"/>'),
  utf16: file([0xFF, 0xFE], '<\u0000h\u0000t\u0000m\u0000l\u0000>\u0000'),
  avi: file('RIFF', [0x24, 0x08, 0, 0], 'AVI LIST', padding),
  empty: file()
}

// What an upload is stored as, or why it is refused.
function stored(format: MediaFormat | null, bytes: Uint8Array): { ext: string, type: string } | 'type' | 'content' {
  if (!format) return 'type'
  return format.matches(bytes) ? { ext: format.ext, type: format.type } : 'content'
}
const video = (bytes: Uint8Array, type: string) => stored(videoFormat(type), bytes)
const audio = (bytes: Uint8Array, type: string, name = '') => stored(audioFormat(type, name), bytes)

const INHERITED = ['constructor', '__proto__', 'toString', 'hasOwnProperty', 'valueOf', 'prototype']

describe('video uploads', () => {
  it('stores real MP4, WebM and MOV files under the accepted type', () => {
    expect(video(FILES.mp4, 'video/mp4')).toEqual({ ext: 'mp4', type: 'video/mp4' })
    expect(video(FILES.webm, 'video/webm')).toEqual({ ext: 'webm', type: 'video/webm' })
    expect(video(FILES.mov, 'video/quicktime')).toEqual({ ext: 'mov', type: 'video/quicktime' })
    expect(video(FILES.oldMov, 'video/quicktime')).toEqual({ ext: 'mov', type: 'video/quicktime' })
  })

  it('refuses a type outside the list, names every object inherits included', () => {
    for (const type of ['', 'text/html', 'image/svg+xml', 'video/ogg', 'VIDEO/MP4', 'video/mp4; charset=utf-8', 'application/octet-stream', ...INHERITED]) {
      expect(video(FILES.mp4, type)).toBe('type')
    }
  })

  it('refuses a file whose first bytes are not the format it states', () => {
    for (const bytes of [FILES.html, FILES.svg, FILES.utf16, FILES.empty, FILES.mp3, FILES.wav, FILES.avi]) {
      for (const f of VIDEO_FORMATS) expect(video(bytes, f.type)).toBe('content')
    }
    expect(video(FILES.webm, 'video/mp4')).toBe('content')
    expect(video(FILES.mp4, 'video/webm')).toBe('content')
    expect(video(FILES.oldMov, 'video/mp4')).toBe('content')
    expect(video(file([0, 0, 0, 32], 'ftyp').slice(0, 7), 'video/mp4')).toBe('content')
  })
})

describe('audio uploads', () => {
  it('stores real MP3, M4A, OGG and WAV files under the format\'s own type, whichever name the browser sent for it', () => {
    expect(audio(FILES.mp3Tagged, 'audio/mpeg')).toEqual({ ext: 'mp3', type: 'audio/mpeg' })
    expect(audio(FILES.mp3, 'audio/mp3')).toEqual({ ext: 'mp3', type: 'audio/mpeg' })
    expect(audio(FILES.mp3Mpeg2, 'audio/mpeg')).toEqual({ ext: 'mp3', type: 'audio/mpeg' })
    expect(audio(FILES.m4a, 'audio/x-m4a')).toEqual({ ext: 'm4a', type: 'audio/mp4' })
    expect(audio(FILES.m4a, 'audio/mp4')).toEqual({ ext: 'm4a', type: 'audio/mp4' })
    expect(audio(FILES.ogg, 'application/ogg')).toEqual({ ext: 'ogg', type: 'audio/ogg' })
    expect(audio(FILES.wav, 'audio/vnd.wave')).toEqual({ ext: 'wav', type: 'audio/wav' })
    for (const f of AUDIO_FORMATS) for (const sent of f.sent) expect(audioFormat(sent)).toBe(f)
  })

  it('recognises a file sent without a usable type by its extension', () => {
    expect(audio(FILES.mp3, '', 'Morning prayer.MP3')).toEqual({ ext: 'mp3', type: 'audio/mpeg' })
    expect(audio(FILES.wav, 'application/octet-stream', 'take.2.wav')).toEqual({ ext: 'wav', type: 'audio/wav' })
    expect(audio(FILES.ogg, '', 'prayer.ogg')).toEqual({ ext: 'ogg', type: 'audio/ogg' })
    // A stated type wins over the name.
    expect(audio(FILES.mp3, 'image/png', 'prayer.mp3')).toBe('type')
    expect(audio(FILES.mp3, 'video/mp4', 'prayer.mp3')).toBe('type')
  })

  it('refuses a type or an extension outside the list, names every object inherits included', () => {
    for (const name of ['', 'prayer', 'prayer.txt', 'prayer.html', 'prayer.mp3.exe', ...INHERITED, ...INHERITED.map(n => `prayer.${n}`)]) {
      expect(audio(FILES.mp3, '', name)).toBe('type')
      expect(audio(FILES.mp3, 'application/octet-stream', name)).toBe('type')
    }
    for (const type of ['text/html', 'audio/aac', 'AUDIO/MPEG', ...INHERITED]) expect(audio(FILES.mp3, type, 'prayer.mp3')).toBe('type')
  })

  it('refuses a file whose first bytes are not the format it states', () => {
    for (const bytes of [FILES.html, FILES.svg, FILES.utf16, FILES.empty, FILES.avi, FILES.webm]) {
      for (const f of AUDIO_FORMATS) {
        expect(audio(bytes, f.type)).toBe('content')
        expect(audio(bytes, '', `prayer.${f.ext}`)).toBe('content')
      }
    }
    expect(audio(FILES.wav, 'audio/mpeg')).toBe('content')
    expect(audio(FILES.mp3, 'audio/wav')).toBe('content')
    expect(audio(FILES.ogg, 'audio/mp4')).toBe('content')
    // Frame sync alone is not enough: Layer I, a reserved version, bitrate or sample rate.
    for (const header of [[0xFF, 0xFF, 0x90, 0x64], [0xFF, 0xEB, 0x90, 0x64], [0xFF, 0xFB, 0xF0, 0x64], [0xFF, 0xFB, 0x9C, 0x64], [0xFF, 0xFB]]) {
      expect(audio(file(header), 'audio/mpeg')).toBe('content')
    }
  })
})
