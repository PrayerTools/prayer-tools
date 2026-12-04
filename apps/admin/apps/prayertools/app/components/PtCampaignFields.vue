<script setup lang="ts">
// A campaign's answers, edited the same way wherever a campaign is created or
// changed: the template (`withTemplate`), name, setup answers, place, its
// wording in each language (`withPlaceWording`), people group (`withPeopleGroup`)
// and timezone.
// The draft comes from usePtCampaignDraft; choosing a template emits `choose`
// for its chooseTemplate, and one of the champion's own (`withPersonal`)
// `choosePersonal` for its choosePersonalTemplate. With a template choice, the
// other answers show once the campaign's purpose or a template is chosen.
import type { PtCampaignDraft, PtPersonalTemplateOption } from '../composables/usePtCampaignDraft'
import { PT_PEOPLE_GROUP_HELP } from '../utils/pt-campaign-ui'

withDefaults(defineProps<{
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
</script>

<template>
  <fieldset
    :disabled="disabled"
    class="divide-y divide-(--ui-border-accented)"
  >
    <PtTemplateChoice
      v-if="withTemplate"
      v-model="draft.templateKey"
      v-model:purpose="draft.purpose"
      v-model:personal="draft.personalTemplateId"
      :timezone="draft.timezone"
      :with-personal="withPersonal"
      class="py-6 first:pt-0"
      @choose="(k: string) => emit('choose', k)"
      @choose-personal="(t: PtPersonalTemplateOption) => emit('choosePersonal', t)"
    />
    <template v-if="!withTemplate || draft.purpose || draft.personalTemplateId">
      <UFormField
        :ui="{ label: 'text-base font-semibold' }"
        class="py-6 first:pt-0"
        required
      >
        <template #label>
          Campaign name <InfoTip text="Shown on the site and in emails, e.g. “Ramadan 2027”." />
        </template>
        <UInput
          v-model="draft.name"
          class="w-full"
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
          How your place is written <InfoTip text="Its name in each language, and how to say “in” and “of” it. Prayer guides use these to name your place." />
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
