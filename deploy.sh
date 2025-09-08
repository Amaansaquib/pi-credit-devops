#!/bin/bash
set -e
CLUSTER_NAME=${1:-pi-credit-app-cluster}
SERVICE_NAME=${2:-pi-credit-app-service}
IMAGE_URI=${3}
echo "Deploying to ECS..."
echo "Cluster: $CLUSTER_NAME"
echo "Service: $SERVICE_NAME"
echo "Image: $IMAGE_URI"

# Update ECS service
aws ecs update-service     --cluster $CLUSTER_NAME     --service $SERVICE_NAME     --force-new-deployment

# Wait for deployment to complete
echo "Waiting for deployment to stabilize..."
aws ecs wait services-stable     --cluster $CLUSTER_NAME     --services $SERVICE_NAME

echo "Deployment completed successfully!"
