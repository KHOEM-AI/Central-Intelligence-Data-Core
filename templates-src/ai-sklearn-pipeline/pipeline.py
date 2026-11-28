"""scikit-learn pipeline: python pipeline.py"""
import pandas as pd
from sklearn.datasets import load_iris
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler


def load_data() -> tuple[pd.DataFrame, pd.Series]:
    """Replace with your own data (e.g. pd.read_csv('data/train.csv'))."""
    iris = load_iris(as_frame=True)
    return iris.data, iris.target


def build_pipeline() -> Pipeline:
    return Pipeline(
        [
            ("scale", StandardScaler()),
            ("model", LogisticRegression(max_iter=200)),
        ]
    )


def run(seed: int = 42) -> float:
    x, y = load_data()
    x_train, x_test, y_train, y_test = train_test_split(
        x, y, test_size=0.2, random_state=seed, stratify=y
    )
    pipe = build_pipeline().fit(x_train, y_train)
    return accuracy_score(y_test, pipe.predict(x_test))


if __name__ == "__main__":
    print(f"accuracy={run():.3f}")
