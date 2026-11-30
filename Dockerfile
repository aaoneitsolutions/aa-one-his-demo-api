FROM node:24-bookworm-slim AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

FROM node:24-bookworm-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000
COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
COPY db ./db
COPY scripts/migrate.mjs ./scripts/migrate.mjs
COPY scripts/create-synthetic-demo-user.mjs ./scripts/create-synthetic-demo-user.mjs
EXPOSE 3000
CMD ["sh", "-c", "node scripts/migrate.mjs && (test \"$ALLOW_SYNTHETIC_DEMO_SEED\" = \"true\" && node scripts/create-synthetic-demo-user.mjs || true) && node dist/main.js"]
