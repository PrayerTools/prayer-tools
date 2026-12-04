# Site domains, api., go., /my. Build context is the repo root.
FROM oven/bun:1.4 AS build
WORKDIR /app
# The mail kernel (@nuxtinator/mail) at the Nuxtinator tag layers.lock.json pins.
COPY apps/admin/layers.ts apps/admin/layers.lock.json apps/admin/
COPY apps/admin/scripts apps/admin/scripts
RUN cd apps/admin && bun scripts/sync-layers.ts --only mail
COPY package.json bun.lock bunfig.toml ./
# Bun requires every listed workspace to exist; their manifests are enough.
COPY apps/admin/package.json apps/admin/
COPY apps/worker/package.json apps/worker/
COPY apps/cli/package.json apps/cli/
COPY packages/shared packages/shared
COPY apps/public apps/public
RUN bun install --filter @prayertools/public
RUN bun run --cwd apps/public build

FROM node:22-slim
WORKDIR /app
COPY --from=build /app/apps/public/.output .output
ENV NODE_ENV=production
# A ceiling on the JavaScript heap, so one process can't take the droplet's
# memory; Docker restarts it if it's ever reached.
ENV NODE_OPTIONS=--max-old-space-size=1024
EXPOSE 3000
# The commit this image was built from, reported by the health routes.
ARG PT_RELEASE=""
ENV PT_RELEASE=$PT_RELEASE
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/_health/live').then(r => process.exit(r.ok ? 0 : 1), () => process.exit(1))"
CMD ["node", ".output/server/index.mjs"]
