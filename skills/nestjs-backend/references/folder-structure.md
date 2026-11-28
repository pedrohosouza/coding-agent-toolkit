# Estrutura de pastas

## Princípios

- Organize por domínio/feature em `src/modules/`.
- Código reutilizável e transversal fica em `src/common/`.
- Módulos Nest transversais com providers próprios ficam em `src/common/modules/` (ex.: `prisma`, `environment`, `mailer`, `storage`, `encryption`, `rate-limit`).
- Funções puras sem DI e sem dependência de NestJS ficam em `src/utils/`, uma por arquivo, com sufixo `.util.ts` (ex.: `normalize-text.util.ts`, `get-zoned-today.util.ts`).
- Se precisa injetar algo (config, cliente externo), não é util: é provider em `src/common/modules/`.
- Prisma schema, migrations e seeds ficam em `prisma/`, na raiz do projeto.
- Specs unitários ficam ao lado do arquivo testado (`*.spec.ts`); testes E2E, factories e helpers ficam em `test/`, na raiz; veja `references/testing.md`.
- Agrupe arquivos por responsabilidade em pastas no plural.
- Nomeie cada arquivo no singular, com o sufixo do artefato: `controllers/user.controller.ts`, `services/create-user.service.ts`.
- Um artefato principal por arquivo.
- Cada service tem uma única responsabilidade.

## Estrutura base

```text
prisma/
├── schema.prisma
├── migrations/
└── seeds/
test/
├── e2e/
├── factories/
├── helpers/
└── setup/
src/
├── main.ts
├── app.module.ts
├── generated/prisma/
├── common/
├── utils/
└── modules/
```

## common/

`common/` contém apenas código genérico, reutilizável e sem conhecimento de domínio.

```text
src/common/
├── classes/
├── constants/
├── decorators/
├── dtos/
├── factories/
├── filters/
├── guards/
├── interceptors/
├── interfaces/
├── types/
└── modules/
    ├── auth/
    ├── encryption/
    ├── environment/
    ├── mailer/
    ├── prisma/
    ├── rate-limit/
    └── storage/
```

### Regras do `common/`

- `classes/`: classes genéricas, como `PaginatedResult`.
- `constants/`: constantes genéricas, como `SORT_ORDERS` e limites de paginação.
- `dtos/`: DTOs genéricos, como `PaginationQueryDto`.
- `decorators/`: decorators genéricos, como `@CurrentUser()`.
- `factories/`: factories de runtime, como `configureApp` (bootstrap compartilhado entre `main.ts` e testes E2E) e a exceção de validação.
- `filters/`: exception filters globais.
- `guards/`: guards reutilizáveis, como autenticação e permissões.
- `interceptors/`: interceptors globais de transformação, como o envelope de resposta.
- `modules/prisma`: `PrismaService`, `PrismaModule` e extensões do Prisma Client.
- `modules/environment`: `ConfigModule` e schema de validação das variáveis de ambiente.
- `modules/<capability>` (`mailer`, `storage`, `encryption`, `rate-limit`...): módulo Nest que encapsula uma capacidade técnica e exporta seu service; não conhece domínio.

## utils/

```text
src/utils/
├── convert-decimal-to-cents.util.ts
├── format-zoned-date-time.util.ts
├── get-zoned-today.util.ts
└── normalize-text.util.ts
```

- Funções puras e determinísticas: recebem tudo por parâmetro (inclusive fuso e configuração) e não injetam nada.
- Uma função principal por arquivo, nomeada pelo verbo (`convertDecimalToCents` em `convert-decimal-to-cents.util.ts`); funções irmãs muito próximas podem dividir o arquivo.
- Toda util tem spec unitário ao lado (`*.util.spec.ts`).

### Proibições

- `common/` não importa módulos de domínio.
- `common/` não contém regra de negócio.
- `common/` não contém DTO específico de um módulo.
- `common/` não conhece entidades como `Order`, `User` ou `Payment`.

## Módulos

```text
src/modules/<domain>/
├── <domain>.module.ts
├── controllers/
├── dtos/
├── services/
├── validators/
├── constants/
├── mappers/
├── builders/
├── schedulers/
├── processors/
├── exceptions/
└── types/
```

Crie apenas as pastas necessárias; não crie pastas vazias.

- `controllers/`: um controller por recurso, no plural (`orders.controller.ts`).
- `dtos/`: um DTO por arquivo (`create-order.dto.ts`, `update-order.dto.ts`, `list-orders-query.dto.ts`).
- `services/`: um service por operação, direto na pasta (`create-order.service.ts`).
- `validators/`: validators de existência e regras reutilizáveis (`order-exists.validator.ts`).
- `constants/`: `select`, campos pesquisáveis e ordenáveis (`order-select.constant.ts`).
- `mappers/`: conversão de registro Prisma para resposta ou entre formatos (`order-response.mapper.ts`).
- `builders/`: montagem de objetos complexos, como `where` dinâmico ou payloads externos (`order-where.builder.ts`).
- `schedulers/`: classes com `@Cron` que apenas disparam services (`orders.scheduler.ts`).
- `processors/`: consumidores de fila/jobs em background (`order-export.processor.ts`).
- `exceptions/`: exceções de domínio que estendem `HttpException` (`order-already-paid.exception.ts`).
- `types/`: types e interfaces internas do módulo (`order-status.type.ts`).

`mappers/`, `builders/`, `schedulers/`, `processors/`, `exceptions/` e `types/` são opcionais; crie-os só quando houver o primeiro arquivo.

### Exemplo

```text
src/modules/orders/
├── orders.module.ts
├── controllers/
│   └── orders.controller.ts
├── dtos/
│   ├── create-order.dto.ts
│   ├── update-order.dto.ts
│   └── list-orders-query.dto.ts
├── constants/
│   ├── order-select.constant.ts
│   ├── order-searchable-fields.constant.ts
│   └── order-sortable-fields.constant.ts
├── validators/
│   └── order-exists.validator.ts
└── services/
    ├── create-order.service.ts
    ├── get-order.service.ts
    ├── list-orders.service.ts
    ├── update-order.service.ts
    ├── delete-order.service.ts
    └── cancel-order.service.ts
```

## Dependências

```text
controller → service → PrismaService → banco
service → validator → PrismaService
```

- Service e validator podem importar `common/`.
- Módulo pode importar `common/`.
- `PrismaModule` é global; não precisa ser importado nos módulos de domínio.
- `common/` não importa módulo.
- Módulo não importa outro módulo de domínio diretamente sem necessidade explícita; compartilhe via `exports` do módulo.
