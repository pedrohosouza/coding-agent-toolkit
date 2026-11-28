FROM node:24-alpine AS base
WORKDIR /app
ENV NPM_CONFIG_UPDATE_NOTIFIER=false NPM_CONFIG_FUND=false TZ=America/Sao_Paulo
RUN apk add --no-cache openssl tzdata

FROM base AS deps
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts

FROM deps AS build
COPY . .
RUN npx nuxt prepare && npm run prisma:generate && npm run build

FROM base AS prisma-cli
COPY package.json ./
RUN node -e "const p = require('./package.json'); require('node:fs').writeFileSync('package.json', JSON.stringify({ name: 'migrations', private: true, dependencies: { prisma: p.dependencies.prisma } }))" \
  && npm install --omit=dev --ignore-scripts

FROM base AS runtime
ENV NODE_ENV=production HOST=0.0.0.0 PORT=3000
COPY --from=prisma-cli --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node prisma.config.ts ./
COPY --chown=node:node prisma/schema.prisma ./prisma/schema.prisma
COPY --chown=node:node prisma/migrations ./prisma/migrations
COPY --from=build --chown=node:node /app/.output ./.output
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3000/api/health/readiness').then((r) => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"
CMD ["sh", "-c", "npx prisma migrate deploy && exec node .output/server/index.mjs"]
