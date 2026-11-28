<script setup lang="ts">
interface Props {
  title: string
  description: string
  confirmLabel?: string
  cancelLabel?: string
  color?: 'primary' | 'error' | 'warning'
  loading?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  confirmLabel: 'Confirmar',
  cancelLabel: 'Cancelar',
  color: 'error',
  loading: false
})

const open = defineModel<boolean>('open', { required: true })

const emit = defineEmits<{
  confirm: []
}>()
</script>

<template>
  <UModal
    v-model:open="open"
    :title="props.title"
    :description="props.description"
    :dismissible="!props.loading"
  >
    <template #footer>
      <div class="flex w-full justify-end gap-2">
        <UButton
          :label="props.cancelLabel"
          color="neutral"
          variant="outline"
          :disabled="props.loading"
          @click="open = false"
        />
        <UButton
          :label="props.confirmLabel"
          :color="props.color"
          :loading="props.loading"
          :disabled="props.loading"
          @click="emit('confirm')"
        />
      </div>
    </template>
  </UModal>
</template>
