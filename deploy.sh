#!/bin/bash

# FastAPI to Azure Container Apps Deployment Script
# This script automates the deployment of the FastAPI application to Azure Container Apps

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-fastapi-postgres}"
LOCATION="${LOCATION:-spaincentral}"
ACR_NAME="${ACR_NAME:-fastapiregistry$(date +%s)}"
CONTAINER_APP_ENV="${CONTAINER_APP_ENV:-fastapi-env}"
CONTAINER_APP_NAME="${CONTAINER_APP_NAME:-fastapi-app}"
IMAGE_TAG="${IMAGE_TAG:-latest}"

# Database Configuration (optional - set CREATE_DATABASE=true to create PostgreSQL server)
CREATE_DATABASE=true
DB_SERVER_NAME="${DB_SERVER_NAME:-fastapi-postgres-$(date +%s)}"
DB_ADMIN_USER="${DB_ADMIN_USER:-azureuser}"
DB_ADMIN_PASSWORD="${DB_ADMIN_PASSWORD}"  # Must be provided if CREATE_DATABASE=true
DB_NAME="${DB_NAME:-fastapi_db}"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}FastAPI Azure Container Apps Deployment${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Configuration:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Location: $LOCATION"
echo "  ACR Name: $ACR_NAME"
echo "  Container App: $CONTAINER_APP_NAME"
echo "  Image Tag: $IMAGE_TAG"
echo ""

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo -e "${RED}Error: Azure CLI is not installed${NC}"
    exit 1
fi

# Check if logged in
if ! az account show &> /dev/null; then
    echo -e "${YELLOW}Not logged in to Azure. Running 'az login'...${NC}"
    az login
fi

echo -e "${GREEN}Step 1: Creating/Verifying Resource Group...${NC}"
az group create --name $RESOURCE_GROUP --location $LOCATION --output none
echo -e "${GREEN}✓ Resource group ready${NC}"
echo ""

# Optional: Create PostgreSQL Database
if [ "$CREATE_DATABASE" = "true" ]; then
    echo -e "${GREEN}Step 2: Creating Azure Database for PostgreSQL...${NC}"

    if [ -z "$DB_ADMIN_PASSWORD" ]; then
        echo -e "${RED}Error: DB_ADMIN_PASSWORD must be set when CREATE_DATABASE=true${NC}"
        echo "Example: export DB_ADMIN_PASSWORD='YourSecurePassword123!'"
        exit 1
    fi

    if az postgres flexible-server show --name $DB_SERVER_NAME --resource-group $RESOURCE_GROUP &> /dev/null; then
        echo -e "${YELLOW}Database server already exists, skipping creation${NC}"
    else
        echo -e "${YELLOW}Creating PostgreSQL Flexible Server (this may take 5-10 minutes)...${NC}"
        az postgres flexible-server create \
            --resource-group $RESOURCE_GROUP \
            --name $DB_SERVER_NAME \
            --location $LOCATION \
            --admin-user $DB_ADMIN_USER \
            --admin-password "$DB_ADMIN_PASSWORD" \
            --sku-name Standard_B1ms \
            --tier Burstable \
            --version 16 \
            --storage-size 32 \
            --public-access 0.0.0.0 \
            --yes \
            --output none

        echo -e "${GREEN}✓ PostgreSQL server created${NC}"

        # Create database
        az postgres flexible-server db create \
            --resource-group $RESOURCE_GROUP \
            --server-name $DB_SERVER_NAME \
            --database-name $DB_NAME \
            --output none

        echo -e "${GREEN}✓ Database '$DB_NAME' created${NC}"

        # Get server FQDN and construct connection string
        DB_SERVER_FQDN=$(az postgres flexible-server show \
            --resource-group $RESOURCE_GROUP \
            --name $DB_SERVER_NAME \
            --query "fullyQualifiedDomainName" \
            --output tsv)

        DATABASE_URL="postgresql+psycopg://$DB_ADMIN_USER:$DB_ADMIN_PASSWORD@$DB_SERVER_FQDN:5432/$DB_NAME?sslmode=require"

        echo -e "${GREEN}✓ Database connection string generated${NC}"
    fi
    echo ""
fi

STEP_NUM=3
if [ "$CREATE_DATABASE" = "true" ]; then
    STEP_NUM=4
fi

echo -e "${GREEN}Step $STEP_NUM: Creating Azure Container Registry...${NC}"
if az acr show --name $ACR_NAME --resource-group $RESOURCE_GROUP &> /dev/null; then
    echo -e "${YELLOW}ACR already exists, skipping creation${NC}"
else
    az acr create \
        --resource-group $RESOURCE_GROUP \
        --name $ACR_NAME \
        --sku Basic \
        --admin-enabled true \
        --output none
    echo -e "${GREEN}✓ ACR created${NC}"
fi
echo ""

STEP_NUM=$((STEP_NUM + 1))
echo -e "${GREEN}Step $STEP_NUM: Building and pushing Docker image...${NC}"
az acr build \
    --registry $ACR_NAME \
    --image fastapi-app:$IMAGE_TAG \
    --file Dockerfile \
    . \
    --output table
echo -e "${GREEN}✓ Image built and pushed${NC}"
echo ""

STEP_NUM=$((STEP_NUM + 1))
echo -e "${GREEN}Step $STEP_NUM: Creating Container Apps Environment...${NC}"
if az containerapp env show --name $CONTAINER_APP_ENV --resource-group $RESOURCE_GROUP &> /dev/null; then
    echo -e "${YELLOW}Environment already exists, skipping creation${NC}"
else
    az containerapp env create \
        --name $CONTAINER_APP_ENV \
        --resource-group $RESOURCE_GROUP \
        --location $LOCATION \
        --output none
    echo -e "${GREEN}✓ Environment created${NC}"
fi
echo ""

STEP_NUM=$((STEP_NUM + 1))
echo -e "${GREEN}Step $STEP_NUM: Getting ACR credentials...${NC}"
ACR_SERVER=$(az acr show --name $ACR_NAME --query loginServer -o tsv)
ACR_USERNAME=$(az acr credential show --name $ACR_NAME --query username -o tsv)
ACR_PASSWORD=$(az acr credential show --name $ACR_NAME --query "passwords[0].value" -o tsv)
echo -e "${GREEN}✓ Credentials retrieved${NC}"
echo ""

STEP_NUM=$((STEP_NUM + 1))
echo -e "${GREEN}Step $STEP_NUM: Deploying Container App...${NC}"
if az containerapp show --name $CONTAINER_APP_NAME --resource-group $RESOURCE_GROUP &> /dev/null; then
    echo -e "${YELLOW}Container App exists, updating...${NC}"
    az containerapp update \
        --name $CONTAINER_APP_NAME \
        --resource-group $RESOURCE_GROUP \
        --image "$ACR_SERVER/fastapi-app:$IMAGE_TAG" \
        --output none
    echo -e "${GREEN}✓ Container App updated${NC}"
else
    echo -e "${YELLOW}Creating new Container App...${NC}"
    az containerapp create \
        --name $CONTAINER_APP_NAME \
        --resource-group $RESOURCE_GROUP \
        --environment $CONTAINER_APP_ENV \
        --image "$ACR_SERVER/fastapi-app:$IMAGE_TAG" \
        --target-port 8000 \
        --ingress external \
        --registry-server $ACR_SERVER \
        --registry-username $ACR_USERNAME \
        --registry-password $ACR_PASSWORD \
        --cpu 0.5 \
        --memory 1.0Gi \
        --min-replicas 1 \
        --max-replicas 3 \
        --output none
    echo -e "${GREEN}✓ Container App created${NC}"
fi
echo ""

echo -e "${YELLOW}========================================${NC}"
echo -e "${YELLOW}Configure Environment Variables${NC}"
echo -e "${YELLOW}========================================${NC}"
echo ""

if [ "$CREATE_DATABASE" = "true" ] && [ -n "$DATABASE_URL" ]; then
    echo "Configuring database connection automatically..."

    # Set the secret
    az containerapp secret set \
        --name $CONTAINER_APP_NAME \
        --resource-group $RESOURCE_GROUP \
        --secrets database-url="$DATABASE_URL" \
        --output none

    # Update environment variables
    az containerapp update \
        --name $CONTAINER_APP_NAME \
        --resource-group $RESOURCE_GROUP \
        --set-env-vars \
          DATABASE_URL="secretref:database-url" \
          APP_NAME="FastAPI on Azure Container Apps" \
          DEBUG="false" \
        --output none

    echo -e "${GREEN}✓ Database connection configured${NC}"
    echo ""
    echo "Database Details:"
    echo "  Server: $DB_SERVER_FQDN"
    echo "  Database: $DB_NAME"
    echo "  User: $DB_ADMIN_USER"
    echo ""
else
    echo "To configure your database connection manually, run:"
    echo ""
    echo -e "${GREEN}az containerapp secret set \\${NC}"
    echo -e "${GREEN}  --name $CONTAINER_APP_NAME \\${NC}"
    echo -e "${GREEN}  --resource-group $RESOURCE_GROUP \\${NC}"
    echo -e "${GREEN}  --secrets database-url=\"YOUR_DATABASE_URL_HERE\"${NC}"
    echo ""
    echo -e "${GREEN}az containerapp update \\${NC}"
    echo -e "${GREEN}  --name $CONTAINER_APP_NAME \\${NC}"
    echo -e "${GREEN}  --resource-group $RESOURCE_GROUP \\${NC}"
    echo -e "${GREEN}  --set-env-vars \\${NC}"
    echo -e "${GREEN}    DATABASE_URL=\"secretref:database-url\" \\${NC}"
    echo -e "${GREEN}    APP_NAME=\"FastAPI on Azure\" \\${NC}"
    echo -e "${GREEN}    DEBUG=\"false\"${NC}"
    echo ""
fi

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Get the app URL
APP_URL=$(az containerapp show \
    --name $CONTAINER_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --query properties.configuration.ingress.fqdn \
    --output tsv)

echo "Application URL: https://$APP_URL"
echo "API Docs: https://$APP_URL/docs"
echo "Health Check: https://$APP_URL/health"
echo ""

if [ "$CREATE_DATABASE" != "true" ]; then
    echo -e "${YELLOW}Note: Don't forget to configure the DATABASE_URL secret!${NC}"
fi
