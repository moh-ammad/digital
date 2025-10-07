#!/bin/bash

# Vtiger CRM Docker Setup Script
# This script installs dependencies and starts the Docker services

echo "Installing PHP dependencies..."
composer install

echo "Starting Docker services..."
docker-compose up -d

echo "Setup complete!"
echo "Access Vtiger CRM at http://localhost:8080"
echo "Follow the web installer to complete the setup."