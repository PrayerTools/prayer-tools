<script setup lang="ts">
// The buttons under an open PtLookEditor row: Save and Cancel.
defineProps<{ label: string, loading?: boolean }>()
const emit = defineEmits<{ primary: [], cancel: [] }>()
</script>

<template>
  <div class="flex justify-end gap-2">
    <UButton
      label="Cancel"
      variant="ghost"
      color="neutral"
      @click="emit('cancel')"
    />
    <UButton
      :label="label"
      :loading="loading"
      @click="emit('primary')"
    />
  </div>
</template>
