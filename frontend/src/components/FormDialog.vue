<script setup>
import { reactive, watch } from 'vue'

const props = defineProps({
  title: { type: String, required: true },
  fields: { type: Array, required: true }, // [{key, label, type, options, required, placeholder}]
  modelValue: { type: Boolean, default: false }, // открыт ли диалог
  initial: { type: Object, default: () => ({}) }
})

const emit = defineEmits(['update:modelValue', 'save'])

const form = reactive({})

watch(
  () => props.modelValue,
  (open) => {
    if (open) {
      Object.keys(form).forEach(k => delete form[k])
      for (const field of props.fields) {
        form[field.key] = props.initial?.[field.key] ?? (field.type === 'checkbox' ? false : '')
      }
    }
  },
  { immediate: true }
)

function submit() {
  emit('save', { ...form })
}

function close() {
  emit('update:modelValue', false)
}
</script>

<template>
  <div v-if="modelValue" class="dialog-backdrop" @click.self="close">
    <div class="dialog">
      <h3>{{ title }}</h3>
      <div v-for="field in fields" :key="field.key" class="field">
        <label>{{ field.label }}</label>
        <select
          v-if="field.type === 'select'"
          v-model="form[field.key]"
          class="input"
        >
          <option v-for="opt in field.options || []" :key="opt.value" :value="opt.value">
            {{ opt.label }}
          </option>
        </select>
        <textarea
          v-else-if="field.type === 'textarea'"
          v-model="form[field.key]"
          class="input"
          :placeholder="field.placeholder"
        />
        <input
          v-else-if="field.type === 'checkbox'"
          v-model="form[field.key]"
          type="checkbox"
          style="width: auto"
        />
        <input
          v-else-if="field.type === 'file'"
          class="input"
          type="file"
          :accept="field.accept || 'image/*'"
          @change="(e) => { form[field.key] = e.target.files[0] || null }"
        />
        <input
          v-else
          v-model="form[field.key]"
          class="input"
          :type="field.type || 'text'"
          :placeholder="field.placeholder"
          :step="field.type === 'number' ? 'any' : null"
        />
      </div>
      <div class="actions">
        <button class="btn" @click="close">Отмена</button>
        <button class="btn primary" @click="submit">Сохранить</button>
      </div>
    </div>
  </div>
</template>
