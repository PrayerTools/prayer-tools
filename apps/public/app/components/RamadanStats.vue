<script setup lang="ts">
defineProps<{ title: string, stats: string[][] }>()
</script>

<template>
  <SectionCard :title="title" title-id="ramadan-stats">
    <template v-if="$slots.actions" #actions><slot name="actions" /></template>
    <dl class="grid gap-x-6 gap-y-5 py-5 sm:grid-cols-2">
      <div v-for="[label, value] in stats" :key="label">
        <dt class="text-sm text-stone-600">{{ label }}</dt>
        <dd class="mt-1 text-2xl font-semibold tracking-tight tabular-nums">{{ value }}</dd>
      </div>
    </dl>
  </SectionCard>
</template>
