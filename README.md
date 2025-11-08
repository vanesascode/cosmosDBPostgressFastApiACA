# FastAPI with Azure Cosmos DB for PostgreSQL

API REST desarrollada con FastAPI y Azure Cosmos DB for PostgreSQL, desplegada en Azure Container Apps.

## Tecnologías

- **Backend**: Python 3.14, FastAPI
- **ORM**: SQLAlchemy 2.0 (async)
- **Base de datos**: Azure Cosmos DB for PostgreSQL
- **Containerización**: Docker
- **Despliegue**: Azure Container Apps (ACA)

## Requisitos

- Python 3.14+
- uv (gestor de paquetes)

## Instalación

```bash
uv sync
```

## Uso

```bash
uvicorn app.main:app --reload
```

## Endpoints

- `POST /items` - Crear un nuevo item
- `GET /items/{id}` - Obtener item por ID
- `GET /items` - Obtener todos los items
