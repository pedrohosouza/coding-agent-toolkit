<script setup lang="ts">
const MAX_DIGITS = 11

// Value in integer cents: 1234 renders as "12,34".
const model = defineModel<number>({ required: true })

const display = computed(() =>
  (model.value / 100).toLocaleString('pt-BR', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  })
)

function commit(digits: string) {
  model.value = Number(digits.slice(0, MAX_DIGITS)) || 0
}

function onKeydown(event: KeyboardEvent) {
  if (event.ctrlKey || event.metaKey || event.altKey) {
    return
  }

  if (/^\d$/.test(event.key)) {
    event.preventDefault()
    commit(`${model.value}${event.key}`)
    return
  }

  if (event.key === 'Backspace') {
    event.preventDefault()
    commit(String(Math.floor(model.value / 10)))
    return
  }

  if (event.key.length === 1 || event.key === 'Delete') {
    event.preventDefault()
  }
}

// Mobile keyboards and paste do not fire reliable keydown events.
function onInput(event: Event) {
  const target = event.target as HTMLInputElement

  commit(onlyDigits(target.value))
  target.value = display.value
}
</script>

<template>
  <UInput
    :model-value="display"
    class="w-full"
    inputmode="numeric"
    @input="onInput"
    @keydown="onKeydown"
  >
    <template #leading>
      <span aria-hidden="true" class="text-sm text-muted">R$</span>
    </template>
  </UInput>
</template>
