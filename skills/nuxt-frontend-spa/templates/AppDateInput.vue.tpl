<script setup lang="ts">
import { parseDate } from '@internationalized/date'
import type { CalendarDate } from '@internationalized/date'

// Value as an ISO date-only string ('2026-03-01') or '' when empty.
const model = defineModel<string>({ required: true })

const inputDate = useTemplateRef('inputDate')

const value = computed<CalendarDate | undefined>({
  get: () => (model.value ? parseDate(model.value) : undefined),
  set: (next) => {
    model.value = next ? next.toString() : ''
  }
})
</script>

<template>
  <UInputDate ref="inputDate" v-model="value" class="w-full">
    <template #trailing>
      <UPopover :reference="inputDate?.inputsRef[3]?.$el">
        <UButton
          aria-label="Abrir calendário"
          color="neutral"
          icon="i-lucide-calendar"
          size="sm"
          variant="link"
        />
        <template #content>
          <UCalendar v-model="value" />
        </template>
      </UPopover>
    </template>
  </UInputDate>
</template>
