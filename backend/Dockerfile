# Backend image: a multi-stage build that runs as the non-root "node" user.
# Settings (PORT, LOG_LEVEL, DATABASE_URL, ...) come from the environment at run time;
# the server refuses to start if one is missing. The Firebase service account key is never
# built in: mount it at run time and point FIREBASE_SERVICE_ACCOUNT_PATH at it.
# Admin role: node dist/integrations/firebase/grant-admin.js <email>

ARG NODE_IMAGE=node:24.23.0-alpine

# Stage 1: compile TypeScript to JavaScript.
FROM ${NODE_IMAGE} AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN npm run build

# Stage 2: production dependencies, compiled code and SQL migrations only.
# Migrations run with: node dist/db/migrate.js up
FROM ${NODE_IMAGE} AS runtime
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY migrations ./migrations
COPY --from=build /app/dist ./dist
USER node
CMD ["node", "dist/server.js"]
