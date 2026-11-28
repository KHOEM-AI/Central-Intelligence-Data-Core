"""__TITLE__ - FastAPI service."""
from fastapi import FastAPI

app = FastAPI(title="__TITLE__")


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/api/hello")
def hello(name: str = "world") -> dict[str, str]:
    return {"message": f"Hello, {name}!"}
