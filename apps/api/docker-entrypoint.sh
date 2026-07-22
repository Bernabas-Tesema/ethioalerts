#!/bin/sh
set -e
cd /app

# Nest emits to dist/src when tsconfig includes both src/ and prisma/
MAIN_JS="dist/src/main.js"
WORKER_JS="dist/src/worker.js"
if [ ! -f "$MAIN_JS" ] && [ -f "dist/main.js" ]; then
  MAIN_JS="dist/main.js"
fi
if [ ! -f "$WORKER_JS" ] && [ -f "dist/worker.js" ]; then
  WORKER_JS="dist/worker.js"
fi

case "$1" in
  api)
    echo "Syncing database schema..."
    npx prisma db push --skip-generate
    echo "Starting EthioAlert API ($MAIN_JS)..."
    exec node "$MAIN_JS"
    ;;
  worker)
    echo "Starting EthioAlert worker ($WORKER_JS)..."
    exec node "$WORKER_JS"
    ;;
  *)
    exec "$@"
    ;;
esac
