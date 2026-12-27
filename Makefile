SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.ONESHELL:
.DELETE_ON_ERROR:
MAKEFLAGS += --warn-undefined-variables
MAKEFLAGS += --no-builtin-rules
MAKEFLAGS += --no-builtin-variables
.DEFAULT_GOAL := help

PLUGIN_NAME ?= blood
ASDF ?= asdf
SHELLCHECK ?= shellcheck
SCRIPTS := $(wildcard bin/*) lib/utils.bash

V ?= 0
ifeq ($(V),1)
  Q :=
else
  Q := @
endif

##@ Development

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} \
		/^[a-zA-Z0-9_-]+:.*?##/ { printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
	@echo ""

.PHONY: syntax
syntax: ## Check the shell syntax of every script
	$(Q)for script in $(SCRIPTS); do bash -n "$$script"; done
	@echo "syntax ok"

.PHONY: lint
lint: require-shellcheck ## Run shellcheck over every script
	$(Q)$(SHELLCHECK) -x -P SCRIPTDIR --shell=bash $(SCRIPTS)

.PHONY: test
test: require-asdf ## Run the asdf plugin test suite
	$(Q)$(ASDF) plugin test $(PLUGIN_NAME) $(CURDIR) "$(PLUGIN_NAME) --version"

##@ Local installation

.PHONY: install
install: require-asdf ## Add the plugin to the local asdf
	$(Q)if $(ASDF) plugin list | grep -q "^$(PLUGIN_NAME)$$"; then \
		$(ASDF) plugin update $(PLUGIN_NAME) || true; \
	else \
		$(ASDF) plugin add $(PLUGIN_NAME) $(CURDIR); \
	fi

.PHONY: list
list: require-asdf ## List the versions the plugin can install
	$(Q)$(ASDF) list all $(PLUGIN_NAME)

##@ Housekeeping

.PHONY: clean
clean: ## Remove the plugin test leftovers
	$(Q)$(ASDF) plugin remove asdf-test-$(PLUGIN_NAME) 2>/dev/null || true
	@echo "clean"

.PHONY: require-shellcheck
require-shellcheck:
	@command -v $(SHELLCHECK) >/dev/null 2>&1 || { \
		echo "error: '$(SHELLCHECK)' is required but not installed" >&2; exit 1; }

.PHONY: require-asdf
require-asdf:
	@command -v $(ASDF) >/dev/null 2>&1 || { \
		echo "error: '$(ASDF)' is required but not installed" >&2; exit 1; }
