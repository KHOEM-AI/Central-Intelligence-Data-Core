package main

import (
	"flag"
	"fmt"
	"os"
	"strings"
)

const version = "0.1.0"

func greet(name string, upper bool) string {
	msg := "Hello, " + name + "!"
	if upper {
		return strings.ToUpper(msg)
	}
	return msg
}

func main() {
	showVersion := flag.Bool("version", false, "print version")
	upper := flag.Bool("upper", false, "uppercase output")
	flag.Parse()

	if *showVersion {
		fmt.Println(version)
		return
	}
	name := "world"
	if flag.NArg() > 0 {
		name = flag.Arg(0)
	}
	fmt.Fprintln(os.Stdout, greet(name, *upper))
}
