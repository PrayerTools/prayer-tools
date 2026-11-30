<script setup lang="ts">
// Copies text and confirms on the button itself: a tick and "Copied" for two seconds.
defineOptions({ inheritAttrs: false })

const props = defineProps<{ text: string, label?: string }>()
const attrs = useAttrs()
const toast = usePtToast()
const copied = ref(false)
let timer: ReturnType<typeof setTimeout> | undefined

const buttonAttrs = computed(() => copied.value ? { ...attrs, color: 'success' as const } : attrs)

async function copy() {
  try {
    await navigator.clipboard.writeText(props.text)
  } catch (err) {
    toast.fail(err, 'Could not copy')
    return
  }
  copied.value = true
  clearTimeout(timer)
  timer = setTimeout(() => {
    copied.value = false
  }, 2000)
}

onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <UButton
    v-bind="buttonAttrs"
    :icon="copied ? 'i-lucide-check' : 'i-lucide-copy'"
    :label="copied ? 'Copied' : label"
    @click="copy"
  />
  <span
    class="sr-only"
    aria-live="polite"
  >{{ copied ? 'Copied' : '' }}</span>
</template>
