<script setup lang="ts">
// One saved list: its name and rules (edited as one form), who it reaches
// now, and the emails waiting to use it.
import type { ListDefinition, ListGroup } from '../../../../lib/types'
import { marketingDate, marketingEmptyList, marketingErrorMessage, marketingPruneRules, type MarketingConditionDef, type MarketingPurpose } from '../../../utils/marketing-ui'

definePageMeta({ middleware: 'auth' })

interface Person { contactId: string | null, address: string, firstName: string | null, language: string }
interface UsedBy { id: string, status: string, scheduled_at: string | null, subject: string }

const route = useRoute()
const toast = useToast()
const confirmAction = useConfirm()
const id = computed(() => String(route.params.id))
const isNew = computed(() => id.value === 'new')

const defs = ref<MarketingConditionDef[]>([])
const purposes = ref<MarketingPurpose[]>([])
const canSend = ref(false)
const name = ref('')
const def = ref<ListDefinition>(marketingEmptyList())
const saved = ref('')
const usedBy = ref<UsedBy[]>([])
const people = ref<Person[]>([])
const total = ref(0)
const offset = ref(0)
const PAGE = 50
const loading = ref(true)
const saving = ref(false)
const error = ref('')

useHead({ title: computed(() => name.value || (isNew.value ? 'New list' : 'List')) })

const state = computed(() => JSON.stringify({ name: name.value.trim(), purpose: def.value.purpose, rules: marketingPruneRules(def.value.rules) }))
const dirty = computed(() => !loading.value && state.value !== saved.value)
const ready = computed(() => !!name.value.trim() && !!def.value.purpose && marketingPruneRules(def.value.rules).rules.length > 0)

async function loadMembers() {
  if (isNew.value) return
  const res = await $fetch<{ total: number, people: Person[] }>(`/api/marketing/lists/${id.value}/members`, { query: { offset: offset.value, limit: PAGE } })
  total.value = res.total
  people.value = res.people
}

async function load() {
  loading.value = true
  try {
    const [conditions, meta] = await Promise.all([
      $fetch<{ conditions: MarketingConditionDef[], purposes: MarketingPurpose[] }>('/api/marketing/conditions'),
      $fetch<{ canSend: boolean }>('/api/marketing/meta')
    ])
    defs.value = conditions.conditions
    purposes.value = conditions.purposes
    canSend.value = meta.canSend
    if (isNew.value) {
      name.value = ''
      def.value = marketingEmptyList(purposes.value[0]?.value ?? '')
    } else {
      const res = await $fetch<{ list: { name: string, purpose: string, rules: ListGroup }, usedBy: UsedBy[] }>(`/api/marketing/lists/${id.value}`)
      name.value = res.list.name
      def.value = { purpose: res.list.purpose, rules: res.list.rules }
      usedBy.value = res.usedBy
      await loadMembers()
    }
  } catch (err) {
    error.value = marketingErrorMessage(err)
  } finally {
    loading.value = false
    saved.value = state.value
  }
}

onMounted(load)

async function save() {
  if (!ready.value) return
  saving.value = true
  try {
    const body = { name: name.value.trim(), purpose: def.value.purpose, rules: marketingPruneRules(def.value.rules) }
    if (isNew.value) {
      const res = await $fetch<{ id: string }>('/api/marketing/lists', { method: 'POST', body })
      saved.value = state.value
      await navigateTo(`/marketing/lists/${res.id}`, { replace: true })
      await load()
    } else {
      await $fetch(`/api/marketing/lists/${id.value}`, { method: 'PUT', body })
      saved.value = state.value
      offset.value = 0
      await loadMembers()
    }
    toast.add({ title: 'List saved', color: 'success' })
  } catch (err) {
    toast.add({ title: 'The list wasn\'t saved.', description: marketingErrorMessage(err), color: 'error' })
  } finally {
    saving.value = false
  }
}

async function discard() {
  await load()
}

useUnsavedGuard(() => dirty.value, () => {
  saved.value = state.value
})

async function remove() {
  if (!await confirmAction({ title: `Delete "${name.value}"?`, description: 'Emails that already went out keep a copy of its rules.', confirmLabel: 'Delete list', color: 'error' })) return
  try {
    await $fetch(`/api/marketing/lists/${id.value}`, { method: 'DELETE' })
    saved.value = state.value
    await navigateTo('/marketing/lists')
  } catch (err) {
    toast.add({ title: 'The list wasn\'t deleted.', description: marketingErrorMessage(err), color: 'error' })
  }
}

async function page(to: number) {
  offset.value = Math.max(0, to)
  await loadMembers()
}
</script>

<template>
  <div class="max-w-5xl mx-auto p-4 sm:p-6 space-y-6">
    <div class="flex items-center gap-2">
      <UButton
        icon="i-lucide-arrow-left"
        color="neutral"
        variant="ghost"
        to="/marketing/lists"
        aria-label="Back to lists"
      />
      <h1 class="text-2xl font-semibold">
        {{ isNew ? 'New list' : (name || 'List') }}
      </h1>
    </div>

    <UAlert
      v-if="error"
      color="error"
      variant="soft"
      :description="error"
    />

    <template v-if="!loading">
      <UCard>
        <template #header>
          <span class="font-medium">Who is on the list</span>
        </template>
        <div class="space-y-5">
          <UFormField label="Name">
            <UInput
              v-model="name"
              placeholder="e.g. Prayed in Ramadan 2026"
              class="w-full max-w-md"
              :disabled="!canSend"
            />
          </UFormField>
          <MarketingListBuilder
            v-model="def"
            :defs="defs"
            :purposes="purposes"
            :disabled="!canSend"
          />
        </div>
      </UCard>

      <SaveBar
        v-if="canSend"
        :dirty="dirty"
        :saving="saving"
        :disabled="!ready"
        @save="save"
        @discard="discard"
      />

      <UCard v-if="!isNew && usedBy.length">
        <template #header>
          <span class="font-medium">Emails waiting to use it <InfoTip text="These emails use the list's rules as they are when they start sending, so changes here reach them." /></span>
        </template>
        <ul class="space-y-1 text-sm">
          <li
            v-for="e in usedBy"
            :key="e.id"
          >
            <NuxtLink
              :to="`/marketing/${e.id}`"
              class="hover:underline"
            >
              {{ e.subject || 'Untitled email' }}
            </NuxtLink>
            <span class="text-(--ui-text-muted)"> · {{ e.status === 'scheduled' ? `scheduled for ${marketingDate(e.scheduled_at)}` : 'draft' }}</span>
          </li>
        </ul>
      </UCard>

      <UCard v-if="!isNew">
        <template #header>
          <span class="font-medium">{{ total.toLocaleString() }} {{ total === 1 ? 'person' : 'people' }} on the list now</span>
        </template>
        <UTable
          :data="people"
          :columns="[
            { accessorKey: 'address', header: 'Email' },
            { accessorKey: 'firstName', header: 'First name' },
            { accessorKey: 'language', header: 'Language' }
          ]"
          empty="Nobody matches the saved rules yet."
        />
        <template
          v-if="total > PAGE"
          #footer
        >
          <div class="flex items-center justify-between text-sm">
            <span class="text-(--ui-text-muted)">{{ offset + 1 }}–{{ Math.min(offset + PAGE, total) }} of {{ total.toLocaleString() }}</span>
            <div class="flex gap-2">
              <UButton
                label="Previous"
                color="neutral"
                variant="outline"
                size="sm"
                :disabled="offset === 0"
                @click="page(offset - PAGE)"
              />
              <UButton
                label="Next"
                color="neutral"
                variant="outline"
                size="sm"
                :disabled="offset + PAGE >= total"
                @click="page(offset + PAGE)"
              />
            </div>
          </div>
        </template>
      </UCard>

      <div
        v-if="!isNew && canSend"
        class="flex justify-end"
      >
        <UButton
          label="Delete list"
          icon="i-lucide-trash-2"
          color="error"
          variant="outline"
          @click="remove"
        />
      </div>
    </template>
  </div>
</template>
