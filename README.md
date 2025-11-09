# FastAPI with Azure Database for PostgreSQL and CI/CD for Azure Container Apps

REST API built with FastAPI and Azure Database for PostgreSQL, deployed to Azure Container Apps with CI/CD automation.

## 📑 Table of Contents

- [Architecture](#architecture)
- [Technologies](#technologies)
- [Features](#features)
- [Project Structure](#project-structure)
- [Requirements](#requirements)
- [Installation](#installation)
- [Running Locally](#running-locally)
  - [Without Database (API Documentation Only)](#without-database-api-documentation-only)
  - [With SQLite (Easiest - No Docker Required)](#with-sqlite-easiest---no-docker-required)
  - [With Docker Compose (Recommended for PostgreSQL Development)](#with-docker-compose-recommended-for-postgresql-development)
  - [With Local PostgreSQL](#with-local-postgresql)
- [API Endpoints](#api-endpoints)
- [Data Model](#data-model)
- [Azure Database for PostgreSQL Setup](#-azure-database-for-postgresql---flexible-server-setup)
  - [Prerequisites](#prerequisites)
  - [Step-by-Step Guide](#step-1-create-azure-database-for-postgresql---flexible-server)
  - [Cost Optimization](#cost-optimization)
  - [Troubleshooting](#troubleshooting)
- [Docker Containerization](#-docker-containerization)
- [Azure Container Apps Deployment](#️-azure-container-apps-deployment)
  - [Automated Deployment Script](#-automated-deployment-script-easiest---recommended)
  - [Manual Deployment Options](#option-2-manual-quick-deployment)
  - [Scaling & Monitoring](#scaling-configuration)
- [Development](#development)
- [Environment Variables](#environment-variables)
- [License](#license)
- [Contributing](#contributing)

## Architecture

This project demonstrates a modern cloud-native application architecture:

- **Backend API**: FastAPI with async support
- **Database**: Azure Cosmos DB for PostgreSQL (distributed PostgreSQL)
- **ORM**: SQLAlchemy 2.0 with async capabilities
- **Containerization**: Docker for consistent deployment
- **Cloud Platform**: Azure Container Apps (serverless containers)
- **CI/CD**: Automated deployment pipeline to Azure

## Technologies

- **Backend**: Python 3.14, FastAPI
- **ORM**: SQLAlchemy 2.0 (async)
- **Database Driver**: Psycopg 3 (async PostgreSQL driver)
- **Database**: Azure Cosmos DB for PostgreSQL
- **Containerization**: Docker
- **Deployment**: Azure Container Apps (ACA)
- **Package Manager**: uv (fast Python package manager)

## Features

- **3 REST Endpoints**:

  - `POST /items` - Create a new item
  - `GET /items/{id}` - Get item by ID
  - `GET /items` - Get all items (with pagination)

- **Automatic API Documentation**: Interactive docs at `/docs` (Swagger UI)
- **Health Checks**: Endpoints at `/` and `/health`
- **Async Database Operations**: Non-blocking database queries
- **Automatic Schema Migrations**: Tables created on startup
- **CORS Support**: Configured for cross-origin requests
- **Environment-based Configuration**: Using `.env` files

## Project Structure

```
.
├── app/
│   ├── __init__.py
│   ├── main.py                 # FastAPI application entry point
│   ├── api/
│   │   ├── __init__.py
│   │   └── items.py           # Item endpoints
│   ├── core/
│   │   ├── __init__.py
│   │   ├── config.py          # Settings and configuration
│   │   └── database.py        # Async database connection
│   ├── models/
│   │   ├── __init__.py
│   │   └── item.py            # SQLAlchemy models
│   └── schemas/
│       ├── __init__.py
│       └── item.py            # Pydantic schemas
├── pyproject.toml             # Project dependencies
├── .env.example               # Environment variables template
└── README.md
```

## Requirements

- Python 3.14+
- uv (Python package manager)
- Azure Cosmos DB for PostgreSQL instance (for production)
- Docker (for containerization)

## Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd cosmosDBPostgressFastApiACA
```

2. Install dependencies using uv:

```bash
uv sync
```

3. Create a `.env` file from the example (optional for local development):

```bash
cp .env.example .env
```

4. (Optional) Update the `.env` file with your Azure Cosmos DB for PostgreSQL connection string:

```env
DATABASE_URL=postgresql+psycopg://citus:password@c-mycosmosdb.postgres.database.azure.com:5432/citus?sslmode=require
```

## Running Locally

### 🧮 Without Database (API Documentation Only)

Activate env in Windows PowerShell:

```bash
.venv\Scripts\Activate.ps1
```

You can start the API without a database connection to explore the API documentation:

```bash
uvicorn app.main:app --reload
```

The API will start successfully and show a warning that the database is not available. You can still:

- View the API documentation at http://localhost:8000/docs
- Test the health check endpoints
- Explore the API structure

**Note**: Item endpoints (`/items`) will fail with database errors until you configure a valid `DATABASE_URL`.

### 💾 With SQLite (Easiest - No Docker Required)

The simplest way to test the API with a database locally:

```bash
# Install aiosqlite if not already installed
uv sync

# Copy the SQLite environment file
cp .env.sqlite .env

# Activate env in Windows PowerShell:
.venv\Scripts\Activate.ps1

# Start the FastAPI application
uvicorn app.main:app --reload
```

This creates a local `fastapi.db` file with SQLite. Perfect for development and testing without Docker.

**Note**: SQLite is for local development only. Use PostgreSQL for production.

### 💾 With Docker Compose (Recommended for PostgreSQL Development)

If Docker networking is working properly:

```bash
# Start PostgreSQL in the background
docker-compose up

# Copy the local environment file
cp .env.local .env

# Activate env in Windows PowerShell:
.venv\Scripts\Activate.ps1

# Start the FastAPI application
uvicorn app.main:app --reload
```

To stop the database:

```bash
docker-compose down
```

To stop and remove all data:

```bash
docker-compose down -v
```

**Troubleshooting Docker**: If you get connection errors pulling images, check:

- Docker Desktop is running
- Your network/firewall allows Docker Hub access
- Try restarting Docker Desktop
- Use the SQLite option above as an alternative

## API Endpoints

### Health Check

```http
GET /
GET /health
```

### Items

#### Create Item

```http
POST /items
Content-Type: application/json

{
  "name": "Product Name",
  "description": "Product description",
  "price": 1999
}
```

#### Get Item by ID

```http
GET /items/{item_id}
```

#### Get All Items

```http
GET /items?skip=0&limit=100
```

## Data Model

### Item

- `id` (int): Auto-generated primary key
- `name` (string): Item name (required, max 255 chars)
- `description` (string): Item description (optional, max 1000 chars)
- `price` (int): Price in cents (required, >= 0)
- `created_at` (datetime): Automatic timestamp
- `updated_at` (datetime): Automatic timestamp (updates on modification)

## 💾 Azure Database for PostgreSQL - Flexible Server Setup

This project uses **Azure Database for PostgreSQL - Flexible Server**, which provides:

- **Fully Managed PostgreSQL**: Standard PostgreSQL 16 compatibility
- **High Availability**: Built-in redundancy and automatic failover (optional)
- **Flexible Performance**: Burstable, General Purpose, and Memory Optimized tiers
- **Cost-Effective**: Starting at ~$12-15/month for development
- **Auto-scaling**: Compute and storage can be scaled independently
- **Managed Service**: Automated backups, patching, and monitoring

> **Note**: Azure Cosmos DB for PostgreSQL is deprecated. This project uses the recommended Azure Database for PostgreSQL - Flexible Server instead.

### Prerequisites

- Azure CLI installed ([Install Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli))
- An active Azure subscription
- Azure CLI logged in: `az login`

### Step 1: Create Azure Database for PostgreSQL - Flexible Server

```bash
# Set variables
RESOURCE_GROUP="rg-fastapi-postgres"
LOCATION="spaincentral"
SERVER_NAME="fastapi-postgres-$(date +%s)"  # Unique name with timestamp
ADMIN_USER="azureuser"
ADMIN_PASSWORD="YourSecurePassword123!"  # Change this to a secure password
DATABASE_NAME="fastapi_db"

# Create resource group
az group create \
  --name $RESOURCE_GROUP \
  --location $LOCATION

# Create PostgreSQL Flexible Server (Burstable tier for development)
az postgres flexible-server create \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME \
  --location $LOCATION \
  --admin-user $ADMIN_USER \
  --admin-password $ADMIN_PASSWORD \
  --sku-name Standard_B1ms \
  --tier Burstable \
  --version 16 \
  --storage-size 32 \
  --public-access 0.0.0.0 \
  --high-availability Disabled \
  --yes

# Create database
az postgres flexible-server db create \
  --resource-group $RESOURCE_GROUP \
  --server-name $SERVER_NAME \
  --database-name $DATABASE_NAME

# This will take 5-10 minutes to provision
```

**Pricing Tiers**:

- **Burstable (B1ms)**: ~$12-15/month - Perfect for development
- **General Purpose (D2s_v3)**: ~$90/month - Production workloads
- **Memory Optimized**: For high-performance scenarios

### Step 2: Configure Firewall Rules

Allow your local IP and Azure services to connect:

```bash
# Get your current public IP
MY_IP=$(curl -s https://api.ipify.org)

# Add firewall rule for your IP
az postgres flexible-server firewall-rule create \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME \
  --rule-name "AllowMyIP" \
  --start-ip-address $MY_IP \
  --end-ip-address $MY_IP

# Allow Azure services (0.0.0.0-0.0.0.0 is the special Azure services range)
az postgres flexible-server firewall-rule create \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME \
  --rule-name "AllowAllAzureIPs" \
  --start-ip-address "0.0.0.0" \
  --end-ip-address "0.0.0.0"
```

### Step 3: Get Connection Details

```bash
# Get the server FQDN (Fully Qualified Domain Name)
az postgres flexible-server show \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME \
  --query "fullyQualifiedDomainName" \
  --output tsv

# The output will be something like:
# fastapi-postgres-1234567890.postgres.database.azure.com
```

### Step 4: Configure Your Application

Create a `.env` file in your project root with the connection string:

```env
DATABASE_URL=postgresql+psycopg://azureuser:YourSecurePassword123!@fastapi-postgres-1234567890.postgres.database.azure.com:5432/fastapi_db?sslmode=require
APP_NAME="FastAPI with Azure Database for PostgreSQL"
DEBUG=False
```

**Connection string format:**

```
postgresql+psycopg://<admin_user>:<admin_password>@<server_fqdn>:5432/<database_name>?sslmode=require
```

Replace:

- `<admin_user>`: The administrator username (e.g., `azureuser`)
- `<admin_password>`: Your secure password
- `<server_fqdn>`: The fully qualified domain name from Step 3
- `<database_name>`: The database name (e.g., `fastapi_db`)

### Step 5: Test the Connection

Start your application:

```bash
uvicorn app.main:app --reload
```

You should see:

```
✅ Database connection successful - tables created
```

Visit http://localhost:8000/docs and test the API endpoints.

### Step 6: Verify Database Tables

You can connect to your database using `psql`:

```bash
# Install psql if not already installed
# Windows: Install PostgreSQL from https://www.postgresql.org/download/windows/
# Mac: brew install postgresql
# Linux: sudo apt-get install postgresql-client

# Connect to the database
psql "postgresql://azureuser:YourSecurePassword123!@fastapi-postgres-1234567890.postgres.database.azure.com:5432/fastapi_db?sslmode=require"

# Once connected, check tables
\dt

# You should see:
#  Schema |  Name  | Type  | Owner
# --------+--------+-------+-----------
#  public | items  | table | azureuser
```

### Cost Optimization

**Burstable tier (Standard_B1ms)** - Recommended for development:

- **~$12-15/month** (much cheaper than deprecated Cosmos DB for PostgreSQL)
- 1 vCore, 2 GiB RAM, 32 GiB storage
- Auto-pause not available, but very affordable

To minimize costs during development:

```bash
# Stop the server (you won't be charged for compute, only storage ~$1/month)
az postgres flexible-server stop \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME

# Start when needed
az postgres flexible-server start \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME

# Delete when done testing (removes everything)
az postgres flexible-server delete \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME \
  --yes

# Or delete the entire resource group
az group delete \
  --name $RESOURCE_GROUP \
  --yes
```

**Scale up for production:**

```bash
# Upgrade to General Purpose tier
az postgres flexible-server update \
  --resource-group $RESOURCE_GROUP \
  --name $SERVER_NAME \
  --sku-name Standard_D2s_v3 \
  --tier GeneralPurpose
```

### Troubleshooting

**Connection timeout:**

- Check firewall rules include your current IP
- Verify the cluster is running (not stopped)

**Authentication failed:**

- Double-check your password
- Ensure you're using the correct admin username

**SSL/TLS errors:**

- Always use `sslmode=require` in the connection string
- Azure Cosmos DB for PostgreSQL requires SSL connections

## 🐳 Docker Containerization

The application includes a production-ready Dockerfile for containerization.

### Build Docker Image Locally

```bash
# Build the image
docker build -t fastapi-postgres-app .

# Run the container
docker run -d \
  --name fastapi-app \
  -p 8000:8000 \
  -e DATABASE_URL="postgresql+psycopg://user:pass@host:5432/db?sslmode=require" \
  fastapi-postgres-app

# Check logs
docker logs fastapi-app

# Stop and remove
docker stop fastapi-app
docker rm fastapi-app
```

### Test with Local PostgreSQL via Docker Compose

```bash
# Start both PostgreSQL and the app
docker-compose up -d

# The API will be available at http://localhost:8000
```

## ☁️ Azure Container Apps Deployment

Deploy your FastAPI application to **Azure Container Apps** - a serverless container platform with auto-scaling and high availability.

### Prerequisites

- Azure CLI logged in: `az login`
- Docker installed locally (only needed for local builds)
- Azure Database for PostgreSQL (optional - can be created by script)

### 🚀 Automated Deployment Script (Easiest - Recommended)

The repository includes **`deploy.sh`** - a bash script that automates the entire deployment process.

**What it does:**

- ✅ Creates Resource Group
- ✅ (Optional) Creates PostgreSQL Database
- ✅ Creates Azure Container Registry (ACR)
- ✅ Builds and pushes Docker image to ACR
- ✅ Creates Container Apps Environment
- ✅ Deploys Container App
- ✅ Configures database connection automatically

#### Basic Usage (Container App only)

```bash
# Make executable
chmod +x deploy.sh

# Deploy (without creating database)
./deploy.sh
```

#### Full Stack Deployment (Database + Container App)

```bash
# Export database password
export DB_ADMIN_PASSWORD='YourSecurePassword123!'

# Deploy everything including PostgreSQL database
CREATE_DATABASE=true ./deploy.sh
```

This creates the complete infrastructure:

- Azure Database for PostgreSQL (Burstable B1ms) ~$12-15/month
- Azure Container Registry (Basic) ~$5/month
- Azure Container App (0.5 vCPU, 1GB) ~$2-5/month
- **Total: ~$20-25/month**

#### Customization

Customize the deployment with environment variables:

```bash
# Example: Custom configuration
export RESOURCE_GROUP="my-custom-rg"
export LOCATION="eastus"
export CONTAINER_APP_NAME="my-api"
export DB_ADMIN_PASSWORD='SecurePass123!'

# Deploy with custom settings
CREATE_DATABASE=true ./deploy.sh
```

**Available Variables:**
| Variable | Description | Default |
|----------|-------------|---------|
| `RESOURCE_GROUP` | Resource group name | `rg-fastapi-postgres` |
| `LOCATION` | Azure region | `spaincentral` |
| `ACR_NAME` | Container registry name | Auto-generated |
| `CONTAINER_APP_NAME` | App name | `fastapi-app` |
| `CONTAINER_APP_ENV` | Container Apps environment | `fastapi-env` |
| `IMAGE_TAG` | Docker image tag | `latest` |
| `CREATE_DATABASE` | Create PostgreSQL? (`true`/`false`) | `false` |
| `DB_SERVER_NAME` | Database server name | Auto-generated |
| `DB_ADMIN_USER` | Database username | `azureuser` |
| `DB_ADMIN_PASSWORD` | Database password | Required if CREATE_DATABASE=true |
| `DB_NAME` | Database name | `fastapi_db` |

#### Script vs Infrastructure as Code (IaC)

**What is `deploy.sh`?**

- ✅ Bash script executing Azure CLI commands sequentially
- ✅ **Imperative** approach (step-by-step commands)
- ✅ Easy to read, understand, and modify
- ✅ Good for learning and quick deployments
- ❌ Not idempotent (running multiple times may cause errors)
- ❌ No state management

**Infrastructure as Code (IaC) alternatives:**
| Tool | Type | Best For |
|------|------|----------|
| **Terraform** | Cloud-agnostic | Multi-cloud environments |
| **Bicep** | Azure-native | Azure-only projects |
| **ARM Templates** | Azure-native | Complex Azure deployments |
| **Pulumi** | Multi-language | Developers preferring code |

**IaC Advantages:**

- ✅ **Declarative** (describe desired state, not steps)
- ✅ **Idempotent** (safe to run multiple times)
- ✅ **State management** (tracks current infrastructure)
- ✅ **Version control** for infrastructure
- ✅ **Drift detection** (detect manual changes)

**When to use what:**

- **`deploy.sh`**: Development, testing, learning, quick prototypes
- **IaC (Terraform/Bicep)**: Production, team environments, complex infrastructure

For production deployments, consider migrating to Terraform or Bicep.

---

### Option 2: Manual Quick Deployment

Use this method if you prefer running commands manually:

```bash
# Set variables
RESOURCE_GROUP="rg-fastapi-postgres"
LOCATION="spaincentral"
ACR_NAME="fastapiregistry$(date +%s)"  # Must be globally unique
CONTAINER_APP_ENV="fastapi-env"
CONTAINER_APP_NAME="fastapi-app"

# Create Azure Container Registry (ACR)
az acr create \
  --resource-group $RESOURCE_GROUP \
  --name $ACR_NAME \
  --sku Basic \
  --admin-enabled true

# Build and push image to ACR
az acr build \
  --registry $ACR_NAME \
  --image fastapi-app:latest \
  --file Dockerfile \
  .

# Create Container Apps Environment
az containerapp env create \
  --name $CONTAINER_APP_ENV \
  --resource-group $RESOURCE_GROUP \
  --location $LOCATION

# Get ACR credentials
ACR_SERVER=$(az acr show --name $ACR_NAME --query loginServer -o tsv)
ACR_USERNAME=$(az acr credential show --name $ACR_NAME --query username -o tsv)
ACR_PASSWORD=$(az acr credential show --name $ACR_NAME --query "passwords[0].value" -o tsv)

# Deploy Container App
az containerapp create \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --environment $CONTAINER_APP_ENV \
  --image "$ACR_SERVER/fastapi-app:latest" \
  --target-port 8000 \
  --ingress external \
  --registry-server $ACR_SERVER \
  --registry-username $ACR_USERNAME \
  --registry-password $ACR_PASSWORD \
  --cpu 0.5 \
  --memory 1.0Gi \
  --min-replicas 1 \
  --max-replicas 3 \
  --env-vars \
    DATABASE_URL="secretref:database-url" \
    APP_NAME="FastAPI on Azure Container Apps" \
    DEBUG="false"

# Set database URL as secret
az containerapp secret set \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --secrets database-url="<YOUR_DATABASE_URL_HERE>"

# Get the app URL
az containerapp show \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --query properties.configuration.ingress.fqdn \
  --output tsv
```

### Option 3: Step-by-Step Manual Deployment

If you prefer more control:

#### Step 1: Create Azure Container Registry

```bash
RESOURCE_GROUP="rg-fastapi-postgres"
ACR_NAME="fastapiregistry$(date +%s)"

az acr create \
  --resource-group $RESOURCE_GROUP \
  --name $ACR_NAME \
  --sku Basic \
  --admin-enabled true
```

#### Step 2: Build and Push Docker Image

```bash
# Login to ACR
az acr login --name $ACR_NAME

# Build and push
az acr build \
  --registry $ACR_NAME \
  --image fastapi-app:v1 \
  --file Dockerfile \
  .
```

#### Step 3: Create Container Apps Environment

```bash
CONTAINER_APP_ENV="fastapi-env"
LOCATION="spaincentral"

az containerapp env create \
  --name $CONTAINER_APP_ENV \
  --resource-group $RESOURCE_GROUP \
  --location $LOCATION
```

#### Step 4: Deploy Container App

```bash
CONTAINER_APP_NAME="fastapi-app"
ACR_SERVER=$(az acr show --name $ACR_NAME --query loginServer -o tsv)

az containerapp create \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --environment $CONTAINER_APP_ENV \
  --image "$ACR_SERVER/fastapi-app:v1" \
  --target-port 8000 \
  --ingress external \
  --registry-server $ACR_SERVER \
  --cpu 0.5 \
  --memory 1.0Gi \
  --min-replicas 1 \
  --max-replicas 5
```

#### Step 5: Configure Environment Variables

```bash
# Add database connection as secret
az containerapp secret set \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --secrets database-url="postgresql+psycopg://user:pass@server.postgres.database.azure.com:5432/db?sslmode=require"

# Update app to use the secret
az containerapp update \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --set-env-vars \
    DATABASE_URL="secretref:database-url" \
    APP_NAME="FastAPI on Azure Container Apps" \
    DEBUG="false"
```

#### Step 6: Get Application URL

```bash
# Get the public URL
APP_URL=$(az containerapp show \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --query properties.configuration.ingress.fqdn \
  --output tsv)

echo "Application URL: https://$APP_URL"
echo "API Docs: https://$APP_URL/docs"
echo "Health Check: https://$APP_URL/health"
```

### Update Deployment (CI/CD)

When you make changes to your code:

```bash
# Rebuild and push new image
az acr build \
  --registry $ACR_NAME \
  --image fastapi-app:v2 \
  --file Dockerfile \
  .

# Update container app with new image
az containerapp update \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --image "$ACR_SERVER/fastapi-app:v2"
```

### Scaling Configuration

Azure Container Apps auto-scales based on HTTP traffic:

```bash
# Update scaling rules
az containerapp update \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --min-replicas 1 \
  --max-replicas 10 \
  --scale-rule-name http-rule \
  --scale-rule-type http \
  --scale-rule-http-concurrency 50
```

### Monitor and Logs

```bash
# View logs
az containerapp logs show \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --follow

# View metrics
az monitor metrics list \
  --resource $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --resource-type Microsoft.App/containerApps \
  --metric Requests
```

### Cost Optimization

Azure Container Apps pricing:

- **Consumption plan**: Pay only for what you use
- **vCPU**: ~$0.000024/second (~$1.80/month for 1 vCPU)
- **Memory**: ~$0.000003/second (~$0.23/month for 1 GB)
- **Free tier**: 180,000 vCPU-seconds and 360,000 GiB-seconds per month

```bash
# Stop the app (scale to 0)
az containerapp update \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --min-replicas 0 \
  --max-replicas 0

# Restart (scale back up)
az containerapp update \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --min-replicas 1 \
  --max-replicas 5
```

### Cleanup

```bash
# Delete container app
az containerapp delete \
  --name $CONTAINER_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --yes

# Delete container registry
az acr delete \
  --name $ACR_NAME \
  --resource-group $RESOURCE_GROUP \
  --yes

# Delete entire resource group (includes database, registry, container app)
az group delete \
  --name $RESOURCE_GROUP \
  --yes
```

### Troubleshooting

**Container fails to start:**

- Check logs: `az containerapp logs show --name $CONTAINER_APP_NAME -g $RESOURCE_GROUP --follow`
- Verify DATABASE_URL secret is set correctly
- Ensure firewall rules allow Azure services

**Can't access the app:**

- Verify ingress is set to "external"
- Check the FQDN is correct
- Allow a few minutes for DNS propagation

**High costs:**

- Reduce min-replicas to 0 when not in use
- Use smaller CPU/memory allocation (0.25 vCPU, 0.5Gi)
- Enable auto-scaling with appropriate limits

## Development

### Run tests:

```bash
uv run pytest
```

### Lint code:

```bash
uv run ruff check .
```

### Format code:

```bash
uv run ruff format .
```

## Environment Variables

| Variable       | Description                  | Default                                       |
| -------------- | ---------------------------- | --------------------------------------------- |
| `DATABASE_URL` | PostgreSQL connection string | Required                                      |
| `APP_NAME`     | Application name             | "FastAPI with Azure Cosmos DB for PostgreSQL" |
| `DEBUG`        | Enable debug mode            | False                                         |

## License

MIT
