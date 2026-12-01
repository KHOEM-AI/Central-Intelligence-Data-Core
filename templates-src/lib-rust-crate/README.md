# textkit (Rust library)

Small, dependency-free text helpers for Rust (edition 2021).

    cargo test           # unit tests and the doc examples
    cargo doc --open     # browse the API docs

| Function | What it does |
|---|---|
| `slugify(s)` | lowercase alphanumeric words joined by single dashes |
| `truncate(s, limit)` | at most `limit` characters, ending in `…` when cut |
| `word_count(s)` | number of whitespace-separated words |

```rust
use textkit::{slugify, truncate};

assert_eq!(slugify("Hello, World!"), "hello-world");
assert_eq!(truncate("hello world", 5), "hell…");
```

Notes:
- `slugify` keeps what Rust's `char::is_alphanumeric` accepts. Combining marks
  that are not alphabetic are treated as separators, so for scripts that rely on
  them (Khmer subscripts, for example) use the Go version of this library or add
  a Unicode-segmentation dependency.
- `truncate` counts `char`s, not grapheme clusters.
- `Cargo.lock` is ignored because this is a library; commit it for binaries.
