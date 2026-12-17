<script setup lang="ts">
// Builds a list as a sentence, "People opted in to [News] who match [all of
// these]: …", with the live count of who it reaches.
import type { ListDefinition } from '../../lib/types'
import { marketingErrorMessage, marketingPruneRules, type MarketingConditionDef, type MarketingPurpose } from '../utils/marketing-ui'

const props = defineProps<{ defs: MarketingConditionDef[], purposes: MarketingPurpose[], disabled?: boolean }>()
const model = defineModel<ListDefinition>({ required: true })

const count = ref<{ count: number, notConsented: number, suppressed: number } | null>(null)
const counting = ref(false)
const countError = ref('')

let timer: ReturnType<typeof setTimeout> | undefined
let request = 0
async function recount() {
  const def = { purpose: model.value.purpose, rules: marketingPruneRules(model.value.rules) }
  if (!def.purpose) {
    count.value = null
    return
  }
  const mine = ++request
  counting.value = true
  try {
    const res = await $fetch<{ count: number, notConsented: number, suppressed: number }>('/api/marketing/lists/count', { method: 'POST', body: def })
    if (mine === request) {
      count.value = res
      countError.value = ''
    }
  } catch (err) {
    if (mine === request) countError.value = marketingErrorMessage(err)
  } finally {
    if (mine === request) counting.value = false
  }
}
watch(model, () => {
  clearTimeout(timer)
  timer = setTimeout(recount, 400)
}, { deep: true, immediate: true })
onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <div class="space-y-3">
    <div class="flex flex-wrap items-center gap-2 text-sm">
      <span>People opted in to</span>
      <USelect
        :model-value="model.purpose || undefined"
        :items="props.purposes"
        placeholder="Choose consent"
        size="sm"
        class="min-w-48"
        :disabled="props.disabled"
        @update:model-value="model = { ...model, purpose: String($event) }"
      />
      <InfoTip text="Everyone on the list must have agreed to this kind of email. The rules below only narrow who gets it; the unsubscribe link takes people off this consent." />
    </div>
    <MarketingRuleGroup
      :group="model.rules"
      :defs="props.defs"
      :disabled="props.disabled"
      @update="model = { ...model, rules: $event }"
    />
    <p
      class="text-sm"
      :class="countError ? 'text-(--ui-error)' : ''"
    >
      <template v-if="countError">
        {{ countError }}
      </template>
      <template v-else-if="count">
        <span class="font-medium">{{ count.count.toLocaleString() }} {{ count.count === 1 ? 'person' : 'people' }}</span>
        <span
          v-if="count.notConsented || count.suppressed"
          class="text-(--ui-text-muted)"
        > · {{ (count.notConsented + count.suppressed).toLocaleString() }} more match but haven't agreed or can't be emailed</span>
        <UIcon
          v-if="counting"
          name="i-lucide-loader-circle"
          class="ms-2 size-4 animate-spin align-middle text-(--ui-text-muted)"
        />
      </template>
      <span
        v-else
        class="text-(--ui-text-muted)"
      >Choose the consent to see who the list reaches.</span>
    </p>
  </div>
</template>
