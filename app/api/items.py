from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.models.item import Item
from app.schemas.item import ItemCreate, ItemResponse

router = APIRouter(prefix="/items", tags=["items"])


@router.post(
    "",
    response_model=ItemResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create new item",
)
async def create_item(item: ItemCreate, db: AsyncSession = Depends(get_db)):
    db_item = Item(
        name=item.name,
        description=item.description,
        price=item.price,
    )
    db.add(db_item)
    await db.flush()
    await db.refresh(db_item)
    return db_item


@router.get(
    "/{item_id}",
    response_model=ItemResponse,
    summary="Obtain item with ID",
)
async def get_item(item_id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Item).where(Item.id == item_id))
    item = result.scalar_one_or_none()

    if item is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Item with ID {item_id} not found",
        )

    return item


@router.get(
    "",
    response_model=list[ItemResponse],
    summary="Obtain all items",
)
async def get_all_items(
    skip: int = 0,
    limit: int = 100,
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(select(Item).offset(skip).limit(limit))
    items = result.scalars().all()
    return items
