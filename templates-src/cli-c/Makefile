CC     ?= cc
CFLAGS ?= -std=c99 -Wall -Wextra -O2

app: wcl.c
	$(CC) $(CFLAGS) -o app wcl.c

test: app
	bash test.sh

clean:
	rm -f app

.PHONY: test clean
