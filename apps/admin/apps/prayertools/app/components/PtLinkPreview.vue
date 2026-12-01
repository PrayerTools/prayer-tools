<script setup lang="ts">
// How a page shows in search results and as a link shared in a messaging app
// (on a phone, with the large and the small image layout): its title, the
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
        <InfoTip text="Messaging apps show the link's image wide above the text, or as a small square cut from the middle of the image." />
      </h3>
      <div class="mx-auto w-full max-w-[22rem] rounded-[2.5rem] border-[10px] border-neutral-900 dark:border-neutral-700 bg-neutral-900 dark:bg-neutral-700 shadow-lg overflow-hidden">
        <div class="flex justify-center bg-[#e5ddd5] dark:bg-neutral-800 pt-2">
          <span class="h-4 w-20 rounded-full bg-neutral-900 dark:bg-neutral-700" />
        </div>
        <div class="space-y-3 bg-[#e5ddd5] dark:bg-neutral-800 px-3 pt-4 pb-10">
          <div
            v-for="layout in (image ? ['large', 'small'] as const : ['large'] as const)"
            :key="layout"
            class="ms-auto max-w-[90%] rounded-lg bg-[#dcf8c6] dark:bg-emerald-900 text-neutral-900 dark:text-neutral-100 p-1.5 shadow-sm text-sm break-words"
            :dir="dir"
          >
            <div
              class="overflow-hidden rounded bg-black/5 dark:bg-black/20"
              :class="{ flex: layout === 'small' }"
            >
              <img
                v-if="image"
                :src="image"
                alt=""
                :class="layout === 'small' ? 'size-16 shrink-0 object-cover' : 'w-full aspect-[1200/630] object-cover'"
              >
              <div class="px-2 py-1.5 min-w-0">
                <p class="font-semibold truncate">
                  {{ title }}
                </p>
                <p
                  v-if="description"
                  class="text-xs opacity-70 line-clamp-2"
                >
                  {{ description }}
                </p>
                <p
                  class="text-xs opacity-60 truncate"
                  dir="ltr"
                >
                  {{ host }}
                </p>
              </div>
            </div>
            <p
              class="px-1 pt-1 text-xs text-sky-700 dark:text-sky-300 break-all"
              dir="ltr"
            >
              {{ url }}
            </p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
