<script setup lang="ts">
import type { Pagination } from '#shared/types/api.types'

const props = defineProps<{
  pagination: Pagination
}>()

const emit = defineEmits<{
  'update:page': [page: number]
  'update:perPage': [perPage: number]
}>()

const perPageLabelId = useId()
const defaultPerPageOptions = [10, 25, 50, 100]
const perPageOptions = computed(() =>
  [...new Set([...defaultPerPageOptions, props.pagination.perPage])].sort(
    (first, second) => first - second
  )
)

const itemRange = computed(() => {
  const { page, perPage, totalItems } = props.pagination
  const first = (page - 1) * perPage + 1

  if (first > totalItems) {
    return { first: 0, last: 0 }
  }

  return { first, last: Math.min(page * perPage, totalItems) }
})
</script>

<template>
  <footer class="flex flex-wrap items-center justify-between gap-3">
    <div aria-atomic="true" aria-live="polite" class="text-sm text-muted">
      <p>
        Página {{ pagination.page }} de {{ Math.max(1, pagination.totalPages) }}
      </p>
      <p>
        Mostrando {{ itemRange.first }}–{{ itemRange.last }} de
        {{ pagination.totalItems }}
      </p>
    </div>

    <UPagination
      v-if="pagination.totalPages > 0"
      as="nav"
      aria-label="Paginação"
      :page="pagination.page"
      :total="pagination.totalItems"
      :items-per-page="pagination.perPage"
      :sibling-count="0"
      :show-controls="false"
      show-edges
      size="sm"
      :ui="{ list: 'flex-wrap' }"
      @update:page="emit('update:page', $event)"
    >
      <template #prev>
        <UButton
          aria-label="Página anterior"
          color="neutral"
          icon="i-lucide-chevron-left"
          size="sm"
          variant="outline"
        />
      </template>

      <template #item="{ item, page }">
        <UButton
          v-if="item.type === 'page'"
          :aria-label="`Página ${item.value}`"
          :color="item.value === page ? 'primary' : 'neutral'"
          :label="String(item.value)"
          :variant="item.value === page ? 'solid' : 'outline'"
          size="sm"
          square
        />
      </template>

      <template #next>
        <UButton
          aria-label="Próxima página"
          color="neutral"
          icon="i-lucide-chevron-right"
          size="sm"
          variant="outline"
        />
      </template>
    </UPagination>

    <div class="flex items-center gap-2">
      <span :id="perPageLabelId" class="text-sm text-muted">
        Itens por página
      </span>
      <USelect
        :aria-labelledby="perPageLabelId"
        :items="perPageOptions"
        :model-value="pagination.perPage"
        size="sm"
        @update:model-value="emit('update:perPage', $event)"
      />
    </div>
  </footer>
</template>
