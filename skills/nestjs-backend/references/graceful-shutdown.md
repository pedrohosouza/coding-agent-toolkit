# Graceful shutdown

## Regras

- Ao receber `SIGTERM` ou `SIGINT`, pare de aceitar novas requisições.
- Finalize requisições em andamento.
- Feche conexões de banco, cache e filas.
- Readiness deve mudar para indisponível antes do encerramento.
- Trate os sinais manualmente com `registerGracefulShutdown(app)`; não combine com `app.enableShutdownHooks()`, que reenvia o sinal ao próprio processo após o encerramento e dispararia o "segundo sinal".
- `app.close()` executa `onModuleDestroy`, `beforeApplicationShutdown` e `onApplicationShutdown`.
- Crie a aplicação com `forceCloseConnections: true`, para que conexões keep-alive ociosas não segurem o `app.close()`.
- Feche recursos em `onModuleDestroy` (ex.: `PrismaModule` executa `$disconnect()`).
- Registre um watchdog: se o encerramento passar de `SHUTDOWN_TIMEOUT_MS` (10s), force `process.exit(1)`.
- Um segundo `SIGTERM`/`SIGINT` durante o encerramento força a saída imediata.
- O timer do watchdog usa `.unref()`, para não manter o processo vivo se o encerramento terminar antes.

## `main.ts`

```ts
const SHUTDOWN_TIMEOUT_MS = 10_000;
const SHUTDOWN_SIGNALS: NodeJS.Signals[] = ['SIGINT', 'SIGTERM'];

function registerGracefulShutdown(app: INestApplication): void {
  const logger = new Logger('Bootstrap');
  let shuttingDown = false;

  const shutdown = async (signal: NodeJS.Signals): Promise<void> => {
    if (shuttingDown) {
      logger.warn(`Second ${signal} received, forcing exit`);
      process.exit(1);
    }

    shuttingDown = true;
    setTimeout(() => {
      logger.warn(`Graceful shutdown exceeded ${SHUTDOWN_TIMEOUT_MS}ms, forcing exit`);
      process.exit(1);
    }, SHUTDOWN_TIMEOUT_MS).unref();

    await app.close();
    process.exit(0);
  };

  for (const signal of SHUTDOWN_SIGNALS) {
    process.on(signal, (received: NodeJS.Signals) => void shutdown(received));
  }
}

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, {
    forceCloseConnections: true,
  });

  registerGracefulShutdown(app);

  await app.listen(app.get(ConfigService).getOrThrow<number>('PORT'));
}
void bootstrap();
```

- O watchdog só garante que o processo termine se algum `onModuleDestroy`/`beforeApplicationShutdown` travar.
- Mantenha o timeout abaixo do `stop_grace_period` do orquestrador (Docker usa 10s por padrão; ajuste o compose para algo maior, como `15s`).
