CXX      ?= c++
CXXFLAGS ?= -std=c++17 -Wall -Wextra -O2

app: wcl.cpp
	$(CXX) $(CXXFLAGS) -o app wcl.cpp

test: app
	bash test.sh

clean:
	rm -f app

.PHONY: test clean
