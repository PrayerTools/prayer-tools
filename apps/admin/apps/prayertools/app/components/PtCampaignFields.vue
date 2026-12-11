<script setup lang="ts">
// A campaign's answers, edited the same way wherever a campaign is created or
// changed: the template (`withTemplate`), name, setup answers, place, its
// wording in each language (`withPlaceWording`), people group (`withPeopleGroup`)
// and timezone.
// The draft comes from usePtCampaignDraft; choosing a template emits `choose`
// for its chooseTemplate, and one of the champion's own (`withPersonal`)
// `choosePersonal` for its choosePersonalTemplate. A blank campaign whose name
// or dates point to Ramadan is offered the Ramadan template. With `withTemplate`
// the other answers show once a template is chosen.
import { offeredTemplates, overlapsRamadan, suggestedStartDate } from '@prayertools/shared/setup'
import { todayIn } from '@prayertools/shared/dates'
import type { PtCampaignDraft, PtPersonalTemplateOption } from '../composables/usePtCampaignDraft'
import { PT_PEOPLE_GROUP_HELP, ptTitleLengthHelp } from '../utils/pt-campaign-ui'

const props = withDefaults(defineProps<{
  withTemplate?: boolean
  withPersonal?: boolean
  withPlaceWording?: boolean
  withPeopleGroup?: boolean
  withCadence?: boolean
  withLength?: boolean
  lockTemplate?: boolean
  dated?: boolean
  languages?: string[]
  disabled?: boolean
}>(), { withTemplate: false, withPersonal: false, withPlaceWording: false, withPeopleGroup: false, withCadence: true, withLength: true, lockTemplate: false, dated: false, languages: () => [], disabled: false })
const draft = defineModel<PtCampaignDraft>({ required: true })
const emit = defineEmits<{ choose: [key: string], choosePersonal: [template: PtPersonalTemplateOption] }>()

const showFields = computed(() => !props.withTemplate || draft.value.templateChosen || offeredTemplates(todayIn(draft.value.timezone)).length <= 1)
const keepBlank = ref(false)
const ramadanStart = computed(() => offeredTemplates(todayIn(draft.value.timezone)).includes('ramadan') ? suggestedStartDate('ramadan', todayIn(draft.value.timezone)) : null)
const looksLikeRamadan = computed(() => {
  const d = draft.value
  if (!props.withTemplate || keepBlank.value || !ramadanStart.value || d.templateKey !== 'generic' || d.personalTemplateId) return false
  const { start_mode, end_mode, start_date, end_date } = d.setup
  return /ramadan|ramazan|ramadhan|رمضان/i.test(d.name) || (start_mode === 'date' && end_mode === 'date' && !!start_date && !!end_date && overlapsRamadan(start_date, end_date))
})
</script>

<template>
  <fieldset
    :disabled="disabled"
    class="divide-y divide-(--ui-border-accented)"
  >
    <PtTemplateChoice
      v-if="withTemplate"
      v-model="draft.templateKey"
      v-model:personal="draft.personalTemplateId"
      :timezone="draft.timezone"
      :with-personal="withPersonal"
      :chosen="draft.templateChosen"
      class="py-6 first:pt-0"
      @choose="(k: string) => emit('choose', k)"
      @choose-personal="(t: PtPersonalTemplateOption) => emit('choosePersonal', t)"
    />
    <template v-if="showFields">
      <UFormField
        :ui="{ label: 'text-base font-semibold' }"
        class="py-6 first:pt-0"
        required
        :help="ptTitleLengthHelp(draft.name)"
      >
        <template #label>
          Campaign name <InfoTip text="Shown on the site and in emails, e.g. “Ramadan 2027”." />
        </template>
        <UInput
          v-model="draft.name"
          class="w-full"
        />
        <UAlert
          v-if="looksLikeRamadan"
          color="primary"
          variant="subtle"
          icon="i-lucide-lightbulb"
          title="This sounds like a Ramadan campaign"
          :description="`The Ramadan template sets the dates for Ramadan ${ramadanStart!.slice(0, 4)} and suggests Ramadan libraries.`"
          :actions="[{ label: 'Use the Ramadan template', onClick: () => emit('choose', 'ramadan') }, { label: 'Keep it blank', color: 'neutral', variant: 'outline', onClick: () => (keepBlank = true) }]"
          class="mt-3"
        />
      </UFormField>
      <slot name="after-name" />
      <PtSetupForm
        v-model="draft.setup"
        :template-key="draft.templateKey"
        :lock-template="lockTemplate"
        :with-cadence="withCadence"
        :with-length="withLength"
        :dated="dated"
        class="py-6"
      />
      <UFormField
        :ui="{ label: 'text-base font-semibold' }"
        class="py-6"
      >
        <template #label>
          Location (optional) <InfoTip text="Where the people you pray for are. Its name fills {place} in prayer content." />
        </template>
        <PtLocationSearch v-model="draft.location" />
      </UFormField>
      <UFormField
        v-if="withPlaceWording && draft.location"
        :ui="{ label: 'text-base font-semibold' }"
        class="py-6"
      >
        <template #label>
          How your place is written <InfoTip text="Its name in each language, and how to say “in” and “of” it. Libraries use these to name your place." />
        </template>
        <PtPlaceWording
          v-model="draft.placeWording"
          :place-name="draft.location.name"
          :languages="languages"
          :disabled="disabled"
        />
      </UFormField>
      <UFormField
        v-if="withPeopleGroup"
        :ui="{ label: 'text-base font-semibold' }"
        class="py-6"
      >
        <template #label>
          People group (optional) <InfoTip :text="PT_PEOPLE_GROUP_HELP" />
        </template>
        <UInput
          v-model="draft.peopleGroup"
          class="w-full"
        />
      </UFormField>
      <UFormField
        :ui="{ label: 'text-base font-semibold' }"
        class="py-6 last:pb-0"
      >
        <template #label>
          Timezone <InfoTip text="Campaign days begin at midnight in this timezone." />
        </template>
        <USelectMenu
          v-model="draft.timezone"
          :items="ptTimezones()"
          class="w-full sm:w-80"
        />
      </UFormField>
    </template>
  </fieldset>
</template>
