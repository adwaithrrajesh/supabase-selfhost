#!/bin/bash

# Supabase Production Deployment Script (Nginx + SSL)
# This script automates the setup and deployment of Supabase with Nginx on Contabo.

set -e

# 1. Configuration
DOCKER_DIR="supabase-docker/docker"
ENV_FILE="$DOCKER_DIR/.env"

echo "🌟 Starting Supabase Production Deployment..."

# 2. Check if .env exists
if [ ! -f "$ENV_FILE" ]; then
    echo "📄 .env file not found. Creating from example..."
    cp "$DOCKER_DIR/.env.example" "$ENV_FILE"
fi

# 3. Prompt for Domain and Email if not set
if ! grep -q "PROXY_DOMAIN=" "$ENV_FILE" || grep -q "PROXY_DOMAIN=your-domain.example.com" "$ENV_FILE"; then
    echo "🌐 Enter your domain name (e.g., supabase.example.com):"
    read -r PROXY_DOMAIN
    sed -i '' "s|PROXY_DOMAIN=.*|PROXY_DOMAIN=$PROXY_DOMAIN|g" "$ENV_FILE"
    sed -i '' "s|SUPABASE_PUBLIC_URL=.*|SUPABASE_PUBLIC_URL=https://$PROXY_DOMAIN|g" "$ENV_FILE"
    sed -i '' "s|API_EXTERNAL_URL=.*|API_EXTERNAL_URL=https://$PROXY_DOMAIN|g" "$ENV_FILE"
fi

if ! grep -q "CERTBOT_EMAIL=" "$ENV_FILE" || grep -q "CERTBOT_EMAIL=admin@example.com" "$ENV_FILE"; then
    echo "📧 Enter your email for SSL (Certbot) notifications:"
    read -r CERTBOT_EMAIL
    sed -i '' "s|CERTBOT_EMAIL=.*|CERTBOT_EMAIL=$CERTBOT_EMAIL|g" "$ENV_FILE"
fi

# 4. Generate Secrets (if still defaults)
if grep -q "your-super-secret-and-long-postgres-password" "$ENV_FILE"; then
    echo "🔑 Generating secure secrets..."
    # Using python script created earlier to get secrets
    SECRETS=$(python3 generate_secrets.py)
    
    # Extract values
    PG_PASS=$(echo "$SECRETS" | grep "POSTGRES_PASSWORD" | cut -d'=' -f2)
    JWT_SEC=$(echo "$SECRETS" | grep "JWT_SECRET" | cut -d'=' -f2)
    ANON=$(echo "$SECRETS" | grep "ANON_KEY" | cut -d'=' -f2)
    SERVICE=$(echo "$SECRETS" | grep "SERVICE_ROLE_KEY" | cut -d'=' -f2)

    # Update .env
    sed -i '' "s|POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=$PG_PASS|g" "$ENV_FILE"
    sed -i '' "s|JWT_SECRET=.*|JWT_SECRET=$JWT_SEC|g" "$ENV_FILE"
    sed -i '' "s|ANON_KEY=.*|ANON_KEY=$ANON|g" "$ENV_FILE"
    sed -i '' "s|SERVICE_ROLE_KEY=.*|SERVICE_ROLE_KEY=$SERVICE|g" "$ENV_FILE"
fi

# 5. Run it
echo "🚀 Deploying containers..."
cd "$DOCKER_DIR"
docker compose -f docker-compose.yml -f docker-compose.nginx.yml up -d

echo "✅ Deployment complete!"
echo "Supabase is now running with Nginx at https://$PROXY_DOMAIN"
echo "Check SSL status: docker compose logs -f nginx"
