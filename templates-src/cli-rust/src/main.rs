use std::env;

fn greet(name: &str, upper: bool) -> String {
    let msg = format!("Hello, {name}!");
    if upper {
        msg.to_uppercase()
    } else {
        msg
    }
}

fn main() {
    let mut upper = false;
    let mut name = String::from("world");

    for arg in env::args().skip(1) {
        match arg.as_str() {
            "--version" => {
                println!("{}", env!("CARGO_PKG_VERSION"));
                return;
            }
            "-u" | "--upper" => upper = true,
            other => name = other.to_string(),
        }
    }
    println!("{}", greet(&name, upper));
}

#[cfg(test)]
mod tests {
    use super::greet;

    #[test]
    fn greets() {
        assert_eq!(greet("KHOEM", false), "Hello, KHOEM!");
        assert_eq!(greet("a", true), "HELLO, A!");
    }
}
