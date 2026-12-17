<script setup lang="ts">
// A group of a list's rules: all or any of its conditions and nested groups.
import type { ListGroup, ListRule } from '../../lib/types'
import type { MarketingConditionDef } from '../utils/marketing-ui'

const props = withDefaults(defineProps<{ group: ListGroup, defs: MarketingConditionDef[], depth?: number, disabled?: boolean }>(), { depth: 0, disabled: false })
const emit = defineEmits<{ update: [group: ListGroup], remove: [] }>()

const MAX_DEPTH = 3
const matchItems = [{ label: 'all of these', value: 'all' }, { label: 'any of these', value: 'any' }]

function setRule(i: number, rule: ListRule) {
  const rules = [...props.group.rules]
  rules[i] = rule
  emit('update', { ...props.group, rules })
}

function removeRule(i: number) {
  emit('update', { ...props.group, rules: props.group.rules.filter((_, j) => j !== i) })
}

function add(rule: ListRule) {
  emit('update', { ...props.group, rules: [...props.group.rules, rule] })
}
</script>

<template>
  <div
    class="space-y-2"
    :class="props.depth ? 'rounded-lg border border-dashed border-(--ui-border-accented) p-3' : ''"
  >
    <div class="flex flex-wrap items-center gap-2 text-sm">
      <USelect
        v-if="props.depth"
        :model-value="props.group.not ? 'not' : 'is'"
        :items="[{ label: 'who match', value: 'is' }, { label: 'but not those who match', value: 'not' }]"
        size="sm"
        variant="ghost"
        class="w-auto"
        :disabled="props.disabled"
        @update:model-value="emit('update', { ...props.group, not: $event === 'not' || undefined })"
      />
      <span v-else>Matching</span>
      <USelect
        :model-value="props.group.match"
        :items="matchItems"
        size="sm"
        class="w-auto"
        :disabled="props.disabled"
        @update:model-value="emit('update', { ...props.group, match: $event === 'any' ? 'any' : 'all' })"
      />
      <UButton
        v-if="props.depth"
        icon="i-lucide-x"
        color="neutral"
        variant="ghost"
        size="xs"
        class="ms-auto"
        aria-label="Remove this group"
        :disabled="props.disabled"
        @click="emit('remove')"
      />
    </div>
    <template
      v-for="(rule, i) in props.group.rules"
      :key="i"
    >
      <MarketingRuleGroup
        v-if="rule.type === 'group'"
        :group="rule"
        :defs="props.defs"
        :depth="props.depth + 1"
        :disabled="props.disabled"
        @update="setRule(i, $event)"
        @remove="removeRule(i)"
      />
      <MarketingRuleCondition
        v-else
        :condition="rule"
        :defs="props.defs"
        :disabled="props.disabled"
        @update="setRule(i, $event)"
        @remove="removeRule(i)"
      />
    </template>
    <div
      v-if="!props.disabled"
      class="flex gap-2"
    >
      <UButton
        label="Add condition"
        icon="i-lucide-plus"
        color="neutral"
        variant="ghost"
        size="sm"
        @click="add({ type: 'condition', key: '', params: {} })"
      />
      <UButton
        v-if="props.depth < MAX_DEPTH"
        label="Add group"
        icon="i-lucide-brackets"
        color="neutral"
        variant="ghost"
        size="sm"
        @click="add({ type: 'group', match: 'any', rules: [{ type: 'condition', key: '', params: {} }] })"
      />
    </div>
  </div>
</template>
