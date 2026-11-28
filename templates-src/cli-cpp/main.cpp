#include <iostream>
#include <string>

std::string greet(const std::string& n) { return "Hello, " + n; }

int main() {
    std::cout << greet("KHOEM") << "\n";
    return greet("A") == "Hello, A" ? 0 : 1;
}
