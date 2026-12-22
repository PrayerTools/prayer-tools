<script setup lang="ts">
// After a signup in a personal-start campaign replaced the prayer time the
// person had set in the app: which time they have now. `time` is HH:MM, from
// the signup's answer or the page's `kept` query; anything else shows nothing.
// `change` links to where the time can be changed.
import { formatTime } from '~/utils/commitment'

const props = defineProps<{ time: unknown, change?: string }>()
const { site } = useSite()
const { t } = useI18n()
const valid = computed(() => typeof props.time === 'string' && /^\d{2}:\d{2}$/.test(props.time) ? props.time : null)
</script>

<template>
  <UAlert
    v-if="valid"
    color="info"
    variant="soft"
    icon="i-lucide-clock"
    :title="t('signup.time_kept_title', { time: formatTime(valid, site.lang) })"
    :description="t('signup.time_kept_body')"
    :actions="change ? [{ label: t('signup.time_kept_change'), to: change, color: 'neutral', variant: 'outline' }] : undefined"
    role="status"
  />
</template>
