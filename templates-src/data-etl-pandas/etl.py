"""ETL: extract CSV -> transform -> load CSV. Usage: python etl.py [input.csv] [output.csv]"""
import sys
from pathlib import Path

import pandas as pd


def extract(path: Path) -> pd.DataFrame:
    return pd.read_csv(path)


def transform(df: pd.DataFrame) -> pd.DataFrame:
    out = df.copy()
    out.columns = [c.strip().lower().replace(" ", "_") for c in out.columns]
    out = out.drop_duplicates().dropna(how="all")
    out["total"] = out["quantity"] * out["price"]
    return out


def load(df: pd.DataFrame, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(path, index=False)


def main(argv: list[str]) -> None:
    src = Path(argv[0]) if argv else Path("data/sample.csv")
    dst = Path(argv[1]) if len(argv) > 1 else Path("data/output.csv")
    result = transform(extract(src))
    load(result, dst)
    print(f"wrote {len(result)} rows to {dst}")


if __name__ == "__main__":
    main(sys.argv[1:])
