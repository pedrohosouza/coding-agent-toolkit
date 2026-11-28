# Observabilidade

## Logger

- `server/utils/logger.ts` (template `logger.util.ts.tpl`) é o único ponto de log do servidor; não use `console.*` nem `console.error(JSON.stringify(...))` espalhado.
- Cada linha é um JSON com `level`, `message`, `timestamp` (ISO) e `context`; `warn` e `error` vão para `stderr`, o resto para `stdout`.
- `message` é um identificador estável em snake_case (`server_error`, `client_error`, `job_failed`); dados variáveis vão em `context`.
- Use `serializeError()` para registrar `name`, `message` e `stack` de um erro.
- Nunca registre senha, token, cookie, header `authorization`, corpo de requisição inteiro nem dado pessoal sensível.

## Erros do servidor

- O plugin `server/plugins/error-handler.ts` registra todo erro `5xx` com `logger.error('server_error', ...)`, incluindo `statusCode`, `route` (`event.context.matchedRoute.path`), `method`, `userId` da sessão e o erro serializado com `stack`.
- Erros `4xx` são esperados e não são registrados como erro.
- A resposta HTTP nunca expõe stack nem mensagem interna; isso fica só no log.

## Erros do cliente (opcional)

- `POST /api/client-errors` (template `client-errors.post.ts.tpl`) recebe relatórios do plugin `app/plugins/client-errors.client.ts` (template `client-errors.plugin.ts.tpl`).
- O schema `shared/schemas/client-error.validation.ts` (template `client-error.validation.ts.tpl`) é estrito: só `source`, `route` (nome da rota) e `kind` (classe do erro). Não envie mensagem, stack, URL com query nem dados do usuário.
- A rota exige `Content-Type: application/json` e `Content-Length`, rejeita relatórios acima de 512 bytes com `413` e responde `204`.
- Adicione `/api/client-errors` ao `PUBLIC_PATH_PREFIXES` do `server/middleware/auth.ts`, mas não ao do `rate-limit.ts`: a rota fica sujeita ao limite público.
- O plugin deduplica o mesmo erro com `WeakSet`, usa `keepalive`, `credentials: 'omit'` e ignora falhas do envio.

## Templates

`logger.util.ts.tpl`, `error-handler.plugin.ts.tpl`, `client-error.validation.ts.tpl`, `client-errors.post.ts.tpl`, `client-errors.plugin.ts.tpl`.
