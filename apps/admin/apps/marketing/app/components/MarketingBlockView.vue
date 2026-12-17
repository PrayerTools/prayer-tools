<script setup lang="ts">
import { h } from 'vue'
import { NodeViewContent, NodeViewWrapper, nodeViewProps } from '@tiptap/vue-3'
import { blockProps, emailBlock } from '../../lib/blocks'

const props = defineProps(nodeViewProps)

const def = computed(() => emailBlock(props.node.type.name))

// The block's own render function, with the editable inner blocks as its slot.
const Rendered = () => def.value
  ? def.value.render(blockProps(def.value, props.node.attrs, null), () => (def.value?.slot ? h(NodeViewContent) : null))
  : null

// Links inside a block open nothing while editing.
function stopLinks(e: MouseEvent) {
  if ((e.target as HTMLElement).closest('a')) e.preventDefault()
}
</script>

<template>
  <NodeViewWrapper
    class="mkt-block"
    :class="{ 'is-selected': props.selected }"
    :data-label="def?.label"
    @click.capture="stopLinks"
  >
    <Rendered />
  </NodeViewWrapper>
</template>
