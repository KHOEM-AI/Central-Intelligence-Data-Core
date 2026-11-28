import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from etl import transform  # noqa: E402


def test_transform_adds_total_and_dedupes():
    df = pd.DataFrame({"Item": ["a", "a"], "Quantity": [2, 2], "Price": [1.5, 1.5]})
    out = transform(df)
    assert len(out) == 1
    assert out.loc[0, "total"] == 3.0
