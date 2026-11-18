<script setup>
defineProps({
  columns: { type: Array, required: true }, // [{key, label, width}]
  rows: { type: Array, default: () => [] },
  clickable: { type: Boolean, default: false },
  loading: { type: Boolean, default: false }
})

defineEmits(['select'])
</script>

<template>
  <div class="table-wrap">
    <table class="data">
      <thead>
        <tr>
          <th v-for="col in columns" :key="col.key" :style="col.width ? { width: col.width } : null">
            {{ col.label }}
          </th>
          <th v-if="$slots.actions" style="width: 130px">Действия</th>
        </tr>
      </thead>
      <tbody>
        <tr v-if="loading">
          <td :colspan="columns.length + 1" class="muted">Загрузка…</td>
        </tr>
        <tr v-else-if="!rows.length">
          <td :colspan="columns.length + 1" class="muted">Пока пусто</td>
        </tr>
        <tr
          v-for="row in rows"
          :key="row.id"
          :class="{ clickable }"
          @click="clickable && $emit('select', row)"
        >
          <td v-for="col in columns" :key="col.key">
            <slot :name="`cell-${col.key}`" :row="row">{{ row[col.key] }}</slot>
          </td>
          <td v-if="$slots.actions" @click.stop>
            <slot name="actions" :row="row" />
          </td>
        </tr>
      </tbody>
    </table>
  </div>
</template>
