# result/Dockerfile
# Build a partir de result/:
#   docker build -t result:1.2.3 result/

# ---------- Build ----------
FROM node:22-slim AS build

WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1

# Dependências primeiro, para a camada ficar em cache até o lockfile mudar.
COPY package.json package-lock.json ./
RUN npm ci

# Código e build.
COPY . .
RUN npm run build

# ---------- Runtime ----------
FROM node:22-slim AS runtime

WORKDIR /app

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    PORT=8080 \
    HOSTNAME=0.0.0.0

# Servidor standalone (inclui server.js e as dependências necessárias).
COPY --from=build /app/.next/standalone ./
# Ficheiros estáticos e públicos, no sítio que o servidor espera.
COPY --from=build /app/.next/static ./.next/static
COPY --from=build /app/public ./public

USER node

EXPOSE 8080

CMD ["node", "server.js"]