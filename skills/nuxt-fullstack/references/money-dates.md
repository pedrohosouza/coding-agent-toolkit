# Dinheiro e datas

## Dinheiro

- Valores monetários são inteiros em centavos em todas as camadas: banco (`amountInCents Int`), API, schemas e estado do cliente.
- Nunca use `Float`/`number` com decimais para somar, dividir ou comparar dinheiro; converta para reais só na exibição.
- A conversão BRL ↔ centavos fica em `shared/utils/money.ts`, com funções puras e testes unitários em `test/unit/utils/money.spec.ts`.
- A conversão de texto parseia a string (sem `parseFloat` nem multiplicação por `100`) e retorna `null` para entrada inválida ou fora de `Number.isSafeInteger`.
- Schemas Zod de entrada recebem centavos como `z.number().int()`; formulários convertem o texto digitado antes de enviar.
- Divisões (parcelas, rateios) distribuem o resto em centavos para que a soma feche com o total.

```ts
const BRL_AMOUNT_PATTERN = /^(-?)(\d+)(?:\.(\d{1,2}))?$/
const CENTS_PER_REAL = 100

const brlFormatter = new Intl.NumberFormat('pt-BR', {
  style: 'currency',
  currency: 'BRL'
})

function normalizeBrlAmount(amount: string): string {
  const trimmed = amount.trim()

  return trimmed.includes(',')
    ? trimmed.replace(/\./g, '').replace(',', '.')
    : trimmed
}

export function convertBrlToCents(amount: string): number | null {
  const match = BRL_AMOUNT_PATTERN.exec(normalizeBrlAmount(amount))

  if (!match) {
    return null
  }

  const [, sign, whole, fraction = ''] = match
  const cents = Number(`${sign}${whole}${fraction.padEnd(2, '0')}`)

  return Number.isSafeInteger(cents) ? cents : null
}

export function formatCentsAsBrl(cents: number): string {
  return brlFormatter.format(cents / CENTS_PER_REAL)
}
```

- Teste ao menos: `'10'`, `'10,5'`, `'10,50'`, `'1.234,56'`, `'-3,07'`, `'0,1'`, `'10.5'`, entrada vazia, texto, três casas decimais e valor acima do limite seguro.

## Fuso horário

- O app tem um fuso fixo `APP_TIMEZONE` (ex.: `America/Sao_Paulo`) em `shared/constants/app-timezone.constant.ts`.
- O container define `TZ` com o mesmo valor e instala `tzdata` (veja `references/docker-deployment.md`); nunca dependa do fuso da máquina.
- Cálculos de "hoje", início de mês e períodos usam `Intl.DateTimeFormat` com `timeZone: APP_TIMEZONE`, nunca `getDate()`/`getMonth()` locais.
- Timestamps (`createdAt`, `blockedAt`) são `DateTime` em UTC e exibidos com `timeZone: APP_TIMEZONE`.

## Datas sem hora (dateOnly)

- Datas de calendário (vencimento, nascimento, competência) são `DateTime @db.Date` e trafegam como `YYYY-MM-DD`.
- No servidor, construa-as como meia-noite UTC: ``new Date(`${isoDate}T00:00:00.000Z`)``.
- No cliente, formate dateOnly sempre com `timeZone: 'UTC'`; formatar no fuso local desloca a data um dia para trás no Brasil.

```ts
const dateOnlyFormatter = new Intl.DateTimeFormat('pt-BR', { timeZone: 'UTC' })

export function formatDateOnly(value: string | Date): string {
  return dateOnlyFormatter.format(new Date(value))
}

export function getZonedToday(timeZone: string, date = new Date()): string {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit'
  }).format(date)
}
```

- Não use `new Date('YYYY-MM-DD').toLocaleDateString()` sem `timeZone: 'UTC'`, nem `date-fns`/`dayjs` em modo local para dateOnly.
