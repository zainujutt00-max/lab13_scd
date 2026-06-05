#!/usr/bin/env bash
# Lab 13: Volume-based deployment (WAR auto-deploys from host folder)
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_DIR="$PROJECT_DIR/tomcat-deploy"
WAR_NAME="lab13-1.0-SNAPSHOT.war"
CONTAINER_NAME="tomcat_server"
TOMCAT_IMAGE="tomcat:11-jdk17"
HOST_PORT="8080"

echo "==> Building WAR..."
cd "$PROJECT_DIR"
mvn clean package -q

echo "==> Copying WAR to volume mount folder..."
mkdir -p "$DEPLOY_DIR"
cp "$PROJECT_DIR/target/$WAR_NAME" "$DEPLOY_DIR/"

echo "==> Pulling Tomcat image ($TOMCAT_IMAGE)..."
docker pull "$TOMCAT_IMAGE"

echo "==> Stopping/removing existing container (if any)..."
docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

echo "==> Starting Tomcat with volume mount..."
docker run -d \
  -p "${HOST_PORT}:8080" \
  -v "$DEPLOY_DIR:/usr/local/tomcat/webapps" \
  --name "$CONTAINER_NAME" \
  "$TOMCAT_IMAGE"

echo "==> Waiting for Tomcat to deploy WAR..."
sleep 8

echo "==> Verifying deployment..."
docker exec "$CONTAINER_NAME" ls -la /usr/local/tomcat/webapps/
docker logs "$CONTAINER_NAME" --tail 20

echo ""
echo "Volume-based deployment complete!"
echo "  Deploy folder: $DEPLOY_DIR"
echo "  App URL:       http://localhost:${HOST_PORT}/lab13-1.0-SNAPSHOT/"
echo ""
echo "To redeploy: copy a new WAR into $DEPLOY_DIR and restart:"
echo "  docker restart $CONTAINER_NAME"
