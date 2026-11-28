<script setup lang="ts">
interface Props {
  title?: string
  description?: string
  retrying?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  title: 'Não foi possível carregar os dados',
  description: 'Verifique sua conexão e tente novamente.',
  retrying: false
})

const emit = defineEmits<{
  retry: []
}>()
</script>

<template>
  <UEmpty
    role="alert"
    icon="i-lucide-circle-alert"
    :title="props.title"
    :description="props.description"
    :actions="[
      {
        label: 'Tentar novamente',
        icon: 'i-lucide-refresh-cw',
        color: 'neutral',
        variant: 'outline',
        loading: props.retrying,
        disabled: props.retrying,
        onClick: () => emit('retry')
      }
    ]"
  />
</template>
