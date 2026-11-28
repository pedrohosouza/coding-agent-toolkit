<script setup lang="ts">
import type { ButtonProps } from '@nuxt/ui'

interface Props {
  title: string
  description?: string
  icon?: string
  actions?: ButtonProps[]
}

const props = withDefaults(defineProps<Props>(), {
  description: undefined,
  icon: 'i-lucide-inbox',
  actions: undefined
})
</script>

<template>
  <UEmpty
    :title="props.title"
    :description="props.description"
    :icon="props.icon"
    :actions="props.actions"
  />
</template>
