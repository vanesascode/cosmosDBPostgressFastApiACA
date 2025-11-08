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

### Without Database (API Documentation Only)

You can start the API without a database connection to explore the API documentation:

```bash
uvicorn app.main:app --reload
```

The API will start successfully and show a warning that the database is not available. You can still:
- View the API documentation at http://localhost:8000/docs
- Test the health check endpoints
- Explore the API structure

**Note**: Item endpoints (`/items`) will fail with database errors until you configure a valid `DATABASE_URL`.

### With Local PostgreSQL

If you have PostgreSQL installed locally, create a `.env` file with:
```env
DATABASE_URL=postgresql+psycopg://postgres:yourpassword@localhost:5432/fastapi_db
```

### With Docker PostgreSQL

Run PostgreSQL in Docker:
```bash
docker run --name postgres -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=fastapi_db -p 5432:5432 -d postgres:16
```

Then create a `.env` file:
```env
DATABASE_URL=postgresql+psycopg://postgres:postgres@localhost:5432/fastapi_db
```

The API will be available at:
- **API**: http://localhost:8000
- **Interactive API docs**: http://localhost:8000/docs
- **Alternative docs**: http://localhost:8000/redoc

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

## Azure Cosmos DB for PostgreSQL

This project uses Azure Cosmos DB for PostgreSQL, which provides:
- **Distributed PostgreSQL**: Horizontal scaling with Citus
- **High Availability**: Built-in redundancy
- **PostgreSQL Compatibility**: Standard PostgreSQL wire protocol
- **Managed Service**: Automated backups, patching, and monitoring

Connection string format:
```
postgresql+psycopg://<user>:<password>@<host>:5432/<database>?sslmode=require
```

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

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | Required |
| `APP_NAME` | Application name | "FastAPI with Azure Cosmos DB for PostgreSQL" |
| `DEBUG` | Enable debug mode | False |

## License

MIT

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
