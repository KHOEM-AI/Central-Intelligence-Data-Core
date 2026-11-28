import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from pipeline import run  # noqa: E402


def test_accuracy_reasonable():
    assert run() > 0.8
