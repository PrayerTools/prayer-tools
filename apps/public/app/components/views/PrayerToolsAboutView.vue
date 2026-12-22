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
  <PlatformArticle title="About Prayer.Tools" :intro="['Strategic prayer for multiplying obedient disciples.']" :admin-url="adminUrl" :donate-url="donateUrl">
    <div class="space-y-20 sm:space-y-28">
      <section aria-labelledby="about-story" class="max-w-[42rem]">
        <h2 id="about-story" class="text-3xl font-semibold tracking-tight sm:text-4xl">Our story</h2>
        <p class="mt-7 text-xl leading-relaxed text-pretty">God called a group of people to plant churches among an unreached people group in Tunisia, North Africa. As they began to pray, share the Gospel, and disciple those who responded, they realized they needed to find a way to go faster if they were going to reach this generation of people.</p>
        <div class="mt-6 space-y-5 text-lg leading-relaxed text-stone-700">
          <p>They received training on Church Multiplication Movements (now often referred to as Disciple Making Movements) and learned that every Church Multiplication Movement in recorded history happened in the context of extraordinary prayer.</p>
          <p>As they began to pursue extraordinary prayer through Pray4Tunisia, people serving other <a href="https://joshuaproject.net" class="underline underline-offset-4">Unreached People Groups</a> asked them to share their experience. More people wanted to leverage today’s technology on behalf of other people groups. Thus, Prayer.Tools (formerly Pray4Movement) was born.</p>
        </div>
      </section>

      <section aria-labelledby="about-strategic">
        <h2 id="about-strategic" class="max-w-[42rem] text-3xl font-semibold tracking-tight text-balance sm:text-4xl">What we mean by strategic prayer</h2>
        <ul class="mt-8 grid gap-x-12 sm:grid-cols-2">
          <li v-for="s in STRATEGIC" :key="s" class="border-t border-stone-300 py-5 text-lg leading-relaxed text-stone-700 text-pretty">{{ s }}</li>
        </ul>
      </section>

      <section id="movement" aria-labelledby="about-movement" class="max-w-[42rem] scroll-mt-10">
        <h2 id="about-movement" class="text-3xl font-semibold tracking-tight text-balance sm:text-4xl">What is a disciple making movement?</h2>
        <ul class="mt-8 space-y-6 text-lg leading-relaxed text-stone-700">
          <li v-for="s in MOVEMENT" :key="s" class="relative ps-7 text-pretty before:absolute before:start-0 before:top-[0.8em] before:h-0.5 before:w-3.5 before:rounded-full before:bg-[#f58220]">{{ s }}</li>
        </ul>
      </section>

      <section aria-labelledby="about-elements">
        <h2 id="about-elements" class="max-w-[42rem] text-3xl font-semibold tracking-tight text-balance sm:text-4xl">10 elements in every church multiplication movement</h2>
        <p class="mt-6 max-w-[42rem] text-lg leading-relaxed text-stone-700">According to research done by David Garrison and the International Mission Board, there are 10 elements found in every church multiplication movement.</p>
        <ol class="mt-8 grid gap-x-12 sm:grid-cols-2">
          <li v-for="(e, i) in elements" :key="e" class="border-t border-stone-300">
            <a :href="`/pray-with-amazing-insight#universal-${i + 1}`" class="group flex items-baseline gap-5 py-4 text-xl font-medium">
              <span class="w-7 shrink-0 text-(--ui-primary) tabular-nums">{{ i + 1 }}</span>
              <span class="underline-offset-4 group-hover:underline">{{ e }}</span>
            </a>
          </li>
        </ol>
        <UButton to="/pray-with-amazing-insight" external size="xl" icon="i-lucide-book-open" label="Pray with amazing insight" class="mt-10" />
      </section>
    </div>
  </PlatformArticle>
</template>
