<script setup lang="ts">
// "Send a test": the org's testers, all ticked, in the language being edited.
import { marketingErrorMessage } from '../utils/marketing-ui'

interface Tester { id: string, name: string, address: string, self: boolean }

const props = defineProps<{ load: () => Promise<Tester[]>, send: (to: string[]) => Promise<string>, language: string }>()
const open = defineModel<boolean>('open', { required: true })

const toast = useToast()
const testers = ref<Tester[]>([])
const chosen = ref<string[]>([])
const loading = ref(false)
const sending = ref(false)

watch(open, async (o) => {
  if (!o) return
  loading.value = true
  try {
    testers.value = await props.load()
    chosen.value = testers.value.map(t => t.id)
  } catch (err) {
    toast.add({ title: 'Testers could not be loaded.', description: marketingErrorMessage(err), color: 'error' })
  } finally {
    loading.value = false
  }
})

function toggle(id: string, on: boolean | 'indeterminate') {
  chosen.value = on === true ? [...new Set([...chosen.value, id])] : chosen.value.filter(x => x !== id)
}

async function sendTest() {
  sending.value = true
  try {
    const to = await props.send(chosen.value)
    toast.add({ title: `Test sent to ${to}`, icon: 'i-lucide-send', color: 'success' })
    open.value = false
  } catch (err) {
    toast.add({ title: 'Test failed', description: marketingErrorMessage(err), color: 'error' })
  } finally {
    sending.value = false
  }
}
</script>

<template>
  <UModal
    v-model:open="open"
    title="Send a test"
  >
    <template #body>
      <div class="space-y-3">
        <p class="text-sm">
          The {{ props.language }} version goes to:
          <InfoTip text="Testers are your team and the contacts you tag “tester”. A test shows a test banner, and its unsubscribe link changes nothing." />
        </p>
        <div
          v-if="loading"
          class="space-y-2"
        >
          <USkeleton
            v-for="i in 3"
            :key="i"
            class="h-10 w-full"
          />
        </div>
        <div
          v-else
          class="divide-y divide-(--ui-border) rounded-md border border-(--ui-border)"
        >
          <label
            v-for="t in testers"
            :key="t.id"
            class="flex cursor-pointer items-center gap-3 px-3 py-2 text-sm"
          >
            <UCheckbox
              :model-value="chosen.includes(t.id)"
              @update:model-value="v => toggle(t.id, v)"
            />
            <UAvatar
              v-bind="userAvatarProps({ id: t.id, name: t.name, email: t.address })"
              size="sm"
            />
            <span class="min-w-0 flex-1">
              <span class="block truncate font-medium">{{ t.name }}<span
                v-if="t.self"
                class="font-normal text-(--ui-text-muted)"
              > (you)</span></span>
              <span class="block truncate text-xs text-(--ui-text-muted)">{{ t.address }}</span>
            </span>
          </label>
        </div>
      </div>
    </template>
    <template #footer>
      <div class="flex w-full justify-end gap-2">
        <UButton
          label="Cancel"
          color="neutral"
          variant="ghost"
          @click="open = false"
        />
        <UButton
          :label="chosen.length === 1 ? 'Send test' : `Send test to ${chosen.length}`"
          icon="i-lucide-send"
          :loading="sending"
          :disabled="!chosen.length"
          @click="sendTest"
        />
      </div>
    </template>
  </UModal>
</template>
