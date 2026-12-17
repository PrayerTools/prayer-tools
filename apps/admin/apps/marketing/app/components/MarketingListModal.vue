<script setup lang="ts">
// Builds or changes a list for one email, with "Save as list" to keep it for
// other emails.
import type { ListDefinition } from '../../lib/types'
import { marketingErrorMessage, marketingPruneRules, type MarketingConditionDef, type MarketingPurpose } from '../utils/marketing-ui'

const props = defineProps<{ defs: MarketingConditionDef[], purposes: MarketingPurpose[], initial: ListDefinition | null }>()
const open = defineModel<boolean>('open', { required: true })
const emit = defineEmits<{ use: [def: ListDefinition], saved: [key: string] }>()

const toast = useToast()
const def = ref<ListDefinition>(props.initial ?? { purpose: '', rules: { type: 'group', match: 'all', rules: [] } })
const naming = ref(false)
const name = ref('')
const saving = ref(false)

watch(open, (o) => {
  if (!o) return
  def.value = structuredClone(toRaw(props.initial)) ?? { purpose: props.purposes[0]?.value ?? '', rules: { type: 'group', match: 'all', rules: [{ type: 'condition', key: '', params: {} }] } }
  naming.value = false
  name.value = ''
}, { immediate: true })

const pruned = computed<ListDefinition>(() => ({ purpose: def.value.purpose, rules: marketingPruneRules(def.value.rules) }))
const ready = computed(() => !!pruned.value.purpose && pruned.value.rules.rules.length > 0)

function use() {
  emit('use', pruned.value)
  open.value = false
}

async function save() {
  if (!name.value.trim()) return
  saving.value = true
  try {
    const res = await $fetch<{ id: string }>('/api/marketing/lists', { method: 'POST', body: { name: name.value.trim(), ...pruned.value } })
    toast.add({ title: `Saved "${name.value.trim()}"`, color: 'success' })
    emit('saved', `list:${res.id}`)
    open.value = false
  } catch (err) {
    toast.add({ title: 'The list wasn\'t saved.', description: marketingErrorMessage(err), color: 'error' })
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <UModal
    v-model:open="open"
    :title="props.initial ? 'Change this list' : 'Build a list'"
    :ui="{ content: 'sm:max-w-3xl' }"
  >
    <template #body>
      <div class="space-y-5">
        <MarketingListBuilder
          v-model="def"
          :defs="props.defs"
          :purposes="props.purposes"
        />
        <UFormField
          v-if="naming"
          label="List name"
        >
          <UInput
            v-model="name"
            placeholder="e.g. Prayed in Ramadan 2026"
            class="w-full"
            autofocus
            @keydown.enter.prevent="save"
          />
        </UFormField>
      </div>
    </template>
    <template #footer>
      <div class="flex w-full flex-wrap justify-end gap-2">
        <UButton
          label="Cancel"
          color="neutral"
          variant="ghost"
          @click="open = false"
        />
        <UButton
          v-if="!naming"
          label="Save as list…"
          color="neutral"
          variant="outline"
          :disabled="!ready"
          @click="naming = true"
        />
        <UButton
          v-else
          label="Save list and use it"
          color="neutral"
          variant="outline"
          :loading="saving"
          :disabled="!ready || !name.trim()"
          @click="save"
        />
        <UButton
          label="Use in this email"
          :disabled="!ready"
          @click="use"
        />
      </div>
    </template>
  </UModal>
</template>
