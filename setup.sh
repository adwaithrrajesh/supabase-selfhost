#!/bin/bash

# Supabase Self-Hosting Setup Script for Contabo
# This script clones the official Supabase repository and prepares the Docker setup.

set -e

# Configuration
REPO_URL="https://github.com/supabase/supabase.git"
TARGET_DIR="supabase-docker"

echo "🚀 Starting Supabase self-hosting setup..."

# Check prerequisites
if ! command -v git &> /dev/null; then
    echo "❌ Error: git is not installed. Please install git first."
    exit 1
fi

if ! command -v docker &> /dev/null; then
    echo "❌ Error: docker is not installed. Please install docker first."
    exit 1
fi

# Clone the repository
if [ -d "$TARGET_DIR" ]; then
    echo "📂 Directory $TARGET_DIR already exists. Pulling latest changes..."
    cd "$TARGET_DIR" && git pull && cd ..
else
    echo "📂 Cloning Supabase repository..."
    git clone --depth 1 "$REPO_URL" "$TARGET_DIR"
fi

# Move to the docker directory
cd "$TARGET_DIR/docker"

# Copy example env if not present
if [ ! -f ".env" ]; then
    echo "📄 Creating .env file from .env.example..."
    cp .env.example .env
else
    echo "📄 .env file already exists. Skipping copy."
fi

echo "✅ Setup complete!"
echo ""
echo "Next steps for Contabo:"
echo "1. Edit the .env file with your specific credentials and domain."
echo "2. Generate secure secrets for JWT_SECRET, ANON_KEY, and SERVICE_ROLE_KEY."
echo "3. Run 'docker compose up -d' to start the services."
echo ""
echo "Manual Configuration Tip:"
echo "- Ensure port 8000 is accessible for Supabase Studio."
echo "- Consider using a reverse proxy (like Nginx/Caddy) with SSL for production."
