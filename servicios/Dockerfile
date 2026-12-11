FROM node:22-alpine

ENV NODE_ENV=production \
    PUERTO=8080

WORKDIR /app

COPY package.json ./
COPY src ./src

# No se ejecuta como root.
USER node

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/health || exit 1

CMD ["node", "src/server.mjs"]