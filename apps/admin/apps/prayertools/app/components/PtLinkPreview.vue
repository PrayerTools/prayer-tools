<script setup lang="ts">
// How a page shows in search results and as a shared link: its title, the
// search and link-preview description, and the link image.
defineProps<{ title: string, description: string, image?: string, host: string, url: string, dir?: 'ltr' | 'rtl' }>()
</script>

<template>
  <div class="space-y-6 rounded-lg border border-(--ui-border) bg-(--ui-bg) p-5">
    <div class="space-y-2">
      <h3 class="text-sm font-medium text-(--ui-text-muted)">
        In search results
      </h3>
      <div
        class="space-y-0.5"
        :dir="dir"
      >
        <p
          class="text-xs text-(--ui-text-muted) truncate"
          dir="ltr"
        >
          {{ url }}
        </p>
        <p class="text-lg font-medium text-(--ui-text-highlighted) truncate">
          {{ title }}
        </p>
        <p
          class="text-sm line-clamp-2"
          :class="description ? '' : 'italic text-(--ui-text-dimmed)'"
        >
          {{ description || 'No description yet' }}
        </p>
      </div>
    </div>
    <div class="space-y-2">
      <h3 class="text-sm font-medium text-(--ui-text-muted)">
        When the link is shared
      </h3>
      <div
        class="max-w-sm overflow-hidden rounded-lg border border-(--ui-border) bg-(--ui-bg-elevated)"
        :dir="dir"
      >
        <img
          v-if="image"
          :src="image"
          alt=""
          class="w-full aspect-[1200/630] object-cover"
        >
        <div class="px-3 py-2 space-y-0.5">
          <p
            class="text-xs text-(--ui-text-dimmed) truncate"
            dir="ltr"
          >
            {{ host }}
          </p>
          <p class="font-semibold truncate">
            {{ title }}
          </p>
          <p
            v-if="description"
            class="text-sm text-(--ui-text-muted) line-clamp-2"
          >
            {{ description }}
          </p>
        </div>
      </div>
    </div>
  </div>
</template>
