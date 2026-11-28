# Dinheiro e datas

## Dinheiro

- Valores monetários são armazenados como inteiro em centavos (`Int`, ou `BigInt` se puder passar de ~21 milhões em reais); nunca `Float` nem `Decimal` convertido para `number`.
- O nome do campo deixa a unidade explícita: `amountInCents`, `priceInCents`.
- DTOs de entrada recebem centavos (`@IsInt()`) ou string decimal convertida por util; nunca `number` com casas decimais.
- Nunca faça aritmética de ponto flutuante com dinheiro (`amount * 100`, `toFixed`); converta a string por manipulação de texto.
- Formatação para exibição (`R$ 1.234,56`) é responsabilidade do frontend ou de uma util dedicada de saída.

### `src/utils/convert-decimal-to-cents.util.ts`

```ts
export function convertDecimalToCents(amount: string): number | null {
  const decimal = /^(-?)(\d+)(?:\.(\d{1,2}))?$/.exec(amount);

  if (!decimal) {
    return null;
  }

  const [, sign, whole, fraction = ''] = decimal;
  const cents = Number(`${sign}${whole}${fraction.padEnd(2, '0')}`);

  return Number.isSafeInteger(cents) ? cents : null;
}
```

- Retorna `null` para entrada inválida ou fora do intervalo seguro; o chamador decide a exceção.
- Normalize separadores (`1.234,56` → `1234.56`) antes de chamar, se a origem usar formato brasileiro.

## Fuso horário

- A aplicação opera em um fuso fixo definido por `APP_TIMEZONE` (ex.: `America/Sao_Paulo`), validado no boot pela camada de configuração (string não vazia, aceita por `Intl.DateTimeFormat`).
- O `Dockerfile` define `ENV TZ=<mesmo fuso>` no estágio de runtime, para logs e `Date` locais coincidirem.
- Timestamps (`createdAt`, `blockedAt` etc.) são `DateTime` em UTC; o fuso só entra ao calcular "hoje", agendar crons ou formatar.
- Crons usam `@Cron(EXPRESSION, { timeZone })` com o valor de `APP_TIMEZONE`.
- Nunca use `new Date().getDate()`/`toLocaleDateString()` sem `timeZone` explícito.

### Campos só de data

- Datas sem hora (vencimento, nascimento) usam `DateTime @db.Date` e são representadas como meia-noite UTC do dia (`2026-01-31T00:00:00.000Z`).
- DTOs recebem `YYYY-MM-DD` com `@IsDateString({ strict: true })` ou `@IsISO8601()`.
- Compare datas só de data com o "hoje" do fuso da aplicação, nunca com `new Date()`.

### `src/utils/get-zoned-today.util.ts`

```ts
export function getZonedToday(timeZone: string, date = new Date()): Date {
  const isoDate = new Intl.DateTimeFormat('en-CA', {
    timeZone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(date);

  return new Date(`${isoDate}T00:00:00.000Z`);
}
```

### `src/utils/format-zoned-date-time.util.ts`

```ts
export function formatZonedIsoDate(date: Date, timeZone: string): string {
  return new Intl.DateTimeFormat('en-CA', { timeZone }).format(date);
}

export function formatZonedDateTime(date: Date, timeZone: string): string {
  return new Intl.DateTimeFormat('pt-BR', {
    timeZone,
    dateStyle: 'short',
    timeStyle: 'medium',
    hour12: false,
  }).format(date);
}
```

- As utils recebem o fuso por parâmetro (sem DI); quem chama obtém `APP_TIMEZONE` via `ConfigService`.
- Em código quente, reutilize instâncias de `Intl.DateTimeFormat` em vez de criá-las a cada chamada.
