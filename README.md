# FastAPI with Azure Cosmos DB for PostgreSQL and CI/CD for Azure Container Apps

REST API built with FastAPI and Azure Cosmos DB for PostgreSQL, deployed to Azure Container Apps with CI/CD automation.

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

## Docker Deployment

(Coming soon: Dockerfile and docker-compose.yml for containerization)

## Azure Container Apps Deployment

(Coming soon: CI/CD pipeline configuration for automated deployment to Azure Container Apps)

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

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
