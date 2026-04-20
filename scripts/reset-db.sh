#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# scripts/reset-db.sh — Drop and recreate the HR database from scratch.
#
# WARNING: Destroys ALL data. For development use only.
#
# Usage:
#   bash scripts/reset-db.sh
# ─────────────────────────────────────────────────────────────────────────────

set -euo pipefail

DB_PASS="${DB_PASS:-root123}"
CONTAINER="${DB_CONTAINER:-hr_db}"

echo "⚠️  This will DELETE all data in hr_system. Press Ctrl+C to abort."
sleep 3

echo "Dropping and recreating database..."
docker exec "$CONTAINER" mysql -u root -p"$DB_PASS" -e "
  DROP DATABASE IF EXISTS hr_system;
  CREATE DATABASE hr_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
"

echo "Running init.sql..."
docker exec -i "$CONTAINER" mysql -u root -p"$DB_PASS" hr_system < init.sql

echo "Re-seeding data..."
docker-compose exec app node seed.js

echo "✅ Database reset complete."
