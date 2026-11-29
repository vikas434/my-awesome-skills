.PHONY: setup check

setup:
	./scripts/install-hooks.sh

check:
	./scripts/guardrails.sh --all
