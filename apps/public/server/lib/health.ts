// Health routes answer on every host, before a request's host is classified.
export const HEALTH_PATHS = ['/_health/live', '/_health/ready']

export function isHealthPath(pathname: string): boolean {
  return HEALTH_PATHS.includes(pathname)
}

// Rejects when `promise` hasn't settled within `ms`, so a check never hangs.
export function within<T>(promise: Promise<T>, ms: number): Promise<T> {
  let timer: ReturnType<typeof setTimeout>
  const timeout = new Promise<never>((_, reject) => {
    timer = setTimeout(() => reject(new Error('timed out')), ms)
  })
  return Promise.race([promise, timeout]).finally(() => clearTimeout(timer))
}
