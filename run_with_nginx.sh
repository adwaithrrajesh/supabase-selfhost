#!/bin/bash

# Supabase Run Script with Nginx & SSL
# This script starts Supabase with the Nginx reverse proxy and Certbot.

set -e

DOCKER_DIR="supabase-docker/docker"

if [ ! -d "$DOCKER_DIR" ]; then
    echo "❌ Error: $DOCKER_DIR not found. Run setup.sh first."
    exit 1
fi

cd "$DOCKER_DIR"

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "❌ Error: .env file not found in $DOCKER_DIR. Please create it first."
    exit 1
fi

# Check for required Nginx variables in .env
if ! grep -q "PROXY_DOMAIN=" .env || ! grep -q "CERTBOT_EMAIL=" .env; then
    echo "⚠️  Warning: PROXY_DOMAIN or CERTBOT_EMAIL not found in .env."
    echo "Please add them to your .env file before running."
    exit 1
fi

echo "🚀 Starting Supabase with Nginx and SSL..."
docker compose -f docker-compose.yml -f docker-compose.nginx.yml up -d

echo "✅ Services started!"
echo "Nginx is now handling traffic on ports 80 and 443."
echo "Certbot will automatically attempt to obtain an SSL certificate for your domain."
echo ""
echo "Monitor logs with: docker compose logs -f nginx"
