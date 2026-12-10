<script setup lang="ts">
// The champion's reusable blocks, usable on any of their sites, and those
// shared with them. Images live in each site's image library; email templates
// under Site email → Templates.
definePageMeta({ middleware: 'auth', tenantExempt: true })

type Role = 'owner' | 'editor' | 'viewer'
interface Block { id: string, name: string, content: Record<string, any>, updated_at: string, role: Role, owner_name: string }

const toast = usePtToast()
const { data: blocks, refresh: refreshBlocks } = useFetch<{ blocks: Block[] }>('/api/pt/blocks', { key: 'pt-blocks' })

const view = ref<'mine' | 'shared'>('mine')
const viewItems = [{ label: 'Mine', value: 'mine' }, { label: 'Shared with me', value: 'shared' }]
const inView = (role: Role) => (view.value === 'mine') === (role === 'owner')
const shownBlocks = computed(() => (blocks.value?.blocks ?? []).filter(b => inView(b.role)))
const sharing = ref<{ endpoint: string, title: string } | null>(null)
function share(id: string, title: string) {
  sharing.value = { endpoint: `/api/pt/blocks/${id}/shares`, title }
}
function sharingClosed(open: boolean) {
  if (open) return
  sharing.value = null
  refreshBlocks()
}

const block = reactive({ open: false, id: null as string | null, name: '', content: null as Record<string, any> | null })
function editBlock(b?: Block) {
  Object.assign(block, { open: true, id: b?.id ?? null, name: b?.name ?? '', content: b?.content ?? null })
}
async function saveBlock() {
  try {
    if (block.id) await $fetch(`/api/pt/blocks/${block.id}`, { method: 'PATCH', body: { name: block.name, content: block.content } })
    else await $fetch('/api/pt/blocks', { method: 'POST', body: { name: block.name, content: block.content } })
    block.open = false
    await refreshBlocks()
  } catch (err) {
    toast.fail(err)
  }
}
async function deleteBlock(id: string) {
  await $fetch(`/api/pt/blocks/${id}`, { method: 'DELETE' })
  await refreshBlocks()
}
</script>

<template>
  <div class="max-w-5xl mx-auto space-y-8">
    <PtLibraryTabs />
    <div>
      <h1 class="text-2xl font-semibold">
        My blocks
      </h1>
      <p class="text-sm text-(--ui-text-muted)">
        Yours to reuse on any of your sites. Using one on a site makes a copy there.
      </p>
    </div>
    <UTabs
      v-model="view"
      :items="viewItems"
      :content="false"
      size="sm"
      class="w-fit"
    />

    <section class="space-y-3">
      <div class="flex items-center justify-between">
        <h2 class="font-semibold">
          Reusable blocks
        </h2>
        <UButton
          v-if="view === 'mine'"
          icon="i-lucide-plus"
          label="New block"
          variant="soft"
          @click="editBlock()"
        />
      </div>
      <p
        v-if="view === 'shared' && !shownBlocks.length"
        class="text-sm text-(--ui-text-muted)"
      >
        No blocks shared with you.
      </p>
      <UCard
        v-for="b in shownBlocks"
        :key="b.id"
      >
        <div class="flex items-start justify-between gap-3">
          <div class="min-w-0">
            <p class="font-medium">
              {{ b.name }}
            </p>
            <p
              v-if="b.role !== 'owner'"
              class="text-xs text-(--ui-text-muted)"
            >
              From {{ b.owner_name }} · {{ b.role === 'editor' ? 'Can edit' : 'Can view' }}
            </p>
            <PtContentView
              :doc="b.content"
              class="text-sm line-clamp-3"
            />
          </div>
          <div class="flex gap-1">
            <UButton
              size="xs"
              variant="ghost"
              color="neutral"
              :label="b.role === 'owner' ? 'Share' : 'Sharing'"
              @click="share(b.id, b.name)"
            />
            <UButton
              v-if="b.role !== 'viewer'"
              size="xs"
              variant="ghost"
              label="Edit"
              @click="editBlock(b)"
            />
            <UButton
              v-if="b.role === 'owner'"
              size="xs"
              variant="ghost"
              color="error"
              label="Delete"
              @click="deleteBlock(b.id)"
            />
          </div>
        </div>
      </UCard>
    </section>

    <ShareDialog
      :open="!!sharing"
      :endpoint="sharing?.endpoint ?? ''"
      :title="sharing?.title"
      @update:open="sharingClosed"
    />

    <UModal
      v-model:open="block.open"
      :title="block.id ? 'Edit block' : 'New block'"
      :ui="{ content: 'max-w-3xl' }"
    >
      <template #body>
        <div class="space-y-3">
          <UFormField label="Name">
            <UInput
              v-model="block.name"
              class="w-full"
            />
          </UFormField>
          <PtRichEditor
            v-model="block.content"
            placeholders
          />
        </div>
      </template>
      <template #footer>
        <div class="flex justify-end w-full">
          <UButton
            label="Save"
            :disabled="!block.name.trim()"
            @click="saveBlock"
          />
        </div>
      </template>
    </UModal>
  </div>
</template>
