#!/bin/bash
set -e
echo "Starting build process..."
# Navigate to application directory
cd application
# Build Docker image
echo "Building Docker image..."
docker build -t pi-credit-app .
# Run tests if they exist
if [ -f "test_app.py" ]; then
    echo "Running tests..."
    python -m pytest test_app.py -v
fi
echo "Build completed successfully!"
