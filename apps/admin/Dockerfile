# app.prayer.tools (runs migrations on boot). Build context is the repo root.
FROM oven/bun:1.3
WORKDIR /app
COPY . .
# Layers first: shared depends on the fetched mail layer as a workspace.
RUN cd apps/admin && bun scripts/sync-layers.ts && cd /app && bun install
RUN bun run --cwd apps/admin build
ENV NODE_ENV=production
EXPOSE 3000
# The commit this image was built from, reported by the health routes.
ARG PT_RELEASE=""
ENV PT_RELEASE=$PT_RELEASE
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD bun -e "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/_health/live').then(r => process.exit(r.ok ? 0 : 1), () => process.exit(1))"
# Bun: the boot migrations import the layers' .ts migration files.
CMD ["bun", "apps/admin/.output/server/index.mjs"]
