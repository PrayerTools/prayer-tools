<script setup lang="ts">
import insight from '../../utils/insight.json'

defineProps<{ adminUrl: string, donateUrl: string }>()
useHead({ title: 'About · Prayer.Tools', meta: [{ name: 'description', content: 'Prayer.Tools: strategic prayer for multiplying obedient disciples. Who we are, what strategic prayer is, and what a disciple making movement is.' }] })

const STRATEGIC = [
  'Informing that every church multiplication movement in history has had extraordinary prayer',
  'Imparting best practices learned in “How to Start a World Changing Prayer Network”',
  'Promoting strategic prayer based on disciple making movement research',
  'Encouraging prayer movements to share brief prayer points, usually one to three lines long',
  'Envisioning Prayer.Tools network leaders to not only pray but also mobilize prayer through relationships and opportunities God provides',
  'Leveraging technology and social media’s potential for keeping prayer partners informed and updated',
  'Striving to neither under- nor over-estimate man’s role in disciple making movements',
  'Clarifying that Prayer.Tools is not a political agenda, rather an effort for sinners who have found forgiveness in Christ to share Good News with others',
  'Helping Prayer.Tools network leaders to understand there are security concerns when ministering among many of the remaining unreached and unengaged people groups, so never use names or details that will endanger people or projects'
]
const MOVEMENT = [
  'There is awareness that only God can start movements, but disciples can follow biblical principles to pray, plant and water the seeds that can lead to a book of Acts type multiplying movement.',
  'The focus is to make every follower of Christ a reproducing disciple rather than merely a convert.',
  'Patterns create frequent and regular accountability for both obeying what the Lord is speaking to each person and for them to pass it on to others in a loving environment. This requires a participative small-group approach.',
  'Each disciple is equipped in comprehensive ways (such as interpreting and applying Scripture, a well-rounded prayer life, functioning as a part of the larger Body of Christ, and responding well to persecution and suffering) in order that they might function not merely as consumers, but as active agents of Kingdom advance.',
  'Each disciple is given a vision both for reaching their relational network and for extending the Kingdom to the ends of the earth, with a prioritization on the darkest places (with a “no place left” mentality). They are equipped to be able to minister and partner with others in the Body of Christ in both of these environments.',
  'Reproducing churches are intentionally formed as a part of the multiplying disciples process. The intent is that disciples, churches, leaders and movements can multiply endlessly by the power of the Spirit.',
  'Emphasis is not on the specific model used (e.g. T4T, DBS, Zúme, 4 Fields) but on the underlying biblical principles of multiplying kingdom movements.'
]
const elements = insight[0]!.items.map(i => i.title)
</script>

<template>
  <PlatformPage title="About Prayer.Tools" :intro="['Strategic prayer for multiplying obedient disciples.']" :admin-url="adminUrl" :donate-url="donateUrl">
    <SectionCard title="Our story" title-id="about-story">
      <div class="space-y-4 py-5 text-stone-700">
        <p>God called a group of people to plant churches among an unreached people group in Tunisia, North Africa. As they began to pray, share the Gospel, and disciple those who responded, they realized they needed to find a way to go faster if they were going to reach this generation of people.</p>
        <p>They received training on Church Multiplication Movements (now often referred to as Disciple Making Movements) and learned that every Church Multiplication Movement in recorded history happened in the context of extraordinary prayer.</p>
        <p>As they began to pursue extraordinary prayer through Pray4Tunisia, people serving other <a href="https://joshuaproject.net" class="underline underline-offset-4">Unreached People Groups</a> asked them to share their experience. More people wanted to leverage today’s technology on behalf of other people groups. Thus, Prayer.Tools (formerly Pray4Movement) was born.</p>
      </div>
    </SectionCard>
    <SectionCard title="What we mean by strategic prayer" title-id="about-strategic">
      <ul class="list-disc space-y-3 py-5 ps-5 text-stone-700">
        <li v-for="s in STRATEGIC" :key="s">{{ s }}</li>
      </ul>
    </SectionCard>
    <div id="movement" class="scroll-mt-6">
      <SectionCard title="What is a disciple making movement?" title-id="about-movement">
        <ul class="list-disc space-y-3 py-5 ps-5 text-stone-700">
          <li v-for="s in MOVEMENT" :key="s">{{ s }}</li>
        </ul>
      </SectionCard>
    </div>
    <SectionCard title="10 universal elements in every church multiplication movement" title-id="about-elements">
      <div class="space-y-5 py-5 text-stone-700">
        <p>According to research done by David Garrison and the International Mission Board, there are 10 elements found in every church multiplication movement.</p>
        <ol class="list-decimal gap-x-8 space-y-2 ps-5 sm:columns-2">
          <li v-for="e in elements" :key="e">{{ e }}</li>
        </ol>
        <UButton to="/pray-with-amazing-insight" external size="lg" icon="i-lucide-book-open" label="Pray with amazing insight" />
      </div>
    </SectionCard>
  </PlatformPage>
</template>
