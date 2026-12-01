// Reads one value from the process env, else from the repo-root .env (the file
// compose.yaml and the test setup share; see .env.example).
import { existsSync, readFileSync } from 'node:fs'
import * as path from 'node:path'

export function rootEnv(key: string): string | undefined {
  if (process.env[key]) return process.env[key]
  const file = path.resolve(import.meta.dirname, '../.env')
  if (!existsSync(file)) return undefined
  const line = readFileSync(file, 'utf8').split('\n').find(l => l.startsWith(`${key}=`))
  return line?.slice(key.length + 1).trim() || undefined
}
