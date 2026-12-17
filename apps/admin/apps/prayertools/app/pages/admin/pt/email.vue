<script setup lang="ts">
// Marketing email sent by campaign sites. Operators read what a site sent and
// can pause a site's email.
import type { TableRow } from '@nuxt/ui'

definePageMeta({ layout: 'admin', middleware: ['auth', 'admin'] })
useHead({ title: 'Site email' })

interface Row {
  id: string
  org_id: string
  site_name: string
  site_slug: string
  subject: string
  status: string
  paused_reason: string | null
  failed_reason: string | null
  scheduled_at: string | null
  started_at: string | null
  recipients: number
  sent: number
  unsubscribes: number
  email_paused_at: string | null
  email_builder_at: string | null
}

const toast = useToast()
const { data, refresh } = useFetch<{ emails: Row[] }>('/api/pt/admin/email', { key: 'pt-admin-email' })

const STATUS: Record<string, { label: string, color: 'neutral' | 'info' | 'warning' | 'success' | 'error' }> = {
  scheduled: { label: 'Scheduled', color: 'info' },
  sending: { label: 'Sending', color: 'info' },
  paused: { label: 'Paused', color: 'warning' },
  sent: { label: 'Sent', color: 'success' },
  cancelled: { label: 'Cancelled', color: 'neutral' },
  failed: { label: 'Failed', color: 'error' }
}
const PAUSED: Record<string, string> = {
  manual: 'Paused by the site.',
  complaint_rate: 'Paused itself: too many spam complaints this week.',
  unsubscribe_rate: 'Paused itself: too many unsubscribes this week.'
}

function rate(r: Row): string {
  return r.sent ? `${(r.unsubscribes / r.sent * 100).toFixed(1)}%` : '–'
}

const open = ref(false)
const current = ref<Row | null>(null)
const preview = ref<{ subject: string, html: string } | null>(null)
const pausing = ref(false)

async function show(_e: Event, row: TableRow<Row>) {
  current.value = row.original
  preview.value = null
  open.value = true
  try {
    preview.value = await $fetch(`/api/pt/admin/email/${row.original.id}`)
  } catch (err) {
    toast.add({ title: 'The email could not be shown.', description: err instanceof Error ? err.message : undefined, color: 'error' })
  }
}

const sitePaused = computed(() => !!current.value?.email_paused_at)
const siteBuilder = computed(() => !!current.value?.email_builder_at)
const switching = ref(false)

async function setBuilder(builder: boolean) {
  if (!current.value) return
  switching.value = true
  try {
    await $fetch(`/api/pt/admin/email/sites/${current.value.org_id}`, { method: 'POST', body: { builder } })
    await refresh()
    current.value = data.value?.emails.find(e => e.id === current.value!.id) ?? current.value
  } catch (err) {
    toast.add({ title: 'That didn\'t work.', description: err instanceof Error ? err.message : undefined, color: 'error' })
  } finally {
    switching.value = false
  }
}

async function setPaused(paused: boolean) {
  if (!current.value) return
  pausing.value = true
  try {
    await $fetch(`/api/pt/admin/email/sites/${current.value.org_id}`, { method: 'POST', body: { paused } })
    await refresh()
    current.value = data.value?.emails.find(e => e.id === current.value!.id) ?? current.value
    toast.add({ title: paused ? `Email from ${current.value.site_name} is paused.` : `Email from ${current.value.site_name} can go out again.`, color: 'success' })
  } catch (err) {
    toast.add({ title: 'That didn\'t work.', description: err instanceof Error ? err.message : undefined, color: 'error' })
  } finally {
    pausing.value = false
  }
}
</script>

<template>
  <div class="space-y-4">
    <h1 class="text-2xl font-semibold">
      Site email
    </h1>
    <UCard :ui="{ body: 'p-0 sm:p-0' }">
      <UTable
        :data="data?.emails ?? []"
        :columns="[
          { accessorKey: 'site_name', header: 'Site' },
          { accessorKey: 'subject', header: 'Subject' },
          { accessorKey: 'status', header: 'Status' },
          { accessorKey: 'sent', header: 'Sent' },
          { accessorKey: 'unsubscribes', header: 'Unsubscribed' },
          { accessorKey: 'started_at', header: 'When' }
        ]"
        empty="No site email yet."
        :on-select="show"
        class="cursor-pointer"
      >
        <template #site_name-cell="{ row }">
          <span class="font-medium">{{ row.original.site_name }}</span>
          <UBadge
            v-if="row.original.email_paused_at"
            label="Site paused"
            color="warning"
            variant="subtle"
            size="sm"
            class="ms-2"
          />
        </template>
        <template #status-cell="{ row }">
          <UBadge
            :label="STATUS[row.original.status]?.label ?? row.original.status"
            :color="STATUS[row.original.status]?.color ?? 'neutral'"
            variant="subtle"
          />
        </template>
        <template #sent-cell="{ row }">
          {{ row.original.sent }} / {{ row.original.recipients }}
        </template>
        <template #unsubscribes-cell="{ row }">
          {{ row.original.unsubscribes }} <span class="text-(--ui-text-muted)">({{ rate(row.original) }})</span>
        </template>
        <template #started_at-cell="{ row }">
          {{ ptFormatDate(row.original.started_at ?? row.original.scheduled_at, { dateStyle: 'short', timeStyle: 'short' }) }}
        </template>
      </UTable>
    </UCard>

    <USlideover
      v-model:open="open"
      :title="current?.subject || 'Email'"
      :ui="{ content: 'max-w-3xl' }"
    >
      <template #body>
        <div
          v-if="current"
          class="space-y-6"
        >
          <section class="space-y-1 text-sm">
            <p class="font-medium">
              {{ current.site_name }} <span class="text-(--ui-text-muted)">({{ current.site_slug }})</span>
            </p>
            <p>
              {{ STATUS[current.status]?.label ?? current.status }} · {{ current.sent }} of {{ current.recipients }} sent · {{ current.unsubscribes }} unsubscribed ({{ rate(current) }})
            </p>
            <p
              v-if="current.status === 'paused' && current.paused_reason"
              class="text-(--ui-text-muted)"
            >
              {{ PAUSED[current.paused_reason] ?? current.paused_reason }}
            </p>
          </section>

          <USeparator label="Email from this site" />
          <div class="flex items-center justify-between gap-4">
            <p class="text-sm">
              {{ sitePaused ? 'Paused: nothing goes out until you resume it.' : 'The site can send email.' }}
              <InfoTip text="Pausing holds this site's scheduled and sending emails and stops new ones being scheduled. The site's team sees that Prayer.Tools paused it." />
            </p>
            <UButton
              :label="sitePaused ? 'Resume email' : 'Pause email'"
              :color="sitePaused ? 'neutral' : 'warning'"
              :variant="sitePaused ? 'outline' : 'solid'"
              :loading="pausing"
              @click="setPaused(!sitePaused)"
            />
          </div>

          <div class="flex items-center justify-between gap-4">
            <p class="text-sm">
              Full email builder <InfoTip text="Campaign sites write email in the template editor, so it always carries the site's look. Turn this on for a site trusted with drag-and-drop designs. Emails already written keep their editor." />
            </p>
            <USwitch
              :model-value="siteBuilder"
              :loading="switching"
              aria-label="Full email builder"
              @update:model-value="setBuilder"
            />
          </div>

          <USeparator label="The email" />
          <iframe
            v-if="preview"
            :srcdoc="preview.html"
            title="Email preview"
            class="h-[70vh] w-full rounded-md border border-(--ui-border) bg-white"
          />
        </div>
      </template>
    </USlideover>
  </div>
</template>
