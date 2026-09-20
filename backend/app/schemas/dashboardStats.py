from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict


class DashboardStats(BaseModel):
    total_users: int
    total_analyses: int
    failed_analyses: int
    successful_analyses: int
