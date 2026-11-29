app: wcl.nim
	nim c -d:release -o:app wcl.nim

test: app
	bash test.sh

clean:
	rm -f app

.PHONY: test clean
