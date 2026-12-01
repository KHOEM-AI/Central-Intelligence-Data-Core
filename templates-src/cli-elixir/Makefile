wcl: mix.exs lib/wcl.ex lib/wcl/cli.ex
	MIX_OS_CONCURRENCY_LOCK=0 mix escript.build

test: wcl
	MIX_OS_CONCURRENCY_LOCK=0 mix test
	RUN=./wcl bash test.sh

clean:
	rm -rf _build wcl

.PHONY: test clean
