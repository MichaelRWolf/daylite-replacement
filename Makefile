.PHONY: setup-hooks
setup-hooks:
	pre-commit install

.PHONY: install-pre-commit-hooks
install-pre-commit-hooks:
	pre-commit install
