<script setup lang="ts">
defineProps<{ years: number[], current: number }>()
</script>

<template>
  <nav aria-label="Ramadan by year" class="flex flex-wrap gap-2 pt-2">
    <UButton v-for="y in years" :key="y" :to="`/ramadan-${y}`" external :variant="y === current ? 'soft' : 'outline'" :color="y === current ? 'primary' : 'neutral'" :label="String(y)" :aria-current="y === current ? 'page' : undefined" class="min-h-11 px-4" />
  </nav>
</template>
