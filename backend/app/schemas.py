from pydantic import BaseModel, Field, field_validator


class AskRequest(BaseModel):
    scan_type: str = Field(min_length=1, max_length=80)
    scan_content: str = Field(min_length=1, max_length=10000)
    question: str = Field(min_length=1, max_length=1000)

    @field_validator("scan_type", "scan_content", "question")
    @classmethod
    def strip_required_text(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("This field cannot be blank.")
        return cleaned


class AskResponse(BaseModel):
    answer: str
    model: str
