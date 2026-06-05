#!/usr/bin/env bash
# Lab 13: Deploy lab13 WAR to Dockerized Tomcat
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WAR_NAME="lab13-1.0-SNAPSHOT.war"
CONTAINER_NAME="tomcat_server"
# This project uses Jakarta EE 11 (jakarta.* namespace). Tomcat 9 only supports javax.*.
# Use Tomcat 11 for compatibility; change to tomcat:9 only for javax-based apps.
TOMCAT_IMAGE="tomcat:11-jdk17"
HOST_PORT="8080"

echo "==> Building WAR..."
cd "$PROJECT_DIR"
mvn clean package -q

echo "==> Pulling Tomcat image ($TOMCAT_IMAGE)..."
docker pull "$TOMCAT_IMAGE"

echo "==> Stopping/removing existing container (if any)..."
docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

echo "==> Starting Tomcat container..."
docker run -d -p "${HOST_PORT}:8080" --name "$CONTAINER_NAME" "$TOMCAT_IMAGE"

echo "==> Copying WAR into container..."
docker cp "$PROJECT_DIR/target/$WAR_NAME" "$CONTAINER_NAME:/usr/local/tomcat/webapps/"

echo "==> Restarting container to deploy WAR..."
docker restart "$CONTAINER_NAME"

echo "==> Waiting for Tomcat to unpack WAR..."
sleep 5

echo "==> Verifying deployment..."
docker exec "$CONTAINER_NAME" ls -la /usr/local/tomcat/webapps/

echo ""
echo "Deployment complete!"
echo "  App URL:  http://localhost:${HOST_PORT}/lab13-1.0-SNAPSHOT/"
echo "  REST API: http://localhost:${HOST_PORT}/lab13-1.0-SNAPSHOT/resources/jakartaee11"
echo ""
echo "Optional - deploy as default app (ROOT):"
echo "  docker exec $CONTAINER_NAME bash -c 'cd /usr/local/tomcat/webapps && mv $WAR_NAME ROOT.war'"
echo "  docker restart $CONTAINER_NAME"
echo "  Then access: http://localhost:${HOST_PORT}/"
