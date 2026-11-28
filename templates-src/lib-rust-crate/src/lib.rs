/// Returns a greeting for `n`.
pub fn greet(n: &str) -> String {
    format!("Hello, {}", n)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn it_greets() {
        assert_eq!(greet("A"), "Hello, A");
    }
}
