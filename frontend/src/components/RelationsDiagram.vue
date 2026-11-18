<script setup>
/**
 * Радиальная SVG-схема связей персонажа.
 * В центре — выбранный персонаж, вокруг — связанные, цвет линии — тип связи.
 */
import { computed } from 'vue'

const props = defineProps({
  centerId: { type: [Number, String], required: true },
  centerName: { type: String, required: true },
  edges: { type: Array, default: () => [] },      // [{characterId, relatedCharacterId, relation}]
  nameOf: { type: Function, required: true }      // id -> имя персонажа
})

const KIND_STYLE = {
  ALLY: { color: '#4ade80', label: 'союзник' },
  ENEMY: { color: '#f87171', label: 'враг' },
  FAMILY: { color: '#fbbf24', label: 'семья' },
  ROMANTIC: { color: '#f472b6', label: 'романтика' },
  MENTOR: { color: '#60a5fa', label: 'наставник' }
}

const SIZE = 560
const CX = SIZE / 2
const CY = SIZE / 2
const R = 190

const nodes = computed(() => {
  const unique = new Map()
  for (const edge of props.edges) {
    const otherId = edge.characterId === props.centerId ? edge.relatedCharacterId : edge.characterId
    if (!unique.has(otherId)) {
      unique.set(otherId, { id: otherId, relation: edge.relation })
    }
  }
  const list = [...unique.values()]
  return list.map((node, index) => {
    const angle = (Math.PI * 2 * index) / Math.max(list.length, 1) - Math.PI / 2
    return {
      ...node,
      x: CX + R * Math.cos(angle),
      y: CY + R * Math.sin(angle),
      name: props.nameOf(node.id)
    }
  })
})

function styleOf(relation) {
  return KIND_STYLE[relation] || { color: '#9a9a9a', label: relation }
}
</script>

<template>
  <div>
    <svg :viewBox="`0 0 ${SIZE} ${SIZE}`" style="width: 100%; max-width: 640px; display: block; margin: 0 auto">
      <!-- линии -->
      <line
        v-for="node in nodes"
        :key="`line-${node.id}`"
        :x1="CX" :y1="CY" :x2="node.x" :y2="node.y"
        :stroke="styleOf(node.relation).color"
        stroke-width="2"
        opacity="0.8"
      />
      <!-- подписи связей на серединах линий -->
      <text
        v-for="node in nodes"
        :key="`label-${node.id}`"
        :x="(CX + node.x) / 2"
        :y="(CY + node.y) / 2 - 4"
        text-anchor="middle"
        :fill="styleOf(node.relation).color"
        font-size="11"
      >
        {{ styleOf(node.relation).label }}
      </text>
      <!-- центральный узел -->
      <circle :cx="CX" :cy="CY" r="46" fill="#e23636" />
      <text :x="CX" :y="CY + 4" text-anchor="middle" fill="#fff" font-size="13" font-weight="600">
        {{ centerName.length > 14 ? centerName.slice(0, 13) + '…' : centerName }}
      </text>
      <!-- связанные узлы -->
      <g v-for="node in nodes" :key="`node-${node.id}`">
        <circle :cx="node.x" :cy="node.y" r="42" fill="#1f1f1f" :stroke="styleOf(node.relation).color" stroke-width="2" />
        <text :x="node.x" :y="node.y + 4" text-anchor="middle" fill="#ededed" font-size="11">
          {{ node.name.length > 16 ? node.name.slice(0, 15) + '…' : node.name }}
        </text>
      </g>
    </svg>
    <div class="row wrap" style="justify-content: center; gap: 14px; margin-top: 8px">
      <span v-for="(style, kind) in KIND_STYLE" :key="kind" class="row" style="gap: 6px; font-size: 13px">
        <span :style="{ display: 'inline-block', width: '12px', height: '12px', borderRadius: '3px', background: style.color }" />
        {{ style.label }}
      </span>
    </div>
  </div>
</template>
