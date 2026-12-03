# =============================================================================
# API Meu Dinheirinho — build em múltiplos estágios.
#
# Imagem final carrega só o JavaScript compilado e as dependências de produção:
# sem TypeScript, sem tsx, sem código-fonte. Menos superfície e menos CVE para
# acompanhar.
#
# Base `slim` (Debian) e não `alpine` de propósito: o Prisma precisa de motores
# nativos compilados por libc, e no Alpine (musl) isso exige configurar
# binaryTargets à mão. Debian evita essa classe inteira de dor de cabeça.
# =============================================================================

# ---------- estágio 1: dependências completas e compilação ----------
FROM node:22-slim AS build

# O Prisma usa OpenSSL para detectar a plataforma e gerar o motor certo.
RUN apt-get update && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copiar só os manifestos primeiro aproveita o cache: enquanto as dependências
# não mudarem, o npm ci não roda de novo a cada alteração de código.
COPY package.json package-lock.json ./
RUN npm ci

# O schema precisa vir antes do generate.
COPY prisma ./prisma
RUN npx prisma generate

COPY tsconfig.json ./
COPY src ./src
RUN npm run build

# Reinstala só o que roda em produção, para copiar ao estágio final.
RUN npm ci --omit=dev && npx prisma generate


# ---------- estágio 2: imagem de execução ----------
FROM node:22-slim AS runtime

RUN apt-get update && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production
WORKDIR /app

# A imagem do Node já traz o usuário `node` (uid 1000). Rodar como root dentro
# do container é desnecessário aqui.
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --from=build --chown=node:node /app/prisma ./prisma
COPY --from=build --chown=node:node /app/package.json ./package.json

# As migrations rodam na subida, com `migrate deploy` (aplica o que já existe)
# e nunca `migrate dev` (que gera migration nova e pode pedir reset).
# Em uma instância só isso é seguro; com várias réplicas, migrar vira passo
# separado do deploy para duas não aplicarem ao mesmo tempo.
COPY --chown=node:node docker-entrypoint.sh ./
RUN chmod +x docker-entrypoint.sh

USER node
EXPOSE 3000

# O /health não exige token nem banco: serve exatamente para dizer se o
# processo está de pé.
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3000/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

ENTRYPOINT ["./docker-entrypoint.sh"]
CMD ["node", "dist/server.js"]
