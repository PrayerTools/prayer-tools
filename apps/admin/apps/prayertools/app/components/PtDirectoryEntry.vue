<script setup lang="ts">
// A site's directory entry with its current campaign, for operators to approve, hide or unlist.
const props = defineProps<{ entry: PtDirectoryRow, showListing?: boolean }>()
const emit = defineEmits<{ set: [status: PtDirectoryAction] }>()
const { data: meta } = usePtMeta()

const facts = computed(() => {
  const c = props.entry.campaign
  const languages = { label: 'Languages', value: props.entry.languages.map(l => languageName(meta.value, l)).join(', ') }
  if (!c) return [languages]
  const goal = PT_LABELS.goal[c.goal]
  const target = c.goal_target === null ? null : c.goal === 'people' ? ptPlural(c.goal_target, 'person', 'people') : `${ptHours(c.goal_target)} a day`
  return [
    { label: 'Starts', value: c.start_date ? ptFormatDate(c.start_date) : PT_LABELS.startMode[c.start_mode] },
    { label: 'Ends', value: c.end_date ? ptFormatDate(c.end_date) : PT_LABELS.endMode[c.end_mode] },
    { label: 'Latest prayer content', value: c.content_until ? ptFormatDate(c.content_until) : c.content_entries ? ptPlural(c.content_entries, 'entry', 'entries') : 'None' },
    { label: 'People signed up', value: c.people.toLocaleString() },
    { label: 'Template', value: PT_LABELS.templateShort[c.template_key ?? 'generic'] ?? PT_LABELS.templateShort.generic },
    { label: 'Type', value: PT_LABELS.campaignType[c.type] },
    { label: 'Goal', value: target ? `${goal} (${target})` : goal },
    languages
  ]
})
</script>

<template>
  <li class="py-4 first:pt-0 last:pb-0 space-y-3">
    <div class="flex flex-wrap items-start justify-between gap-3">
      <div class="min-w-0">
        <div class="flex flex-wrap items-center gap-x-2 gap-y-1">
          <span class="font-medium">{{ entry.name }}</span>
          <UBadge
            :label="entry.campaign ? PT_LABELS.campaignStatus[entry.campaign.status] : 'No campaign'"
            :color="ptStatusColor(entry.campaign?.status ?? '')"
            variant="subtle"
            size="sm"
          />
          <ULink
            v-if="meta"
            :to="`${meta.siteScheme}://${entry.slug}.${meta.siteBaseHost}`"
            target="_blank"
            class="text-xs text-(--ui-text-muted) underline hover:text-(--ui-text)"
          >
            {{ entry.slug }}.{{ meta.siteBaseHost }}
          </ULink>
          <ULink
            :to="`/@${entry.slug}/site`"
            target="_blank"
            class="text-xs text-(--ui-text-muted) underline hover:text-(--ui-text)"
          >
            Site admin
          </ULink>
          <UBadge
            v-if="entry.edited_since_hidden"
            label="Updated since you hid it"
            color="info"
            variant="subtle"
            size="sm"
          />
        </div>
        <p
          v-if="entry.campaign && entry.campaign.name !== entry.name"
          class="text-sm"
        >
          {{ entry.campaign.name }}
        </p>
        <p
          v-if="entry.description"
          class="text-sm text-(--ui-text-muted)"
        >
          {{ entry.description }}
        </p>
        <p class="text-xs text-(--ui-text-muted)">
          Requested {{ ptFormatDate(entry.requested_at) }} · Last edited {{ ptFormatDate(entry.last_edited_at) }}
        </p>
      </div>
      <div class="flex flex-wrap items-center gap-2">
        <UBadge
          v-if="showListing"
          :label="entry.hidden ? 'Hidden until updated' : PT_LABELS.directoryStatus[entry.status]"
          :color="entry.hidden ? 'neutral' : ptStatusColor(entry.status)"
          variant="subtle"
        />
        <UButton
          v-if="entry.status !== 'listed'"
          size="sm"
          label="Approve"
          @click="emit('set', 'listed')"
        />
        <UButton
          v-if="!entry.hidden"
          size="sm"
          color="neutral"
          variant="soft"
          label="Hide until updated"
          @click="emit('set', 'hidden')"
        />
        <UButton
          v-if="entry.status !== 'unlisted'"
          size="sm"
          color="neutral"
          variant="soft"
          label="Unlist"
          @click="emit('set', 'unlisted')"
        />
      </div>
    </div>
    <dl class="grid grid-cols-2 lg:grid-cols-4 gap-x-6 gap-y-2 text-sm">
      <div
        v-for="f in facts"
        :key="f.label"
      >
        <dt class="text-xs text-(--ui-text-muted)">
          {{ f.label }}
        </dt>
        <dd>{{ f.value }}</dd>
      </div>
    </dl>
  </li>
</template>
