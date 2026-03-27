# ============================================================
# Snowflake React App Template - Makefile
# ============================================================
# Usage:
#   make build     - Build both Docker images
#   make push      - Tag and push images to Snowflake registry
#   make upload    - Upload service spec to Snowflake stage
#   make deploy    - Full deploy (push + upload + create service)
#   make status    - Check SPCS service status
#   make logs-fe   - Get frontend container logs
#   make logs-be   - Get backend container logs
#   make teardown  - Drop the SPCS service
#   make local     - Run locally with docker compose
# ============================================================

# Configuration - update these for your environment
# TODO: Set to your Snowflake registry — run: snow spcs image-registry url --connection <conn>
REGISTRY := <your-org>-<your-account>.registry.snowflakecomputing.com
REPO_PATH := react_app_db/public/react_app_repo
CONNECTION := myconnection
SERVICE_NAME := REACT_APP_DB.PUBLIC.REACT_APP_SERVICE

FRONTEND_IMAGE := react-app-frontend
BACKEND_IMAGE := react-app-backend
TAG := latest

FRONTEND_FULL := $(REGISTRY)/$(REPO_PATH)/$(FRONTEND_IMAGE):$(TAG)
BACKEND_FULL := $(REGISTRY)/$(REPO_PATH)/$(BACKEND_IMAGE):$(TAG)

.PHONY: build push upload deploy status logs-fe logs-be teardown local login

# Build both Docker images for linux/amd64
build:
	docker build --platform linux/amd64 -t $(FRONTEND_IMAGE):$(TAG) ./frontend
	docker build --platform linux/amd64 -t $(BACKEND_IMAGE):$(TAG) ./python

# Login to Snowflake image registry
login:
	snow spcs image-registry login --connection $(CONNECTION)

# Tag and push images to Snowflake registry
push: login
	docker tag $(FRONTEND_IMAGE):$(TAG) $(FRONTEND_FULL)
	docker tag $(BACKEND_IMAGE):$(TAG) $(BACKEND_FULL)
	docker push $(FRONTEND_FULL)
	docker push $(BACKEND_FULL)

# Upload service spec to Snowflake stage
upload:
	snow stage copy spcs/service-spec.yaml @REACT_APP_DB.PUBLIC.REACT_APP_STAGE --overwrite --connection $(CONNECTION)

# Full deployment: push images, upload spec, create service
deploy: push upload
	snow sql -q "$(shell cat spcs/deploy.sql)" --connection $(CONNECTION)

# Check service status
status:
	snow sql -q "SELECT SYSTEM\$$GET_SERVICE_STATUS('$(SERVICE_NAME)')" --connection $(CONNECTION)
	snow sql -q "SHOW ENDPOINTS IN SERVICE $(SERVICE_NAME)" --connection $(CONNECTION)

# Get frontend container logs
logs-fe:
	snow sql -q "SELECT SYSTEM\$$GET_SERVICE_LOGS('$(SERVICE_NAME)', 0, 'frontend', 100)" --connection $(CONNECTION)

# Get backend container logs
logs-be:
	snow sql -q "SELECT SYSTEM\$$GET_SERVICE_LOGS('$(SERVICE_NAME)', 0, 'backend', 100)" --connection $(CONNECTION)

# Teardown: drop the service
teardown:
	snow sql -q "DROP SERVICE IF EXISTS $(SERVICE_NAME)" --connection $(CONNECTION)

# Run locally with docker compose
local:
	docker compose up --build
