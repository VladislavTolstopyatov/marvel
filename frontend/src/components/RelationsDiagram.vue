<script setup>
/**
 * Схема связей персонажа: радиальная SVG-диаграмма + список по типам связи.
 * Радиус подстраивается под число узлов, чтобы кружки не слипались.
 * Клик по узлу или чипу списка открывает страницу персонажа.
 */
import { computed } from 'vue'
import { useRouter } from 'vue-router'

const props = defineProps({
  centerId: { type: [Number, String], required: true },
  centerName: { type: String, required: true },
  edges: { type: Array, default: () => [] },      // [{characterId, relatedCharacterId, relation}]
  nameOf: { type: Function, required: true },     // id -> имя персонажа
  slugOf: { type: Function, default: null }       // id -> slug (для навигации)
})

const router = useRouter()

const KIND_STYLE = {
  ALLY: { color: '#4ade80', label: 'союзник' },
  ENEMY: { color: '#f87171', label: 'враг' },
  FAMILY: { color: '#fbbf24', label: 'семья' },
  ROMANTIC: { color: '#f472b6', label: 'романтика' },
  MENTOR: { color: '#60a5fa', label: 'наставник' }
}

const NODE_R = 38
const GAP = 30

function styleOf(relation) {
  return KIND_STYLE[relation] || { color: '#9a9a9a', label: relation }
}

// уникальные связанные узлы (первая связь с персонажем определяет тип)
const uniqueNodes = computed(() => {
  const unique = new Map()
  for (const edge of props.edges) {
    const otherId = edge.characterId === props.centerId ? edge.relatedCharacterId : edge.characterId
    if (!unique.has(otherId)) {
      unique.set(otherId, { id: otherId, relation: edge.relation })
    }
  }
  return [...unique.values()].map(n => ({ ...n, name: props.nameOf(n.id) }))
})

// радиус растёт с числом узлов: длина окружности = count * (диаметр + зазор)
const R = computed(() =>
  Math.max(200, (uniqueNodes.value.length * (NODE_R * 2 + GAP)) / (2 * Math.PI))
)
const SIZE = computed(() => Math.ceil((R.value + NODE_R + 26) * 2))
const CX = computed(() => SIZE.value / 2)
const CY = computed(() => SIZE.value / 2)

const nodes = computed(() => {
  const list = uniqueNodes.value
  return list.map((node, index) => {
    const angle = (Math.PI * 2 * index) / Math.max(list.length, 1) - Math.PI / 2
    const x = CX.value + R.value * Math.cos(angle)
    const y = CY.value + R.value * Math.sin(angle)
    // контрольная точка дуги: смещение перпендикулярно линии, чередуя сторону
    const mx = (CX.value + x) / 2
    const my = (CY.value + y) / 2
    const dx = x - CX.value
    const dy = y - CY.value
    const len = Math.hypot(dx, dy) || 1
    const bend = (index % 2 === 0 ? 1 : -1) * R.value * 0.16
    const cxp = mx + (-dy / len) * bend
    const cyp = my + (dx / len) * bend
    // точка подписи на дуге: чередуем глубину, чтобы соседние подписи не слипались
    const t = index % 2 === 0 ? 0.70 : 0.60
    const lx = (1 - t) * (1 - t) * CX.value + 2 * (1 - t) * t * cxp + t * t * x
    const ly = (1 - t) * (1 - t) * CY.value + 2 * (1 - t) * t * cyp + t * t * y
    return {
      ...node,
      x, y, cxp, cyp, lx, ly,
      lines: nameLines(props.nameOf(node.id)),
      slug: props.slugOf ? props.slugOf(node.id) : null
    }
  })
})

// имя в кружке: максимум две строки до 14 символов
function nameLines(name) {
  const max = 14
  if (name.length <= max) return [name]
  const lines = ['']
  for (const word of name.split(' ')) {
    const cur = lines[lines.length - 1]
    if ((cur + ' ' + word).trim().length <= max) lines[lines.length - 1] = (cur + ' ' + word).trim()
    else if (lines.length < 2) lines.push(word)
  }
  return lines.map(line => (line.length > max ? line.slice(0, max - 1) + '…' : line)).slice(0, 2)
}

// список, сгруппированный по типу связи
const grouped = computed(() => {
  const groups = new Map()
  for (const node of uniqueNodes.value) {
    const kind = node.relation
    if (!groups.has(kind)) groups.set(kind, [])
    groups.get(kind).push({
      ...node,
      slug: props.slugOf ? props.slugOf(node.id) : null
    })
  }
  return groups
})

function go(id) {
  const slug = props.slugOf ? props.slugOf(id) : null
  if (slug) router.push(`/characters/${slug}`)
}
</script>

<template>
  <div>
    <svg
      :viewBox="`0 0 ${SIZE} ${SIZE}`"
      style="width: 100%; max-width: 720px; display: block; margin: 0 auto"
    >
      <!-- дуги связей -->
      <path
        v-for="node in nodes"
        :key="`line-${node.id}`"
        :d="`M ${CX} ${CY} Q ${node.cxp} ${node.cyp} ${node.x} ${node.y}`"
        fill="none"
        :stroke="styleOf(node.relation).color"
        stroke-width="2"
        opacity="0.75"
      />
      <!-- центральный узел -->
      <circle :cx="CX" :cy="CY" r="52" fill="#e23636" />
      <text :x="CX" :y="CY + 5" text-anchor="middle" fill="#fff" font-size="15" font-weight="600">
        {{ centerName.length > 14 ? centerName.slice(0, 13) + '…' : centerName }}
      </text>
      <!-- связанные узлы: клик открывает страницу персонажа -->
      <g
        v-for="node in nodes"
        :key="`node-${node.id}`"
        class="node-g"
        :style="{ cursor: node.slug ? 'pointer' : 'default' }"
        @click="go(node.id)"
      >
        <circle :cx="node.x" :cy="node.y" :r="NODE_R" fill="#1f1f1f" :stroke="styleOf(node.relation).color" stroke-width="2" />
        <text
          v-for="(line, i) in node.lines"
          :key="`t-${node.id}-${i}`"
          :x="node.x"
          :y="node.y + (i - (node.lines.length - 1) / 2) * 13 + 4"
          text-anchor="middle"
          fill="#ededed"
          font-size="11"
        >
          {{ line }}
        </text>
      </g>
      <!-- подписи типа связи на дугах (с тёмной подложкой) -->
      <g v-for="node in nodes" :key="`label-${node.id}`" style="pointer-events: none">
        <rect
          :x="node.lx - (styleOf(node.relation).label.length * 3.3 + 8)"
          :y="node.ly - 9"
          :width="styleOf(node.relation).label.length * 6.6 + 16"
          height="17"
          rx="5"
          fill="#111111"
          opacity="0.88"
        />
        <text
          :x="node.lx"
          :y="node.ly + 3"
          text-anchor="middle"
          :fill="styleOf(node.relation).color"
          font-size="10.5"
          opacity="0.95"
        >
          {{ styleOf(node.relation).label }}
        </text>
      </g>
    </svg>
    <div class="row wrap" style="justify-content: center; gap: 14px; margin-top: 8px">
      <span v-for="(style, kind) in KIND_STYLE" :key="kind" class="row" style="gap: 6px; font-size: 13px">
        <span :style="{ display: 'inline-block', width: '12px', height: '12px', borderRadius: '3px', background: style.color }" />
        {{ style.label }}
      </span>
    </div>

    <!-- список связей по типам: кликабельные чипы -->
    <div style="margin-top: 18px">
      <div v-for="[kind, group] in grouped" :key="kind" style="margin-bottom: 12px">
        <h3 :style="{ color: styleOf(kind).color, margin: '0 0 8px', fontSize: '15px' }">
          {{ styleOf(kind).label }} · {{ group.length }}
        </h3>
        <div class="row wrap" style="gap: 6px">
          <a
            v-for="n in group"
            :key="n.id"
            class="badge"
            :style="{ cursor: n.slug ? 'pointer' : 'default', borderColor: styleOf(kind).color }"
            @click="go(n.id)"
          >{{ n.name }}</a>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.node-g circle {
  transition: filter 0.15s ease, stroke-width 0.15s ease;
}
.node-g:hover circle {
  filter: brightness(1.4);
  stroke-width: 3px;
}
.node-g:hover text {
  fill: #ffffff;
}
</style>
