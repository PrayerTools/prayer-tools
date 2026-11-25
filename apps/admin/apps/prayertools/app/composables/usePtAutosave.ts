export type PtAutosaveStatus = 'idle' | 'saving' | 'saved' | 'error'

// Saves an editor's changes on its own. `state` returns what the editor saves,
// compared as JSON with what was last loaded or saved; until `reset()` first
// marks the loaded state, there is nothing to save. Changes are saved a moment
// after editing stops, one save at a time, and `flush()` saves any still
// waiting, as before moving on. Leaving the page saves them first and asks only
// when that fails; closing the browser tab with changes waiting asks first.
export function usePtAutosave(state: () => unknown, save: () => Promise<void>, opts: { enabled?: () => boolean, delay?: number } = {}) {
  const toast = usePtToast()
  const confirmAction = useConfirm()
  const enabled = opts.enabled ?? (() => true)
  const status = ref<PtAutosaveStatus>('idle')
  const error = ref<string | null>(null)
  const current = computed(() => JSON.stringify(state()))
  const saved = ref<string | null>(null)
  const dirty = computed(() => saved.value !== null && current.value !== saved.value)
  let timer: ReturnType<typeof setTimeout> | undefined
  let queue: Promise<boolean> = Promise.resolve(true)

  function reset() {
    clearTimeout(timer)
    saved.value = current.value
  }

  function run(): Promise<boolean> {
    queue = queue.then(async () => {
      if (!dirty.value || !enabled()) return true
      const snapshot = current.value
      status.value = 'saving'
      try {
        await save()
        saved.value = snapshot
        status.value = 'saved'
        error.value = null
        return true
      } catch (err) {
        status.value = 'error'
        error.value = ptErrorMessage(err)
        return false
      }
    })
    return queue
  }

  function schedule() {
    clearTimeout(timer)
    if (dirty.value && enabled()) timer = setTimeout(run, opts.delay ?? 1200)
  }
  watch(current, schedule)
  watch(() => enabled(), schedule)

  async function flush(): Promise<boolean> {
    clearTimeout(timer)
    const ok = await run()
    if (!ok) toast.fail(new Error(error.value ?? undefined))
    return ok
  }

  async function beforeLeave() {
    if (await flush()) return true
    return await confirmAction({
      title: 'Leave without saving?',
      description: 'Your latest changes could not be saved.',
      confirmLabel: 'Leave',
      color: 'error'
    })
  }
  onBeforeRouteLeave(beforeLeave)
  onBeforeRouteUpdate(beforeLeave)

  function onBeforeUnload(e: BeforeUnloadEvent) {
    if (dirty.value || status.value === 'saving') e.preventDefault()
  }
  onMounted(() => window.addEventListener('beforeunload', onBeforeUnload))
  onBeforeUnmount(() => {
    window.removeEventListener('beforeunload', onBeforeUnload)
    clearTimeout(timer)
    if (dirty.value && enabled()) void run()
  })

  return { status, error, dirty, reset, flush, retry: run }
}
