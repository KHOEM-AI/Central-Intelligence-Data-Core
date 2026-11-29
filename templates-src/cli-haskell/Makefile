app: Wcl.hs
	ghc -O -outputdir build -o app Wcl.hs

test: app
	bash test.sh

clean:
	rm -rf app build

.PHONY: test clean
