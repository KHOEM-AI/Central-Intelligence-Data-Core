app: main.c
	cc -Wall -o app main.c

test: app
	./app | grep -q KHOEM

clean:
	rm -f app
