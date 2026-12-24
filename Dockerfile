# Copyright (c) "Neo4j"
# Neo4j Sweden AB [http://neo4j.com]
# The Wikipedia subgraph (the Neo4j subgraph is grandstack-server with FEDERATION=true).
FROM node:24.24.0-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS build
WORKDIR /app
COPY package.json package-lock.json tsconfig.json ./
RUN npm ci
COPY wikipedia ./wikipedia
COPY tsconfig.build.json ./
RUN npm run build

FROM node:24.24.0-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202
WORKDIR /app
ENV NODE_ENV=production PORT=4010
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY --from=build /app/dist ./dist
HEALTHCHECK --interval=5s --timeout=3s --start-period=5s --retries=20 CMD node -e "fetch('http://localhost:4010/healthz').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
USER node
CMD ["node", "dist/wikipedia/index.js"]
