# Feedback ao usuário

Toda ação do usuário e toda falha recebem resposta visível. Nunca há falha silenciosa.

## Regras

- Toda mutação (criar, editar, excluir, enviar, sincronizar) mostra: loading, sucesso e erro.
- Loading: botão com `loading` e `disabled`, ou skeleton para conteúdo.
- Sucesso: toast verde com mensagem curta no passado (`Módulo criado`).
- Erro: toast vermelho com título da ação e descrição vinda de `getApiErrorMessage`.
- Erro de validação (`VALIDATION_ERROR`): erros por campo no `UForm`, não só toast.
- Estados de leitura (loading, vazio, erro) não usam toast; ficam em `ui-states.md`.
- Mensagens ao usuário em português, sem códigos nem detalhes técnicos.
- Mensagens específicas de conflito (`409`) são passadas pelo chamador; o erro genérico usa `getApiErrorMessage`.
- Nunca engula erro com `catch {}` vazio nem `try/finally` sem tratamento.
- Previna double-submit com `running`/`loading`.
- Redirecionamento após sucesso conta como feedback quando a próxima tela deixa claro o resultado.
- Use o toast do Nuxt UI (`useToast`); não crie sistema próprio.

## Confirmação de ações críticas

Toda ação crítica pede confirmação em modal antes de executar. Ação crítica é qualquer ação destrutiva, irreversível ou com efeito relevante: excluir, remover, arquivar, cancelar, pular etapa, desativar, revogar acesso, resetar, sobrescrever dados, alterar papel/permissão ou disparar processo em massa.

- Nunca execute ação crítica direto no clique; o botão abre o modal e só a confirmação dispara a mutação.
- Use um único componente `ConfirmModal` com `UModal` do Nuxt UI, aberto via `useOverlay`; não use `window.confirm`.
- O modal mostra título com a ação e o alvo (`Excluir pedido #123?`), descrição da consequência (`Esta ação não pode ser desfeita.`) e dois botões: `Cancelar` (neutro, foco inicial) e o de confirmação com verbo explícito (`Excluir`, `Pular etapa`), nunca `OK` ou `Sim`.
- Botão de confirmação usa `color="error"` em ações destrutivas e `color="warning"` nas demais ações críticas.
- O botão de confirmação mostra `loading` enquanto `useApiAction` roda; o modal fecha só em sucesso e permanece aberto em erro.
- `Esc`, clique fora e `Cancelar` fecham sem executar nada.
- Ações de altíssimo impacto (excluir organização, conta ou dados em massa) exigem digitar o nome do recurso para habilitar a confirmação.

```vue
<script setup lang="ts">
const props = defineProps<{
  title: string
  description: string
  confirmLabel: string
  color?: 'error' | 'warning'
  action: () => Promise<boolean>
}>()

const emit = defineEmits<{ close: [confirmed: boolean] }>()
const running = ref(false)

async function confirm() {
  running.value = true
  const succeeded = await props.action()
  running.value = false
  if (succeeded) emit('close', true)
}
</script>

<template>
  <UModal :title="title" :description="description" :dismissible="!running">
    <template #footer>
      <UButton
        label="Cancelar"
        color="neutral"
        variant="outline"
        autofocus
        :disabled="running"
        @click="emit('close', false)"
      />
      <UButton
        :label="confirmLabel"
        :color="color ?? 'error'"
        :loading="running"
        @click="confirm"
      />
    </template>
  </UModal>
</template>
```

```ts
const overlay = useOverlay()
const confirmModal = overlay.create(ConfirmModal)

function onDelete(order: Order) {
  confirmModal.open({
    title: `Excluir pedido ${order.code}?`,
    description: 'Esta ação não pode ser desfeita.',
    confirmLabel: 'Excluir',
    action: () => remove(order.id)
  })
}
```

## `useApiAction`

Composable único para mutações. Executa a ação, mostra o toast, atualiza os dados e expõe os erros de validação do backend.

```ts
interface ApiActionMessages {
  success: string
  failure: string
  conflict?: string
}

export function useApiAction(onSuccess?: () => Promise<unknown>) {
  const toast = useToast()
  const route = useRoute()
  const running = ref(false)
  const error = ref<unknown>(null)
  const validationErrors = computed(() => mapValidationDetails(error.value))

  async function run(
    action: () => Promise<unknown>,
    messages: ApiActionMessages
  ) {
    running.value = true
    error.value = null

    try {
      await action()
      toast.add({ color: 'success', title: messages.success })
      await onSuccess?.()
      return true
    } catch (cause) {
      error.value = cause
      toast.add({
        color: 'error',
        title: messages.failure,
        description:
          messages.conflict && getApiErrorCode(cause) === 'CONFLICT'
            ? messages.conflict
            : getApiErrorMessage(cause)
      })

      if (getApiErrorStatus(cause) === 401) {
        await navigateTo({
          path: '/auth/login',
          query: { redirect: route.fullPath }
        })
      }

      return false
    } finally {
      running.value = false
    }
  }

  return { run, running, validationErrors }
}
```

- `run` retorna `true` em sucesso e `false` em erro; o chamador usa para fechar modal ou redirecionar.
- Em `401`, além do toast, `run` redireciona para `/auth/login` preservando `redirect`.
- `action` é um `$fetch` para `/api/*` (mutações só rodam no cliente, então não há cookie a repassar).
- `onSuccess` normalmente é o `refresh` da listagem.
- `running` alimenta `:loading` e `:disabled` do botão de envio.
- `validationErrors` guarda os `details` do último erro `VALIDATION_ERROR`, já no formato `{ name, message }` do `UForm`, e volta a `[]` a cada nova execução.

## Uso em composable de domínio

```ts
const { run, running } = useApiAction(refresh)

function create(input: CreateOrderInput) {
  return run(() => $fetch('/api/orders', { method: 'POST', body: input }), {
    success: 'Pedido criado',
    failure: 'Não foi possível criar o pedido',
    conflict: 'Já existe um pedido com estes dados.'
  })
}
```

## Padrão de mensagens

| Operação | `success` | `failure` |
|---|---|---|
| Criar | `Pedido criado` | `Não foi possível criar o pedido` |
| Atualizar | `Pedido atualizado` | `Não foi possível atualizar o pedido` |
| Excluir | `Pedido excluído` | `Não foi possível excluir o pedido` |
| Ação | `Sincronização enfileirada` | `Não foi possível sincronizar` |

## Erros de campo

O schema Zod espelha as regras do backend, então `VALIDATION_ERROR` é raro. Quando acontece, o toast mostra `Revise os campos informados.` e o `useApiAction` expõe `validationErrors`.

O composable de domínio repassa `validationErrors`, a página o entrega ao formulário e o formulário aplica com `setErrors` do `UForm`:

```ts
const { run, running, validationErrors } = useApiAction(refresh)

return { create, running, validationErrors }
```

```vue
<OrderFormPanel
  :errors="validationErrors"
  :loading="running"
  @submit="onSubmit"
/>
```

```ts
const form = useTemplateRef('form')

watch(
  () => props.errors,
  (errors) => form.value?.setErrors(errors)
)
```

- Toda mutação continua passando por `useApiAction`; não chame `$fetch` direto para tratar erro por campo.
- O toast de erro continua obrigatório.
