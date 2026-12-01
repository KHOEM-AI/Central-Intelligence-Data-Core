package textkit_test

import (
	"fmt"

	"example.com/textkit"
)

func ExampleSlugify() {
	fmt.Println(textkit.Slugify("Hello, World!"))
	// Output: hello-world
}

func ExampleTruncate() {
	fmt.Println(textkit.Truncate("hello world", 5))
	// Output: hell…
}

func ExampleWordCount() {
	fmt.Println(textkit.WordCount("one two  three"))
	// Output: 3
}
