<script setup lang="ts">
// A site page that is a single card, like the pages emailed links open: the
// card's title is the page heading and its body is padded for text and buttons.
defineProps<{ title: string, titleId: string, centered?: boolean }>()
</script>

<template>
  <div class="max-w-lg mx-auto px-4 py-12 sm:py-16">
    <SectionCard :title="title" :title-id="titleId" :level="1" :centered="centered">
      <div class="space-y-4 py-5">
        <slot />
      </div>
      <template v-if="$slots.footer" #footer>
        <slot name="footer" />
      </template>
    </SectionCard>
    <div v-if="$slots.after" class="mt-4">
      <slot name="after" />
    </div>
  </div>
</template>
