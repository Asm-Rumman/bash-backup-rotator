.PHONY: test lint
test:
	bash tests/run_tests.sh

lint:
	bash -n bin/backup-rotate lib/*.sh tests/*.sh
