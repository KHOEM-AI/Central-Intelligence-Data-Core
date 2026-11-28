"""Split text/markdown files in DOCS_DIR into chunks and save them to INDEX_FILE."""
import json
import os
from pathlib import Path

from langchain_text_splitters import RecursiveCharacterTextSplitter

DOCS_DIR = Path(os.environ.get("DOCS_DIR", "docs"))
INDEX_FILE = Path(os.environ.get("INDEX_FILE", "index.json"))


def build_index(docs_dir: Path = DOCS_DIR, index_file: Path = INDEX_FILE) -> int:
    splitter = RecursiveCharacterTextSplitter(chunk_size=500, chunk_overlap=50)
    chunks = []
    for path in sorted(docs_dir.rglob("*")):
        if path.suffix.lower() not in {".txt", ".md"}:
            continue
        for i, text in enumerate(splitter.split_text(path.read_text(encoding="utf-8"))):
            chunks.append({"source": str(path), "chunk": i, "text": text})
    index_file.write_text(json.dumps(chunks, ensure_ascii=False), encoding="utf-8")
    return len(chunks)


if __name__ == "__main__":
    print(f"indexed {build_index()} chunks")
