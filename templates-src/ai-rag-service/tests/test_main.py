import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from main import retrieve  # noqa: E402


def test_retrieve_ranks_by_overlap():
    chunks = [
        {"source": "a.md", "chunk": 0, "text": "cats purr softly"},
        {"source": "b.md", "chunk": 0, "text": "dogs bark loudly"},
    ]
    result = retrieve("why do cats purr", chunks, 1)
    assert [c["source"] for c in result] == ["a.md"]
