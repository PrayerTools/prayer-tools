<script setup lang="ts">
// One condition of a list, read as part of a sentence: "who prayed in the
// last [30] days", with the condition's settings inline.
import type { ListCondition } from '../../lib/types'
import type { MarketingConditionDef } from '../utils/marketing-ui'

const props = defineProps<{ condition: ListCondition, defs: MarketingConditionDef[], disabled?: boolean }>()
const emit = defineEmits<{ update: [condition: ListCondition], remove: [] }>()

const def = computed(() => props.defs.find(d => d.key === props.condition.key))

// The condition picker, grouped as the host groups them.
const choices = computed(() => {
  const groups = new Map<string, { label: string, value: string }[]>()
  for (const d of props.defs) {
    const g = d.group ?? 'People'
    if (!groups.has(g)) groups.set(g, [])
    groups.get(g)!.push({ label: d.label.replace(/\{\w+\}/g, '…'), value: d.key })
  }
  return [...groups].map(([label, items]) => [{ type: 'label' as const, label }, ...items])
})

const pieces = computed(() => (def.value?.label ?? '').split(/(\{\w+\})/).filter(Boolean).map((p) => {
  const m = /^\{(\w+)\}$/.exec(p)
  return m ? { param: def.value!.params.find(x => x.key === m[1]) ?? null, text: '' } : { param: null, text: p }
}))

function setKey(key: string) {
  const d = props.defs.find(x => x.key === key)
  const params: Record<string, unknown> = {}
  for (const p of d?.params ?? []) if (p.default !== undefined) params[p.key] = p.default
  emit('update', { ...props.condition, key, params })
}

function setParam(key: string, value: unknown) {
  emit('update', { ...props.condition, params: { ...props.condition.params, [key]: value } })
}

const notItems = [{ label: 'who', value: 'is' }, { label: 'but not those who', value: 'not' }]
</script>

<template>
  <div class="flex flex-wrap items-center gap-2 rounded-md border border-(--ui-border) bg-(--ui-bg-elevated)/50 px-3 py-2 text-sm">
    <USelect
      :model-value="props.condition.not ? 'not' : 'is'"
      :items="notItems"
      size="sm"
      variant="ghost"
      class="w-auto"
      :disabled="props.disabled"
      @update:model-value="emit('update', { ...props.condition, not: $event === 'not' || undefined })"
    />
    <USelect
      v-if="!def"
      :model-value="props.condition.key || undefined"
      :items="choices"
      placeholder="Choose a condition"
      size="sm"
      class="min-w-56"
      :disabled="props.disabled"
      @update:model-value="setKey(String($event))"
    />
    <template v-else>
      <template
        v-for="(p, i) in pieces"
        :key="i"
      >
        <span v-if="!p.param">{{ p.text }}</span>
        <USelect
          v-else-if="p.param.type === 'choice' && p.param.options?.length"
          :model-value="(props.condition.params[p.param.key] as string) || undefined"
          :items="p.param.options"
          :placeholder="p.param.label"
          size="sm"
          class="min-w-40"
          :disabled="props.disabled"
          @update:model-value="setParam(p.param.key, $event)"
        />
        <USelectMenu
          v-else-if="p.param.type === 'choices' && p.param.options?.length"
          :model-value="(props.condition.params[p.param.key] as string[]) ?? []"
          :items="p.param.options"
          value-key="value"
          multiple
          :placeholder="p.param.label"
          size="sm"
          class="min-w-48"
          :disabled="props.disabled"
          @update:model-value="setParam(p.param.key, $event)"
        />
        <UInputNumber
          v-else-if="p.param.type === 'number'"
          :model-value="Number(props.condition.params[p.param.key] ?? p.param.default ?? 0)"
          :min="p.param.min"
          :max="p.param.max"
          size="sm"
          class="w-28"
          :disabled="props.disabled"
          @update:model-value="setParam(p.param.key, $event)"
        />
        <UInput
          v-else-if="p.param.type === 'date'"
          :model-value="String(props.condition.params[p.param.key] ?? '')"
          type="date"
          size="sm"
          class="w-40"
          :disabled="props.disabled"
          @update:model-value="setParam(p.param.key, $event)"
        />
        <span
          v-else-if="p.param.type === 'choice' || p.param.type === 'choices'"
          class="text-(--ui-text-muted)"
        >(none yet)</span>
        <UInput
          v-else
          :model-value="String(props.condition.params[p.param.key] ?? '')"
          :placeholder="p.param.label"
          size="sm"
          class="w-40"
          :disabled="props.disabled"
          @update:model-value="setParam(p.param.key, $event)"
        />
      </template>
      <UButton
        icon="i-lucide-replace"
        color="neutral"
        variant="ghost"
        size="xs"
        aria-label="Choose another condition"
        :disabled="props.disabled"
        @click="emit('update', { type: 'condition', key: '', params: {}, not: props.condition.not })"
      />
    </template>
    <UButton
      icon="i-lucide-x"
      color="neutral"
      variant="ghost"
      size="xs"
      class="ms-auto"
      aria-label="Remove this condition"
      :disabled="props.disabled"
      @click="emit('remove')"
    />
  </div>
</template>
