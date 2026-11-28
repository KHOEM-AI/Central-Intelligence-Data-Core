fun greet(n: String): String = "Hello, $n"

fun main() {
    require(greet("A") == "Hello, A")
    println(greet("KHOEM"))
}
