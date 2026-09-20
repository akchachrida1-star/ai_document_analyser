from pydantic import BaseModel, ConfigDict

class SummaryResponse(BaseModel):
    id: int
    summary: str
    cached: bool