fn greet(n: &str) -> String { format!("Hello, {}", n) }

fn main() { println!("{}", greet("KHOEM")); }

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn it_greets() { assert_eq!(greet("A"), "Hello, A"); }
}
