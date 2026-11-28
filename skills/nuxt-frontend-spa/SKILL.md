---
name: nuxt-frontend-spa
description: Aplica os padrões obrigatórios do projeto ao criar, alterar ou revisar aplicações Nuxt SPA (ssr false, sem backend próprio) com Nuxt UI. Cobre estrutura de pastas, sufixos de arquivo, nomenclatura, componentes, composables, páginas, layouts, middleware de rota, types da API, schemas Zod, formulários, cliente HTTP $api e contrato com o backend, data fetching, config e variáveis de ambiente, toasts e feedback ao usuário, estados de UI, acessibilidade, responsividade, imagens, temas, dark mode e páginas de erro, formatação, lint e testes (Vitest, @nuxt/test-utils e Playwright). Use SEMPRE que a tarefa envolver página, componente, composable, formulário, middleware, schema, type, chamada à API, toast, teste, variável de ambiente ou estilo no frontend.
---

# Padrões Nuxt SPA + Nuxt UI

Estas regras se aplicam a qualquer tela, componente ou fluxo Nuxt novo ou alterado.

## Stack padrão

- Nuxt com Vue 3 e `<script setup lang="ts">`.
- SPA exclusivamente client-side (`ssr: false`); o backend é uma API externa.
- Nuxt UI como biblioteca padrão de componentes.
- TypeScript strict.
- Zod para validação de formulários e contratos de entrada.
- Tailwind CSS via Nuxt UI para estilização.
- Dark mode suportado por padrão.
- Gerenciador de pacotes: `npm`.
- Testes: Vitest com `@nuxt/test-utils` (unit e componentes) e Playwright (E2E).
- Formatação segue o Prettier do projeto; o padrão é sem ponto e vírgula, aspas simples e sem trailing comma.

## Arquitetura

- Páginas apenas orquestram rota, layout e composables.
- Componentes reutilizáveis ficam em `components/`.
- Lógica, estado e acesso à API ficam em composables.
- O cliente HTTP é o `$api`, criado em `plugins/api.ts`; só composables o usam.
- Componentes e páginas nunca chamam a API diretamente.
- Contratos da API ficam em `types/`, schemas de formulário em `schemas/` e guards de rota em `middleware/`.
- Estado de servidor não é duplicado em estado cliente.
- Listagens enviam `page`, `perPage`, `search`, `sort`, `order` e filtros por query string, sincronizados com a URL via `useListQuery` (debounce de 350 ms na busca).
- Nunca busque, filtre, ordene ou pagine listas em memória no cliente. O backend aplica `where`, `orderBy`, `skip` e `take` no Prisma e retorna `{ data, pagination }`. Dados derivados que não existem no banco, como ocorrências recorrentes, são expandidos e processados apenas no servidor.
- Um componente tem uma responsabilidade clara.

## Estilo e componentes

- Nuxt UI é a fonte padrão de componentes.
- Prefira componente Nuxt UI antes de HTML puro.
- Identifique a categoria da UI antes de escolher o componente.
- Consulte a documentação do Nuxt UI quando houver dúvida sobre o componente adequado.
- Use props antes de slots, slots antes de `ui`, e `ui` antes de classes Tailwind.
- Use o menor número possível de classes Tailwind.
- Classes Tailwind são permitidas apenas para layout ou ajuste que o componente não cobre.
- Customização repetida fica em `app.config.ts`.
- Tokens de marca ficam em CSS variables.
- Não reconstrua controles interativos com HTML puro quando houver componente Nuxt UI equivalente.
- Não force um componente Nuxt UI quando ele não representar o padrão necessário.

## Hierarquia de decisão

1. Existe componente Nuxt UI para esse padrão de UI?
   - Sim: use o componente.
   - Não: use HTML semântico.

2. O componente precisa de customização?
   - Use props primeiro: `color`, `variant`, `size`, `loading`, `disabled`, `icon`.
   - Depois use slots.
   - Depois use a prop `ui` para ajuste local.
   - Para padrão repetido, mova para `app.config.ts`.

3. É necessário Tailwind?
   - Use o mínimo possível.
   - Use apenas para layout ou ajuste que o componente não cobre.
   - Não reconstrua visual, acessibilidade ou comportamento já entregues pelo Nuxt UI.

## HTML semântico

- Use tags semânticas para estrutura da página: `main`, `header`, `nav`, `section`, `article`, `footer`.
- Use headings em hierarquia coerente.
- Componentes Nuxt UI já entregam acessibilidade, ARIA, navegação por teclado e gerenciamento de foco; o HTML semântico os complementa, não os substitui.

## Regras universais

- Use `<script setup lang="ts">` em todos os componentes.
- Tipifique props, emits, modelos e retornos de composables.
- Garanta navegação por teclado, foco visível e contraste adequado.
- Trate sempre loading, empty, error e success; use `AppEmptyState` e `AppErrorState` (com evento `retry`).
- Toda ação tem feedback visível (loading, toast de sucesso e toast de erro); nenhuma falha é silenciosa.
- Toda ação crítica (excluir, remover, pular, cancelar, desativar, sobrescrever, alterar permissão) pede confirmação em modal antes de executar, via `AppConfirmModal` (`v-model:open`, `loading`, `confirmLabel`, `color="error"` para destrutivas).
- Toda mutação passa por `useApiAction`, sem exceção; erros por campo vêm de `validationErrors`.
- Todo schema, util, composable e formulário novo ou alterado tem spec; toda página ou fluxo crítico novo ou alterado tem teste E2E; veja `references/testing.md`.
- Antes de concluir, `npm run format`, `npm run lint`, `npm run typecheck` e `npm run test` devem passar sem erro ou warning; rode também `npm run test:e2e` quando a mudança tocar página, layout, middleware ou fluxo de autenticação; veja `references/formatting-linting.md` e `references/testing.md`.
- Textos exibidos ao usuário em português; código, nomes e comentários em inglês.
- Nunca acesse `process.env`; configuração vem de `runtimeConfig.public` com `NUXT_PUBLIC_*`.
- `.env` e `.env.example`: variáveis do app primeiro (`NODE_ENV`, `PORT`), depois grupos por prefixo, com linha em branco entre os grupos; veja `references/configuration.md`.
- Nunca guarde segredo no frontend.
- Use skeletons em vez de spinners para carregamento de conteúdo.
- Previna double-submit em ações assíncronas.
- Use unidades relativas e breakpoints derivados de design tokens.
- Prefira imagens responsivas, lazy loading e dimensões explícitas.
- Derive cores, espaçamento e tipografia de design tokens.
- Não use cores, espaçamentos, raios ou fontes hardcoded.

## Datas, moeda e máscaras

- Formate exibição só com `utils/format.util.ts`: formatters `Intl` em pt-BR criados uma vez no escopo do módulo; nulo ou vazio vira `—`.
- Datas sem horário (`2026-03-01`) usam `formatDateOnly`, com `timeZone: 'UTC'`; sem isso o valor recua um dia em fusos negativos.
- Dinheiro trafega em centavos inteiros; exiba com `formatCurrencyFromCents` e edite com `AppCurrencyInput` (`v-model` em centavos).
- Datas em formulário usam `AppDateInput` (`UInputDate` + `UCalendar`, `v-model` em string ISO `YYYY-MM-DD`).
- Telefone internacional: componente `PhoneInput` com `libphonenumber-js` (país + número, salvo em E.164), apenas se a dependência já estiver autorizada no projeto; não a instale por conta própria.

## Layout, navegação e padrões de app

- Layouts autenticados usam `UDashboardGroup` + `UDashboardSidebar collapsible`; o conteúdo fica em `main#content`.
- O primeiro elemento focável do layout é o link "Pular para o conteúdo" (`sr-only focus:not-sr-only`) apontando para `#content`.
- Itens de navegação vêm de um composable (`useAppNavigation`) filtrado por papel; o layout só renderiza.
- Em apps multi-organização, o seletor de organização (`UDropdownMenu`) fica no header da sidebar.
- Busca global e navegação rápida: `UCommandPalette` em `UModal` (atalho via `defineShortcuts`), com grupos vindos de um composable.
- Tabelas responsivas: oculte colunas secundárias com `meta: hideBelow('md')` (`utils/table.util.ts`), sem duplicar markup mobile.
- Eventos em tempo real não alteram listas localmente; disparam `refresh()` da query com debounce (composable `useRealtimeRefresh`), para não sobrecarregar a API.

## Deploy

- Imagem Docker em dois estágios: `npm run generate` e `nginx:alpine` servindo `.output/public`, com `HEALTHCHECK`.
- `nginx.conf`: fallback SPA (`try_files $uri $uri/ /index.html`), cache longo `immutable` em `/_nuxt/`, `no-cache` em `index.html` e rota `/healthz`.

## Roteamento de referências

Leia apenas a referência necessária:

- Estrutura de pastas e sufixos: `references/folder-structure.md`
- Nomenclatura: `references/naming-conventions.md`
- Types, schemas e utils: `references/types-schemas.md`
- Middleware de rota e autenticação na navegação: `references/middleware.md`
- Config e variáveis de ambiente: `references/configuration.md`
- Toasts, feedback e modal de confirmação de ações críticas: `references/feedback.md`
- Componentes Vue, Nuxt UI e rodapé de paginação: `references/components.md`
- Composables e estado: `references/composables.md`
- Leitura e mutação de dados (`useAsyncData`, `$api`): `references/data-fetching.md`
- Formulários e validação: `references/forms.md`
- Loading, empty, error e success: `references/ui-states.md`
- Cliente HTTP `$api` e contrato com o backend: `references/api-client.md`
- Acessibilidade: `references/accessibility.md`
- Responsividade: `references/responsive-design.md`
- Imagens, vídeos e assets: `references/assets.md`
- Tema, tokens e dark mode: `references/theming.md`
- Páginas de erro: `references/error-pages.md`
- Formatação, lint e typecheck (Prettier, ESLint, portão de qualidade): `references/formatting-linting.md`
- Testes (Vitest, `@nuxt/test-utils`, `registerEndpoint`, Playwright, fixtures): `references/testing.md`

## Não fazer (SPA)

- Não crie o diretório `server/`, Server Routes, Server Middleware nem Nitro plugins.
- Não crie endpoints em `server/api/` nem chame `/api/*` interno.
- Não use `import.meta.server`, `process.server` nem lógica dependente de SSR.
- Não altere `ssr: false`.
- Não use `useFetch` nem `$fetch` cru para a API; use `$api` em composables.
- Não dispare mutação sem feedback.
- Não execute ação crítica sem modal de confirmação.
- Não trate role, permissão ou dado do navegador como autorização; a validação real é do backend.

## Templates

Ao criar telas, composables, formulários e contratos, use os templates em `templates/` e adapte-os ao domínio. Cada template vira um arquivo na pasta indicada:

| Template                    | Destino                                              |
| --------------------------- | ---------------------------------------------------- |
| `api.plugin.ts.tpl`         | `plugins/api.ts`                                     |
| `api.types.ts.tpl`          | `types/api.types.ts`                                 |
| `api-error.util.ts.tpl`     | `utils/api-error.util.ts`                            |
| `use-api-action.ts.tpl`     | `composables/useApiAction.ts`                        |
| `use-list-query.ts.tpl`     | `composables/useListQuery.ts`                        |
| `AppPagination.vue.tpl`     | `components/app/AppPagination.vue`                   |
| `format.util.ts.tpl`        | `utils/format.util.ts`                               |
| `format.util.spec.ts.tpl`   | `test/unit/utils/format.util.spec.ts`                |
| `table.util.ts.tpl`         | `utils/table.util.ts`                                |
| `AppEmptyState.vue.tpl`     | `components/app/AppEmptyState.vue`                   |
| `AppErrorState.vue.tpl`     | `components/app/AppErrorState.vue`                   |
| `AppConfirmModal.vue.tpl`   | `components/app/AppConfirmModal.vue`                 |
| `AppCurrencyInput.vue.tpl`  | `components/app/AppCurrencyInput.vue`                |
| `AppDateInput.vue.tpl`      | `components/app/AppDateInput.vue`                    |
| `Dockerfile.tpl`            | `Dockerfile`                                         |
| `nginx.conf.tpl`            | `docker/nginx.conf`                                  |
| `auth-client.plugin.ts.tpl` | `plugins/auth-client.ts`                             |
| `use-auth.ts.tpl`           | `composables/useAuth.ts`                             |
| `auth-error.util.ts.tpl`    | `utils/auth-error.util.ts`                           |
| `middleware.ts.tpl`         | `middleware/<name>.ts`                               |
| `types.ts.tpl`              | `types/<entity-name>.types.ts`                       |
| `validation.ts.tpl`         | `schemas/<entity-name>.validation.ts`                |
| `composable.ts.tpl`         | `composables/use<EntityNames>.ts`                    |
| `form.vue.tpl`              | `components/<entity-name>/<EntityName>FormPanel.vue` |
| `component.vue.tpl`         | `components/<entity-name>/<Component>.vue`           |
| `page.vue.tpl`              | `pages/<entity-names>/index.vue`                     |
| `validation.spec.ts.tpl`    | `test/unit/schemas/<entity-name>.validation.spec.ts` |
| `composable.spec.ts.tpl`    | `test/nuxt/composables/use<EntityNames>.spec.ts`     |
| `form.spec.ts.tpl`          | `test/nuxt/components/<EntityName>FormPanel.spec.ts` |
| `e2e.spec.ts.tpl`           | `test/e2e/<entity-names>.spec.ts`                    |
| `e2e-fixture.json.tpl`      | `test/e2e/fixtures/<entity-names>.json`              |

Os oito primeiros, os utils, os componentes `App*` e os arquivos de deploy são infraestrutura compartilhada; crie-os uma vez, se o projeto ainda não os tiver.

Substitua os placeholders (exemplo para a entidade `Order`):

| Placeholder        | Formato                                     | Exemplo  |
| ------------------ | ------------------------------------------- | -------- |
| `{{EntityName}}`   | PascalCase, singular                        | `Order`  |
| `{{entityName}}`   | camelCase, singular                         | `order`  |
| `{{entity-name}}`  | kebab-case, singular                        | `order`  |
| `{{EntityNames}}`  | PascalCase, plural                          | `Orders` |
| `{{entity-names}}` | kebab-case, plural (também é a rota da API) | `orders` |

Não crie arquivos ou métodos vazios. Remova o que não for necessário.
