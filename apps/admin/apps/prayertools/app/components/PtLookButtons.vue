<script setup lang="ts">
// The buttons under an open PtLookEditor row: Save and Cancel, or in the setup
// wizard a single button that saves and moves on.
defineProps<{ label: string, loading?: boolean, guided?: boolean }>()
const emit = defineEmits<{ primary: [], cancel: [] }>()
</script>

<template>
  <div class="flex justify-end gap-2">
    <UButton
      v-if="!guided"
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
