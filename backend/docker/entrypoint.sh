#!/usr/bin/env bash
set -euo pipefail

cd /var/www/html

# Ensure Laravel writable directories exist
mkdir -p \
  storage/app/public/foto-profil \
  storage/framework/cache/data \
  storage/framework/sessions \
  storage/framework/views \
  storage/logs \
  bootstrap/cache

# Recreate storage symlink cleanly for public profile photos
rm -rf public/storage && php artisan storage:link

# Cache configuration and routes for production performance
php artisan config:cache
php artisan route:cache

# Run pending database migrations
php artisan migrate --force

# Optionally run idempotent dummy seeder when explicitly enabled
if [ "${RUN_SEEDER:-false}" = "true" ]; then
  php artisan db:seed --force
fi

# Start HTTP server bound to Render's dynamic PORT (default 10000)
exec php artisan serve --host=0.0.0.0 --port="${PORT:-10000}"
