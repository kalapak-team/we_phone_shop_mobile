#!/bin/bash
set -e

# Wait for PostgreSQL to be ready
echo "Waiting for PostgreSQL..."
until php -r "try { new PDO('pgsql:host=db;port=5432;dbname=we_phone_shop', 'wephoneshop', 'secret123'); echo 'ok'; } catch(Exception \$e) { exit(1); }" 2>/dev/null; do
    echo "PostgreSQL not ready, retrying in 2s..."
    sleep 2
done
echo "PostgreSQL is ready!"

# Generate app key if not set
php artisan key:generate --force --no-interaction 2>/dev/null || true

# Regenerate package discovery cache (bind mount may override built cache)
php artisan package:discover --ansi

# Clear and cache config
php artisan config:clear
php artisan cache:clear 2>/dev/null || true

# Install Sanctum (publish config) — no --force so existing files are not overwritten
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider" 2>/dev/null || true

# Run migrations (suppress errors for already-applied migrations)
php artisan migrate --force --no-interaction 2>/dev/null || true

echo "==================================="
echo "  We Phone Shop API is running!"
echo "  http://localhost:8000/api/v1"
echo "==================================="

# Start the development server
php artisan serve --host=0.0.0.0 --port=8000
