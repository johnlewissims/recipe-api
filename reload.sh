#!/bin/bash
# Quick reload script for development
echo "Reloading web container..."
docker-compose restart web
echo "✓ Done! Your changes are live."
