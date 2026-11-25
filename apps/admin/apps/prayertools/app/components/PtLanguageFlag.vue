<script setup lang="ts">
// A language's flag, drawn as inline SVG. CSS-mode icons share one style rule per
// name, and a menu item reused while its icon loads can write another flag into it.
import { languageFlag } from '@prayertools/shared/languages'

defineProps<{ code: string }>()
</script>

<template>
  <UIcon
    :name="languageFlag(code)"
    mode="svg"
  />
</template>
