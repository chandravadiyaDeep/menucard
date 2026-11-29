import pytest
from pydantic import ValidationError

from app.schemas import AskRequest


def test_ask_request_trims_user_input() -> None:
    request = AskRequest(
        scan_type=" QR ",
        scan_content=" hello ",
        question=" explain this ",
    )

    assert request.scan_type == "QR"
    assert request.scan_content == "hello"
    assert request.question == "explain this"


def test_ask_request_rejects_blank_question() -> None:
    with pytest.raises(ValidationError):
        AskRequest(
            scan_type="QR",
            scan_content="hello",
            question="   ",
        )


def test_ask_request_limits_scan_context_size() -> None:
    with pytest.raises(ValidationError):
        AskRequest(
            scan_type="QR",
            scan_content="x" * 10001,
            question="Explain",
        )
