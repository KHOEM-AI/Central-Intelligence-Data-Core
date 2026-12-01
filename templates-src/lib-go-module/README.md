# textkit (Go library)

Small, dependency-free text helpers for Go 1.21+.

    go test ./...                          # unit tests, examples and the fuzz seed corpus
    go vet ./...
    go test -fuzz=FuzzSlugify -fuzztime=10s   # let the fuzzer look for bad inputs

| Function | What it does |
|---|---|
| `Slugify(s)` | lowercase words joined by single dashes; keeps combining marks, so Khmer and other scripts survive |
| `Truncate(s, limit)` | at most `limit` runes, ending in `…` when cut |
| `WordCount(s)` | number of whitespace-separated words |

```go
import "example.com/textkit"

textkit.Slugify("Hello, World!")   // "hello-world"
textkit.Truncate("hello world", 5) // "hell…"
```

Before publishing, change the module path in `go.mod` (and the import in
`example_test.go`) to your repository, for example `github.com/you/textkit`.

`Truncate` counts runes, not grapheme clusters, so it can cut between a letter
and its combining marks. Use a segmentation library if that matters to you.
