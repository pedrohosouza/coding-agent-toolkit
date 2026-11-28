# Observabilidade

## Regras

- Erros `5xx` e exceções inesperadas são registrados em um único ponto: o `HttpExceptionFilter` global.
- Use o `Logger` do Nest (`new Logger(HttpExceptionFilter.name)`); não espalhe `console.error(JSON.stringify(...))` pelo código.
- Em produção, o logger emite JSON estruturado (`new ConsoleLogger({ json: true })` no `NestFactory.create`, Nest 11+), uma linha por evento.
- O log de erro contém: `method`, `route` (path do handler, ex.: `/api/orders/:id`), `path` real, `statusCode`, `userId` e `organizationId` da sessão quando houver, `message` e `stack`.
- Nunca registre body, headers de autenticação, cookies, tokens, senhas ou dados pessoais.
- O cliente recebe apenas a mensagem genérica `Internal server error` com `INTERNAL_SERVER_ERROR`; detalhes ficam só no log.
- Erros `4xx` esperados (validação, não encontrado, proibido) não são logados como erro.
- Services não fazem `try/catch` só para logar e relançar; deixe a exceção subir até o filter.
- Jobs, schedulers e processors (fora do ciclo HTTP) usam o mesmo `Logger`, com o contexto do job no lugar da rota.

## Bootstrap

```ts
const app = await NestFactory.create<NestExpressApplication>(AppModule, {
  logger: new ConsoleLogger({ json: isProduction }),
  forceCloseConnections: true,
});
```

## Log no `HttpExceptionFilter`

```ts
private readonly logger = new Logger(HttpExceptionFilter.name);

private logUnexpectedError(exception: unknown, request: AuthenticatedRequest, statusCode: number): void {
  const error = exception instanceof Error ? exception : new Error(String(exception));

  this.logger.error(
    {
      message: error.message,
      method: request.method,
      route: request.route?.path,
      path: request.originalUrl,
      statusCode,
      userId: request.session?.user.id,
      organizationId: request.session?.session.activeOrganizationId,
    },
    error.stack,
  );
}
```

- Chame `logUnexpectedError` quando a exceção não for `HttpException` ou quando o status for `>= 500`.
- Ajuste os campos de sessão ao formato do Better Auth usado no projeto.
