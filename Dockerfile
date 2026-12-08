# Hage Janaazo app-versions admin — image for Coolify.
# Build context: the repository root (so the app's version files can be read).
#   Coolify: Build Pack "Dockerfile", Base Directory "/", Dockerfile Location "/Dockerfile" (defaults).
#   The Flutter app itself is not built here; this image is only the admin.

FROM node:22-alpine AS deps
WORKDIR /app
COPY admin/package.json admin/package-lock.json ./
RUN npm ci

FROM node:22-alpine AS build
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
COPY --from=deps /app/node_modules ./node_modules
COPY admin/ ./
RUN npm run build

FROM node:22-alpine AS run
WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=0.0.0.0 \
    PORT=3000 \
    PROJECT_ROOT=/app/project \
    RELEASES_DATA_FILE=/data/app-releases.json \
    ALLOW_VERSION_BUMP=false

RUN addgroup -S app && adduser -S app -G app && mkdir -p /data && chown app:app /data

COPY --from=build --chown=app:app /app/.next/standalone ./
COPY --from=build --chown=app:app /app/.next/static ./.next/static
# Bundled release records: seed for /data on first start.
COPY --chown=app:app admin/data ./data
# Only the files the admin reads from the Flutter project (read-only snapshot).
COPY pubspec.yaml ./project/pubspec.yaml
COPY lib/core/constants.dart ./project/lib/core/constants.dart
COPY assets/content/manifest.json ./project/assets/content/manifest.json
COPY android/app/build.gradle.kts ./project/android/app/build.gradle.kts

USER app
VOLUME ["/data"]
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s CMD wget -qO- http://127.0.0.1:3000/api/health >/dev/null || exit 1
CMD ["node", "server.js"]
