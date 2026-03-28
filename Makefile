fmt:
	forge fmt

fmt-check:
	forge fmt --check

build:
	forge build

test:
	forge test -vv

ci-local: fmt-check build test

