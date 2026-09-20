from fastapi import APIRouter, Depends, HTTPException, status
from app.api.deps import get_current_admin
from app.api.routes.admin import users , documents , dashboardStats

router = APIRouter(
    prefix="/admin",
    tags=["Admin"],
    dependencies=[Depends(get_current_admin)],
)

router.include_router(users.router, prefix="/users")
router.include_router(documents.router, prefix="/documents")
router.include_router(dashboardStats.router, prefix="/dashboardStats")