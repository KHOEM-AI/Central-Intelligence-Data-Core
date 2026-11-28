"""RAG service: keyword retrieval + pluggable generator.

Run: uvicorn main:app --host 0.0.0.0 --port 8000
Retrieval is plain keyword overlap so it works offline; swap retrieve()/generate()
for embeddings and an LLM when you are ready.
"""
import json
import os
import re
from pathlib import Path

from fastapi import FastAPI
from pydantic import BaseModel

INDEX_FILE = Path(os.environ.get("INDEX_FILE", "index.json"))

app = FastAPI(title="__TITLE__")


class Question(BaseModel):
    question: str
    top_k: int = 3


def load_chunks() -> list[dict]:
    if not INDEX_FILE.exists():
        return []
    return json.loads(INDEX_FILE.read_text(encoding="utf-8"))


def tokens(text: str) -> set[str]:
    return set(re.findall(r"\w+", text.lower()))


def retrieve(question: str, chunks: list[dict], top_k: int) -> list[dict]:
    q = tokens(question)
    scored = [(len(q & tokens(c["text"])), c) for c in chunks]
    scored = [item for item in scored if item[0] > 0]
    scored.sort(key=lambda item: item[0], reverse=True)
    return [c for _, c in scored[:top_k]]


def generate(question: str, context: list[dict]) -> str:
    """Plug an LLM here. Default: return the retrieved context."""
    if not context:
        return "No relevant context found."
    return "\n---\n".join(c["text"] for c in context)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/query")
def query(body: Question) -> dict:
    context = retrieve(body.question, load_chunks(), max(1, min(body.top_k, 10)))
    return {"answer": generate(body.question, context), "sources": [c["source"] for c in context]}
