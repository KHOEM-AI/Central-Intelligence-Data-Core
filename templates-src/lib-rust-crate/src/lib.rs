//! Small, dependency-free text helpers.

/// Lowercases `s` and joins its alphanumeric words with single dashes.
///
/// Any character that is not alphanumeric separates words. The result never
/// starts or ends with a dash and never contains two dashes in a row.
///
/// ```
/// use textkit::slugify;
/// assert_eq!(slugify("Hello, World!"), "hello-world");
/// assert_eq!(slugify("  a   b  "), "a-b");
/// ```
pub fn slugify(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut pending_dash = false;
    for c in s.chars() {
        if c.is_alphanumeric() {
            if pending_dash && !out.is_empty() {
                out.push('-');
            }
            pending_dash = false;
            out.extend(c.to_lowercase());
        } else {
            pending_dash = true;
        }
    }
    out
}

/// Shortens `s` to at most `limit` characters; when it has to cut, the last
/// character is replaced by `…`. It counts `char`s, not grapheme clusters.
///
/// ```
/// use textkit::truncate;
/// assert_eq!(truncate("hello world", 5), "hell…");
/// assert_eq!(truncate("hello", 5), "hello");
/// ```
pub fn truncate(s: &str, limit: usize) -> String {
    if limit == 0 {
        return String::new();
    }
    if s.chars().count() <= limit {
        return s.to_string();
    }
    if limit == 1 {
        return "…".to_string();
    }
    let mut out: String = s.chars().take(limit - 1).collect();
    out.push('…');
    out
}

/// Number of whitespace-separated words in `s`.
///
/// ```
/// use textkit::word_count;
/// assert_eq!(word_count("one two  three"), 3);
/// ```
pub fn word_count(s: &str) -> usize {
    s.split_whitespace().count()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn slugify_cases() {
        let cases = [
            ("Hello, World!", "hello-world"),
            ("  Multiple   spaces  ", "multiple-spaces"),
            ("Café au lait", "café-au-lait"),
            ("a_b-c", "a-b-c"),
            ("Rust 1.80 released", "rust-1-80-released"),
            ("---", ""),
            ("", ""),
        ];
        for (input, want) in cases {
            assert_eq!(slugify(input), want, "input: {input:?}");
        }
    }

    #[test]
    fn slugify_never_produces_bad_dashes() {
        for input in ["", "a", "--a--", "a  b", "!!x!!y!!", "\u{0}\u{1}"] {
            let got = slugify(input);
            assert!(!got.starts_with('-') && !got.ends_with('-') && !got.contains("--"), "{input:?} -> {got:?}");
        }
    }

    #[test]
    fn truncate_cases() {
        assert_eq!(truncate("hello", 10), "hello");
        assert_eq!(truncate("hello", 5), "hello");
        assert_eq!(truncate("hello world", 5), "hell…");
        assert_eq!(truncate("héllo wörld", 6), "héllo…");
        assert_eq!(truncate("abc", 1), "…");
        assert_eq!(truncate("abc", 0), "");
        assert_eq!(truncate("", 5), "");
    }

    #[test]
    fn word_count_cases() {
        assert_eq!(word_count(""), 0);
        assert_eq!(word_count("one"), 1);
        assert_eq!(word_count("  a  b\tc\n"), 3);
    }
}
