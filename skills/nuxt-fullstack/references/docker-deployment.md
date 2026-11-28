# Docker e deploy

## Regras

- O app roda em um único container de runtime, gerado pelo `Dockerfile` multi-stage na raiz (template `Dockerfile.tpl`); o Nitro serve frontend SSR e API.
- Use imagem base `node` alpine na mesma major usada no desenvolvimento.
- Estágios: `base` (`openssl`, `tzdata`, `TZ`), `deps` (`npm ci --ignore-scripts`), `build` (`nuxt prepare`, `prisma:generate`, `build`), `prisma-cli` e `runtime`.
- Instale com `npm ci --ignore-scripts` (o `postinstall` do Nuxt precisa do código-fonte) e rode `npx nuxt prepare` depois de copiar o código.
- O `runtime` copia `.output/` (o Nitro já embute as dependências do app), `prisma.config.ts`, `schema.prisma`, `migrations/` e o `node_modules` do estágio `prisma-cli`; nunca copie `app/`, `server/`, `.env` nem o `node_modules` do build.
- O container aplica migrations no start: `CMD` executa `npx prisma migrate deploy && exec node .output/server/index.mjs`. Se a migration falhar, o app não sobe.
- O `prisma-cli` é mínimo: instala só a CLI `prisma` na versão do `package.json`.
- A CLI `prisma` fica em `dependencies` para o estágio `prisma-cli` resolver a versão.
- Nunca use `migrate dev` nem `migrate reset` em container.
- O `runtime` define `NODE_ENV=production`, `HOST=0.0.0.0`, `PORT` e roda como `USER node`, com arquivos copiados via `--chown=node:node`.
- `TZ` é fixo (o mesmo `APP_TIMEZONE` do app) em todos os estágios; veja `references/money-dates.md`.
- `HEALTHCHECK` usa `node -e "fetch(...)"` contra `/api/health/readiness`; não instale `curl` nem dependa de `wget`. Orquestradores usam `/api/health/liveness` para reinício.
- Variáveis `NUXT_*` e demais segredos são injetados pelo ambiente em runtime; nunca entram na imagem nem no build.
- Mantenha `.dockerignore` com `node_modules`, `.nuxt`, `.output`, `server/generated`, `coverage`, `test`, `playwright-report`, `test-results`, `.env` e `.env.test`.
- Postgres local é provido por `docker-compose.yml`, com a mesma major de produção (18, por causa do `uuidv7()`), `healthcheck` com `pg_isready` e volume nomeado.
- Credenciais do compose servem apenas para desenvolvimento local.
- O encerramento gracioso do Nitro (`SIGTERM`) está em `references/graceful-shutdown.md`.

## Dockerfile

Use `templates/Dockerfile.tpl` como base.

## docker-compose.yml

```yaml
services:
  app:
    build:
      context: .
      target: runtime
    restart: unless-stopped
    env_file: .env
    environment:
      NUXT_DATABASE_URL: postgresql://postgres:postgres@postgres:5432/postgres
    ports:
      - '3000:3000'
    depends_on:
      postgres:
        condition: service_healthy
    healthcheck:
      test:
        [
          'CMD',
          'node',
          '-e',
          "fetch('http://127.0.0.1:3000/api/health/readiness').then((r) => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"
        ]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s

  postgres:
    image: postgres:18-alpine
    restart: unless-stopped
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: postgres
    ports:
      - '5432:5432'
    volumes:
      - postgres-data:/var/lib/postgresql
    healthcheck:
      test: ['CMD-SHELL', 'pg_isready -U postgres -d postgres']
      interval: 5s
      timeout: 5s
      retries: 10

volumes:
  postgres-data:
```

## Comandos

- `docker compose up -d postgres`: sobe só o Postgres para desenvolvimento com `npm run dev`.
- `docker compose up -d --build`: sobe app e Postgres.
- `npm run build`: gera `.output/`.
- `node .output/server/index.mjs`: executa o build localmente.
