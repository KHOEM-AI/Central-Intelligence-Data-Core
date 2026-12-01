// Package textkit has small, dependency-free text helpers that work on
// Unicode text (including scripts with combining marks such as Khmer).
package textkit

import (
	"strings"
	"unicode"
)

// isWordRune reports whether r can be part of a word: a letter, a digit or a
// combining mark (so vowel signs and subscripts stay attached to their letters).
func isWordRune(r rune) bool {
	return unicode.IsLetter(r) || unicode.IsDigit(r) || unicode.IsMark(r)
}

// Slugify lowercases s and joins its words with single dashes. Anything that
// is not a letter, digit or combining mark separates words. The result never
// starts or ends with a dash and never contains two dashes in a row.
func Slugify(s string) string {
	var b strings.Builder
	pendingDash := false
	for _, r := range strings.ToLower(s) {
		if isWordRune(r) {
			if pendingDash && b.Len() > 0 {
				b.WriteByte('-')
			}
			pendingDash = false
			b.WriteRune(r)
		} else {
			pendingDash = true
		}
	}
	return b.String()
}

// Truncate shortens s to at most limit runes. When it has to cut, the last
// rune is replaced by an ellipsis. It counts runes, not bytes, but not
// grapheme clusters, so a cut can separate a letter from its combining marks.
func Truncate(s string, limit int) string {
	if limit <= 0 {
		return ""
	}
	runes := []rune(s)
	if len(runes) <= limit {
		return s
	}
	if limit == 1 {
		return "…"
	}
	return string(runes[:limit-1]) + "…"
}

// WordCount returns the number of whitespace-separated words in s.
func WordCount(s string) int {
	return len(strings.Fields(s))
}
