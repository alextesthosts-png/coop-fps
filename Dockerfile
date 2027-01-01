FROM node:20-alpine

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# Copy audio & 3D assets in a cached layer before JS/map code
COPY public/assets ./public/assets

COPY server.js db.js map.js ./
COPY maps ./maps
COPY public ./public

RUN mkdir -p /app/data && chown -R node:node /app/data

ENV NODE_ENV=production \
    PORT=3000

USER node
EXPOSE 3000
VOLUME ["/app/data"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

CMD ["node", "server.js"]